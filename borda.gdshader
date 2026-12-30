shader_type canvas_item;
void fragment(){
 float d=length((UV-.5)*vec2(1.08,1.));
 COLOR=vec4(.008,.019,.044,.64*smoothstep(.32,.79,d));
}
