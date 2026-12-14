#version 300 es
precision mediump float;

// Input
in vec2 model_uv;

// Uniforms
uniform sampler2D image;

// Output
out vec4 FragColor;

void main() {
    // Retrieve the original pixel color
    vec4 color = texture(image, model_uv);

    // Round RGB components to five color levels
    vec3 toonColor = round(color.rgb * 4.0) / 4.0;

    // Output the cartoon color
    FragColor = vec4(toonColor, color.a);
}
