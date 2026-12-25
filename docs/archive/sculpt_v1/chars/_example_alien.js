// Prototype of the requested small, cranky invader: jetpack + ray blaster. Original design: teal skin, squash-shaped cranium,
// oversized admiral coat with self-awarded medals, tomato rocket pack with fins.
const M=[{base:'#ff00ff'},
 {base:'#5fd0b4',type:'skin',sh1:'#2f9a9a',sh2:'#1d5a7c'}, //1 skin
 {base:'#d8322f',type:'metal'},      //2 tomato enamel
 {base:'#fbf3df',type:'cloth'},      //3 cream coat
 {base:'#f4b72f',type:'metal'},      //4 gold
 {base:'#5a2a86',type:'cloth'},      //5 plum suit
 {base:'#c8d3e6',type:'metal'},      //6 chrome
 {base:'#b6ff3c',type:'glow'},       //7 ray green
 {base:'#ffb52e',type:'glass'},      //8 eye amber
 {base:'#2b2140',type:'cloth'},      //9 boot dark
 {base:'#ffd65a',type:'glow'},       //10 flame core
 {base:'#ff7a2a',type:'glow'},       //11 flame outer
];
const glsl=`
vec3 H(vec3 p){p-=vec3(.03,1.12,.05);p=rZ(p,.10);p=rY(p,-.50);return p;}
vec3 T(vec3 p){p-=vec3(-.03,.70,0.);p=rZ(p,.10);p=rY(p,-.50);return p;}
void scene(vec3 p){
 vec3 h=H(p),t=T(p);
 // cranium: wide squash with two lobes, narrow jaw, big underbite
 float c=ell(h-vec3(0,.17,-.03),vec3(.315,.225,.265)); vec3 hs=h;hs.x=abs(hs.x);
 c=smin(c,ell(hs-vec3(.155,.235,-.04),vec3(.175,.165,.20)),.08);
 c=smin(c,ell(h-vec3(0,-.07,.055),vec3(.150,.125,.140)),.12);
 c=smin(c,ell(h-vec3(0,-.135,.125),vec3(.098,.046,.070)),.05);
 vec3 e=hs-vec3(.110,.040,.180); e=rZ(e,-.30); c=smax(c,-ell(e,vec3(.092,.074,.07)),.03);     // sockets
 c=smin(c,cap(hs,vec3(.055,.135,.232),vec3(.180,.170,.195),.030,.034),.035);                      // angry brow
 c=smin(c,cap(hs,vec3(.29,.05,-.02),vec3(.385,.105,-.06),.034,.012),.03);                        // small ear fins
 float mo=box(rX(h-vec3(0,-.098,.200),.1),vec3(.082,.007,.05),.006); c=smax(c,-mo,.008); U(c,1);
 U(ell(e-vec3(-.004,-.002,-.004),vec3(.082,.064,.058)),8);
 U(cap(hs,vec3(.062,-.112,.196),vec3(.064,-.075,.204),.013,.004),3);                              // underbite teeth
 U(cap(p,vec3(-.01,.86,.02),vec3(.02,1.02,.05),.060,.055),1);
 // antenna with ball
 U(tube(h,vec3(.02,.38,-.05),vec3(.02,.52,-.06),vec3(-.13,.60,-.08),.018,.011),1); U(sph(h,vec3(-.145,.605,-.08),.040),7);
 // body + coat
 float b=ell(t-vec3(0,.02,0),vec3(.150,.185,.125)); b=smin(b,ell(t-vec3(0,-.13,.0),vec3(.150,.110,.130)),.06); U(b,5);
 float ct=ell(t-vec3(0,.03,0),vec3(.182,.195,.155)); ct=smin(ct,cap(t,vec3(0,.0,-.02),vec3(0,-.30,-.05),.165,.235),.05);
 ct=smax(ct,-(t.z-.03+abs(t.x)*-1.25+(.12-t.y)*.0+ -.055),.02); ct=smax(ct,-(t.y+.335-.05*sin(atan(t.x,t.z)*5.)),.015); ct=smax(ct,t.y-.165,.02);
 float inn=cap(t,vec3(0,.0,-.02),vec3(0,-.40,-.05),.145,.225); ct=smax(ct,-inn,.01); U(ct,3);
 float cl=abs(cap(t,vec3(0,.12,-.02),vec3(0,.27,-.05),.085,.150))-.012; cl=smax(cl,-(t.z-.03-abs(t.x)*.6),.015);cl=smax(cl,abs(t.y-.20)-.07,.012); U(cl,2);
 // epaulettes and medals
 vec3 ts=t;ts.x=abs(ts.x); vec3 ep=ts-vec3(.185,.135,0);ep=rZ(ep,.35);U(cyl(ep,.085,.020,.012),4);
 for(int i=0;i<7;i++){float a=float(i)*.9;vec3 q=ep-vec3(cos(a)*.072,-.040,sin(a)*.072);U(cap(q,vec3(0,.02,0),vec3(0,-.03,0),.013,.016),4);}
 for(int i=0;i<3;i++){vec3 q=t-vec3(-.118+.012*float(i),.060-.055*float(i),.118);U(length(q*vec3(1,1,1.6))-.021,i==1?2:4);}
 U(tor(rX(t-vec3(0,-.095,0),1.57),.150,.022),9); U(box(t-vec3(0,-.095,.150),vec3(.040,.032,.018),.008),4);
 // blaster arm (screen right)
 vec3 s1=vec3(.12,.80,.12),e1=vec3(.27,.66,.28),w1=vec3(.44,.78,.34);
 U(cap(p,s1,e1,.068,.060),3); U(cap(p,e1,w1,.060,.072),3); vec3 cu=p-mix(e1,w1,.88);cu=rZ(cu,-.95);U(cyl(cu,.082,.022,.01),2);
 float hn=sph(p,vec3(.495,.815,.355),.062); hn=smin(hn,cap(p,vec3(.50,.80,.41),vec3(.56,.835,.40),.024,.022),.01);hn=smin(hn,cap(p,vec3(.50,.77,.405),vec3(.555,.795,.40),.024,.022),.01); U(hn,1);
 // ray blaster: fins, rings, bulb
 vec3 g=p-vec3(.60,.895,.36);g=rZ(g,.12); U(cap(g,vec3(-.10,-.10,0),vec3(-.055,0.,0),.030,.036),9);
 U(ell(g-vec3(0,.02,0),vec3(.150,.080,.075)),2); U(cap(g,vec3(.12,.02,0),vec3(.33,.02,0),.030,.022),6);
 for(int i=0;i<3;i++){vec3 q=g-vec3(.165+.055*float(i),.02,0);q=rZ(q,1.57);U(cyl(q,.062-.011*float(i),.009,.006),4);} U(sph(g,vec3(.355,.02,0),.038),7);
 U(ell(g-vec3(-.02,.095,0),vec3(.060,.038,.036)),7); float fn=box(rZ(g-vec3(-.12,.08,0),-.6),vec3(.075,.030,.010),.008);U(fn,6);
 // other arm: fist on the hip
 vec3 s2=vec3(-.19,.80,-.04),e2=vec3(-.40,.62,.06),w2=vec3(-.24,.50,.16); U(cap(p,s2,e2,.068,.060),3); U(cap(p,e2,mix(e2,w2,.8),.060,.068),3); cu=p-mix(e2,w2,.75);cu=rZ(cu,.95);U(cyl(cu,.078,.020,.01),2); U(ell(p-w2-vec3(.02,-.01,.01),vec3(.066,.056,.056)),1);
 // legs tucked in hover
 vec3 h1=vec3(.055,.50,.06),k1=vec3(.18,.34,.17),a1=vec3(.07,.19,.09); U(cap(p,h1,k1,.078,.064),5);U(cap(p,k1,a1,.064,.054),5); vec3 b1=rZ(p-vec3(.105,.105,.11),.35);b1=rY(b1,-.4);U(smin(cyl(b1-vec3(-.03,.06,0),.068,.05,.02),ell(b1-vec3(.035,.0,0),vec3(.125,.062,.080)),.03),9);U(box(b1-vec3(.03,-.055,0),vec3(.13,.016,.082),.014),2);
 vec3 h2=vec3(-.10,.50,-.03),k2=vec3(-.13,.31,.05),a2=vec3(-.31,.20,-.06); U(cap(p,h2,k2,.078,.064),5);U(cap(p,k2,a2,.064,.054),5); vec3 b2=rZ(p-vec3(-.355,.13,-.06),-.75);b2=rY(b2,-.3);U(smin(cyl(b2-vec3(-.03,.06,0),.068,.05,.02),ell(b2-vec3(.035,.0,0),vec3(.125,.062,.080)),.03),9);U(box(b2-vec3(.03,-.055,0),vec3(.13,.016,.082),.014),2);
 // rocket pack: two tomato tanks, chrome nose cones, fins, flames
 for(int i=0;i<2;i++){float sd=i==0?1.:-1.;vec3 q=t-vec3(.105*sd,.02,-.235);
  float tk=cap(q,vec3(0,.14,0),vec3(0,-.14,0),.082,.092);U(tk,2);U(cap(q,vec3(0,.20,0),vec3(0,.31,0),.062,.008),6);U(tor(rX(q-vec3(0,.13,0),1.57),.084,.012),4);U(tor(rX(q-vec3(0,-.12,0),1.57),.093,.012),4);
  U(cap(q,vec3(0,-.20,0),vec3(0,-.275,0),.045,.072),6); U(box(rZ(q-vec3(.115*sd,-.14,-.02),.55*sd),vec3(.060,.095,.011),.01),6);
  U(cap(q,vec3(0,-.30,0),vec3(0,-.60,0),.060,.006),11);U(cap(q,vec3(0,-.295,.030),vec3(0,-.47,.022),.044,.006),10);}
}
vec4 paint(int id,vec3 p,vec3 n){vec4 c=vec4(0);
 if(id==8){vec3 h=H(p);h.x-=.110*sign(h.x);vec2 q=vec2(h.x-.014,h.y-.028);if(abs(q.x)<.0085+.010*smoothstep(.05,.0,abs(q.y))&&abs(q.y)<.046)c=vec4(.12,.03,.12,1.);if(length((q-vec2(-.030,.022))/vec2(.014,.011))<1.)c=vec4(1.);}
 if(id==1){vec3 h=H(p);if(h.y>.18){vec2 a=vec2(h.x-.07,h.y-.31),b=vec2(h.x+.13,h.y-.27);if(length(a/vec2(.034,.022))<1.||length(b/vec2(.026,.018))<1.||length((a-vec2(.075,-.03))/vec2(.016,.012))<1.)c=vec4(.20,.60,.62,1.);}}
 if(id==3){vec3 t=T(p);if(t.y<-.21&&t.y>-.245+.05*0.)c=vec4(.85,.20,.18,1.);}
 return c;}
`;
export default {materials:M,glsl,camera:{target:[0.05,.82,0],height:1.75,yaw:0,pitch:.04}};
