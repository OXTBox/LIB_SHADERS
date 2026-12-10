#version 330
// neon_bright.fs - the lit part of a frame, ready to blur into a glow. MIT licence.
// Tube f1-06 (LIB_SHADERS/NEON_REVEAL_PLAN.md). The game's background is taken away first, so a grey or
// coloured background does not glow: only what is drawn on it does.
in vec2 fragTexCoord;
in vec4 fragColor;
uniform sampler2D texture0;  // the frame (sBig, drawn shrunk to the view's size)
uniform vec3 background;     // the game's background colour, 0..1
out vec4 finalColor;

void main()
{
    vec3 c = texture(texture0, fragTexCoord).rgb;
    finalColor = vec4(max(c - background, vec3(0.0)), 1.0);
}
