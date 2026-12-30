shader_type spatial;
render_mode cull_disabled,unshaded;
uniform sampler2D atlas:source_color,filter_linear_mipmap;
uniform float passo;
uniform float dor;
uniform vec3 brilho;
void vertex(){
 float y=VERTEX.y;
 float f=sin(TIME*9.)*passo;
 float lado=sign(VERTEX.x);
 VERTEX.x+=sin(y*6.+TIME*3.)*.032*smoothstep(.26,.56,abs(VERTEX.x))+.16*lado*f*max(0.,1.-y*1.45);
 VERTEX.y+=max(0.,lado*f)*.14*max(0.,1.-y*2.);
}
void fragment(){
 vec3 c=texture(atlas,UV).rgb;
 ALBEDO=c*1.19+brilho*(c+.13)+vec3(.65,.17,.11)*dor;
}
