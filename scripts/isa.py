"""Assembler and sequential golden model. PC is a word index in traces."""
from pathlib import Path
import re,struct
OPS='NOP ADD SUB AND OR SLL SRL ADDI MUL FADD FMUL LOAD STORE BEQ BGEZ J HALT BLE BLT MULI MOV'.split()
MASK=0xffffffff
def signed(n): return (n ^ (1<<31))-(1<<31)
def bits(f): return struct.unpack('>I',struct.pack('>f',f))[0]
def real(n): return struct.unpack('>f',struct.pack('>I',n))[0]
def reg(s):
    if not re.fullmatch(r'[rf]\d+',s): raise ValueError(s)
    n=int(s[1:])
    if n >= (16 if s[0]=='f' else 32): raise ValueError(s)
    return n+(32 if s[0]=='f' else 0)
def imm(n,size):
    if not -(1<<(size-1)) <= n < (1<<(size-1)): raise ValueError(n)
    return n&((1<<size)-1)
def assemble(src):
    labels={}; lines=[]; regs=[0]*48; mem=[0]*256
    for line in src.splitlines():
        line=line.split('#')[0].strip()
        if not line: continue
        if ':' in line:
            lab,line=line.split(':',1)
            if lab in labels: raise ValueError(lab)
            labels[lab]=len(lines); line=line.strip()
            if not line:continue
        t=line.replace(',',' ').split()
        if t[0]=='.reg':regs[reg(t[1])]=int(t[2],0)&MASK
        elif t[0]=='.mem':
            a=int(t[1]); assert 0<=a and a+len(t)-2<=256
            for i,x in enumerate(t[2:]):mem[a+i]=int(x,0)&MASK
        else:lines.append(t)
    code=[]; decoded=[]
    for pc,(op,*args) in enumerate(lines):
        d=a=b=63; k=0
        if op in ('ADD','SUB','AND','OR','SLL','SRL','MUL','FADD','FMUL'):
            d,a,b=map(reg,args)
        elif op in ('ADDI','MULI','LOAD'):
            d,a=map(reg,args[:2]);k=int(args[2],0)
        elif op=='MOV':d,a=map(reg,args)
        elif op=='STORE':b,a=map(reg,args[:2]);k=int(args[2],0)
        elif op in ('BEQ','BLT','BLE'):
            a,b=map(reg,args[:2]);k=labels[args[2]]-pc-1
        elif op=='BGEZ':a=reg(args[0]);k=labels[args[1]]-pc-1
        elif op=='J':k=labels[args[0]]-pc-1
        elif op not in ('NOP','HALT'):raise ValueError(op)
        w=OPS.index(op)<<26 | d<<20 | a<<14 | b<<8 | imm(k,8)
        code.append(w);decoded.append((op,d,a,b,k))
    assert 0<len(code)<=512
    return code,decoded,regs,mem

def fp(x,y,mul):
    # Use exact integer multiples of 2**-149. Even a very small negative
    # addend can change the last retained bit under truncation toward zero.
    def units(word):
        e=(word>>23)&255
        if not e:return 0
        significand=(1<<23)|(word&0x7fffff)
        return (-significand if word>>31 else significand)<<(e-1)
    a,b=units(x),units(y)
    z=a*b if mul else a+b
    length=abs(z).bit_length()
    exponent=length-1-(298 if mul else 149)
    if exponent < -126:return 0
    sign=int(z<0)<<31
    if exponent>127:return sign|0x7f7fffff
    return sign|((exponent+127)<<23)|((abs(z)>>(length-24))&0x7fffff)

def golden(instructions,initial,data):
    r=initial.copy(); mem=data.copy(); trace=[]; pc=0
    for _ in range(12000):
        assert 0<=pc<len(instructions),pc
        op,d,a,b,k=instructions[pc]
        x=r[a] if a!=63 else 0; y=r[b] if b!=63 else 0
        nxt=pc+1; v=0; addr=0
        if op=='ADD':v=x+y
        elif op=='SUB':v=x-y
        elif op=='AND':v=x&y
        elif op=='OR':v=x|y
        elif op=='SLL':v=x<<(y&31)
        elif op=='SRL':v=x>>(y&31)
        elif op=='MUL':v=x*y
        elif op=='MULI':v=x*k
        elif op=='MOV':v=x
        elif op=='ADDI':v=x+k
        elif op in ('FADD','FMUL'):v=fp(x,y,op=='FMUL')
        elif op in ('LOAD','STORE'):
            addr=(x+k)&MASK;assert addr%4==0 and addr<1024
            if op=='LOAD':v=mem[addr//4]
            else:v=y;mem[addr//4]=v
        elif op in ('BEQ','BLT','BLE','BGEZ','J'):
            if {'BEQ':x==y,'BLT':signed(x)<signed(y),'BLE':signed(x)<=signed(y),
                'BGEZ':signed(x)>=0,'J':True}[op]:nxt+=k
        elif op not in ('NOP','HALT'):raise ValueError(op)
        v &= MASK
        if d!=63:r[d]=v
        trace.append((pc,d,v,addr))
        if op=='HALT':return trace,r,mem
        pc=nxt
    raise ValueError("Reference timed out")

def dependencies(decoded):
    for j,(_,d,a,b,_) in enumerate(decoded):
        for i,(_,p,x,y,_) in enumerate(decoded[:j]):
            # Only the last definition reaches a read, e.g. B02 I4 -> I7.
            if p!=63 and p in (a,b) and all(t[1]!=p for t in decoded[i+1:j]):
                yield i+1,j+1,'RAW',p
            if d!=63 and d in (x,y):yield i+1,j+1,'WAR',d
            if d!=63 and d==p:yield i+1,j+1,'WAW',d
