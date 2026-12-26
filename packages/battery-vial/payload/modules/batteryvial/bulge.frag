#version 440
// The screen edge swelling out: a rounded box melted into a straight edge.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float edgeX;      // where the screen frame starts
    float melt;
    float radius;
    vec2 itemSize;
    vec2 center;
    vec2 halfSize;
    vec4 fillColor;
};

float roundedBox(vec2 p, vec2 size, float r) {
    vec2 q = abs(p) - size + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

float smoothMin(float a, float b, float k) {
    float h = max(k - abs(a - b), 0.0) / k;
    return min(a, b) - h * h * k * 0.25;
}

void main() {
    vec2 p = qt_TexCoord0 * itemSize;
    float edge = edgeX - p.x;
    float d = smoothMin(edge, roundedBox(p - center, halfSize, radius), max(melt, 0.001));
    float shape = 1.0 - smoothstep(-0.6, 0.6, d);
    // Overlap the frame a little, so no gap shows if it is shifted.
    shape *= smoothstep(-4.0, -3.0, edge);
    shape *= smoothstep(0.0, 0.8, max(edge, 0.0) - d + step(edge, 0.0));
    fragColor = vec4(fillColor.rgb * fillColor.a, fillColor.a) * shape * qt_Opacity;
}
