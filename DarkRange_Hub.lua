--[[
    DarkRange Hub V4.0 Mobile Fixed
    Standalone Roblox Lua UI prototype.

    This build provides:
      * Draggable, collapsible black/purple interface
      * English default / Arabic language toggle
      * Farming, Packs, Towers, Statistics and Settings pages
      * Local session settings and demo counters

    IMPORTANT:
      This is a UI prototype. It does NOT automate Garden Tower Defense,
      modify game state, collect Seeds, open packs, place/upgrade towers,
      or guarantee wins. Those features require an authorized integration
      supplied by the game developer. No executor-specific exploit calls
      or remote-event guessing are included.

    Run only in a Roblox experience/project where you are authorized
    to use custom LocalScripts (for example, your own Studio place).
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("DarkRangeHub")
if old then
    old:Destroy()
end

local state = {
    language = "English",
    page = "Home",
    minimized = false,
    counters = { Seeds = 0, Wins = 0, Waves = 0 },
    options = {
        AutoFarm = false,
        AutoReplay = false,
        AutoOpenPacks = false,
        SmartMap = true,
        SmartDifficulty = true,
        TowerAdvisor = true,
        SelectedMode = "Normal",
        SelectedMap = "Auto",
        SelectedDifficulty = "Auto",
        PackType = "All Packs",
    }
}

local T = {
    English = {
        Home="Home", Farming="Farming", Packs="Packs", Towers="Towers",
        Statistics="Statistics", Settings="Settings",
        Subtitle="GARDEN TOWER DEFENSE • COMPANION UI",
        Welcome="Welcome to DarkRange",
        WelcomeSub="Your personal tower-defense companion.",
        Status="SYSTEM STATUS", Ready="UI ready",
        FarmTitle="Farming Assistant", FarmDesc="Configure your preferred farming plan.",
        AutoFarm="Auto Farm", AutoReplay="Auto Replay",
        SmartMap="Smart map selection", SmartDifficulty="Smart difficulty selection",
        Map="Map", Difficulty="Difficulty", Mode="Mode",
        PacksTitle="Pack Manager", PacksDesc="Pack controls are placeholders until an authorized game integration is available.",
        AutoPacks="Auto Open Packs", PackType="Pack type", AllPacks="All Packs",
        NormalPacks="Normal Packs", RarePacks="Rare Packs",
        TowersTitle="Tower Advisor", TowersDesc="Planning tools and strategy notes.",
        TowerAdvisor="Tower placement advisor", UpgradePlan="Upgrade planning",
        StatsTitle="Your Statistics", Seeds="Seeds", Wins="Wins", Waves="Waves",
        SettingsTitle="Settings", Language="Language", English="English", Arabic="Arabic",
        Theme="Theme", Purple="Purple Night", Reset="Reset UI settings",
        On="ON", Off="OFF", Prototype="PROTOTYPE",
        Notice="This is a companion UI prototype. Game automation is not connected.",
        Select="Select", Auto="Auto", Easy="Easy", Normal="Normal", Hard="Hard",
        Nightmare="Nightmare", Started="Enabled in UI only", Stopped="Disabled in UI",
        ResetDone="UI settings reset", Minimize="Minimize", Close="Close",
        Footer="DARKRANGE HUB  •  V4.0 MOBILE"
    },
    Arabic = {
        Home="الرئيسية", Farming="التجميع", Packs="البكجات", Towers="الأبراج",
        Statistics="الإحصائيات", Settings="الإعدادات",
        Subtitle="مساعد جاردن تاور ديفنس",
        Welcome="مرحباً بك في DarkRange",
        WelcomeSub="مساعدك الشخصي للدفاع عن الأبراج.",
        Status="حالة النظام", Ready="الواجهة جاهزة",
        FarmTitle="مساعد التجميع", FarmDesc="اضبط خيارات خطة اللعب المفضلة.",
        AutoFarm="التجميع التلقائي", AutoReplay="إعادة الجولة تلقائياً",
        SmartMap="اختيار الخريطة بذكاء", SmartDifficulty="اختيار الصعوبة بذكاء",
        Map="الخريطة", Difficulty="الصعوبة", Mode="النمط",
        PacksTitle="إدارة البكجات", PacksDesc="هذه الخيارات شكلية حتى يتوفر ربط مصرح به مع اللعبة.",
        AutoPacks="فتح البكجات تلقائياً", PackType="نوع البكج", AllPacks="كل البكجات",
        NormalPacks="العادية", RarePacks="النادرة",
        TowersTitle="مساعد الأبراج", TowersDesc="أدوات التخطيط والاستراتيجية.",
        TowerAdvisor="مساعد توزيع الأبراج", UpgradePlan="خطة التطوير",
        StatsTitle="إحصائياتك", Seeds="السيدز", Wins="الانتصارات", Waves="الموجات",
        SettingsTitle="الإعدادات", Language="اللغة", English="الإنجليزية", Arabic="العربية",
        Theme="المظهر", Purple="ليلة بنفسجية", Reset="إعادة ضبط الإعدادات",
        On="يعمل", Off="متوقف", Prototype="نسخة تجريبية",
        Notice="هذه واجهة مساعدة تجريبية. لم يتم ربط أتمتة اللعب.",
        Select="اختيار", Auto="تلقائي", Easy="سهل", Normal="عادي", Hard="صعب",
        Nightmare="كابوس", Started="تم التفعيل داخل الواجهة فقط", Stopped="تم الإيقاف داخل الواجهة",
        ResetDone="تمت إعادة ضبط الواجهة", Minimize="تصغير", Close="إغلاق",
        Footer="دارك رينج هَب • الإصدار 2.0"
    }
}

local function tr(key)
    return (T[state.language] and T[state.language][key]) or key
end

local colors = {
    bg = Color3.fromRGB(10, 9, 17),
    panel = Color3.fromRGB(19, 17, 29),
    panel2 = Color3.fromRGB(27, 23, 40),
    purple = Color3.fromRGB(151, 84, 255),
    purple2 = Color3.fromRGB(105, 55, 190),
    text = Color3.fromRGB(244, 240, 255),
    muted = Color3.fromRGB(157, 148, 178),
    green = Color3.fromRGB(91, 218, 153),
    red = Color3.fromRGB(245, 104, 125),
    stroke = Color3.fromRGB(63, 48, 88)
}

local gui = Instance.new("ScreenGui")
gui.Name = "DarkRangeHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function corner(parent, radius)
    make("UICorner", {CornerRadius=UDim.new(0, radius or 10)}, parent)
end

local function stroke(parent, color, thickness, transparency)
    make("UIStroke", {
        Color=color or colors.stroke,
        Thickness=thickness or 1,
        Transparency=transparency or 0
    }, parent)
end

local main = make("Frame", {
    Name="Main", AnchorPoint=Vector2.new(0.5,0.5),
    Position=UDim2.fromScale(0.5,0.5), Size=UDim2.fromScale(0.96,0.82),
    BackgroundColor3=colors.bg, BorderSizePixel=0
}, gui)
corner(main, 16)
stroke(main, colors.purple, 1.4, 0.25)

local top = make("Frame", {
    Name="TopBar", Size=UDim2.new(1,0,0,62),
    BackgroundColor3=colors.panel, BorderSizePixel=0
}, main)
corner(top, 16)
make("Frame", {Position=UDim2.new(0,0,1,-16), Size=UDim2.new(1,0,0,16),
    BackgroundColor3=colors.panel, BorderSizePixel=0}, top)

local logo = make("Frame", {
    Position=UDim2.fromOffset(17,12), Size=UDim2.fromOffset(38,38),
    BackgroundColor3=colors.purple2, BorderSizePixel=0
}, top)
corner(logo, 11)
make("TextLabel", {
    BackgroundTransparency=1, Size=UDim2.fromScale(1,1),
    Text="DR", TextColor3=colors.text, Font=Enum.Font.GothamBold,
    TextSize=15
}, logo)

make("TextLabel", {
    Position=UDim2.fromOffset(66,10), Size=UDim2.fromOffset(190,25),
    BackgroundTransparency=1, Text="DARKRANGE HUB",
    TextColor3=colors.text, Font=Enum.Font.GothamBold,
    TextSize=14, TextXAlignment=Enum.TextXAlignment.Left
}, top)
make("TextLabel", {
    Position=UDim2.fromOffset(67,34), Size=UDim2.fromOffset(190,17),
    BackgroundTransparency=1, Text=tr("Subtitle"),
    TextColor3=colors.muted, Font=Enum.Font.Gotham,
    TextSize=9, TextXAlignment=Enum.TextXAlignment.Left
}, top)

local version = make("TextLabel", {
    AnchorPoint=Vector2.new(1,0.5), Position=UDim2.new(1,-68,0.5,0),
    Size=UDim2.fromOffset(54,22), BackgroundColor3=colors.panel2,
    Text="V4.0  •  MOBILE", TextColor3=colors.purple,
    Font=Enum.Font.GothamBold, TextSize=9
}, top)
corner(version, 8)

local minimize = make("TextButton", {
    Position=UDim2.new(1,-40,0,16), Size=UDim2.fromOffset(26,28),
    BackgroundColor3=colors.panel2, Text="—",
    TextColor3=colors.text, Font=Enum.Font.GothamBold, TextSize=16,
    AutoButtonColor=false
}, top)
corner(minimize, 8)

local close = make("TextButton", {
    Position=UDim2.new(1,-8,0,16), Size=UDim2.fromOffset(26,28),
    BackgroundColor3=Color3.fromRGB(70,30,48), Text="×",
    TextColor3=colors.red, Font=Enum.Font.GothamBold, TextSize=17,
    AutoButtonColor=false
}, top)
corner(close, 8)

local sidebar = make("Frame", {
    Position=UDim2.fromOffset(10,76), Size=UDim2.new(0,112,1,-112),
    BackgroundColor3=colors.panel, BorderSizePixel=0
}, main)
corner(sidebar, 12)

local content = make("Frame", {
    Position=UDim2.fromOffset(132,76), Size=UDim2.new(1,-144,1,-90),
    BackgroundTransparency=1
}, main)

local footer = make("TextLabel", {
    Position=UDim2.new(0,12,1,-22), Size=UDim2.new(1,-24,0,14),
    BackgroundTransparency=1, Text=tr("Footer"),
    TextColor3=colors.muted, Font=Enum.Font.Gotham,
    TextSize=9, TextXAlignment=Enum.TextXAlignment.Left
}, main)

local navButtons = {}
local pages = {}
local toastLabel = make("TextLabel", {
    AnchorPoint=Vector2.new(0.5,1), Position=UDim2.new(0.5,0,1,-12),
    Size=UDim2.fromOffset(350,30), BackgroundColor3=colors.panel2,
    Text="", TextColor3=colors.text, Font=Enum.Font.Gotham,
    TextSize=11, Visible=false, ZIndex=20
}, main)
corner(toastLabel, 9)
stroke(toastLabel, colors.purple, 1, 0.3)

local function toast(message)
    toastLabel.Text = message
    toastLabel.Visible = true
    task.delay(2.2, function()
        if toastLabel and toastLabel.Parent then toastLabel.Visible = false end
    end)
end

local function clearContent()
    for _, child in ipairs(content:GetChildren()) do child:Destroy() end
end

local function newPage()
    local page = make("ScrollingFrame", {
        Size=UDim2.fromScale(1,1), BackgroundTransparency=1,
        BorderSizePixel=0, ScrollBarThickness=3,
        ScrollBarImageColor3=colors.purple,
        CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y
    }, content)
    make("UIPadding", {
        PaddingTop=UDim.new(0,2), PaddingBottom=UDim.new(0,12),
        PaddingLeft=UDim.new(0,2), PaddingRight=UDim.new(0,8)
    }, page)
    make("UIListLayout", {Padding=UDim.new(0,10), SortOrder=Enum.SortOrder.LayoutOrder}, page)
    return page
end

local function heading(parent, title, desc)
    local holder = make("Frame", {Size=UDim2.new(1,0,0,57), BackgroundTransparency=1}, parent)
    make("TextLabel", {
        Size=UDim2.new(1,0,0,29), BackgroundTransparency=1,
        Text=title, TextColor3=colors.text, Font=Enum.Font.GothamBold,
        TextSize=20, TextXAlignment=Enum.TextXAlignment.Left
    }, holder)
    make("TextLabel", {
        Position=UDim2.fromOffset(0,31), Size=UDim2.new(1,0,0,19),
        BackgroundTransparency=1, Text=desc, TextColor3=colors.muted,
        Font=Enum.Font.Gotham, TextSize=10,
        TextXAlignment=Enum.TextXAlignment.Left
    }, holder)
end

local function section(parent, title)
    local box = make("Frame", {
        Size=UDim2.new(1,0,0,50), AutomaticSize=Enum.AutomaticSize.Y,
        BackgroundColor3=colors.panel, BorderSizePixel=0
    }, parent)
    corner(box, 11)
    stroke(box, colors.stroke, 1, 0.45)
    make("UIPadding", {
        PaddingTop=UDim.new(0,12), PaddingBottom=UDim.new(0,12),
        PaddingLeft=UDim.new(0,13), PaddingRight=UDim.new(0,13)
    }, box)
    make("UIListLayout", {Padding=UDim.new(0,9), SortOrder=Enum.SortOrder.LayoutOrder}, box)
    make("TextLabel", {
        Size=UDim2.new(1,0,0,19), BackgroundTransparency=1,
        Text=title, TextColor3=colors.purple, Font=Enum.Font.GothamBold,
        TextSize=11, TextXAlignment=Enum.TextXAlignment.Left
    }, box)
    return box
end

local function info(parent, message, height)
    local label = make("TextLabel", {
        Size=UDim2.new(1,0,0,height or 42), BackgroundColor3=colors.panel2,
        Text=message, TextColor3=colors.muted, Font=Enum.Font.Gotham,
        TextSize=10, TextWrapped=true, BorderSizePixel=0
    }, parent)
    corner(label, 8)
    return label
end

local function toggle(parent, key, labelText)
    local row = make("Frame", {
        Size=UDim2.new(1,0,0,34), BackgroundTransparency=1
    }, parent)
    make("TextLabel", {
        Size=UDim2.new(1,-76,1,0), BackgroundTransparency=1,
        Text=labelText, TextColor3=colors.text, Font=Enum.Font.Gotham,
        TextSize=11, TextXAlignment=Enum.TextXAlignment.Left
    }, row)
    local button = make("TextButton", {
        AnchorPoint=Vector2.new(1,0.5), Position=UDim2.new(1,0,0.5,0),
        Size=UDim2.fromOffset(64,27), BackgroundColor3=colors.panel2,
        Text=state.options[key] and tr("On") or tr("Off"),
        TextColor3=state.options[key] and colors.green or colors.muted,
        Font=Enum.Font.GothamBold, TextSize=9, AutoButtonColor=false
    }, row)
    corner(button, 8)
    button.MouseButton1Click:Connect(function()
        state.options[key] = not state.options[key]
        button.Text = state.options[key] and tr("On") or tr("Off")
        button.TextColor3 = state.options[key] and colors.green or colors.muted
        toast(state.options[key] and tr("Started") or tr("Stopped"))
    end)
end

local function choice(parent, labelText, key, values)
    local row = make("Frame", {Size=UDim2.new(1,0,0,38), BackgroundTransparency=1}, parent)
    make("TextLabel", {
        Size=UDim2.new(0.42,0,1,0), BackgroundTransparency=1,
        Text=labelText, TextColor3=colors.text, Font=Enum.Font.Gotham,
        TextSize=11, TextXAlignment=Enum.TextXAlignment.Left
    }, row)
    local button = make("TextButton", {
        Position=UDim2.new(0.43,0,0,3), Size=UDim2.new(0.57,0,0,30),
        BackgroundColor3=colors.panel2, Text=tostring(state.options[key]),
        TextColor3=colors.text, Font=Enum.Font.Gotham, TextSize=10,
        AutoButtonColor=false
    }, row)
    corner(button, 8)
    local index = table.find(values, state.options[key]) or 1
    button.MouseButton1Click:Connect(function()
        index = index % #values + 1
        state.options[key] = values[index]
        button.Text = tostring(values[index])
    end)
end

local function buildHome()
    local p = newPage()
    heading(p, tr("Welcome"), tr("WelcomeSub"))
    local card = section(p, tr("Status"))
    info(card, tr("Ready") .. "  •  " .. tr("Prototype"), 36)
    info(p, tr("Notice"), 48)
    local quick = section(p, "QUICK OVERVIEW")
    for _, pair in ipairs({{"Seeds","Seeds"},{"Wins","Wins"},{"Waves","Waves"}}) do
        info(quick, tr(pair[1]) .. ": " .. tostring(state.counters[pair[2]]), 30)
    end
end

local function buildFarming()
    local p = newPage()
    heading(p, tr("FarmTitle"), tr("FarmDesc"))
    local s = section(p, "FARMING OPTIONS")
    toggle(s, "AutoFarm", tr("AutoFarm"))
    toggle(s, "AutoReplay", tr("AutoReplay"))
    toggle(s, "SmartMap", tr("SmartMap"))
    toggle(s, "SmartDifficulty", tr("SmartDifficulty"))
    choice(s, tr("Map"), "SelectedMap", {"Auto","Garden","Enchanted Jungle","Tropical Island","Toxic Facility","Dojo","Winter Wonderland","Space","Graveyard"})
    choice(s, tr("Difficulty"), "SelectedDifficulty", {"Auto","Easy","Normal","Hard","Nightmare"})
    choice(s, tr("Mode"), "SelectedMode", {"Classic","Endless","Survival","PvP","Sandbox","Morph","Modifiers"})
    info(p, tr("Notice"), 48)
end

local function buildPacks()
    local p = newPage()
    heading(p, tr("PacksTitle"), tr("PacksDesc"))
    local s = section(p, "PACK OPTIONS")
    toggle(s, "AutoOpenPacks", tr("AutoPacks"))
    choice(s, tr("PackType"), "PackType", {"All Packs","Normal Packs","Rare Packs"})
    info(p, tr("Notice"), 48)
end

local function buildTowers()
    local p = newPage()
    heading(p, tr("TowersTitle"), tr("TowersDesc"))
    local s = section(p, "TOWER TOOLS")
    toggle(s, "TowerAdvisor", tr("TowerAdvisor"))
    info(s, tr("UpgradePlan") .. " • " .. tr("Prototype"), 34)
    info(p, tr("Notice"), 48)
end

local function buildStats()
    local p = newPage()
    heading(p, tr("StatsTitle"), "SESSION COUNTERS")
    local s = section(p, "CURRENT SESSION")
    for _, key in ipairs({"Seeds","Wins","Waves"}) do
        info(s, tr(key) .. ": " .. tostring(state.counters[key]), 34)
    end
    info(p, "Counters are placeholders. They are not read from the game.", 42)
end

local function buildSettings()
    local p = newPage()
    heading(p, tr("SettingsTitle"), "PERSONALIZE YOUR HUB")
    local s = section(p, "PREFERENCES")
    local langButton = make("TextButton", {
        Size=UDim2.new(1,0,0,34), BackgroundColor3=colors.panel2,
        Text=tr(state.language), TextColor3=colors.text,
        Font=Enum.Font.GothamBold, TextSize=11, AutoButtonColor=false
    }, s)
    corner(langButton, 8)
    langButton.MouseButton1Click:Connect(function()
        state.language = state.language == "English" and "Arabic" or "English"
        langButton.Text = tr(state.language)
        render()
    end)
    local reset = make("TextButton", {
        Size=UDim2.new(1,0,0,34), BackgroundColor3=Color3.fromRGB(67,34,54),
        Text=tr("Reset"), TextColor3=colors.text,
        Font=Enum.Font.GothamBold, TextSize=10, AutoButtonColor=false
    }, s)
    corner(reset, 8)
    reset.MouseButton1Click:Connect(function()
        state.options = {
            AutoFarm=false, AutoReplay=false, AutoOpenPacks=false,
            SmartMap=true, SmartDifficulty=true, TowerAdvisor=true,
            SelectedMode="Normal", SelectedMap="Auto",
            SelectedDifficulty="Auto", PackType="All Packs"
        }
        state.language = "English"
        toast(tr("ResetDone"))
        render()
    end)
end

local builders = {
    Home=buildHome, Farming=buildFarming, Packs=buildPacks,
    Towers=buildTowers, Statistics=buildStats, Settings=buildSettings
}

function render()
    for _, item in ipairs(navButtons) do
        item.button.BackgroundColor3 = item.key == state.page and colors.purple2 or colors.panel
        item.button.TextColor3 = item.key == state.page and colors.text or colors.muted
        item.button.Text = "   " .. tr(item.key)
    end
    footer.Text = tr("Footer")
    clearContent()
    local pageBuilder = builders[state.page] or buildHome
    pageBuilder()
end

local navKeys = {"Home","Farming","Packs","Towers","Statistics","Settings"}
for i, key in ipairs(navKeys) do
    local b = make("TextButton", {
        Position=UDim2.fromOffset(6, 12 + (i-1)*49),
        Size=UDim2.new(1,-12,0,39), BackgroundColor3=colors.panel,
        Text="   " .. tr(key), TextColor3=colors.muted,
        Font=Enum.Font.GothamSemibold, TextSize=11,
        TextXAlignment=Enum.TextXAlignment.Left, AutoButtonColor=false
    }, sidebar)
    corner(b, 8)
    b.MouseButton1Click:Connect(function()
        state.page = key
        render()
    end)
    table.insert(navButtons, {key=key, button=b})
end

-- Dragging
local dragging, dragInput, dragStart, startPos
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
top.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

minimize.MouseButton1Click:Connect(function()
    state.minimized = not state.minimized
    sidebar.Visible = not state.minimized
    content.Visible = not state.minimized
    footer.Visible = not state.minimized
    main.Size = state.minimized and UDim2.new(0.96,0,0,62) or UDim2.fromScale(0.96,0.82)
    minimize.Text = state.minimized and "+" or "—"
end)

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

render()
