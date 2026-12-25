// Sculpt kernel (runs in headless Chromium). One model definition gives: posed key art (ray-marched) and the in-game mesh.
// MODEL SPACE: front = +z, up = +y, NEAR side (toward the camera when facing right) = -x. Units: a normal fighter is 1.8 tall.
// POSE SPACE for vectors: [forward, up, near].
(() => {
const V = { add:(a,b)=>[a[0]+b[0],a[1]+b[1],a[2]+b[2]], sub:(a,b)=>[a[0]-b[0],a[1]-b[1],a[2]-b[2]], mul:(a,s)=>[a[0]*s,a[1]*s,a[2]*s], dot:(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2],
  cross:(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]], len:a=>Math.hypot(...a), norm:a=>{const l=Math.hypot(...a)||1;return[a[0]/l,a[1]/l,a[2]/l]} };
// 3x3 as array of column vectors [x,y,z]
const M = { I:()=>[[1,0,0],[0,1,0],[0,0,1]], mv:(m,v)=>[0,1,2].map(i=>m[0][i]*v[0]+m[1][i]*v[1]+m[2][i]*v[2]), mm:(a,b)=>b.map(c=>M.mv(a,c)), t:m=>[0,1,2].map(i=>[m[0][i],m[1][i],m[2][i]]),
  rx:d=>{const a=d*Math.PI/180,c=Math.cos(a),s=Math.sin(a);return[[1,0,0],[0,c,s],[0,-s,c]]}, ry:d=>{const a=d*Math.PI/180,c=Math.cos(a),s=Math.sin(a);return[[c,0,-s],[0,1,0],[s,0,c]]}, rz:d=>{const a=d*Math.PI/180,c=Math.cos(a),s=Math.sin(a);return[[c,s,0],[-s,c,0],[0,0,1]]} };
const fun = v => [-v[2], v[1], v[0]];                       // pose space -> model space
const LTT = r => M.mm(M.rx(r[0]||0), M.mm(M.rz(r[2]||0), M.ry(-(r[1]||0))));  // [lean forward, twist to camera, tilt to camera]
const LIMB = (dir, zref) => { const y=V.mul(V.norm(dir),-1); let z=V.sub(zref,V.mul(y,V.dot(zref,y))); if(V.len(z)<1e-4) z=V.sub([0,0,1],V.mul(y,y[2])); z=V.norm(z); return [V.cross(y,z),y,z] };
function ik(S, T, pole, a, b) { let d=V.sub(T,S), L=V.len(d); const mx=(a+b)*.9995, mn=Math.abs(a-b)+.001; if(L<1e-5){d=[0,-1,0];L=mn} if(L>mx){T=V.add(S,V.mul(d,mx/L));L=mx} if(L<mn)L=mn;
  const n=V.norm(d); let p=V.sub(pole,V.mul(n,V.dot(pole,n))); p=V.len(p)<1e-4?[0,0,1]:V.norm(p); const x=(a*a-b*b+L*L)/(2*L), h=Math.sqrt(Math.max(0,a*a-x*x)); return [V.add(V.add(S,V.mul(n,x)),V.mul(p,h)), V.add(S,V.mul(n,L))] }
const DEF = { p:[0,1,0], pr:[0,28,0], c:[4,24,0], h:[0,18,0], hn:[.35,-.55,.25], hf:[.45,-.45,-.2], en:[-.5,-.6,.5], ef:[-.4,-.7,-.5], fn:[-.18,0,.22], ff:[.22,0,-.2], kn:[1,0,.35], kf:[1,0,-.1], tn:[0,32], tf:[0,8], spin:0, off:[0,0], x:0 };
function solve(model, pose) {
  const P = Object.assign({}, DEF, model.stance||{}, pose||{}), B = model.bones, R = {}, J = n => B[n].pos, out = {};
  const leg = V.len(V.sub(J('thigh_n'),J('shin_n')))+V.len(V.sub(J('shin_n'),J('foot_n'))), hy=J('pelvis')[1];
  const set = (n,rot,pos) => out[n]={r:rot,p:pos,s:(P.sc&&P.sc[n])||1}, child=(n,par)=>V.add(out[par].p,M.mv(out[par].r,V.sub(J(n),J(par))));
  set('pelvis',LTT(P.pr),fun([P.p[0]*leg,hy+(P.p[1]-1)*leg,P.p[2]*leg])); set('chest',LTT(P.c),child('chest','pelvis')); set('head',LTT(P.h),child('head','chest'));
  for (const s of ['n','f']) { const sg=s==='n'?1:-1;
    const S=child('uarm_'+s,'chest'),a=V.len(V.sub(J('farm_'+s),J('uarm_'+s))),b=V.len(V.sub(J('hand_'+s),J('farm_'+s))),pole=fun(P['e'+s]); const [E,H]=ik(S,V.add(S,V.mul(fun(P['h'+s]),a+b)),pole,a,b), zr=V.mul(pole,-1);
    set('uarm_'+s,LIMB(V.sub(E,S),zr),S); set('farm_'+s,LIMB(V.sub(H,E),zr),E); const hr=P['r'+s]||[0,0,0]; set('hand_'+s,M.mm(out['farm_'+s].r,LTT(hr)),H);
    const T=child('thigh_'+s,'pelvis'),a2=V.len(V.sub(J('shin_'+s),J('thigh_'+s))),b2=V.len(V.sub(J('foot_'+s),J('shin_'+s))),kp=fun(P['k'+s]),f=P['f'+s]; const [K,A]=ik(T,fun([f[0]*leg,J('foot_'+s)[1]+f[1]*leg,f[2]*leg]),kp,a2,b2);
    set('thigh_'+s,LIMB(V.sub(K,T),kp),T); set('shin_'+s,LIMB(V.sub(A,K),kp),K); const t=P['t'+s]; set('foot_'+s,M.mm(M.rx(-(t[0]||0)),M.ry(-(t[1]||0))),A); }
  for (const n in B) if(!out[n]) { const b=B[n], par=b.parent; let r=out[par].r; const loc=(P.b&&P.b[n])||[0,0,0]; let pos=child(n,par);
    if (b.aim) { const w=(P.w&&(Array.isArray(P.w)?P.w:P.w[n]))||b.aimDefault||[0,0,0], a=w[0]*Math.PI/180, d=(w[1]||0)*Math.PI/180, dir=fun([Math.cos(a)*Math.cos(d),Math.sin(a)*Math.cos(d),Math.sin(d)]); // local +y points along the aim
      const y=V.norm(dir); let z=fun([-Math.sin(a),Math.cos(a),0]); z=V.norm(V.sub(z,V.mul(y,V.dot(z,y)))); r=M.mm([V.cross(y,z),y,z],M.ry(w[2]||0)); }
    else if (b.chain!==undefined) { const c=(P.ch&&(Array.isArray(P.ch)?P.ch:P.ch[b.chain]))||b.dir||[-1,-.35,0], i=b.index||0, k=(c[3]||0)*i; const dir=M.mv(M.rx(-k),fun(c.slice(0,3))); r=LIMB(dir,[0,1,.2]); if(i>0) pos=V.add(out[par].p,V.mul(V.mul(out[par].r[1],-1),V.len(V.sub(J(n),J(par))))); }
    else r=M.mm(r,LTT(loc)); set(n,r,pos); }
  if (P.spin||P.off[0]||P.off[1]) { const c=[0,hy*1.12,0], Rs=M.rx(-P.spin), o=fun([P.off[0]*leg,P.off[1]*leg,0]); for(const n in out){out[n].p=V.add(V.add(M.mv(Rs,V.sub(out[n].p,c)),c),o);out[n].r=M.mm(Rs,out[n].r)} }
  return out;
}
// ---------- colour: OKLCH shadow rules from docs/research/05 section 3.2
const hx=c=>[1,3,5].map(i=>parseInt(c.slice(i,i+2),16)/255), s2l=v=>v<=.04045?v/12.92:Math.pow((v+.055)/1.055,2.4), l2s=v=>v<=.0031308?v*12.92:1.055*Math.pow(Math.max(v,0),1/2.4)-.055;
function toLch(c){const[r,g,b]=hx(c).map(s2l),l=Math.cbrt(.4122214708*r+.5363325363*g+.0514459929*b),m=Math.cbrt(.2119034982*r+.6806995451*g+.1073969566*b),s=Math.cbrt(.0883024619*r+.2817188376*g+.6299787005*b);
  const L=.2104542553*l+.793617785*m-.0040720468*s,A=1.9779984951*l-2.428592205*m+.4505937099*s,B=.0259040371*l+.7827717662*m-.808675766*s;return[L,Math.hypot(A,B),(Math.atan2(B,A)*180/Math.PI+360)%360]}
function lchLin(L,C,H){for(let k=0;k<40;k++){const h=H*Math.PI/180,a=C*Math.cos(h),b=C*Math.sin(h),l=(L+.3963377774*a+.2158037573*b)**3,m=(L-.1055613458*a-.0638541728*b)**3,s=(L-.0894841775*a-1.291485548*b)**3;
  const o=[4.0767416621*l-3.3077115913*m+.2309699292*s,-1.2684380046*l+2.6097574011*m-.3413193965*s,-.0041960863*l-.7034186147*m+1.707614701*s];if(o.every(v=>v>=-.0005&&v<=1.0005))return o.map(v=>Math.min(1,Math.max(0,v)));C*=.94}return[L,L,L].map(v=>v**3)}
const hsh=(H,t,d)=>{let e=((t-H+540)%360)-180;return(H+Math.sign(e)*Math.min(Math.abs(e),d)+360)%360};
function tones(m){const[L,C,H]=toLch(m.base),ty=m.type||'cloth',r={skin:.86,cloth:C<.03?.80:.76,hair:.78,metal:.68,glass:.62,glow:.9,enamel:.76}[ty],warm=H>=25&&H<=115,tg=warm?25:285;let a,b;
  if(C<.03){a=lchLin(L*r,.035,285);b=lchLin(L*r*.72,.045,285)}else{a=lchLin(L*r,C,hsh(H,tg,14));b=lchLin(L*r*.72,C*.88,hsh(H,tg,24))}
  return{base:hx(m.base).map(s2l),s1:m.sh1?hx(m.sh1).map(s2l):a,s2:m.sh2?hx(m.sh2).map(s2l):b,hi:m.hi?hx(m.hi).map(s2l):lchLin(Math.min(.98,L+.14),C*.5,hsh(H,95,10)),line:m.line?hx(m.line).map(s2l):lchLin(.19+.12*L,Math.min(C*.6,.08),C<.03?285:hsh(H,tg,24)),type:{cloth:0,skin:1,metal:2,glow:3,hair:4,glass:5,enamel:6}[ty]}}
// ---------- expand mirrored parts
function parts(model){const o=[];for(const p of model.parts){const q=Object.assign({res:.016,ink:1},p);if(q.sides){for(const s of ['n','f'])o.push(Object.assign({},q,{name:q.name+'_'+s,bone:q.bone+'_'+s,flip:s==='n'}))}else o.push(q)}return o.map((q,i)=>Object.assign(q,{i}))}
const f=v=>{const s=(+v).toFixed(5);return s}, v3=a=>`vec3(${a.map(f).join(',')})`;
const uniq=ps=>[...new Set(ps.map(p=>p.sdf))];
const sdFns=ps=>uniq(ps).map((s,i)=>`float sd${i}(vec3 p){${s.includes('return')?s:'return '+s+';'}}`).join('\n');
const canvas=(w,h)=>{const c=document.createElement('canvas');c.width=w;c.height=h;const gl=c.getContext('webgl2',{alpha:true,premultipliedAlpha:false,preserveDrawingBuffer:true,antialias:false});gl.getExtension('EXT_color_buffer_float');return[c,gl]};
const VS=`#version 300 es\nvoid main(){vec2 v=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(v*2.-1.,0,1);}`;
const prog=(gl,fs)=>{const pr=gl.createProgram();for(const[t,s]of[[gl.VERTEX_SHADER,VS],[gl.FRAGMENT_SHADER,fs]]){const o=gl.createShader(t);gl.shaderSource(o,s);gl.compileShader(o);if(!gl.getShaderParameter(o,gl.COMPILE_STATUS)){const l=gl.getShaderInfoLog(o),m=l.match(/\d+:(\d+)/);throw new Error(l+(m?'\n'+s.split('\n').slice(Math.max(0,m[1]-3),+m[1]+1).join('\n'):''))}gl.attachShader(pr,o)}gl.linkProgram(pr);if(!gl.getProgramParameter(pr,gl.LINK_STATUS))throw new Error('link '+gl.getProgramInfoLog(pr));return pr};
const tex=(gl,w,h,fmt=gl.RGBA32F)=>{const t=gl.createTexture();gl.bindTexture(gl.TEXTURE_2D,t);gl.texStorage2D(gl.TEXTURE_2D,1,fmt,w,h);for(const k of[gl.TEXTURE_MIN_FILTER,gl.TEXTURE_MAG_FILTER])gl.texParameteri(gl.TEXTURE_2D,k,gl.NEAREST);return t};
function sceneGLSL(model,ps,pose){ const S=solve(model,pose), U=uniq(ps); let body='';
  ps.forEach(p=>{ if(p.noRender)return; const ui=U.indexOf(p.sdf), segs=p.chain?p.chain:[p.bone];
    segs.forEach((bn,si)=>{ const b=S[bn], inv=M.t(b.r), sc=b.s, bd=p.bound||[[0,0,0],1], fl=p.flip?[-1,1,1]:[1,1,1]; const rest=p.chain?V.sub(model.bones[bn].pos,model.bones[p.chain[0]].pos):[0,0,0];
      const L=p.chain?V.len(V.sub(model.bones[p.chain[1]].pos,model.bones[p.chain[0]].pos)):0; // chain parts are drawn hanging along -y from the first bone
      const ctr=p.chain?V.add(b.p,M.mv(b.r,[0,-L*.5,0])):V.add(b.p,M.mv(b.r,[bd[0][0]*(p.flip?-1:1)*sc,bd[0][1]*sc,bd[0][2]*sc])), rad=p.chain?L*.75+(p.width||.2):bd[1]*sc;
      body+=`{float q0=length(p-${v3(ctr)})-${f(rad)};if(q0<gBest){if(q0>.12)gBest=min(gBest,q0+.05);else{vec3 q=mat3(${inv.map(v3).join(',')})*(p-${v3(b.p)})/${f(sc)};q.x*=${f(fl[0])};`;
      if(p.chain)body+=`float d=sd${ui}(vec3(q.x,q.y-${f(si*L)},q.z));d=smax(d,max(${si===0?'-9.':'q.y-.012'},${si===p.chain.length-1?'-9.':`-q.y-${f(L+.012)}`}),.01);`; else body+=`float d=sd${ui}(q)*${f(sc)};`;
      body+=`if(d<gBest){gBest=d;gId=${p.mat};gPart=${p.i};gQ=${p.chain?`vec3(q.x,q.y-${f(si*L)},q.z)`:'q'};}}}}\n`; }) });
  return {body,S}; }
async function render({model,lib,pose={},cam={},light={},W=900,H=1100,scale=1,ink={},expr=0,silhouette=false}){
  const SS=2,w=Math.round(W*scale)*SS,h=Math.round(H*scale)*SS,[cv,gl]=canvas(w,h); const ps=parts(model),{body}=sceneGLSL(model,ps,pose), mats=model.materials,n=mats.length,T=mats.map(tones);
  cam=Object.assign({target:[0,.95,0],height:2.2,yaw:0,pitch:.05,dist:9},model.camera||{},cam); const L=Object.assign({key:[-.45,.75,.62],rim:[.78,.42,-.42],rimColor:'#c4f1ff'},model.light||{},light);
  // the camera looks along -screen z; screen x = model +z, screen z = model -x
  const toM=v=>[-v[2],v[1],v[0]], KEY=`normalize(${v3(toM(L.key))})`, a=cam.yaw,b=cam.pitch, fw=toM([Math.sin(a)*Math.cos(b),Math.sin(b),Math.cos(a)*Math.cos(b)]), TA=toM(cam.target);
  const G=`#version 300 es\nprecision highp float;precision highp int;\n${lib}\nfloat gBest;int gId,gPart;vec3 gQ;\n${sdFns(ps)}
  const vec3 TA=${v3(TA)},FW=${v3(fw)};const float VH=${f(cam.height)},DIST=${f(cam.dist)};uniform vec2 res;layout(location=0) out vec4 o0;layout(location=1) out vec4 o1;layout(location=2) out vec4 o2;
  float map(vec3 p){gBest=1e5;gId=0;gPart=-1;${body}return gBest;}
  ${model.paint||'vec4 paint(int part,vec3 p,vec3 n,int expr){return vec4(0);}'}
  vec3 nrm(vec3 p){const float e=.0012;vec3 n=vec3(0);for(int i=0;i<4;i++){vec3 k=.5773*(2.*vec3((((i+3)>>1)&1),((i>>1)&1),(i&1))-1.);n+=k*map(p+k*e);}return normalize(n);}
  void main(){vec2 uv=(gl_FragCoord.xy-.5*res)/res.y*VH;vec3 r=normalize(cross(vec3(0,1,0),FW)),u=cross(FW,r),ro=TA+FW*DIST,rd=normalize(TA+r*uv.x+u*uv.y-ro);float t=DIST-3.2;bool ok=false;
   for(int i=0;i<190;i++){float d=map(ro+rd*t);if(d<.0008){ok=true;break;}t+=d*.85;if(t>DIST+3.)break;} if(!ok){o0=vec4(0);o1=vec4(0,0,0,99);o2=vec4(0);return;}
   vec3 p=ro+rd*t;map(p);int id=gId,pt=gPart;vec3 q=gQ;vec3 n=nrm(p);float sh=1.,s=.03;vec3 l=${KEY};for(int i=0;i<44;i++){float d=map(p+n*.012+l*s);if(d<.0015){sh=0.;break;}s+=clamp(d,.01,.12);if(s>1.6)break;}
   float ao=0.;for(int i=1;i<=5;i++){float e=.028*float(i);ao+=(e-map(p+n*e))/e*.2;}ao=clamp(1.-ao,0.,1.); o2=paint(pt,q,n,${expr|0}); o0=vec4(n,float(id)+float(pt+1)*64.);o1=vec4(ao,sh,dot(n,-rd),t);}`;
  const arr=k=>`vec3[${n}](${T.map(t=>v3(t[k])).join(',')})`, sm=v=>toM(v);
  const S=`#version 300 es\nprecision highp float;precision highp int;uniform sampler2D g0,g1,g2;uniform vec2 res;out vec4 o;const vec3 BASE[${n}]=${arr('base')};const vec3 S1[${n}]=${arr('s1')};const vec3 S2[${n}]=${arr('s2')};const vec3 HI[${n}]=${arr('hi')};const vec3 LN[${n}]=${arr('line')};const int TY[${n}]=int[${n}](${T.map(t=>t.type).join(',')});
  const vec3 KEY=${KEY},RIM=normalize(${v3(sm(L.rim))}),RC=${v3(hx(L.rimColor).map(s2l))};const vec3 FWV=${v3(fw)};const vec2 K2=normalize(${`vec2(${f(L.key[0])},${f(L.key[1])})`});
  vec3 enc(vec3 c){return mix(c*12.92,1.055*pow(max(c,0.),vec3(1./2.4))-.055,step(.0031308,c));} vec3 dec(vec3 c){return mix(c/12.92,pow((c+.055)/1.055,vec3(2.4)),step(.04045,c));}
  vec4 A(ivec2 q){return texelFetch(g0,clamp(q,ivec2(0),ivec2(res)-1),0);} vec4 B(ivec2 q){return texelFetch(g1,clamp(q,ivec2(0),ivec2(res)-1),0);}
  vec3 sd1(vec3 c){return c*vec3(.56,.44,.68)+vec3(.004,0.,.014);} vec3 sd2(vec3 c){return c*vec3(.26,.18,.40)+vec3(.004,.001,.018);}
  void main(){ivec2 q=ivec2(gl_FragCoord.xy);vec4 a=A(q),b=B(q),pc=texelFetch(g2,q,0);float px=res.y/1100.;int code=int(a.w+.5),me=code%64,pt=code/64;bool in_=b.w<90.;
   float W0=${f(ink.outer??model.ink?.outer??5.)}*px;if(!in_){int R=int(ceil(W0*1.4));float best=1e9;for(int y=-R;y<=R;y++)for(int x=-R;x<=R;x++){vec2 d=vec2(x,y);float l=length(d);if(l>W0*1.4||l>best)continue;if(B(q+ivec2(x,y)).w<90.){float ww=W0*(1.+.38*dot(d/max(l,1e-3),K2));if(l<ww)best=l;}}if(best<1e8){o=vec4(${silhouette?'.08,.05,.16':'.075,.05,.14'},1.);return;}o=vec4(0);return;}
   ${silhouette?'o=vec4(.08,.05,.16,1.);return;':''}
   float inkv=0.;float W1=${f(ink.inner??model.ink?.inner??2.4)}*px;int R=int(ceil(W1));for(int y=-R;y<=R;y++)for(int x=-R;x<=R;x++){float l=length(vec2(x,y));if(l>W1)continue;vec4 a2=A(q+ivec2(x,y)),b2=B(q+ivec2(x,y));if(b2.w>90.)continue;int id2=int(a2.w+.5)%64;float dz=b2.w-b.w;bool e=false;
     if(dz>.055*(1.+2.*(1.-b.z)))e=true;else if(id2!=me&&dz>-.02&&(dz>.002||id2>me))e=l<W1*.72;else if(dot(a.xyz,a2.xyz)<.3&&dz>=0.&&l<W1*.55)e=true;if(e)inkv=1.;}
   vec3 base=BASE[me];bool own=pc.a>.01;vec3 pl=dec(pc.rgb);base=mix(base,pl,clamp(pc.a,0.,1.));int ty=TY[me];vec3 N=a.xyz;vec3 s1=own?sd1(base):S1[me],s2=own?sd2(base):S2[me],hi=own?mix(base,vec3(1.,.97,.9),.45):HI[me];
   float v=dot(N,KEY)*.5+.5;v-=(1.-b.x)*.34;if(b.y<.5)v=min(v,.42);float t1=ty==1?.47:.52;vec3 c=v>t1?base:v>.27?s1:s2;
   if(ty==6){vec3 HV=normalize(KEY+FWV);float sp=dot(N,HV);if(sp>.962&&b.y>.5)c=mix(base,hi,.9);}
   if(ty==2){vec3 sN=vec3(N.z,N.y,-N.x);float m=sN.y*.72-sN.x*.38+sN.z*.25;c=m>.80?mix(base,vec3(1),.72):m>.44?mix(base,hi,.45):m>.12?base:m>-.30?s1:s2;if(m<-.55)c=mix(s1,vec3(.35,.72,1.),.35);if(b.y<.5||b.x<.55)c=min(c,s1);}
   if(ty==4){float m=dot(N,normalize(KEY+vec3(-.6,.35,0.)));if(m>.90&&b.y>.5)c=mix(base,hi,.85);}
   if(ty==5){vec3 sN=vec3(N.z,N.y,-N.x);float m=sN.y*.7-sN.x*.5;c=m>.55?mix(base,vec3(1),.8):m>.42?base:m>-.1?mix(base,s1,.5):s1;if(sN.x*.6-sN.y*.5>.62)c=mix(base,vec3(1),.35);}
   if(ty==3)c=b.z>.62?mix(base,vec3(1),.62):b.z>.35?base*1.05:base*.8; if(own&&pc.a>1.5)c=base; // alpha 2 = unlit paint (eyes, lamps)
   float rim=dot(N,RIM);if(ty!=3&&b.z<(ty==1?.36:.47)&&rim>(ty==1?.45:.34)&&b.x>.45)c=mix(c,RC,ty==1?.6:.78);
   c=mix(c,ty==3?base*.45:LN[me],inkv);o=vec4(enc(clamp(c,0.,1.)),1.);}`;
  const pg=prog(gl,G),pp=prog(gl,S);gl.bindVertexArray(gl.createVertexArray());const fb=gl.createFramebuffer();gl.bindFramebuffer(gl.FRAMEBUFFER,fb);const tx=[0,1,2].map(i=>{const t=tex(gl,w,h);gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0+i,gl.TEXTURE_2D,t,0);return t});gl.drawBuffers([0,1,2].map(i=>gl.COLOR_ATTACHMENT0+i));
  gl.viewport(0,0,w,h);gl.enable(gl.SCISSOR_TEST);gl.useProgram(pg);gl.uniform2f(gl.getUniformLocation(pg,'res'),w,h);const TT=200,px=new Float32Array(4);for(let y=0;y<h;y+=TT)for(let x=0;x<w;x+=TT){gl.scissor(x,y,TT,TT);gl.drawArrays(gl.TRIANGLES,0,3);gl.readPixels(x,y,1,1,gl.RGBA,gl.FLOAT,px)}
  const ids=new Float32Array(w*h*4);gl.readBuffer(gl.COLOR_ATTACHMENT0);gl.disable(gl.SCISSOR_TEST);gl.readPixels(0,0,w,h,gl.RGBA,gl.FLOAT,ids);gl.enable(gl.SCISSOR_TEST);
  gl.bindFramebuffer(gl.FRAMEBUFFER,null);gl.useProgram(pp);tx.forEach((t,i)=>{gl.activeTexture(gl.TEXTURE0+i);gl.bindTexture(gl.TEXTURE_2D,t);gl.uniform1i(gl.getUniformLocation(pp,'g'+i),i)});gl.uniform2f(gl.getUniformLocation(pp,'res'),w,h);const pb=new Uint8Array(4);for(let y=0;y<h;y+=TT)for(let x=0;x<w;x+=TT){gl.scissor(x,y,TT,TT);gl.drawArrays(gl.TRIANGLES,0,3);gl.readPixels(x,y,1,1,gl.RGBA,gl.UNSIGNED_BYTE,pb)}
  const o=document.createElement('canvas');o.width=w/SS;o.height=h/SS;const c2=o.getContext('2d');c2.imageSmoothingQuality='high';c2.drawImage(cv,0,0,o.width,o.height);
  const gi=mats.map((m,i)=>m.type==='glow'?i:-1).filter(i=>i>=0);if(gi.length&&!silhouette){const m=document.createElement('canvas');m.width=o.width;m.height=o.height;const mc=m.getContext('2d'),md=mc.createImageData(o.width,o.height);for(let y=0;y<o.height;y++)for(let x=0;x<o.width;x++){const id=Math.round(ids[((h-1-y*SS)*w+x*SS)*4+3])%64;if(gi.includes(id)){const k=(y*o.width+x)*4,c=hx(mats[id].base);md.data[k]=c[0]*255;md.data[k+1]=c[1]*255;md.data[k+2]=c[2]*255;md.data[k+3]=255}}
    mc.putImageData(md,0,0);const s0=o.height/1100;c2.save();for(const[r,al,op]of[[22,.5,'destination-over'],[8,.7,'destination-over'],[12,.5,'screen'],[4,.45,'screen']]){c2.globalCompositeOperation=op;c2.globalAlpha=al*(model.bloom??1);c2.filter=`blur(${r*s0}px)`;c2.drawImage(m,0,0)}c2.restore()}
  const png=o.toDataURL('image/png');gl.getExtension('WEBGL_lose_context')?.loseContext();return{png}}
// ---------- mesh export: surface nets on the GPU-sampled field, normals and ambient occlusion from the field
async function mesh({model,lib}){
  const ps=parts(model),U=uniq(ps),[cv,gl]=canvas(4,4),bones=Object.keys(model.bones),MAXT=2048; const {body}=sceneGLSL(model,ps,Object.assign({},model.restPose||{hn:[.1,-.9,.45],hf:[.1,-.9,-.45],fn:[0,0,.3],ff:[0,0,-.3]}));
  const head=`#version 300 es\nprecision highp float;precision highp int;\n${lib}\nfloat gBest;int gId,gPart;vec3 gQ;\n${sdFns(ps)}\nfloat ev(int i,vec3 p){${U.map((_,i)=>`if(i==${i})return sd${i}(p);`).join('')}return 1.;}\n`;
  const pF=prog(gl,head+`uniform int u;uniform vec3 lo;uniform float st;uniform ivec4 dim;out vec4 o;void main(){ivec2 q=ivec2(gl_FragCoord.xy);int k=(q.y/dim.y)*dim.w+q.x/dim.x;o=vec4(ev(u,lo+st*vec3(q.x%dim.x,q.y%dim.y,k)),0,0,1);}`);
  const pN=prog(gl,head+`uniform int u;uniform sampler2D v;layout(location=0) out vec4 o0;layout(location=1) out vec4 o1;vec3 g(vec3 p,float e){vec3 n=vec3(0);for(int i=0;i<4;i++){vec3 k=.5773*(2.*vec3((((i+3)>>1)&1),((i>>1)&1),(i&1))-1.);n+=k*ev(u,p+k*e);}return normalize(n);}
   void main(){vec3 p=texelFetch(v,ivec2(gl_FragCoord.xy),0).xyz;for(int i=0;i<3;i++){p-=g(p,.002)*clamp(ev(u,p),-.01,.01);}o0=vec4(p,1);o1=vec4(g(p,.004),1);}`);
  const pA=prog(gl,head+`uniform mat3 br;uniform vec3 bp;uniform float fx;uniform sampler2D v,nn;layout(location=0) out vec4 o0;layout(location=1) out vec4 o1;float map(vec3 p){gBest=1e5;gId=0;gPart=-1;${body}return gBest;}
   void main(){vec3 p=texelFetch(v,ivec2(gl_FragCoord.xy),0).xyz,n=texelFetch(nn,ivec2(gl_FragCoord.xy),0).xyz;p.x*=fx;n.x*=fx;p=br*p+bp;n=br*n;float ao=0.;for(int i=1;i<=5;i++){float e=.028*float(i);ao+=(e-map(p+n*e))/e*.2;}o0=vec4(clamp(1.-ao,0.,1.));o1=o0;}`);
  gl.bindVertexArray(gl.createVertexArray());const fb=gl.createFramebuffer(),t0=tex(gl,MAXT,MAXT),t1=tex(gl,MAXT,MAXT),tv=tex(gl,MAXT,MAXT),tn=tex(gl,MAXT,MAXT);const bind=(a,b)=>{gl.bindFramebuffer(gl.FRAMEBUFFER,fb);gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,a,0);gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT1,gl.TEXTURE_2D,b,0);gl.drawBuffers(b?[gl.COLOR_ATTACHMENT0,gl.COLOR_ATTACHMENT1]:[gl.COLOR_ATTACHMENT0,gl.NONE])};
  const u=(p,n)=>gl.getUniformLocation(p,n), cache={}, POS=[],NOR=[],LOC=[],COL=[],BI=[],BW=[],IDX=[],log=[]; const S=solve(model,Object.assign({},model.restPose||{hn:[.1,-.9,.45],hf:[.1,-.9,-.45],fn:[0,0,.3],ff:[0,0,-.3]}));
  for(const p of ps){ if(p.noMesh)continue; const ui=U.indexOf(p.sdf), key=ui+'|'+p.res; let g=cache[key];
    if(!g){ const bd=p.box?p.box:(b=>[[b[0][0]-b[1],b[0][1]-b[1],b[0][2]-b[1]],[b[0][0]+b[1],b[0][1]+b[1],b[0][2]+b[1]]])(p.bound||[[0,0,0],.5]); const st=p.res; let d=[0,1,2].map(i=>Math.ceil((bd[1][i]-bd[0][i])/st)+3); const lo=bd[0].map(v=>v-st);
      const F=new Float32Array(d[0]*d[1]*d[2]),cols=Math.floor(MAXT/d[0]),rows=Math.floor(MAXT/d[1]),per=cols*rows; gl.useProgram(pF);bind(t0,null);gl.uniform1i(u(pF,'u'),ui);gl.uniform1f(u(pF,'st'),st);
      for(let z0=0;z0<d[2];z0+=per){const n=Math.min(per,d[2]-z0),hh=Math.ceil(n/cols)*d[1],ww=Math.min(n,cols)*d[0];gl.viewport(0,0,ww,hh);gl.uniform4i(u(pF,'dim'),d[0],d[1],d[2],cols);gl.uniform3f(u(pF,'lo'),lo[0],lo[1],lo[2]+z0*st);gl.drawArrays(gl.TRIANGLES,0,3);const buf=new Float32Array(ww*hh*4);gl.readPixels(0,0,ww,hh,gl.RGBA,gl.FLOAT,buf);
        for(let k=0;k<n;k++){const ox=(k%cols)*d[0],oy=Math.floor(k/cols)*d[1];for(let y=0;y<d[1];y++)for(let x=0;x<d[0];x++)F[((z0+k)*d[1]+y)*d[0]+x]=buf[((oy+y)*ww+ox+x)*4]}}
      const id=new Int32Array(F.length).fill(-1),vs=[],at=(x,y,z)=>F[(z*d[1]+y)*d[0]+x];
      for(let z=0;z<d[2]-1;z++)for(let y=0;y<d[1]-1;y++)for(let x=0;x<d[0]-1;x++){let c=0,sx=0,sy=0,sz=0,m=0;const v=[at(x,y,z),at(x+1,y,z),at(x,y+1,z),at(x+1,y+1,z),at(x,y,z+1),at(x+1,y,z+1),at(x,y+1,z+1),at(x+1,y+1,z+1)];for(let i=0;i<8;i++)if(v[i]<0)m|=1<<i;if(m===0||m===255)continue;
        for(const[i,j]of[[0,1],[2,3],[4,5],[6,7],[0,2],[1,3],[4,6],[5,7],[0,4],[1,5],[2,6],[3,7]])if((v[i]<0)!==(v[j]<0)){const t=v[i]/(v[i]-v[j]);sx+=(i&1)+((j&1)-(i&1))*t;sy+=((i>>1)&1)+(((j>>1)&1)-((i>>1)&1))*t;sz+=(i>>2)+((j>>2)-(i>>2))*t;c++}
        id[(z*d[1]+y)*d[0]+x]=vs.length/3;vs.push(lo[0]+(x+sx/c)*st,lo[1]+(y+sy/c)*st,lo[2]+(z+sz/c)*st)}
      const ix=[],I=(x,y,z)=>id[(z*d[1]+y)*d[0]+x],quad=(a,b,c,e,fl)=>{if(a<0||b<0||c<0||e<0)return;fl?ix.push(a,b,c,a,c,e):ix.push(a,c,b,a,e,c)};
      for(let z=1;z<d[2]-1;z++)for(let y=1;y<d[1]-1;y++)for(let x=1;x<d[0]-1;x++){const s=at(x,y,z)<0;if(s!==(at(x+1,y,z)<0))quad(I(x,y-1,z-1),I(x,y,z-1),I(x,y,z),I(x,y-1,z),s);if(s!==(at(x,y+1,z)<0))quad(I(x-1,y,z-1),I(x-1,y,z),I(x,y,z),I(x,y,z-1),s);if(s!==(at(x,y,z+1)<0))quad(I(x-1,y-1,z),I(x,y-1,z),I(x,y,z),I(x-1,y,z),s)}
      const nv=vs.length/3,ww=MAXT,hh=Math.max(1,Math.ceil(nv/ww)),up=new Float32Array(ww*hh*4);for(let i=0;i<nv;i++){up[i*4]=vs[i*3];up[i*4+1]=vs[i*3+1];up[i*4+2]=vs[i*3+2]}gl.bindTexture(gl.TEXTURE_2D,tv);gl.texSubImage2D(gl.TEXTURE_2D,0,0,0,ww,hh,gl.RGBA,gl.FLOAT,up);
      gl.useProgram(pN);bind(t0,t1);gl.viewport(0,0,ww,hh);gl.activeTexture(gl.TEXTURE0);gl.bindTexture(gl.TEXTURE_2D,tv);gl.uniform1i(u(pN,'v'),0);gl.uniform1i(u(pN,'u'),ui);gl.drawArrays(gl.TRIANGLES,0,3);const a=new Float32Array(ww*hh*4),b=new Float32Array(ww*hh*4);gl.readBuffer(gl.COLOR_ATTACHMENT0);gl.readPixels(0,0,ww,hh,gl.RGBA,gl.FLOAT,a);gl.readBuffer(gl.COLOR_ATTACHMENT1);gl.readPixels(0,0,ww,hh,gl.RGBA,gl.FLOAT,b);
      g=cache[key]={nv,ix,a,b,ww,hh};}
    if(!g.nv){log.push('EMPTY '+p.name);continue}
    gl.bindTexture(gl.TEXTURE_2D,tv);gl.texSubImage2D(gl.TEXTURE_2D,0,0,0,g.ww,g.hh,gl.RGBA,gl.FLOAT,g.a);gl.bindTexture(gl.TEXTURE_2D,tn);gl.texSubImage2D(gl.TEXTURE_2D,0,0,0,g.ww,g.hh,gl.RGBA,gl.FLOAT,g.b);
    const bn=p.chain?p.chain[0]:p.bone,bt=S[bn];gl.useProgram(pA);bind(t0,null);gl.viewport(0,0,g.ww,g.hh);gl.activeTexture(gl.TEXTURE0);gl.bindTexture(gl.TEXTURE_2D,tv);gl.activeTexture(gl.TEXTURE1);gl.bindTexture(gl.TEXTURE_2D,tn);gl.activeTexture(gl.TEXTURE0);gl.uniform1i(u(pA,'v'),0);gl.uniform1i(u(pA,'nn'),1);gl.uniformMatrix3fv(u(pA,'br'),false,bt.r.flat());gl.uniform3fv(u(pA,'bp'),bt.p);gl.uniform1f(u(pA,'fx'),p.flip?-1:1);gl.drawArrays(gl.TRIANGLES,0,3);const ao=new Float32Array(g.ww*g.hh*4);gl.readBuffer(gl.COLOR_ATTACHMENT0);gl.readPixels(0,0,g.ww,g.hh,gl.RGBA,gl.FLOAT,ao);
    const o=POS.length/3,fx=p.flip?-1:1,J=model.bones[bn].pos,chL=p.chain?V.len(V.sub(model.bones[p.chain[1]].pos,model.bones[p.chain[0]].pos)):0;
    for(let i=0;i<g.nv;i++){const x=g.a[i*4],y=g.a[i*4+1],z=g.a[i*4+2];POS.push(J[0]+x*fx,J[1]+y,J[2]+z);NOR.push(g.b[i*4]*fx,g.b[i*4+1],g.b[i*4+2]);LOC.push(x,y,z,p.i);COL.push(p.chain?1:ao[i*4],p.ink,p.mat,fx);
      if(p.chain){const t=Math.max(0,Math.min(p.chain.length-.001,-y/chL-.5)),k=Math.floor(t),fr=t-k,k2=Math.min(k+1,p.chain.length-1);BI.push(bones.indexOf(p.chain[k]),bones.indexOf(p.chain[k2]),0,0);BW.push(1-fr,fr,0,0)}else if(p.blend){const t=Math.max(0,Math.min(1,(y-p.blend.from)/(p.blend.to-p.blend.from))),s=t*t*(3-2*t);BI.push(bones.indexOf(bn),bones.indexOf(p.blend.bone),0,0);BW.push(1-s,s,0,0)}else{BI.push(bones.indexOf(bn),0,0,0);BW.push(1,0,0,0)}}
    for(let i=0;i<g.ix.length;i+=3)p.flip?IDX.push(o+g.ix[i],o+g.ix[i+2],o+g.ix[i+1]):IDX.push(o+g.ix[i],o+g.ix[i+1],o+g.ix[i+2]); log.push(p.name+':'+g.ix.length/3) }
  const b64=a=>{const u8=new Uint8Array(a.buffer);let s='';for(let i=0;i<u8.length;i+=32768)s+=String.fromCharCode.apply(null,u8.subarray(i,i+32768));return btoa(s)};
  const F32=a=>new Float32Array(a),all=new Float32Array([...[]]);const res={verts:POS.length/3,tris:IDX.length/3,log,pos:b64(F32(POS)),nor:b64(F32(NOR)),loc:b64(F32(LOC)),col:b64(F32(COL)),bi:b64(new Int32Array(BI)),bw:b64(F32(BW)),idx:b64(new Int32Array(IDX))};
  gl.getExtension('WEBGL_lose_context')?.loseContext();
  const T=model.materials.map(tones);return Object.assign(res,{meta:{id:model.id,bones:bones.map(n=>Object.assign({name:n},model.bones[n])),materials:T,stance:model.stance||{},aura:model.aura||null,palettes:(model.palettes||[]).map(pl=>({name:pl.name,aura:pl.aura||null,materials:model.materials.map((m,i)=>tones(Object.assign({},m,pl.mats&&pl.mats[i]?Object.assign({sh1:undefined,sh2:undefined,hi:undefined,line:undefined},typeof pl.mats[i]==='string'?{base:pl.mats[i]}:pl.mats[i]):{})))})),paint:model.paint||'',parts:ps.map(p=>p.name),tags:ps.reduce((o,q)=>{if(q.tag)(o[q.tag]=o[q.tag]||[]).push(q.i);return o},{}),chains:model.chains||{},light:model.light||{},mat_names:model.materials.map(m=>m.name||'')}});}
window.K={render,mesh,solve,DEF};
})();
