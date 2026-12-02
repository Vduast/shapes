shader_type canvas_item;
// Transición de iris: un círculo que se cierra (progress 0 -> 1) hasta tapar toda la pantalla
// con el color de fondo, y se abre (1 -> 0) para revelar la escena nueva. El borde lleva un
// aro dorado. scene_manager.gd anima `progress` y pasa el tamaño real del ColorRect.
//   progress = 0 -> todo visible (nada tapado)     progress = 1 -> todo tapado

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec2 rect_size = vec2(1280.0, 720.0);
uniform vec2 center = vec2(0.5, 0.5);                 // centro del iris (0..1 del rectángulo)
uniform vec4 cover_color : source_color = vec4(0.10, 0.08, 0.20, 1.0);
uniform vec4 ring_color : source_color = vec4(1.0, 0.84, 0.18, 1.0);
uniform float ring_width = 10.0;

void fragment() {
	vec2 px = UV * rect_size;
	vec2 c = center * rect_size;
	// Radio con el que el hueco llega a la esquina más lejana
	float max_r = length(max(c, rect_size - c)) + ring_width;
	float r = (1.0 - progress) * max_r;
	float d = length(px - c) - r;                      // > 0 fuera del hueco = tapado
	float aa = max(fwidth(d), 0.0001);

	float cover = smoothstep(-aa, aa, d);
	cover = max(cover, step(0.999, progress));         // cerrado del todo: sin ningún agujero en el centro
	float ring = cover * (1.0 - smoothstep(ring_width - aa, ring_width + aa, d));
	ring *= 1.0 - smoothstep(0.85, 1.0, progress);     // el aro se apaga al cerrarse del todo

	vec3 col = mix(cover_color.rgb, ring_color.rgb, ring);
	COLOR = vec4(col, cover);
}
