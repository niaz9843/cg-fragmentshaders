#version 300 es
precision highp float;

// Input
in vec2 model_uv;

// Uniforms
uniform sampler2D image;
uniform float time;
uniform float flight;
uniform sampler2D moonShot;
uniform sampler2D playerPhoto;
uniform sampler2D ballPhoto;
uniform vec4 playerBounds;
uniform vec4 ballBounds;
uniform vec2 playerSize;

// Output
out vec4 FragColor;

vec2 getPosition(float t) {

// Interpolate between recorded positions
    const vec3 frames[47] = vec3[] (
        vec3(0.205, 0.471, 0.436),
        vec3(0.314, 0.474, 0.447),
        vec3(0.647, 0.463, 0.409),
        vec3(0.733, 0.455, 0.396),
        vec3(0.766, 0.451, 0.369),
        vec3(0.790, 0.449, 0.369),
        vec3(0.837, 0.448, 0.400),
        vec3(0.899, 0.446, 0.429),
        vec3(0.924, 0.439, 0.449),
        vec3(0.949, 0.439, 0.464),
        vec3(0.988, 0.431, 0.458),

        vec3(1.062, 0.429, 0.487),
        vec3(1.099, 0.434, 0.511),
        vec3(1.137, 0.426, 0.522),
        vec3(1.650, 0.395, 0.527),
        vec3(1.978, 0.383, 0.518),

        vec3(2.146, 0.369, 0.498),
        vec3(2.292, 0.371, 0.478),
        vec3(2.419, 0.356, 0.471),
        vec3(2.477, 0.359, 0.442),
        vec3(2.583, 0.354, 0.411),
        vec3(2.655, 0.345, 0.407),
        vec3(2.765, 0.328, 0.402),
        vec3(2.852, 0.346, 0.400),
        vec3(2.941, 0.339, 0.402),

        vec3(3.071, 0.345, 0.407),
        vec3(3.134, 0.356, 0.464),
        vec3(3.225, 0.370, 0.480),
        vec3(3.279, 0.367, 0.438),
        vec3(3.333, 0.349, 0.416),
        vec3(3.511, 0.356, 0.384),
        vec3(3.562, 0.357, 0.413),
        vec3(3.601, 0.374, 0.462),
        vec3(3.651, 0.381, 0.482),
        vec3(3.754, 0.384, 0.489),
        vec3(3.798, 0.366, 0.449),
        vec3(3.826, 0.360, 0.413),
        vec3(3.931, 0.352, 0.387),
        vec3(3.968, 0.365, 0.427),

        vec3(4.043, 0.372, 0.447),
        vec3(4.099, 0.381, 0.493),
        vec3(4.143, 0.375, 0.511),
        vec3(4.241, 0.364, 0.471),
        vec3(4.300, 0.360, 0.438),
        vec3(4.333, 0.351, 0.387),
        vec3(4.465, 0.356, 0.427),
        vec3(4.679, 0.367, 0.504)
    );

    // Before the first keyframe
    if (t <= frames[0].x) {
        return frames[0].yz;
    }

    // Interpolate between consecutive keyframes
    for (int i = 0; i < 46; i++) {
        if (t <= frames[i + 1].x) {

            float progress = (t - frames[i].x) /
                (frames[i + 1].x - frames[i].x);

            return mix(frames[i].yz,
                       frames[i + 1].yz,
                       progress);
        }
    }

    // After the last keyframe
    return frames[46].yz;
}

// Read the original 447 x 447 photo using pixel coordinates.
vec3 photoAt(vec2 p) {
    return texture(moonShot, p / 447.0).rgb;
}

vec3 drawShot(vec3 videoColor, float t) {
    // Work in canvas pixels to keep the ball round on the 16:9 display.
    vec2 pixel = model_uv * vec2(800.0, 450.0);
    vec2 playerOrigin = vec2(69.0, 162.0);

    // Hide Curry's legs behind the hill
    float ridge = mix(219.0, 186.0,
        clamp((pixel.x - 61.0) / 66.0, 0.0, 1.0));

    float visible = smoothstep(ridge -1.1, ridge + 1.1, pixel.y);

    vec2 playerUV = (pixel - playerOrigin) / playerSize;
    playerUV.y = 1.0 - playerUV.y;
    if (all(greaterThanEqual(playerUV, vec2(0.0))) && all(lessThanEqual(playerUV, vec2(1.0)))) {
        vec4 player = textureLod(playerPhoto, playerBounds.xy + playerUV * playerBounds.zw, 0.0);
        videoColor = mix(videoColor, player.rgb, player.a * visible);
    }

// Starting position above Curry's fingertips
vec2 release = playerOrigin + playerSize * vec2(0.95, 1.0)
             + vec2(0.0, 10.5);

// Physical properties of a three-point shot
float velocity = 8.71;
float launchAngle = radians(49.7);
float gravity = 1.62;

// Elapsed video time in seconds
float elapsed = time;

// Calculate horizontal displacement
float x = velocity * cos(launchAngle) * elapsed;

// Calculate vertical displacement under lunar gravity
float y = velocity * sin(launchAngle) * elapsed
        - 0.5 * gravity * elapsed * elapsed;

// Convert meters into screen pixels
float pixelsPerMeter = 7.35;

// Calculate basketball position
vec2 ball = release + vec2(x, y) * pixelsPerMeter;

// Simulate increasing distance from the camera
float radius = 11.0 / (1.0 + 0.30 * elapsed);
    vec2 delta = pixel - ball;
    float distanceToBall = length(delta);
    if (distanceToBall < radius + 0.75) {
        // Inverse rotation of the sample coordinates gives three turns of backspin.
        float angle = t * 3.0 * 6.2831853;
        float c = cos(angle), s = sin(angle);
        vec2 q = mat2(c, -s, s, c) * delta / radius;
        vec2 ballUV = 0.5 + vec2(q.x, -q.y) * 0.5;
        vec2 sourceSize = vec2(textureSize(ballPhoto, 0)) * ballBounds.zw;
        float lod = max(0.0, log2(sourceSize.x / (2.0 * radius)));
        vec4 leather = textureLod(ballPhoto, ballBounds.xy + clamp(ballUV, 0.0, 1.0) * ballBounds.zw, lod);
        float edge = 1.0 - smoothstep(radius - 0.75, radius + 0.75, distanceToBall);
        videoColor = mix(videoColor, leather.rgb, leather.a * edge);
    }
    return videoColor;
}

void main() {
    // Center of the pixelated region
    vec2 center = getPosition(time);

    // Half-width and half-height
    vec2 region = vec2(0.065, 0.045);

    // Original texture coordinates
    vec2 uv = model_uv;

    // Check if pixel is inside the rectangle
    if (abs(uv.x - center.x) < region.x &&
        abs(uv.y - center.y) < region.y) {

        // Reduce resolution inside the rectangle
        vec2 grid = vec2(60.0, 34.0);
        uv = (floor(uv * grid) + 0.5) / grid;
    }

    vec4 frame = texture(image, uv);
    if (flight >= 0.0) {
        frame.rgb = drawShot(frame.rgb, clamp(flight, 0.0, 1.0));
    }
    FragColor = frame;
}
