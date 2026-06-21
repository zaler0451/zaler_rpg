shader_type canvas_item;

// textureLOD blur method from here: https://docs.godotengine.org/en/stable/tutorials/shaders/screen-reading_shaders.html

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest_mipmap;
uniform float blur_level : hint_range(0.0, 5.0, 0.01) = 2.5;

void fragment() {
    COLOR = textureLod(screen_texture, SCREEN_UV, blur_level);
}