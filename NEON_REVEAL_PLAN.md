# Neon glow revealed on level change (tube f1-06): the plan

His ask (2 Dec night): reveal the Vibecode glow procedurally, like the loading screen's level reveal, with standard
video gradient wipes in a shader that turn the glow on over time and space. His question "would that be cheating?":
no. A luma wipe is a classic transition; it is honest as long as the GIF pages say "xt3d + shader" for that version.
Plan written 3 Dec; his answers 9 Dec; BUILT 9 Dec (see "What was built" at the end). Then f1-07 (neon pass on every game + record again) uses it.

## What is there today
- **Glow in the LiveCode engine (XT, the Game Player):** `sView["glow"]` (presets Vectrex, 1983) puts LiveCode's
  outerGlow on every 3D graphic (size 3-4, opacity 160-200, gaussian). It costs speed; styled once a graphic.
- **Glow in xRay (the xt3d bench and players):** none of its own. The frame is drawn into a big render texture
  (`sBig`, supersampled), then shrunk into `sTarget` with one `xt3d_DrawTexturePro`, then copied into image "view"
  (xt3d_testBench_lib_mcp, the game frame path ~ lines 783-834 and 1871-1934).
- **The level reveal (LIB_LOADING_SCREEN):** `Loading.Reveal pMS` works out every frame how far the reveal has got
  (0 to 1, quick first and slow at the end) and calls `Scene.SetReveal`: the lines grow outward from the player.
  Styles: grow, dash, fade, none.
- **Shaders in xTalk:** `xt3d_LoadShader`, `xt3d_BeginShaderMode`, `xt3d_SetShaderValue...` work (the raylib
  examples `shaders_lights_bloom`, `shaders_simple_mask`, `shaders_postprocessing` run in xTalk and in Python).
  LIB_SHADERS has `blur.fs` and `glow.fs` (made for the Python window's LiveCode effects).

## The idea
One extra pass where xRay already shrinks the picture: instead of copying `sBig` straight into `sTarget`, draw it
through a **neon shader**:

    picture  = the frame as drawn now
    glow     = the bright lines blurred (two blur passes at half size, LIB_SHADERS blur.fs)
    wipe     = a grey value 0..1 for every pixel (the wipe pattern, below)
    shown    = picture + glow * strength * (1 - smoothstep(p - soft, p, wipe)),  p = progress * (1 + soft)
    (the first draft had the smoothstep the wrong way round: 1 where the wipe had NOT been)

`progress` goes 0 -> 1 during the reveal, so the glow sweeps in along the wipe; after the reveal it stays at 1 (the
glow fully on) or goes back to the game's own setting. Each line glows in its own colour (the blur of the picture),
so no per-object work and no slowdown of the xTalk side: it is all on the graphics card.

## The wipes (made in the shader, no picture files needed; his own wipe pictures can come later)
| wipe | what you see | grey value |
|---|---|---|
| radial (default) | the glow rings out from the player, like the reveal's lines | distance from the player's spot on screen |
| clock | a hand sweeps round | the angle around the middle |
| diamonds | a field of diamonds that open | distance in "taxi" steps from a grid of centres |
| noise | sparkles fill in at random | a fixed noise pattern (same every run: GIFs stay the same) |
| bars / linear | a curtain from left (or top) | x (or y) |

The player's spot on screen: the reveal already knows the player's object (`Loading.PlayerKey`); xRay projects it
with the camera (`GetWorldToScreen`).

## How a level change sets it off
- `Loading.Reveal` already has the progress each frame. It gets one more call: `Loading.SetGlow tU`, which calls the
  host's `Neon.Reveal pProgress, pWipe` in a `try` (an engine without it carries on, as `Scene.SetReveal` does).
- `Loading.Style` stays the lines' style; a new optional `Loading.Wipe pName` (radial, clock, diamonds, noise, bars)
  picks the wipe. A game that says nothing gets radial.
- Every game already changes level through `Loading.Go` / `<Prefix>.GoLevel`, so every game gets it at once.

## On each engine
- **xRay (xt3d bench, standalone players): the full effect.** Steps 1-3 below.
- **The Python engine (xtalk_py):** it runs the same bench script, but the frame drawing `xbDrawGame` has a native
  Python twin for speed (xtalk_py xtalk/native/xt3d_testbench_host.py), so the pass goes there too (same xt3d calls,
  same numbers), checked against the xTalk path. Then the GIF Log records the "xt3d + shader" version.
- **The LiveCode engine (XT, Game Player): no shaders.** A simple stand-in: the glow switches on at the end of the
  reveal and its opacity climbs in 4 steps over half a second (re-styling every graphic is slow, so only 4 times).
  Or nothing at all in XT. **His call.**

## Steps (Claude's minutes)
1. `shaders/neon_reveal.fs` (+ a blur at half size) and an example card in the raylib-examples style that shows
   it on a still picture with the five wipes and a slider for progress. 90
2. xRay: the pass in the bench host's shrink step; `Neon.Reveal pProgress, pWipe`, `Neon.Glow pOn, pStrength`;
   the player's screen spot. Same picture as before when off (checked by hash). 60
3. LIB_LOADING_SCREEN: `Loading.SetGlow`, `Loading.Wipe`; tests t-cases for both engines. 30
4. Python: the same pass in the native `xbDrawGame` twin, checked against the xTalk handler; three games recorded
   with `gif_log.py` (a `neon:` setting in the settings file), next to the same games without. 90
5. XT stand-in (only if he wants it). 45
Then f1-07: a neon setting per game and the galleries recorded again.

## Questions for him
1. Which wipes first? (Suggested: radial as the default, then clock, diamonds, noise.)
2. After the reveal: does the glow stay on, or go back to the game's own glow setting?
3. The LiveCode engine (no shaders): the simple stand-in, or nothing?
4. Strength: a soft halo (like the Vectrex preset) or bright neon tubes?

## His answers (9 Dec 2026)
1. Wipes: go with the suggestion: radial as the default, then clock, diamonds, noise (bars/linear as the fifth).
2. After the reveal the glow STAYS ON.
3. LiveCode engine (XT, Game Player): the SIMPLE STAND-IN (glow switches on at the end of the reveal, opacity in 4 steps). Step 5 is in.
4. Strength: SOFT, like the Vectrex preset (a soft halo, not bright neon tubes).
Building now: steps 1-5 on branch neon-reveal (LIB_SHADERS) and same-named branches where code goes.

## What was built (9 Dec 2026, branches `neon-reveal`)
| step | where | what |
|---|---|---|
| 1 | LIB_SHADERS `shaders/neon_bright.fs`, `shaders/neon_reveal.fs`, `examples/neon_reveal_example.livecodescript` | the shaders; a still scene with the 5 wipes, progress bar (drag, Left/Right), Space plays a reveal, G glow on/off |
| 2 | bridge `testbench/xt3d_testBench_lib_mcp.livecodescript` | `xbShrink` (glow off = the very same call as before), `xbNeonLoad/Free`, `Neon.Reveal pProgress, pWipe, pKey`, `Neon.Glow pOn, pStrength`, `Neon.State()`; global `gNeonOff` true pins the old picture. Constants kNeonSigma 2, kNeonStrength 1.6, kNeonSoft 0.15 |
| 3 | LIB_LOADING_SCREEN `lib_loading` | `Loading.Wipe pName`; `Loading.SetGlow` dispatches Neon.Reveal to the game's card (0 at the reveal's start, the reveal's own curve, 1 at Done / Stop / skip) |
| 4 | xtalk_py `native/xt3d_testbench_host.py`; LIB_GIF `gif_log.py` | the Python twin shrinks through the bench's `xbShrink` (one source); `neon: on/off` (default off), rows say "+ xt3d neon shader"; logs NEON_TRY_ON / NEON_TRY_OFF_12_09_2026-0001 (3 games each) |
| 5 | Vibecode3D Engine 1 (+ regenerated `vibe_engine_xt3d`) | XT stand-in: glow off at 0, then opacity 1/4, 2/4, 3/4, 4/4 of the preset's (or 160) with the reveal; stays on. `Neon.Glow false` = the game keeps its own glow |

Tests: OXT-BEYOND/tests/t84_neon_reveal.txt 17 checks x 2 engines; t68 + t69 still 114/114. The radial wipe starts at the
player's spot (Meadow Marsh: just under the middle); no player found or first person: the middle.
Costs: xRay ~1-2 ms a frame in the Python engine (GIF log timings). XT: the stand-in turns LiveCode's outerGlow ON in
every game after a reveal (his answer "stays on") and the glow costs speed there; `Neon.Glow false` in a slow game
keeps its own setting.
Glow off = the old picture, PROVEN: NEON_TRY_OFF_12_09_2026-0001 (new code, neon: off) and NEON_TRY_OLDCODE_12_09_2026-0001
(bridge master + xtalk_py main) give byte-identical GIFs for all 3 games (150 frames each).
In xRay the glow is on by default for everything the bench plays (games, editor cards, HOWTO windows); gif_log: off
unless `neon: on`. The GIF logs show the steady glow; the wipe itself is seen in the example (Space) and at each level change.
Shader files on \\wsl$ are copied to the temp folder before raylib loads them (ISSUES 0054).
Not yet: the real bench in OXT-Beyond with xt3d (only the Python engine so far); tried by the owner; installed copies (V:) need LIB_SHADERS/shaders packed beside the bench or the pass is
quietly off there.

## 9 Dec 2026 (evening): the owner's look, and the glow panel

The owner, after trying it: "The glow is very subtle as are the wipes, which is fine... the convergence of the bottom
points that make the upside pyramid player of DodgeTunnel glows very well, while the thin lines further from that
point are very subtle." His reading is right (measured, the same blur as blur.fs, sigma 2, strength 1.6):

| what | its own brightness at view size | the glow 4 pixels away |
|---|---|---|
| a 1-pixel line (drawn at 2x, shrunk: half its light) | 0.50 | 0.022 |
| a text stroke (4 pixels at 2x) | 1.00 | 0.147 |
| lines meeting (8 pixels at 2x) | 1.00 | 0.62 |

So a thin line glows ~28 times fainter than where lines meet. Blue looks fainter still: pure blue carries ~11% of
the eye's brightness (green 59%). The glow is added after everything is drawn (not before the game's objects).

His ask: a setting in the ... menu with a UI for the glow. Built (branches glow-panel in LIB_SCREENS + LIB_DEV,
neon-reveal in the bridge, Vibecode3D, LIB_SHADERS):
- ... > Options > Glow... (LIB_SCREENS `Screens.OptionsMenu`, both menus) opens a panel in the view's bottom left
  corner: GLOW on/off, AMOUNT 25..400%, SIZE 1..6 (the blur), THIN LINES as drawn / brighter, WIPE game's / one of
  the five; TRY (a reveal now, xRay), DEFAULTS, CLOSE. Kept for every game: LIB_CONFIG section "neon".
- THIN LINES brighter: neon_bright.fs takes the brightest of the 2 x 2 frame pixels under each view pixel instead of
  their mix (a 1-pixel line keeps all its light). Off = exactly as before.
- The user's Off beats a game's own. Game Player (XT, no shaders): GLOW, AMOUNT, SIZE only, through the engine's
  new `Neon.User pOn, pAmount, pSize`; the stand-in no longer forces the glow on after the user's Off. Only applied
  when the user has set it (a game's own look stays otherwise).
- Tests: LIB_SCREENS/tests/t88_glow_panel.txt 25 checks x 2 engines; t83 t84 t85 t87, OXT t84 still pass;
  test_xt3d 383/383; glow off still byte-identical (NEON_TRY_OFF_12_09_2026-0002 = -0001).
