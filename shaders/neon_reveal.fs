#version 330
// neon_reveal.fs - the frame plus its glow, the glow turned on along a wipe. MIT licence.
// Tube f1-06 (LIB_SHADERS/NEON_REVEAL_PLAN.md). His answers 9 Dec 2026: the wipes as suggested (radial first,
// then clock, diamonds, noise; bars too), the glow stays on after the reveal, a soft halo like the Vectrex preset.
//
//   shown = picture + glow * strength * mask
//   mask  = 1 where the wipe has passed: 0 everywhere at progress 0, 1 everywhere at progress 1
//
// wipe: 0 radial (rings out from spot), 1 clock (a hand sweeps round spot, from 12 o'clock),
//       2 diamonds (a field of diamonds open), 3 noise (sparkles fill in, the same every run), 4 bars (from the left)
in vec2 fragTexCoord;
in vec4 fragColor;
uniform sampler2D texture0;  // the frame (sBig)
uniform sampler2D glow;      // the lit part blurred (neon_bright.fs, then blur.fs across and down)
uniform vec2 size;           // the view in pixels (720, 540)
uniform vec2 spot;           // where a radial or clock wipe starts, 0..1 from the top left
uniform float progress;      // 0..1
uniform float soft;          // how wide the wipe's edge is, 0..1 of the way
uniform float strength;      // how strong the glow is
uniform int wipe;
out vec4 finalColor;

const float PI = 3.14159265;

float hash(vec2 p)
{
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float wipeValue(vec2 uv)
{
    vec2 px = uv * size;
    vec2 at = spot * size;
    if (wipe == 1) {
        vec2 d = px - at;
        float a = atan(d.x, -d.y);            // 0 at 12 o'clock, clockwise on screen
        return (a < 0.0 ? a + 2.0 * PI : a) / (2.0 * PI);
    }
    if (wipe == 2) {
        float cell = size.y / 6.0;            // six rows of diamonds
        vec2 f = fract(px / cell) - 0.5;
        return abs(f.x) + abs(f.y);           // 0 at a diamond's middle, 1 at the corners
    }
    if (wipe == 3) {
        return hash(floor(px / 3.0));         // 3-pixel sparkles
    }
    if (wipe == 4) {
        return uv.x;
    }
    // radial: the distance from the spot, 1 at the farthest corner
    vec2 c0 = max(at, size - at);
    return length(px - at) / max(1.0, length(c0));
}

void main()
{
    // fragTexCoord runs bottom-up in a render texture drawn upright: the screen's y goes down
    vec2 uv = vec2(fragTexCoord.x, 1.0 - fragTexCoord.y);
    vec4 pic = texture(texture0, fragTexCoord);
    vec3 g = texture(glow, fragTexCoord).rgb;
    float p = progress * (1.0 + soft);
    float mask = 1.0 - smoothstep(p - soft, p, wipeValue(uv));
    if (progress >= 1.0) mask = 1.0;
    if (progress <= 0.0) mask = 0.0;
    finalColor = vec4(min(pic.rgb + g * strength * mask, vec3(1.0)), 1.0);
}
