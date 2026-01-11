shader_type canvas_item;

uniform float rotation_speed = 2.0;  // 旋转速度
uniform float trail_length = 0.3;  // 拖尾长度(0-1)
uniform float glow_size = 0.12;  // 光点大小
uniform float brightness = 4.0;  // 亮度
uniform float edge_thickness = 0.05;  // 边缘厚度

// 计算点到矩形边缘的最短距离和边缘位置(0-1)
vec2 get_edge_info(vec2 uv) {
    // 到四条边的距离
    float dist_left = uv.x;
    float dist_right = 1.0 - uv.x;
    float dist_top = uv.y;
    float dist_bottom = 1.0 - uv.y;
    
    // 找最近的边
    float min_dist = min(min(dist_left, dist_right), min(dist_top, dist_bottom));
    
    // 计算沿边缘的位置参数(0-4)
    float edge_pos = 0.0;
    
    if (min_dist == dist_top) {
        // 顶边: 从左到右 (0-1)
        edge_pos = uv.x;
    }
    else if (min_dist == dist_right) {
        // 右边: 从上到下 (1-2)
        edge_pos = 1.0 + uv.y;
    }
    else if (min_dist == dist_bottom) {
        // 底边: 从右到左 (2-3)
        edge_pos = 2.0 + (1.0 - uv.x);
    }
    else {
        // 左边: 从下到上 (3-4)
        edge_pos = 3.0 + (1.0 - uv.y);
    }
    
    return vec2(min_dist, edge_pos / 4.0);  // 归一化到0-1
}

void fragment() {
    vec4 tex = texture(TEXTURE, UV);
    
    // 获取边缘信息
    vec2 edge_info = get_edge_info(UV);
    float dist_to_edge = edge_info.x;
    float edge_position = edge_info.y;  // 0-1 沿边缘的位置
    
    // 光点位置随时间移动
    float light_pos = fract(TIME * rotation_speed * 0.25);  // 0-1循环
    
    // 计算光点到当前位置的距离（考虑循环）
    float pos_diff = edge_position - light_pos;
    // 处理0-1边界的循环
    if (pos_diff > 0.5) pos_diff -= 1.0;
    if (pos_diff < -0.5) pos_diff += 1.0;
    
    // 光点强度
    float point_intensity = 1.0 - clamp(abs(pos_diff) / glow_size, 0.0, 1.0);
    point_intensity = pow(point_intensity, 3.0);
    
    // 拖尾效果（只在光点后方）
    float trail = 0.0;
    if (pos_diff < 0.0) {
        float trail_dist = abs(pos_diff) / trail_length;
        trail = 1.0 - clamp(trail_dist, 0.0, 1.0);
        trail = pow(trail, 2.0);
    }
    
    // 合并光点和拖尾
    float light_intensity = max(point_intensity, trail * 0.6);
    
    // 彩虹色（基于边缘位置）
    float hue = fract(edge_position + TIME * 0.1);
    vec3 rainbow;
    float h6 = hue * 6.0;
    float x = 1.0 - abs(mod(h6, 2.0) - 1.0);
    if(h6 < 1.0) rainbow = vec3(1.0, x, 0.0);
    else if(h6 < 2.0) rainbow = vec3(x, 1.0, 0.0);
    else if(h6 < 3.0) rainbow = vec3(0.0, 1.0, x);
    else if(h6 < 4.0) rainbow = vec3(0.0, x, 1.0);
    else if(h6 < 5.0) rainbow = vec3(x, 0.0, 1.0);
    else rainbow = vec3(1.0, 0.0, x);
    
    // 只在边缘附近发光
    float edge_mask = 1.0 - smoothstep(0.0, edge_thickness, dist_to_edge);
    
    // 最终效果
    float glow = edge_mask * light_intensity * brightness;
    vec3 final_color = tex.rgb + rainbow * glow;
    
    COLOR = vec4(final_color, tex.a);
}
