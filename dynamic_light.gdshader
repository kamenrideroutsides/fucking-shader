shader_type canvas_item;

uniform vec2 light_pos = vec2(0.5, 0.5);
uniform vec4 light_color : source_color = vec4(1.0, 0.9, 0.7, 1.0);
uniform float light_intensity = 1.5;
uniform float light_radius = 0.5;
uniform float ambient = 0.2;

void fragment() {
    vec4 tex = texture(TEXTURE, UV);
    vec2 dir = light_pos - UV;
    float dist = length(dir);
    float atten = 1.0 - smoothstep(0.0, light_radius, dist);
    atten = pow(atten, 2.0);
    vec3 lighting = mix(vec3(ambient), light_color.rgb * light_intensity, atten);
    COLOR = vec4(tex.rgb * lighting, tex.a);
}
