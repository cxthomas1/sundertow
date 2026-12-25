// Prototype: solar-sail courier, mid-leap. Used only to judge the pipeline.
const M = [
 {base:'#ff00ff'},                    //0 none
 {base:'#f4f1ea',type:'cloth'},       //1 suit white
 {base:'#ff7a3c',type:'cloth'},       //2 coral jacket
 {base:'#1f4fa8',type:'cloth'},       //3 deep blue under suit
 {base:'#f7c23c',type:'metal'},       //4 brass
 {base:'#a8623f',type:'skin'},        //5 skin
 {base:'#37f0e0',type:'glow'},        //6 glow
 {base:'#fff3d0',type:'hair'},        //7 hair
 {base:'#ffd34d',type:'cloth'},       //8 sail
 {base:'#23306b',type:'glass'},       //9 goggles
 {base:'#2a2f52',type:'cloth'},       //10 sole
];
const glsl = `
vec3 H(vec3 p){p-=vec3(.20,1.52,.02);p=rZ(p,.16);p=rY(p,-.62);return p;}   // head space: +z = face
vec3 T(vec3 p){p-=vec3(.06,1.08,0.);p=rZ(p,.24);p=rY(p,-.55);return p;}    // chest space
void scene(vec3 p){
 // head
 vec3 h=H(p);
 float hd=ell(h-vec3(0,.02,0),vec3(.150,.172,.160)); hd=smin(hd,ell(h-vec3(0,-.085,.035),vec3(.092,.085,.105)),.07);
 hd=smin(hd,ell(h-vec3(0,-.03,.158),vec3(.018,.026,.022)),.02);
 hd=smin(hd,ell(h-vec3(.152,-.02,.0),vec3(.022,.042,.030)),.01); U(hd,5);
 U(cap(p,vec3(.15,1.30,0),vec3(.19,1.42,.01),.055,.05),5);
 // hair: swept back mass and locks
 float hr=ell(h-vec3(0,.075,-.035),vec3(.172,.150,.172)); hr=smax(hr,-(h.z*.8-h.y*.55-.045),.03);
 hr=smin(hr,lock(h,vec3(.02,.17,.08),vec3(.10,.34,-.05),vec3(-.12,.40,-.34),.085),.03);
 hr=smin(hr,lock(h,vec3(-.08,.14,.06),vec3(-.14,.30,-.12),vec3(-.22,.28,-.42),.075),.03);
 hr=smin(hr,lock(h,vec3(.10,.12,.02),vec3(.20,.22,-.16),vec3(.10,.22,-.44),.075),.03);
 hr=smin(hr,lock(h,vec3(0.,.04,-.12),vec3(0,.08,-.32),vec3(-.05,-.04,-.50),.08),.03);
 hr=min(hr,lock(h,vec3(.06,.155,.10),vec3(.16,.20,.20),vec3(.17,.06,.20),.045));
 hr=min(hr,lock(h,vec3(-.02,.165,.11),vec3(-.05,.24,.22),vec3(-.12,.12,.22),.045)); U(hr,7);
 // goggles pushed up on brow
 vec3 g=rX(h-vec3(0,.095,.105),-.45); float gb=abs(ell(h-vec3(0,.06,-.0),vec3(.176,.17,.176)))-.008; gb=smax(gb,abs(h.y-.075+h.z*.10)-.022,.01); U(gb,10);
 g.x=abs(g.x)-.068; U(max(length(g.xy)-.062,abs(g.z-.045)-.028)-.008,4); U(ell(g-vec3(0,0,.066),vec3(.050,.050,.022)),9);
 // torso
 vec3 t=T(p);
 float to=ell(t-vec3(0,.06,0),vec3(.175,.17,.125)); to=smin(to,ell(t-vec3(0,-.13,0),vec3(.118,.14,.095)),.10); U(to,3);
 float jk=ell(t-vec3(0,.07,0),vec3(.200,.175,.150)); jk=smax(jk,-(t.y+.045+abs(t.x)*.25),.02); jk=smax(jk,-(.055-abs(t.x)+(t.y-.05)*-.30-max(0.,-t.z)*9.),.02); U(jk,2);
 float col=tor(rX(t-vec3(0,.205,0),1.45),.088,.034); U(col,1);
 vec3 bk=t-vec3(0,.03,.135); U(length(bk)-.034,6); U(tor(bk,.040,.012),4);
 // hips + belt
 vec3 hp=p-vec3(-.02,.84,0);hp=rZ(hp,.30);hp=rY(hp,-.45); U(ell(hp,vec3(.135,.105,.115)),1); U(tor(rX(hp-vec3(0,.075,0),1.57),.120,.020),4);
 // front arm punching forward: (screen right)
 vec3 s1=vec3(.215,1.20,.10),e1=vec3(.43,1.16,.26),w1=vec3(.66,1.27,.30);
 U(smin(length(p-s1)-.085,cap(p,s1,mix(s1,e1,.75),.074,.062),.03),2); U(cap(p,mix(s1,e1,.6),e1,.05,.046),3);
 U(cap(p,mix(e1,w1,.12),mix(e1,w1,.95),.058,.082),1); vec3 cf=p-mix(e1,w1,.93);cf=rZ(cf,-1.15);U(cyl(cf,.088,.020,.01),4);
 vec3 f=p-vec3(.755,1.315,.31);f=rZ(f,.35); float fi=box(f,vec3(.070,.066,.062),.035);
 for(int i=0;i<4;i++){float k=float(i);fi=smin(fi,cap(f,vec3(.050,.050-.034*k,.02),vec3(.078,.046-.033*k,.055),.024,.022),.012);} fi=smin(fi,cap(f,vec3(-.03,.055,.055),vec3(.05,.045,.085),.028,.022),.01); U(fi,3);
 // rear arm swept back
 vec3 s2=vec3(-.085,1.21,-.10),e2=vec3(-.29,1.08,-.18),w2=vec3(-.47,1.22,-.10);
 U(smin(length(p-s2)-.082,cap(p,s2,mix(s2,e2,.75),.072,.060),.03),2); U(cap(p,mix(s2,e2,.6),e2,.05,.046),3);
 U(cap(p,mix(e2,w2,.12),mix(e2,w2,.95),.056,.078),1); cf=p-mix(e2,w2,.93);cf=rZ(cf,.92);U(cyl(cf,.084,.020,.01),4);
 vec3 f2=p-vec3(-.545,1.285,-.07);f2=rZ(f2,2.4); float o=ell(f2,vec3(.068,.055,.045)); for(int i=0;i<4;i++){float k=float(i)-1.5;o=smin(o,cap(f2,vec3(.03,k*.030,0),vec3(.125-abs(k)*.012,k*.046,.018),.021,.016),.015);} U(o,3);
 // front leg: knee up
 vec3 h1=vec3(.055,.80,.07),k1=vec3(.36,.70,.20),a1=vec3(.27,.36,.17);
 U(cap(p,h1,k1,.098,.074),1); U(cap(p,k1,mix(k1,a1,.5),.070,.07),3); vec3 kp=p-k1-vec3(.03,.0,.03);U(ell(rZ(kp,.4),vec3(.066,.085,.075)),4);
 U(cap(p,mix(k1,a1,.38),a1,.078,.108),2); 
 vec3 b1=rZ(p-a1-vec3(.045,-.085,0),.42); b1=rY(b1,-.35); float bt=box(b1-vec3(.03,0,0),vec3(.145,.070,.082),.058); bt=smin(bt,ell(b1-vec3(.10,.0,0),vec3(.10,.078,.092)),.04); U(bt,2); U(box(b1-vec3(.035,-.075,0),vec3(.172,.026,.094),.022),10); U(cyl(rZ(b1-vec3(-.13,.02,0),1.57),.048,.04,.01),4); U(sph(b1,vec3(-.175,.02,0),.036),6);
 // rear leg: trailing
 vec3 h2=vec3(-.08,.80,-.07),k2=vec3(-.30,.52,-.10),a2=vec3(-.66,.46,-.16);
 U(cap(p,h2,k2,.098,.072),1); U(cap(p,k2,mix(k2,a2,.5),.068,.068),3); kp=p-k2-vec3(.01,-.02,.03);U(ell(kp,vec3(.074,.074,.07)),4);
 U(cap(p,mix(k2,a2,.38),a2,.076,.104),2);
 vec3 b2=rZ(p-a2-vec3(-.075,-.05,0),2.05+3.14159); b2.x=-b2.x; float bu=box(b2-vec3(.05,0,0),vec3(.140,.070,.080),.058); bu=smin(bu,ell(b2-vec3(.11,0,0),vec3(.10,.076,.09)),.04); U(bu,2); U(box(b2-vec3(.055,-.075,0),vec3(.168,.026,.092),.022),10);
 // sail scarf
 U(tor(rX(rZ(p-vec3(.13,1.325,0),.2),1.5),.092,.040),8);
 U(ribbon(p,vec3(.03,1.33,-.09),vec3(-.40,1.62,-.25),vec3(-.98,1.36,-.10),vec3(.15,.9,.35),.05,.20,.014),8);
 U(ribbon(p,vec3(.03,1.31,-.10),vec3(-.36,1.38,-.30),vec3(-.86,1.02,-.34),vec3(.1,.9,-.25),.045,.15,.014),2);
}
vec4 paint(int id,vec3 p,vec3 n){
 vec4 c=vec4(0);
 if(id==5){vec3 h=H(p); if(h.z>0.){ vec2 e=vec2(abs(h.x)-.064,h.y+.004); float sq=1.;
   float w=length(e/vec2(.036,.040)); if(w<1.&&e.y<.030+e.x*.2)c=vec4(1.,1.,.98,1.); vec2 ir=vec2(h.x-.064*sign(h.x)-.010,h.y+.006); if(w<1.&&length(ir/vec2(.021,.031))<1.)c=vec4(.05,.55,.62,1.); if(w<1.&&length(ir/vec2(.011,.018))<1.)c=vec4(.03,.03,.10,1.); if(length((ir-vec2(-.008,.013))/vec2(.008,.009))<1.)c=vec4(1.);
   float lid=e.y-(.030+e.x*.22-e.x*e.x*7.); if(abs(lid)<.0075&&abs(e.x)<.040)c=vec4(.10,.05,.10,1.);
   float br=e.y-(.066+e.x*.34-e.x*e.x*5.); if(abs(br)<.0095-e.x*.06&&abs(e.x)<.044)c=vec4(.93,.86,.68,1.);
   float m=h.y+.098-(h.x-.01)*(h.x-.01)*9.; if(h.x>-.045&&h.x<.055&&m<.004&&m>-.026+abs(h.x-.005)*.35)c=m<-.001&&m>-.009?vec4(1.):vec4(.42,.08,.12,1.); }}
 if(id==1){vec3 t=T(p);} 
 if(id==8){float s=sin(p.x*9.+p.y*2.);}
 return c;}
`;
export default { materials:M, glsl, camera:{ target:[-.05,1.0,0], height:2.0, yaw:0, pitch:.05 } };
