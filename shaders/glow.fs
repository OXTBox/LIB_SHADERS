#version 330
// glow.fs - a blurred shape -> the glow (or shadow) colour. MIT licence.
// Outer glow and drop shadow (drawn under the object), color overlay (on the sharp shape).
// knock: the object is translucent (blendLevel): LiveCode draws it with its effects as one layer, so nothing of
// the glow / shadow shows under the object itself (measured 28 Nov 2026).
in vec2 fragTexCoord;
in vec4 fragColor;
uniform sampler2D texture0;  // the blurred shape (its alpha counts)
uniform sampler2D mask;      // the sharp shape
uniform vec2 shift;          // where the object is, from this texture (a drop shadow is drawn moved)
uniform vec4 glowColor;      // r, g, b, opacity (0..1)
uniform float knock;         // 1: none under the object
out vec4 finalColor;

void main()
{
    float a = texture(texture0, fragTexCoord).a;
    if (knock > 0.5) a *= 1.0 - texture(mask, fragTexCoord + shift).a;
    finalColor = vec4(glowColor.rgb, glowColor.a * a);
}
