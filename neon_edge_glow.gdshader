shader_type canvas_item;

uniform vec4 neon_color : source_color = vec4(0.0, 1.0, 1.0, 1.0);  // 霓虹灯颜色(青色)
uniform float glow_width = 0.05;  // 发光边缘宽度
uniform float rotation_speed = 1.0;  // 旋转速度
uniform float pulse_speed = 2.0;  // 闪烁速度
uniform float brightness = 2.0;  // 亮度

void fragment() {
    vec4 tex = texture(TEXTURE, UV);
    
    // 计算到中心的角度和距离
    vec2 center = vec2(0.5, 0.5);
    vec2 dir = UV - center;
    float angle = atan(dir.y, dir.x);  // -PI 到 PI
    float dist = length(dir);
    
    // 时间驱动的旋转动画
    float time_offset = TIME * rotation_speed;
    float rotating_angle = mod(angle + time_offset, 6.28318);  // 2*PI
    
    // 创建旋转的光带（0-1循环）
    float light_band = fract(rotating_angle / 6.28318);
    
    // 闪烁效果
    float pulse = sin(TIME * pulse_speed) * 0.5 + 0.5;
    
    // 检测边缘
    vec4 edge_sample = texture(TEXTURE, UV);
    float edge = 0.0;
    
    // 4方向采样检测边缘
    float samples = 8.0;
    for(float i = 0.0; i < samples; i++) {
        float sample_angle = (i / samples) * 6.28318;
        vec2 offset = vec2(cos(sample_angle), sin(sample_angle)) * glow_width;
        float sample_alpha = texture(TEXTURE, UV + offset).a;
        edge += abs(tex.a - sample_alpha);
    }
    edge = clamp(edge, 0.0, 1.0);
    
    // 组合效果：边缘 * 光带 * 闪烁
    float glow = edge * light_band * pulse * brightness;
    
    // 最终颜色
    vec3 final_color = tex.rgb + neon_color.rgb * glow;
    COLOR = vec4(final_color, tex.a);
}
