#version 330
// glow.fs - a blurred shape -> the glow (or shadow) colour, its alpha lifted by "spread". MIT licence.
// Outer glow and drop shadow (drawn under the object), color overlay (spread 0 on the sharp shape).
in vec2 fragTexCoord;
in vec4 fragColor;
uniform sampler2D texture0;  // the blurred shape (its alpha counts)
uniform vec4 glowColor;      // r, g, b, opacity (0..1)
uniform float spread;        // 0..1: that much of the size stays solid before it fades
out vec4 finalColor;

void main()
{
    float a = texture(texture0, fragTexCoord).a;
    a = clamp(a / (1.0 - min(spread, 0.98)), 0.0, 1.0);
    finalColor = vec4(glowColor.rgb, glowColor.a * a);
}
