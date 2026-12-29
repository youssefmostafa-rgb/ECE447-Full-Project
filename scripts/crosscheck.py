"""Optional independent Verilator check of all 22 fixed workloads in four modes."""
from pathlib import Path
import os,shutil,tempfile,subprocess,csv
root=Path(__file__).resolve().parents[1]
os.chdir(root)
with open('results/metrics.csv') as f:
    stats={(r['program'],r['mode']):r for r in csv.DictReader(f)}
def check(mode,case,output):
    row=stats[case,mode]
    vals=list(map(int,output.split()[1:]))
    keys=['cycles','committed','data_stalls','resource_stalls','branch_stalls','branch_flushes']
    assert vals[:6]==[int(row[k]) for k in keys],(case,mode,output)
    assert [round(n/vals[0],4) for n in vals[6:]]==[float(row[k]) for k in ('int0','int1','int2','int3','fp','lsu')]
def verify(log):
    seen=set()
    for s in log.splitlines():
        mode,name,output=s.split(' ',2)
        assert output.startswith('PASS ') and (mode,name) not in seen
        check(mode,name,output);seen.add((mode,name))
    assert seen=={(m,p.stem) for m in 'SABC' for p in Path('programs').glob('*.asm')}
    print(len(seen),'Verilator runs match Icarus')
if __name__=='__main__':
    local=Path.home()/'.local/share/ece447-tools/usr'
    tool='verilator'
    if (local/'bin/verilator_bin').exists():
        os.environ['VERILATOR_ROOT']=str(local/'share/verilator')
        tool=str(local/'bin/verilator_bin')
    lines=[]
    with tempfile.TemporaryDirectory(prefix='ece447-') as tmp:
        for folder in ('rtl','tb','images'):shutil.copytree(folder,Path(tmp)/folder)
        for short in [0,1]:
            for m in 'CABS':
                defs=['-DPOLICY='+str('SABC'.index(m)),'-DSHORT='+str(short)]
                if m=='S':defs+=['-DSCALAR']
                source='scalar' if m=='S' else 'superscalar'
                obj='obj_'+m+str(short)
                subprocess.run([tool,'--binary','--timing','-Wno-fatal','--top-module','core_tb','-Irtl','-Itb','-j','2','--Mdir',obj,*defs,'rtl/'+source+'.v','tb/core_tb.sv'],cwd=tmp,check=True,timeout=240)
                for image in sorted(Path('images').glob('*.hex')):
                    if (image.stem in ('B01','B02'))!=bool(short):continue
                    output=subprocess.check_output([obj+'/Vcore_tb','+image='+str(image)],cwd=tmp,text=True,timeout=30)
                    result=next(l for l in output.splitlines() if l.startswith('PASS '))
                    lines.append(f'{m} {image.stem} {result}')
    log='\n'.join(lines)+'\n';verify(log)
    Path('results/verilator.txt').write_text(log)
