// Round 23: a curtain beside the window, swaying in the draught. Its inner edge moves with the same sway() as
// the curtain's shadow in the moon patch (moon_patch.gdshader, Moonlight.gd), so the shadow on the floor follows it.
shader_type spatial;
render_mode cull_disabled;

uniform vec4 color : source_color = vec4(0.84, 0.8, 0.72, 1.0);
uniform float t = 0.0;
uniform float wind = 1.0;
uniform float curtain = 0.16;  // how much of the glass it covers at rest (share of the glass's width)
uniform float glass_w = 1.0;   // the window's width (m)
uniform float side = 1.0;      // 1: the left curtain (its inner edge to +x), -1: the right one
uniform float phase = 0.4;
uniform vec2 panel = vec2(0.5, 1.4);  // the cloth's width and height (m)
varying float across;

float curtain_sway(float ph) { return sin(t * 0.8 + ph) * 0.35 + sin(t * 2.3 + ph * 2.0) * 0.1; }

void vertex() {
	across = clamp(VERTEX.x * side / panel.x + 0.5, 0.0, 1.0);  // 0 at the wall edge, 1 at the inner edge
	float drop = clamp(0.5 - VERTEX.y / panel.y, 0.0, 1.0);    // 0 at the rod, 1 at the hem
	VERTEX.x += side * curtain * curtain_sway(phase) * wind * glass_w * across;
	VERTEX.z += sin(across * 18.0) * 0.008;                          // the pleats
	VERTEX.z += (0.01 + 0.012 * sin(t * 1.3 + drop * 4.0 + phase)) * drop * wind;  // the hem billows
}

void fragment() {
	ALBEDO = color.rgb * (0.82 + 0.18 * sin(across * 18.0));
	ROUGHNESS = 0.95;
}
