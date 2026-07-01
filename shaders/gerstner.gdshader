shader_type spatial;

// Adapted from mathematical description of Gerstner waves
// found here: https://en.wikipedia.org/wiki/Trochoidal_wave

uniform float speed;

// a_m | Φ_m | h | g
uniform float amplitude;
uniform float phase;
uniform float mean_depth;
uniform float gravity;

// k_x,m | k_z,m 
uniform float x_frequency_1;
uniform float z_frequency_1;
uniform float x_frequency_2;
uniform float z_frequency_2;
uniform float x_frequency_3;
uniform float z_frequency_3;

vec3 wave(float x, float z, float x_freq, float z_freq) {
	float spatial_freq = sqrt(pow(x_freq, 2) + pow(z_freq, 2));
	float angular_freq = sqrt(gravity * spatial_freq * tanh(spatial_freq * mean_depth));
	float theta = x_freq*x + z_freq*z - angular_freq*(TIME*speed) - phase;
	float fx = x - (x_freq/spatial_freq) * (amplitude/tanh(spatial_freq*mean_depth)) * sin(theta);
	float fy = amplitude * cos(theta);
	float fz = z - (z_freq/spatial_freq) * (amplitude/tanh(spatial_freq*mean_depth)) * sin(theta);
	return vec3(fx, fy, fz);
}

varying float height;
void vertex() {
	vec3 wave1 = wave(VERTEX.x, VERTEX.z, x_frequency_1, z_frequency_1);
	vec3 wave2 = wave(VERTEX.x, VERTEX.z, x_frequency_2, z_frequency_2);
	vec3 wave3 = wave(VERTEX.x, VERTEX.z, x_frequency_3, z_frequency_3);
	VERTEX = (wave1 + wave2 + wave3)/3.0;
	height = VERTEX.y;
}

void fragment() {
	ALBEDO = mix(vec3(0.2, 0.3, 1), vec3(0.7, 0.8, 1.0), height);
	//vec3(0.3, 0.5, 1)
	METALLIC = 10.0;
}