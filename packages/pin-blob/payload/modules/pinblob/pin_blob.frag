#version 440
// Melts a circle into the outline of a rounded rectangle and paints only the
// part that leaves the outline, so the window itself is never covered.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float cornerRadius;
    float blobRadius;
    float melt;
    float inward;
    float fillMix;
    vec2 itemSize;
    vec2 blobCenter;
    vec4 windowRect;
    vec4 surfaceColor;
    vec4 accentColor;
};

float roundedBox(vec2 p, vec2 halfSize, float r) {
    vec2 q = abs(p) - halfSize + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

float smoothMin(float a, float b, float k) {
    float h = max(k - abs(a - b), 0.0) / k;
    return min(a, b) - h * h * k * 0.25;
}

void main() {
    vec2 p = qt_TexCoord0 * itemSize;
    float box = roundedBox(p - windowRect.xy - windowRect.zw * 0.5, windowRect.zw * 0.5, cornerRadius);
    float base = inward > 0.5 ? -box : box;
    float d = smoothMin(base, length(p - blobCenter) - blobRadius, max(melt, 0.001));

    float shape = 1.0 - smoothstep(-0.6, 0.6, d);
    shape *= smoothstep(-1.5, -0.5, base);     // keep to one side of the border
    shape *= smoothstep(0.0, 0.8, base - d);   // nothing where the blob has no pull

    float rim = 1.0 - smoothstep(1.0, 2.0, abs(d + 0.8));
    vec4 color = mix(mix(surfaceColor, accentColor, fillMix), accentColor, rim);
    fragColor = vec4(color.rgb * color.a, color.a) * shape * qt_Opacity;
}
