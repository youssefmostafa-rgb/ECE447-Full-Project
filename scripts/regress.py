"""Compile from source, build independent vectors, run and audit retirement."""
import argparse,csv,os,random,subprocess,sys,shutil
from pathlib import Path
from isa import *
ROOT=Path(__file__).resolve().parents[1]
BUILD=ROOT/'build'; RESULTS=ROOT/'results'; IMAGES=ROOT/'images'
def run(cmd,cwd):
    s=subprocess.run(list(map(str,cmd)),cwd=cwd,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=90)
    if s.returncode:raise RuntimeError(f"{cmd}\n{s.stdout}")
    return s.stdout
def write_csv(p,rows):
    with p.open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=rows[0].keys());w.writeheader();w.writerows(rows)
def randprog(seed):
    rand=random.Random(seed);lines=['.reg r1 17','.reg r2 23','.reg r3 1']
    for i in range(45):
        op=rand.choice('ADD SUB MUL AND OR ADDI MULI SLL SRL LOAD STORE BLT'.split())
        d,a,b=[rand.randrange(1,12) for _ in range(3)]
        if op in ('LOAD','STORE'):lines.append(f'{op} r{d} r0 {4*rand.randrange(8)}')
        elif op in ('ADDI','MULI'):lines.append(f'{op} r{d} r{a} {rand.randrange(-40,40)}')
        elif op=='BLT':lines += [f'BLT r{a} r{b} skip{i}',f'ADDI r{d} r{d} 3',f'skip{i}: NOP']
        else:lines.append(f'{op} r{d} r{a} r{b}')
    return '\n'.join(lines+['HALT'])
def image(name,source):
    code,ins,rf,mem=assemble(source);trace,r,m=golden(ins,rf,mem)
    if name=='B01': assert r[12]==bits(15.75) and r[20]==0x40000007
    if name=='B02':assert [r[i] for i in [0,6,7,8]]==[71,24,12,11]
    if name=='B03':
        expected=mem[:];swaps=0
        for i in range(7):
            if signed(expected[i])>signed(expected[i+1]):
                expected[i],expected[i+1]=expected[i+1],expected[i];swaps+=1
        assert m==expected and r[5]==swaps
    if name in ('B04','B05','B06'):assert m==mem[:1]+[(x+7)&MASK for x in mem[1:65]]+mem[65:]
    if name=='D02':assert m[0]==14 and r[2]==14
    if name in ('B01','B02'):
        write_csv(RESULTS/(name+'-dependencies.csv'),[dict(older=i,younger=j,hazard=h,register='R'+str(k)) for i,j,h,k in dependencies(ins)])
    words=[len(trace)]+code+[0x43ffff00]*(512-len(code))+mem+rf+m+r+[v for row in trace for v in row]
    dest=(BUILD if name.startswith('R') else IMAGES)/(name+'.hex')
    dest.write_text(''.join(f'{w:08x}\n' for w in words))
    return dest

def compile_core(mode,short,win,width,rename):
    ivl=os.getenv('ECE_IVL')
    exe=BUILD/f'{mode}-{short}-{win}-{width}-{rename}.vvp'
    defs=['-DSCALAR'] if mode=='S' else [f'-DPOLICY={"SABC".index(mode)}']
    args=['iverilog']+(['-B',ivl] if ivl else [])+['-g2012','-Wall','-Irtl','-Itb','-s','core_tb','-o',exe]
    args+=defs+[f'-DSHORT={short}',f'-DWIN={win}',f'-DWIDTH={width}',f'-DREN={rename}']
    args+=['rtl/scalar.v' if mode=='S' else 'rtl/superscalar.v','tb/core_tb.sv']
    output=run(args,ROOT)
    if output:print(output)
    return exe
def simulate(name,img,mode,short,win,width,rename,label,wave):
    key=(mode,short,win,width,rename)
    if key not in binaries:binaries[key]=compile_core(*key)
    ivl=os.getenv('ECE_IVL')
    args=['vvp']+(['-M',ivl] if ivl else [])+[binaries[key],'+image='+img.name]
    if img.parent!=BUILD:shutil.copyfile(img,BUILD/img.name)
    if wave:args+=['+wave']
    log=run(args,BUILD)
    line=next((s for s in log.splitlines() if s.startswith('PASS ')),None)
    if not line: raise RuntimeError(log)
    cyc,count,data,res,penalty,br,*busy=map(int,line.split()[1:])
    assert penalty+data+res<=cyc and penalty==br*(2 if mode=='S' else 3)
    assert count<=cyc*width and all(b<=cyc for b in busy)
    tag=name+'-'+label
    with (BUILD/'cycles.csv').open() as f:rows=[{k:int(v) for k,v in row.items()} for row in csv.DictReader(f)]
    assert len(rows)==cyc and sum(bool(r[f'commit{i}']) for r in rows for i in range(4))==count
    if not name.startswith('R'):shutil.copyfile(BUILD/'cycles.csv',RESULTS/'traces'/(tag+'.csv'))
    if wave:
        # Keep the original simulator timeline. For the demo, also rebase
        # timestamps at the end of program loading and omit the state scan.
        raw=BUILD/'trace.vcd'
        shutil.copyfile(raw,RESULTS/'waves'/(tag+'.vcd'))
        with (RESULTS/'waves'/(tag+'-demo.vcd')).open('w') as f:
            start=None
            for text in raw.read_text().splitlines():
                if text.startswith('#'):
                    stamp=int(text[1:])
                    if start is None:start=stamp
                    if stamp-start>cyc*10000:break
                    text='#'+str(stamp-start)
                print(text,file=f)
    def stream(kind):return [r[kind+str(i)] for r in rows for i in range(4) if r[kind+str(i)]]
    commits=stream('commit');issue=stream('issue');done=stream('done')
    assert commits==sorted(set(commits))
    if mode!='C':assert issue==sorted(set(issue))
    if mode in ('S','A'):assert done==sorted(set(done))
    if name=='D01' and mode!='S':assert any(r['issue1'] for r in rows)
    if name=='D03':assert data
    if name=='D08':assert br==1
    if name=='D11' and mode in ('B','C'):assert done.index(2)<done.index(1)
    if name=='D11' and mode=='C':assert issue.index(4)<issue.index(3)
    if name=='B02' and mode=='C' and rename:
        tags={r[f'issue{i}']:(r[f'a{i}'],r[f'b{i}'],r[f'd{i}']) for r in rows for i in range(width) if r[f'issue{i}']}
        assert tags[2][2]!=tags[4][2] and tags[3][1]==tags[2][2] and tags[7][1]==tags[4][2]
        assert tags[3][0]!=tags[8][2] and issue.index(4)<issue.index(3)
    if name in ('D06','D07') and mode!='S':assert res
    return dict(program=name,mode=label,cycles=cyc,committed=count,CPI=round(cyc/count,4),IPC=round(count/cyc,4),
        speedup=0,data_stalls=data,resource_stalls=res,branch_stalls=penalty,branch_flushes=br,
        **{u:round(v/cyc,4) for u,v in zip(['int0','int1','int2','int3','fp','lsu'],busy)})
binaries={}
def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--all',action='store_true',help='Run the full regression (default)')
    parser.add_argument('--scalar',action='store_true')
    parser.add_argument('--case');parser.add_argument('--random',type=int,default=12)
    parser.add_argument('--waves',action='store_true')
    args=parser.parse_args()
    global RESULTS
    if args.scalar or args.case:RESULTS=BUILD/'focused'
    for p in (BUILD,RESULTS/'waves',RESULTS/'traces',IMAGES):p.mkdir(exist_ok=True,parents=True)
    sources={p.stem:p.read_text() for p in sorted((ROOT/'programs').glob('*.asm'))}
    assert all(f'{prefix}{i:02}' in sources for prefix,n in [('B',6),('D',12)] for i in range(1,n+1))
    sources.update({f'R{i:02}':randprog(i) for i in range(args.random)})
    if args.case:sources={args.case:sources[args.case]}
    metrics=[]
    for name,source in sources.items():
        img=image(name,source);short=int(name in ('B01','B02'))
        configs=[(m,8,1 if m=='S' else 2,1,m) for m in ('S' if args.scalar else 'SABC')]
        if not args.scalar and (name.startswith('B') or name=='D13'):
            configs += [('C',w,2,1,'Cwin'+str(w)) for w in [4,16]]
            if name=='B02':configs+=[('C',8,w,ren,f'C{w}x-ren{ren}') for w in [2,4] for ren in [0,1]]
        print(name,end=' ',flush=True)
        for mode,win,width,ren,label in configs:
            wave=args.waves or (name in ('B01','B02','D11') and label in 'SABC') or (name=='D08' and label=='C')
            row=simulate(name,img,mode,short,win,width,ren,label,wave)
            if mode=='S':scalar=row['cycles']
            row['speedup']=round(scalar/row['cycles'],4);metrics.append(row)
            print(f"{label}={row['cycles']}",end=' ',flush=True)
        print()
    write_csv(RESULTS/'metrics.csv',metrics)
    print('PASS',len(metrics),'RTL runs, ordered retirements and all 304 state words compared per run.')
if __name__=='__main__':main()
