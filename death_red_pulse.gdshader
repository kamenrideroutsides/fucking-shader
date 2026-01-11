shader_type canvas_item;

uniform float health_percent : hint_range(0.0, 1.0) = 0.3;  // 血量百分比
uniform float pulse_speed = 2.0;  // 脉冲速度
uniform float vignette_intensity = 0.8;  // 暗角强度
uniform vec3 danger_color : source_color = vec3(1.0, 0.0, 0.0);  // 危险颜色

void fragment() {
    vec2 uv = UV;
    
    // 距离中心的距离
    vec2 center = vec2(0.5, 0.5);
    float dist = distance(uv, center);
    
    // 心跳脉冲（越濒死越快）
    float pulse_rate = mix(1.0, 3.0, 1.0 - health_percent);
    float pulse = sin(TIME * pulse_speed * pulse_rate) * 0.5 + 0.5;
    pulse = pow(pulse, 2.0);
    
    // 暗角效果（边缘暗）
    float vignette = smoothstep(0.3, 1.2, dist);
    vignette *= vignette_intensity;
    
    // 根据血量调整强度
    float danger_level = 1.0 - health_percent;
    danger_level = pow(danger_level, 0.5);  // 平滑过渡
    
    // 红色叠加（边缘强烈，中心淡化）
    float red_overlay = vignette * pulse * danger_level;
    
    // 饱和度降低（濒死时画面失色）
    vec4 original = texture(TEXTURE, uv);
    float gray = dot(original.rgb, vec3(0.299, 0.587, 0.114));
    vec3 desaturated = mix(original.rgb, vec3(gray), danger_level * 0.5);
    
    // 最终颜色
    vec3 final_color = mix(desaturated, danger_color, red_overlay);
    
    COLOR = vec4(final_color, red_overlay * 0.3 + original.a * 0.7);
}
