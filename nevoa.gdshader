shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
#include "oficina/ruido.gdshaderinc"
void fragment(){
 vec2 p=UV*vec2(9.,4.)-TIME*vec2(.32,.04);
 float n=ruido(p)+.46*ruido(p*2.8);
 ALBEDO=vec3(.39,.51,.57);
 ALPHA=.39*smoothstep(.28,1.26,n)*(1.-smoothstep(.08,.5,length(UV-.5)));
}
