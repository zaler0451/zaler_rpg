shader_type spatial;

// Adapted from here: https://godotshaders.com/snippet/fresnel/

uniform bool looked_at;

const vec3 witcher_color = vec3(1.0, 0.0, 0.0);
uniform float witcher_intensity;

void fragment() {
	if (witcher_intensity > 0.0) {
		ALBEDO = witcher_color;
		float witcher_fresnel = (1.0 - dot(normalize(NORMAL), normalize(VIEW))) * witcher_intensity;
		ALPHA = witcher_fresnel;
	} else if (looked_at) {
		ALBEDO = vec3(1.0);
		float basic_fresnel = 1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0 );
		ALPHA = basic_fresnel;
	} else {
		ALPHA = 0.0;
	}
}