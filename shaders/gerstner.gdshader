shader_type spatial;

// Adapted from mathematical description of Gerstner waves
// found here: https://en.wikipedia.org/wiki/Trochoidal_wave

// h | g
uniform float mean_depth;
uniform float gravity;

// k_x,m | k_z,m | a_m | Φ_m
group_uniforms wave_1;
uniform float x_frequency_1;
uniform float z_frequency_1;
uniform float amplitude_1;
uniform float phase_1;
uniform float speed_1;
group_uniforms;

group_uniforms wave_2;
uniform float x_frequency_2;
uniform float z_frequency_2;
uniform float amplitude_2;
uniform float phase_2;
uniform float speed_2;
group_uniforms;

group_uniforms wave_3;
uniform float x_frequency_3;
uniform float z_frequency_3;
uniform float amplitude_3;
uniform float phase_3;
uniform float speed_3;
group_uniforms;


vec3[2] wave(float x, float z, float x_freq, float z_freq, float amplitude, float phase, float speed) {
	float spatial_freq = sqrt(pow(x_freq, 2) + pow(z_freq, 2));
	float angular_freq = sqrt(gravity * spatial_freq * tanh(spatial_freq * mean_depth));
	float theta = x_freq*x + z_freq*z - angular_freq*(TIME*speed) - phase;
	float fx = x - (x_freq/spatial_freq) * (amplitude/tanh(spatial_freq*mean_depth)) * sin(theta);
	float fy = amplitude * cos(theta);
	float fz = z - (z_freq/spatial_freq) * (amplitude/tanh(spatial_freq*mean_depth)) * sin(theta);
	// Normal formulae derived in matlab using partial derivative / cross product method described on Wikipedia
	float nx = amplitude * x_freq * sin(-theta);
	float ny = amplitude * pow(x_freq, 2) * cos(-theta) - angular_freq/gravity + amplitude * pow(z_freq, 2) * (cos(-theta)/(angular_freq/gravity));
	float nz = amplitude * z_freq * sin(-theta);
	return vec3[2](vec3(fx, fy, fz), vec3(nx, ny, nz));
}

varying float height;
void vertex() {
	vec3[2] wave_1 = wave(VERTEX.x, VERTEX.z, x_frequency_1, z_frequency_1, amplitude_1, phase_1, speed_1);
	vec3[2] wave_2 = wave(VERTEX.x, VERTEX.z, x_frequency_2, z_frequency_2, amplitude_2, phase_2, speed_2);
	vec3[2] wave_3 = wave(VERTEX.x, VERTEX.z, x_frequency_3, z_frequency_3, amplitude_3, phase_3, speed_3);
	VERTEX = (wave_1[0] + wave_2[0] + wave_3[0])/3.0;
	height = VERTEX.y;
	vec3 raw_normal = (wave_1[1] + wave_2[1] + wave_3[1]);
	NORMAL = raw_normal/normalize(raw_normal);
}

void fragment() {
	//ALBEDO = vec3(0.2, 0.3, 1);
	ALBEDO = mix(vec3(0.2, 0.3, 1), vec3(0.7, 0.8, 1.0), height*3.0);
	METALLIC = 1.0;
}