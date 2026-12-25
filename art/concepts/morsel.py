"""Concept sheet: Morsel, the jaw (kept for later). python3 art/concepts/morsel.py"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
from kit import _id
BONE='#F6F0E2'; BONE_S='#C9B8C4'; SLATE='#4a4a68'; SLATE_S='#2d2947'; RED='#d8323c'; RED_S='#8d1b3c'; VIO='#8d4bff'
def figure(jaw=1.0):
    o=[]
    # far leg, near leg
    o.append(part('M300,560 L396,560 L392,700 L372,800 L262,800 L268,700 Z',BONE,BONE_S,inside=f'<path d="M262,560 L286,560 L262,800 L240,800Z" fill="{SLATE}"/>'))
    o.append(part('M404,560 L506,560 L536,700 L548,800 L432,800 L412,700 Z',BONE,BONE_S,(-26,-10),inside=f'<path d="M506,560 L520,560 L566,800 L536,800Z" fill="{SLATE_S}"/>'))
    o.append(part('M252,792 L378,792 L384,858 L206,858 Q206,820 252,806 Z',SLATE,SLATE_S,over=f'<path d="M204,858 L386,858" stroke="{BONE}" stroke-width="12"/><path d="M200,866 L390,866" stroke="{INK}" stroke-width="9"/>'))
    o.append(part('M428,792 L556,792 L558,806 Q608,822 610,858 L426,858 Z',SLATE,SLATE_S,over=f'<path d="M424,858 L612,858" stroke="{BONE}" stroke-width="12"/><path d="M420,866 L616,866" stroke="{INK}" stroke-width="9"/>'))
    # arm on the hip (viewer's left)
    o.append(part('M232,336 Q168,346 146,420 L118,506 Q112,536 140,552 L262,592 L286,532 L214,500 L262,430 Z',BONE,BONE_S,(-14,-14)))
    o.append(part('M236,520 L312,536 Q330,560 316,590 L262,606 Q228,590 226,556 Z',SLATE,SLATE_S,(-10,-10)))
    o.append(part('M178,322 Q236,292 290,320 L276,436 Q206,452 150,418 Q150,352 178,322 Z',BONE,BONE_S,(-22,-16),inside=f'<path d="M172,350 Q196,326 232,322 L236,336 Q206,342 184,368Z" fill="#ffffff"/>'))
    # torso: waistcoat over an enamel chest
    o.append(part('M262,312 L540,312 Q586,346 566,430 L520,584 L286,584 L236,430 Q222,346 262,312 Z',BONE,BONE_S,(-30,-10)))
    o.append(part('M270,352 L352,392 L402,500 L452,392 L534,352 L552,430 L514,590 L292,590 L250,430 Z',SLATE,SLATE_S,(-26,-12),inside=f'<path d="M402,500 L402,600" stroke="{INK}" stroke-width="8"/>',over=''.join(f'<circle cx="424" cy="{y}" r="8" fill="{BRASS}" stroke="{INK}" stroke-width="5"/>' for y in (524,558))))
    o.append(f'<path d="M286,584 L520,584 L518,610 L290,610Z" fill="{SLATE_S}" stroke="{INK}" stroke-width="12" stroke-linejoin="round"/><rect x="376" y="580" width="54" height="34" fill="{BRASS}" stroke="{INK}" stroke-width="7"/>')
    # head: small slate cap, half shut eyes
    g=[]
    if jaw==1: g.append(aura('M286,300 Q270,214 306,170 Q304,212 332,226 Q330,160 372,112 Q366,176 398,200 Q410,140 446,120 Q432,172 462,208 Q488,184 500,150 Q536,220 516,300Z','M306,300 Q296,240 316,212 Q326,244 346,250 Q346,196 372,170 Q376,216 400,232 Q416,196 432,182 Q430,220 458,244 Q478,230 486,206 Q506,250 496,300Z',VIO,'#c7a6ff'))
    g.append(part('M316,300 Q306,196 402,186 Q498,196 488,300 Z',SLATE,SLATE_S,(-18,-8),inside=f'<path d="M336,232 Q352,204 392,198 L394,210 Q362,216 348,240Z" fill="#8f90b4"/>'))
    for x,f in ((364,1),(440,1)):
        g.append(f'<path d="M{x-27},254 L{x+27},254 Q{x+25},286 {x},288 Q{x-25},286 {x-27},254Z" fill="#fffdf4" stroke="{INK}" stroke-width="7"/><circle cx="{x+6}" cy="268" r="10" fill="{INK}"/><path d="M{x-32},252 L{x+32},252" stroke="{INK}" stroke-width="12"/>')
    g.append(f'<path d="M334,236 L390,244 M414,244 L470,236" stroke="{BONE}" stroke-width="11"/>')
    # one lens, on a cord: a critic
    g.append(f'<circle cx="440" cy="270" r="37" fill="#bfeaff" fill-opacity=".28" stroke="{INK}" stroke-width="15"/><circle cx="440" cy="270" r="37" fill="none" stroke="{BRASS}" stroke-width="7"/>')
    # jaw: broad bone guard with five square teeth
    J=['M282,300 L300,284 L504,284 L522,300 L532,352 Q520,424 456,444 L348,444 Q284,424 272,352 Z']
    teeth=''
    for t in range(5):
        x=300+t*41.5; h=[280,294,299,294,280][t]
        teeth+=part(f'M{x},{h} Q{x+19},{h-7} {x+38},{h} L{x+38},346 L{x},346 Z','#fffdf6','#d9cbd2',(-10,0),6)
    j=teeth+part(J[0].replace('L300,284 L504,284','L294,334 L510,334'),BONE,BONE_S,(-26,-16),inside=f'<path d="M296,342 Q300,398 344,420 L352,406 Q318,388 314,340Z" fill="#ffffff"/><path d="M392,444 L402,404 L412,444" fill="none" stroke="{BONE_S}" stroke-width="8"/>')
    j+=bolt(282,308,22,15)+bolt(522,308,22,40)
    # napkin
    check=''.join(f'<rect x="{270+c*26}" y="{420+r*26}" width="26" height="26" fill="{RED if (c+r)%2==0 else "#fff6ee"}"/>' for r in range(6) for c in range(11))
    i=_id()
    nap='M296,428 L508,428 L474,476 L404,548 L332,476 Z'
    knot=f'<clipPath id="{i}"><path d="{nap}"/></clipPath><path d="{nap}" fill="{RED}" stroke="{INK}" stroke-width="16" stroke-linejoin="round"/><g clip-path="url(#{i})">{check}<path d="M404,428 L508,428 L404,548Z" fill="{RED_S}" opacity=".34"/></g>'
    if jaw!=1: j=f'<g transform="translate({402*(1-jaw)},{430*(1-jaw)}) scale({jaw})">{j}</g>'
    o.append(knot); o.append('<g transform="translate(0,-16)">'+''.join(g)+'</g>'); o.append(j)
    # raised arm with a very small fork
    o.append(part('M520,322 Q580,304 624,334 Q650,372 640,416 L560,440 Q530,430 522,400 Z',BONE,BONE_S,(-26,-14),inside=f'<path d="M540,336 Q570,320 600,332 L596,346 Q570,338 548,352Z" fill="#fff"/>'))
    o.append(part('M566,398 L640,392 Q690,396 700,360 L716,268 L642,254 L624,330 L566,372 Z',BONE,BONE_S,(-20,-8)))
    o.append(f'<path d="M700,214 L734,122" stroke="{INK}" stroke-width="18" stroke-linecap="round"/><path d="M700,214 L734,122" stroke="#dfe6f2" stroke-width="7" stroke-linecap="round"/><path d="M722,124 L748,132 M722,126 L732,92 M735,128 L745,96 M748,132 L758,100" stroke="{INK}" stroke-width="15" stroke-linecap="round"/><path d="M722,124 L748,132 M722,126 L732,92 M735,128 L745,96 M748,132 L758,100" stroke="#dfe6f2" stroke-width="5" stroke-linecap="round"/>')
    o.append(part('M630,262 Q620,208 660,190 L712,186 Q742,204 734,250 L722,282 L642,272 Z',SLATE,SLATE_S,(-12,-10),over=f'<path d="M728,214 Q764,206 772,176" fill="none" stroke="{INK}" stroke-width="36" stroke-linecap="round"/><path d="M728,214 Q764,206 772,176" fill="none" stroke="{SLATE}" stroke-width="20" stroke-linecap="round"/><path d="M652,206 L650,244 M676,200 L676,246" stroke="{INK}" stroke-width="6"/>'))
    return ''.join(o)
stage=f'''<g><path d="M0,70 L186,70 Q190,88 208,88 Q208,108 230,108 Q230,130 252,132 L252,150 L0,150Z" fill="#e9d8b4" stroke="{INK}" stroke-width="7" stroke-linejoin="round"/><path d="M4,92 L190,92" stroke="{BRASS}" stroke-width="7"/><path d="M190,70 L330,70 L330,128 L252,150" fill="none" stroke="{INK}" stroke-width="4" stroke-dasharray="12 9"/><path d="M192,52 L328,52 M192,44 l0,16 M328,44 l0,16" stroke="{RED}" stroke-width="5"/></g>'''
SKIP=os.path.join(ROOT,'docs/concepts/_skip_idle.png')
body=('<ellipse cx="430" cy="1002" rx="270" ry="20" fill="#8fb4bd"/>'+group(figure(),20,130)+title('MORSEL',60,112,92)+note('The jaw. Villain, super heavy. Concept sketch, not a game model.',64,152,27)
 +title('BESIDE SKIP',900,215)+picture(SKIP,905,276,418)+group(figure(),1086,257,.505)+title('IN BLACK',1440,215)+group(black(figure()),1446,225,.35)
 +title('BITES THE LEDGE AWAY',900,760)+group(stage,900,774)+note('The edge moves in for 8 seconds. Then he has to chew.',900,960)
 +title('GO BIG: THE JAW',1440,612)+group(figure(1.9),1436,690,.34)+swatches([(BONE,'Bone'),(SLATE,'Slate'),(RED,'Cherry'),(BRASS,'Brass'),(VIO,'Aura')],900,1022))
sheet(sys.argv[1] if len(sys.argv)>1 else os.path.join(ROOT,'docs/concepts/morsel.png'),body)
