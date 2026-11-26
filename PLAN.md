# LIB_SHADERS plan (not started: after the Python window scale)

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
