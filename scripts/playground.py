"""Create single-file, offline-vector browser runs. No filesystem I/O in the simulation."""
from pathlib import Path
import re,csv
from isa import assemble,golden
root=Path(__file__).resolve().parents[1]
dest=root/'playground'
dest.mkdir(exist_ok=True)
def inline(path):
    t=(root/'rtl'/path).read_text()
    return re.sub(r'`include "([^"]+)"',lambda m:inline(m[1]),t)
rtl=inline('scalar.v')+'\n'+inline('superscalar.v')
rtl='\n'.join(x.rstrip() for x in rtl.splitlines() if not x.lstrip().startswith('//'))
metrics={(r['program'],r['mode']):int(r['cycles']) for r in csv.DictReader((root/'results/metrics.csv').open())}
titles={'B01':'Mixed integer and floating-point operations','B02':'Register renaming and false dependencies',
        'D11':'Out-of-order completion and issue','D08':'Taken branch and wrong-path store'}
loops={'B03':'Bubble-sort inner pass','B04':'Plain array loop, 64 words','B05':'Two-way unrolled loop, 64 words','B06':'Four-way unrolled loop, 64 words'}
titles.update(loops)
for name,title in titles.items():
    words,ins,reg,mem=assemble((root/'programs'/(name+'.asm')).read_text())
    trace,r,m=golden(ins,reg,mem)
    cfg=int(name in ['B01','B02'])
    tb=f"""`timescale 1ns/1ps
// ECE447  |  {name}  |  {title}
// Compare scalar and policies A, B and C on identical inputs.
// Expected state comes from the sequential ISA interpreter.
module test;
  reg clk=0,reset=1,init_en=0;
  reg [9:0] index;
  reg [8:0] debug_index;
  reg [31:0] data;
  reg [31:0] image[0:815],expected[0:303];
  reg [31:0] expected_pc[0:{len(trace)-1}];
  integer i,k,cycle;
  // Preload quickly, then use a 10 ns clock for the measured cycles.
  always begin
    if(reset || init_en) #0.01; else #5;
    clk=~clk;
  end
"""
    for i,p in enumerate("SABC"):
        module='scalar' if i==0 else 'superscalar'
        options=f'.SHORT_FP({cfg})'+(f',.POLICY({i})' if i else '')
        tb+=f"""  wire [31:0] state{p};
  wire [3:0] valid{p};
  wire [127:0] pc{p};
  wire halt{p},fault{p};
  integer count{p},cycles{p};
  {module} #({options}) cpu{p} (
      clk,reset,init_en,index,data,debug_index,state{p},
      valid{p},pc{p},halt{p},fault{p});
"""
    tb+=f"""
  // Short display aliases for the four tests, whose largest ID is 13.
  wire [3:0] issue0=cpuC.issued[0][3:0], issue1=cpuC.issued[1][3:0];
  wire [3:0] done0=cpuC.completed[0][3:0], done1=cpuC.completed[1][3:0];
  wire [3:0] retire0=cpuC.retired[0][3:0], retire1=cpuC.retired[1][3:0];
  wire [6:0] tag0=cpuC.tag_d[0], tag1=cpuC.tag_d[1];
  wire flush=cpuC.redirect;
  initial begin
    $display("ECE447   |   {name}   |   {title}");
    for(i=0;i<816;i=i+1) image[i]=(i<512)?32'h43ffff00:0;
    for(i=0;i<304;i=i+1) expected[i]=0;
"""
    for i,v in enumerate(words+[0]*(512-len(words))+mem+reg):
        if i<len(words) or v:tb+=f"    image[{i}]=32'h{v:08x};\n"
    for i,v in enumerate(m+r):
        if v:tb+=f"    expected[{i}]=32'h{v:08x};\n"
    for i,row in enumerate(trace):tb+=f"    expected_pc[{i}]={row[0]};\n"
    for p in 'SABC':tb+=f'    count{p}=0; cycles{p}=0;\n'
    tb+="""
    repeat(2) @(negedge clk);
    reset=0; init_en=1;
    for(i=0;i<816;i=i+1) begin
      index=i; data=image[i]; @(negedge clk);
    end
    init_en=0; cycle=0;
    $dumpfile("dump.vcd");
    $dumpvars(0,clk,issue0,issue1,done0,done1,retire0,retire1,tag0,tag1,flush);
    $display("Policy C   |  instruction IDs  (0 = idle)");
    $display("Cycle      Issue     Complete    Commit    Flush");
    while (!(haltS && haltA && haltB && haltC)) begin
      @(negedge clk); cycle=cycle+1;
      if(cycle>100 || faultS || faultA || faultB || faultC) $fatal(1,"Fault or timeout");
      if(!cyclesC)
        $display(" %3d       %2d %2d       %2d %2d      %2d %2d       %b",
                 cycle,issue0,issue1,done0,done1,retire0,retire1,flush);
"""
    for p in 'SABC':
        tb+=f"""      if(halt{p} && !cycles{p}) cycles{p}=cycle;
      for(k=0;k<4;k=k+1) if(valid{p}[k]) begin
        if(pc{p}[k*32+:32]!==expected_pc[count{p}]) $fatal(1,"{p} retirement mismatch");
        count{p}=count{p}+1;
      end
"""
    tb+="""
    end
    for(i=0;i<304;i=i+1) begin
      debug_index=i; #0.01;
      if(stateS!==expected[i] || stateA!==expected[i] ||
         stateB!==expected[i] || stateC!==expected[i])
        $fatal(1,"State mismatch at word %0d",i);
    end
    $display(" ");
"""
    for p,lab in zip('SABC',['Scalar','Mode A','Mode B','Mode C']):
        tb+=f"""    if(cycles{p}!={metrics[name,p]} || count{p}!={len(trace)}) $fatal(1,"{p} count mismatch");
    $display("{lab}    PASS   %2d cycles   %2d commits",cycles{p},count{p});
"""
    tb+=f"""    $display("{name} PASS   All PCs, 48 registers and 256 memory words match.");
    $finish;
  end
endmodule
"""
    if name in loops:
        # Keep the last eight cycles in the browser log. All cycles are checked.
        tb=tb.replace('cycle>100 ', 'cycle>2000 ').replace('if(!cyclesC)',f'if(!cyclesC && cycle>{metrics[name,"C"]-8})')
        tb=tb.replace('Short display aliases for the four tests, whose largest ID is 13.', 'Keep complete dynamic IDs for loops.').replace('[3:0] issue0','[31:0] issue0').replace('[3:0] done0','[31:0] done0').replace('[3:0] retire0','[31:0] retire0').replace('][3:0]',']')
        tb=tb.replace('Policy C   |  instruction IDs','Policy C   |  final eight cycles, instruction IDs')
    (dest/(name+'.v')).write_text(tb+'\n'+rtl+'\n',encoding='ascii')
    print(name,len(tb)+len(rtl))

# A separate small scalar exercise for services with single-file size limits.
code,ops,initial,memory=assemble((root/'programs/D02.asm').read_text())
assert len(code)==4 and golden(ops,initial,memory)[2][0]==14
bench="""`timescale 1ns/1ps
// ECE447  |  M1 scalar forwarding test
// ADDI r1,r0,7   ADD r2,r1,r1
// STORE r2,0(r0) HALT
module test;
 reg clk=0,reset=1,load=0;
 reg [9:0] addr;
 reg [31:0] word;
 wire [31:0] value;
 wire [3:0] mask;
 wire [127:0] pcs;
 wire halt,fault;
 integer cycles=0,commits=0;
 scalar dut(clk,reset,load,addr,word,9'd0,
            value,mask,pcs,halt,fault);
 wire [3:0] issue=dut.issued[0];
 wire [3:0] retire=dut.retired[0];
 wire bypass=dut.raw_seen;
 always #5 clk=~clk;
 initial begin
   $dumpfile("dump.vcd");
   $dumpvars(0,clk,issue,retire,bypass,halt);
   @(negedge clk);
   reset=0; load=1;
"""
for pc,w in enumerate(code):
    bench+=f"   addr={pc}; word=32'h{w:08x}; @(negedge clk);\n"
bench+="""
   load=0;
   $display("ECE447 | D02 | scalar core");
   $display("cycle  issue  retire  bypass");
   while(!halt && cycles<15) begin
     @(negedge clk);
     cycles=cycles+1;
     commits=commits+mask[0];
     $display(" %2d     %d      %d       %b",
              cycles,issue,retire,bypass);
   end
   if(value!==14 || cycles!=8 || commits!=4 ||
      fault!==0 || halt!==1) $fatal(1,"FAIL");
   $display("PASS   8 cycles, 4 commits");
   $display("R1 = %0d   R2 = %0d   M[0] = %0d",
            dut.rf[1],dut.rf[2],value);
   $finish;
 end
endmodule
"""
(dest/'D02.v').write_text(bench+rtl.split('module superscalar')[0],encoding='ascii')
# Matching two-pane EDA Playground sources with explicit time units in both files.
for name in [*titles,'D02']:
    source=(dest/(name+'.v')).read_text(encoding='ascii')
    cut=source.index('module scalar #')
    folder=dest/'eda'/name
    folder.mkdir(parents=True,exist_ok=True)
    (folder/'testbench.sv').write_text(source[:cut],encoding='ascii')
    (folder/'design.sv').write_text('`timescale 1ns/1ps\n'+source[cut:],encoding='ascii')
