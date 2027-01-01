# Changelog

## v3.12.0 (2027-01-01)

- Frame Fading: new slider "Mouseover alpha" in the Mouseover settings (global and per frame). Frames fade to this alpha while the mouse is over them, e.g. 80% to keep them slightly transparent. The default stays 100%.
- **Frame Fading in combat changed:** "Out of Combat", "Mounted" and "Instanced Area" no longer apply during combat, as their descriptions say. If "In Combat" is off for a frame, it is now fully visible in combat instead of keeping one of these alphas. To keep a frame faded in combat, turn "In Combat" on and set its alpha.
- Frame Fading: conditions for travel form and mounts now recognise the druid travel, aquatic and flight forms themselves. Before, any class's third stance or form counted.
- Frame Fading: linked frames now also show up while you type in the chat or hover a chat window or the totem flyout.
- Frame Fading: "Copy From" copies the values a frame really uses, also when it follows the global options, and no longer turns the target frame on or off.
- Profiles: switching to a profile with BlizzHUDTweaks turned off now resets everything. Switching profiles no longer prints "Disabled"/"Enabled" messages.
- Profiles: importing into an existing profile asks first and then replaces it completely. Before, some of the old settings stayed.
- Miscellaneous: turning the module off or switching profiles only undoes what the addon changed. Before, it could show names and levels hidden by the game and set font sizes to 10.
- Modules: turning the addon or a module on after logging in with it turned off now works without a /reload.
- Action Bars: a padding overwrite left at its default value stays after loading screens and zone changes.
- Objective Tracker and Experience Bar Flash: no longer flash while the Miscellaneous module is off.
- Options: opening a page directly (e.g. "All settings" in Edit Mode) clears an active search.

## v3.11.1 (2026-12-22)

- **⚠️ Important – Minimap fading changed:** the Minimap now uses its own fade settings by default ("Use global options" off, no fading out of combat), like the Buff Frame, Debuff Frame and Objective Tracker. A bug made it follow the global settings until now. What to do if you want the Minimap to fade out of combat again (Frame Fading → Minimap):
  - You never changed the Minimap's settings: it now stays fully visible out of combat. Turn "Use global options" on to get the old behaviour back.
  - The Minimap already uses its own settings: "Out of Combat" may be off now, because its default changed. Turn it on again; your alpha value is kept.
- Frame Fading: target, focus and their target frames that appear during combat now get the right alpha instead of keeping the one from before the fight (at 0% they stayed invisible).
- Frame Fading: turning off "Fade on mouseover" or "Allow mouseover fade in combat" is now always respected. Frames could stay at 100% when combat started or ended with the mouse over them.
- Frame Links: single frames can be unlinked again. Frames you unlinked earlier are now really unlinked.
- Action Bars: the padding option and switching profiles no longer put bars with uneven rows (e.g. 10 buttons in 3 rows) into a single row.
- Chat Flash: "Reset" turns the whisper, party, raid and guild channels back on instead of off.

## v3.11.0 (2026-12-03)

- Frame Fading: new Minimap option "Keep pins visible" (off by default). When on, the minimap pins (gathering nodes, nearby quest givers and quest turn-ins) stay visible while the Minimap is faded to 0%, like before v3.10.1. Pins of other addons still fade with the Minimap.

## v3.10.1 (2026-11-29)

- Frame Fading: when the Minimap is faded to 0%, the minimap pins (gathering nodes, nearby quest givers and quest turn-ins) are hidden as well. Before, they stayed visible on an otherwise invisible minimap.

## v3.10.0 (2026-11-27)

- Frame Fading: new condition "Mounted" (off by default). While you are on a mount or on a flight path and not in combat, frames use its alpha (default 0%), e.g. to hide the UI while flying. Druid travel form only counts when you turn on "Include druid travel form".

## v3.9.1 (2026-11-22)

- Frame Fading: no more "attempt to perform boolean test on a secret boolean value" errors with Chat Frame fading in Retail. Before, the error came up on every mouseover check while the game restricts the chat (e.g. in M+, raids or PvP).

## v3.9.0 (2026-11-19)

- Frame Fading: new frame "Totem Bar" in "Action Bars". It fades the Shaman totem bar in WoW: Forever (including the totem flyout) and the totem frame below the player frame in Retail.

## v3.8.2 (2026-11-15)

- Frame Fading: frames now always show up when a fight starts while a fade delay ("Fade Delay" after combat or "Delay after mouseover") is still running. Before, the waiting fade went on and the frames faded out in combat, e.g. when a rogue opened from stealth shortly after the last fight. Entering or leaving stealth or a shapeshift form also no longer skips the running fade delay.
- Frame Fading: extra damage meter windows (Damage Meter Frame 2 and 3) now fade. Before, they did not fade, because the game creates them after the addon has loaded, e.g. when you open a second window.

## v3.8.1 (2026-11-13)

- Frame Fading: the minimap no longer loses its map indoors after it fades. Before, only the border and the icons stayed until you zoomed in or out.

## v3.8.0 (2026-11-10)

- New "About" page in the options: who made the addon (Phenom), version, and links to Discord, CurseForge, Wago, GitHub and bug reports, ready to copy.

## v3.7.0 (2026-11-10)

- Miscellaneous: the settings are now split into pages in the sidebar, like categories: "Unit Frames", "Chat", "Interface" and "Action Bars".
- Frame Fading: new option "Delay after mouseover" (in "Mouseover", global and per frame). The frame stays at full alpha for the set time after the mouse has left it before it fades back. Default 0 s, as before.
- Miscellaneous: new "Chat Flash" on the "Chat" page (off by default), like the Objective Tracker and Experience Bar flash. When a new message arrives, the faded chat is shown at full alpha for a while. Choose the channels (whispers, party and instance, raid, guild, and the general channels like /1 General and /2 Trade, which are off by default) and the flash duration.
- Miscellaneous: the Objective Tracker and Experience Bar flash now start at the frame's current alpha instead of 0, so a half visible frame no longer blinks out first.
- Frame Fading: new condition "Recovering" (off by default). While your health or power (mana, energy, rage, ...) is not full, e.g. after combat or fall damage, frames use its alpha instead of fading out. Set it to 100% to keep your bars visible until you are back at full.

## v3.6.0 (2026-11-07)

- Frame Fading: new frame "Chat Frame" (in "Interface"). It fades all chat windows, the docked chat tabs and the chat buttons together. Hovering any chat window or typing in the chat shows it at full alpha.
- Frame Fading: new frame "Gamepad Action Bars" (WoW: Forever only, group "Gamepad") for the gamepad HUD with its four action bars.

## v3.5.0 (2026-11-06)

- Tooltip: new option "Also in Combat and Instances" (below "Anchor Tooltip to Mouse", off by default). When on, the tooltip stays at the mouse cursor in combat and in instances too. It only changes the anchor type there, so the tooltip keeps its owner and content.
- Tooltip: turning the Tooltip module off now really stops the tooltip from following the mouse.

## v3.4.0 (2026-11-06)

- Frame Fading: the most important fade settings of a frame (on/off, global or own settings, out of combat and in combat alpha, mouseover) are now also shown in Blizzard's Edit Mode, below the settings of the selected frame. "All settings" opens that frame in the options window. Can be turned off with "Settings in Edit Mode" in the Frame Fading settings.
- Frame Fading: the frame lists in the options window give frame names and the alpha percent more room, so they are no longer cut off.

## v3.3.1 (2026-10-25)

- Maintenance release: internal cleanup (code structure, unused code removed). No functional changes.
