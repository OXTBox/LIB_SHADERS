#version 330
// neon_bright.fs - the lit part of a frame, ready to blur into a glow. MIT licence.
// Tube f1-06 (LIB_SHADERS/NEON_REVEAL_PLAN.md). The game's background is taken away first, so a grey or
// coloured background does not glow: only what is drawn on it does.
// lines = 1 (the glow panel's THIN LINES: BRIGHTER, 9 Dec 2026): the brightest of the 2 x 2 frame pixels under
// each view pixel instead of their mix, so a 1-pixel line keeps all its light when the frame is shrunk
// (mixed, it glows at half). lines = 0: exactly as before.
in vec2 fragTexCoord;
in vec4 fragColor;
uniform sampler2D texture0;  // the frame (sBig, drawn shrunk to the view's size)
uniform vec3 background;     // the game's background colour, 0..1
uniform vec2 bigTexel;       // 1 / the frame's size in pixels (used when lines = 1)
uniform float lines;         // 0 = as drawn, 1 = thin lines brighter
out vec4 finalColor;

void main()
{
    vec3 c = texture(texture0, fragTexCoord).rgb;
    if (lines > 0.5) {
        vec2 h = 0.5 * bigTexel;
        c = max(max(texture(texture0, fragTexCoord + vec2(-h.x, -h.y)).rgb, texture(texture0, fragTexCoord + vec2(h.x, -h.y)).rgb),
                max(texture(texture0, fragTexCoord + vec2(-h.x, h.y)).rgb, texture(texture0, fragTexCoord + vec2(h.x, h.y)).rgb));
    }
    finalColor = vec4(max(c - background, vec3(0.0)), 1.0);
}
