// Raios de luz que descem das copas. Fitas presas ao mundo, deitadas na direcao do sol ou da lua e de frente para a camera.
// Desenho das faixas adaptado do nosso hd2d_sunbeam (Cacador de Espiritos, biblioteca de jogos).
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
#include "ruido.gdshaderinc"
uniform vec3 jogador;
uniform vec3 astro = vec3(0.0, 1.0, 0.0); // do chao para o sol ou a lua
uniform vec3 cor = vec3(1.0);             // luz linear
uniform float forca = 0.0;
varying vec3 w; varying vec3 dado;
void vertex(){
	dado = vec3(fract(MODEL_MATRIX[3].x*0.73),2.7,0.0);                                 // sorte, largura, altura do chao
	vec3 alto = MODEL_MATRIX[3].xyz; float comp = min((alto.y - dado.z) / max(astro.y, 0.22), 11.0);
	vec3 lado = normalize(cross(astro, INV_VIEW_MATRIX[2].xyz));
	w = alto - astro * comp * UV.y + lado * (UV.x - 0.5) * dado.y * mix(0.75, 1.35, UV.y);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
}
void fragment(){
	float t = TIME * 0.16 + dado.x * 40.0;
	float env = pow(max(sin(UV.x * PI), 0.0001), 2.3) * smoothstep(0.0, 0.35, UV.y) * (1.0 - smoothstep(0.40, 1.0, UV.y));
	float faixas = clamp(0.58 + 0.27 * sin(UV.x * (9.0 + 6.0 * dado.x) + dado.x * 30.0) + 0.15 * cos(UV.x * 21.0 - t), 0.08, 1.0);
	float respira = smoothstep(0.25, 0.65, ruido(vec2(dado.x * 91.0, t * 0.5)));   // cada raio acende e apaga devagar, como folha mexendo
	vec3 d = w - jogador - vec3(0.0, 1.0, 0.0); vec3 v = normalize(w - CAMERA_POSITION_WORLD); d -= v * dot(d, v);
	env *= smoothstep(0.55, 1.7, length(d));                    // nada passa na frente do personagem
	ALBEDO = cor * env * faixas * respira * forca; ALPHA = 1.0;
}

