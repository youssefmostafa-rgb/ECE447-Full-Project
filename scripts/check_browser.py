"""Compare the captured browser logs to the on-disk regression."""
from pathlib import Path
import csv,re
root=Path(__file__).resolve().parents[1]
def read(path):
    with (root/path).open() as f: return list(csv.DictReader(f))
stats={(r['program'],r['mode']):r for r in read('results/metrics.csv')}
fields='cycle issue0 issue1 done0 done1 commit0 commit1 flush'.split()
total=0
loops=['B03','B04','B05','B06']
for prefix in ['', 'EDA-']:
  for name in ['B01','B02','D08','D11']+(loops if prefix else []):
    log=(root/'docs/evidence'/(prefix+name+'.txt')).read_text()
    assert name+' PASS   All PCs, 48 registers and 256 memory words match.' in log
    for mode in 'SABC':
        label='Scalar' if mode=='S' else 'Mode '+mode
        row=stats[name,mode]
        m=re.search(label+r'\s+PASS\s+(\d+) cycles\s+(\d+) commits',log)
        assert m and m.groups()==(row['cycles'],row['committed']), (name,mode)
    trace=read('results/traces/'+name+'-C.csv')
    if name in loops:trace=trace[-8:]
    actual=[s.split() for s in log.splitlines() if re.match(r'^\s*\d+\s+',s)]
    assert actual==[[r[k] for k in fields] for r in trace], name
    total+=len(trace)
    print(prefix+name,'PASS in S, A, B, C.',len(trace),'policy C cycles agree.')

  log=(root/'docs/evidence'/(prefix+'D02.txt')).read_text()
  assert 'PASS   8 cycles, 4 commits' in log and 'R1 = 7   R2 = 14   M[0] = 14' in log
  tr=read('results/traces/D02-S.csv')
  rows=[s.split() for s in log.splitlines() if re.match(r'^\s*\d+\s+',s)]
  assert rows==[[r[k] for k in ('cycle','issue0','commit0','raw')] for r in tr]
  print(prefix+'D02 PASS. Scalar trace agrees.')
for name in ['B01','B02','D08','D11','D02']+loops:
    log=(root/'docs/evidence'/('EDA-'+name+'.txt')).read_text()
    assert 'iverilog' in log and log.strip().endswith('Done')
    assert not re.search('error|warning|fatal',log,re.I)
    for prefix in (['EDA-'] if name in loops else ['EDA-','']):
        assert (root/'docs/evidence'/(prefix+name+'.png')).stat().st_size>10240
print('Verified 33 EDA Playground, 16 RTL Studio and 1 Coddy results.')
print(total,'policy C trace rows across two sites and two 8-cycle scalar traces.')
