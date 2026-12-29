"""Portable EDA Playground regression. Inline the project RTL, checkers and golden vectors."""
from pathlib import Path
from isa import assemble,golden
from regress import randprog
import csv,re,sys
root=Path(__file__).resolve().parents[1]
out=root/'playground'/'suite'
groups={'SHEET':['B01','B02'],'LOOPS':[f'B{i:02}' for i in range(3,7)],
        'DIRECTED':[f'D{i:02}' for i in range(1,14)],'UNIT':['U01','U02','U03'],
        'RANDOM':[f'R{i:02}' for i in range(12)]}
stats={(r['program'],r['mode']):r for r in csv.DictReader((root/'results/metrics.csv').open())}
keys='cycles committed data_stalls resource_stalls branch_stalls branch_flushes int0 int1 int2 int3 fp lsu'.split()
def counters(row):
    return [int(row[k]) for k in keys[:6]]+[round(float(row[k])*int(row['cycles'])) for k in keys[6:]]
def worker(scalar):
    src=(root/'tb/core_tb.sv').read_text()
    decl=src[src.index(' reg clk='):src.index('`ifdef SCALAR')]
    checks=src[src.index(' wire [5:0] unit_busy'):src.index(' reg [31:0] image')]
    body=src[src.index('   cycles=0;'):src.index('   $display("PASS')]
    body=body.replace('`ifndef SCALAR\n     check_ownership;\n`endif','' if scalar else '     check_ownership;')
    body=re.sub(r'(?m)^.*(?:\$fwrite|\$fdisplay|\$fclose).*\n','',body)
    body=re.sub(r'`ifdef __ICARUS__.*?`endif','',body,flags=re.S)
    # Remove the empty loop that preceded the per-lane tag logger.
    body=body.replace('     for(lane=0;lane<4;lane=lane+1)\n     if(flush)','     if(flush)')
    body=body.replace('@(negedge clk);','tick;').replace('image[','test.image[')
    core='scalar #(.SHORT_FP(SHORT)) dut(.*);' if scalar else 'superscalar #(.POLICY(P),.WIN(WIN),.WIDTH(WIDTH),.REN(REN),.SHORT_FP(SHORT)) dut(.*);\n'+(root/'tb/check_rob.svh').read_text().replace('`REN','REN')
    name='scalar_runner' if scalar else 'wide_runner'
    body=body.replace('   repeat(2) tick;', '   repeat(2) tick;')
    return f"""module {name} #(parameter P=0, WIN=8, WIDTH=2, REN=1, SHORT=0);
{decl}
 {core}
{checks}
 task tick;
   begin #5 clk=1; #5 clk=0; end
 endtask
 task execute(input integer count, input [191:0] expected);
   reg [191:0] measured;
   begin
   reset=1; init_en=0; expected_count=count;
{body}
   measured={{cycles[15:0],commits[15:0],data_stalls[15:0],resource_stalls[15:0],
             branch_stalls[15:0],mispredicts[15:0],util[0][15:0],util[1][15:0],
             util[2][15:0],util[3][15:0],util[4][15:0],util[5][15:0]}};
   if(measured!==expected) $fatal(1,"Counter mismatch %h expected %h",measured,expected);
   end
 endtask
endmodule
"""
def payload(name):
    s=randprog(int(name[1:])) if name.startswith('R') else (root/'programs'/(name+'.asm')).read_text()
    code,ops,reg,mem=assemble(s)
    trace,r,m=golden(ops,reg,mem)
    lines=['    // '+name,'    clear_image;']
    for start,words in [(0,code),(512,mem+reg),(816,m+r),(1120,[v for row in trace for v in row])]:
        for k in range(0,len(words),64):
            block=words[k:k+64]
            if not any(block):continue
            data=''.join(f'{v:08x}' for v in reversed(block)).lstrip('0')
            lines.append(f"    put({start+k},{len(block)},2048'h{data});")
    return lines,len(trace)
modes={'S':(0,8,1,1),'A':(1,8,2,1),'B':(2,8,2,1),'C':(3,8,2,1),
       'Cwin4':(3,4,2,1),'Cwin16':(3,16,2,1),
       **{f'C{w}x-ren{r}':(3,8,w,r) for w in [2,4] for r in [0,1]}}
def bench(group,names):
    lines=['`timescale 1ns/1ps',f'// ECE447  |  {group}  |  portable regression',
           '// Each core is reset and reloaded for every program.',
           '// All instruction retirement fields, register and memory words,',
           '// and twelve performance counters are checked before PASS.',
           'module test;',' reg [31:0] image[0:4095];']
    for idx,(mode,(p,w,width,ren)) in enumerate(modes.items()):
        if not any((n,mode) in stats for n in names):continue
        mod='scalar_runner' if not p else 'wide_runner'
        lines.append(f" {mod} #({p},{w},{width},{ren},{int(group=='SHEET')}) m{idx}();")
    lines+=[""" task clear_image;
   integer j;
   begin
     for(j=0;j<4096;j=j+1)image[j]=(j<512)?32'h43ffff00:0;
   end
 endtask
 // Words are stored with the lowest array index in the low 32 bits.
 task put(input integer base,n,input [2047:0] data);
   integer j;
   begin for(j=0;j<n;j=j+1)image[base+j]=data[32*j+:32]; end
 endtask
 initial begin""",f'    $display("ECE447  |  {group}  |  full regression");',
            '    $display("Checks: PC, destination, value, address, 304 final words and 12 counters");',
            '    $display("Case         S      A      B      C    commits    configurations");']
    count=0
    for n in names:
        payload_lines,nc=payload(n)
        lines+=payload_lines
        active=[]
        for idx,mode in enumerate(modes):
            if (n,mode) not in stats:continue
            row=stats[n,mode];values=counters(row)
            assert values[1]==nc and max(values)<65536
            data=''.join(f'{v:04x}' for v in values)
            lines.append(f"    m{idx}.execute({nc},192'h{data}); // {mode}")
            active.append(idx);count+=1
        lines.append(f'    $display("{n} PASS  %5d  %5d  %5d  %5d     %4d          {len(active)}",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);')
        if len(active)>4:
            lines.append('    $display("          C window 4 / 16    %0d / %0d cycles", m4.cycles,m5.cycles);')
        if len(active)>6:
            lines.append('    $display("          Rename off / on    2-wide %0d / %0d    4-wide %0d / %0d",m6.cycles,m7.cycles,m8.cycles,m9.cycles);')
    lines+= [f'    $display("{group} PASS   {count} configurations   |   all checks matched");','    $finish;',' end','endmodule',worker(True),worker(False)]
    return '\n'.join(lines),count
def verify():
    total=0
    for group,names in groups.items():
        text=(root/'docs/evidence'/f'EDA-{group}.txt').read_text()
        assert 'iverilog ' in text and text.strip().endswith('Done') and not re.search(r'warning|error|fatal',text,re.I)
        count=0
        for n in names:
            row=next(r.split() for r in text.splitlines() if r.startswith(n+' PASS'))
            count+=sum((n,m) in stats for m in modes)
            assert row[2:6]==[stats[n,m]['cycles'] for m in 'SABC']
            assert row[6]==stats[n,'S']['committed'] and int(row[7])==sum((n,m) in stats for m in modes)
        assert f'{group} PASS   {count} configurations' in text
        assert (root/'docs/evidence'/f'EDA-{group}.png').stat().st_size>20000
        print(group,count,'verified');total+=count
    assert total==len(stats)==154
    print('All 154 configurations verified in EDA Playground.')
if __name__=='__main__':
    if '--verify' in sys.argv:verify()
    else:
        out.mkdir(exist_ok=True)
        design=(root/'playground/eda/B01/design.sv').read_text()
        (out/'design.sv').write_text(design,encoding='ascii')
        for group,names in groups.items():
            src,count=bench(group,names)
            (out/(group+'.sv')).write_text(src,encoding='ascii')
            print(group,count,len(src))
