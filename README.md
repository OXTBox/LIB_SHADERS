# LIB_SHADERS

GPU shaders (GLSL) for the Python windows (xtalk_py: raylib) and for xt3d (the raylib bridge in LiveCode):
the aura, glow, soft shadow and blur that LiveCode stacks show and the Python windows do not yet.

Set up 26 Nov 2026 on the owner's ask. **The shader work waits** until the Python windows have their own
scale (Priority Tube, top bubble: our version of the stack scaleFactor), so the owner can read everything easily.

- `shaders/`   our .fs / .vs files, one effect each, named for what you see (glow.fs, blur.fs ...)
- `reference/` notes and examples kept for reference (licence named on each)
- `PLAN.md`    the steps

Licence: shader files MIT (they are not xTalk; see `LICENSE`, Copyright (c) 2026 xAction); any xTalk library here GPL-3.0, as our other LIBs.
