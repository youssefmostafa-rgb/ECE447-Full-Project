"""Compare the RTL FP function with exact arithmetic on finite inputs."""
import os,random,subprocess,tempfile
from pathlib import Path
from isa import fp
ROOT=Path(__file__).resolve().parents[1]
rng=random.Random(447)
special=[0,1,0x7fffff,0x800000,0x800001,0x3f800000,0x3f800001,0x7f7fffff,0x17800000]
special+=[n|0x80000000 for n in special]
pairs=[(x,y) for x in special for y in special]
def finite():
    return rng.randrange(0x7f800000)|(rng.getrandbits(1)<<31)
pairs.extend((finite(),finite()) for _ in range(4096-len(pairs)))
assert fp(0x3f800000,0x97800000,False)==0x3f7fffff
local=Path.home()/'.local/share/ece447-tools/usr'
tools=local/'bin' if (local/'bin/iverilog').exists() else Path()
ivl=local/'lib/x86_64-linux-gnu/ivl'
with tempfile.TemporaryDirectory() as tmp:
    work=Path(tmp)
    with (work/'vectors.txt').open('w') as f:
        for a,b in pairs:
            for op in [0,1]:print(f'{a:x} {b:x} {op} {fp(a,b,op):x}',file=f)
    (work/'test.sv').write_text('''module test;
`include "fp.vh"
reg [31:0] a,b,expected,actual;
reg op;
integer fd,i;
initial begin
  fd=$fopen("vectors.txt","r");
  for(i=0;i<8192;i=i+1) begin
    if($fscanf(fd,"%h %h %d %h",a,b,op,expected)!=4) $fatal(1,"Input error");
    actual=fp_calc(a,b,op);
    if(actual!==expected) $fatal(1,"a=%h b=%h mul=%b expected=%h got=%h",a,b,op,expected,actual);
  end
  $display("PASS 8192 finite floating-point operations (4096 additions and 4096 multiplications)");
end
endmodule
''')
    subprocess.run([str(tools/'iverilog'),*(['-B',str(ivl)] if tools.is_absolute() else []),
                    '-g2012','-I',str(ROOT/'rtl'),'-o','sim','test.sv'],cwd=work,check=True)
    subprocess.run([str(tools/'vvp'),*(['-M',str(ivl)] if tools.is_absolute() else []),'sim'],cwd=work,check=True)
