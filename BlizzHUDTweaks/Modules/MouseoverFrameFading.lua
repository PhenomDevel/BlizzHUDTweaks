local _, BlizzHUDTweaks = ...
local addon = LibStub("AceAddon-3.0"):GetAddon("BlizzHUDTweaks")
local MouseoverFrameFading = addon:GetModule("MouseoverFrameFading")
local EventHandler = addon:GetModule("EventHandler")

local function vehicleAlphaValue(globalOptions, frameOptions)
  if frameOptions.UseGlobalOptions then
    if globalOptions.FadeVehicle then
      return globalOptions.VehicleAlpha
    end
  elseif frameOptions.FadeVehicle then
    return frameOptions.VehicleAlpha
  end
end

local function inCombatAlphaValue(globalOptions, frameOptions)
  if frameOptions.UseGlobalOptions then
    if globalOptions.FadeInCombat then
      return globalOptions.InCombatAlpha
    end
  elseif frameOptions.FadeInCombat then
    return frameOptions.InCombatAlpha
  end
end

local function treatTargetAsCombatAlphaValue(globalOptions, frameOptions)
  return inCombatAlphaValue(globalOptions, frameOptions)
end

local function outOfCombatAlphaValue(globalOptions, frameOptions)
  if frameOptions.UseGlobalOptions then
    if globalOptions.FadeOutOfCombat then
      return globalOptions.OutOfCombatAlpha
    end
  elseif frameOptions.FadeOutOfCombat then
    return frameOptions.OutOfCombatAlpha
  end
end

local function instancedAreaAlphaValue(globalOptions, frameOptions)
  local alpha

  if frameOptions.UseGlobalOptions then
    if globalOptions.FadeInInstancedArea then
      alpha = globalOptions.InstancedAreaAlpha
    end
  elseif frameOptions.FadeInInstancedArea then
    alpha = frameOptions.InstancedAreaAlpha
  end

  return alpha
end

local function restedAreaAlphaValue(globalOptions, frameOptions)
  local alpha

  if BlizzHUDTweaks.isResting then
    if frameOptions.UseGlobalOptions then
      if globalOptions.FadeInRestedArea then
        alpha = globalOptions.RestedAreaAlpha
      end
    elseif frameOptions.FadeInRestedArea then
      alpha = frameOptions.RestedAreaAlpha
    end
  end

  return alpha
end

local function neighborhoodAlphaValue(globalOptions, frameOptions)
  local alpha

  if BlizzHUDTweaks.inNeighborhood then
    if frameOptions.UseGlobalOptions then
      if globalOptions.FadeInNeighborhood then
        alpha = globalOptions.NeighborhoodAlpha
      end
    elseif frameOptions.FadeInNeighborhood then
      alpha = frameOptions.NeighborhoodAlpha
    end
  end

  return alpha
end

local function mountedFadeActive(globalOptions, frameOptions)
  if frameOptions.UseGlobalOptions then
    return globalOptions.FadeWhileMounted
  end
  return frameOptions.FadeWhileMounted
end

local function mountedAlphaValue(globalOptions, frameOptions)
  if frameOptions.UseGlobalOptions then
    return globalOptions.MountedAlpha
  end
  return frameOptions.MountedAlpha
end

-- On a mount or on a flight path; druid travel form only when the option
-- for it is on.
local function isMountedOrOnTaxi(globalOptions, frameOptions)
  if IsMounted() or UnitOnTaxi("player") then
    return true
  end
  local options = frameOptions.UseGlobalOptions and globalOptions or frameOptions
  return options.MountedIncludeTravelForm and addon:IsInTravelForm()
end

local function recoveringAlphaValue(globalOptions, frameOptions)
  if frameOptions.UseGlobalOptions then
    return globalOptions.RecoveringAlpha
  end
  return frameOptions.RecoveringAlpha
end

local function recoveringFadeActive(globalOptions, frameOptions)
  if frameOptions.UseGlobalOptions then
    return globalOptions.FadeWhileRecovering
  end
  return frameOptions.FadeWhileRecovering
end

-------------------------------------------------------------------------------
-- Recovering: the player's health or power is not full
--
-- Health and power are secret values, addon code can't compare them with
-- their maximum. But they only change while they are not full: out of combat
-- health and power regenerate (or rage decays) until they are full, then
-- their events stop. So "changed within the last RECOVERING_HOLD seconds"
-- stands for "not full yet". A regeneration tick has to come more often than
-- that, which it does.
local RECOVERING_HOLD = 3
local lastPlayerValueChange = 0
local recovering = false
local recoveringTimerPending = false

local function checkRecovering()
  recoveringTimerPending = false
  local remaining = lastPlayerValueChange + RECOVERING_HOLD - GetTime()
  if remaining > 0 then
    recoveringTimerPending = true
    C_Timer.After(remaining + 0.05, checkRecovering)
  elseif recovering then
    recovering = false
    MouseoverFrameFading:RefreshFrameAlphas()
  end
end

local recoveringEvents = CreateFrame("Frame")
recoveringEvents:RegisterUnitEvent("UNIT_HEALTH", "player")
recoveringEvents:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")
recoveringEvents:SetScript(
  "OnEvent",
  function()
    lastPlayerValueChange = GetTime()
    if not recoveringTimerPending then
      recoveringTimerPending = true
      C_Timer.After(RECOVERING_HOLD + 0.05, checkRecovering)
    end
    if not recovering then
      recovering = true
      if addon.db and addon:IsEnabled() and MouseoverFrameFading:IsEnabled() then
        MouseoverFrameFading:RefreshFrameAlphas()
      end
    end
  end
)

local function vehicleFadeActive(globalOptions, frameOptions)
  if frameOptions.UseGlobalOptions then
    return globalOptions.FadeVehicle
  else
    return frameOptions.FadeVehicle
  end
end

local function inCombatFadeActive(globalOptions, frameOptions)
  if frameOptions.UseGlobalOptions then
    return globalOptions.FadeInCombat
  else
    return frameOptions.FadeInCombat
  end
end

local function treatTargetTypeMatches(options)
  if options.TreatTargetLikeInCombatTargetType == "friendly" then
    if UnitExists("target") and not UnitCanAttack("player", "target") then
      return true
    end
  elseif options.TreatTargetLikeInCombatTargetType == "hostile" then
    if UnitExists("target") and UnitCanAttack("player", "target") then
      return true
    end
  else
    return true
  end
end

local function treatTargetFadeActive(globalOptions, frameOptions)
  if frameOptions.UseGlobalOptions then
    return globalOptions.TreatTargetLikeInCombat and treatTargetTypeMatches(globalOptions)
  else
    return frameOptions.TreatTargetLikeInCombat and treatTargetTypeMatches(frameOptions)
  end
end

local function instancedAreaFadeActive(globalOptions, frameOptions)
  if frameOptions.UseGlobalOptions then
    return globalOptions.FadeInInstancedArea
  else
    return frameOptions.FadeInInstancedArea
  end
end

local function restedAreaFadeActive(globalOptions, frameOptions)
  if frameOptions.UseGlobalOptions then
    return globalOptions.FadeInRestedArea
  else
    return frameOptions.FadeInRestedArea
  end
end

local function neighborhoodFadeActive(globalOptions, frameOptions)
  if frameOptions.UseGlobalOptions then
    return globalOptions.FadeInNeighborhood
  else
    return frameOptions.FadeInNeighborhood
  end
end

-- Returns the alpha and the key of the condition that set it (nil when no
-- condition applies and the frame is shown at full alpha).
local function determineTargetAlpha(globalOptions, frameOptions)
  local inCombat = BlizzHUDTweaks.inCombat
  local isResting = BlizzHUDTweaks.isResting
  local inNeighborhood = BlizzHUDTweaks.inNeighborhood
  local hasTarget = BlizzHUDTweaks.hasTarget
  local hasBonusActionBar = addon:IsMounted() and HasBonusActionBar()

  local alpha, condition

  if hasBonusActionBar and vehicleFadeActive(globalOptions, frameOptions) then
    alpha, condition = vehicleAlphaValue(globalOptions, frameOptions), "FadeVehicle"
  elseif inCombat and inCombatFadeActive(globalOptions, frameOptions) then
    alpha, condition = inCombatAlphaValue(globalOptions, frameOptions), "FadeInCombat"
  elseif hasTarget and inCombatFadeActive(globalOptions, frameOptions) and treatTargetFadeActive(globalOptions, frameOptions) then
    alpha, condition = treatTargetAsCombatAlphaValue(globalOptions, frameOptions), "TreatTargetLikeInCombat"
  elseif not inCombat and mountedFadeActive(globalOptions, frameOptions) and isMountedOrOnTaxi(globalOptions, frameOptions) then
    alpha, condition = mountedAlphaValue(globalOptions, frameOptions), "FadeWhileMounted"
  elseif recovering and recoveringFadeActive(globalOptions, frameOptions) then
    alpha, condition = recoveringAlphaValue(globalOptions, frameOptions), "FadeWhileRecovering"
  elseif inNeighborhood and neighborhoodFadeActive(globalOptions, frameOptions) then
    alpha, condition = neighborhoodAlphaValue(globalOptions, frameOptions), "FadeInNeighborhood"
  elseif not inCombat and select(2, EventHandler:GetInstanceInfo()) ~= "none" and instancedAreaFadeActive(globalOptions, frameOptions) then
    alpha, condition = instancedAreaAlphaValue(globalOptions, frameOptions), "FadeInInstancedArea"
  elseif isResting and restedAreaFadeActive(globalOptions, frameOptions) then
    alpha, condition = restedAreaAlphaValue(globalOptions, frameOptions), "FadeInRestedArea"
  elseif not inCombat then
    alpha = outOfCombatAlphaValue(globalOptions, frameOptions)
    if alpha then
      condition = "FadeOutOfCombat"
    end
  end

  if not alpha then
    -- Always fallback to 1 if nothing else did match
    alpha, condition = 1, nil
  end

  return alpha, condition
end

-- For the options: the condition that currently sets the alpha of a frame
-- (or of the global settings) and that alpha, ignoring mouseover.
function MouseoverFrameFading:GetActiveCondition(frameName)
  local profile = addon:GetProfileDB()
  local globalOptions = profile["*Global*"]
  local frameOptions = profile[frameName]
  if not globalOptions or not frameOptions then
    return nil, 1
  end
  local alpha, condition = determineTargetAlpha(globalOptions, frameOptions)
  return condition, alpha
end

local function determineFadeDelay(globalOptions, frameOptions)
  local delay

  if frameOptions.UseGlobalOptions then
    delay = globalOptions.OutOfCombatFadeDelay
  else
    delay = frameOptions.OutOfCombatFadeDelay
  end

  return delay or 0
end

-- Seconds a frame stays at its mouseover alpha after the mouse has left it.
local function determineMouseoverFadeDelay(globalOptions, frameOptions)
  local delay

  if frameOptions.UseGlobalOptions then
    delay = globalOptions.MouseOverFadeDelay
  else
    delay = frameOptions.MouseOverFadeDelay
  end

  return delay or 0
end

-- Alpha a frame fades to while the mouse is over it (default 100%).
local function determineMouseoverAlpha(globalOptions, frameOptions)
  local alpha

  if frameOptions.UseGlobalOptions then
    alpha = globalOptions.MouseOverAlpha
  else
    alpha = frameOptions.MouseOverAlpha
  end

  return alpha or 1
end

-- mainFrame -> GetTime() until which the frame stays at its mouseover alpha after the
-- mouse left it. Other refreshes (target change, zone, ...) keep this delay.
local mouseoverHoldUntil = {}

local function remainingMouseoverHold(frame)
  local holdUntil = mouseoverHoldUntil[frame]
  if holdUntil then
    local remaining = holdUntil - GetTime()
    if remaining > 0 then
      return remaining
    end
    mouseoverHoldUntil[frame] = nil
  end
  return 0
end

-- Returns nil if the alpha is a secret value (Midnight restrictions), in
-- which case the frame is left alone.
local function getNormalizedFrameAlpha(frame)
  local a = frame:GetAlpha()
  if issecretvalue and issecretvalue(a) then
    return nil
  end
  return math.floor(a * 100 + 0.5) / 100
end

-- Alpha does not reach the blips the minimap draws itself (gather nodes,
-- nearby quest givers and turn-ins), so they stay visible when the minimap
-- cluster is faded to 0. While the cluster sits at 0, hide the Minimap
-- itself and show it again as soon as the alpha leaves 0. The cluster stays
-- shown, so mouseover still works on it. Hide/Show is skipped in combat if
-- the Minimap is protected there; PLAYER_REGEN_ENABLED syncs it again.
-- With "Keep pins visible" the Minimap stays shown, so the pins it draws
-- itself stay visible at 0 (pins of other addons fade with the Minimap).
local minimapHiddenByAddon = false

local function keepMinimapPinsVisible()
  local profile = addon:GetProfileDB()
  local options = profile and profile["MinimapCluster"]
  return type(options) == "table" and options.KeepPinsVisible and true or false
end

function MouseoverFrameFading:SyncMinimapVisibility(frame)
  if not Minimap or not MinimapCluster or (frame and frame ~= MinimapCluster) then
    return
  end
  local alpha = getNormalizedFrameAlpha(MinimapCluster)
  if alpha == nil then
    return
  end
  local shouldHide = alpha <= 0 and not keepMinimapPinsVisible()
  if shouldHide == minimapHiddenByAddon then
    return
  end
  if InCombatLockdown() and Minimap:IsProtected() then
    return
  end
  if shouldHide then
    if Minimap:IsShown() then
      Minimap:Hide()
      minimapHiddenByAddon = true
    end
  else
    minimapHiddenByAddon = false
    Minimap:Show()
  end
end

function MouseoverFrameFading:InstallMinimapHook()
  if Minimap then
    -- Something else showed the Minimap again (e.g. Edit Mode): leave it.
    Minimap:HookScript("OnShow", function()
      minimapHiddenByAddon = false
    end)
  end
end

local MOUSEOVER_CACHE_TTL = 0.05
local mouseoverCache = {}

local function fadeSubFrames(subFrames, currentAlpha, targetAlpha, fadeDuration, delay)
  if subFrames then
    for _, frame in ipairs(subFrames) do
      MouseoverFrameFading:Fade(frame, currentAlpha, targetAlpha, fadeDuration, delay)
    end
  end
end

-- Profile keys of the frame links, built once per frame name instead of on
-- every update tick.
local linkedFramesKeys = setmetatable({}, {
  __index = function(t, frameName)
    local key = frameName .. "LinkedFrames"
    t[frameName] = key
    return key
  end
})

local function isMappingMouseover(frameMappingOptions)
  return frameMappingOptions.mainFrame:IsMouseOver()
    or (frameMappingOptions.isMouseover and frameMappingOptions.isMouseover(frameMappingOptions))
end

-- Cache entries are reused, so the update ticker does not create garbage.
local function setMouseoverCache(frameName, value, now)
  local entry = mouseoverCache[frameName]
  if entry then
    entry.value, entry.ts = value, now
  else
    mouseoverCache[frameName] = { value = value, ts = now }
  end
  return value
end

local function determineMouseOver(profile, frameName, frameOptions)
  local now = GetTime()
  local entry = mouseoverCache[frameName]
  if entry and now - entry.ts < MOUSEOVER_CACHE_TTL then
    return entry.value
  end

  local mapping = addon:GetFrameMapping()
  local linkedFrames = profile[linkedFramesKeys[frameName]]
  local mainFrame = frameOptions.mainFrame
  local fallback = mainFrame.__BlizzHUDTweaksForceMouseover or isMappingMouseover(frameOptions)

  if fallback then
    return setMouseoverCache(frameName, true, now)
  end

  local hasMouseover = false

  if SpellFlyout and SpellFlyout:IsShown() and SpellFlyout:IsMouseOver() then
    local button = SpellFlyout:GetParent()
    if button and button.bar then
      local spellFlyoutButtonBarName = button.bar:GetName()
      local mainFrameName = mainFrame:GetName()

      if spellFlyoutButtonBarName == mainFrameName then
        hasMouseover = true
      else
        if linkedFrames then
          for linkedFrameName, _ in pairs(linkedFrames) do
            local frameProfile = profile[linkedFrameName]
            if frameProfile and frameProfile.Enabled then
              local linkedFrame = mapping[linkedFrameName]
              if linkedFrame and linkedFrame.mainFrame then
                if spellFlyoutButtonBarName == linkedFrame.mainFrame:GetName() then
                  hasMouseover = true
                  break
                end
              end
            end
          end
        end
      end
    end
  end

  if not hasMouseover and linkedFrames then
    for linkedFrameName, _ in pairs(linkedFrames) do
      local frameProfile = profile[linkedFrameName]
      if frameProfile and frameProfile.Enabled then
        local linkedFrame = mapping[linkedFrameName]
        if linkedFrame and linkedFrame.mainFrame and isMappingMouseover(linkedFrame) then
          hasMouseover = true
          break
        end
      end
    end
  end

  return setMouseoverCache(frameName, hasMouseover, now)
end

local function SpellFlyoutOnLeave()
  local parent = SpellFlyout:GetParent():GetParent()
  parent.__BlizzHUDTweaksForceMouseover = false
end

local function SpellFlyoutOnEnter()
  local parent = SpellFlyout:GetParent():GetParent()
  parent.__BlizzHUDTweaksForceMouseover = true
end

local function SpellFlyoutOnShow()
  local parent = SpellFlyout:GetParent():GetParent()

  if not parent.__BlizzHUDTweaksHooked then
    SpellFlyout:HookScript("OnEnter", SpellFlyoutOnEnter)
    SpellFlyout:HookScript("OnLeave", SpellFlyoutOnLeave)
    parent.__BlizzHUDTweaksHooked = true
  end

  for i = 1, 12 do
    local button = _G["SpellFlyoutButton" .. i]
    if not button then
      break
    end

    if not button.__BlizzHUDTweaksHooked then
      button:HookScript("OnEnter", SpellFlyoutOnEnter)
      button:HookScript("OnLeave", SpellFlyoutOnLeave)
      button.__BlizzHUDTweaksHooked = true
    end
  end
end


local activeFades = {}

-- Blizzard's UIFrameFade unconditionally calls frame:Show(), which is now a
-- protected call on frames like MainActionBar. We only ever fade frames that
-- are already shown, so a self-contained fade avoids the taint entirely.
--
-- All fades run on one OnUpdate driver that is only shown while something
-- fades. It uses the real elapsed time (a fade takes as long as set at any
-- frame rate), and a pending fade delay is cancelled together with the fade.
-- Entries are reused per frame: fades[frame] = { from, to, startTime, duration, onFinished, running }
local fades = {}
local runningFades = 0
local fadeDriver = CreateFrame("Frame")
fadeDriver:Hide()

local finishedFades = {}

local function stopFade(frame)
  local fade = fades[frame]
  if fade and fade.running then
    fade.running = false
    fade.onFinished = nil
    runningFades = runningFades - 1
    if runningFades == 0 then
      fadeDriver:Hide()
    end
  end
end

fadeDriver:SetScript("OnUpdate", function()
  local now = GetTime()
  for frame, fade in pairs(fades) do
    if fade.running and now >= fade.startTime then
      if not fade.started then
        fade.started = true
        frame:SetAlpha(fade.from)
      end
      local progress = math.min((now - fade.startTime) / fade.duration, 1)
      frame:SetAlpha(fade.from + (fade.to - fade.from) * progress)
      if frame == MinimapCluster then
        MouseoverFrameFading:SyncMinimapVisibility(frame)
      end
      if progress >= 1 then
        finishedFades[#finishedFades + 1] = frame
      end
    end
  end

  -- Finish after the loop, the callbacks may start new fades.
  for i = #finishedFades, 1, -1 do
    local frame = finishedFades[i]
    finishedFades[i] = nil
    local onFinished = fades[frame].onFinished
    stopFade(frame)
    if onFinished then
      onFinished()
    end
  end
end)

function MouseoverFrameFading:ClearActiveFade(frame)
  activeFades[frame] = nil
  stopFade(frame)
end

function MouseoverFrameFading:TrackActiveFade(frame)
  activeFades[frame] = true
end

local function StartFade(frame, startAlpha, endAlpha, duration, finishedFunc, delay)
  stopFade(frame)

  if (not delay or delay <= 0) and (not duration or duration <= 0 or startAlpha == endAlpha) then
    frame:SetAlpha(endAlpha)
    MouseoverFrameFading:SyncMinimapVisibility(frame)
    if finishedFunc then
      finishedFunc()
    end
    return
  end

  local fade = fades[frame]
  if not fade then
    fade = {}
    fades[frame] = fade
  end
  fade.from, fade.to = startAlpha, endAlpha
  fade.startTime = GetTime() + (delay or 0)
  fade.duration = (duration and duration > 0) and duration or 0.001
  fade.onFinished = finishedFunc
  fade.started = false
  fade.running = true
  runningFades = runningFades + 1
  fadeDriver:Show()
end

function MouseoverFrameFading:DetermineFadeDuration(globalOptions, frameOptions)
  local fadeDuration = 0.25

  if frameOptions.UseGlobalOptions then
    if globalOptions.FadeDuration then
      fadeDuration = globalOptions.FadeDuration
    end
  else
    if frameOptions.FadeDuration then
      fadeDuration = frameOptions.FadeDuration
    end
  end

  return fadeDuration
end

-- Indoors (WMO map), the game stops drawing the minimap's map texture when
-- the alpha of the minimap or its cluster changes; only the border and the
-- blips stay until the map is redrawn, which zooming does. So after every
-- fade of the minimap, zoom one step and straight back (net zoom unchanged).
-- Outdoors the map is unaffected, so nothing happens there.
function MouseoverFrameFading:RedrawIndoorMinimap(frame)
  if not Minimap or (frame ~= MinimapCluster and frame ~= Minimap) then
    return
  end
  if not (IsIndoors and IsIndoors()) then
    return
  end
  local zoom = Minimap:GetZoom()
  local levels = Minimap:GetZoomLevels()
  if not zoom or not levels or levels < 2 then
    return
  end
  Minimap:SetZoom(zoom < levels - 1 and zoom + 1 or zoom - 1)
  Minimap:SetZoom(zoom)
end

function MouseoverFrameFading:Fade(frame, currentAlpha, targetAlpha, duration, delay, forced)
  if currentAlpha and targetAlpha and frame:IsShown() then
    if not frame.__BlizzHUDTweaksForceFaded then
      local fade = fades[frame]
      if fade and fade.running and fade.to == targetAlpha then
        -- Already fading (or waiting for its delay) towards this alpha: keep
        -- it, so another refresh (e.g. entering stealth) neither drops the
        -- pending fade delay nor restarts the fade.
        return
      end

      if (currentAlpha == targetAlpha) and not forced then
        -- The frame is at the new target alpha already, but a fade towards
        -- another alpha is still running or waiting for its delay. Cancel it,
        -- otherwise e.g. a fight that starts during the fade delay after the
        -- last fight leaves the frames fading out in combat.
        if activeFades[frame] then
          MouseoverFrameFading:ClearActiveFade(frame)
        end
      else
        -- Cancel any existing fade for this frame and start the new one
        if activeFades[frame] then
          MouseoverFrameFading:ClearActiveFade(frame)
        end
        MouseoverFrameFading:TrackActiveFade(frame)
        StartFade(frame, currentAlpha, targetAlpha, duration, function()
          MouseoverFrameFading:ClearActiveFade(frame)
          MouseoverFrameFading:RedrawIndoorMinimap(frame)
        end, delay)
      end
    end
  end
end

-- Whether the mouse over a frame shows it right now: the mouseover fade is on
-- and, in combat, allowed there.
local function mouseoverApplies(globalOptions, frameOptions)
  local options = frameOptions.UseGlobalOptions and globalOptions or frameOptions
  if BlizzHUDTweaks.inCombat and not options.MouseOverInCombat then
    return false
  end
  return options.MouseOverFadeEnabled and true or false
end

local mouseoverFrames = {}

function MouseoverFrameFading:RefreshMouseoverFrameAlphas()
  if addon:IsEnabled() and MouseoverFrameFading:IsEnabled() then
    local profile = addon:GetProfileDB()
    local globalOptions = profile["*Global*"]

    local mapping = addon:GetFrameMapping()

    -- Prune cache entries for frames no longer present
    for k, _ in pairs(mouseoverCache) do
      if not mapping[k] then
        mouseoverCache[k] = nil
      end
    end

    for frameName, frameMappingOptions in pairs(mapping) do
      local frameOptions = profile[frameName]
      if frameOptions then
        if frameOptions.Enabled and frameMappingOptions.mainFrame then
          local applies = mouseoverApplies(globalOptions, frameOptions)
          local isMouseover = applies and determineMouseOver(profile, frameName, frameMappingOptions)
          local currentAlpha = getNormalizedFrameAlpha(frameMappingOptions.mainFrame)
          local fadeDuration = MouseoverFrameFading:DetermineFadeDuration(globalOptions, frameOptions)

          if isMouseover and not mouseoverFrames[frameMappingOptions.mainFrame] then
            local mouseoverAlpha = determineMouseoverAlpha(globalOptions, frameOptions)
            mouseoverHoldUntil[frameMappingOptions.mainFrame] = nil
            self:Fade(frameMappingOptions.mainFrame, currentAlpha, mouseoverAlpha, fadeDuration)
            fadeSubFrames(frameMappingOptions.subFrames, currentAlpha, mouseoverAlpha, fadeDuration)
          elseif not isMouseover and mouseoverFrames[frameMappingOptions.mainFrame] then
            local targetAlpha = determineTargetAlpha(globalOptions, frameOptions)
            -- No delay if the mouse is still there but does not count anymore.
            local delay = applies and determineMouseoverFadeDelay(globalOptions, frameOptions) or 0
            if delay > 0 and currentAlpha ~= targetAlpha then
              mouseoverHoldUntil[frameMappingOptions.mainFrame] = GetTime() + delay
            end
            self:Fade(frameMappingOptions.mainFrame, currentAlpha, targetAlpha, fadeDuration, delay)
            fadeSubFrames(frameMappingOptions.subFrames, currentAlpha, targetAlpha, fadeDuration, delay)
          end

          mouseoverFrames[frameMappingOptions.mainFrame] = isMouseover
        end
      end
    end
  end
end

local function shouldFade(frame, globalOptions, frameOptions)
  if frame then
    local targetAlpha = determineTargetAlpha(globalOptions, frameOptions)
    local currentAlpha = getNormalizedFrameAlpha(frame)
    if currentAlpha ~= targetAlpha or activeFades[frame] then
      return true
    end
  end
end

function MouseoverFrameFading:RefreshFrameAlphas(forced, useFadeDelay)
  if addon:IsEnabled() and MouseoverFrameFading:IsEnabled() then
    local profile = addon:GetProfileDB()
    local globalOptions = profile["*Global*"]

    local mapping = addon:GetFrameMapping()
    for frameName, frameMappingOptions in pairs(mapping) do
      local frameOptions = profile[frameName]
      -- Disabled frames are skipped before their target alpha is computed.
      if frameOptions and frameOptions.Enabled and shouldFade(frameMappingOptions.mainFrame, globalOptions, frameOptions) then
        local isMouseover = mouseoverApplies(globalOptions, frameOptions) and determineMouseOver(profile, frameName, frameMappingOptions)

        local fadeDuration = MouseoverFrameFading:DetermineFadeDuration(globalOptions, frameOptions)
        local currentAlpha = getNormalizedFrameAlpha(frameMappingOptions.mainFrame)
        local targetAlpha

        if isMouseover then
          targetAlpha = determineMouseoverAlpha(globalOptions, frameOptions)
        else
          targetAlpha = determineTargetAlpha(globalOptions, frameOptions)
        end

        -- A running fade counts too: Fade() cancels it when the frame is at
        -- the new target alpha already.
        if (targetAlpha and targetAlpha ~= currentAlpha) or forced or activeFades[frameMappingOptions.mainFrame] then
          local fadeDelay = 0
          if useFadeDelay then
            fadeDelay = determineFadeDelay(globalOptions, frameOptions)
          end
          if not isMouseover then
            fadeDelay = math.max(fadeDelay, remainingMouseoverHold(frameMappingOptions.mainFrame))
          end
          self:Fade(frameMappingOptions.mainFrame, currentAlpha, targetAlpha, fadeDuration, fadeDelay, forced)
          fadeSubFrames(frameMappingOptions.subFrames, currentAlpha, targetAlpha, fadeDuration, fadeDelay)
        end
      end
    end
  end
end

local hooksInstalled = false

function MouseoverFrameFading:InstallHooks()
  if hooksInstalled then
    return
  end
  hooksInstalled = true
  SpellFlyout:HookScript("OnShow", SpellFlyoutOnShow)
  MouseoverFrameFading:InstallMinimapHook()
end

function MouseoverFrameFading:Disable()
  for _, frameMappingOptions in pairs(addon:GetFrameMapping()) do
    addon:ResetFrameByMappingOptions(frameMappingOptions)
  end
  --@debug@
  addon:Print("Disabled Module", addon:ColoredString("MouseoverFrameFading", "fcba03"))
  --@end-debug@
end

function MouseoverFrameFading:Enable()
  if addon:IsEnabled() and MouseoverFrameFading:IsEnabled() then
    MouseoverFrameFading:InstallHooks()
  end
  MouseoverFrameFading:RefreshFrameAlphas(true, false)
  --@debug@
  addon:Print("Enabled Module", addon:ColoredString("MouseoverFrameFading", "fcba03"))
  --@end-debug@
end

function MouseoverFrameFading:Toggle()
  local profile = addon:GetProfileDB()

  if MouseoverFrameFading:IsEnabled() then
    MouseoverFrameFading:Disable()
    profile["GlobalOptionsMouseoverFrameFadingEnabled"] = false
  else
    profile["GlobalOptionsMouseoverFrameFadingEnabled"] = true
    MouseoverFrameFading:Enable()
  end
  -- The toggle (keybind, minimap icon) has no other visible feedback.
  local state = MouseoverFrameFading:IsEnabled() and "|cff8fe3a8on|r" or "|cff8f8f94off|r"
  BlizzHUDTweaks.Toast:Show("Frame Fading " .. state, profile["GlobalOptionsMouseoverFrameFadingToggleKeybind"])
  --@debug@
  addon:Print("Toggle Module", addon:ColoredString("MouseoverFrameFading", "fcba03"))
  --@end-debug@
end

function MouseoverFrameFading:IsEnabled()
  local profile = addon:GetProfileDB()
  local enabled = profile["GlobalOptionsMouseoverFrameFadingEnabled"] or false
  return enabled
end