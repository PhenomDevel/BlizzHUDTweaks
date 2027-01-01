-- luacheck: read globals InCombatLockdown
local _, BlizzHUDTweaks = ...
local addon = LibStub("AceAddon-3.0"):GetAddon("BlizzHUDTweaks")
local Options = addon:GetModule("Options")
local MouseoverFrameFading = addon:GetModule("MouseoverFrameFading")
local Info = Options.Info
local FramePicker = BlizzHUDTweaks.FramePicker

local GLOBAL = "*Global*"
local SECTION = "Frame Fading"

-- Groups for the frame lists (presentation only). Custom frames get their own
-- group; frames that are not listed here, e.g. the ones added for other
-- addons, end up in "Other".
local frameGroups = {
  {
    name = "Unit Frames",
    frames = {"PlayerFrame", "PetFrame", "TargetFrame", "TargetFrameToT", "FocusFrame", "FocusFrameToT", "PartyFrame", "CompactRaidFrameContainer"}
  },
  {
    name = "Action Bars",
    frames = {
      "ActionBar1",
      "ActionBar2",
      "ActionBar3",
      "ActionBar4",
      "ActionBar5",
      "ActionBar6",
      "ActionBar7",
      "ActionBar8",
      "PetActionBar",
      "StanceBar",
      "TotemBar",
      "ExtraActionButtonFrame",
      "ZoneAbilityFrame",
      "MainMenuBarVehicleLeaveButton"
    }
  },
  {
    name = "Cooldown Manager",
    frames = {"EssentialCooldownViewer", "UtilityCooldownViewer", "BuffIconCooldownViewer", "BuffBarCooldownViewer"}
  },
  {
    name = "Auras & Resources",
    frames = {"BuffFrame", "BuffFrame.CollapseAndExpandButton", "DebuffFrame", "PersonalResourceDisplayFrame", "ExternalDefensivesFrame"}
  },
  {
    name = "Status Bars",
    frames = {"MainStatusTrackingBarContainer", "SecondaryStatusTrackingBarContainer", "PlayerCastingBarFrame", "UIWidgetPowerBarContainerFrame"}
  },
  {
    name = "Swing Timer",
    frames = {"SwingTimerMainHandFrame", "SwingTimerOffHandFrame", "SwingTimerRangedFrame"}
  },
  {
    name = "Gamepad",
    frames = {"GamepadMainActionBarFrame"}
  },
  {
    name = "Interface",
    frames = {
      "MinimapCluster",
      "ChatFrame",
      "ObjectiveTrackerFrame",
      "MicroMenu",
      "BagsBar",
      "MicroButtonAndBagsBar",
      "QueueStatusButton",
      "DurabilityFrame",
      "VehicleSeatIndicator",
      "DamageMeterSessionWindow1",
      "DamageMeterSessionWindow2",
      "DamageMeterSessionWindow3"
    }
  }
}

local CUSTOM_COLOR = "|cff8cc4ff"
local OFF_COLOR = "|cff8f8f94"

local function getDisplayName(frameName)
  if frameName == GLOBAL then
    return "Global Settings"
  end
  local frameOptions = addon:GetProfileDB()[frameName]
  return frameOptions and frameOptions.displayName or frameName
end

local function sortByDisplayName(frameNames)
  table.sort(
    frameNames,
    function(a, b)
      return getDisplayName(a) < getDisplayName(b)
    end
  )
end

-- Frames that have options and are not hidden, in groups:
-- { { name = "Unit Frames", frames = { "PlayerFrame", ... } }, ... }
local function getFrameGroups(exclude)
  local visible = {}
  for frameName, frameOptions in pairs(addon:GetProfileDB()) do
    if type(frameOptions) == "table" and frameOptions.displayName and not frameOptions.Hidden and frameName ~= GLOBAL and frameName ~= exclude then
      visible[frameName] = true
    end
  end

  local groups = {}
  for _, group in ipairs(frameGroups) do
    local frames = {}
    for _, frameName in ipairs(group.frames) do
      if visible[frameName] then
        frames[#frames + 1] = frameName
        visible[frameName] = nil
      end
    end
    if #frames > 0 then
      groups[#groups + 1] = {name = group.name, frames = frames}
    end
  end

  local custom, others = {}, {}
  for frameName in pairs(visible) do
    if addon:IsCustomFrame(frameName) then
      custom[#custom + 1] = frameName
    else
      others[#others + 1] = frameName
    end
  end
  if #custom > 0 then
    sortByDisplayName(custom)
    groups[#groups + 1] = {name = "Custom Frames", frames = custom, custom = true}
  end
  if #others > 0 then
    sortByDisplayName(others)
    groups[#groups + 1] = {name = "Other", frames = others}
  end
  return groups
end

local function getFrameDescription(frameName)
  local frameOptions = addon:GetProfileDB()[frameName]
  local desc = "Frame: `" .. frameName .. "`"
  if frameOptions.description then
    desc = desc .. "\n" .. frameOptions.description
  end
  if frameOptions.Custom then
    local frameMappingOptions = addon:GetFrameMapping()[frameName]
    if not (frameMappingOptions and frameMappingOptions.mainFrame) then
      desc = desc .. "\nThe frame does not exist right now. It is faded as soon as it does."
    end
  end
  return desc
end

local GLOBAL_PILL = {0.63, 0.66, 0.2, 1}
local OWN_PILL = {0.55, 0.77, 1, 1}

-- Tag for the frame lists: "Own" or "Global" for enabled frames.
local function getFramePill(frameName)
  local frameOptions = addon:GetProfileDB()[frameName]
  if not frameOptions.Enabled then
    return nil
  elseif frameOptions.UseGlobalOptions then
    return "Global", GLOBAL_PILL
  end
  return "Own", OWN_PILL
end

local function getModuleCards()
  local cards = {Options:GetModuleCard("fading")}
  local notice = Options:GetModuleOffNotice("fading")
  if notice then
    cards[1].rows = {notice, unpack(cards[1].rows or {})}
  end
  return cards
end

-------------------------------------------------------------------------------
-- Rows bound to the handlers below (same keys and side effects as before)

local function valueRow(rowType, frameName, key, label, desc)
  return {
    type = rowType,
    label = label,
    tooltip = desc,
    get = function()
      return MouseoverFrameFading:GetValue(Info(key, frameName))
    end,
    set = function(value)
      MouseoverFrameFading:SetValue(Info(key, frameName), value)
    end
  }
end

local function alphaRow(frameName, key, desc)
  return {
    type = "slider",
    label = "Alpha",
    tooltip = desc,
    min = 0,
    max = 100,
    step = 5,
    format = function(value)
      return ("%d%%"):format(value)
    end,
    get = function()
      return MouseoverFrameFading:GetFadeSliderValue(Info(key, frameName))
    end,
    set = function(value)
      MouseoverFrameFading:SetFadeSliderValue(Info(key, frameName), value)
    end
  }
end

local function secondsFormat(decimals)
  return function(value)
    return ("%." .. decimals .. "f s"):format(value)
  end
end

local function setFrameEnabled(frameName, value)
  Options:SetValue(Info("Enabled", frameName), value)
  addon:RefreshOptionTables()
  addon:ResetFrameByMappingOptions(addon:GetFrameMapping()[frameName])
  MouseoverFrameFading:RefreshFrameAlphas()
end

local function getCopyFromValues(frameName)
  local frameNames = {}
  for name in pairs(addon:GetFrameTable()) do
    if name ~= GLOBAL and name ~= "Global" and name ~= frameName then
      frameNames[#frameNames + 1] = name
    end
  end
  sortByDisplayName(frameNames)
  local values = {{value = "Global", label = "Global Settings"}}
  for _, name in ipairs(frameNames) do
    values[#values + 1] = {value = name, label = getDisplayName(name)}
  end
  return values
end

-------------------------------------------------------------------------------
-- Frame settings (one frame or the global settings)

local targetTypes = {{value = "friendly", label = "Friendly"}, {value = "hostile", label = "Hostile"}, {value = "both", label = "Both"}}

-- Fade conditions in the order they are checked.
local conditions = {
  {
    label = "Vehicle",
    key = "FadeVehicle",
    alphaKey = "VehicleAlpha",
    desc = "When active the fade value will be applied when you're in a vehicle.",
    alphaDesc = "Set the alpha value of the frame when in a vehicle."
  },
  {
    label = "In Combat",
    key = "FadeInCombat",
    alphaKey = "InCombatAlpha",
    desc = "When active the fade value will be applied when you're in combat.",
    alphaDesc = "Set the alpha value of the frame when within combat."
  },
  {
    label = "Has Target",
    key = "TreatTargetLikeInCombat",
    toggleLabel = "Treat target as in combat",
    desc = "When active the fade will change to the in combat fade when you have a target of the corresponding target type (friendly, hostile, or both)." ..
      "\n\nUses the {In Combat} alpha and only works while {In Combat} is enabled.",
    targetType = true
  },
  {
    label = "Mounted",
    key = "FadeWhileMounted",
    alphaKey = "MountedAlpha",
    desc = "When active this fade will be applied while you're on a mount or on a flight path and *not* in combat, e.g. to hide the UI while flying." ..
      "\n\nWith {Vehicle} enabled, mounts with their own action bar (e.g. Skyriding) use the {Vehicle} alpha instead.",
    alphaDesc = "Set the alpha value of the frame while mounted or on a flight path.",
    travelForm = true
  },
  {
    label = "Recovering",
    key = "FadeWhileRecovering",
    alphaKey = "RecoveringAlpha",
    desc = "When active this fade will be applied while your health or power (mana, energy, rage, ...) is not full, e.g. after combat or after fall damage." ..
      "\n\nThe frame keeps this alpha until your health and power have not changed for about 3 seconds.",
    alphaDesc = "Set the alpha value of the frame while your health or power is not full."
  },
  {
    label = "Neighborhood",
    key = "FadeInNeighborhood",
    alphaKey = "NeighborhoodAlpha",
    retailOnly = true,
    desc = "When active this fade will be applied when you're in a neighborhood area.",
    alphaDesc = "Set the alpha value of the frame while in a neighborhood area."
  },
  {
    label = "Instanced Area",
    key = "FadeInInstancedArea",
    alphaKey = "InstancedAreaAlpha",
    desc = "When active this fade will be applied if you're in an instanced area and *not* in combat.",
    alphaDesc = "Set the alpha value of the frame when in an instanced area (e.g. dungeons or raids)."
  },
  {
    label = "Rested Area",
    key = "FadeInRestedArea",
    alphaKey = "RestedAreaAlpha",
    desc = "When active this fade will be applied when you're in a rested area.",
    alphaDesc = "Set the alpha value of the frame while in a rested area."
  },
  {
    label = "Out of Combat",
    key = "FadeOutOfCombat",
    alphaKey = "OutOfCombatAlpha",
    desc = "When active the fade value will be applied when you're not in combat.",
    alphaDesc = "Set the alpha value of the frame when not in combat.",
    fadeDelay = true
  }
}

-- General card of a frame: on/off, global settings, copy.
local function getFrameCard(frameName)
  local frameOptions = addon:GetProfileDB()[frameName]
  local rows = {
    {
      type = "checkbox",
      label = "Enabled",
      tooltip = "Fades this frame. When off, the frame is always shown at full alpha.",
      layout = true,
      get = function()
        return Options:GetValue(Info("Enabled", frameName))
      end,
      set = function(value)
        setFrameEnabled(frameName, value)
      end
    }
  }
  local card = {title = getDisplayName(frameName), note = getFrameDescription(frameName), rows = rows}

  if frameOptions.Custom then
    rows[#rows + 1] = {
      type = "text",
      label = "Display name",
      tooltip = "The name shown in the frame lists.",
      layout = true,
      get = function()
        return getDisplayName(frameName)
      end,
      set = function(value)
        value = value and strtrim(value) or ""
        addon:GetProfileDB()[frameName].displayName = value ~= "" and value or frameName
        addon:RefreshOptionTables()
      end
    }
    rows[#rows + 1] = {
      type = "button",
      label = "Remove custom frame",
      tooltip = "Removes the frame from the list and shows it at full alpha again.",
      buttonText = "Remove",
      onClick = function()
        Options:Confirm(
          "Remove the custom frame " .. getDisplayName(frameName) .. "?",
          "Remove",
          function()
            addon:RemoveCustomFrame(frameName)
            Options:Navigate("fading-frames")
          end
        )
      end
    }
  end

  if not frameOptions.Enabled then
    card.hint = "Turn on {Enabled} to set up fading for this frame."
    return card
  end

  if frameName == "MinimapCluster" then
    rows[#rows + 1] = {
      type = "checkbox",
      label = "Keep pins visible",
      tooltip = "Keeps the minimap pins (gathering nodes, nearby quest givers and quest turn-ins) visible when the Minimap is faded to 0%. " ..
        "Pins of other addons fade with the Minimap.",
      layout = true,
      get = function()
        return Options:GetValue(Info("KeepPinsVisible", frameName))
      end,
      set = function(value)
        Options:SetValue(Info("KeepPinsVisible", frameName), value)
        MouseoverFrameFading:SyncMinimapVisibility()
      end
    }
  end

  rows[#rows + 1] = {
    type = "checkbox",
    label = "Use global options",
    tooltip = "Disables all options for this frame and instead uses the globally set options.",
    layout = true,
    get = function()
      return Options:GetValue(Info("UseGlobalOptions", frameName))
    end,
    set = function(value)
      Options:SetValue(Info("UseGlobalOptions", frameName), value)
      addon:RefreshOptionTables()
      MouseoverFrameFading:RefreshFrameAlphas()
    end
  }

  if frameOptions.UseGlobalOptions then
    rows[#rows + 1] = {
      type = "notice",
      label = "This frame uses the global settings. The cards below show them read-only."
    }
    rows[#rows + 1] = {
      type = "nav",
      label = "Edit Global Settings",
      tooltip = "Changes there apply to every frame with {Use global options} turned on.",
      onClick = function()
        Options:Navigate("fading-global")
      end
    }
    rows[#rows + 1] = {
      type = "button",
      label = "Use own settings",
      tooltip = "Turns off {Use global options} and starts with a copy of the global values for this frame.",
      buttonText = "Override",
      layout = true,
      onClick = function()
        MouseoverFrameFading:CopyFrom(Info("CopyFrom", frameName), "Global")
        addon:RefreshOptionTables()
      end
    }
  else
    rows[#rows + 1] = {
      type = "dropdown",
      label = "Copy from",
      tooltip = "Copies all settings of the selected frame to the current frame. This can be used to quickly change many frames to a specific behavior.",
      placeholder = "Select a frame",
      layout = true,
      values = function()
        return getCopyFromValues(frameName)
      end,
      get = function()
        return Options:GetValue(Info("CopyFrom", frameName))
      end,
      set = function(value)
        local source = value == "Global" and "Global Settings" or getDisplayName(value)
        Options:Confirm(
          ("Copy all fade settings of %s to %s?\nThe current settings of %s are lost."):format(source, getDisplayName(frameName), getDisplayName(frameName)),
          "Copy",
          function()
            MouseoverFrameFading:CopyFrom(Info("CopyFrom", frameName), value)
            Options:Refresh()
          end
        )
      end
    }
  end
  return card
end

-- readOnly: shown on a frame that uses the global settings.
local function getMouseoverCard(frameName, readOnly)
  local rows = {
    valueRow("checkbox", frameName, "MouseOverFadeEnabled", "Fade on mouseover", "When activated you can mouseover action bars and frames to show the frame with full alpha."),
    valueRow(
      "checkbox",
      frameName,
      "MouseOverInCombat",
      "Allow mouseover fade in combat",
      "When activated you can mouseover action bars and frames while within combat to show the frame with full alpha."
    )
  }
  local mouseoverAlpha = alphaRow(frameName, "MouseOverAlpha", "Alpha of the frame while the mouse is over it. The default is 100%.")
  mouseoverAlpha.label = "Mouseover alpha"
  rows[#rows + 1] = mouseoverAlpha
  local duration = valueRow("slider", frameName, "FadeDuration", "Fade Duration", "The duration how long the fade should take (fade in and out).")
  duration.min, duration.max, duration.step, duration.format = 0.05, 2, 0.05, secondsFormat(2)
  rows[#rows + 1] = duration
  local delay =
    valueRow(
    "slider",
    frameName,
    "MouseOverFadeDelay",
    "Delay after mouseover",
    "How long the frame stays at its mouseover alpha after the mouse has left it, before it fades back. The default is 0 and fades right away."
  )
  delay.min, delay.max, delay.step, delay.format = 0, 10, 0.5, secondsFormat(1)
  rows[#rows + 1] = delay
  for _, row in ipairs(rows) do
    row.disabled = readOnly
  end

  return {
    title = readOnly and "Mouseover  |cffa0a832· Global|r" or "Mouseover",
    note = "Shows the frame at its mouseover alpha (default 100%) while the mouse is over it.",
    rows = rows
  }
end

-- Update interval presets; any other value shows as "Custom".
local intervalPresets = {
  {value = 0.1, label = "Responsive (0.1 s)"},
  {value = 0.2, label = "Balanced (0.2 s)"},
  {value = 0.5, label = "Light (0.5 s)"}
}

local function getPerformanceCard(frameName)
  local function getInterval()
    return MouseoverFrameFading:GetUpdateTickerValue(Info("UpdateInterval", frameName))
  end
  return {
    title = "Performance",
    rows = {
      {
        type = "dropdown",
        label = "Mouseover checks",
        tooltip = "How often the addon checks whether the mouse is over a frame. Shorter intervals react faster and cost more CPU.",
        values = function()
          local values = {}
          for _, preset in ipairs(intervalPresets) do
            values[#values + 1] = preset
          end
          local current = getInterval()
          local isPreset = false
          for _, preset in ipairs(intervalPresets) do
            if math.abs(preset.value - current) < 0.001 then
              isPreset = true
            end
          end
          if not isPreset then
            values[#values + 1] = {value = current, label = ("Custom (%.2f s)"):format(current)}
          end
          return values
        end,
        layout = true,
        get = function()
          local current = getInterval()
          for _, preset in ipairs(intervalPresets) do
            if math.abs(preset.value - current) < 0.001 then
              return preset.value
            end
          end
          return current
        end,
        set = function(value)
          MouseoverFrameFading:SetUpdateTickerValue(Info("UpdateInterval", frameName), value)
        end
      },
      {
        type = "slider",
        label = "Update Interval",
        tooltip = "The interval in which the add-on should check for necessary alpha changes. " ..
          "If you don't need mouseovers to be instantaneously, a value of 0.2 should be fine for you.",
        min = 0.01,
        max = 1,
        step = 0.01,
        format = secondsFormat(2),
        get = getInterval,
        set = function(value)
          MouseoverFrameFading:SetUpdateTickerValue(Info("UpdateInterval", frameName), value)
        end
      },
      {
        type = "notice",
        label = "Values below 0.1 s raise the CPU load a lot. If you notice FPS drops, choose {Balanced} again."
      }
    }
  }
end

-- The condition whose values are shown, per frame (one at a time).
local expandedCondition = {}

local function isConditionAvailable(condition)
  -- Housing conditions are skipped in WoW: Forever, which has no housing.
  return not condition.retailOnly or addon:HasHousing()
end

local function getConditionLabel(key)
  for _, condition in ipairs(conditions) do
    if condition.key == key then
      return condition.label
    end
  end
  return key
end

-- "Active now: Rested Area · 40%" for the frame (or the global settings).
local function getLiveText(frameName, liveFrame)
  if not Options:IsModuleOn("fading") then
    return "|cff8f8f94Frame fading is turned off.|r"
  end
  local key, alpha = MouseoverFrameFading:GetActiveCondition(liveFrame or frameName)
  local percent = ("%d%%"):format(math.floor((alpha or 1) * 100 + 0.5))
  local text
  if key then
    text = ("Active now: |cff8fe3a8%s|r  ·  %s"):format(getConditionLabel(key), percent)
  else
    text = ("No condition applies  ·  %s"):format(percent)
  end
  if MouseoverFrameFading:GetValue(Info("MouseOverFadeEnabled", frameName)) then
    text = text .. ("     |cff8f8f94Mouseover: %d%%|r"):format(MouseoverFrameFading:GetFadeSliderValue(Info("MouseOverAlpha", frameName)))
  end
  return text
end

local function getConditionValueRows(frameName, condition, readOnly)
  local rows = {}
  if condition.alphaKey then
    rows[#rows + 1] = alphaRow(frameName, condition.alphaKey, condition.alphaDesc)
  end
  if condition.targetType then
    local targetType =
      valueRow("dropdown", frameName, "TreatTargetLikeInCombatTargetType", "Target type", "Choose the target type for which {Treat target as in combat} should be applied.")
    targetType.values = targetTypes
    rows[#rows + 1] = targetType
  end
  if condition.travelForm then
    rows[#rows + 1] =
      valueRow("checkbox", frameName, "MountedIncludeTravelForm", "Include druid travel form", "When activated druid travel form (including flight and aquatic form) also counts as mounted.")
  end
  if condition.fadeDelay then
    local delay =
      valueRow(
      "slider",
      frameName,
      "OutOfCombatFadeDelay",
      "Fade Delay",
      "Set a delay for how long the in combat alpha should be maintained before fading to the out of combat alpha. " ..
        "The default is 0 and means that the alpha values will change immediately. Setting a higher value can help with reducing `flashing` " ..
          "action bars or frames when entering/leaving combat fast, e.g. while questing.\n\nNOTE: Mouseover a frame will interrupt the delay and use the normal alpha values instead."
    )
    delay.min, delay.max, delay.step, delay.format = 0, 60, 0.5, secondsFormat(1)
    rows[#rows + 1] = delay
  end
  for _, row in ipairs(rows) do
    row.indent = 26
    row.disabled = readOnly
  end
  return rows
end

-- Short summary next to the name, e.g. "hostile" or "2.0 s delay".
local function getConditionDetail(frameName, condition)
  if condition.targetType then
    local targetType = MouseoverFrameFading:GetValue(Info("TreatTargetLikeInCombatTargetType", frameName)) or "both"
    return targetType .. " targets, uses In Combat"
  end
  if condition.travelForm and MouseoverFrameFading:GetValue(Info("MountedIncludeTravelForm", frameName)) then
    return "incl. travel form"
  end
  if condition.fadeDelay then
    local delay = MouseoverFrameFading:GetValue(Info("OutOfCombatFadeDelay", frameName)) or 0
    if delay > 0 then
      return ("%.1f s delay"):format(delay)
    end
  end
end

-- readOnly: the global settings shown on a frame that uses them; liveFrame is
-- then the frame whose current state is shown.
local function getConditionsCard(frameName, readOnly, liveFrame)
  local frameOptions = addon:GetProfileDB()[frameName]
  local rows = {
    {
      type = "live",
      get = function()
        return getLiveText(frameName, liveFrame)
      end
    }
  }
  local index = 0
  for _, condition in ipairs(conditions) do
    if isConditionAvailable(condition) then
      index = index + 1
      local key = condition.key
      local searching = Options:IsSearching()
      local expanded = not readOnly and (searching or expandedCondition[frameName] == key)
      rows[#rows + 1] = {
        type = "condition",
        index = index,
        label = condition.label,
        tooltip = condition.desc .. (readOnly and "" or "\n\nClick the row to change its values."),
        disabled = readOnly,
        detail = function()
          return getConditionDetail(frameName, condition)
        end,
        value = condition.alphaKey and function()
            return ("%d%%"):format(MouseoverFrameFading:GetFadeSliderValue(Info(condition.alphaKey, frameName)))
          end,
        toggle = {
          get = function()
            return MouseoverFrameFading:GetValue(Info(key, frameName))
          end,
          set = function(value)
            MouseoverFrameFading:SetValue(Info(key, frameName), value)
            -- Turning a condition on shows its values right away.
            expandedCondition[frameName] = value and key or nil
          end
        },
        active = function()
          if not Options:IsModuleOn("fading") then
            return false
          end
          return (MouseoverFrameFading:GetActiveCondition(liveFrame or frameName)) == key
        end,
        onClick = function()
          expandedCondition[frameName] = not expanded and key or nil
          Options:Refresh()
        end
      }
      if expanded and frameOptions[key] then
        for _, row in ipairs(getConditionValueRows(frameName, condition, readOnly)) do
          -- Search results list the row alone, so it names its condition.
          if searching then
            row.note = condition.label
          end
          rows[#rows + 1] = row
        end
      end
    end
  end

  return {
    title = readOnly and "Fade Conditions  |cffa0a832· Global|r" or "Fade Conditions",
    note = "Mouseover always comes first. Otherwise the first enabled condition that applies, from top to bottom, sets the alpha." ..
      (readOnly and "" or " Click a condition to change its values."),
    rows = rows
  }
end

local function getFrameSettingsCards(frameName)
  local cards = {}
  local isGlobal = frameName == GLOBAL

  if not isGlobal then
    cards[1] = getFrameCard(frameName)
    local frameOptions = addon:GetProfileDB()[frameName]
    if not frameOptions.Enabled then
      return cards
    end
    if frameOptions.UseGlobalOptions then
      cards[#cards + 1] = getMouseoverCard(GLOBAL, true)
      cards[#cards + 1] = getConditionsCard(GLOBAL, true, frameName)
      return cards
    end
  end

  cards[#cards + 1] = getMouseoverCard(frameName)
  if isGlobal then
    cards[#cards + 1] = getPerformanceCard(frameName)
  end
  cards[#cards + 1] = getConditionsCard(frameName)
  return cards
end

-------------------------------------------------------------------------------
-- Custom frames

-- Last reason why a frame could not be added, shown in the Custom Frames card.
local customFrameError

local function addCustomFrame(frameName)
  local added, reason = addon:AddCustomFrame(frameName)
  if added then
    customFrameError = nil
    Options:Navigate("fading-frames", strtrim(frameName))
  else
    customFrameError = reason
    Options:Navigate("fading-frames")
  end
end

local function startFramePicker()
  if InCombatLockdown() then
    customFrameError = "The frame picker is not available in combat."
    return
  end
  customFrameError = nil
  -- The window would cover the frames; it opens again afterwards.
  Options:Toggle()
  FramePicker:Start(
    function(frameName)
      local frame, reason = addon:ValidateCustomFrame(frameName)
      return frame ~= nil, reason
    end,
    addCustomFrame,
    function()
      Options:Navigate("fading-frames")
    end
  )
end

local function getCustomFramesCard()
  local rows = {
    {
      type = "button",
      label = "Pick a frame",
      tooltip = "Hides this window and lets you click the frame you want to fade. " ..
        "The mouse wheel switches between the frames under the cursor, right click or Esc cancels.",
      buttonText = "Pick",
      layout = true,
      onClick = startFramePicker
    },
    {
      type = "text",
      label = "Add by name",
      tooltip = "The global name of a frame, e.g. `MyAddonMainFrame`, or a path to a child frame like `BuffFrame.CollapseAndExpandButton`. " ..
        "Press Enter to add it.",
      placeholder = "Frame name",
      layout = true,
      get = function()
        return ""
      end,
      set = function(value)
        if value and strtrim(value) ~= "" then
          addCustomFrame(value)
        end
      end
    }
  }
  if customFrameError then
    rows[#rows + 1] = {type = "notice", label = customFrameError}
  end

  return {
    title = "Custom Frames",
    note = "Fade any other frame, e.g. one of another addon. Custom frames are saved in the profile.",
    rows = rows
  }
end

-------------------------------------------------------------------------------
-- Frame overview

-- Listed frames: total, enabled, enabled with the global settings.
local function countFrames()
  local total, enabled, global = 0, 0, 0
  for _, group in ipairs(getFrameGroups()) do
    for _, frameName in ipairs(group.frames) do
      local frameOptions = addon:GetProfileDB()[frameName]
      total = total + 1
      if frameOptions.Enabled then
        enabled = enabled + 1
        if frameOptions.UseGlobalOptions then
          global = global + 1
        end
      end
    end
  end
  return total, enabled, global
end

-- Filter of the frame list: "all", "on", "own" or "global".
local frameFilter = "all"

local function matchesFilter(frameName)
  local frameOptions = addon:GetProfileDB()[frameName]
  if frameFilter == "on" then
    return frameOptions.Enabled
  elseif frameFilter == "own" then
    return frameOptions.Enabled and not frameOptions.UseGlobalOptions
  elseif frameFilter == "global" then
    return frameOptions.Enabled and frameOptions.UseGlobalOptions
  end
  return true
end

local function getFilterCard()
  local total, enabled, global = countFrames()
  return {
    fullWidth = true,
    rows = {
      {
        type = "chips",
        values = {
          {value = "all", label = ("All  %d"):format(total)},
          {value = "on", label = ("Enabled  %d"):format(enabled)},
          {value = "own", label = ("Own settings  %d"):format(enabled - global)},
          {value = "global", label = ("Global settings  %d"):format(global)}
        },
        get = function()
          return frameFilter
        end,
        set = function(value)
          frameFilter = value
        end
      }
    }
  }
end

local function getFrameRow(frameName)
  return {
    type = "nav",
    label = getDisplayName(frameName),
    tooltip = getFrameDescription(frameName),
    dim = function()
      return not Options:GetValue(Info("Enabled", frameName))
    end,
    pill = function()
      return getFramePill(frameName)
    end,
    -- The alpha the frame has right now (without mouseover).
    meter = function()
      if not Options:GetValue(Info("Enabled", frameName)) or not Options:IsModuleOn("fading") then
        return nil
      end
      local _, alpha = MouseoverFrameFading:GetActiveCondition(frameName)
      return alpha
    end,
    toggle = {
      get = function()
        return Options:GetValue(Info("Enabled", frameName))
      end,
      set = function(value)
        setFrameEnabled(frameName, value)
      end
    },
    onClick = function()
      Options:Navigate("fading-frames", frameName)
    end
  }
end

-- Card of one group with a switch for all of its frames.
local function getGroupCard(group, rows)
  local enabled = 0
  for _, frameName in ipairs(group.frames) do
    if addon:GetProfileDB()[frameName].Enabled then
      enabled = enabled + 1
    end
  end
  return {
    title = group.name,
    note = ("%d of %d enabled"):format(enabled, #group.frames),
    tooltip = "The switch turns fading on or off for every frame of this group.",
    toggle = {
      get = function()
        return enabled == #group.frames
      end,
      set = function(value)
        for _, frameName in ipairs(group.frames) do
          if (not not addon:GetProfileDB()[frameName].Enabled) ~= value then
            setFrameEnabled(frameName, value)
          end
        end
      end
    },
    rows = rows
  }
end

local function getFramesOverview()
  local cards = getModuleCards()
  cards[#cards + 1] = getFilterCard()
  local customCard = getCustomFramesCard()
  cards[#cards + 1] = customCard

  for _, group in ipairs(getFrameGroups()) do
    local rows = {}
    for _, frameName in ipairs(group.frames) do
      if matchesFilter(frameName) then
        rows[#rows + 1] = getFrameRow(frameName)
      end
    end
    if group.custom then
      for _, row in ipairs(rows) do
        customCard.rows[#customCard.rows + 1] = row
      end
    elseif #rows > 0 then
      cards[#cards + 1] = getGroupCard(group, rows)
    end
  end

  local total, enabled, global = countFrames()
  local subtitle = ("%d of %d frames enabled, %d of them use the global settings"):format(enabled, total, global)
  return "Frames", subtitle, cards
end

-------------------------------------------------------------------------------
-- Frame links

local function resetAllFrameLinks(profile, frameTable)
  for frameName, _ in pairs(frameTable) do
    if profile[frameName .. "LinkedFrames"] then
      profile[frameName .. "LinkedFrames"] = {}
    end
  end
end

-- "Action Bar 1, Action Bar 2 +3" for the links overview.
local LINK_NAMES_SHOWN = 2

local function getLinkSummary(frameName)
  local names = {}
  for linkedName, linked in pairs(addon:GetProfileDB()[frameName .. "LinkedFrames"] or {}) do
    if linked and linkedName ~= frameName and type(addon:GetProfileDB()[linkedName]) == "table" then
      names[#names + 1] = getDisplayName(linkedName)
    end
  end
  if #names == 0 then
    return OFF_COLOR .. "None|r"
  end
  table.sort(names)
  local shown = {}
  for i = 1, math.min(LINK_NAMES_SHOWN, #names) do
    shown[i] = names[i]
  end
  local text = table.concat(shown, ", ")
  if #names > LINK_NAMES_SHOWN then
    text = text .. "  +" .. (#names - LINK_NAMES_SHOWN)
  end
  return CUSTOM_COLOR .. text .. "|r"
end

local linksDescription =
  "You can specify if frames should be faded together if you mouseover one of them. Each link will act like you mouseover all of the frames at the same time.\n\n" ..
  "The linked frames will only be faded if those frames are enabled. Each link is automatically synchronized with all other frames."

local function getLinksOverview()
  local cards = getModuleCards()
  cards[#cards + 1] = {
    title = "Frame Links",
    rows = {
      {type = "description", label = linksDescription},
      {
        type = "button",
        label = "Reset all links",
        buttonText = "Reset",
        layout = true,
        onClick = function()
          resetAllFrameLinks(addon:GetProfileDB(), addon:GetFrameTable())
        end
      }
    }
  }

  for _, group in ipairs(getFrameGroups()) do
    local rows = {}
    for _, frameName in ipairs(group.frames) do
      rows[#rows + 1] = {
        type = "nav",
        label = getDisplayName(frameName),
        tooltip = getFrameDescription(frameName),
        value = function()
          return getLinkSummary(frameName)
        end,
        valueWidth = 190,
        onClick = function()
          Options:Navigate("fading-links", frameName)
        end
      }
    end
    cards[#cards + 1] = {title = group.name, rows = rows}
  end
  return "Frame Links", "Frames that fade in together on mouseover", cards
end

local function getLinkDetail(frameName)
  local displayName = getDisplayName(frameName)
  local info = Info(frameName .. "LinkedFrames", frameName)
  local cards = {
    {
      title = displayName,
      note = getFrameDescription(frameName),
      rows = {
        {type = "description", label = "Mouseover on this frame also shows the frames checked here, and the other way round."},
        {
          type = "button",
          label = "Reset " .. displayName .. " links",
          buttonText = "Reset",
          layout = true,
          onClick = function()
            local profile = addon:GetProfileDB()
            local currentFrameLinks = profile[frameName .. "LinkedFrames"] or {}
            for k, _ in pairs(currentFrameLinks) do
              profile[k .. "LinkedFrames"] = {}
            end
            profile[frameName .. "LinkedFrames"] = {}
          end
        }
      }
    }
  }

  for _, group in ipairs(getFrameGroups(frameName)) do
    local rows = {}
    for _, otherFrameName in ipairs(group.frames) do
      rows[#rows + 1] = {
        type = "checkbox",
        label = getDisplayName(otherFrameName),
        get = function()
          return MouseoverFrameFading:GetMultiselectValue(info, otherFrameName)
        end,
        set = function(value)
          MouseoverFrameFading:SetMultiselectValue(info, otherFrameName, value)
        end
      }
    end
    cards[#cards + 1] = {title = group.name, rows = rows}
  end
  return displayName, "Frame Links  ·  `" .. frameName .. "`", cards
end

-------------------------------------------------------------------------------
-- Pages

Options:RegisterPage(
  {
    id = "fading-global",
    section = SECTION,
    label = "Global Settings",
    order = 20,
    searchable = true,
    status = function()
      return Options:IsModuleOn("fading")
    end,
    build = function()
      local cards = getModuleCards()
      for _, card in ipairs(getFrameSettingsCards(GLOBAL)) do
        cards[#cards + 1] = card
      end
      return "Global Settings", "Used by every frame with {Use global options} turned on", cards
    end
  }
)

Options:RegisterPage(
  {
    id = "fading-frames",
    section = SECTION,
    label = "Frames",
    order = 21,
    searchable = true,
    badge = function()
      local total, enabled = countFrames()
      return enabled .. "/" .. total
    end,
    build = function(frameName)
      local profile = addon:GetProfileDB()
      if frameName and type(profile[frameName]) == "table" then
        return getDisplayName(frameName), "Frame Fading  ·  `" .. frameName .. "`", getFrameSettingsCards(frameName)
      end
      return getFramesOverview()
    end
  }
)

Options:RegisterPage(
  {
    id = "fading-links",
    section = SECTION,
    label = "Frame Links",
    order = 22,
    searchable = true,
    build = function(frameName)
      local profile = addon:GetProfileDB()
      if frameName and type(profile[frameName]) == "table" then
        return getLinkDetail(frameName)
      end
      return getLinksOverview()
    end
  }
)

-------------------------------------------------------------------------------
-- Public API

function MouseoverFrameFading:CopyFrom(info, value)
  local fromFrameOptions = addon:GetProfileDB()[value]

  if value == "Global" then
    fromFrameOptions = addon:GetProfileDB()["*Global*"]
  end

  -- A frame with the global settings: copy what it actually uses.
  if fromFrameOptions and fromFrameOptions.UseGlobalOptions then
    fromFrameOptions = addon:GetProfileDB()["*Global*"]
  end

  if fromFrameOptions then
    local toFrameOptions = addon:GetProfileDB()[info.arg]
    local copy = addon:tClone(fromFrameOptions)
    -- Only the fade settings are copied, not what the frame is.
    copy.displayName = toFrameOptions.displayName
    copy.description = toFrameOptions.description
    copy.Custom = toFrameOptions.Custom
    copy.Enabled = toFrameOptions.Enabled
    copy.Hidden = toFrameOptions.Hidden
    copy.KeepPinsVisible = toFrameOptions.KeepPinsVisible
    copy.UseGlobalOptions = false
    addon:GetProfileDB()[info.arg] = copy
    MouseoverFrameFading:RefreshFrameAlphas()
  end
end

function MouseoverFrameFading:GetFadeSliderValue(info)
  return (Options:GetValue(info) or 1) * 100
end

function MouseoverFrameFading:SetFadeSliderValue(info, value)
  local normalizedValue = (value or 1) / 100
  Options:SetValue(info, normalizedValue)
  MouseoverFrameFading:RefreshFrameAlphas()
end

-- Takes a frame out of its link group; the other frames stay linked.
local function unlinkFrame(profile, frameName, otherFrameName)
  local groups = {profile[frameName .. "LinkedFrames"] or {}, profile[otherFrameName .. "LinkedFrames"] or {}}
  profile[frameName .. "LinkedFrames"] = {}
  for _, group in ipairs(groups) do
    group[frameName] = nil
    for linkedName in pairs(group) do
      local links = profile[linkedName .. "LinkedFrames"]
      if links then
        links[frameName] = nil
      end
    end
  end
end

function MouseoverFrameFading:SetMultiselectValue(info, selectedValue, value)
  if not value then
    unlinkFrame(addon:GetProfileDB(), selectedValue, info.arg)
    return
  end

  if not addon:GetProfileDB()[info[#info]] then
    addon:GetProfileDB()[info[#info]] = {}
  end

  if not addon:GetProfileDB()[selectedValue .. "LinkedFrames"] then
    addon:GetProfileDB()[selectedValue .. "LinkedFrames"] = {}
  end

  addon:GetProfileDB()[info[#info]][selectedValue] = value

  local currentLinkedFrames = addon:GetProfileDB()[info.arg .. "LinkedFrames"]

  -- sync options to selected frames
  for k, _ in pairs(currentLinkedFrames) do
    addon:GetProfileDB()[k .. "LinkedFrames"] = currentLinkedFrames
    addon:GetProfileDB()[k .. "LinkedFrames"][info.arg] = true
  end
end

function MouseoverFrameFading:GetMultiselectValue(info, value)
  if addon:GetProfileDB()[info[#info]] then
    return addon:GetProfileDB()[info[#info]][value]
  end
end

function MouseoverFrameFading:GetUpdateTickerValue(info)
  return Options:GetValue(info) or 1
end

function MouseoverFrameFading:SetUpdateTickerValue(info, value)
  local interval = (value or 0.1)
  Options:SetValue(info, interval)
  addon:RefreshUpdateTicker(interval)
end

function MouseoverFrameFading:GetValue(info)
  return Options:GetValue(info)
end

function MouseoverFrameFading:SetValue(info, value)
  Options:SetValue(info, value)

  MouseoverFrameFading:RefreshFrameAlphas()
end

