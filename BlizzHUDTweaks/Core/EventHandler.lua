local _, BlizzHUDTweaks = ...
local addon = LibStub("AceAddon-3.0"):GetAddon("BlizzHUDTweaks")

local EventHandler = addon:GetModule("EventHandler")
local MouseoverFrameFading = addon:GetModule("MouseoverFrameFading")
local Miscellaneous = addon:GetModule("Miscellaneous")
local Tooltip = addon:GetModule("Tooltip")

local blizzHUDTweaksFrame = CreateFrame("Frame", "BlizzHUDTweaks", UIParent)

local parsedKeybind = nil
local parsedKey = nil
local parsedMods = { shift = false, ctrl = false, alt = false }
local cachedInstanceInfo = nil

local keyDownHandlerInstalled = false
local keyDownHandlerPending = false
local paddingRestoreQueued = false
local paddingRestorePending = false
local cachedIsResting = nil
local cachedInNeighborhood = nil

local _IsResting = IsResting
local _IsInInstance = IsInInstance
local _IsShiftKeyDown = IsShiftKeyDown
local _IsControlKeyDown = IsControlKeyDown
local _IsAltKeyDown = IsAltKeyDown

local function trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function normalizeModifierToken(token)
  token = token:upper()
  if token == "CONTROL" or token == "LCTRL" or token == "RCTRL" or token == "LEFTCTRL" or token == "RIGHTCTRL" then
    return "CTRL"
  end
  if token == "ALTGR" then
    return "ALT"
  end
  return token
end

local function parseKeybind(keybind)
  if not keybind or keybind == "" then
    return nil, { shift = false, ctrl = false, alt = false }
  end

  keybind = trim(keybind)
  keybind = keybind:upper()

  local mods = { shift = false, ctrl = false, alt = false }
  local key = keybind
  local parts = {}

  for part in string.gmatch(keybind, "[^%-]+") do
    parts[#parts + 1] = trim(part)
  end

  if #parts > 1 then
    key = parts[#parts]
    for i = 1, #parts - 1 do
      local t = normalizeModifierToken(parts[i])
      if t == "SHIFT" then mods.shift = true end
      if t == "CTRL" then mods.ctrl = true end
      if t == "ALT" then mods.alt = true end
    end
  end

  return key, mods
end

local function installKeyDownHandler()
  if keyDownHandlerInstalled then
    return
  end

  -- SetPropagateKeyboardInput is blocked in combat (e.g. a /reload or zoning
  -- while in combat); install the handler once combat ends instead.
  if InCombatLockdown() then
    keyDownHandlerPending = true
    return
  end
  keyDownHandlerPending = false

  blizzHUDTweaksFrame:SetPropagateKeyboardInput(true)
  blizzHUDTweaksFrame:SetScript("OnKeyDown", function(_, pressedKey)
    local profile = addon:GetProfileDB()
    local keybind = profile["GlobalOptionsMouseoverFrameFadingToggleKeybind"]

    if keybind ~= parsedKeybind then
      parsedKey, parsedMods = parseKeybind(keybind)
      parsedKeybind = keybind
    end

    if not parsedKey then
      return
    end

    local normPressed = tostring(pressedKey):upper()

    if normPressed ~= parsedKey then
      return
    end

    if (parsedMods.shift and not _IsShiftKeyDown()) or (parsedMods.ctrl and not _IsControlKeyDown()) or (parsedMods.alt and not _IsAltKeyDown()) then
      return
    end

    if addon:IsEnabled() then
      MouseoverFrameFading:Toggle()
    end
  end)

  keyDownHandlerInstalled = true
end

local function updateNeighborhoodCache()
  local _, instanceType = _IsInInstance()
  cachedInNeighborhood = addon:HasHousing() and (instanceType == "neighborhood" or instanceType == "interior")
  return cachedInNeighborhood
end

-- ACTIONBAR_SLOT_CHANGED and friends fire in bursts (login, paging, drag
-- and drop). Apply the action bar padding once on the next frame instead of
-- for every event; in combat the bars cannot be changed, so it is applied
-- right after combat.
local function restoreActionbarPaddings()
  if InCombatLockdown() then
    paddingRestorePending = true
    return
  end
  paddingRestorePending = false
  if addon:IsEnabled() and Miscellaneous:IsEnabled() then
    Miscellaneous:RestoreActionbarPaddings(addon:GetProfileDB(), true, true)
  end
end

local function queueActionbarPaddingRestore()
  if paddingRestoreQueued then
    return
  end
  paddingRestoreQueued = true
  C_Timer.After(
    0,
    function()
      paddingRestoreQueued = false
      restoreActionbarPaddings()
    end
  )
end

local function restoreMouseoverFade(forced)
  if MouseoverFrameFading:IsEnabled() then
    MouseoverFrameFading:RefreshFrameAlphas(forced)
  end
end

-- Hidden frames are not faded, so a target or focus frame that appears still
-- has the alpha from when it was hidden, e.g. the out of combat alpha when the
-- target is selected during a fight. Refresh on the next frame, when Blizzard
-- has shown it.
local shownFramesRefreshQueued = false

local function queueShownFramesRefresh()
  if shownFramesRefreshQueued or not addon:IsEnabled() then
    return
  end
  shownFramesRefreshQueued = true
  C_Timer.After(
    0,
    function()
      shownFramesRefreshQueued = false
      if addon:IsEnabled() then
        restoreMouseoverFade()
      end
    end
  )
end

local eventsToRegister = {
  "PLAYER_LOGIN",
  "PLAYER_REGEN_ENABLED",
  "PLAYER_REGEN_DISABLED",
  "PLAYER_UPDATE_RESTING",
  "PLAYER_ENTERING_WORLD",
  "ACTIONBAR_SLOT_CHANGED",
  "UNIT_PET",
  "ACTIONBAR_SHOWGRID",
  "ACTIONBAR_HIDEGRID",
  "UNIT_QUEST_LOG_CHANGED",
  "ZONE_CHANGED_NEW_AREA",
  "PLAYER_MOUNT_DISPLAY_CHANGED",
  "PLAYER_CONTROL_LOST",
  "PLAYER_CONTROL_GAINED",
  "PLAYER_TARGET_CHANGED",
  "PLAYER_FOCUS_CHANGED",
  "UNIT_TARGET",
  "CHAT_MSG_COMBAT_XP_GAIN",
  "UPDATE_SHAPESHIFT_FORM"
}

local registeredEvents = {}

-------------------------------------------------------------------------------
-- Public API

function EventHandler:GetInstanceInfo()
  if not cachedInstanceInfo then
    cachedInstanceInfo = { GetInstanceInfo() }
  end
  return unpack(cachedInstanceInfo)
end

function EventHandler:RegisterEvents()
  if addon:IsEnabled() then
    for _, event in ipairs(eventsToRegister) do
      if not registeredEvents[event] then
        EventHandler:RegisterEvent(event)
        registeredEvents[event] = true
      end
    end
  end
end

-- For enabling the addon after the login: registers the events and catches up
-- on what they would have set until now.
function EventHandler:Start()
  EventHandler:RegisterEvents()

  cachedInstanceInfo = nil
  cachedIsResting = _IsResting("player")
  updateNeighborhoodCache()
  BlizzHUDTweaks.isResting = cachedIsResting
  BlizzHUDTweaks.inNeighborhood = cachedInNeighborhood
  BlizzHUDTweaks.inCombat = InCombatLockdown()
  BlizzHUDTweaks.hasTarget = UnitExists("target")

  addon:HideGCDFlash()
  installKeyDownHandler()
end

function EventHandler:PLAYER_REGEN_ENABLED()
  BlizzHUDTweaks.inCombat = false

  if keyDownHandlerPending then
    installKeyDownHandler()
  end
  if paddingRestorePending then
    restoreActionbarPaddings()
  end
  -- A Minimap Hide/Show that was blocked in combat.
  MouseoverFrameFading:SyncMinimapVisibility()

  if addon:IsEnabled() then
    if MouseoverFrameFading:IsEnabled() then
      MouseoverFrameFading:RefreshFrameAlphas(true, true)
    end
  end
end

function EventHandler:PLAYER_REGEN_DISABLED()
  BlizzHUDTweaks.inCombat = true

  if addon:IsEnabled() then
    restoreMouseoverFade()
  end
end

function EventHandler:PLAYER_UPDATE_RESTING()
  cachedIsResting = _IsResting("player")
  updateNeighborhoodCache()

  BlizzHUDTweaks.isResting = cachedIsResting
  BlizzHUDTweaks.inNeighborhood = cachedInNeighborhood

  if addon:IsEnabled() and not BlizzHUDTweaks.inCombat then
    if MouseoverFrameFading:IsEnabled() then
      restoreMouseoverFade()
    end
  end
end

function EventHandler:PLAYER_ENTERING_WORLD()
  cachedInstanceInfo = nil
  cachedIsResting = _IsResting("player")
  updateNeighborhoodCache()

  BlizzHUDTweaks.isResting = cachedIsResting
  BlizzHUDTweaks.inNeighborhood = cachedInNeighborhood

  if addon:IsEnabled() then
    local profile = addon:GetProfileDB()
    addon:HideGCDFlash()

    if Miscellaneous:IsEnabled() then
      Miscellaneous:RestoreAll(profile)
    end

    restoreMouseoverFade()
    installKeyDownHandler()
  end
end

function EventHandler:PLAYER_LOGIN()
  if addon:IsEnabled() then
    local profile = addon:GetProfileDB()
    addon:RefreshOptionTables()

    if Miscellaneous:IsEnabled() then
      Miscellaneous:InstallHooks()
      C_Timer.After(
        1,
        function()
          Miscellaneous:RestoreAll(profile)
        end
      )
    end

    if MouseoverFrameFading:IsEnabled() then
      MouseoverFrameFading:InstallHooks()
    end

    if Tooltip:IsEnabled() then
      Tooltip:InstallHooks()
    end
  end
end

function EventHandler:ACTIONBAR_SLOT_CHANGED()
  if addon:IsEnabled() and Miscellaneous:IsEnabled() then
    queueActionbarPaddingRestore()
  end
end

function EventHandler:ACTIONBAR_SHOWGRID()
  if addon:IsEnabled() and Miscellaneous:IsEnabled() then
    queueActionbarPaddingRestore()
  end
end

function EventHandler:ACTIONBAR_HIDEGRID()
  if addon:IsEnabled() and Miscellaneous:IsEnabled() then
    queueActionbarPaddingRestore()
  end
end

function EventHandler:UNIT_PET(_, unit)
  if unit == "player" then
    if addon:IsEnabled() then
      restoreMouseoverFade()

      if Miscellaneous:IsEnabled() then
        queueActionbarPaddingRestore()
      end
    end
  end
end

-- Fires for party and raid members as well; only the player's quest log
-- matters for the objective tracker.
function EventHandler:UNIT_QUEST_LOG_CHANGED(_, unit)
  if unit == "player" and addon:IsEnabled() then
    local profile = addon:GetProfileDB()
    Miscellaneous:FlashObjectiveTracker(profile)
  end
end

function EventHandler:CHAT_MSG_COMBAT_XP_GAIN()
  if addon:IsEnabled() then
    local profile = addon:GetProfileDB()
    Miscellaneous:FlashExperienceBar(profile)
  end
end

function EventHandler:ZONE_CHANGED_NEW_AREA()
  cachedInstanceInfo = nil
  cachedIsResting = nil
  cachedInNeighborhood = nil

  if addon:IsEnabled() then
    local profile = addon:GetProfileDB()

    if Miscellaneous:IsEnabled() then
      Miscellaneous:RestoreAll(profile)
    end
  end
end

function EventHandler:PLAYER_MOUNT_DISPLAY_CHANGED()
  cachedInNeighborhood = nil
  if addon:IsEnabled() then
    restoreMouseoverFade()
  end
end

-- A flight path starts and ends with the player losing and regaining
-- control. UnitOnTaxi can lag behind the event, so check again shortly after.
local function refreshForTaxi()
  if addon:IsEnabled() then
    restoreMouseoverFade()
    C_Timer.After(
      0.5,
      function()
        if addon:IsEnabled() then
          restoreMouseoverFade()
        end
      end
    )
  end
end

function EventHandler:PLAYER_CONTROL_LOST()
  refreshForTaxi()
end

function EventHandler:PLAYER_CONTROL_GAINED()
  refreshForTaxi()
end

function EventHandler:PLAYER_TARGET_CHANGED()
  BlizzHUDTweaks.hasTarget = UnitExists("target")
  if addon:IsEnabled() then
    restoreMouseoverFade(not BlizzHUDTweaks.inCombat)
    queueShownFramesRefresh()
  end
end

function EventHandler:PLAYER_FOCUS_CHANGED()
  queueShownFramesRefresh()
end

-- Shows or hides the target of target and the target of focus.
function EventHandler:UNIT_TARGET(_, unit)
  if unit == "target" or unit == "focus" then
    queueShownFramesRefresh()
  end
end

function EventHandler:UPDATE_SHAPESHIFT_FORM()
  if addon:IsEnabled() then
    restoreMouseoverFade()
  end
end