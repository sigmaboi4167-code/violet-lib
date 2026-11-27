-- violet.lol example: loads the lib from GitHub, then builds the loader + game UIs.
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/sigmaboi4167-code/violet-lib/main/violet.lua"))()
-- OP1 / Jailbird: the full demo UI
local function BuildUI(GameName)
local Window = Library:Window({
    Name = "violet.lol",
    SubTitle = GameName, -- add ExpiresIn = "23d" to show the expiry instead of "Lifetime"
    -- images: a file in your executor's workspace folder, an asset id, or a URL (see Library:LoadImage)
    Logo = "https://files.catbox.moe/qecwh0.png", -- transparent V, downloaded once and loaded with getcustomasset
    -- flower with its painted-on checkerboard removed
    Mascot = {Image = "https://files.catbox.moe/t7iibj.png", Size = UDim2.fromOffset(100, 150), Position = UDim2.new(1, 34, 0, 100), Rotation = 12}
})

-- chat docked on the left, on the violet community server: sign in / create an account, then everyone
-- running the script shares one room (online count, typing, name colours, Owner badge).
-- Other modes: Window:Chat({GameChat = true}) for the game's chat, or Window:Chat({OnSend = fn}) + Chat:AddMessage for your own server
local Chat = Window:Chat({Community = true})

-- watermark with live fields; pick them in Settings > Watermark, or start with your own:
-- Fields: FPS, Ping, Time, Date, Session, Executor, Game, Players, User, IP. Watermark:Add(Text, Icon) still adds custom ones.
local Watermark = Library:Watermark({Name = "violet.lol", Icon = "flower", Fields = {"FPS", "Ping", "Time"}})

-- keybind list: create it before any keybinds so they show up in it
Library:KeybindList()

Window:Category("Main")
local CombatPage = Window:Page({Name = "Combat", Icon = "crosshair"})
local VisualsPage = Window:Page({Name = "Visuals", Icon = "eye"})
Window:Page({Name = "Players", Icon = "users"})

local CombatSubPage = CombatPage:SubPage({Name = "Combat"})
local SmoothingSubPage = CombatPage:SubPage({Name = "Smoothing"})
CombatPage:SubPage({Name = "FoV"})

-- smoothing curve: drag the handles; Curve:Evaluate(progress) gives the shaped amount to move this frame
local SmoothingSection = SmoothingSubPage:Section({Name = "Smoothing", Icon = "spline", Side = 1})
local Curve = SmoothingSection:Graph({Name = "Aim curve", Flag = "AimCurve", Default = {0.25, 0.1, 0.25, 1}})

SmoothingSection:Slider({Name = "Smoothing time", Flag = "AimSmoothTime", Tooltip = "How long the aim takes to reach the target. Click the value to type one.", Min = 0, Max = 2, Default = 0.4, Decimals = 0.05, Suffix = "s"})
SmoothingSection:Button({Name = "Reset curve", Callback = function()
    Curve:Reset()
end})

-- ESP tab + live preview docked next to the window (only shows while Visuals is open)
local ESPSubPage = VisualsPage:SubPage({Name = "ESP"})
local Preview = Window:ESPPreview({Page = VisualsPage})

local ESPSection = ESPSubPage:Section({Name = "ESP", Icon = "scan-eye", Side = 1})

-- Preview:Set takes a dotted path into Preview.Table; drag the name / bars / texts in the preview to move them
local Colors = Preview.Table -- defaults for the colorpickers

local BoxToggle = ESPSection:Toggle({Name = "Box", Flag = "ESPBox", Tooltip = "Box around each player. The two colours make a gradient.", Default = true, Callback = function(Value)
    Preview:Set("Boxes.Enabled", Value)
end})
BoxToggle:Colorpicker({Flag = "ESPBoxTop", Default = Colors.Boxes.Gradients.Top, Callback = function(Value)
    Preview:Set("Boxes.Gradients.Top", Value)
end})
BoxToggle:Colorpicker({Flag = "ESPBoxBot", Default = Colors.Boxes.Gradients.Bot, Callback = function(Value)
    Preview:Set("Boxes.Gradients.Bot", Value)
end})

local GlowToggle = ESPSection:Toggle({Name = "Box glow", Flag = "ESPGlow", Default = false, Callback = function(Value)
    Preview:Set("Boxes.Box Glow.Enabled", Value)
end})
GlowToggle:Colorpicker({Flag = "ESPGlowTop", Default = Colors.Boxes["Box Glow"].Top, Callback = function(Value)
    Preview:Set("Boxes.Box Glow.Top", Value)
end})
GlowToggle:Colorpicker({Flag = "ESPGlowBot", Default = Colors.Boxes["Box Glow"].Bot, Callback = function(Value)
    Preview:Set("Boxes.Box Glow.Bot", Value)
end})

local FillToggle = ESPSection:Toggle({Name = "Box fill", Flag = "ESPFill", Default = false, Callback = function(Value)
    Preview:Set("Boxes.Filled.Enabled", Value)
end})
FillToggle:Colorpicker({Flag = "ESPFillTop", Default = Colors.Boxes.Filled.Top, Callback = function(Value)
    Preview:Set("Boxes.Filled.Top", Value)
end})
FillToggle:Colorpicker({Flag = "ESPFillBot", Default = Colors.Boxes.Filled.Bot, Callback = function(Value)
    Preview:Set("Boxes.Filled.Bot", Value)
end})

ESPSection:Toggle({Name = "Health bar", Flag = "ESPHealth", Default = true, Callback = function(Value)
    Preview:Set("Bars.Health Bar.Enabled", Value)
end})

ESPSection:Toggle({Name = "Health text", Flag = "ESPHealthText", Default = true, Callback = function(Value)
    Preview:Set("Bars.Health Bar.Text", Value)
end})

ESPSection:Toggle({Name = "Armor bar", Flag = "ESPArmor", Default = false, Callback = function(Value)
    Preview:Set("Bars.Armor Bar.Enabled", Value)
end})

ESPSection:Toggle({Name = "Skeleton", Flag = "ESPSkeleton", Tooltip = "Draws lines along each player's limbs.", Default = false, Callback = function(Value)
    Preview:Set("Skeleton.Enabled", Value)
end}):Colorpicker({Flag = "ESPSkeletonColor", Default = Colors.Skeleton.Color, Callback = function(Value)
    Preview:Set("Skeleton.Color", Value)
end})

ESPSection:Toggle({Name = "Name", Flag = "ESPName", Default = true, Callback = function(Value)
    Preview:Set("Texts.Name.Enabled", Value)
end})

ESPSection:Toggle({Name = "Name icon", Flag = "ESPNameIcon", Default = false, Callback = function(Value)
    Preview:Set("Texts.Name.Icon", Value)
end})

ESPSection:Toggle({Name = "Distance", Flag = "ESPDistance", Default = true, Callback = function(Value)
    Preview:Set("Texts.Distance.Enabled", Value)
end})

ESPSection:Toggle({Name = "Weapon", Flag = "ESPWeapon", Default = false, Callback = function(Value)
    Preview:Set("Texts.Weapon.Enabled", Value)
end})

ESPSection:Toggle({Name = "Weapon icon", Flag = "ESPWeaponIcon", Default = true, Callback = function(Value)
    Preview:Set("Texts.Weapon.Icon", Value)
end})

ESPSection:Toggle({Name = "Flags", Flag = "ESPFlags", Default = false, Callback = function(Value)
    Preview:Set("Texts.Flags.Enabled", Value)
end})

ESPSection:Dropdown({Name = "Name style", Flag = "ESPNameStyle", Items = {"Display (@user)", "Username"}, Default = "Username", Multi = false, Callback = function(Value)
    Preview:Set("Texts.Name.UseDisplay", Value ~= "Username")
end})

ESPSection:Toggle({Name = "Chams", Flag = "ESPChams", Tooltip = "Paints the whole character one solid colour.", Default = false, Callback = function(Value)
    Preview:Set("Chams", Value)
end}):Colorpicker({Flag = "ESPChamsColor", Default = Color3.fromRGB(140, 120, 255), Callback = function(Value)
    Preview:SetChamsColor(Value)
end})

ESPSection:Toggle({Name = "Spin preview", Flag = "ESPSpin", Default = true, Callback = function(Value)
    Preview:SetSpin(Value)
end})

ESPSection:Button({Name = "Reset layout", Callback = function()
    Preview:ResetLayout()
end})

Window:Category("Settings")
local SettingsPage = Library:CreateSettingsPage(Window)

-- two example sections; every element needs its own Flag (shared flags = one value driving both,
-- which is why the keybind list used to show the same "Label E" twice)
for Index, Info in {{Name = "Aimbot", Icon = "target", Key = Enum.KeyCode.E, KeyName = "Aim key"}, {Name = "Triggerbot", Icon = "mouse-pointer-click", Key = Enum.KeyCode.Q, KeyName = "Trigger key"}} do
    local Section = CombatSubPage:Section({Name = Info.Name, Icon = Info.Icon, Side = Index})
    local Id = Info.Name

    Section:Toggle({Name = "Enabled", Flag = Id .. "Enabled", Tooltip = "Example tooltip: rest the mouse on any option that has one.", Callback = function(Value)
        print(Id, "enabled", Value)
    end})

    Section:Button({Name = "Button", Callback = function()
        print(Id, "button")
    end})

    Section:Slider({Name = "Strength", Flag = Id .. "Strength", Tooltip = "Drag it, or click the value and type a number.", Min = 0, Max = 100, Default = 50, Suffix = "%", Decimals = 1, Callback = function(Value)
        print(Id, "strength", Value)
    end})

    Section:Dropdown({Name = "Target part", Flag = Id .. "Part", Items = {"Head", "Torso", "Closest"}, Default = "Head", Multi = false, Callback = function(Value)
        print(Id, "part", Value)
    end})

    Section:Label("Color"):Colorpicker({Flag = Id .. "Color", Default = Color3.fromRGB(255, 255, 255), Callback = function(Value)
        print(Id, "color", Value)
    end})

    Section:Label(Info.KeyName):Keybind({Flag = Id .. "Key", Default = Info.Key, Mode = "Toggle", Callback = function(Value)
        print(Id, "key", Value)
    end})

    Section:Textbox({Flag = Id .. "Text", Placeholder = "Placeholder", Default = "Text", Finished = false, Numeric = false, Callback = function(Value)
        print(Id, "text", Value)
    end})
end

Library:Notification({Title = "Loaded", Text = "violet.lol is ready. Press Z to toggle the menu.", Type = "Success", Duration = 6})
Library:Notification({Title = "Info", Text = "Click a notification to dismiss it.", Type = "Info", Duration = 6})
Library:Notification({Title = "Warning", Text = "Some features need a game restart.", Type = "Warning", Duration = 6})
Library:Notification({Title = "Error", Text = "This is what an error looks like.", Type = "Error", Duration = 6})
end

-- Universal: empty for now, just the window + settings
local function BuildUniversal()
    local Window = Library:Window({
        Name = "violet.lol",
        SubTitle = "Universal",
        Logo = "https://files.catbox.moe/qecwh0.png",
        Mascot = {Image = "https://files.catbox.moe/t7iibj.png", Size = UDim2.fromOffset(100, 150), Position = UDim2.new(1, 34, 0, 100), Rotation = 12}
    })

    Library:Watermark({Name = "violet.lol", Icon = "flower"})
    Library:KeybindList()
    Library:CreateSettingsPage(Window)
end

-- 1. key system (separate: remove this block if another whitelist already checks keys).
--    Waits until a valid key is entered; a remembered key passes straight away.
local KeyOk = Library:KeySystem({
    Logo = "https://files.catbox.moe/qecwh0.png",
    Key = "violet", -- placeholder key; swap in your own check: Key = function(Key) return ... end
    KeyLink = "https://example.com/get-key" -- placeholder: your key site; "Get one now!" copies it
})

if not KeyOk then
    return -- closed without a key
end

-- 2. loader: pick a game -> loading animation -> that game's UI
Library:Loader({
    Title = "violet.lol",
    Logo = "https://files.catbox.moe/qecwh0.png",
    Rank = "Premium Member",
    Changelog = {
        "v1.0 - New loader with game picker",
        "Operation One and Jailbird support",
        "Universal loads the base UI"
    },
    Games = {
        {Name = "Operation One", PlaceId = 72920620366355, Image = 113312712988053, Description = "Aimbot, ESP and more.", Load = function() BuildUI("Operation One") end},
        {Name = "Jailbird", PlaceId = 14772802900, Image = 97958924981790, Description = "Aimbot, ESP and more.", Load = function() BuildUI("Jailbird") end},
        {Name = "Universal", Icon = "globe", Description = "Base UI for any game. Nothing in it yet.", Load = BuildUniversal}
    }
})

