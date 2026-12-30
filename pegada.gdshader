shader_type spatial;
render_mode unshaded, depth_draw_never;
#include "oficina/ruido.gdshaderinc"
uniform float idade=0.;
void fragment(){
 vec2 p=UV-.5;
 float sola=min(length((p-vec2(0.,.16))*vec2(2.7,3.4)),length((p+vec2(0.,.28))*vec2(3.4,6.)));
 ALBEDO=vec3(.024,.015,.011);
 ALPHA=(1.-smoothstep(.76,1.,sola))*(.43+.47*ruido(UV*17.))*(1.-smoothstep(10.,23.,idade));
}
