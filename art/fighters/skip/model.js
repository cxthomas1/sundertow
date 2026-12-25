// SKIP, the giant's left boot. Small springy runner. Her left shoe is a piece of the giant: normal size, enamel, bolted, with a rocket heel and an aura. Light yellow and cream, tomato red hair and lace, dark skin.
const M=[{name:'none',base:'#ff00ff'},
 {name:'skin',base:'#96593a',type:'skin',sh1:'#74402f',sh2:'#4d2426',line:'#35161a'},
 {name:'yellow',base:'#ffc928',type:'enamel',sh1:'#df8a16',sh2:'#a4530f',hi:'#fff3bd',line:'#5a2a08'},
 {name:'cream',base:'#fbf2de',type:'cloth',sh1:'#c3b3c4',sh2:'#83749a',line:'#4a3a55'},
 {name:'red',base:'#e8392c',type:'hair',sh1:'#ad1335',sh2:'#700a31',hi:'#ff9a6e',line:'#4a0820'},
 {name:'brass',base:'#eaa632',type:'metal'},
 {name:'sole',base:'#3a3357',type:'cloth',sh1:'#28213f',sh2:'#1a142c',line:'#120d20'},
 {name:'shirt',base:'#2f5fb8',type:'cloth',sh1:'#263c93',sh2:'#1d2363',line:'#141a45'},
 {name:'steel',base:'#c9d2e4',type:'metal'},
 {name:'jacket',base:'#ffc928',type:'cloth',sh1:'#e08c1a',sh2:'#a4530f',line:'#5a2a08'},
 {name:'flame',base:'#5ff2ff',type:'glow'}];
const bones={
 pelvis:{parent:null,pos:[0,.80,0]}, chest:{parent:'pelvis',pos:[0,.95,0]}, head:{parent:'chest',pos:[0,1.225,.01]},
 uarm_n:{parent:'chest',pos:[-.150,1.165,0]}, farm_n:{parent:'uarm_n',pos:[-.150,.945,0]}, hand_n:{parent:'farm_n',pos:[-.150,.735,0]},
 uarm_f:{parent:'chest',pos:[.150,1.165,0]}, farm_f:{parent:'uarm_f',pos:[.150,.945,0]}, hand_f:{parent:'farm_f',pos:[.150,.735,0]},
 thigh_n:{parent:'pelvis',pos:[-.082,.77,0]}, shin_n:{parent:'thigh_n',pos:[-.082,.430,0]}, foot_n:{parent:'shin_n',pos:[-.082,.092,0]},
 thigh_f:{parent:'pelvis',pos:[.082,.77,0]}, shin_f:{parent:'thigh_f',pos:[.082,.425,0]}, foot_f:{parent:'shin_f',pos:[.082,.085,0]},
 lace0:{parent:'shin_n',pos:[-.082,0.262,-.100],chain:'lace',index:0,dir:[-1,.25,0,0]}, lace1:{parent:'lace0',pos:[-.082,0.166,-.100],chain:'lace',index:1}, lace2:{parent:'lace1',pos:[-.082,0.070,-.100],chain:'lace',index:2}, lace3:{parent:'lace2',pos:[-.082,-0.026,-.100],chain:'lace',index:3}, lace4:{parent:'lace3',pos:[-.082,-0.122,-.100],chain:'lace',index:4} };
const LACE=['lace0','lace1','lace2','lace3','lace4'];
const parts=[
 // ---- head
 {name:'head',bone:'head',mat:1,bound:[[0,.15,.0],.30],res:.011,sdf:`
   vec3 q=p;q.x=abs(q.x);
   float d=ell(p-vec3(0,.195,-.012),vec3(.150,.150,.158));                                  // skull
   d=smin(d,ell(q-vec3(.052,.110,.066),vec3(.088,.080,.086)),.045);                            // cheeks
   float jaw=box(rX(p-vec3(0,.066,.052),-.20),vec3(.066,.046,.074),.034); d=smin(d,jaw,.060);   // flat, tapered jaw
   d=smin(d,ell(p-vec3(0,.026,.108),vec3(.036,.026,.030)),.040);                              // chin
   d=smax(d,dot(q-vec3(.150,.10,.02),normalize(vec3(.90,-.42,.10)))-.012,.030);                 // plane cut from cheek to jaw
   d=smin(d,lock(p,vec3(0,.158,.140),vec3(0,.128,.176),vec3(0,.102,.158),.017),.016);          // small wedge nose
   return d;`},
 {name:'ear',bone:'head',mat:1,bound:[[0,.130,-.030],.23],res:.0085,sdf:`vec3 a=p;a.x=abs(a.x);vec3 q=rZ(rY(a-vec3(.158,.132,-.030),.42),-.16); float d=smax(ell(q,vec3(.020,.050,.036)),-ell(q-vec3(.017,.004,.004),vec3(.012,.030,.019)),.008); return d;`},
 {name:'neck',bone:'chest',mat:1,bound:[[0,.28,0],.12],sdf:`cap(p,vec3(0,.20,-.01),vec3(0,.33,.0),.055,.050)`},
 {name:'hair',bone:'head',mat:4,bound:[[0,.24,-.12],.56],res:.012,sdf:`
   vec3 q=p;q.x=abs(q.x);
   float cap0=ell(p-vec3(0,.212,-.030),vec3(.172,.160,.180));
   float line=p.z*.80-(p.y-.215)*.62-.052-q.x*.10;                                            // hairline: high at the brow, down behind the ear
   float d=smax(cap0,line,.020); d=smax(d,-(p.y-.050+max(0.,p.z+.02)*1.6),.02);
   d=smin(d,lock(p,vec3(-.01,.30,.085),vec3(.0,.53,-.04),vec3(0,.50,-.43),.128),.045);           // the big flipped wave
   d=smin(d,lock(p,vec3(.02,.235,-.09),vec3(.02,.27,-.30),vec3(0,.43,-.45),.112),.040);
   d=smin(d,lock(p,vec3(0,.150,-.11),vec3(0,.12,-.28),vec3(0,.235,-.40),.098),.035);
   d=smin(d,lock(p,vec3(0,.085,-.10),vec3(0,.030,-.22),vec3(0,.075,-.31),.070),.030);
   d=smin(d,lock(q,vec3(.150,.215,.010),vec3(.176,.160,.030),vec3(.150,.082,.040),.030),.018);     // sideburn in front of the ear
   return d;`},
 {name:'fringe',bone:'head',mat:4,bound:[[0,.27,.13],.24],res:.0095,sdf:`
   float d=lock(p,vec3(-.030,.345,.075),vec3(-.115,.372,.200),vec3(-.150,.222,.150),.050);
   d=min(d,lock(p,vec3(.010,.350,.085),vec3(-.020,.345,.225),vec3(-.055,.232,.190),.040));
   d=min(d,lock(p,vec3(.045,.345,.075),vec3(.100,.345,.200),vec3(.120,.236,.160),.042)); return d;`},
 {name:'clip',bone:'head',mat:5,bound:[[-.176,.268,.018],.08],res:.008,sdf:`vec3 q=rZ(rY(p-vec3(-.176,.268,.018),-1.25),0.);return max(length(q.xy)-.036,abs(q.z)-.016)-.006;`},
 // ---- torso: shirt, bib overalls, cropped jacket
 {name:'torso',bone:'chest',mat:7,bound:[[0,.08,0],.30],res:.012,sdf:`float d=ell(p-vec3(0,.120,0),vec3(.142,.135,.105));return smin(d,ell(p-vec3(0,-.05,0),vec3(.100,.120,.086)),.10);`},
 {name:'bib',bone:'chest',mat:3,bound:[[0,.03,.03],.24],res:.013,sdf:`float d=ell(p-vec3(0,.110,.002),vec3(.146,.145,.112));d=smin(d,ell(p-vec3(0,-.06,.002),vec3(.112,.13,.098)),.10);
   d=smax(d,p.y-.105+max(0.,abs(p.x)-.055)*2.2,.014);return d;`},
 {name:'straps',bone:'chest',mat:3,bound:[[0,.14,.02],.22],res:.012,sdf:`vec3 q=p;q.x=abs(q.x);float d=abs(ell(q-vec3(0,.120,0),vec3(.152,.147,.117)))-.008;return smax(d,max(abs(q.x-.062)-.017,.04-q.y),.006);`},
 {name:'jacket',bone:'chest',mat:9,bound:[[0,.13,0],.27],res:.013,sdf:`float d=ell(p-vec3(0,.120,-.006),vec3(.182,.160,.146));d=smax(d,-(p.y-.005-abs(p.x)*.10),.02);
   d=smax(d,-(ell(p-vec3(0,.115,0),vec3(.150,.150,.112))),.012); d=smax(d,-(.082-abs(p.x)+(p.y-.1)*.18-max(0.,-p.z)*8.),.018);return d;`},
 {name:'collar',bone:'chest',mat:9,bound:[[0,.24,0],.18],res:.010,sdf:`vec3 q=rX(p-vec3(0,.232,-.012),1.35);float d=tor(q,.090,.033);return smax(d,-(.050-abs(p.x)-max(0.,-p.z)*8.),.012);`},
 {name:'button',bone:'chest',mat:5,sides:false,bound:[[0,.075,.11],.10],res:.009,sdf:`vec3 q=p;q.x=abs(q.x);return length((q-vec3(.060,.072,.103))*vec3(1,1,1.4))-.018;`},
 {name:'hips',bone:'pelvis',mat:3,bound:[[0,-.0,0],.24],sdf:`float d=ell(p-vec3(0,.02,0),vec3(.128,.115,.108));vec3 q=p;q.x=abs(q.x);return smin(d,ell(q-vec3(.07,-.05,0),vec3(.085,.085,.095)),.05);`},
 {name:'belt',bone:'pelvis',mat:5,bound:[[0,.09,0],.18],res:.011,sdf:`vec3 q=rX(p-vec3(0,.095,0),1.5708);q.y*=1.18;return tor(q,.114,.016);`},
 // ---- arms
 {name:'uarm',bone:'uarm',sides:true,mat:9,bound:[[0,-.08,0],.20],res:.011,sdf:`float d=sph(p,vec3(-.005,0,0),.072);d=smin(d,cap(p,vec3(0),vec3(0,-.165,0),.064,.066),.03);return smax(d,-(p.y+.185),.012);`},
 {name:'elbow',bone:'uarm',sides:true,mat:7,bound:[[0,-.18,0],.12],res:.010,sdf:`cap(p,vec3(0,-.12,0),vec3(0,-.215,0),.050,.048)`},
 {name:'farm',bone:'farm',sides:true,mat:1,bound:[[0,-.10,0],.18],res:.010,sdf:`cap(p,vec3(0,0,0),vec3(0,-.165,0),.043,.037)`},
 {name:'cuff',bone:'farm',sides:true,mat:3,bound:[[0,-.13,0],.14],res:.011,sdf:`float d=cap(p,vec3(0,-.085,0),vec3(0,-.185,0),.046,.068);return smax(d,-(p.y+.205),.012);`},
 {name:'cuffring',bone:'farm',sides:true,mat:4,bound:[[0,-.19,0],.11],res:.011,sdf:`cyl(p-vec3(0,-.196,0),.073,.014,.009)`},
 {name:'fist',bone:'hand',sides:true,mat:3,tag:'fist',bound:[[0,-.055,.005],.13],res:.011,sdf:`
   float d=box(p-vec3(0,-.058,.0),vec3(.046,.058,.052),.030); for(int i=0;i<4;i++){float k=float(i)-1.5;d=smin(d,cap(p,vec3(.012,-.088,.012+k*.026-.012),vec3(-.034,-.100,k*.026),.020,.018),.010);}
   d=smin(d,cap(p,vec3(-.020,-.030,.050),vec3(-.040,-.082,.052),.020,.017),.010);return d;`},
 // ---- legs. near leg carries the boot
 {name:'thigh',bone:'thigh',sides:true,mat:3,bound:[[0,-.15,0],.27],sdf:`cap(p,vec3(0,0,0),vec3(0,-.31,.0),.094,.070)`},
 {name:'knee',bone:'shin',sides:true,mat:5,bound:[[0,.0,.05],.11],res:.012,sdf:`float d=ell(p-vec3(0,.005,.045),vec3(.052,.062,.042));return d;`},
 {name:'shin_n',bone:'shin_n',mat:3,bound:[[0,-.10,0],.22],sdf:`float d=cap(p,vec3(0,0,0),vec3(0,-.20,0),.069,.072);return smax(d,-(p.y+.225),.012);`},
 {name:'shin_f',bone:'shin_f',mat:3,bound:[[0,-.14,0],.24],sdf:`float d=cap(p,vec3(0,0,0),vec3(0,-.23,0),.069,.074);return smax(d,-(p.y+.262),.012);`},
 {name:'sock_f',bone:'shin_f',mat:4,bound:[[0,-.28,0],.12],sdf:`cap(p,vec3(0,-.22,0),vec3(0,-.33,0),.044,.044)`},
 {name:'shoe_f',bone:'foot_f',mat:7,bound:[[0,-.02,.05],.22],res:.013,sdf:`float d=ell(p-vec3(0,-.012,-.01),vec3(.058,.062,.075));d=smin(d,ell(p-vec3(0,-.030,.085),vec3(.056,.044,.080)),.05);return smax(d,-(p.y+.055),.01);`},
 {name:'shoesole_f',bone:'foot_f',mat:3,bound:[[0,-.065,.05],.18],res:.012,sdf:`box(p-vec3(0,-.066,.040),vec3(.060,.020,.128),.018)`},
 {name:'sock_n',bone:'shin_n',mat:4,tag:'noboot',bound:[[0,-.14,0],.24],sdf:`cap(p,vec3(0,-.18,0),vec3(0,-.325,0),.046,.044)`},
 {name:'toes_n',bone:'foot_n',mat:4,tag:'noboot',bound:[[0,-.05,.05],.20],sdf:`float d=ell(p-vec3(0,-.030,.0),vec3(.048,.050,.062));return smin(d,ell(p-vec3(0,-.050,.070),vec3(.048,.034,.070)),.05);`},
 // ---- THE BOOT: shaft on the shin, foot on the foot bone, bolt at the ankle, rocket in the heel
 {name:'bootshaft',bone:'shin_n',mat:2,tag:'boot',big:true,bound:[[0,-.235,0],.17],res:.0095,sdf:`
   vec3 q=p-vec3(0,-.240,-.004); float r=.082+.016*smoothstep(-.07,.09,q.y); vec2 a=abs(q.xz*vec2(1.06,1.)); float oct=max(max(a.x,a.y),(a.x+a.y)*.7071); float d=(oct-r)*.94; d=smax(d,abs(q.y)-.092,.018); return d;`},
 {name:'bootcuff',bone:'shin_n',mat:3,tag:'boot',big:true,bound:[[0,-.150,0],.15],res:.009,sdf:`vec3 q=p-vec3(0,-.150,-.004);vec2 a=abs(q.xz*vec2(1.06,1.));float oct=max(max(a.x,a.y),(a.x+a.y)*.7071);return smax(oct-.106,abs(q.y)-.020,.012);`},
 {name:'bootfoot',bone:'foot_n',mat:2,tag:'boot',big:true,bound:[[0.000,0.000,0.049],0.239],res:0.0099,sdf:`p/=0.54;vec3 q=p; float d=box(q-vec3(0,.010,-.035),vec3(.158,.150,.170),.060); float toe=box(rX(q-vec3(0,-.020,.225),.16),vec3(.172,.112,.165),.085); d=smin(d,toe,.075);
   d=smax(d,dot(q-vec3(0,.115,.16),normalize(vec3(0,.80,.60))),.03); d=smax(d,-(q.y+.088),.012); d=smax(d,q.y-.135,.03); return (d)*0.54;`},
 {name:'toecap',bone:'foot_n',mat:3,tag:'boot',big:true,bound:[[0.000,-0.011,0.146],0.163],res:0.0087,sdf:`p/=0.54;vec3 q=p;float d=box(rX(q-vec3(0,-.020,.225),.16),vec3(.183,.122,.176),.092);d=smax(d,dot(q-vec3(0,.125,.165),normalize(vec3(0,.80,.60))),.03);d=smax(d,.245-q.z+abs(q.x)*.12,.012);return (smax(d,-(q.y+.088),.010))*0.54;`},
 {name:'bootsole',bone:'foot_n',mat:6,tag:'boot',big:true,bound:[[0.000,-0.065,0.049],0.239],res:0.0099,sdf:`p/=0.54;vec3 q=p-vec3(0,-.122,.095); q.y-=max(0.,q.z-.16)*.28; float d=box(q,vec3(.186,.046,.328),.030); return (d)*0.54;`},
 {name:'bolt',bone:'foot_n',sides:false,mat:5,tag:'boot',big:true,bound:[[-0.089,0.016,-0.016],0.071],res:0.0072,sdf:`p/=0.54;vec3 q=p-vec3(-.166,.035,-.030);vec2 a=abs(q.yz);float hx=max(a.x*.866+a.y*.5,a.y)-.056;float d=smax(hx,abs(q.x)-.026,.010);return (smax(d,-box(q-vec3(-.03,0,0),vec3(.016,.010,.09),.002),.004))*0.54;`},
 {name:'bolt2',bone:'foot_n',mat:5,tag:'boot',big:true,bound:[[0.089,0.016,-0.016],0.066],res:0.0074,sdf:`p/=0.54;vec3 q=p-vec3(.166,.035,-.030);vec2 a=abs(q.yz);return (smax(max(a.x*.866+a.y*.5,a.y)-.056,abs(q.x)-.026,.010))*0.54;`},
 {name:'rocket',bone:'foot_n',mat:8,tag:'boot',big:true,bound:[[0.000,-0.011,-0.130],0.104],res:0.0074,sdf:`p/=0.54;float d=cap(p,vec3(0,-.02,-.17),vec3(0,-.045,-.285),.062,.092);d=smax(d,-(p.z+.285)*1.-p.y*.18,.008);return (smax(d,-(cap(p,vec3(0,-.03,-.22),vec3(0,-.05,-.36),.035,.082)),.006))*0.54;`},
 {name:'rocketglow',bone:'foot_n',mat:10,tag:'boot',big:true,bound:[[0.000,-0.022,-0.130],0.055],res:0.0074,sdf:`p/=0.54;return (ell(p-vec3(0,-.036,-.248),vec3(.050,.050,.024)))*0.54;`},
 {name:'bootlace',bone:'foot_n',mat:4,tag:'boot',big:true,bound:[[0.000,0.054,0.054],0.120],res:0.0072,sdf:`p/=0.54;vec3 q=p;q.x=abs(q.x);float d=1.;for(int i=0;i<3;i++){float k=float(i);vec3 a=vec3(0,.135-.030*k,.115+.045*k);d=min(d,cap(q,a,a+vec3(.100,-.030,.030),.016,.014));}return (d)*0.54;`},
 {name:'bow',bone:'shin_n',mat:4,tag:'boot',big:true,bound:[[-.01,-.215,.12],.12],res:.0085,sdf:`float d=sph(p,vec3(0,-.215,.098),.017);d=smin(d,lock(p,vec3(0,-.215,.10),vec3(-.075,-.165,.135),vec3(-.100,-.240,.115),.020),.007);d=smin(d,lock(p,vec3(0,-.215,.10),vec3(.068,-.165,.135),vec3(.094,-.240,.115),.020),.007);return d;`},
 {name:'lace',chain:LACE,mat:4,tag:'boot',width:.05,box:[[-.05,-.52,-.04],[.05,.04,.04]],res:.011,sdf:`float d=box(p-vec3(0,-.235,0),vec3(.022,.250,.011),.010);return d;`},
 {name:'lacetip',bone:'lace4',mat:5,tag:'boot',bound:[[0,-.10,0],.08],res:.009,sdf:`cap(p,vec3(0,-.080,0),vec3(0,-.135,0),.019,.013)`},
];
const paint=`
#ifdef CURRENT_RENDERER
#define BROW enc(s1_c[4])*.92   // in the game: the hair colour of the palette, in shade
#else
#define BROW vec3(.62,.09,.16)  // in the sculpt tool there is only the first palette
#endif
vec4 paint(int part,vec3 p,vec3 n,int expr){
 vec4 c=vec4(0.);
 if(part==0&&p.z>0.02){ // face. expr: 0 idle 1 attack 2 hurt 3 ko 4 happy 5 blink 6 shout
  float sx=sign(p.x);vec2 h=vec2(abs(p.x)-.068,p.y-.150);
  float op=1.;if(expr==1)op=.82;if(expr==6)op=1.08;
  vec2 er=vec2(.037,.046*op);float cut=h.y-(.034*op+h.x*.20-h.x*h.x*6.);if(expr==1)cut=h.y-(.016+h.x*.55);
  float e=length(h/er); bool closed=(expr==2||expr==4||expr==5);
  if(!closed&&expr!=3){ if(e<1.&&cut<0.)c=vec4(1.,.99,.96,2.);
   vec2 ir=vec2(p.x-.068*sx-.011,h.y+.002);if(e<1.&&cut<0.&&length(ir/vec2(.023,.034))<1.)c=vec4(.16,.50,.86,2.);if(e<1.&&cut<0.&&length(ir/vec2(.013,.021))<1.)c=vec4(.05,.04,.14,2.);
   if(length((ir-vec2(-.010,.015))/vec2(.009,.010))<1.&&cut<0.)c=vec4(1.,1.,1.,2.);
   if(e<1.06&&cut>-.003&&cut<.010)c=vec4(.13,.05,.10,2.); if(h.x>.026&&h.x<.052&&abs(h.y-(.024*op+(h.x-.026)*.55))<.006)c=vec4(.13,.05,.10,2.); }
  if(closed){float y=expr==4?h.y+.004-(.016-h.x*h.x*17.):expr==2?abs(h.y)-(.024+ -h.x*.62):h.y+.012+(.010-h.x*h.x*10.);if(abs(h.x)<.036&&abs(y)<(expr==2?.0065:.0062))c=vec4(.13,.05,.10,2.);}
  if(expr==3){vec2 q=abs(h);if(max(q.x,q.y)<.030&&abs(q.x-q.y)<.008)c=vec4(.13,.05,.10,2.);}
  float bs=expr==1?-.62:expr==6?-.45:expr==2?.45:expr==4?-.05:-.12;float by=expr==1?.050:expr==2?.058:expr==4?.076:.068; float br=h.y-(by-bs*h.x*.8-h.x*h.x*5.);if(abs(br)<.0105-max(0.,h.x)*.11&&h.x>-.040&&h.x<.046)c=vec4(BROW,2.);
  vec2 m=vec2(p.x-.006,p.y-.052);
  if(expr==0||expr==5){float y=m.y-m.x*m.x*7.;if(abs(y)<.0052&&abs(m.x)<.038)c=vec4(.24,.07,.10,2.);if(length(m-vec2(.040,.014))<.0065)c=vec4(.24,.07,.10,2.);}
  if(expr==1){float y=abs(m.y+.002)-.016+m.x*m.x*4.;if(y<0.&&abs(m.x)<.044)c=abs(m.y+.002)<.0022||abs(abs(m.x)-.016)<.0016?vec4(.45,.36,.45,2.):vec4(1.,.98,.94,2.);if(y>=0.&&y<.005&&abs(m.x)<.047)c=vec4(.24,.07,.10,2.);}
  if(expr==4||expr==6){float w=expr==6?.036:.042;float y=m.y-.012-m.x*m.x*3.;float b=m.y+(expr==6?.044:.026)-m.x*m.x*(expr==6?26.:14.);if(y<0.&&b>0.&&abs(m.x)<w)c=y>-.011?vec4(1.,.98,.94,2.):b<.014?vec4(.95,.42,.40,2.):vec4(.38,.06,.12,2.);}
  if(expr==2){vec2 q=m;float y=abs(q.y+.004-sin(q.x*150.)*.005)-.0055;if(y<0.&&abs(q.x)<.034)c=vec4(.24,.07,.10,2.);}
  if(expr==3){if(length(m/vec2(.020,.024))<1.)c=vec4(.38,.06,.12,2.);}
  if(c.a==0.&&length(vec2(abs(p.x)-.098,p.y-.092)/vec2(.026,.013))<1.)c=vec4(.70,.33,.23,1.);
 }
 return c;}
`;
export default { bones, parts, paint, materials:M, aura:{tag:'boot',without:['lace','lacetip'],color:'#1c8dff'}, chains:{lace:{bones:LACE,len:.096,stiff:.12,drag:.10,gravity:.6}},
 stance:{p:[0,.95,0],pr:[2,34,0],c:[7,30,0],h:[-1,26,0],hn:[.42,-.42,.22],hf:[.40,-.30,-.30],en:[-.6,-.6,.55],ef:[-.5,-.7,-.4],fn:[.20,0,.16],ff:[-.30,0,-.14],kn:[1,0,.30],kf:[1,0,.1],tn:[0,24],tf:[0,34]},
 camera:{target:[.02,.80,0],height:1.95}, palettes:[
  {name:'Sunny'}, {name:'Rust Belt',aura:'#ff8a1c',mats:{2:'#d9552c',9:'#d9552c',4:'#33b7c4',7:'#4b3a66'}}, {name:'Deep Space',aura:'#b04dff',mats:{2:'#3b4fd0',9:'#3b4fd0',4:'#ffd24a',7:'#7a2f8f',3:'#e6ecff'}}, {name:'Mint',aura:'#ff4f8f',mats:{2:'#5fd6a4',9:'#5fd6a4',4:'#ff6f91',7:'#2d5f7a'}} ] };
