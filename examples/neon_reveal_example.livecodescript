script "neon_reveal_example"
-- ===========================================================================================
-- neon_reveal_example: the neon glow revealed along a wipe (tube f1-06, LIB_SHADERS/NEON_REVEAL_PLAN.md),
-- in the style of our raylib examples. Engine 2 (xt3d): xTalk calls the xt3d bridge, raylib draws in its own window.
--
-- What it shows: a still scene of lines (a floor grid, wire boxes, a ball) and the same passes the xt3d bench
-- uses when a level is revealed: the lit part (neon_bright.fs), blurred across and down (blur.fs), added back
-- where the wipe has passed (neon_reveal.fs). The owner's answers (9 Dec 2026): radial wipe first, then clock,
-- diamonds, noise (bars too); a soft halo like the Vectrex preset; the glow stays on after a reveal.
-- Keys: 1 radial  2 clock  3 diamonds  4 noise  5 bars     Left / Right: progress     Space: play a reveal
-- L: thin lines brighter (9 Dec 2026, the glow panel's THIN LINES): the brightest frame pixel, not the mix
--       G: glow on / off (the plain picture)    drag along the bar at the bottom: progress
--       Esc or the raylib window's close box ends it; closing this small stack ends it too.
--
-- How to run (Windows, LiveCode 9.6.3 / OXT with the xt3d extension):
--   1. Load xt3d once: Tools > Extension Builder > open C:\xt3d\extension\xt3d.lcb > Test.
--   2. Stop any other xt3d view (test bench, another example): only one raylib window at a time.
--   3. File > Open Stack > this file. The example starts by itself.
--      Run it again: type  xtExStart  in the Message Box; stop: xtExStop
-- Also runs in the Python engine, hidden: xtalk_py/tools/run_example_xt.py <this file's path>
--
-- Shaders: ../shaders (MIT). This xTalk file: GPL-3.0, xAction 2026.
-- ===========================================================================================

constant kFrameMS = 16   -- about 60 frames a second; LiveCode's send timer drives the loop

local sRunning

-------------------------------------------------------------------------- the frame loop
-- (the same in every example: start, stop, one frame; the example's own part is below)

on openStack
   set the title of me to "FOR OWNER | neon reveal - 1-5 wipes, Left/Right or drag = progress, Space plays, G glow, L thin lines, Esc ends"
   set the rect of me to 200,32,700,92
   xtExStart
end openStack

on closeStack
   xtExStop
end closeStack

on closeStackRequest
   xtExStop
   set the destroyStack of me to true
   close stack (the mainStack of me)
end closeStackRequest

on xtExStart
   if sRunning is true then exit xtExStart
   if not xtExBridgeReady() then exit xtExStart
   xtExSetup
   put true into sRunning
   xtExFrame
end xtExStart

on xtExStop
   xtExCancelPending
   if sRunning is not true then exit xtExStop
   put false into sRunning
   xtExFree
   xt3d_CloseWindow
end xtExStop

on xtExFrame
   if sRunning is not true then exit xtExFrame
   if xt3d_WindowShouldClose() then
      xtExStop
      exit xtExFrame
   end if
   xtExUpdate
   xt3d_BeginDrawing
   xtExDraw
   xt3d_EndDrawing
   send "xtExFrame" to me in kFrameMS milliseconds
end xtExFrame

-- the xt3d extension is there, and no other raylib window is open
function xtExBridgeReady
   local tErr
   xtExLoadXt3d
   try
      get xt3d_Version()
   catch tErr
      answer "The xt3d extension is not loaded." & return & \
            "Extension Builder > open C:\xt3d\extension\xt3d.lcb > Test, then open this stack again."
      return false
   end try
   if xt3d_IsWindowReady() then
      answer "An xt3d window is already open (the test bench view or another example)." & return & \
            "Stop it first, then type  xtExStart  in the Message Box."
      return false
   end if
   return true
end xtExBridgeReady

-- in a standalone, load xt3d from where build.bat installs it (the IDE's Extension Builder does it otherwise)
command xtExLoadXt3d
   local tErr
   if the environment is "development" then exit xtExLoadXt3d
   if the loadedExtensions contains "org.xtalk.raylibxtalk" or the loadedExtensions contains "org.xtalk.xtbridge" then exit xtExLoadXt3d
   try
      set the revLibraryMapping["xt3d"] to "C:/xt3d/extension/code/x86_64-win32/xt3d.dll"
      load extension from file "C:/xt3d/extension/module.2.lcm" with resource path "C:/xt3d/extension"
   catch tErr
   end try
end xtExLoadXt3d

-- cancel this stack's queued frames, so nothing keeps running after it stops
command xtExCancelPending
   local tLine, tLong
   put the long name of me into tLong
   repeat for each line tLine in the pendingMessages
      if item 4 to -1 of tLine contains tLong then cancel item 1 of tLine
   end repeat
end xtExCancelPending

-------------------------------------------------------------------------- this example

constant kW = 800
constant kH = 450
constant kSample = 2           -- drawn at twice the size and shrunk, as the bench does
constant kSigma = 2.0          -- the bench's kNeonSigma, kNeonStrength, kNeonSoft
constant kStrength = 1.6
constant kSoft = 0.15
constant kWipes = "radial,clock,diamonds,noise,bars"
constant kPlaySeconds = 1.2

local sBig, sBigTex, sTarget, sGlowA, sGlowB, sGlowATex, sGlowBTex, sCamera
local sBright, sBlur, sNeon, sLoc
local sWipe, sProgress, sPlaying, sPlayT, sGlowOn, sLines

on xtExSetup
   local tU
   xt3d_InitWindow kW, kH, "neon reveal (xTalk, LIB_SHADERS)"
   xt3d_SetTargetFPS 60
   put xt3d_LoadRenderTexture(kW * kSample, kH * kSample) into sBig
   put xt3d_RenderTextureGetTexture(sBig) into sBigTex
   xt3d_SetTextureFilter sBigTex, 1
   put xt3d_LoadRenderTexture(kW, kH) into sTarget
   put xt3d_LoadRenderTexture(kW, kH) into sGlowA
   put xt3d_LoadRenderTexture(kW, kH) into sGlowB
   put xt3d_RenderTextureGetTexture(sGlowA) into sGlowATex
   put xt3d_RenderTextureGetTexture(sGlowB) into sGlowBTex
   xt3d_SetTextureFilter sGlowATex, 1
   xt3d_SetTextureFilter sGlowBTex, 1
   put xt3d_LoadShader("", xtExShader("neon_bright.fs")) into sBright
   put xt3d_LoadShader("", xtExShader("blur.fs")) into sBlur
   put xt3d_LoadShader("", xtExShader("neon_reveal.fs")) into sNeon
   put xt3d_GetShaderLocation(sBright, "background") into sLoc["background"]
   put xt3d_GetShaderLocation(sBright, "lines") into sLoc["lines"]
   put xt3d_GetShaderLocation(sBright, "bigTexel") into sLoc["bigTexel"]
   repeat for each item tU in "texel,dir,sigma"
      put xt3d_GetShaderLocation(sBlur, tU) into sLoc[tU]
   end repeat
   repeat for each item tU in "glow,size,spot,progress,soft,strength,wipe"
      put xt3d_GetShaderLocation(sNeon, tU) into sLoc[tU]
   end repeat
   put xt3d_CameraCreate(0,4,10, 0,1,0, 0,1,0, 45, 0) into sCamera
   put 0 into sWipe
   put 0.5 into sProgress
   put false into sPlaying
   put true into sGlowOn
   put false into sLines
   xtExScene      -- the still picture, drawn once
end xtExSetup

-- the still scene into sBig: a floor grid and some wire shapes on a dark blue background
command xtExScene
   local i
   xt3d_BeginTextureMode sBig
   xt3d_ClearBackground 4,6,20,255
   xt3d_BeginMode3D sCamera
   xt3d_DrawGrid 20, 1
   repeat with i = -2 to 2
      xt3d_DrawCubeWires i * 2.4, 0.6, -1 - abs(i), 1.2, 1.2, 1.2, 0, 228, 255, 255
   end repeat
   xt3d_DrawCubeWires -4, 1.5, 2, 1, 3, 1, 255, 0, 200, 255
   xt3d_DrawCubeWires 4, 1.5, 2, 1, 3, 1, 255, 0, 200, 255
   xt3d_DrawSphereWires 0, 1.2, 2.5, 0.8, 8, 12, 255, 220, 0, 255
   xt3d_EndMode3D
   xt3d_EndTextureMode
end xtExScene

on xtExUpdate
   local tK, tX
   repeat with tK = 1 to 5
      if xt3d_IsKeyPressed(48 + tK) then put tK - 1 into sWipe     -- keys 1..5
   end repeat
   if xt3d_IsKeyPressed(71) then put not sGlowOn into sGlowOn       -- G
   if xt3d_IsKeyPressed(76) then put not sLines into sLines         -- L: thin lines brighter (the glow panel's THIN LINES)
   if xt3d_IsKeyPressed(32) then                                    -- Space: a reveal from 0
      put true into sPlaying
      put 0 into sPlayT
   end if
   if xt3d_IsKeyDown(262) then put min(1, sProgress + 0.01) into sProgress   -- Right
   if xt3d_IsKeyDown(263) then put max(0, sProgress - 0.01) into sProgress   -- Left
   if xt3d_IsMouseButtonDown(0) and xt3d_GetMouseY() > kH - 40 then
      put xt3d_GetMouseX() into tX
      put max(0, min(1, (tX - 20) / (kW - 40))) into sProgress
      put false into sPlaying
   end if
   if sPlaying then
      add xt3d_GetFrameTime() to sPlayT
      put min(1, sPlayT / kPlaySeconds) into tX
      put 1 - (1 - tX) ^ 3 into sProgress    -- quick first, slow at the end (as the level reveal)
      if tX >= 1 then put false into sPlaying
   end if
   xtExNeon
end xtExUpdate

-- the passes, as the bench's xbShrink
command xtExNeon
   xt3d_BeginTextureMode sGlowA
   xt3d_BeginShaderMode sBright
   xt3d_SetShaderValueFloats sBright, sLoc["background"], 3, 4/255, 6/255, 20/255, 0
   if sLines then
      xt3d_SetShaderValueFloats sBright, sLoc["lines"], 1, 1, 0, 0, 0
   else
      xt3d_SetShaderValueFloats sBright, sLoc["lines"], 1, 0, 0, 0, 0
   end if
   xt3d_SetShaderValueFloats sBright, sLoc["bigTexel"], 2, 1 / (kW * kSample), 1 / (kH * kSample), 0, 0
   xt3d_DrawTexturePro sBigTex, 0,0,kW * kSample,-(kH * kSample), 0,0,kW,kH, 0,0, 0, 255,255,255,255
   xt3d_EndShaderMode
   xt3d_EndTextureMode
   xt3d_BeginTextureMode sGlowB
   xt3d_BeginShaderMode sBlur
   xt3d_SetShaderValueFloats sBlur, sLoc["texel"], 2, 1 / kW, 1 / kH, 0, 0
   xt3d_SetShaderValueFloats sBlur, sLoc["dir"], 2, 1, 0, 0, 0
   xt3d_SetShaderValueFloats sBlur, sLoc["sigma"], 1, kSigma, 0, 0, 0
   xt3d_DrawTexturePro sGlowATex, 0,0,kW,-kH, 0,0,kW,kH, 0,0, 0, 255,255,255,255
   xt3d_EndShaderMode
   xt3d_EndTextureMode
   xt3d_BeginTextureMode sGlowA
   xt3d_BeginShaderMode sBlur
   xt3d_SetShaderValueFloats sBlur, sLoc["dir"], 2, 0, 1, 0, 0
   xt3d_DrawTexturePro sGlowBTex, 0,0,kW,-kH, 0,0,kW,kH, 0,0, 0, 255,255,255,255
   xt3d_EndShaderMode
   xt3d_EndTextureMode
   xt3d_BeginTextureMode sTarget
   if sGlowOn then
      xt3d_BeginShaderMode sNeon
      xt3d_SetShaderValueTexture sNeon, sLoc["glow"], sGlowATex
      xt3d_SetShaderValueFloats sNeon, sLoc["size"], 2, kW, kH, 0, 0
      xt3d_SetShaderValueFloats sNeon, sLoc["spot"], 2, 0.5, 0.62, 0, 0     -- the ball: where a player would be
      xt3d_SetShaderValueFloats sNeon, sLoc["progress"], 1, sProgress, 0, 0, 0
      xt3d_SetShaderValueFloats sNeon, sLoc["soft"], 1, kSoft, 0, 0, 0
      xt3d_SetShaderValueFloats sNeon, sLoc["strength"], 1, kStrength, 0, 0, 0
      xt3d_SetShaderValueInt sNeon, sLoc["wipe"], sWipe
   end if
   xt3d_DrawTexturePro sBigTex, 0,0,kW * kSample,-(kH * kSample), 0,0,kW,kH, 0,0, 0, 255,255,255,255
   if sGlowOn then xt3d_EndShaderMode
   xt3d_EndTextureMode
end xtExNeon

on xtExDraw
   local tX
   xt3d_ClearBackground 0,0,0,255
   xt3d_DrawTextureRec xt3d_RenderTextureGetTexture(sTarget), 0, 0, kW, -kH, 0, 0, 255,255,255,255
   -- the progress bar
   put 20 + round(sProgress * (kW - 40)) into tX
   xt3d_DrawRectangleLines 20, kH - 28, kW - 40, 12, 120,120,140,255
   xt3d_DrawRectangle 20, kH - 28, tX - 20, 12, 0,228,255,180
   xt3d_DrawText "wipe " & item (sWipe + 1) of kWipes & "   progress " & format("%.2f", sProgress) & \
         "   glow " & xtExOnOff(sGlowOn) & "   thin lines " & xtExOnOff(sLines), 20, 12, 20, 230,230,230,255
   xt3d_DrawText "1-5 wipe   Left/Right or drag the bar: progress   Space: play   G: glow   L: thin lines", 20, 36, 16, 150,150,170,255
end xtExDraw

function xtExOnOff pBool
   if pBool then return "on"
   return "off"
end xtExOnOff

on xtExFree
   if sNeon > 0 then
      xt3d_UnloadShader sBright
      xt3d_UnloadShader sBlur
      xt3d_UnloadShader sNeon
   end if
   if sBig > 0 then
      xt3d_UnloadRenderTexture sBig
      xt3d_UnloadRenderTexture sTarget
      xt3d_UnloadRenderTexture sGlowA
      xt3d_UnloadRenderTexture sGlowB
   end if
   if sCamera is not empty then xt3d_CameraFree sCamera
   put 0 into sNeon
   put 0 into sBig
   put empty into sCamera
end xtExFree

-------------------------------------------------------------------------- its files

-- a shader of LIB_SHADERS (../shaders beside this folder). On Windows, when the file sits on \\wsl$\...
-- (or any \\server path), it is copied into LiveCode's temporary folder first: the raylib DLL may not read it there.
function xtExShader pName
   local tPath, tLocal
   put the effective filename of me into tPath
   set the itemDelimiter to "/"
   put item 1 to -3 of tPath & "/shaders/" & pName into tPath
   if the platform is not "Win32" or not (tPath begins with "//") then return tPath
   put specialFolderPath("temporary") & "/lib_shaders/" & pName into tLocal
   if there is not a folder (specialFolderPath("temporary") & "/lib_shaders") then create folder (specialFolderPath("temporary") & "/lib_shaders")
   put url ("binfile:" & tPath) into url ("binfile:" & tLocal)
   return tLocal
end xtExShader
