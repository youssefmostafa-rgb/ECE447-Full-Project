"""Rebuild report and editable slides from measured results, using Windows Calibri."""
from pathlib import Path
import csv,os,sys
from reportlab.pdfgen import canvas
from reportlab import rl_config
rl_config.useA85=0
from reportlab.lib.colors import HexColor,white
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.utils import simpleSplit
from reportlab.lib.pagesizes import A4
ROOT=Path(__file__).resolve().parents[1]
os.chdir(ROOT)
Path('docs').mkdir(exist_ok=True)
def read(path):
    with open(path,encoding='utf-8-sig') as f:return list(csv.DictReader(f))
metrics=read('results/metrics.csv')
M={(r['program'],r['mode']):r for r in metrics}
assert len(M)==154, 'Run the default regression before rebuilding'
def trace(name,mode):return read(f'results/traces/{name}-{mode}.csv')
def val(b,p,key='cycles'):return M[b,p][key]
def visits(r,key):
    return '  '.join(r[key+str(i)] for i in range(4) if r[key+str(i)]!='0') or '–'
def units(r):
    lanes=['–']*6
    for i in range(4):
        if r['issue'+str(i)]!='0':lanes[int(r['unit'+str(i)])]='I'+r['issue'+str(i)]
    return lanes
work=['Mixed 12','Rename 8','Bubble pass','Plain array','Unroll 2','Unroll 4']
bench=[f'B{i:02}' for i in range(1,7)]
roster=read('team.csv') if Path('team.csv').exists() else []
assert len(roster)<=6

ink,teal,rust,muted,mint,pale,whitec,grey=[HexColor('#'+x) for x in
    ('191D21','066E70','A24422','404B55','EDF6F6','EFEFEF','FFFFFF','BDC3C7')]
navy=HexColor('#193C60')
for face,name in [('R','calibri.ttf'),('B','calibrib.ttf'),('I','calibrii.ttf'),('T','cambria.ttc'),('H','cambriab.ttf')]:
    pdfmetrics.registerFont(TTFont(face,'C:/Windows/Fonts/'+name))
W,H=A4
L=40;R=W-L;span=R-L
c=canvas.Canvas('docs/ECE447-Report.pdf',pagesize=A4,pageCompression=1)
c.setTitle('Superscalar Processor | Design and verification in Verilog')
c.setAuthor('ECE447 | Nile University | Fall 2026')
scale=(W-132)/span
def X(x):return 66+(x-L)*scale
def box(x,y,w,h,color):
    c.setFillColor(color);c.rect(X(x),H-y-h,w*scale,h,stroke=0,fill=1)
def line(x,y,a,b,col=grey,size=.55):
    c.setStrokeColor(col);c.setLineWidth(size);c.line(X(x),H-y,X(a),H-b)
def txt(x,y,t,size=11,font='R',color=ink,align='left'):
    c.setFont(font,size);c.setFillColor(color)
    {'left':c.drawString,'right':c.drawRightString,'center':c.drawCentredString}[align](X(x),H-y,str(t))
def center(y,t,size,font='R',col=ink):txt(W/2,y,t,size,font,col,'center')
def para(y,s,x=L,width=span,size=11.25,color=ink,leading=14.2):
    for z in simpleSplit(s,'T',size,width*scale):
        txt(x,y,z,size,'T',color);y+=leading
    return y
def head(y,t):txt(L,y,t,12.7,'B')
def caption(y,lab,t):
    txt(L,y,lab,9.6,'B');txt(L+pdfmetrics.stringWidth(lab,'B',9.6)/scale+8,y,t,9.6,'I',muted)
def table(y,headers,rows,proportions=None,h=19,size=10,accent=()):
    weights=proportions or [1]*len(headers);ws=[span*v/sum(weights) for v in weights]
    for n,row in enumerate([headers]+list(rows)):
        if n==0 or n in accent:box(L,y,span,h,pale if n==0 else mint)
        line(L,y,R,y,grey,.45)
        x=L
        for j,(t,w) in enumerate(zip(row,ws)):
            fs=size;face='B' if n==0 or j==0 else 'R'
            while pdfmetrics.stringWidth(str(t),face,fs)>w*scale-7:fs-=.15
            if fs<7.3:print('small cell',t,fs)
            txt(x+4,y+(h+fs*.65)/2,t,fs,face)
            x+=w
        y+=h
    line(L,y,R,y);return y
chapters=['Processor design','Verification and course programs','Online simulation','Performance evaluation','Engineering review','EDA Playground verification']
parts=[
(1,'Design goals and results'),(1,'Scalar and two-way pipelines'),(1,'Instruction set and encoding'),(1,'Issue, completion and commit'),
(2,'Verification strategy'),(2,'Mixed integer and floating-point operations'),(2,'Register renaming with four ALUs'),(2,'When an early result must wait'),
(3,'Forwarding in the scalar pipeline'),(3,'Two independent operations in one cycle'),(3,'Two versions of the same register'),(3,'Out-of-order issue and completion'),(3,'Recovery after a taken branch'),
(3,'Bubble sort and the three array loops'),(4,'Cycles, throughput and speedup'),(4,'Stalls and functional-unit utilization'),(4,'Loop unrolling and window size'),
(5,'Design limits and future work'),(5,'Team responsibilities and sources'),
(6,'Six benchmarks and parameter sweeps'),(6,'Directed and unit tests'),(6,'Random programs and final checks'),(6,'Reproducing the live demonstration')]
def page(n):
    c.bookmarkPage('p'+str(n))
    txt(L,41,'Nile University      /      ECE447',9.4,'B')
    txt(R,41,'Advanced Computer Architecture       ·       Fall 2026',9.2,'R',muted,'right')
    line(L,51,R,51);line(L,786,R,786)
    txt(L,804,'Superscalar Processor      /      Dual-issue RISC design in Verilog',9,'B')
    txt(R,804,n,9.5,'R',ink,'right')
def section_title(n):
    group,t=parts[n-3]
    return str(group)+'.'+str(sum(k==group for k,_ in parts[:n-2])),t
def start(n):
    page(n);number,t=section_title(n)
    c.addOutlineEntry(number+'  '+t,'p'+str(n))
    txt(L,74,chapters[parts[n-3][0]-1].upper(),9.8,'B')
    txt(L,101,number+'    '+t,18.7,'H')
def end():c.showPage()
def note(y,s):
    line(L,y,R,y)
    para(y+17,s,size=10.6,color=muted,leading=13)
def shot(name,y,x=L,width=span,crop=(0,0,1,1)):
    from reportlab.lib.utils import ImageReader
    img=ImageReader('docs/evidence/'+name+'.png');w,h=img.getSize()
    a,b,d,e=crop
    sw=scale*width/(d-a);sh=sw*h/w
    c.saveState();path=c.beginPath();path.rect(X(x),H-y-sh*(e-b),scale*width,sh*(e-b));c.clipPath(path,stroke=0)
    c.drawImage(img,X(x)-sw*a,H-y-sh*(1-b),sw,sh,mask='auto');c.restoreState()
    return y+sh*(e-b)
def chip():
    def pt(i,j,z=0):return (W/2+(i-j)*.93,H-391-(i+j)*.46+z)
    def poly(points,col):
        p=c.beginPath();p.moveTo(*points[0])
        for v in points[1:]:p.lineTo(*v)
        p.close();c.setFillColor(HexColor('#'+col));c.drawPath(p,fill=1,stroke=0)
    def die(r,z,h,top,side,front):
        for edge,code in [([(r,-r),(r,r)],side),([(r,r),(-r,r)],front)]:
            (a,b),(d,e)=edge;poly([pt(a,b,z),pt(d,e,z),pt(d,e,z+h),pt(a,b,z+h)],code)
        poly([pt(i,j,z+h) for i,j in [(-r,-r),(r,-r),(r,r),(-r,r)]],top)
    for j in range(-42,44,7):
        for side in (-1,1):
            for flip in (False,True):
                def pin(x,y):return pt(y,x) if flip else pt(x,y)
                poly([pin(side*a,j+b) for a,b in [(43,-2),(56,-2),(56,2),(43,2)]],'B48D46')
    die(48,0,7,'205978','103351','132B45')
    die(39,7,3,'468A9C','316376','2B5C6F')
    die(32,10,6,'CFDFE8','839EAE','728B9B')
    for i,j,col in [(-27,-27,'1C5E8A'),(1,-27,'1C5E8A'),(-27,1,'047F80'),(1,1,'047F80')]:
        poly([pt(i+a,j+b,16) for a,b in [(0,0),(26,0),(26,26),(0,26)]],col)
        for n in range(3,26,5):
            c.setStrokeColor(HexColor('#77B4BC'));c.setLineWidth(.45);c.line(*pt(i+3,j+n,16),*pt(i+23,j+n,16))
c.bookmarkPage('p1');c.addOutlineEntry('Superscalar Processor','p1')
c.drawImage('docs/evidence/nile.png',W/2-53,H-142,106,82,preserveAspectRatio=True,mask='auto')
center(166,'School of Engineering and Applied Sciences',13,'B')
center(187,'ECE447     ·     Advanced Computer Architecture     ·     Fall 2026',11.5,'R',muted)
center(246,'Superscalar Processor',34,'H')
center(285,'Dual-issue RISC design in Verilog',20,'H')
center(311,'Course project     ·     Design, verification and experimental results',12)
chip()
center(482,'Course instructor      Dr. Ibrahim Qamar',12.5,'T')
table(509,['Team member','University ID'],[[r['name'],r['id']] for r in roster],[1.55,1],h=30,size=12)
center(643,'Nile University      ·      December 2026',11.5)
end()
page(2);c.addOutlineEntry('Contents','p2')
txt(L,74,'ECE447     /     COURSE PROJECT',9.8,'B');txt(L,101,'Contents',20,'H')
y=118
for j,name in enumerate(chapters,1):
    y+=19;txt(L,y,str(j)+'      '+name,12.4,'B');y+=4
    for n,(k,title) in enumerate(parts,3):
        if j!=k:continue
        y+=19.3;txt(L,y,section_title(n)[0],11.2,'R');txt(L+37,y,title,11.2,'T')
        left=X(L+37)+pdfmetrics.stringWidth(title,'T',11.2)+5
        c.saveState();c.setDash(1,2.4);c.setLineWidth(.6);c.setStrokeColor(muted);c.line(left,H-y+1,X(R)-18,H-y+1);c.restoreState()
        txt(R,y,n,11.3,'B',ink,'right');c.linkRect('', 'p'+str(n),(X(L),H-y-3,X(R),H-y+13),thickness=0)
    y+=4
txt(L,y+30,'Select a section title to open that page in the PDF.',10.3,'I',muted)
end()
start(3)
head(133,'Abstract')
para(157,'Two issue slots can increase throughput when independent operations are ready together. This project compares a five-stage scalar core with three two-way scheduling policies. All four configurations run the same instructions and preserve the same architectural state. A sequential Python model supplies the expected results. [1]')
para(232,'The mixed arithmetic program falls from 17 cycles to 12. In contrast, the plain array loop takes longer on the two-way processor. Its taken branches and ordered memory operations leave too little independent work to use the second slot consistently.')
head(306,'What the experiment measures')
para(330,'The first question is whether out-of-order completion lets a short operation finish while an older multiply is busy. The second is whether a younger operation can issue past a waiting reader without changing the value that reader sees. The third is how much either change affects elapsed cycles.')
caption(407,'Table 1','Selected measured cycle counts. The scalar baseline runs the same program in each row.')
table(419,['Program','Scalar','A','B','C','Scalar / C'],[[lab]+[val(b,m) for m in 'SABC']+[f"{int(val(b,'S'))/int(val(b,'C')):.2f}×"] for b,lab in zip(bench,['Q1 mixed operations','Q2 register reuse','Bubble-sort pass','Plain array loop','Array unrolled ×2','Array unrolled ×4'])],[2.3,1,1,1,1,1.25],h=22,size=10.7)
head(608,'How to read the results')
para(632,'Policy A issues and completes in order. B allows out-of-order completion. C adds out-of-order issue and register renaming. All three retire in order. The six benchmarks use a two-way machine. The four-ALU version of Q2 is a separate experiment.')
para(707,'The local regression passed 154 configurations. Verilator reproduced the measured counters on 88 runs. EDA Playground passed all 154 configurations. Chapter 3 shows the key waveforms and Chapter 6 presents every online test group.')
end()
start(4)
para(127,'The design goal is architectural equivalence across four configurations. Every retired instruction must agree with a sequential interpreter. The machine may change when it starts or finishes work while preserving the order of visible effects.')
head(193,'Scalar baseline')
def stage(x,y,w,t,sub,col=ink):
    col=navy if col==ink else col
    box(x,y,w,46,col);box(x+1,y+1,w-2,44,mint if col==teal else HexColor('#F1F5FA'))
    txt(x+w/2,y+18,t,11,'B',col,'center');txt(x+w/2,y+34,sub,9,'R',col,'center')
def arrow(x,y,a,b,col=teal):
    from math import atan2,cos,sin
    line(x,y,a,b,col,1.2);angle=atan2(b-y,a-x)
    for t in (angle+.5,angle-.5):line(a,b,a-5*cos(t),b-5*sin(t),col,1.2)
for j,(t,u) in enumerate([('IF','Fetch'),('ID','Decode'),('EX','Execute'),('MEM','Data port'),('WB','Write back')]):
    x=L+106*j;stage(x,208,91,t,u)
    if j:arrow(x-15,231,x,231)
caption(268,'Figure 1','Five-stage scalar path. Valid bits follow instructions from fetch to write-back.')
para(288,'Valid bits separate pipeline bubbles from architectural NOPs. The EX stage uses bypassed results and holds multi-cycle operations. A dependent load inserts one bubble. A taken branch resolves in EX, clears younger work and redirects the instruction address.')
head(349,'Dual-issue datapath')
stage(40,372,114,'Fetch ×2','Instruction memory');stage(181,372,148,'Decode and dispatch','RAT + free list in C',teal)
stage(356,372,199,'Issue window','Oldest ready or in order')
arrow(154,395,181,395);arrow(329,395,356,395)
line(455,418,455,441);line(101,441,493,441)
for j,t in enumerate(['Integer 0','Integer 1','FP unit','Load / store']):
    x=40+j*131;stage(x,460,122,t,['ALU + multiply','ALU + multiply','FADD / FMUL','Data memory'][j],teal)
    arrow(x+61,441,x+61,460);line(x+61,506,x+61,527)
line(101,527,494,527);arrow(297,527,297,545)
stage(182,545,230,'Completion and ROB','16 entries  /  ordered commit')
stage(434,545,121,'State','RF + stores',teal);arrow(412,568,434,568)
line(182,568,51,568,rust);line(51,568,51,612,rust);line(51,612,563,612,rust);line(563,612,563,395,rust);arrow(563,395,555,395,rust)
txt(305,608,'Result tags wake waiting operands',10,'B',rust,'center')
caption(629,'Figure 2','Two-way datapath. Result tags feed the window while stores wait for commit.')
para(650,'A 16-entry circular reorder buffer (ROB) holds instruction IDs, operand tags, results, control outcomes and store data. Fetch predicts not taken. A redirect at retirement invalidates all younger work, restores the committed register map and restarts fetch at the target.')
note(721,'Every policy uses separate instruction and data memories. A single load/store unit services memory requests. Only a retiring store may change memory in the dual-issue core.')
end()
start(5)
para(128,'The custom ISA has 32 writable integer registers and 16 floating-point registers. Sheet Q1 uses R20 and writes R0. FP opcodes interpret the selected 32-bit words as floats so Q1 can read R7 and R14 in either domain without changing its dependency graph.')
x=L
for j,(label,width) in enumerate([('Opcode 31–26',6),('D 25–20',6),('A 19–14',6),('B 13–8',6),('Immediate 7–0',8)]):
    w=span*width/32;box(x,191,w-1,33,ink if j%2==0 else teal);txt(x+w/2,212,label,10,'B',whitec,'center');x+=w
caption(238,'Figure 3','The three register fields use six bits each. The immediate occupies the low byte.')
para(257,'Register codes 0–31 name R0–R31, 32–47 name F0–F15, and 63 marks an unused operand. Codes 48–62 are reserved. An unused immediate is zero. All immediates are signed eight-bit two’s complement. Arithmetic wraps modulo 2³².')
table(315,['Decimal opcode','Operands','Architectural effect'],[
['0   NOP','–','Retire without an update.'],['1, 2   ADD, SUB','D A B','A + B or A − B.'],
['3, 4   AND, OR','D A B','Bitwise logic.'],['5, 6   SLL, SRL','D A B','Logical shift by the low five bits of B.'],
['7   ADDI','D A k','A + sign-extended k.'],['8, 19   MUL, MULI','D A B / D A k','Low 32 bits of A × B or A × k.'],
['9, 10   FADD, FMUL','D A B','Simplified binary32 addition or multiplication.'],
['11   LOAD','D A k','Read the word at byte address A + k.'],['12   STORE','B A k','Write B at byte address A + k.'],
['13, 17, 18   BEQ, BLE, BLT','A B label','Branch on equality, signed ≤ or signed <.'],
['14   BGEZ','A label','Branch if signed A ≥ 0.'],['15   J','label','Unconditional PC-relative jump.'],
['16   HALT','–','Stop when this instruction retires.'],['20   MOV','D A','Copy A into D.']],[1.65,1,3.2],21,10)
head(666,'Encoding example')
para(690,'ADDI R1,R0,7 encodes as 0x1C103F07. The PC in traces indexes 32-bit instruction words. A taken branch goes to PC + 1 + k. Code holds 512 words. Data memory holds 256 aligned words with byte addresses 0 through 1020. Illegal or unaligned data access raises fault.')
para(748,'The loader writes code, data and initial registers before fetch. Reset clears control and registers. Each run reloads both memories.',size=10.5,color=muted)
end()

start(6)
para(128,'Issue starts an operation. Completion makes its result available for forwarding. Commit changes architectural state. A younger operation may finish arithmetic early and wait for completion bandwidth. All three policies preserve program order at commit.')
table(191,['Build','Issue','Completion','Commit','Register mapping'],[
['Scalar','Single','Ordered','Ordered','Architectural'],['A','In order','In order','Ordered','Architectural'],
['B','In order','Out of order','Ordered','Architectural'],['C','Oldest ready','Out of order','Ordered','Physical tags']],[.8,1.2,1.3,1.0,1.55],24,11,(4,))
head(348,'Handling dependencies')
para(373,'RAW • The consumer waits for the youngest older producer. A and B scan outstanding writes and forward a completed value. C records a source tag and wakes the consumer when that tag is ready. The scheduler never bypasses a true dependency.')
para(435,'WAR • An older unissued reader protects its input against a younger writer in the unrenamed design. Operands are captured at issue. In C, each consumer retains the old source tag even if the architectural register has since been remapped.')
para(495,'WAW • An unrenamed writer waits for earlier writers to retire. Renaming allocates a distinct destination, keeps the previous mapping in the ROB and frees it only when its replacement commits. Sources are looked up before the new destination is assigned.')
head(570,'Resources and recovery')
para(596,'The default window considers the eight oldest ROB entries. Up to two ready operations can start each cycle. Busy bits enforce a single non-pipelined FP unit, two integer units and one load/store unit. A full ROB holds the entire incoming fetch group.')
para(654,'The 96 physical words start with 48 committed mappings. On a taken branch, retirement is stopped immediately. The remaining entries are younger, so the committed map is sufficient to reconstruct all live tags. A wrong-path HALT only pauses fetch until redirection.')
note(726,'For the sheet programs all arithmetic takes one cycle. Otherwise MUL and FADD take three, FMUL takes five and a dual-issue load takes two. Integer operations and stores take one.')
end()
start(7)
para(128,'A Python interpreter evaluates assembly operands sequentially. The RTL receives encoded words. A self-checking testbench compares the PC, destination, value and memory address at every retirement and all 48 registers and 256 data words at HALT.')
table(184,['Workload','Configurations','Runs','Primary evidence'],[
['B01–B06','S, A, B, C',24,'Sheet, lecture and array results'],['D01–D13','S, A, B, C',52,'Hazards, control and structural conflicts'],
['U01–U03','S, A, B, C',12,'Opcode, long chain and FP boundaries'],['R00–R11','S, A, B, C',48,'Reproducible legal random programs'],
['Window sweep','C at 4 and 16',14,'Six benchmarks and D13'],['Renaming study','2 or 4 lanes, off or on',4,'Matched before/after Q2 runs'],
['Total','All checks passed',154,'Per-run measurements in metrics.csv']],[1.3,1.75,.65,3],22,10,(7,))
head(397,'Directed cases')
table(412,['ID','Mechanism under test','Observable check'],[
['D01–02','Independent pair and dependent add','Dual issue, bypass and one store of 14'],
['D03–05','Load-use, WAR and WAW','Wait for loaded data, preserve source and last writer'],
['D06–07','Shared memory and FP units','Contention without losing the second operation'],
['D08–09','Taken / untaken branches and jump','Poison writes and wrong-path HALT suppressed'],
['D10','Same-address store and load','Read the committed value of 37'],
['D11','Long multiply and an independent add','Check completion order and ready bypass'],
['D12–13','Wraparound, redirect and window pressure','Register ownership and progress under contention']],[.84,2.35,3.2],22,10)
head(632,'How failures are detected')
para(658,'The bench checks ROB head, tail and occupancy. With renaming, every tag must be either free or owned exactly once by a committed register or an outstanding destination. The map must return to committed state on a flush. The run stops on a mismatch or a 30,000-cycle timeout.')
para(728,'Verilator independently matched all counters on 88 fixed runs. Icarus also ran random seeds 0–11 with bounded forward branches and aligned memory references. These tests do not prove all possible executions.',color=muted)
end()
start(8)
para(127,'R7 and R14 contain the binary32 encodings of 1.0 and 2.0. R11 holds 1.5. The remaining initial values are in B01.asm. I2 produces 3.5, I5 produces 4.5 and I8 multiplies them to give 15.75. The 13th instruction is the harness HALT.')
head(199,'All register dependencies')
def edges(b,kind):
    return '    '.join('I'+z['older']+' → I'+z['younger']+' ('+z['register']+')' for z in read('results/'+b+'-dependencies.csv') if z['hazard']==kind)
para(225,edges('B01','RAW'),size=11.5)
para(274,'All ten edges are RAW dependencies. Each destination is written once. No later instruction overwrites a previously read register, so the program has no WAR or WAW edges.')
head(340,'Execution-unit assignments by measured cycle')
a=trace('B01','A');b=trace('B01','B');cc=trace('B01','C')
assert all(units(x)==units(y) for x,y in zip(a,b))
def lane3(r):
    v=units(r);return [v[0],v[1],v[4]]
table(359,['Cycle','A/B • INT0','A/B • INT1','A/B • FP','C • INT0','C • INT1','C • FP'],
      [[x['cycle']]+lane3(x)+lane3(y) for x,y in zip(a,cc)],[.7,1,1,1,1,1,1],20,10,(6,8,9))
para(655,'At cycle 6 C starts I8 alongside I6. In-order issue waits for I7 before considering I8. C also starts I11 one cycle earlier. The final completion and retirement still occur at the same time, so all three policies take 12 cycles. Scalar takes 17.')
note(727,'The first two cycles fetch and dispatch. Dashes denote unused units. The last two cycles drain the pipeline. I13 is HALT and is included in the 13 committed instructions.')
end()
start(9)
for i,k in enumerate(['RAW','WAR','WAW']):
    txt(L,130+28*i,k,11,'B',teal);txt(96,130+28*i,edges('B02',k),10.5)
para(217,'I3 must read the R7 written by I2. I7 must read the R7 written by I4. These are distinct values. I8 can change R0 before I3 executes if the old R0 remains available to I3.')
head(279,'Four integer ALUs with one-cycle arithmetic')
before=trace('B02','C4x-ren0');after=trace('B02','C4x-ren1')
table(294,['Cycle','Off • 0','Off • 1','Off • 2','Off • 3','On • 0','On • 1','On • 2','On • 3'],[
    [n+1]+units(r)[:4]+(units(after[n])[:4] if n<len(after) else ['–']*4) for n,r in enumerate(before)],h=19,accent=(3,4,5))
head(520,'Which value does each instruction use?')
table(535,['Instruction','Source tags','Destination','Reason'],[
['I2','P48','R7 → P49','First R7 definition.'],
['I4','P3','R7 → P51','New destination removes WAW.'],
['I3','P0, P49','R8 → P50','The old R0 and R7 remain live.'],
['I8','P2','R0 → P55','New R0 cannot disturb I3.'],
['I7','P53, P51','R6 → P54','Reads I4’s value and I6’s result.']],[1.15,1.25,1.52,2.9],20,10)
para(685,'With renaming, I4 starts at cycle 3 instead of 6. The four-lane experiment falls from 9 to 8 cycles. The required two-way configuration stays at 10 cycles in both runs. The final values are R0 = 71, R6 = 24, R7 = 12 and R8 = 11.')
para(745,'I9 is the added HALT. The separate four-wide experiment scales dispatch, issue and retirement together. Only the rename switch changes within each matched comparison.',size=10,color=muted)
end()
start(10)
para(129,'D11 issues I1, a five-cycle FMUL, beside I2, an independent ADDI. I3 depends on the product. The next independent ADDI, I4, is the opportunity for policy C. The traces below show dynamic IDs. Empty cells indicate no event.')
def wavegrid(y):
    left=141;dx=(R-left)/13
    for j in range(13):
        txt(left+dx*(j+.5),y,str(j+1),10,'B',muted,'center')
    for m in 'ABC':
        tr=trace('D11',m)
        for key,label in [('issue','Issue'),('done','Complete'),('commit','Commit')]:
            y+=25
            txt(42,y,m+'   /   '+label,11,'B',ink)
            for j,row in enumerate(tr):
                s=visits(row,key);filled=s!='–'
                col=(teal if key=='issue' else rust if key=='done' else ink)
                box(left+j*dx,y-16,dx-2,22,col if filled else pale)
                if filled:txt(left+dx*(j+.5)-1,y-1,s,9,'B',whitec,'center')
        y+=12
wavegrid(209)
para(502,'Policy A holds I2 until I1 completes at cycle 8. B broadcasts I2 at cycle 4, yet cannot issue I4 past the blocked I3. C issues I4 at cycle 4 and later issues I3 at cycle 8. All retire I1 and I2 together in cycle 9. The final retirement occurs at cycle 13.')
head(592,'Reproduce the trace')
para(618,'Run bash run.sh --case D11 --waves to simulate all four configurations. Open the D11-C VCD under build/focused/waves in GTKWave. The distribution also contains captured VCDs and the matching cycle tables under results/.')
para(682,'The first active edge follows initialization at 8180 ns. Inspect issue0/1, complete0/1, retire0/1 and the two destination tags. In the D08-C trace, follow flush to see the wrong-path store and HALT disappear.')
txt(L,766,'Source    results/traces/D11-{A,B,C}.csv   •   Measured event timing, one column per clock',10,'B',muted)
end()

start(11)
para(130,'D02 is a four-instruction test of scalar forwarding. ADDI places 7 in R1. The next instruction adds R1 to itself, and STORE immediately consumes the result. Without a bypass, an operand would be stale or the pipeline would have to wait.')
shot('EDA-D02',179,width=339,crop=(0,0,.8,.91))
shot('D02-wave',179,L+347,168,(.67,.226,.973,.625))
shot('D02',323,L+347,168,(.67,.226,.973,.625))
caption(476,'Figure 4','D02 in EDA Playground (left) and the Coddy waveform and output (right).')
head(509,'Check the stored value')
para(534,'The ADD issues at cycle 4, one cycle before the first retirement. STORE issues at cycle 5. The core commits all four instructions in eight cycles, including pipeline fill and drain. The final values are R1 = 7, R2 = 14 and memory word 0 = 14.')
head(616,'Replaying the online tests')
para(640,'Open the design.sv and testbench.sv pair in playground/eda/D02. Select SystemVerilog and Icarus Verilog 12.0 in EDA Playground. The inputs are embedded, so the simulation needs no external memory files. The remaining examples use the same procedure.')
para(719,'The compact bench loads four instructions directly. Compare active cycle numbers across tools because memory preload times differ. The bypass signal marks the two RAW dependencies.',size=10.6,color=muted)
end()
evidence=[
('B01','The first sheet program combines a chain of integer instructions with floating-point operations. The two issue slots can accept different types of operation on the same edge. The waveform shows policy C and the console reports all four configurations.',
 'Cycle 6 pairs I6 and I8','I8 needs the results of I2 and I5. Both values are ready by cycle 6. The floating-point unit can begin I8 even though the next instruction in program order, I7, still has to wait. The two issue lanes carry IDs 6 and 8 on the same edge.',
 'The last dependency still sets the completion time. Each two-way policy finishes in 12 cycles, five cycles faster than scalar. All four runs retire 13 instructions including HALT.'),
('B02','In the two-way version of Q2, two writes to R7 can issue together. The waveform shows destination tags in hexadecimal. The console uses decimal instruction numbers. A zero instruction ID marks an empty slot.',
 'Cycle 4 gives each writer a separate destination','I2 receives physical register P49 and I4 receives P51. The tags appear as 31 and 33 in hexadecimal. The intervening reader I3 retains P49. If it took the later value, its result in R8 would be incorrect.',
 'Policy C finishes in 10 cycles and A and B take 11. This comparison changes scheduling as well as renaming. The controlled four-ALU experiment in Section 2.3 isolates the effect of renaming.'),
('D11','An independent integer addition can finish while a floating-point multiplication occupies the FP unit. D11 separates three events that may otherwise appear simultaneous in a short arithmetic program.',
 'Cycle 4 exposes the difference between issue and commit','The done lane reports I2 at cycle 4. The issue lane already carries I4 while I3 waits for the product. I1 completes at cycle 8, which lets I3 start. Only at cycle 9 can I1 and I2 retire together in order.',
 'The early result is useful to waiting instructions even while it is speculative. The full run still takes 13 cycles in A, B and C. Section 2.4 compares all three event sequences.'),
('D08','A branch compares R1 with itself. Prediction follows the sequential path, where a store would write 77 to word zero and HALT would stop the core. The correct path adds one to R1 and then halts.',
 'Cycle 5 cancels the speculative store','I1 and I2 issue together at cycle 3. I2 completes its address and data calculation, but the older branch retires first. The flush at cycle 5 removes both I2 and the speculative HALT, I3. Neither reaches the commit lanes.',
 'Only IDs 1, 4 and 5 retire. R2 ends at 78 and word zero remains zero. The final register and memory comparison checks that the discarded path left no architectural effect.')]
for n,(case,intro,sub,explanation,outcome) in enumerate(evidence,12):
    start(n);para(130,intro)
    count=len(Path('docs/evidence/EDA-'+case+'.txt').read_text().strip().splitlines())
    crop_end=(538+18.65*(count-1))/1080
    width=min(435,277*(.568-.157)*1340/((crop_end-.497)*1080*scale))
    shot('EDA-'+case,174,width=width,x=L+(span-width)/2,crop=(.157,.497,.568,crop_end))
    shot(case,461,crop=(.073,.074,1,.32))
    caption(584,'Figure '+str(n-7),f'{case}   /   EDA Playground simulation log and a detail of the policy C waveform in RTL Studio.')
    head(610,sub);para(634,explanation);para(706,outcome)
    end()
start(16)
para(129,'The remaining four workloads run on EDA Playground with the same scalar, A, B and C cores. Each log shows the last eight policy C cycles. The checks cover the entire program, including every retired PC and the final registers and data memory.')
for j,(case,title) in enumerate(zip(bench[2:],['Bubble-sort pass','Plain array loop','Array unrolled ×2','Array unrolled ×4'])):
    x=L+(j%2)*265;y=196+(j//2)*191
    txt(x,y,case+'     '+title,11.5,'B',navy)
    shot('EDA-'+case,y+9,x,248,(.157,.495,.565,.856))
caption(562,'Figure 9','EDA Playground log details. Every configuration passed the final state comparison.')
head(593,'One pass of bubble sort')
para(616,'B03 makes seven signed comparisons and moves the largest word to the end of the eight-word input. The reference checks the entire result, the guard word and the swap count. Policy C saves one cycle relative to the scalar core.')
head(687,'The same 64 updates with fewer branches')
para(710,'B04, B05 and B06 add 7 to the same 64 words. The guard words before and after the array retain their original values. Four-way unrolling reduces the number of committed instructions from 321 to 225. Section 4.3 explains the cycle difference.')
end()
start(17)
para(127,'Cycles count from the first active fetch through HALT retirement, including pipeline fill and drain. Reset, image loading and the final state scan are excluded. NOP and HALT count as instructions. Squashed work and bubbles never count as commits.')
table(189,['Case','Mode','Cycles','Commits','CPI','IPC','Speedup'],[
    [b if p=='S' else '',p]+[val(b,p,k) for k in ['cycles','committed','CPI','IPC','speedup']] for b in bench for p in 'SABC'],h=17.3,size=10,accent=(4,8,12,16,20,24))
para(652,'B01 and B02 are the sheet programs. B03 is one bubble-sort inner pass from lecture 4. B04, B05 and B06 add 7 to 64 signed words using plain, manually unrolled ×2 and manually unrolled ×4 loops. Each workload uses its own scalar run as the denominator.')
note(730,'CPI = cycles / commits. IPC = commits / cycles. Speedup = scalar cycles / measured cycles. These ratios assume equal clock periods. Values below 1 indicate a slowdown.')
end()
start(18)
para(127,'D, R and B count cycles affected by operand or memory dependencies, unavailable resources and branch refill respectively. A partial stall can leave one lane idle. The counters use branch, then data, then resource priority. They do not partition every elapsed cycle.')
rows=[]
for b in bench:
    for p in 'SABC':
        v=M[b,p]
        rows.append([b if p=='S' else '',p]+[v[k] for k in ['data_stalls','resource_stalls','branch_stalls','branch_flushes']]+[f"{float(v[k])*100:.1f}%" if not (p=='S' and k=='int1') else '–' for k in ['int0','int1','fp','lsu']])
table(192,['Case','Mode','D','R','B','Flushes','INT0','INT1','FP','LSU'],rows,[1,1,.8,.8,.85,1.2,1.2,1.2,1.16,1.16],17.6,10,(4,8,12,16,20,24))
para(659,'Each percentage is occupied cycles divided by total cycles for that physical unit. The front end always chooses the lowest available integer lane. Control operations, NOP and HALT use an integer lane. Speculative work consumes capacity even if flushed.')
para(717,'A scalar redirect loses the next two issue slots. The dual-issue core loses three cycles including the redirect cycle. For B04, 63 taken loop branches cost 126 scalar cycles and 189 policy C cycles. Loads also wait for older uncommitted stores.',size=11,color=muted)
end()
start(19)
head(133,'Cycle count for the 64-element array')
for i,(p,col) in enumerate(zip('SABC',[muted,ink,rust,teal])):
    box(44+i*111,156,10,10,col);txt(61+i*111,165,'Scalar' if p=='S' else 'Policy '+p,10,'B')
for j,b in enumerate(bench[3:]):
    y=189+80*j
    txt(L,y+34,work[3+j],12,'B')
    for k,(p,col) in enumerate(zip('SABC',[muted,ink,rust,teal])):
        n=int(val(b,p));w=n/670*377
        box(135,y+16*k,w,12,col);txt(142+w,y+10+16*k,n,10,'B',ink)
para(446,'Unrolling cuts policy C from 577 to 289 cycles. The loop executes fewer branches and pointer updates, reducing committed instructions from 321 to 225. The LSU is busy 66.4% of the ×4 run. The scalar ×4 loop still wins at 259 cycles.')
head(529,'Window size in policy C')
table(548,['Entries','Mixed','Rename','Bubble','Plain','×2','×4','D13'],[[w]+[val(b,m) for b in bench+['D13']] for w,m in [(4,'Cwin4'),(8,'C'),(16,'Cwin16')]],h=21,accent=(2,))
para(665,'All six required workloads have identical elapsed cycles across the three window sizes. A larger search can change the issue order without shortening the critical path. In D13, an eight-entry window exposes independent arithmetic behind a long FP chain and saves one cycle.')
para(737,'Window size is the number of oldest ROB entries considered. The ROB remains at 16 entries, with two issue slots, the same programs, and unchanged unit latencies.',size=10.5,color=muted)
end()
start(20)
head(136,'Design limits')
para(162,'The floating-point unit accepts finite normal binary32 operands and zero. It truncates toward zero, flushes tiny operands and results to positive zero, and saturates overflow at the largest finite magnitude. NaN, infinity, exceptions and full IEEE 754 rounding are outside this simplified unit. A separate check passed 8,192 operations against exact integer arithmetic.')
para(241,'The design models separate on-chip memories with no cache misses. The execution units enforce issue and latency limits with busy counters. The wide select and bypass logic can be costly in hardware. No FPGA timing, area, frequency or power figures are claimed.')
para(313,'Recovering at commit simplifies precise state but lengthens the taken-branch penalty. A next revision could resolve branches earlier with map checkpoints, compare store addresses before blocking loads and pipeline the floating-point datapath.')
head(397,'Reproduction and review')
para(423,'Run bash run.sh --all with Icarus Verilog and Python 3. The testbench writes cycle tables. The test vectors contain initial state, expected retirements and final state. GTKWave opens the VCDs. Vivado XSim is unverified. The Yosys front end processed the scalar core but timed out on the superscalar core. Both designs passed Verilator RTL lint.')

head(519,'What the online replay verifies')
para(545,'EDA Playground and RTL Studio both check every retired PC, all 304 final state words and total cycles on B01, B02, D11 and D08. Both sites match all 45 policy C cycles. EDA Playground also matches B03–B06, and Coddy confirms the eight-cycle D02 result.')
head(634,'A controlled next experiment')
para(660,'Keep the same programs, clock model and issue width. Move branch resolution earlier and give each unresolved branch a rename checkpoint. Rerun D08, D09 and D12 to check recovery before comparing B03–B06. Track branch stalls and total cycles separately.')
para(737,'The extra hardware only helps elapsed time if the saved cycles outweigh any increase in clock period. Synthesis and timing analysis are needed to measure that cost.',size=10.7,color=muted)
end()
start(21)
head(131,'Team responsibilities')
para(155,'The project divides the four milestones between two members. The table records assigned responsibilities. Individual contributions require supporting work and review in the repository.')
table(200,['Team member','Student ID','Assigned scope'],[[r['name'],r['id'],r['contribution']] for r in roster],[1.45,1.1,3.5],26,10.7)
head(312,'Course material')
para(336,'[1] I. Qamar, Design and Verification of a Superscalar Processor in Verilog, ECE447 course project specification, Nile University, Fall 2026, pp. 1–6.')
para(386,'[2] I. Qamar, Superscalar & VLIW Sheet, Fall 2026, p. 1, questions 1 and 2. These programs supply the arithmetic and register-renaming experiments.')
para(434,'[3] I. Qamar, SuperScalar CPUs, lecture 4, slides 20–25. The bubble-sort pass follows the instruction sequence on slide 21.')
head(496,'Tools and simulation records')
para(519,'Git, WSL Ubuntu and Python support the build. Icarus Verilog 12 and Verilator 5.020 run the simulations. GTKWave and Surfer display VCD traces. Yosys 0.33 was used for front-end checks. AMD UG900 informed the XSim launcher.')
for y,name,url in [(571,'EDA Playground   /   Icarus Verilog 12.0','https://www.edaplayground.com/'),(590,'RTL Studio   /   browser simulation and waveforms','https://rtlstudio.dev/'),(609,'Coddy   /   Verilog Playground','https://coddy.tech/playground/verilog')]:
    txt(L,y,name,10.5,'B');txt(R,y,url,10.5,'R',navy,'right')
    c.linkURL(url,(X(L),H-y-3,X(R),H-y+10),relative=0)
para(634,'The browser captures and console logs are in docs/evidence. ReportLab, python-pptx and PowerPoint support document production. The cover and page styling follow the supplied ECE346 Rollbook report.',size=10.7)
head(694,'AI assistance')
para(718,'OpenAI Codex assisted with planning, Verilog implementation, testbenches, the reference model, simulation, analysis, screenshots, packaging and documentation. Each member is responsible for understanding the design and verifying their own contribution.')
end()
def evidence_log(group,top,width=479):
    lines=Path('docs/evidence/EDA-'+group+'.txt').read_text().strip().splitlines()
    assert group+' PASS ' in '\n'.join(lines) and lines[-1]=='Done'
    bottom=(538+18.65*(len(lines)-1))/1080
    return shot('EDA-'+group,top,L+(span-width)/2,width,(.157,.497,.568,bottom))
start(22)
para(129,'These EDA Playground logs cover all six course benchmarks. Each row reports cycles for scalar, A, B and C, followed by the number of committed instructions and the number of configurations checked. The additional configurations vary the policy C window or renaming.')
head(192,'Sheet programs and controlled renaming')
y=evidence_log('SHEET',203)
caption(y+13,'Figure 10','Renaming saves one cycle in the four-wide Q2 run. The two-way run stays at ten.')
head(429,'Bubble sort and array updates')
y=evidence_log('LOOPS',440)
caption(y+13,'Figure 11','The window sweep gives identical cycle counts at four and sixteen entries on B03–B06.')
para(706,'The four loop programs contribute 24 runs. Each uses four standard modes and two extra window sizes. B01 and B02 contribute 16 runs, including four runs that isolate the effect of renaming.',size=11)
end()
start(23)
para(129,'The 13 directed programs exercise data, structural and control hazards. D13 also runs with four and sixteen window entries. Every trial checks the retirement stream and detects a mismatched tag, missing commit or incorrect final word.')
y=evidence_log('DIRECTED',183,466)
caption(y+13,'Figure 12','The 52 standard directed configurations and two D13 window variants passed.')
head(540,'Instruction and arithmetic checks')
y=evidence_log('UNIT',551,461)
caption(y+13,'Figure 13','U01 checks opcode behavior, U02 checks a dependency chain and U03 tests finite FP boundaries.')
para(730,'The separate 8,192-operation arithmetic stress test ran locally. The online U03 program tests the processor path for add, multiply, cancellation, overflow and underflow.',size=10.7)
end()
start(24)
para(130,'Seeds 0 through 11 generate twelve repeatable programs. The generator draws from arithmetic, aligned memory operations and forward branches. The sequential interpreter builds the expected retirements and final state before the RTL simulation begins.')
y=evidence_log('RANDOM',185,470)
caption(y+13,'Figure 14','Twelve random programs across four configurations. All 48 runs match the reference.')
head(535,'Full regression result')
table(549,['Sheet','Loops','Directed','Unit','Random','Total passed'],[[16,24,54,12,48,'154 / 154']],[1,1,1,1,1,1.35],23,11,(1,))
para(624,'The testbench checks the PC, destination, value and address at every retirement. It checks 48 registers and 256 memory words at HALT. Twelve counters cover cycles, commits, three stall causes, redirects and six execution-unit busy counts.')
para(701,'To repeat the five runs, use playground/suite/design.sv in the design pane. Select each group file in turn for the testbench. Run Icarus Verilog 12.0 with SystemVerilog enabled. The focused screenshots in Chapter 3 provide additional views of these same cases.',size=10.8)
end()

start(25)
para(129,'D11 makes the distinction between completion and retirement visible in a short simulation. The full capture shows Icarus Verilog 12.0, the two source panes, the simulation command and the console results. Figure 7 on page 14 enlarges the log and shows the matching waveform.')
shot('EDA-D11',180)
caption(569,'Figure 15','Full EDA Playground session for D11. The four PASS lines follow the policy C event log.')
head(607,'How to reproduce the result')
para(630,'Open a new SystemVerilog playground. Copy the two files from playground/eda/D11 to the matching testbench and design panes. Select Icarus Verilog 12.0 and run the simulation. Use the same inputs for all four cores.')
para(696,'Follow ID 2 in the Complete column at cycle 4 and in the Commit column at cycle 9. The result becomes available while the older multiply is still running. The reorder buffer keeps both architectural updates in program order.')
end()
c.save()
print('Generated',len(parts)+2,'pages')
