// Two passes: (1) ray-march a G-buffer in tiles, (2) ink + layered cel shading. Output is a transparent PNG.
window.renderChar = async ({ def, lib, scale, W, H }) => {
  const SS = 2, w = Math.round(W*scale)*SS, h = Math.round(H*scale)*SS, cv = document.getElementById('c'); cv.width = w; cv.height = h;
  const gl = cv.getContext('webgl2', { alpha:true, premultipliedAlpha:false, preserveDrawingBuffer:true, antialias:false });
  if (!gl) return { err:'no webgl2' }; if (!gl.getExtension('EXT_color_buffer_float')) return { err:'no float buffers' };
  const VS = `#version 300 es\nvoid main(){vec2 v=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(v*2.-1.,0,1);}`;
  const mk = fs => { const pr = gl.createProgram(); for (const [t,s] of [[gl.VERTEX_SHADER,VS],[gl.FRAGMENT_SHADER,fs]]) { const o = gl.createShader(t); gl.shaderSource(o,s); gl.compileShader(o);
      if (!gl.getShaderParameter(o,gl.COMPILE_STATUS)) throw new Error(gl.getShaderInfoLog(o)+'\n'+s.split('\n').map((l,i)=>(i+1)+': '+l).filter((l,i)=>{const m=gl.getShaderInfoLog(o).match(/\d+:(\d+)/);return m&&Math.abs(i+1-m[1])<3}).join('\n')); gl.attachShader(pr,o) } gl.linkProgram(pr);
      if (!gl.getProgramParameter(pr,gl.LINK_STATUS)) throw new Error('link '+gl.getProgramInfoLog(pr)); return pr };
  const hex = c => [1,3,5].map(i => parseInt(c.slice(i,i+2),16)/255), lin = c => hex(c).map(v => Math.pow(v,2.2));
  const cam = Object.assign({ target:[0,.95,0], height:2.2, yaw:0, pitch:.06, dist:9 }, def.camera||{}), L = Object.assign({ key:[-.45,.75,.62], rim:[.75,.35,-.55], rimColor:'#bff4ff', key_tint:'#fff4dc' }, def.light||{});
  const mats = def.materials, n = mats.length;   // [{base, sh1?, sh2?, hi?, type}] index = material id
  const HEAD = `#version 300 es\nprecision highp float;precision highp int;\n${lib}\n`;
  const camG = `const vec3 TA=vec3(${cam.target.map(v=>v.toFixed(4))});const float VH=${cam.height.toFixed(4)},DIST=${cam.dist.toFixed(3)};
  void ray(vec2 fc,vec2 res,out vec3 ro,out vec3 rd){vec2 uv=(fc-.5*res)/res.y*VH;float a=${cam.yaw.toFixed(4)},b=${cam.pitch.toFixed(4)};
   vec3 f=vec3(sin(a)*cos(b),sin(b),cos(a)*cos(b)),r=normalize(cross(vec3(0,1,0),f)),u=cross(f,r);ro=TA+f*DIST;rd=normalize(TA+r*uv.x+u*uv.y-ro);}`;
  const v3 = a => `vec3(${a.map(v=>(+v).toFixed(5)).join(',')})`;
  const KEY = `normalize(${v3(L.key)})`;
  const G = HEAD + camG + `
  uniform vec2 res;layout(location=0) out vec4 o0;layout(location=1) out vec4 o1;layout(location=2) out vec4 o2;
  ${def.glsl}
  Hit map(vec3 p){gBest=1e5;gId=0;scene(p);return Hit(gBest,gId);}
  vec3 nrm(vec3 p){const float e=.0012;vec3 n=vec3(0);for(int i=0;i<4;i++){vec3 k=.5773*(2.*vec3((((i+3)>>1)&1),((i>>1)&1),(i&1))-1.);n+=k*map(p+k*e).d;}return normalize(n);}
  void main(){vec3 ro,rd;ray(gl_FragCoord.xy,res,ro,rd);float t=DIST-2.6;Hit h;bool ok=false;
   for(int i=0;i<150;i++){h=map(ro+rd*t);if(h.d<.0007){ok=true;break;}t+=h.d*.85;if(t>DIST+2.8)break;}
   if(!ok){o0=vec4(0);o1=vec4(0,0,0,99);o2=vec4(0);return;}
   vec3 p=ro+rd*t,n=nrm(p);
   float sh=1.,s=.03;vec3 l=${KEY};for(int i=0;i<44;i++){float d=map(p+n*.012+l*s).d;if(d<.0015){sh=0.;break;}s+=clamp(d,.01,.12);if(s>1.6)break;}
   float ao=0.;for(int i=1;i<=5;i++){float e=.028*float(i);ao+=(e-map(p+n*e).d)/e*.2;}ao=clamp(1.-ao,0.,1.);
   vec4 pc=paint(h.id,p,n);
   o0=vec4(n,float(h.id));o1=vec4(ao,sh,dot(n,-rd),t);o2=pc;}`;
  const S = `#version 300 es\nprecision highp float;precision highp int;uniform sampler2D g0,g1,g2;uniform vec2 res;out vec4 o;
  const vec3 BASE[${n}]=vec3[${n}](${mats.map(m=>v3(lin(m.base))).join(',')});
  const vec3 S1[${n}]=vec3[${n}](${mats.map(m=>v3(m.sh1?lin(m.sh1):[-1,0,0])).join(',')});
  const vec3 S2[${n}]=vec3[${n}](${mats.map(m=>v3(m.sh2?lin(m.sh2):[-1,0,0])).join(',')});
  const vec3 HI[${n}]=vec3[${n}](${mats.map(m=>v3(m.hi?lin(m.hi):[-1,0,0])).join(',')});
  const int TY[${n}]=int[${n}](${mats.map(m=>({cloth:0,skin:1,metal:2,glow:3,hair:4,glass:5}[m.type||'cloth'])).join(',')});
  const vec3 KEY=${KEY},RIM=normalize(${v3(L.rim)}),RC=${v3(lin(L.rimColor))},KT=${v3(lin(L.key_tint))};
  vec4 A(ivec2 q){return texelFetch(g0,clamp(q,ivec2(0),ivec2(res)-1),0);} vec4 B(ivec2 q){return texelFetch(g1,clamp(q,ivec2(0),ivec2(res)-1),0);}
  vec3 shade1(vec3 c){vec3 t=c*vec3(.50,.42,.66);float l=dot(t,vec3(.3,.6,.1));return mix(vec3(l),t,1.18)+vec3(.006,.0,.018);}
  vec3 shade2(vec3 c){vec3 t=c*vec3(.22,.17,.40);float l=dot(t,vec3(.3,.6,.1));return mix(vec3(l),t,1.15)+vec3(.006,.002,.022);}
  void main(){ivec2 q=ivec2(gl_FragCoord.xy);vec4 a=A(q),b=B(q),pc=texelFetch(g2,q,0);float px=res.y/1100.*.5;
   // ---- ink: outside line is heavy and heavier away from the light, inside lines are thinner and coloured
   float outer=0.;vec3 oc=vec3(0);int me=int(a.w+.5);bool in_=b.w<90.;
   float W0=${(def.ink?.outer??5.2).toFixed(2)}*px*2.;
   if(!in_){int R=int(ceil(W0*1.35));float best=1e9;for(int y=-R;y<=R;y+=1)for(int x=-R;x<=R;x+=1){vec2 d=vec2(x,y);float l=length(d);if(l>W0*1.35||l>best)continue;if(B(q+ivec2(x,y)).w<90.){vec2 dir=d/max(l,1e-3);float ww=W0*(1.+.35*dot(dir,normalize(KEY.xy)));if(l<ww){best=l;}}}
    if(best<1e8){o=vec4(pow(vec3(.045,.028,.09),vec3(1./2.2)),1.);return;}o=vec4(0);return;}
   float ink=0.;float W1=${(def.ink?.inner??2.3).toFixed(2)}*px*2.;int R=int(ceil(W1));
   for(int y=-R;y<=R;y++)for(int x=-R;x<=R;x++){float l=length(vec2(x,y));if(l>W1)continue;vec4 a2=A(q+ivec2(x,y)),b2=B(q+ivec2(x,y));if(b2.w>90.)continue;int id2=int(a2.w+.5);
     float dz=b2.w-b.w;bool e=false; if(dz>.055*(1.+2.*(1.-b.z)))e=true; else if(id2!=me&&dz>-.02&&(dz>.002||id2>me))e=l<W1*.72; else if(dot(a.xyz,a2.xyz)<.35&&dz>=0.&&l<W1*.6)e=true;
     if(e)ink=1.;}
   vec3 base=BASE[me];base=mix(base,pow(pc.rgb,vec3(2.2)),pc.a>=0.?min(pc.a,1.):0.);bool own=pc.a>0.01;int ty=TY[me];vec3 N=a.xyz;
   vec3 s1=(S1[me].x<0.||own)?shade1(base):S1[me],s2=(S2[me].x<0.||own)?shade2(base):S2[me],hi=(HI[me].x<0.||own)?mix(base,vec3(1.,.97,.9),.45):HI[me];
   float ndl=dot(N,KEY);float v=ndl*.5+.5;v-=(1.-b.x)*.34;if(b.y<.5)v=min(v,.42);
   vec3 c; float t1=ty==1?.47:.52,t2=.27;
   c=v>t1?base:v>t2?s1:s2;
   if(ty==1&&v>t2&&v<=t1)c=mix(s1,vec3(.9,.25,.18)*base,.25);
   if(ty==0&&v>.93)c=mix(base,hi,.55);
   if(ty==2){float m=N.y*.72+N.x*-.38+N.z*.25;c=m>.80?mix(base,vec3(1),.72):m>.42?mix(base,vec3(1),.12):m>.12?base:m>-.30?s1:s2;if(m<-.55)c=mix(s1,vec3(.35,.75,1.),.35);if(b.y<.5||b.x<.55)c=min(c,s1);}
   if(ty==4){float m=dot(N,normalize(KEY+vec3(0,.35,.6)));if(m>.90&&b.y>.5)c=mix(base,hi,.85);}
   if(ty==5){float m=N.y*.7-N.x*.5;c=m>.55?mix(base,vec3(1),.8):m>.42?base:m>-.1?mix(base,s1,.5):s1;if(N.x*.6-N.y*.5>.62)c=mix(base,vec3(1),.35);}
   if(ty==3)c=b.z>.62?mix(base,vec3(1),.62):b.z>.35?base*1.05:base*.8;
   c*=(v>t1&&ty!=3)?mix(vec3(1),KT,.6)*1.03:vec3(1);
   // ---- back light: a crisp shape on the side away from the key, never on glow
   float rim=dot(N,RIM);if(ty!=3&&b.z<(ty==1?.36:.48)&&rim>(ty==1?.45:.32)&&b.x>.45)c=mix(c,RC*(ty==1?.95:1.),ty==1?.6:.78);
   vec3 line=ty==3?base*.45:mix(shade2(base)*.42,vec3(.035,.02,.07),.45);
   c=mix(c,line,ink); o=vec4(pow(clamp(c,0.,1.),vec3(1./2.2)),1.);}`;
  try {
    const pg = mk(G), ps = mk(S); gl.bindVertexArray(gl.createVertexArray());
    const fb = gl.createFramebuffer(); gl.bindFramebuffer(gl.FRAMEBUFFER, fb); const tx = [0,1,2].map(i => { const t = gl.createTexture(); gl.bindTexture(gl.TEXTURE_2D,t); gl.texStorage2D(gl.TEXTURE_2D,1,gl.RGBA32F,w,h);
      gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.NEAREST); gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,gl.NEAREST); gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0+i,gl.TEXTURE_2D,t,0); return t });
    gl.drawBuffers([0,1,2].map(i=>gl.COLOR_ATTACHMENT0+i)); gl.viewport(0,0,w,h); gl.enable(gl.SCISSOR_TEST); gl.useProgram(pg); gl.uniform2f(gl.getUniformLocation(pg,'res'),w,h);
    const T = 200, px = new Float32Array(4); for (let y=0;y<h;y+=T) for (let x=0;x<w;x+=T) { gl.scissor(x,y,T,T); gl.drawArrays(gl.TRIANGLES,0,3); gl.readPixels(x,y,1,1,gl.RGBA,gl.FLOAT,px) }
    gl.bindFramebuffer(gl.FRAMEBUFFER,null); gl.useProgram(ps); tx.forEach((t,i)=>{gl.activeTexture(gl.TEXTURE0+i);gl.bindTexture(gl.TEXTURE_2D,t);gl.uniform1i(gl.getUniformLocation(ps,'g'+i),i)}); gl.uniform2f(gl.getUniformLocation(ps,'res'),w,h);
    const pb = new Uint8Array(4); for (let y=0;y<h;y+=T) for (let x=0;x<w;x+=T) { gl.scissor(x,y,T,T); gl.drawArrays(gl.TRIANGLES,0,3); gl.readPixels(x,y,1,1,gl.RGBA,gl.UNSIGNED_BYTE,pb) }
    const o = document.createElement('canvas'); o.width = w/SS; o.height = h/SS; const c2 = o.getContext('2d'); c2.imageSmoothingQuality='high'; c2.drawImage(cv,0,0,o.width,o.height);
    const gi = def.materials.map((m,i)=>m.type==='glow'?i:-1).filter(i=>i>=0);
    if (gi.length && def.bloom!==0) { const d=c2.getImageData(0,0,o.width,o.height), ids=new Float32Array(w*h*4); gl.bindFramebuffer(gl.FRAMEBUFFER,fb); gl.readBuffer(gl.COLOR_ATTACHMENT0); gl.readPixels(0,0,w,h,gl.RGBA,gl.FLOAT,ids);
      const m=document.createElement('canvas'); m.width=o.width; m.height=o.height; const mc=m.getContext('2d'), md=mc.createImageData(o.width,o.height);
      for(let y=0;y<o.height;y++)for(let x=0;x<o.width;x++){const id=Math.round(ids[((h-1-y*SS)*w+x*SS)*4+3]);if(gi.includes(id)){const k=(y*o.width+x)*4,c=hex(def.materials[id].base);md.data[k]=c[0]*255;md.data[k+1]=c[1]*255;md.data[k+2]=c[2]*255;md.data[k+3]=255}}
      mc.putImageData(md,0,0); const s0=o.height/1100, B=def.bloom??1; c2.save();
      for(const [r,a,op] of [[26,.55,'destination-over'],[9,.8,'destination-over'],[14,.55,'screen'],[5,.5,'screen']]){c2.globalCompositeOperation=op;c2.globalAlpha=Math.min(1,a*B);c2.filter=`blur(${r*s0}px)`;c2.drawImage(m,0,0);} c2.restore(); }
    return { png: o.toDataURL('image/png') };
  } catch (e) { return { err: String(e.message).slice(0,3000) } }
};
