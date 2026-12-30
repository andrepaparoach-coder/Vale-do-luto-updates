shader_type spatial;
render_mode unshaded,depth_draw_never;
void fragment(){ALBEDO=vec3(.012,.008,.013); ALPHA=.86*(1.-smoothstep(.1,.5,length(UV-.5)));}
