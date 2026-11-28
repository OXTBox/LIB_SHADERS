#version 330
// blur.fs - one direction of a gaussian blur (run twice: across, then down). MIT licence.
// LiveCode's effects blur the object's shape by their "size" (pixels); box3pass (three box blurs, his
// most used filter) is close to a gaussian, so one gaussian stands for every filter.
in vec2 fragTexCoord;
in vec4 fragColor;
uniform sampler2D texture0;
uniform vec2 texel;      // 1 / the texture's size in pixels
uniform vec2 dir;        // (1, 0) across, (0, 1) down
uniform float radius;    // pixels; the glow fades out over about this distance
out vec4 finalColor;

void main()
{
    if (radius < 0.5) { finalColor = texture(texture0, fragTexCoord); return; }
    float sigma = radius / 2.0;
    float stp = max(1.0, radius / 24.0);     // at most ~49 samples: a big glow stays quick
    vec4 sum = vec4(0.0);
    float wsum = 0.0;
    for (float x = -radius; x <= radius; x += stp) {
        float w = exp(-0.5 * x * x / (sigma * sigma));
        sum += texture(texture0, fragTexCoord + dir * texel * x) * w;
        wsum += w;
    }
    finalColor = sum / wsum;
}
