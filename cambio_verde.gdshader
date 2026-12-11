shader_type canvas_item;

uniform vec4 color_objetivo : source_color = vec4(0.592, 0.757, 0.447, 1.0);
// 0.0 = deja el color original sin modificar, 1.0 = aplica color_objetivo
uniform float aplicar_tinte : hint_range(0.0, 1.0) = 0.0;
// Qué tan amplio es el rango de verdes detectados
uniform float tolerancia_verde : hint_range(0.05, 0.60) = 0.26;
// Multiplicador de brillo para que las franjas se vean nítidas y con cuerpo
uniform float multiplicador_brillo : hint_range(0.5, 1.8) = 1.12;

vec3 rgb_to_hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

vec3 hsv_to_rgb(vec3 c) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

void fragment() {
	vec4 tex_color = texture(TEXTURE, UV);
	if (tex_color.a <= 0.001) {
		discard;
	}

	if (aplicar_tinte > 0.001) {
		vec3 hsv_orig = rgb_to_hsv(tex_color.rgb);

		// En HSV el verde ronda ~0.25 (90°)
		float dist_verde = abs(hsv_orig.x - 0.25);
		dist_verde = min(dist_verde, 1.0 - dist_verde);

		// Filtra zonas verdosas con saturación/brillo reales para no alterar cara, antenas ni contorno
		float es_verde = step(dist_verde, tolerancia_verde) * step(0.10, hsv_orig.y) * step(0.16, hsv_orig.z);

		if (es_verde > 0.5) {
			vec3 hsv_obj = rgb_to_hsv(color_objetivo.rgb);
			// Conserva la relación de brillo/franjas del sprite original pero con la fuerza del color hex
			float brillo_relativo = clamp(hsv_orig.z / 0.65, 0.55, 1.35);
			float val_final = clamp(hsv_obj.z * brillo_relativo * multiplicador_brillo, 0.0, 1.4);
			float sat_final = clamp(hsv_obj.y, 0.0, 1.0);

			vec3 rgb_reemplazo = hsv_to_rgb(vec3(hsv_obj.x, sat_final, val_final));
			tex_color.rgb = mix(tex_color.rgb, rgb_reemplazo, aplicar_tinte);
		}
	}

	COLOR = tex_color * COLOR;
}