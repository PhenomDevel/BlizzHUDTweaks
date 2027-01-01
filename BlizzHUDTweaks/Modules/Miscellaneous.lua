local addon = LibStub("AceAddon-3.0"):GetAddon("BlizzHUDTweaks")
local Miscellaneous = addon:GetModule("Miscellaneous")
local MouseoverFrameFading = addon:GetModule("MouseoverFrameFading")

local function isActionbarInitialized(actionbar)
  if actionbar:GetWidth() > 5 and actionbar:GetHeight() > 5 then
    return true
  end
end

local function getButtonSizeForActionbar(actionbar)
  if actionbar == PetActionBar then
    return PetActionButton1:GetWidth()
  elseif actionbar == StanceBar then
    return StanceButton1:GetWidth()
  else
    return ActionButton1:GetWidth()
  end
end

-- Buttons per row (per column on vertical bars) and the number of rows, split
-- like Blizzard does: 10 buttons in 3 rows are 4 + 4 + 2.
local function getGridSize(actionbar)
  local stride = math.max(1, math.ceil(actionbar.numButtonsShowable / actionbar.numRows))
  return stride, math.ceil(actionbar.numButtonsShowable / stride)
end

-- Length of `count` buttons in a line, including the padding between them.
local function lineLength(actionbar, count, padding)
  local buttonScale = actionbar.settingMap[3].displayValue / 100
  return (count * getButtonSizeForActionbar(actionbar) + (count - 1) * padding) * buttonScale
end

local function setActionbarWidth(actionbar, padding)
  if actionbar.settingMap and isActionbarInitialized(actionbar) then
    padding = padding or actionbar.buttonPadding or actionbar.minButtonPadding or 0
    local stride, lines = getGridSize(actionbar)
    actionbar:SetWidth(lineLength(actionbar, actionbar.isHorizontal and stride or lines, padding))
  end
end

-- Single-row bars keep their height.
local function setActionbarHeight(actionbar, padding)
  if actionbar.settingMap and isActionbarInitialized(actionbar) and actionbar.numRows ~= 1 then
    padding = padding or actionbar.buttonPadding or actionbar.minButtonPadding or 0
    local stride, lines = getGridSize(actionbar)
    actionbar:SetHeight(lineLength(actionbar, actionbar.isHorizontal and lines or stride, padding))
  end
end

-- Re-anchors the buttons of a bar with `padding` between them. Horizontal
-- bars grow right and up from the bottom-left button, vertical bars grow down
-- and right from the top-left button.
local function restoreActionbarButtons(options, actionbar, padding)
  if not isActionbarInitialized(actionbar) then
    return
  end

  local horizontal = actionbar.isHorizontal
  local point = horizontal and "BOTTOMLEFT" or "TOPLEFT"
  local stride = getGridSize(actionbar)

  local veryFirstButton = _G[options.actionButtonName .. 1]
  veryFirstButton:SetParent(actionbar)
  veryFirstButton:SetPoint(point, actionbar, point, 0, 0)

  for i = 2, actionbar.numButtonsShowable, 1 do
    local currentButton = _G[options.actionButtonName .. i]
    if math.fmod(i - 1, stride) == 0 then
      local firstButtonPreviousRow = _G[options.actionButtonName .. (i - stride)]
      if horizontal then
        currentButton:SetPoint(point, firstButtonPreviousRow, "TOPLEFT", 0, padding)
      else
        currentButton:SetPoint(point, firstButtonPreviousRow, "TOPRIGHT", padding, 0)
      end
    else
      local previousButton = _G[options.actionButtonName .. i - 1]
      if horizontal then
        currentButton:SetPoint(point, previousButton, "BOTTOMRIGHT", padding, 0)
      else
        currentButton:SetPoint(point, previousButton, "BOTTOMLEFT", 0, -padding)
      end
    end
  end
end

-- Action bars whose buttons were moved by this addon.
local changedActionbars = {}

-- The padding shown in the options as long as none was set.
local DEFAULT_PADDING = 2

local function overwritePaddingEnabled(profile, options)
  local enabled = profile[options.optionName .. "Enabled"]
  return enabled
end

-------------------------------------------------------------------------------
-- Public API

-- Font string -> its size before it was overwritten.
local originalFontSizes = {}

function Miscellaneous:UpdateFontSize(frame, fontSize)
  if frame and fontSize then
    local font, currentSize, fontFlags = frame:GetFont()
    originalFontSizes[frame] = originalFontSizes[frame] or currentSize
    frame:SetFont(font, fontSize, fontFlags)
  end
end

function Miscellaneous:ResetFontSize(frame)
  local originalSize = frame and originalFontSizes[frame]
  if originalSize then
    local font, _, fontFlags = frame:GetFont()
    frame:SetFont(font, originalSize, fontFlags)
    originalFontSizes[frame] = nil
  end
end

function Miscellaneous:GetActionbarPadding(profile, options)
  return profile[options.optionName] or DEFAULT_PADDING
end

function Miscellaneous:IsActionbarChanged(actionbar)
  return changedActionbars[actionbar] or false
end

-- Font strings with an overwritten text.
local changedTexts = {}

-- An empty value brings back the original text.
function Miscellaneous:SetFrameText(frame, value, getOriginalValueFn)
  if frame then
    if value and value ~= "" then
      frame:SetText(value)
      changedTexts[frame] = true
    elseif changedTexts[frame] then
      frame:SetText(getOriginalValueFn())
      changedTexts[frame] = nil
    end
  end
end

function Miscellaneous:RestoreActionbarSize(profile, options, padding, forced)
  local actionbar = options.frame
  local enabled = overwritePaddingEnabled(profile, options)

  if isActionbarInitialized(actionbar) then
    if actionbar and (enabled or forced) and not InCombatLockdown() then
      padding = padding or actionbar.buttonPadding or actionbar.minButtonPadding or 0
      setActionbarWidth(actionbar, padding)
      setActionbarHeight(actionbar, padding)
    end
  end
end

function Miscellaneous:RestoreActionbarPadding(profile, options, padding, forced)
  local actionbar = options.frame
  local enabled = overwritePaddingEnabled(profile, options)

  if isActionbarInitialized(actionbar) then
    if actionbar and (enabled or forced) and not InCombatLockdown() then
      padding = padding or actionbar.buttonPadding or actionbar.minButtonPadding or 0
      restoreActionbarButtons(options, actionbar, padding)
      -- With Blizzard's own padding the bar is back to normal.
      changedActionbars[actionbar] = padding ~= actionbar.buttonPadding
    end
  end
end

function Miscellaneous:RestoreActionbarPaddings(profile, forcePadding, forceSize)
  for _, v in ipairs(Miscellaneous.options["ActionBarOptions"].options) do
    if overwritePaddingEnabled(profile, v) then
      local padding = Miscellaneous:GetActionbarPadding(profile, v)
      local actionbar = v.frame

      if actionbar and padding ~= actionbar.buttonPadding and isActionbarInitialized(actionbar) then
        if not actionbar.__BlizzHUDTweaksRestoredPadding or forcePadding then
          if actionbar:IsShown() then
            if not actionbar.__BlizzHUDTweaksRestoredSize or forceSize then
              Miscellaneous:RestoreActionbarSize(profile, v, padding)
              actionbar.__BlizzHUDTweaksRestoredSize = true
            end

            Miscellaneous:RestoreActionbarPadding(profile, v, padding)
            actionbar.__BlizzHUDTweaksRestoredPadding = true
            actionbar.__BlizzHUDTweaksOverwritePadding = padding
          end
        end
      end
    end
  end
end

-- Shows a faded frame at full alpha for a while. Each flash restarts the
-- timer; only the latest one fades the frame back, so quick updates (quest
-- progress, XP from a pull) don't cut a running flash short.
-- Frames made of more than one frame (e.g. the chat) flash their sub frames
-- with the main frame.
local flashGeneration = {}

local function forEachFlashFrame(mapping, fn)
  fn(mapping.mainFrame)
  if mapping.subFrames then
    for _, frame in ipairs(mapping.subFrames) do
      fn(frame)
    end
  end
end

-- The flash starts at the current alpha, so a half visible frame doesn't
-- drop to 0 first. Secret alphas start at 0.
local function getFlashStartAlpha(frame)
  local alpha = frame:GetAlpha()
  if issecretvalue and issecretvalue(alpha) then
    return 0
  end
  return alpha
end

local function flashFrame(profile, frameName, enabledKey, durationKey, defaultDuration)
  local mapping = addon:GetFrameMapping()[frameName]
  if profile[enabledKey] and profile[frameName].Enabled and mapping and mapping.mainFrame then
    local globalOptions = profile["*Global*"]
    local frameOptions = profile[frameName]
    local fadeDuration = MouseoverFrameFading:DetermineFadeDuration(globalOptions, frameOptions)
    local startAlpha = getFlashStartAlpha(mapping.mainFrame)

    forEachFlashFrame(
      mapping,
      function(frame)
        MouseoverFrameFading:Fade(frame, startAlpha, 1, fadeDuration, 0, 0)
        frame.__BlizzHUDTweaksForceFaded = true
      end
    )

    local generation = (flashGeneration[frameName] or 0) + 1
    flashGeneration[frameName] = generation
    C_Timer.After(
      profile[durationKey] or defaultDuration or 5,
      function()
        if flashGeneration[frameName] == generation then
          forEachFlashFrame(
            mapping,
            function(frame)
              frame.__BlizzHUDTweaksForceFaded = false
            end
          )
          MouseoverFrameFading:RefreshFrameAlphas()
        end
      end
    )
  end
end

function Miscellaneous:FlashObjectiveTracker(profile)
  if Miscellaneous:IsEnabled() and ObjectiveTrackerFrame:IsShown() then
    flashFrame(profile, "ObjectiveTrackerFrame", "MiscellaneousShowHideObjectiveTrackerUpdateFlash", "MiscellaneousShowHideObjectiveTrackerUpdateFlashDuration")
  end
end

-- Chat flash: profile key of the channel toggle -> chat events. Chat events
-- are secret during the chat messaging lockdown (text, sender and GUID can't
-- be read then), so only the event itself is used: own messages flash too.
local chatFlashEvents = {
  MiscellaneousChatFlashWhisper = {"CHAT_MSG_WHISPER", "CHAT_MSG_BN_WHISPER"},
  MiscellaneousChatFlashParty = {"CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER"},
  MiscellaneousChatFlashRaid = {"CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_RAID_WARNING"},
  MiscellaneousChatFlashGuild = {"CHAT_MSG_GUILD", "CHAT_MSG_OFFICER"},
  -- Numbered channels: /1 General, /2 Trade, LocalDefense, joined channels.
  MiscellaneousChatFlashChannels = {"CHAT_MSG_CHANNEL"}
}
local chatFlashChannel = {}
for channelKey, events in pairs(chatFlashEvents) do
  for _, event in ipairs(events) do
    chatFlashChannel[event] = channelKey
  end
end

function Miscellaneous:FlashChat(profile, event)
  if Miscellaneous:IsEnabled() and profile[chatFlashChannel[event]] then
    flashFrame(profile, "ChatFrame", "MiscellaneousShowHideChatFlash", "MiscellaneousShowHideChatFlashDuration", 10)
  end
end

local chatFlashEventFrame = CreateFrame("Frame")
for event in pairs(chatFlashChannel) do
  chatFlashEventFrame:RegisterEvent(event)
end
chatFlashEventFrame:SetScript(
  "OnEvent",
  function(_, event)
    if addon.db and addon:IsEnabled() then
      Miscellaneous:FlashChat(addon:GetProfileDB(), event)
    end
  end
)

function Miscellaneous:FlashExperienceBar(profile)
  if Miscellaneous:IsEnabled() and MainStatusTrackingBarContainer:IsShown() then
    flashFrame(profile, "MainStatusTrackingBarContainer", "MiscellaneousShowHideExperienceBarUpdateFlash", "MiscellaneousShowHideExperienceBarUpdateFlashDuration")
  end
end

-- Undoes only what this addon changed, see the restoreOriginalValueFn of the
-- options.
function Miscellaneous:RestoreOriginal()
  for _, groupOptions in pairs(Miscellaneous.options) do
    for _, option in ipairs(groupOptions.options) do
      if option.restoreOriginalValueFn then
        option.restoreOriginalValueFn(option)
      end
    end
  end
end

function Miscellaneous:RestoreAll(profile)
  if addon:IsEnabled() and Miscellaneous:IsEnabled() then
    for _, groupOptions in pairs(Miscellaneous.options) do
      for _, option in ipairs(groupOptions.options) do
        local value = profile[option.optionName]

        if option.type == "actionbarpaddinggroup" then
          local padding = Miscellaneous:GetActionbarPadding(profile, option)
          Miscellaneous:RestoreActionbarPadding(profile, option, padding)
          Miscellaneous:RestoreActionbarSize(profile, option, padding)
        elseif value ~= nil then -- Only apply setfn if the value has been changed since profile creation
          if option.setFn then
            option.setFn(option, nil, value)
          end
        end
      end
    end
  end
end

local hooksInstalled = false

function Miscellaneous:InstallHooks()
  if hooksInstalled then
    return
  end
  hooksInstalled = true

  local restore = function()
    if addon:IsEnabled() and Miscellaneous:IsEnabled() then
      Miscellaneous:RestoreActionbarPaddings(addon:GetProfileDB(), true, true)
    end
  end

  EditModeManagerFrame:HookScript("OnShow", restore)
  EditModeManagerFrame:HookScript("OnHide", restore)
  QuickKeybindFrame:HookScript("OnShow", restore)
  QuickKeybindFrame:HookScript("OnHide", restore)

  if PlayerSpellsFrame then
    PlayerSpellsFrame:HookScript("OnShow", restore)
    PlayerSpellsFrame:HookScript("OnHide", restore)
  end

  for _, groupOptions in pairs(Miscellaneous.options) do
    for _, option in ipairs(groupOptions.options or {}) do
      for _, frameHook in ipairs(option.frameHooks or {}) do
        frameHook(option)
      end
    end
  end
end

function Miscellaneous:Disable()
  Miscellaneous:RestoreOriginal()
  --@debug@
  addon:Print("Disabled Module", addon:ColoredString("Miscellaneous", "fcba03"))
  --@end-debug@
end

function Miscellaneous:Enable()
  if addon:IsEnabled() and Miscellaneous:IsEnabled() then
    Miscellaneous:InstallHooks()
    Miscellaneous:RestoreAll(addon:GetProfileDB())
  end
  --@debug@
  addon:Print("Enabled Module", addon:ColoredString("Miscellaneous", "fcba03"))
  --@end-debug@
end

function Miscellaneous:IsEnabled()
  local enabled = addon:GetProfileDB()["GlobalOptionsMiscellaneousEnabled"] or false
  return enabled
end
