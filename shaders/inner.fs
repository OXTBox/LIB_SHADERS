#version 330
// inner.fs - inner glow / inner shadow: inside the shape only, where the blurred shape thins. MIT licence.
in vec2 fragTexCoord;
in vec4 fragColor;
uniform sampler2D texture0;  // the blurred shape
uniform sampler2D mask;      // the sharp shape (inside = its alpha)
uniform vec2 shift;          // inner shadow: the blurred shape moved by distance at angle (texture units)
uniform vec4 glowColor;
uniform float spread;
uniform float center;        // innerGlow["source"] = center: glow from the middle out, not from the edges in
out vec4 finalColor;

void main()
{
    float m = texture(mask, fragTexCoord).a;
    float b = texture(texture0, fragTexCoord - shift).a;
    float a = center > 0.5 ? b : 1.0 - b;
    a = clamp(a / (1.0 - min(spread, 0.98)), 0.0, 1.0);
    finalColor = vec4(glowColor.rgb, glowColor.a * a * m);
}
