#version 440
// Draws one fill level from the atlas and tints the liquid. Blends between
// two neighbouring levels, so the liquid rises smoothly.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float level;      // 0 to 100
    float glow;       // brightness of the liquid, around 1
    vec4 liquidColor;
    vec4 glassColor;
};
layout(binding = 1) uniform sampler2D atlas;

const vec2 GRID = vec2(11.0, 10.0);   // keep in step with build_atlas.py

vec4 cell(float n) {
    vec2 at = vec2(mod(n, GRID.x), floor(n / GRID.x));
    return texture(atlas, (at + qt_TexCoord0) / GRID);
}

void main() {
    float low = floor(clamp(level, 0.0, 100.0));
    vec4 c = mix(cell(low), cell(min(low + 1.0, 100.0)), clamp(level, 0.0, 100.0) - low);
    // Channels: liquid amount, liquid shading, glass shading (alpha premultiplied).
    vec3 liquid = liquidColor.rgb * (2.0 * c.g * glow);
    vec3 glass = glassColor.rgb * c.b;
    fragColor = vec4(min(liquid + glass, vec3(c.a)), c.a) * qt_Opacity;
}
