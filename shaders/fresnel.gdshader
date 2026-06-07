shader_type spatial;

// Adapted from here: https://godotshaders.com/snippet/fresnel/

uniform bool looked_at;

const vec3 witcher_color = vec3(1.0, 0.0, 0.0);
uniform float witcher_intensity;

uniform sampler2D tex;

void fragment() {
	vec4 pixel = texture(tex, vec2(UV.x*3.0, UV.y*2.0));
	vec3 tex_color = vec3(pixel.r, pixel.g, pixel.b);
	if (witcher_intensity > 0.0) {
		vec3 witcher_fresnel = (1.0 - dot(normalize(NORMAL), normalize(VIEW))) * witcher_color * vec3(witcher_intensity);
		ALBEDO = tex_color + vec3(witcher_fresnel);
	} else if (!looked_at) {
		ALBEDO = tex_color;
	} else {
		float basic_fresnel = 1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0 );
		ALBEDO = tex_color + vec3(basic_fresnel)/2.0;
	}
}