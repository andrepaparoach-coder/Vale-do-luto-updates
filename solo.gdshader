shader_type spatial;
#include "oficina/ruido.gdshaderinc"
uniform int tipo;
uniform vec3 tinta : source_color;
uniform sampler2D espelho : filter_linear, repeat_disable;
varying vec3 w;
void vertex(){
 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 if(tipo==2 || tipo==4){
  float h=max(0.,VERTEX.y);
  float vento=sin(TIME*1.7-w.x*.63+w.z*.31)+.42*sin(TIME*3.7-w.x);
  float peso=tipo==4 ? h*smoothstep(0.,5.,h)*.028 : h*.16;
  w.xz+=peso*vec2(vento+.4,.36*vento);
  VERTEX=(inverse(MODEL_MATRIX)*vec4(w,1.)).xyz;
 }
}
float mancha(vec2 q,float n){
 return 1.-smoothstep(.72,.88,length(q)+.72*(n-.5));
}
// Distância às duas pedras mais próximas. A diferença define a junta.
vec2 laje(vec2 p){
 vec2 dist=vec2(8.);
 for(int x=-1;x<=1;x++){
  for(int y=-1;y<=1;y++){
   vec2 v=vec2(float(x),float(y));
   vec2 id=floor(p)+v;
   vec2 ponto=v+.23+.54*vec2(aleat(id),aleat(id+11.))-fract(p);
   float r=dot(ponto,ponto);
   dist=vec2(min(dist.x,r),min(dist.y,max(dist.x,r)));
  }
 }
 return vec2(sqrt(dist.y)-sqrt(dist.x),dist.x);
}
void fragment(){
 vec2 p=w.xz+vec2(.51,1.2)*w.y;
 float a=ruido(p*.74), b=ruido(p*3.8+a), c=ruido(p*14.+b), d=ruido(p*49.);
 float n=a*.45+b*.3+c*.17+d*.08;
 ALBEDO=tinta*(.22+n*.98+(c-.5)*.34+(d-.5)*.29);
 ROUGHNESS=.78;
 if(tipo==0 || tipo==3){
  bool rio=tipo==3;
  float caminho=min(abs(p.x+2.),abs(p.y+.52*p.x));
  float musgo=smoothstep(1.1,3.8,caminho+n*2.-1.);
  vec3 barro=mix(vec3(.215,.171,.139),vec3(.092,.121,.079),musgo);
  barro*=max(.12,.06+1.34*n+(c+d-1.)*.62);
  if(!rio){
   vec2 pedra=laje(p*vec2(1.32,1.76)+.13*vec2(c,b)+.04*d);
   float junta=smoothstep(.013,.084,pedra.x);
   float desgaste=smoothstep(.28,.59,a*.52+b*.29+c*.19-.06*musgo);
   vec3 mineral=vec3(.29,.271,.234)*(.42+.63*n+.55*(d-.5)+.4*(c-.5)-.32*pedra.y);
   barro=mix(barro,mineral*(.29+.71*junta),desgaste);
   NORMAL=normalize(NORMAL+vec3(dFdx(junta),-dFdy(junta),0.)*.53*desgaste);
  }
  float mascara=n*.32+ruido(p*vec2(.59,1.1))*.64;
  float agua=rio ? 1. : smoothstep(.614,.655,mascara);
  float sangue=max(mancha((p-vec2(-3.3,1.1))*vec2(1.,2.),c),
                   mancha((p-vec2(.9,-.6))*vec2(1.82,1.08),b));
  sangue=max(sangue,step(.81,d)*mancha((p-vec2(-2.6,.8))*vec2(.53,1.1),b));
  if(rio) sangue=0.;
  ALBEDO=mix(barro,vec3(.26,.004,.006)*(.5+c),sangue);
  ROUGHNESS=mix(.84,.32,max(sangue,agua));
  if(agua>0.){
   vec2 fluxo=w.xz-vec2(TIME*(rio ? 1.1 : .17),0.);
   float f=ruido(fluxo*vec2(1.,6.)+a*2.);
   float g=ruido(fluxo*vec2(3.,19.)+f+TIME*.42);
   vec2 ondas=vec2(f-.5,g-.5)*(rio ? .054 : .009);
   vec2 uv=vec2(SCREEN_UV.x,1.-SCREEN_UV.y);
   uv.y-=w.y*PROJECTION_MATRIX[1][1]*VIEW_MATRIX[1][1];
   vec3 imagem=texture(espelho,uv+ondas).rgb;
   vec3 fundo=rio ? vec3(.019,.075,.081) : barro*.36;
   vec3 superficie=fundo+imagem*(.54+.29*f)+smoothstep(.77,.98,g)*.14;
   ALBEDO=mix(ALBEDO,superficie,agua*(1.-sangue));
   NORMAL=normalize(NORMAL+vec3(ondas*5.,0.));
  }
 }
 float nuvem=ruido(w.xz*.22-TIME*vec2(.11,.036));
 ALBEDO*=.78+.39*smoothstep(.31,.73,nuvem);
}
