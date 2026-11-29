# LIB_SHADERS plan (steps 1-4 done: 1, 3, 4 on 27 Nov; step 2, LiveCode's pixels, measured 28 Nov evening)

What the owner saw (26 Nov): the Python windows have none of the aura and blur that LiveCode shows.

1. Look first: which of his stacks show glow / shadow / blur, and how (LiveCode graphic effects on objects:
   outerGlow, innerGlow, dropShadow, innerShadow, colorOverlay; blendLevel; ink). The corpus scripts set them
   only once (outerGlow); most are set by hand in the stacks, so read the harvests' props, not the scripts.
2. Measure in LiveCode what each effect draws (size, spread, opacity, filter), as we did for roundRadius.
3. One shader at a time in raylib: a blur pass, then glow = blurred copy of the shape under it, then shadow
   = blurred copy, offset and darkened. Drawn into a render texture per object that has an effect.
4. The Python window draws an object's effects from its props; a stack with no effects costs nothing.
5. The same .fs files for xt3d (raylib's LoadShader / BeginShaderMode are in xt3d already, about 40 calls).
6. Then on purpose: the Priority Tube's glass (aura on the tube, soft bubbles), if he wants it.

## Done 27 Nov (x1-09, helper B; xtalk_py branch shaders: docs/SHADERS.md)

Step 1, which of his stacks use effects (harvest props read by a script, 51 files):

| Harvest | outerGlow | innerGlow | dropShadow | innerShadow | colorOverlay | on |
|---|---|---|---|---|---|---|
| 3DShufflepuckaroo_v5_NeonArcade | 9 | 4 | - | - | - | graphics |
| XtRedeemer_FIRST_SUCCESS | 76 | - | - | 2 | 40 | buttons, fields, graphics |
| OLD_VIBECODE3D_GUI_v1 | 44 | - | - | 1 | 20 | buttons, fields, graphics |
| LightCycles3 | - | - | 2 | - | - | graphics |

Scripts set only outerGlow["size"] / ["spread"] (hover glows in OLD_VIBECODE3D_GUI, NeonArcade's glow resets).
All blendMode "normal"; filters box3pass (most) and gaussian.

Step 2: NOT measured. The probe (export snapshot ... with effects on an invisible stack) got no answer and the
standalone server stayed silent. Next: the arrays' defaults (no snapshot), then a glow's pixel profile with the
roundRadius recipe. Until then the look follows LiveCode's documented meaning (uncalibrated).

Step 3: shaders/blur.fs (gaussian, one direction a pass), glow.fs (outer glow, drop shadow, color overlay),
inner.fs (inner glow, inner shadow). One texture per object (its shape) + one blur per effect, made again only when
its look changes. Step 4: a stack without effects loads no shader and makes no texture (measured: same frame time).

## Done 28 Nov evening (x1-09 step 2, branch effect-pixels here and in xtalk_py)

Measured in LiveCode 9.6.3 with a window (the xt3d bench): xtalk_py docs/LIVECODE_FACTS.md "Graphic effects".
blur.fs takes LiveCode's sigma; new grow.fs (spread grows the shape, hard round edge; inner effects shrink it);
glow.fs knocks out under a translucent object; the spread remap left glow.fs and inner.fs. Filter kinds and range
draw the same in LiveCode, so one gaussian is right. 26 probe cells: mean 0.12 of 255 from LiveCode's pictures.

Not done (27 Nov list): blendMode, knockout, range, filter kinds (one gaussian for all). Step 5 (xt3d) and 6 (Priority Tube's
glass) not started.
