"""Three thumbnails for Humph. python3 art/concepts/humph_thumbs.py -> out/concepts/humph_thumbs.png"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from humph import *

def a():
    """A. THE HOOD. The ear is a hood, a small face looks out of it. Flies flat and fast."""
    o=[at(jets(210),598,482,-62,1.0)]
    o.append(part(S([(470,470,0),(560,500,0),(680,520),(780,500,0),(766,560),(700,610,0),(560,600),(450,570,0)]),PIS_S,PIS_D,(-10,-16),inside=ink('M780,500 Q766,560 700,610',26,CRM_S)))
    o.append(at(boiler(),488,408,-62,.9))
    o.append(part(S([(440,540,0),(500,500,0),(610,560),(690,620,0),(664,660,0),(560,630)]),PLUM,PLUM_S,(-8,-12))+at(slipper(),694,662,-112,.85))
    o.append(part(S([(420,560,0),(490,520,0),(560,600),(610,690,0),(572,712,0),(500,650)]),PLUM,PLUM_S,(-8,-12))+at(slipper(),602,722,-104,.9))
    o.append(at(tap(False),150,480,-4)); o.append(part(S([(350,420,0),(260,440),(188,456,0),(192,508,0),(270,500),(370,490,0)]),PIS,PIS_S,(-6,-16))+at(fist(),150,480,-4))
    o.append(part(S([(330,400,0),(430,410),(520,480),(530,560,0),(440,590,0),(360,540),(310,470,0)]),PIS,PIS_S,(-16,-20)))
    o.append(part(S([(520,470,0),(560,540),(520,600,0),(430,620,0),(420,560)]),PIS,PIS_S,(-14,-14),inside=ink('M566,540 L520,604',22,CRM)))
    o.append(part(S([(392,440),(440,470),(430,540),(370,580),(250,560,0),(250,508,0),(350,520),(368,480)]),PIS,PIS_S,(-12,-14))+at(fist(),218,528,20,.95))
    # the ear as a hood, the face in the middle of it
    o.append(at(flames(),326,300,20,1.05))
    o.append(part(S([(230,330),(226,250),(270,186),(350,170),(420,214),(430,300),(396,360),(384,420),(340,448),(300,430),(280,390,0),(244,370)]),CRM,CRM_S,(-16,-12),10))
    o.append(flat(S([(256,320),(256,260),(292,216),(350,206),(396,240),(398,300),(364,350),(340,394),(300,380)]),'#5c3350',6))
    o.append(part(S([(196,330),(236,276),(300,262),(352,286),(360,340),(320,384),(250,400),(196,388),(178,360)]),APR,APR_S,(-14,-12),9)+eye(238,318,22,-7,-8)+eye(298,306,28,-8,-8))
    o.append(part(S([(228,346),(204,356),(190,388,0),(216,384),(240,372,0),(262,382),(300,376,0),(278,346)]),CRM,CRM_S,(-3,-6),7)+bolt(338,424,16,15))
    return ''.join(o)
def b():
    """B. THE VULTURE. The head hangs forward on a long bent neck, the ear is a cowboy hat. Hard landing."""
    o=[at(boiler(),232,520,-26,.95)]
    o.append(part(S([(250,620,0),(330,600,0),(400,700),(300,740),(180,680),(96,560,0),(60,610),(70,670,0),(150,760),(260,770)]),PIS_S,PIS_D,(-12,-12),inside=ink('M96,560 Q50,610 70,670',26,CRM_S)))
    o.append(part(S([(300,680,0),(390,680,0),(330,770),(230,806,0),(204,768,0)]),PLUM,PLUM_S,(-10,-12))+at(slipper(),200,806,74,.95,-1))
    o.append(part(S([(286,520,0),(430,500,0),(474,600),(440,720,0),(296,730,0),(262,630)]),PIS,PIS_S,(-30,-10)))
    o.append(part(S([(330,690,0),(420,650,0),(520,676),(552,720),(540,800,0),(486,800,0),(476,744),(400,770)]),PLUM,PLUM_S,(-14,-12))+at(slipper(),514,820,0,1,-1))
    o.append(part(S([(300,530),(362,540),(384,630),(356,700),(420,790,0),(376,820,0),(296,720)]),PIS,PIS_S,(-12,-10))+at(fist(),404,824,60,1))
    o.append(part(S([(330,560,0),(300,460),(312,370),(372,310),(470,304),(544,350),(566,430),(546,478),(500,484),(474,440),(430,436),(424,490),(450,556,0)]),APR,APR_S,(-22,-12),10))
    o.append(eye(420,362,32,9,3)+eye(500,370,25,7,3)+part(S([(504,406),(470,414),(444,446,0),(482,444),(512,434),(536,446),(576,452,0),(546,414)]),CRM,CRM_S,(-3,-7),7)+ink(S([(500,470),(524,462),(544,470)],False),7))
    o.append(at(flames(),412,214,4,1.05)+at(ear(),420,268,-82,1.02)+bolt(322,266,16,15))
    o.append(at(tap(False),660,566,4,1,-1)+part(S([(396,520),(440,508),(600,540,0),(596,596,0),(470,610),(400,586)]),PIS,PIS_S,(-6,-18))+at(fist(),648,566,4,1,-1))
    return ''.join(o)
if __name__=='__main__':
    body=title('HUMPH: THREE THUMBNAILS',50,80,54)
    rows=((a,'A. THE HOOD','A small face looks out of the ear. Flies flat.',170,740,30),(b,'B. THE VULTURE','The ear is a cowboy hat. Hard landing.',190,866,10),(figure,'C. THE ARMCHAIR','His head is a frown. Sits in the air as if at home.',175,790,20))
    for i,(f,t,n,top,bot,dx) in enumerate(rows):
        x=40+i*590; g=f(); body+=group(g,x+dx-20,800-bot*.68,.68)+title(t,x+20,150,32)+note(n,x+20,184,22)
        k=64/(bot-top); body+=group(black(g),x+50,1000-bot*k,k)+group(g,x+170,1000-bot*k,k)
        k*=2; body+=group(black(g),x+320,1010-bot*k,k)
    sheet(sys.argv[1] if len(sys.argv)>1 else os.path.join(ROOT,'out/concepts/humph_thumbs.png'),body+note('64 px high',100,1040,20)+note('64 px high',690,1040,20)+note('64 px high',1280,1040,20),1800,1070,0)
