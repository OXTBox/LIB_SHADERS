# LIB_SHADERS

Small graphics-card shaders for glow, blur, shadow and a neon reveal, used by our raylib windows.

<!-- PICTURE SLOT: the neon reveal example halfway through its radial wipe -->

**You need:** Windows and [raylib-xtalk](https://github.com/OXTBox/raylib-xtalk) installed in your xTalk IDE, to run the example. The `.fs` shader files themselves work with any raylib program.

**Start it:**
1. Install raylib-xtalk as its page says, and check `put xt3d_Version()` in the Message Box.
2. File > Open Stack > `examples/neon_reveal_example.livecodescript` (keep it inside this repo so it finds `shaders/`).
3. Keys 1 to 5 pick a wipe, Space plays it, G turns the glow on and off, Esc ends.

**Ask or report:** [Issues](https://github.com/OXTBox/LIB_SHADERS/issues) for bugs, [Discussions](https://github.com/orgs/OXTBox/discussions) for questions.

---

## More about this project

GPU shaders (GLSL) for the Python windows (xtalk_py: raylib) and for xt3d (the raylib bridge in LiveCode):
the aura, glow, soft shadow and blur that LiveCode stacks show and the Python windows do not yet.

Set up 26 Nov 2026 on the owner's ask. **The shader work waits** until the Python windows have their own
scale (Priority Tube, top bubble: our version of the stack scaleFactor), so the owner can read everything easily.

- `shaders/`   our .fs / .vs files, one effect each, named for what you see (glow.fs, blur.fs ...)
- `reference/` notes and examples kept for reference (licence named on each)
- `PLAN.md`    the steps

Licence: shader files MIT (they are not xTalk; see `LICENSE`, Copyright (c) 2026 xAction); any xTalk library here GPL-3.0, as our other LIBs.
