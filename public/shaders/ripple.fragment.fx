#version 300 es
precision mediump float;

// Input
in vec2 model_uv;

// Uniforms
uniform sampler2D image;
uniform float time;

// Output
out vec4 FragColor;

void main() {
    // Color coordinates from [0, 1] to [-1, 1]
    vec2 coord = model_uv * 2.0 -1.0;
    
    // Calculate distance from the center
    float radius = length(coord);

    // Calculate animated ripple offset
    vec2 offset = coord * (sin(radius * 30.0 - time * 5.0) + 0.5) / 60.0;

    // Apply offset to original texture coordinates
    vec2 rippleUV = model_uv + offset;

    rippleUV = (rippleUV - 0.5) * 0.84 + 0.5; 

    // Sample the distorted texture
    FragColor = texture(image, rippleUV);
}
