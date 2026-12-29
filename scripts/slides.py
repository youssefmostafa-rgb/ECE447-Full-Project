"""Editable presentation with speaker notes, built from the test metrics."""
from pptx import Presentation
from pptx.util import Inches,Pt
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR,MSO_AUTO_SIZE
from pptx.dml.color import RGBColor
import csv,os
from pathlib import Path
os.chdir(Path(__file__).resolve().parents[1])
def read(path):
    with open(path,encoding='utf-8-sig') as f:return list(csv.DictReader(f))
metrics=read('results/metrics.csv')
M={(r['program'],r['mode']):r for r in metrics}
assert len(M)==154
roster=read('team.csv') if Path('team.csv').exists() else []
ink,teal,rust,muted,mint,pale,wh,grey=['172C42','08796F','C75432','486779','E4F1EF','F0F4F6','FFFFFF','ADBDC5']
p=Presentation();p.slide_width=Inches(13.333);p.slide_height=Inches(7.5)
p.core_properties.title='A dual-issue superscalar processor'
p.core_properties.author='ECE447 | Fall 2026'
def rect(x,y,w,h,col,kind=MSO_SHAPE.RECTANGLE):
    shape=s.shapes.add_shape(kind,Inches(x), Inches(y), Inches(w), Inches(h))
    shape.fill.solid();shape.fill.fore_color.rgb=RGBColor.from_string(col);shape.line.fill.background()
    shape.shadow.inherit=False
def txt(x,y,w,h,v,n=20,col=ink,b=False,center=False):
    z=s.shapes.add_textbox(Inches(x),Inches(y),Inches(w),Inches(h))
    f=z.text_frame;f.clear();f.auto_size=MSO_AUTO_SIZE.NONE;f.word_wrap=True
    f.margin_bottom=f.margin_top=f.margin_left=f.margin_right=0
    f.vertical_anchor=MSO_ANCHOR.MIDDLE
    a=f.paragraphs[0];a.alignment=PP_ALIGN.CENTER if center else PP_ALIGN.LEFT
    a.font.name='Calibri';a.font.size=Pt(n);a.font.bold=b;a.font.color.rgb=RGBColor.from_string(col);a.text=str(v)
def slide(k,title,notes):
    global s
    s=p.slides.add_slide(p.slide_layouts[6]);s.notes_slide.notes_text_frame.text=notes
    rect(0,0,13.333,.085,teal)
    txt(.64,.31,11,.3,k.upper(),13,teal,True)
    txt(.63,.76,12,.73,title,32,ink,True)
    rect(.66,6.96,12,.012,grey)
    txt(.66,7.03,10,.25,'NILE UNIVERSITY     /     ECE447     /     FALL 2026',11,muted,True)
    txt(12.14,7.03,.5,.25,str(len(p.slides)).zfill(2),11,teal,True,True)
def takeaway(msg):
    rect(.66,5.93,12,.77,mint);rect(.66,5.93,.06,.77,teal)
    txt(.89,5.96,11.52,.69,msg,17,ink,True)
def grid(x,y,width,h,headers,rows,proportions=None,sz=17):
    weights=proportions or [1]*len(headers)
    for i,r in enumerate([headers]+rows):
        rect(x,y,width,h-.01,ink if not i else pale if i%2 else wh)
        a=x
        for j,t in enumerate(r):
            w=width*weights[j]/sum(weights)
            txt(a+.09,y,w-.17,h,t,sz,wh if not i else teal if not j else ink,j==0 or i==0)
            a+=w
        y+=h
s=p.slides.add_slide(p.slide_layouts[6])
s.notes_slide.notes_text_frame.text='0:00–0:45  Introduce the team and the design question. All comparisons count processor cycles under equal clock assumptions.'
rect(0,0,13.333,7.5,ink);s.shapes.add_picture('docs/evidence/nile.png',Inches(11.32),Inches(.52),width=Inches(1.23));rect(.75,.65,1.1,.08,rust)
txt(.75,.95,11,.45,'NILE UNIVERSITY     /     ADVANCED COMPUTER ARCHITECTURE',16,wh,True)
txt(.73,1.78,12,1.78,'A dual-issue\nsuperscalar processor',50,wh,True)
txt(.75,3.94,12,.65,'How much does dual issue save on the mixed arithmetic test?',26,wh)
for i,(lab,cnt) in enumerate([('Scalar',17),('Two-way',12)]):
    txt(.76,4.99+.53*i,1.52,.42,lab,16,wh,True)
    for k in range(cnt):rect(2.34+k*.41,5.03+.53*i,.36,.3,grey if i==0 else '4ED0B7')
    txt(2.4+cnt*.41,4.96+.53*i,2,.44,str(cnt)+' cycles',16,wh,True)
txt(.76,6.6,12,.55,'   •   '.join(r['name']+'  /  '+r['id'] for r in roster) if roster else 'ECE447     /     FALL 2026     /     DR. IBRAHIM QAMAR',14,wh,True)
slide('01    /    Design goals','One instruction stream, four implementations','0:45–2:00  Explain the five scalar stages, forwarding and the load-use bubble. Every architecture sees the same instruction words and initial memory.')
for j,t in enumerate(['Fetch','Decode','Execute','Memory','Write back']):
    x=.68+2.43*j
    rect(x,1.95,2.2,.81,ink if j!=2 else teal);txt(x,1.95,2.2,.81,t,18,wh,True,True)
grid(.68,3.15,11.96,.56,['Policy','Issue','Completion','Commit'],[['A','In order','In order','In order'],['B','In order','Out of order','In order'],['C','Oldest ready','Out of order','In order']],[1,2,2,2])
takeaway('All four builds must retire the same instruction stream and produce the same final state.')
slide('02    /    Microarchitecture','Two issue slots share four functional units','2:00–3:30  Decode a pair. Explain a same-pair RAW hazard, structural conflicts and forwarding. A store updates memory only at retirement. A taken branch restores the committed map.')
for i,(label,desc) in enumerate([('Fetch ×2','Predict not taken'),('Dispatch','Decode and rename'),('Issue window','Select up to two')]):
    x=.68+i*4.13
    rect(x,1.75,3.7,.99,ink);txt(x,1.8,3.7,.45,label,21,wh,True,True);txt(x,2.23,3.7,.39,desc,15,wh,False,True)
    if i<2:rect(x+3.74,2.11,.33,.24,teal,MSO_SHAPE.RIGHT_ARROW)
rect(6.46,2.82,.35,.39,teal,MSO_SHAPE.DOWN_ARROW)
for i,label in enumerate(['Integer ALU 0','Integer ALU 1','FP add / multiply','Load / store']):
    rect(.68+i*3.04,3.31,2.84,.8,teal);txt(.68+i*3.04,3.31,2.84,.8,label,17,wh,True,True)
rect(6.46,4.2,.35,.39,teal,MSO_SHAPE.DOWN_ARROW)
rect(.68,4.7,11.96,.8,ink);txt(.68,4.7,11.96,.8,'Completion   →   16-entry reorder buffer   →   Ordered architectural updates',20,wh,True,True)
takeaway('A single memory port limits parallel loads, even when the two integer units are free.')
slide('03    /    Register renaming','Two writes to R7 need two physical destinations','3:30–5:00  Sheet Q2. I2 writes P49, I4 writes P51. I3 consumes P49 and I7 P51. The old R0 also survives the early write by I8. Explain why a true dependency remains.')
grid(.68,1.86,7.5,.61,['Instruction','Reads','Writes'],[['I2   R7 ← R5 + 1','P48','P49'],['I4   R7 ← R3 × 2','P3','P51'],['I3   R8 ← R0 + R7','P0, P49','P50'],['I7   R6 ← R12 + R7','P53, P51','P54']],[2.1,1.3,1])
txt(8.72,1.95,3.5,.55,'FOUR-ALU STUDY',15,teal,True)
txt(8.66,2.54,3.8,1.05,'9 → 8',46,ink,True)
txt(8.72,3.64,3.6,1.25,'cycles with renaming enabled for the sheet’s eight instructions and HALT.',18,muted)
takeaway('On the two-way processor both versions took 10 cycles. Renaming changed the schedule.')
slide('04    /    Verification','Each retirement is checked against a Python model','5:00–6:00  Describe how the assembler feeds words to RTL while the reference executes decoded program operations. Show the 304 final words and the physical tag accounting invariant.')
for i,(metric,desc) in enumerate([('154','Local and online runs'),('48','register words'),('256','data words')]):
    x=.72+i*4.1
    txt(x,1.72,3.68,1.02,metric,45,teal,True)
    txt(x,2.77,3.7,.53,desc,21,ink,True)
grid(.68,3.64,11.98,.49,['Coverage','Base','Additional checks'],[['Course and directed','76 runs','Six course workloads and 13 directed cases'],['Unit and random','60 runs','Three unit programs and 12 random seeds'],['Parameter studies','18 runs','Window size, width and rename switches']],[2,1.4,4],16)
takeaway('88 runs also matched Verilator. A separate test checked 8,192 FP operations against exact arithmetic.')
slide('05    /    Live simulation','Watch instruction 2 finish before instruction 1','6:00–8:30  Run run.cmd --case D11 --waves, then waves.cmd D11-C. Inspect clocks 3, 4, 8 and 9. Switch to D11-A and show that I2 waits. Use the verified local simulator during the demo. Return here to explain the trace.')
txt(.68,1.7,11.9,.52,'D11   /   policy C   /   dynamic instruction IDs by cycle',19,teal,True)
tr=read('results/traces/D11-C.csv')
for j,r in enumerate(tr):
    x=2.58+.77*j;txt(x,2.45,.74,.42,j+1,15,muted,True,True)
    for i,(label,key,col) in enumerate([('Issue','issue',teal),('Complete','done',rust),('Commit','commit',ink)]):
        y=2.94+i*.65
        if j==0:txt(.68,y,1.8,.58,label,18,ink,True)
        ids=' '.join(r[key+str(t)] for t in range(2) if r[key+str(t)]!='0')
        rect(x,y,.74,.59,col if ids else pale)
        if ids:txt(x,y,.74,.59,ids,15,wh,True,True)
txt(.69,5.09,12,.49,'I1 multiplies two floats. I2 adds an immediate. I3 waits for I1, while I4 starts early.',17,muted)
takeaway('I2 completes at cycle 4. It commits with I1 at cycle 9, in program order.')

# Screenshots are embedded, so the audience can zoom without an internet connection.
from PIL import Image
def shot(name,x,y,w,crop=(0,0,1,1)):
    path='docs/evidence/'+name+'.png'
    with Image.open(path) as im:iw,ih=im.size
    a,b,d,e=crop
    height=w*(e-b)*ih/((d-a)*iw)
    q=s.shapes.add_picture(path,Inches(x), Inches(y), Inches(w), Inches(height))
    q.crop_left=a;q.crop_top=b;q.crop_right=1-d;q.crop_bottom=1-e
    q.name=name+' simulation capture'
    return height
cases=[
('D02','Forwarding supplies both inputs to the ADD','8 cycles','The ADD uses 7 twice before the first write-back. STORE consumes 14 on the next cycle.','R1 = 7    •    R2 = 14    •    Memory[0] = 14','8:30–8:45  Point to the bypass pulse for the ADD and STORE. The online test also verifies four committed instructions.'),
('B01','The second lane starts a ready FP operation','17 → 12 cycles','At cycle 6, I6 and I8 start together. The floating-point unit already has both inputs to I8.','All 13 instructions retire in order, including HALT.','8:45–9:00  Show the policy C issue slots. A and B wait for I7, but still finish in the same 12 cycles as C.'),
('B02','Two physical tags preserve both versions of R7','P49 and P51','I2 and I4 issue at cycle 4. The tag lanes show 31 and 33 in hexadecimal. I3 still reads the older value.','Two-way C takes 10 cycles. The four-ALU study is a separate run.','9:00–9:20  Distinguish the two-way run here from the earlier four-way study. Point out I3 and I7 as consumers of different R7 versions.'),
('D11','I2 finishes five cycles before it retires','Cycle 4 → 9','The done lane shows I2 while the issue lane shows I4. I3 waits until cycle 8 for the product of I1.','The commit lanes show I1 and I2 together at cycle 9.','9:20–9:40  Connect the live trace to the browser replay. Compare issue, done and retire IDs vertically at cycle 4.'),
('D08','A taken branch cancels a younger store','Flush at cycle 5','I2 computed a store of 77. The older branch redirects execution before the store or the wrong HALT can retire.','Only I1, I4 and I5 commit. Memory word 0 remains zero.','9:40–10:00  Point to the single flush pulse. The golden state also checks R2 = 78. Wrong-path results never become visible.')]
for case,title,key,body,conclusion,speech in cases:
    slide('05    /    Online simulation    /    '+case,title,speech+' The screenshot on the left is EDA Playground with Icarus Verilog 12.0. The original images and logs are in docs/evidence.')
    shot('EDA-'+case,.64,1.63,5.31,(0,0,.877,.965))
    if case=='D02':
        shot('D02-wave',6.45,1.63,2.62,(.67,.227,.977,.565))
        shot('D02',9.53,1.63,2.28,(.67,.227,.977,.624))
        service='CODDY VERILOG PLAYGROUND'
    else:
        shot(case,6.24,1.68,6.39,(.077,.075,1,.312))
        service='RTL STUDIO    /    POLICY C'
    txt(.67,6.45,5.2,.31,'EDA PLAYGROUND     /     ICARUS VERILOG 12.0',12,muted,True)
    txt(6.28,3.68,6.22,.26,service,12,muted,True)
    txt(6.25,3.96,6.25,.61,key,29,teal,True)
    txt(6.28,4.65,6.23,1.08,body,17,ink)
    rect(6.24,5.92,6.39,.85,mint)
    txt(6.42,5.93,6.04,.79,conclusion,16,ink,True)

slide('05    /    EDA Playground','All four loop programs passed on every core','10:00–10:25  Each capture shows a different program. Every run checks every committed PC and the full final state. The scalar baseline wins on each array loop. Use the following charts to explain why.')
for j,(case,title) in enumerate(zip(['B03','B04','B05','B06'],['Bubble-sort pass','Plain array loop','Array unrolled ×2','Array unrolled ×4'])):
    x=.69+(j%2)*6.14;y=1.59+(j//2)*2.12
    txt(x,y,5.72,.4,case+'    /    '+title,17,teal,True)
    shot('EDA-'+case,x,y+.48,5.23,(.157,.715,.52,.805))
takeaway('The array benchmarks check all 64 updated words and verify that both guard words are intact.')
slide('06    /    Measured performance','Two-way issue helps the short programs most','10:25–11:15  Explain equal-clock speedup and how HALT and pipeline fill affect small tests. All comparisons use the corresponding scalar program as the baseline.')
rows=[]
for i,lab in enumerate(['Mixed 12','Rename 8','Bubble pass','Array, plain','Array, unroll 2','Array, unroll 4'],1):
    b=f'B{i:02}';rows.append([lab]+[M[b,m]['cycles'] for m in 'SABC']+[f"{float(M[b,'C']['speedup']):.2f}×"])
grid(.67,1.79,12,.54,['Program','Scalar','A','B','C','C speedup'],rows,[2,1.2,1,1,1,1.4],17)
takeaway('With the same assumed clock period, a ratio below 1 means the scalar core finishes sooner.')
slide('07    /    Loop unrolling','Fewer branches cut the cost of the array loop','11:15–12:30  Compare array variants in policy C. These runs execute the same 64 updates. The lower branch count improves performance even though the LSU becomes busier.')
for i,(lab,cycles,flush) in enumerate([('Plain loop',577,63),('Unroll ×2',353,31),('Unroll ×4',289,15)]):
    y=2.03+i*1.18
    txt(.7,y,1.75,.62,lab,18,ink,True)
    width=cycles/577*6.8
    rect(2.52,y,width,.62,teal if i else ink)
    txt(2.6,y,width-.2,.62,str(cycles)+' cycles',18,wh,True)
    txt(9.77,y,2.8,.62,str(flush)+' redirects',18,muted)
takeaway('The unrolled ×4 program spends 66% of cycles using the single load/store unit.')
slide('08    /    Engineering limits','A wider window needs independent work','12:30–13:45  D13 has a long floating-point chain and younger integer operations. Explain the 4/8/16 study and why the six course programs show no cycle reduction.')
grid(.67,1.83,12,.68,['Window','Mixed 12','Rename 8','Plain array','FP stress D13'],[['4 entries','12','10','577','27'],['8 entries','12','10','577','26'],['16 entries','12','10','577','26']],[1.3,1.3,1.3,1.4,1.65],18)
txt(.7,4.85,11.85,.72,'The stress case exposes younger integer work behind blocked FP instructions. Enlarging the window beyond eight entries saves no further cycles.',18,muted)
takeaway('A larger search adds selection logic. Timing and area still need hardware measurements.')
slide('09    /    Conclusion','The critical path decides the benefit','13:45–15:00  Finish the timed presentation on this slide. Use the three appendix slides only during questions. Summarize the measured findings and invite questions. Mention the simplified floating-point format, conservative memory ordering and tool disclosure. For discussion, explain one change that could improve loop throughput.')
for i,(t,desc) in enumerate([('Independent arithmetic','Two issue lanes reduced the mixed program from 17 cycles to 12.'),('Precise recovery','Retiring branches keeps recovery simple but adds a three-cycle refill.'),('Next experiment','Resolve branches earlier and test whether the extra hardware saves cycles.')]):
    y=1.82+i*1.26
    txt(.7,y,3.75,.78,t,20,teal,True);txt(4.65,y,7.81,.78,desc,19,ink)
txt(.73,5.72,11.84,.94,'Course sources   /   I. Qamar, Superscalar & VLIW Sheet Q1–Q2 and lecture 4, slides 20–25.\nSimulated with Icarus Verilog and Verilator. AI assistance with implementation, testing and documentation is described in the report.',14,muted)
def group_shot(name,x,y,w):
    log=Path('docs/evidence/EDA-'+name+'.txt').read_text().strip().splitlines()
    assert name+' PASS ' in '\n'.join(log)
    shot('EDA-'+name,x,y,w,(.157,.497,.568,(538+18.65*(len(log)-1))/1080))
slide('Appendix   /   EDA Playground','All 40 benchmark configurations passed','Q&A evidence. Show the sheet and loop groups. Their total includes 24 standard benchmark configurations, 12 window sweeps and four renaming controls. The screenshots are cropped from the original online simulation logs.')
for x,group,label in [(.68,'SHEET','Course sheet   /   16 runs'),(6.84,'LOOPS','Loop benchmarks   /   24 runs')]:
    txt(x,1.69,5.78,.5,label,20,teal,True)
    group_shot(group,x,2.37,5.73)
takeaway('Each configuration checks the full retirement sequence, 304 final words and 12 counters.')
slide('Appendix   /   EDA Playground','Hazard and unit tests passed in 66 configurations','Q&A evidence. D13 has the two additional window sizes. U03 stresses finite floating-point behavior through the processor. The local FP function check is separate.')
group_shot('DIRECTED',.72,1.68,6.42)
group_shot('UNIT',7.42,1.68,5.12)
txt(7.49,3.74,4.84,.61,'54 directed + 12 unit',23,teal,True)
txt(7.49,4.52,4.78,1.68,'D13 saves one cycle with a wider window. U03 tests floating-point limits.',18,ink)
slide('Appendix   /   EDA Playground','The full regression passed online and locally','Q&A evidence. Twelve deterministic seeds run on all four cores. These 48 cases bring the total to 154. The other screenshots are focused replays of those cases.')
group_shot('RANDOM',.7,1.64,6.77)
txt(7.91,1.85,4.5,1.07,'154 / 154',44,teal,True)
txt(7.97,3.03,4.25,.75,'Configurations passed',20,ink,True)
grid(7.93,4,4.54,.49,['Test group','Runs'],[['Benchmarks','40'],['Directed and unit','66'],['Random programs','48']],[2.4,1],16)
p.save('docs/ECE447-Presentation.pptx')
print('Generated',len(p.slides),'slides with notes')
