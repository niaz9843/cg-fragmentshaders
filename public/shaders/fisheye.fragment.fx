#version 300 es
precision mediump float;

// Input
in vec2 model_uv;

// Uniforms
uniform sampler2D image;

// Output
out vec4 FragColor;

void main() {
    // Convert texture coordinates from [0, 1] to [-1, 1]
    vec2 coord = model_uv * 2.0 - 1.0;

    // Calculate the angle
    float beta = atan(coord.y, coord.x);

    // Calculate the distorted radius
    float radius = pow(length(coord), 1.5);

    // Calculate fish eye texture coordinates
    vec2 fishEye = vec2(radius * cos(beta),
                        radius * sin(beta));

    // Zoom in to eliminate corner bezels
    fishEye *= 0.84;

    // Convert coordinates back to [0, 1]
    fishEye = 0.5 * (fishEye + 1.0);

    // Sample the texture using distorted coordinates
    FragColor = texture(image, fishEye);
}
