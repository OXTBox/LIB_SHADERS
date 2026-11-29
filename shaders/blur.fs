#version 330
// blur.fs - one direction of a gaussian blur (run twice: across, then down). MIT licence.
// LiveCode's effects: measured 28 Nov 2026 (LiveCode 9.6.3, xtalk_py docs/LIVECODE_FACTS "Graphic effects"):
// box3pass and gaussian draw the same: a gaussian of sigma = max(1, 0.95 * (size / 3 + 0.4)) * (1 - spread) ^ 0.75.
// The caller works sigma out; the texture is sampled bilinear, so a big blur may skip every other texel.
in vec2 fragTexCoord;
in vec4 fragColor;
uniform sampler2D texture0;
uniform vec2 texel;      // 1 / the texture's size in pixels
uniform vec2 dir;        // (1, 0) across, (0, 1) down
uniform float sigma;     // pixels; 0 = copy
out vec4 finalColor;

void main()
{
    if (sigma < 0.05) { finalColor = texture(texture0, fragTexCoord); return; }
    float reach = ceil(3.0 * sigma);
    float stp = max(1.0, reach / 48.0);      // at most ~97 samples: a big glow stays quick
    vec4 sum = vec4(0.0);
    float wsum = 0.0;
    for (float x = -reach; x <= reach; x += stp) {
        float w = exp(-0.5 * x * x / (sigma * sigma));
        sum += texture(texture0, fragTexCoord + dir * texel * x) * w;
        wsum += w;
    }
    finalColor = sum / wsum;
}
