shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled;
uniform vec3 cor;
void vertex(){
 POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*MODEL_MATRIX*vec4(0.,0.,0.,1.)+vec4(VERTEX.xy,0.,0.));
}
void fragment(){
 float r=length(UV-.5);
 ALBEDO=cor;
 ALPHA=pow(max(0.,1.-r*2.),3.)*(.55+.045*sin(TIME*11.));
}
