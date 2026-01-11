shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_lambert, specular_schlick_ggx;

// 基础颜色 (Diffuse)
uniform vec4 albedo : source_color = vec4(0.5, 0.5, 0.5, 1.0); 

// 霓虹环境光颜色 (Cyberpunk Ambient Color) - 深蓝/紫
uniform vec3 cyberpunk_ambient_color = vec3(0.1, 0.0, 0.3); 

// 霓虹环境光强度
uniform float ambient_intensity = 0.2;

// 阴影区域的对比度增强系数 (越大阴影越黑，色彩溢出越明显)
uniform float shadow_contrast = 2.0; 

void fragment() {
    // 获取当前像素的普通颜色 (Albedo)
    vec3 base_color = albedo.rgb;
    
    // 获取 Godot 计算的原始光照（包括来自灯光和环境光的贡献）
    vec3 original_light = LIGHT;
    
    // =======================================================
    // 步骤 1: 模拟彩色环境光/彩色阴影
    // N.B: 这里的'LIGHT_IS_LOCAL'和'LIGHT'是Godot内置的
    // =======================================================
    
    // LIGHT_IS_LOCAL 并非真正的阴影因子，但 LIGHT.a (用于内置灯光)
    // 可以帮助区分光照区域和非光照区域
    
    // 估算阴影区域（即光照贡献较低的区域）
    // dot(NORMAL, light_dir) 是一个粗略的光照因子
    float light_factor = original_light.a; 
    
    // 如果光照因子很低（在阴影中），增加彩色环境光
    // contrast_factor 越大，阴影区域的色彩注入越明显
    float ambient_contribution = mix(1.0, 0.0, light_factor * shadow_contrast); 

    // 将彩色环境光注入到阴影区域
    vec3 colored_ambient = cyberpunk_ambient_color * ambient_contribution * ambient_intensity;
    
    // 将彩色环境光添加到基础颜色上 (注意不要影响到被直接照亮的区域)
    base_color += colored_ambient;
    
    // =======================================================
    // 步骤 2: 最终着色
    // =======================================================

    ALBEDO = base_color;
    // 使用原始光照强度，但颜色被我们的彩色环境光影响
    EMISSION = colored_ambient * 0.5; // 让阴影区域略微“发光”以模拟霓虹反射
    ROUGHNESS = 0.4;
    METALLIC = 0.1;
}