#version 300 es
precision highp float;

in vec2 v_texcoord;
uniform sampler2D tex;
uniform float time;
out vec4 fragColor;

/* Tunables */
const vec3 neonColor = vec3(0.0, 1.0, 1.0);
const float edgeThreshold = 0.25;   // Higher = fewer edges
const float glowStrength = 0.6;     // Keep subtle
const float sampleOffset = 1.0 / 1200.0; // Smaller = thinner edges

float luminance(vec3 c) {
    return dot(c, vec3(0.299, 0.587, 0.114));
}

void main() {
    vec4 original = texture(tex, v_texcoord);

    // Sample neighbors
    float center = luminance(original.rgb);
    float right  = luminance(texture(tex, v_texcoord + vec2(sampleOffset, 0.0)).rgb);
    float down   = luminance(texture(tex, v_texcoord + vec2(0.0, sampleOffset)).rgb);

    // Simple edge detection
    float edge = abs(center - right) + abs(center - down);

    // Keep only strong edges
    edge = smoothstep(edgeThreshold, edgeThreshold + 0.2, edge);

    // Subtle animated pulse
    float pulse = sin(time * 2.0) * 0.15 + 0.85;

    vec3 glow = neonColor * edge * glowStrength * pulse;

    // ADD glow on top of original (don't darken anything)
    vec3 finalColor = original.rgb + glow;

    fragColor = vec4(finalColor, original.a);
}
