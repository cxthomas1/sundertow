// Tiling brush texture for the scenery shader. R: broad patches with stroke direction, G: dry strokes, B: slow warm and cool drift. Data, not colour (render with --data).
float h1(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
float vt(vec2 p,vec2 per){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);vec2 a=mod(i,per),b=mod(i+1.,per);return mix(mix(h1(a),h1(vec2(b.x,a.y)),f.x),mix(h1(vec2(a.x,b.y)),h1(b),f.x),f.y);}
vec4 paint4(vec2 uv){ // uv 0..1, tiles
 vec2 w=vec2(vt(uv*5.+3.,vec2(5)),vt(uv*5.+9.,vec2(5)))-.5; vec2 u=uv+w*.05;
 float s1=vt(vec2(u.x*6.,u.y*18.),vec2(6,18)),s2=vt(vec2(u.x*14.+4.,u.y*56.),vec2(14,56)),s3=vt(u*vec2(40.,150.),vec2(40,150));
 float r=.5*s1+.3*vt(u*9.,vec2(9))+.2*s2; r=mix(r,floor(r*7.+.5)/7.,.55);
 float g=.45*s2+.35*s3+.2*s1; g=smoothstep(.25,.75,g);
 float b=.6*vt(u*3.+7.,vec2(3))+.4*vt(u*7.+2.,vec2(7));
 return vec4(r,g,b,1.);}
