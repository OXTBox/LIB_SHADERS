#version 330
// grow.fs - a shape grown (or shrunk) by a round distance, before the blur. MIT licence.
// LiveCode's spread (measured 28 Nov 2026): the shape grows by 1.1 * size * spread - 2 pixels, then blurs less.
// erode = 1 shrinks it instead (not used: LiveCode grows the shape for the inner effects too, measured 28 Nov).
in vec2 fragTexCoord;
in vec4 fragColor;
uniform sampler2D texture0;
uniform vec2 texel;
uniform float grow;      // pixels
uniform float erode;     // 0 grow, 1 shrink
out vec4 finalColor;

void main()
{
    float a0 = texture(texture0, fragTexCoord).a;
    float r = ceil(grow + 1.0);
    float stp = max(1.0, r / 16.0);          // at most 33 x 33 samples (made only when the look changes)
    float a = a0;
    for (float y = -r; y <= r; y += stp) {
        for (float x = -r; x <= r; x += stp) {
            // a texel whose centre is within grow + 0.5 reaches here: a hard round edge, as LiveCode's
            // (spread 255 draws a solid band with no soft rim, measured 28 Nov 2026)
            float w = length(vec2(x, y)) <= grow + 0.5 ? 1.0 : 0.0;
            if (w <= 0.0) continue;
            float s = texture(texture0, fragTexCoord + texel * vec2(x, y)).a;
            if (erode > 0.5) a = min(a, 1.0 - (1.0 - s) * w);
            else a = max(a, s * w);
        }
    }
    finalColor = vec4(1.0, 1.0, 1.0, a);
}
