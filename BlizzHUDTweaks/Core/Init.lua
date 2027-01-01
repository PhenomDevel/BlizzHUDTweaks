-- luacheck: read globals BlizzHUDTweaksDB C_SwingTimer SwingTimerMainHandFrame SwingTimerOffHandFrame SwingTimerRangedFrame WorldFrame
-- luacheck: read globals GeneralDockManager ChatFrame1 CHAT_FRAMES GamepadMainActionBarFrame
-- luacheck: read globals MultiCastActionBarFrame MultiCastFlyoutFrame
local _, BlizzHUDTweaks = ...
local addon = LibStub("AceAddon-3.0"):NewAddon("BlizzHUDTweaks", "AceConsole-3.0")

local EventHandler = addon:NewModule("EventHandler", "AceEvent-3.0")
local Options = addon:NewModule("Options")
local MouseoverFrameFading = addon:NewModule("MouseoverFrameFading")
local Miscellaneous = addon:NewModule("Miscellaneous")
addon:NewModule("Tooltip")
addon:NewModule("Profiles")
local LibDBIcon = LibStub:GetLibrary("LibDBIcon-1.0", true)

local function getBlizzHUDTweaksLibDbIconData(db)
  local LibDataBroker = LibStub:GetLibrary("LibDataBroker-1.1", true)
  if LibDBIcon and LibDataBroker then
    return LibDataBroker:NewDataObject(
      "BlizzHUDTweaks",
      {
        type = "data source",
        text = "BlizzHUDTweaks",
        icon = "Interface\\AddOns\\BlizzHUDTweaks\\Media\\Logo.blp",
        OnClick = function(_, button)
          if button == "LeftButton" then
            Options:Toggle()
          elseif button == "RightButton" then
            -- The whole addon only with Shift: turning it off needs a /reload
            -- to restore everything, so a plain right click must not do it.
            if IsShiftKeyDown() then
              if addon:IsEnabled() then
                addon:Disable()
              else
                addon:Enable()
              end
              local state = addon:IsEnabled() and "|cff8fe3a8on|r" or "|cff8f8f94off|r"
              BlizzHUDTweaks.Toast:Show("BlizzHUDTweaks " .. state)
            else
              MouseoverFrameFading:Toggle()
            end
            Options:Refresh()
          elseif button == "MiddleButton" then
            db.global.minimap.hide = true
            LibDBIcon:Hide("BlizzHUDTweaks")
            addon:Print("Minimap icon is now hidden. If you want to show it again use /bht minimap")
          end
        end,
        OnEnter = function()
          local function State(on)
            return on and "|cff8fe3a8On|r" or "|cff8f8f94Off|r"
          end
          GameTooltip:SetOwner(UIParent, "ANCHOR_CURSOR")
          GameTooltip:AddDoubleLine("|cFF69CCF0BlizzHUDTweaks|r", "v" .. db.global.version)
          GameTooltip:AddDoubleLine("Addon", State(addon:IsEnabled()), 1, 1, 1)
          GameTooltip:AddDoubleLine("Frame Fading", State(addon:IsEnabled() and MouseoverFrameFading:IsEnabled()), 1, 1, 1)
          GameTooltip:AddDoubleLine("Profile", db:GetCurrentProfile(), 1, 1, 1, 1, 1, 1)
          GameTooltip:AddLine(" ")
          GameTooltip:AddDoubleLine("|cFFdcabffLeft-Click|r", "Open Options")
          GameTooltip:AddDoubleLine("|cFFdcabffRight-Click|r", "Toggle Frame Fading")
          GameTooltip:AddDoubleLine("|cFFdcabffShift-Right-Click|r", "Toggle Addon")
          GameTooltip:AddDoubleLine("|cFFdcabffMiddle-Click|r", "Hide minimap icon")
          GameTooltip:Show()
        end,
        OnLeave = function()
          GameTooltip:Hide()
        end
      }
    )
  end
end

local defaultConfig = {
  ["global"] = {
    ["version"] = "@project-version@",
    ["minimap"] = {
      ["hide"] = false
    }
  },
  ["profile"] = {
    ["GlobalOptionsMouseoverFrameFadingEnabled"] = true,
    ["GlobalOptionsClassResourceEnabled"] = true,
    ["GlobalOptionsMiscellaneousEnabled"] = true,
    -- Chat flash channels (Miscellaneous), on unless turned off.
    ["MiscellaneousChatFlashWhisper"] = true,
    ["MiscellaneousChatFlashParty"] = true,
    ["MiscellaneousChatFlashRaid"] = true,
    ["MiscellaneousChatFlashGuild"] = true,
    ["Enabled"] = true,
    ["*Global*"] = {
      displayName = "! |T134063:16:16:0:0:64:64:6:58:6:58|t|cFFa0a832 Global Settings|r",
      description = "You can set global values which can be activated for each frame."
    },
    ["PlayerFrame"] = {
      displayName = "Player Frame"
    },
    ["TargetFrame"] = {
      displayName = "Target Frame"
    },
    ["TargetFrameToT"] = {
      displayName = "Target of Target Frame"
    },
    ["FocusFrame"] = {
      displayName = "Focus Frame"
    },
    ["ActionBar1"] = {
      displayName = "Action Bar 1"
    },
    ["ActionBar2"] = {
      displayName = "Action Bar 2"
    },
    ["ActionBar3"] = {
      displayName = "Action Bar 3"
    },
    ["ActionBar4"] = {
      displayName = "Action Bar 4"
    },
    ["ActionBar5"] = {
      displayName = "Action Bar 5"
    },
    ["ActionBar6"] = {
      displayName = "Action Bar 6"
    },
    ["ActionBar7"] = {
      displayName = "Action Bar 7"
    },
    ["ActionBar8"] = {
      displayName = "Action Bar 8"
    },
    ["PetActionBar"] = {
      displayName = "Pet Action Bar"
    },
    ["StanceBar"] = {
      displayName = "Stance Bar"
    },
    ["TotemBar"] = {
      displayName = "Totem Bar"
    },
    ["MicroButtonAndBagsBar"] = nil,
    ["ObjectiveTrackerFrame"] = {
      displayName = "Objective Tracker"
    },
    ["BuffFrame"] = {
      displayName = "Buff Frame"
    },
    ["DebuffFrame"] = {
      displayName = "Debuff Frame"
    },
    ["ZoneAbilityFrame"] = {
      displayName = "Zone Ability Frame"
    },
    ["MinimapCluster"] = {
      displayName = "Minimap",
      -- Keep the Minimap shown at 0% so its pins stay visible (see
      -- MouseoverFrameFading:SyncMinimapVisibility).
      KeepPinsVisible = false
    },
    ["MainStatusTrackingBarContainer"] = {
      displayName = "Experience Bar"
    },
    ["SecondaryStatusTrackingBarContainer"] = {
      displayName = "Reputation Bar"
    },
    ["PlayerCastingBarFrame"] = {
      displayName = "Player Cast Bar"
    },
    ["ExtraActionButtonFrame"] = {
      displayName = "Extra Action Button"
    },
    ["PetFrame"] = {
      displayName = "Pet Frame"
    },
    ["QueueStatusButton"] = {
      displayName = "Queue Status Eye"
    },
    ["DurabilityFrame"] = {
      displayName = "Durability Frame"
    },
    ["VehicleSeatIndicator"] = {
      displayName = "Vehicle Seats Frame"
    },
    ["PartyFrame"] = {
      displayName = "Party Frame"
    },
    ["CompactRaidFrameContainer"] = {
      displayName = "Raid Frame"
    },
    ["MainMenuBarVehicleLeaveButton"] = {
      displayName = "Vehicle Leave Button"
    },
    ["FocusFrameToT"] = {
      displayName = "Target of Focus Target"
    },
    ["UIWidgetPowerBarContainerFrame"] = {
      displayName = "Encounter Bar"
    },
    ["BuffFrame.CollapseAndExpandButton"] = {
      displayName = "BuffFrame Collapse Button"
    },
    ["BagsBar"] = {
      displayName = "Bag Bar"
    },
    ["MicroMenu"] = {
      displayName = "MicroMenu"
    },
    ["BuffIconCooldownViewer"] = {
      displayName = "Cooldown Manager Tracked Buffs"
    },
    ["EssentialCooldownViewer"] = {
      displayName = "Cooldown Manager Essential Cooldowns"
    },
    ["UtilityCooldownViewer"] = {
      displayName = "Cooldown Manager Utility Cooldowns"
    },
    ["BuffBarCooldownViewer"] = {
      displayName = "Cooldown Manager Tracked Bars"
    },
    ["ExternalDefensivesFrame"] = {
      displayName = "External Defensives Frame"
    },
    ["PersonalResourceDisplayFrame"] = {
      displayName = "Personal Resource Display Frame"
    },
    ["DamageMeterSessionWindow1"] = {
      displayName = "Damage Meter Frame 1",
    },
    ["DamageMeterSessionWindow2"] = {
      displayName = "Damage Meter Frame 2",
    },
    ["DamageMeterSessionWindow3"] = {
      displayName = "Damage Meter Frame 3",
    },
    ["SwingTimerMainHandFrame"] = {
      displayName = "Swing Timer Main Hand"
    },
    ["SwingTimerOffHandFrame"] = {
      displayName = "Swing Timer Off Hand"
    },
    ["SwingTimerRangedFrame"] = {
      displayName = "Swing Timer Ranged"
    },
    ["ChatFrame"] = {
      displayName = "Chat Frame"
    },
    ["GamepadMainActionBarFrame"] = {
      displayName = "Gamepad Action Bars"
    }
  }
}

local frameMapping = {
  ["PlayerFrame"] = {mainFrame = PlayerFrame},
  ["TargetFrame"] = {mainFrame = TargetFrame},
  ["TargetFrameToT"] = {mainFrame = TargetFrameToT},
  ["FocusFrame"] = {mainFrame = FocusFrame},
  ["ActionBar1"] = {mainFrame = MainActionBar},
  ["ActionBar2"] = {mainFrame = MultiBarBottomLeft},
  ["ActionBar3"] = {mainFrame = MultiBarBottomRight},
  ["ActionBar4"] = {mainFrame = MultiBarRight},
  ["ActionBar5"] = {mainFrame = MultiBarLeft},
  ["ActionBar6"] = {mainFrame = MultiBar5},
  ["ActionBar7"] = {mainFrame = MultiBar6},
  ["ActionBar8"] = {mainFrame = MultiBar7},
  ["PetActionBar"] = {mainFrame = PetActionBar},
  ["StanceBar"] = {mainFrame = StanceBar},
  -- Shaman totems: WoW: Forever has the totem action bar (MultiCastActionBarFrame,
  -- an Edit Mode system), Retail shows the active totems in TotemFrame below
  -- the player frame. Only one of the two exists per client.
  ["TotemBar"] = {
    mainFrame = MultiCastActionBarFrame or TotemFrame,
    -- The totem flyout opens above the bar, outside of its bounds.
    isMouseover = function()
      return MultiCastFlyoutFrame ~= nil and MultiCastFlyoutFrame:IsVisible() and MultiCastFlyoutFrame:IsMouseOver()
    end
  },
  ["ObjectiveTrackerFrame"] = {mainFrame = ObjectiveTrackerFrame},
  ["BuffFrame"] = {mainFrame = BuffFrame},
  ["DebuffFrame"] = {mainFrame = DebuffFrame},
  ["ZoneAbilityFrame"] = {mainFrame = ZoneAbilityFrame},
  ["MinimapCluster"] = {mainFrame = MinimapCluster},
  ["MainStatusTrackingBarContainer"] = {mainFrame = MainStatusTrackingBarContainer},
  ["SecondaryStatusTrackingBarContainer"] = {mainFrame = SecondaryStatusTrackingBarContainer},
  ["PlayerCastingBarFrame"] = {mainFrame = PlayerCastingBarFrame},
  ["ExtraActionButtonFrame"] = {mainFrame = ExtraAbilityContainer},
  ["PetFrame"] = {mainFrame = PetFrame},
  ["QueueStatusButton"] = {mainFrame = QueueStatusButton},
  ["DurabilityFrame"] = {mainFrame = DurabilityFrame},
  ["VehicleSeatIndicator"] = {mainFrame = VehicleSeatIndicator},
  ["PartyFrame"] = {mainFrame = PartyFrame},
  ["CompactRaidFrameContainer"] = {mainFrame = CompactRaidFrameContainer},
  ["MainMenuBarVehicleLeaveButton"] = {mainFrame = MainMenuBarVehicleLeaveButton},
  ["FocusFrameToT"] = {mainFrame = FocusFrameToT},
  ["UIWidgetPowerBarContainerFrame"] = {mainFrame = UIWidgetPowerBarContainerFrame},
  ["BuffFrame.CollapseAndExpandButton"] = {mainFrame = BuffFrame.CollapseAndExpandButton},
  ["BagsBar"] = {mainFrame = BagsBar},
  ["MicroMenu"] = {mainFrame = MicroMenu},
  ["BuffIconCooldownViewer"] = {mainFrame = BuffIconCooldownViewer},
  ["EssentialCooldownViewer"] = {mainFrame = EssentialCooldownViewer},
  ["UtilityCooldownViewer"] = {mainFrame = UtilityCooldownViewer},
  ["BuffBarCooldownViewer"] = {mainFrame = BuffBarCooldownViewer},
  ["ExternalDefensivesFrame"] = {mainFrame = ExternalDefensivesFrame},
  ["PersonalResourceDisplayFrame"] = {mainFrame = PersonalResourceDisplayFrame},
  -- Blizzard creates the damage meter windows on demand (CreateFrame in
  -- DamageMeterMixin:SetupSessionWindow), e.g. when a second window is opened
  -- or when the saved windows are restored after this file loaded, so they
  -- are resolved later by name.
  ["DamageMeterSessionWindow1"] = {mainFrame = DamageMeterSessionWindow1, lookup = "DamageMeterSessionWindow1"},
  ["DamageMeterSessionWindow2"] = {mainFrame = DamageMeterSessionWindow2, lookup = "DamageMeterSessionWindow2"},
  ["DamageMeterSessionWindow3"] = {mainFrame = DamageMeterSessionWindow3, lookup = "DamageMeterSessionWindow3"},
  -- WoW: Forever only. `lookup` resolves the frame later if it does not exist
  -- yet when this file loads (see resolvePendingFrames).
  ["SwingTimerMainHandFrame"] = {mainFrame = SwingTimerMainHandFrame, lookup = "SwingTimerMainHandFrame"},
  ["SwingTimerOffHandFrame"] = {mainFrame = SwingTimerOffHandFrame, lookup = "SwingTimerOffHandFrame"},
  ["SwingTimerRangedFrame"] = {mainFrame = SwingTimerRangedFrame, lookup = "SwingTimerRangedFrame"},
  -- WoW: Forever only: the gamepad HUD (four action bars), shown in gamepad mode.
  ["GamepadMainActionBarFrame"] = {mainFrame = GamepadMainActionBarFrame, lookup = "GamepadMainActionBarFrame"}
}

local swingTimerFrames = {"SwingTimerMainHandFrame", "SwingTimerOffHandFrame", "SwingTimerRangedFrame"}
local gamepadFrames = {"GamepadMainActionBarFrame"}

-------------------------------------------------------------------------------
-- Chat frame
--
-- The chat is not one frame: every chat window (ChatFrame1, 2, ... and the
-- temporary whisper windows) is shown and hidden when the tab changes. So the
-- dock (GeneralDockManager, always shown, holds the docked tabs) is the main
-- frame and the chat windows plus the buttons around them are sub frames.
-- Blizzard fades the tabs and the chat background itself (UIFrameFade); those
-- are never touched here, only the alpha of their parents, so both fades
-- simply multiply.

-- Buttons next to the chat that are not children of a chat window (each one
-- is skipped if it is, so it is not faded twice).
local chatExtraFrameNames = {
  "ChatFrameMenuButton",
  "ChatFrameChannelButton",
  "ChatFrameToggleVoiceDeafenButton",
  "ChatFrameToggleVoiceMuteButton",
  "QuickJoinToastButton"
}

local chatMapping

local function isChatFadingActive()
  local profile = addon.db and addon.db.profile
  local chatOptions = profile and profile["ChatFrame"]
  return chatOptions and chatOptions.Enabled and addon:IsEnabled() and MouseoverFrameFading:IsEnabled()
end

-- A chat window that is shown (e.g. after switching tabs) takes the current
-- alpha of the dock, otherwise it would stay at full alpha until the next fade.
local function syncChatSubFrameAlpha(frame)
  local dock = chatMapping.mainFrame
  if dock and isChatFadingActive() then
    local alpha = dock:GetAlpha()
    if not (issecretvalue and issecretvalue(alpha)) then
      frame:SetAlpha(alpha)
    end
  end
end

local function isChatSubFrameCandidate(frame, known)
  if not frame or (frame.IsForbidden and frame:IsForbidden()) then
    return false
  end
  local parent = frame:GetParent()
  while parent do
    if known[parent] then
      return false
    end
    parent = parent:GetParent()
  end
  return true
end

local function addChatSubFrame(frame)
  if not chatMapping.knownSubFrames[frame] then
    chatMapping.knownSubFrames[frame] = true
    tinsert(chatMapping.subFrames, frame)
    frame:HookScript("OnShow", syncChatSubFrameAlpha)
    if frame:IsShown() then
      syncChatSubFrameAlpha(frame)
    end
  end
end

-- New chat windows can show up at any time (whispers in their own window),
-- so this runs with the regular frame lookup (at most once per second).
local function refreshChatFrames()
  if not CHAT_FRAMES then
    return
  end
  local known = chatMapping.knownSubFrames
  if chatMapping.mainFrame then
    known[chatMapping.mainFrame] = true
  end

  for _, frameName in ipairs(CHAT_FRAMES) do
    local frame = _G[frameName]
    if frame and not known[frame] and isChatSubFrameCandidate(frame, known) then
      addChatSubFrame(frame)
    end
  end

  for _, frameName in ipairs(chatExtraFrameNames) do
    local frame = _G[frameName]
    if frame and not known[frame] and isChatSubFrameCandidate(frame, known) then
      addChatSubFrame(frame)
    end
  end
end

-- Chat frames can return secret booleans (e.g. EditBox:HasFocus() during chat
-- messaging lockdown). A boolean test on a secret value errors and taints, so
-- treat any secret result as false.
local function isTrue(value)
  if issecretvalue and issecretvalue(value) then
    return false
  end
  return value and true or false
end

local function isShownAndMouseOver(frame)
  return frame and isTrue(frame:IsVisible()) and isTrue(frame:IsMouseOver())
end

-- The active chat edit box as tracked by Blizzard's Lua (a plain frame
-- reference, never secret). Retail: ChatFrameUtil.GetActiveWindow, older
-- clients: ChatEdit_GetActiveWindow.
local function getActiveChatEditBox()
  local getActive = (ChatFrameUtil and ChatFrameUtil.GetActiveWindow) or ChatEdit_GetActiveWindow
  if not getActive then
    return nil
  end
  local editBox = getActive()
  if issecretvalue and issecretvalue(editBox) then
    return nil
  end
  return editBox
end

local function isChatEditBoxFocused(editBox, activeEditBox)
  if not editBox then
    return false
  end
  if activeEditBox and activeEditBox == editBox then
    return true
  end
  return isTrue(editBox:HasFocus())
end

-- Mouseover over any shown chat window (incl. its button bar and scroll bar)
-- or a focused chat edit box counts as mouseover of the chat.
local function isChatMouseover(mapping)
  local activeEditBox = getActiveChatEditBox()
  for _, frame in ipairs(mapping.subFrames) do
    if isTrue(frame:IsVisible()) then
      if isTrue(frame:IsMouseOver()) then
        return true
      end
      if isShownAndMouseOver(frame.buttonFrame) or isShownAndMouseOver(frame.ScrollBar) then
        return true
      end
      if isChatEditBoxFocused(frame.editBox, activeEditBox) then
        return true
      end
    end
  end
  return false
end

chatMapping = {
  mainFrame = GeneralDockManager,
  lookup = "GeneralDockManager",
  -- Edit Mode selects ChatFrame1, not the dock (see UI/EditModePanel.lua).
  editModeFrame = ChatFrame1,
  subFrames = {},
  knownSubFrames = {},
  refresh = refreshChatFrames,
  isMouseover = isChatMouseover
}
frameMapping["ChatFrame"] = chatMapping

local function setFrameDefaultOptions(frameOptions)
  frameOptions["Enabled"] = true
  frameOptions["MouseOverInCombat"] = true
  frameOptions["FadeDuration"] = 0.25

  frameOptions["FadeInCombat"] = true
  frameOptions["InCombatAlpha"] = 1

  frameOptions["FadeInInstancedArea"] = false
  frameOptions["InstancedAreaAlpha"] = 1

  frameOptions["FadeOutOfCombat"] = true
  frameOptions["OutOfCombatAlpha"] = 0.6
  frameOptions["OutOfCombatFadeDelay"] = 0

  frameOptions["FadeInRestedArea"] = false
  frameOptions["RestedAreaAlpha"] = 0.3

  frameOptions["FadeWhileMounted"] = false
  frameOptions["MountedAlpha"] = 0
  frameOptions["MountedIncludeTravelForm"] = false

  frameOptions["FadeWhileRecovering"] = false
  frameOptions["RecoveringAlpha"] = 1

  frameOptions["TreatTargetLikeInCombat"] = false
  frameOptions["TreatTargetLikeInCombatTargetType"] = "both"
  frameOptions["MouseOverFadeEnabled"] = true
  frameOptions["MouseOverFadeDelay"] = 0
  frameOptions["MouseOverAlpha"] = 1
end

do
  defaultConfig.profile["Enabled"] = true

  for frameName, frameOptions in pairs(defaultConfig.profile) do
    if type(frameOptions) == "table" then
      setFrameDefaultOptions(frameOptions)

      if frameName ~= "*Global*" then
        frameOptions["UseGlobalOptions"] = true
      else
        frameOptions["UpdateInterval"] = 0.2
      end

      if tContains({"MinimapCluster", "BuffFrame", "DebuffFrame", "ObjectiveTrackerFrame"}, frameName) then
        frameOptions["UseGlobalOptions"] = false
        frameOptions["FadeOutOfCombat"] = false
      end
    end
  end
end

local function ensureFrameOptions(profile, addonName, frames)
  for _, frameOptions in ipairs(frames) do
    if not profile[frameOptions.name] then
      profile[frameOptions.name] = {
        displayName = frameOptions.name .. " (" .. addonName .. ")",
        description = "This frame is added because you have `" .. addonName .. "` loaded",
        Enabled = true
      }
    end
  end
end

local function showFrameOptions(profile, frames)
  if frames then
    for _, frameOptions in ipairs(frames) do
      if profile[frameOptions.name] then
        profile[frameOptions.name]["Hidden"] = false
      end
    end
  end
end

local function hideFrameOptions(profile, frames)
  if frames then
    for _, frameOptions in ipairs(frames) do
      if profile[frameOptions.name] then
        profile[frameOptions.name]["Hidden"] = true
      end
    end
  end
end

local additionalAddonFrames = {
  ["EditModeExpanded"] = {
    frames = {
      {
        name = "MicroButtonAndBagsBarMovable",
        frame = MicroButtonAndBagsBarMovable
      },
      {
        name = "EditModeExpandedBackpackBar",
        frame = EditModeExpandedBackpackBar
      }
    },
    hideDefaultFrames = {
      "MicroButtonAndBagsBar"
    }
  },
  ["WorldQuestTracker"] = {
    frames = {
      {
        name = "WorldQuestTrackerScreenPanel",
        frame = WorldQuestTrackerScreenPanel
      }
    },
    hideDefaultFrames = {}
  }
}

local function updateFramesForLoadedAddons(profile)
  for addonName, options in pairs(additionalAddonFrames) do
    local _, _, _, enabled = C_AddOns.GetAddOnInfo(addonName)

    if enabled then
      if options.frames then
        ensureFrameOptions(profile, addonName, options.frames)

        for _, frameOptions in ipairs(options.frames) do
          frameMapping[frameOptions.name] = {mainFrame = frameOptions.frame}
          if profile[frameOptions.name] then
            profile[frameOptions.name]["Hidden"] = false
          end
        end

        for _, defaultFrameName in ipairs(options.hideDefaultFrames) do
          hideFrameOptions(profile, {{name = defaultFrameName}})
        end
      end
    else
      for _, defaultFrameName in ipairs(options.hideDefaultFrames) do
        showFrameOptions(profile, {{name = defaultFrameName}})
      end

      hideFrameOptions(profile, options.frames)
    end
  end
end

local function setFramesHidden(profile, frameNames, hidden)
  for _, frameName in ipairs(frameNames) do
    if profile[frameName] then
      profile[frameName]["Hidden"] = hidden
    end
  end
end

-- The swing timer and the gamepad HUD only exist in WoW: Forever, hide their
-- frames elsewhere.
local function updateForeverOnlyFrames(profile)
  setFramesHidden(profile, swingTimerFrames, not (C_SwingTimer ~= nil or SwingTimerMainHandFrame ~= nil))
  setFramesHidden(profile, gamepadFrames, addon:HasHousing())
end

-------------------------------------------------------------------------------
-- Frame lookup

-- Resolves a frame by its global name or a path like "BuffFrame.CollapseAndExpandButton".
-- Returns nil if there is no such frame (yet) or it is forbidden.
local function resolveFramePath(path)
  local object = _G
  for part in string.gmatch(path, "[^%.]+") do
    if type(object) ~= "table" then
      return nil
    end
    object = object[part]
  end

  if object ~= _G and type(object) == "table" and type(object.GetObjectType) == "function" then
    if object.IsForbidden and object:IsForbidden() then
      return nil
    end
    return object
  end
end

-- Frames that did not exist when they were mapped (e.g. created by another
-- addon or on demand) are looked up again at most once per second.
local RESOLVE_INTERVAL = 1
local nextResolve = 0

local function resolvePendingFrames()
  for _, frameMappingOptions in pairs(frameMapping) do
    if not frameMappingOptions.mainFrame and frameMappingOptions.lookup then
      frameMappingOptions.mainFrame = resolveFramePath(frameMappingOptions.lookup)
    end
    if frameMappingOptions.refresh then
      frameMappingOptions.refresh(frameMappingOptions)
    end
  end
end

-------------------------------------------------------------------------------
-- Custom frames
--
-- Any named frame can be added with the frame picker or by name. A custom
-- frame is a normal frame entry in the profile (marked with `Custom`), its
-- key is the frame name or path, so it is exported with the profile.

local CUSTOM_DESCRIPTION = "Custom frame, added with the frame picker or by name."
local LINKED_FRAMES_SUFFIX = "LinkedFrames"

-- Names in frameMapping that belong to the custom frames of the current profile.
local customFrameNames = {}

-- Frame name -> display name of all visible frames, see addon:GetFrameTable().
local frameTable

local function loadCustomFrames(profile)
  for frameName in pairs(customFrameNames) do
    addon:ResetFrameByMappingOptions(frameMapping[frameName])
    frameMapping[frameName] = nil
    customFrameNames[frameName] = nil
  end

  for frameName, frameOptions in pairs(profile) do
    if type(frameOptions) == "table" and frameOptions.Custom and not frameMapping[frameName] then
      frameMapping[frameName] = {mainFrame = resolveFramePath(frameName), lookup = frameName}
      customFrameNames[frameName] = true
    end
  end
end

-- Unlinking frames used to store `false` instead of removing the link, so the
-- frames stayed linked. Removes these entries; a frame that is `false` in its
-- own table was the one that got unlinked and loses its other links.
local function cleanupFrameLinks(profile)
  local cleaned = {}
  for key, links in pairs(profile) do
    if type(key) == "string" and type(links) == "table" and key:sub(-#LINKED_FRAMES_SUFFIX) == LINKED_FRAMES_SUFFIX then
      local frameName = key:sub(1, -#LINKED_FRAMES_SUFFIX - 1)
      cleaned[key] = {}
      if links[frameName] ~= false then
        for linkedName, linked in pairs(links) do
          if linked then
            cleaned[key][linkedName] = true
          end
        end
      end
    end
  end
  for key, links in pairs(cleaned) do
    profile[key] = links
  end
end

local function cleanupNonsense(profile)
  -- Make durabilityFrame and VehicleFrame accessable everytime not only when EME is loaded
  showFrameOptions(profile, {{name = "DurabilityFrame"}, {name = "VehicleSeatIndicator"}})
  profile["DuarbilityFrame"] = nil
  profile["FloatingChatFrame"] = nil
  profile["DurabilityFrame"].description = nil
  profile["DurabilityFrame"].displayName = "Durability Frame"
  profile["VehicleSeatIndicator"].description = nil
  profile["VehicleSeatIndicator"].displayName = "Vehicle Seat Frame"
end

-------------------------------------------------------------------------------
-- Public API

function addon:GetFrameMapping()
  local now = GetTime()
  if now >= nextResolve then
    nextResolve = now + RESOLVE_INTERVAL
    resolvePendingFrames()
  end
  return frameMapping
end

function addon:ResolveFramePath(path)
  return resolveFramePath(path)
end

function addon:IsCustomFrame(frameName)
  local frameOptions = self.db.profile[frameName]
  return type(frameOptions) == "table" and frameOptions.Custom or false
end

-- Returns the frame if `frameName` can be added as a custom frame, otherwise
-- nil and the reason.
function addon:ValidateCustomFrame(frameName)
  frameName = frameName and strtrim(frameName) or ""
  if frameName == "" then
    return nil, "Enter the name of a frame."
  end
  if self.db.profile[frameName] ~= nil or frameName:sub(-#LINKED_FRAMES_SUFFIX) == LINKED_FRAMES_SUFFIX then
    return nil, "`" .. frameName .. "` is already in the list or a reserved name."
  end

  local frame = resolveFramePath(frameName)
  if not frame then
    return nil, "There is no frame named `" .. frameName .. "`. Frames of other addons may only exist once they were shown."
  end
  if frame == UIParent or frame == WorldFrame then
    return nil, "`" .. frameName .. "` is the whole screen and can not be faded."
  end

  for mappedName, frameMappingOptions in pairs(frameMapping) do
    if frameMappingOptions.mainFrame == frame then
      local frameOptions = self.db.profile[mappedName]
      local displayName = type(frameOptions) == "table" and frameOptions.displayName or mappedName
      return nil, "`" .. frameName .. "` is already in the list as " .. displayName .. "."
    end
  end

  return frame
end

-- Returns true, or false and the reason.
function addon:AddCustomFrame(frameName, displayName)
  frameName = frameName and strtrim(frameName) or ""
  local frame, reason = addon:ValidateCustomFrame(frameName)
  if not frame then
    return false, reason
  end

  local frameOptions = {
    displayName = displayName or frameName,
    description = CUSTOM_DESCRIPTION,
    Custom = true
  }
  setFrameDefaultOptions(frameOptions)
  frameOptions["UseGlobalOptions"] = true

  self.db.profile[frameName] = frameOptions
  frameMapping[frameName] = {mainFrame = frame, lookup = frameName}
  customFrameNames[frameName] = true
  frameTable = nil

  MouseoverFrameFading:RefreshFrameAlphas()
  return true
end

function addon:RemoveCustomFrame(frameName)
  if not addon:IsCustomFrame(frameName) then
    return
  end

  local profile = self.db.profile
  if frameMapping[frameName] then
    addon:ResetFrameByMappingOptions(frameMapping[frameName])
  end
  frameMapping[frameName] = nil
  customFrameNames[frameName] = nil
  profile[frameName] = nil

  -- Links are shared between the linked frames, remove the frame from all of them.
  profile[frameName .. LINKED_FRAMES_SUFFIX] = nil
  for key, value in pairs(profile) do
    if type(key) == "string" and type(value) == "table" and key:sub(-#LINKED_FRAMES_SUFFIX) == LINKED_FRAMES_SUFFIX then
      value[frameName] = nil
    end
  end
  frameTable = nil
end

function addon:GetFrameTable()
  if not frameTable then
    frameTable = {}
    for frameName, _ in pairs(defaultConfig.profile) do
      local frameOptions = self.db.profile[frameName]
      if type(frameOptions) == "table" then
        if not frameOptions.Hidden then
          frameTable[frameName] = frameOptions.displayName or frameName
        end
      end
    end

    for frameName in pairs(customFrameNames) do
      local frameOptions = self.db.profile[frameName]
      if frameOptions and not frameOptions.Hidden then
        frameTable[frameName] = frameOptions.displayName or frameName
      end
    end
  end

  return frameTable
end

function addon:LoadProfile()
  frameTable = nil
  updateFramesForLoadedAddons(self.db.profile)
  updateForeverOnlyFrames(self.db.profile)
  loadCustomFrames(self.db.profile)
  cleanupFrameLinks(self.db.profile)

  if addon:IsEnabled() then
    MouseoverFrameFading:RefreshFrameAlphas()
    addon:InitializeUpdateTicker()
    Miscellaneous:RestoreAll(self.db.profile)
    addon:RefreshOptionTables()
    Options:DisableAll()
    Options:EnableAll()
  end
end

function addon:ClearUpdateTicker()
  if BlizzHUDTweaks.updateTicker then
    BlizzHUDTweaks.updateTicker:Cancel()
  end
end

function addon:StartUpdateTicker(interval)
  BlizzHUDTweaks.updateTicker =
    C_Timer.NewTicker(
    math.min(interval, 1),
    function()
      MouseoverFrameFading:RefreshMouseoverFrameAlphas()
    end
  )
end

function addon:RefreshUpdateTicker(interval)
  addon:ClearUpdateTicker()

  if not BlizzHUDTweaks.updateTicker or BlizzHUDTweaks.updateTicker:IsCancelled() then
    if interval and interval < 0.01 then
      interval = 0.01
    end

    addon:StartUpdateTicker(interval)
  end
end

function addon:InitializeUpdateTicker()
  if addon:IsEnabled() then
    addon:RefreshUpdateTicker(self.db.profile["*Global*"].UpdateInterval or 0.1)
  end
end

function addon:LoadProfileByName(name)
  local profiles = self.db:GetProfiles()

  if not tContains(profiles, name) then
    addon:Print("The profile", name, "was not found.")
  else
    self.db:SetProfile(name)
  end
end

function addon:OnInitialize()
  local isNewInstall = BlizzHUDTweaksDB == nil
  self.db = LibStub("AceDB-3.0"):New("BlizzHUDTweaksDB", defaultConfig, "Default")
  updateFramesForLoadedAddons(self.db.profile)
  updateForeverOnlyFrames(self.db.profile)
  loadCustomFrames(self.db.profile)
  cleanupFrameLinks(self.db.profile)

  -- Remove in the future
  cleanupNonsense(self.db.profile)

  -- Initialize Minimap Icon
  local dbIconData = getBlizzHUDTweaksLibDbIconData(self.db)
  LibDBIcon:Register("BlizzHUDTweaks", dbIconData, self.db.global.minimap)

  self.db.RegisterCallback(self, "OnProfileChanged", "LoadProfile")
  self.db.RegisterCallback(self, "OnProfileCopied", "LoadProfile")
  self.db.RegisterCallback(self, "OnProfileReset", "LoadProfile")

  self:RegisterChatCommand("blizzhudtweaks", "ExecuteChatCommand")
  self:RegisterChatCommand("bht", "ExecuteChatCommand")

  EventHandler:RegisterEvents()

  QueueStatusButton:SetParent(UIParent)
  MainMenuBarVehicleLeaveButton:SetParent(UIParent)

  addon:InitializeUpdateTicker()
  addon:InitializeOptions()
  BlizzHUDTweaks.WhatsNew:Initialize(isNewInstall)

  --@debug@
  self.db.profile.debug = false
  --@end-debug@
end

function addon:InitializeOptions()
  Options:RegisterBlizzardSettings()

  addon.db.RegisterCallback(self, "OnProfileChanged", "LoadProfile")
  addon.db.RegisterCallback(self, "OnProfileCopied", "LoadProfile")
  addon.db.RegisterCallback(self, "OnProfileReset", "LoadProfile")
end

-- The options window builds its pages from the profile on every render, so
-- refreshing means re-rendering the visible page (UI/Window.lua).
function addon:RefreshOptionTables()
  Options:Refresh()
end


function addon:ResetFrame(frame)
  if frame then
    if frame.__BlizzHUDTweaksAnimationGroup then
      frame.__BlizzHUDTweaksAnimationGroup:Stop()
    end
    -- No UIFrameFadeRemoveFrame here: fades no longer use UIFrameFade, and
    -- writing to Blizzard's FADEFRAMES table from addon code taints it.

    if MouseoverFrameFading and MouseoverFrameFading.ClearActiveFade then
      MouseoverFrameFading:ClearActiveFade(frame)
    end
    frame:SetAlpha(1)
    if MouseoverFrameFading and MouseoverFrameFading.SyncMinimapVisibility then
      MouseoverFrameFading:SyncMinimapVisibility(frame)
    end
    if MouseoverFrameFading and MouseoverFrameFading.RedrawIndoorMinimap then
      MouseoverFrameFading:RedrawIndoorMinimap(frame)
    end
  end
end

function addon:ResetFrameByMappingOptions(frameMappingOptions)
  addon:ResetFrame(frameMappingOptions.mainFrame)

  if frameMappingOptions.subFrames then
    for _, subFrame in ipairs(frameMappingOptions.subFrames) do
      addon:ResetFrame(subFrame)
    end
  end
end

function addon:IsEnabled()
  return self.db.profile["Enabled"]
end

function addon:Disable()
  self.db.profile["Enabled"] = false
  Options:DisableAll()
end

function addon:Enable()
  self.db.profile["Enabled"] = true
  Options:EnableAll()
end

function addon:ToggleMinimapIcon()
  if self.db.global.minimap.hide then
    LibDBIcon:Show("BlizzHUDTweaks")
  else
    LibDBIcon:Hide("BlizzHUDTweaks")
  end
  self.db.global.minimap.hide = not self.db.global.minimap.hide
end

function addon:ExecuteChatCommand(input)
  if input == "" or input == nil then
    Options:Toggle()
  elseif input == "minimap" then
    addon:ToggleMinimapIcon()
  elseif input == "news" then
    BlizzHUDTweaks.WhatsNew:Show()
  end
end

function addon:GetProfileDB()
  return self.db.profile
end

function addon:GetGlobalProfileDB()
  return self.db.global
end