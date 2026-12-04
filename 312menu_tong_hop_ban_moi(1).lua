-- 312 MENU - BẢN TÍCH HỢP TỪ CÁC FILE GỐC
-- KHO LUU TAP TRUNG: CAC TEN FILE CU DUOC ANH XA VAO MOT JSON DUY NHAT
-- Neu co file cu, readfile se doc lai va chuyen vao kho moi khi duoc goi.
do
    local __env = (typeof(getgenv) == "function") and getgenv() or _G
    local __realWrite = __env.writefile or writefile
    local __realRead = __env.readfile or readfile
    local __realIs = __env.isfile or isfile
    local __realDel = __env.delfile or delfile
    local __storeName = "312menu_AllSettings.json"
    local __memoryStore = { version = 1, files = {} }
    local __Http = game:GetService("HttpService")

    local function __loadStore()
        if type(__realRead) == "function" and type(__realIs) == "function" then
            local ok, raw = pcall(function()
                if __realIs(__storeName) then return __realRead(__storeName) end
            end)
            if ok and type(raw) == "string" and raw ~= "" then
                local decodedOk, decoded = pcall(function() return __Http:JSONDecode(raw) end)
                if decodedOk and type(decoded) == "table" and type(decoded.files) == "table" then
                    __memoryStore = decoded
                end
            end
        end
        if type(__memoryStore.files) ~= "table" then __memoryStore.files = {} end
        return __memoryStore
    end

    local function __flushStore()
        if type(__realWrite) ~= "function" then return false end
        local ok, encoded = pcall(function() return __Http:JSONEncode(__memoryStore) end)
        if not ok then return false end
        local wrote = pcall(function() __realWrite(__storeName, encoded) end)
        return wrote
    end

    __loadStore()
    __env.writefile = function(name, contents)
        __loadStore()
        __memoryStore.files[tostring(name)] = tostring(contents)
        __flushStore()
    end
    __env.readfile = function(name)
        __loadStore()
        local key = tostring(name)
        local value = __memoryStore.files[key]
        if value ~= nil then return value end
        if type(__realRead) == "function" and type(__realIs) == "function" then
            local ok, legacy = pcall(function()
                if __realIs(key) then return __realRead(key) end
            end)
            if ok and type(legacy) == "string" then
                __memoryStore.files[key] = legacy
                __flushStore()
                return legacy
            end
        end
        error("File not found: " .. key)
    end
    __env.isfile = function(name)
        __loadStore()
        local key = tostring(name)
        if __memoryStore.files[key] ~= nil then return true end
        if type(__realIs) == "function" then
            local ok, result = pcall(__realIs, key)
            return ok and result == true
        end
        return false
    end
    __env.delfile = function(name)
        __loadStore()
        local key = tostring(name)
        __memoryStore.files[key] = nil
        __flushStore()
        if type(__realDel) == "function" then pcall(__realDel, key) end
    end
end

-- Giao diện chung; các module được giữ trong phạm vi riêng để tránh trùng tên biến.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local function getUiParent()
	local ok, res = pcall(function()
		return gethui and gethui() or CoreGui
	end)
	if ok and res then
		local testOk = pcall(function()
			local f = Instance.new("Folder")
			f.Parent = res
			f:Destroy()
		end)
		if testOk then return res end
	end
	return playerGui
end

local uiParent = getUiParent()
if uiParent:FindFirstChild("RingtaStyleHub") then
	uiParent.RingtaStyleHub:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "RingtaStyleHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 10000
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = uiParent

-- =========================
-- 1. MÀU GIAO DIỆN (CÓ ĐEN & TRẮNG) + LƯU TỰ ĐỘNG
-- =========================
local MENU_THEMES = {
	{ name = "Hồng Trầm VIP", win = Color3.fromRGB(24, 15, 19),   side = Color3.fromRGB(31, 18, 24),   card = Color3.fromRGB(38, 22, 30),   hov = Color3.fromRGB(48, 28, 38),   accent = Color3.fromRGB(242, 138, 186), stroke = Color3.fromRGB(68, 42, 54),   text = Color3.fromRGB(238, 226, 232), isLight = false },
	{ name = "Xanh Băng VIP", win = Color3.fromRGB(15, 20, 28),   side = Color3.fromRGB(19, 26, 36),   card = Color3.fromRGB(25, 34, 47),   hov = Color3.fromRGB(33, 45, 62),   accent = Color3.fromRGB(110, 205, 255), stroke = Color3.fromRGB(45, 62, 84),   text = Color3.fromRGB(228, 242, 252), isLight = false },
	{ name = "Tím Huyền Bí",  win = Color3.fromRGB(21, 16, 30),   side = Color3.fromRGB(27, 20, 39),   card = Color3.fromRGB(35, 26, 50),   hov = Color3.fromRGB(46, 34, 65),   accent = Color3.fromRGB(195, 135, 255), stroke = Color3.fromRGB(62, 46, 86),   text = Color3.fromRGB(238, 228, 252), isLight = false },
	{ name = "Lục Bảo Tối",   win = Color3.fromRGB(14, 23, 20),   side = Color3.fromRGB(18, 30, 26),   card = Color3.fromRGB(24, 39, 34),   hov = Color3.fromRGB(32, 52, 45),   accent = Color3.fromRGB(95, 240, 175),  stroke = Color3.fromRGB(42, 68, 59),   text = Color3.fromRGB(224, 248, 238), isLight = false },
	{ name = "Đen Tuyền",     win = Color3.fromRGB(10, 10, 12),   side = Color3.fromRGB(16, 16, 19),   card = Color3.fromRGB(24, 24, 28),   hov = Color3.fromRGB(34, 34, 40),   accent = Color3.fromRGB(245, 245, 250), stroke = Color3.fromRGB(58, 58, 66),   text = Color3.fromRGB(245, 245, 250), isLight = false },
	{ name = "Trắng Sáng",    win = Color3.fromRGB(244, 246, 250), side = Color3.fromRGB(232, 236, 242), card = Color3.fromRGB(255, 255, 255), hov = Color3.fromRGB(218, 224, 234), accent = Color3.fromRGB(22, 24, 28),    stroke = Color3.fromRGB(190, 196, 208), text = Color3.fromRGB(20, 22, 26),    isLight = true }
}

local ICON_PRESETS = { "🌸", "💮", "⚙️", "🔑", "📡", "✦" }

local canWrite = (typeof(writefile) == "function")
local canRead  = (typeof(readfile) == "function" and typeof(isfile) == "function")
local canDel   = (typeof(delfile) == "function" and typeof(isfile) == "function")
local gEnv     = (typeof(getgenv) == "function") and getgenv() or _G

local function autoSaveJSON(fileKey, dataTable)
	gEnv["_HubV31_" .. fileKey] = dataTable
	if canWrite then
		pcall(function()
			writefile("RingtaHubV31_" .. fileKey .. ".json", HttpService:JSONEncode(dataTable))
		end)
	end
end

local function loadModuleJSON(fileKey)
	local decoded = nil
	if canRead then
		pcall(function()
			local fname = "RingtaHubV31_" .. fileKey .. ".json"
			if isfile(fname) then
				decoded = HttpService:JSONDecode(readfile(fname))
			end
		end)
	end
	if type(decoded) ~= "table" and type(gEnv["_HubV31_" .. fileKey]) == "table" then
		decoded = gEnv["_HubV31_" .. fileKey]
	end
	return type(decoded) == "table" and decoded or nil
end

local function resetModuleJSON(fileKey, defaultTable)
	gEnv["_HubV31_" .. fileKey] = defaultTable
	if canDel then
		pcall(function()
			local fname = "RingtaHubV31_" .. fileKey .. ".json"
			if isfile(fname) then
				delfile(fname)
			end
		end)
	end
	if canWrite and defaultTable then
		pcall(function()
			writefile("RingtaHubV31_" .. fileKey .. ".json", HttpService:JSONEncode(defaultTable))
		end)
	end
end

local DEFAULT_MENU_CFG = {
	ThemeIndex = 1,
	CustomHue = 0.92,
	UseCustom = false,

	-- Đổi màu card & đổi màu chữ riêng
	CustomCardColor = false,
	CardHue = 0.92,
	CardSat = 0.38,
	CardVal = 0.16,

	CustomTextColor = false,
	TextHue = 0.92,
	TextSat = 0.06,
	TextVal = 0.95,

	-- Icon chính & Viền / Hào quang / Nháy Rainbow (bật tắt độc lập)
	BrandIcon = "🌸",
	RainbowBorder = true,
	RainbowAura = true,
	RainbowBlink = true,
	RainbowWidth = 2.2,
	AuraStrength = 0.65,
	RainbowSpeed = 1.8,

	-- Vị trí lưu tự động
	IconX = nil,
	IconY = nil,
	WinX = nil,
	WinY = nil
}

local HUB_MENU_CFG = {}
for k, v in pairs(DEFAULT_MENU_CFG) do
	HUB_MENU_CFG[k] = v
end

local savedMenu = loadModuleJSON("MenuTheme")
if savedMenu then
	for k, v in pairs(savedMenu) do
		if HUB_MENU_CFG[k] ~= nil and type(v) == type(HUB_MENU_CFG[k]) then
			HUB_MENU_CFG[k] = v
		end
	end
end

local function saveMenuAuto()
	autoSaveJSON("MenuTheme", HUB_MENU_CFG)
end

local function getTheme()
	local base
	if HUB_MENU_CFG.UseCustom then
		local h = math.clamp(HUB_MENU_CFG.CustomHue, 0, 1)
		base = {
			win    = Color3.fromHSV(h, 0.36, 0.09),
			side   = Color3.fromHSV(h, 0.40, 0.12),
			card   = Color3.fromHSV(h, 0.38, 0.15),
			hov    = Color3.fromRGB(48, 28, 38),
			accent = Color3.fromHSV(h, 0.48, 0.95),
			stroke = Color3.fromHSV(h, 0.36, 0.27),
			text   = Color3.fromHSV(h, 0.06, 0.95),
			isLight = false
		}
		base.hov = Color3.fromHSV(h, 0.40, 0.20)
	else
		local p = MENU_THEMES[HUB_MENU_CFG.ThemeIndex] or MENU_THEMES[1]
		base = {
			win = p.win,
			side = p.side,
			card = p.card,
			hov = p.hov,
			accent = p.accent,
			stroke = p.stroke,
			text = p.text,
			isLight = p.isLight == true
		}
	end

	if HUB_MENU_CFG.CustomCardColor then
		base.card = Color3.fromHSV(
			math.clamp(HUB_MENU_CFG.CardHue, 0, 1),
			math.clamp(HUB_MENU_CFG.CardSat, 0, 1),
			math.clamp(HUB_MENU_CFG.CardVal, 0.04, 0.98)
		)
	end

	if HUB_MENU_CFG.CustomTextColor then
		base.text = Color3.fromHSV(
			math.clamp(HUB_MENU_CFG.TextHue, 0, 1),
			math.clamp(HUB_MENU_CFG.TextSat, 0, 1),
			math.clamp(HUB_MENU_CFG.TextVal, 0.05, 1.0)
		)
	end

	base.muted = base.text:Lerp(base.win, 0.45)
	base.off   = base.card:Lerp(base.stroke, 0.55)
	return base
end

-- =========================
-- 2. Ô VUÔNG THU GỌN (MŨI TÊN ĐỎ) & CỬA SỔ CHÍNH + HÀO QUANG RAINBOW
-- =========================
local RADIAL_GLOW_ID = "rbxassetid://1316045217"

local rainbowSeq = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromHSV(0.00, 0.90, 1.00)),
	ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.17, 0.90, 1.00)),
	ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33, 0.90, 1.00)),
	ColorSequenceKeypoint.new(0.50, Color3.fromHSV(0.50, 0.90, 1.00)),
	ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.67, 0.90, 1.00)),
	ColorSequenceKeypoint.new(0.83, Color3.fromHSV(0.83, 0.90, 1.00)),
	ColorSequenceKeypoint.new(1.00, Color3.fromHSV(1.00, 0.90, 1.00))
})

-- Hào quang Rainbow cho ô vuông thu gọn
local miniAura = Instance.new("ImageLabel")
miniAura.Name = "MiniRainbowAura"
miniAura.Size = UDim2.new(1, 24, 1, 24)
miniAura.Position = UDim2.fromOffset(-12, -12)
miniAura.BackgroundTransparency = 1
miniAura.Image = RADIAL_GLOW_ID
miniAura.ImageColor3 = Color3.fromRGB(255, 255, 255)
miniAura.ImageTransparency = 0.4
miniAura.ScaleType = Enum.ScaleType.Slice
miniAura.SliceCenter = Rect.new(128, 128, 128, 128)
miniAura.Visible = false
miniAura.ZIndex = 0
miniAura.Parent = gui

local miniAuraGrad = Instance.new("UIGradient")
miniAuraGrad.Color = rainbowSeq
miniAuraGrad.Parent = miniAura

local miniBtn = Instance.new("TextButton")
miniBtn.Name = "MiniToggle"
miniBtn.Size = UDim2.fromOffset(46, 46)
miniBtn.Position = UDim2.new(0.05, 0, 0.35, 0)
miniBtn.Text = HUB_MENU_CFG.BrandIcon
miniBtn.Font = Enum.Font.GothamBlack
miniBtn.TextSize = 18
miniBtn.Visible = false
miniBtn.Active = true
miniBtn.Draggable = true
miniBtn.ZIndex = 2
miniBtn.Parent = gui
Instance.new("UICorner", miniBtn).CornerRadius = UDim.new(0, 12)
local miniStroke = Instance.new("UIStroke", miniBtn)
miniStroke.Thickness = HUB_MENU_CFG.RainbowWidth
miniStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local miniRainbowGrad = Instance.new("UIGradient")
miniRainbowGrad.Color = rainbowSeq
miniRainbowGrad.Enabled = HUB_MENU_CFG.RainbowBorder
miniRainbowGrad.Parent = miniStroke

-- Hào quang Rainbow cho cửa sổ menu chính
local winAura = Instance.new("ImageLabel")
winAura.Name = "WinRainbowAura"
winAura.Size = UDim2.new(1, 34, 1, 34)
winAura.Position = UDim2.fromOffset(-17, -17)
winAura.BackgroundTransparency = 1
winAura.Image = RADIAL_GLOW_ID
winAura.ImageColor3 = Color3.fromRGB(255, 255, 255)
winAura.ImageTransparency = 0.45
winAura.ScaleType = Enum.ScaleType.Slice
winAura.SliceCenter = Rect.new(128, 128, 128, 128)
winAura.ZIndex = 0
winAura.Parent = gui

local winAuraGrad = Instance.new("UIGradient")
winAuraGrad.Color = rainbowSeq
winAuraGrad.Parent = winAura

local win = Instance.new("Frame")
win.Name = "MainWindow"
win.Size = UDim2.fromOffset(560, 315)
win.Position = UDim2.new(0.5, -280, 0.5, -157)
win.BorderSizePixel = 0
win.Active = true
win.Draggable = true
win.ZIndex = 2
win.Parent = gui
Instance.new("UICorner", win).CornerRadius = UDim.new(0, 14)
local winStroke = Instance.new("UIStroke", win)
winStroke.Thickness = HUB_MENU_CFG.RainbowWidth
winStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local winRainbowGrad = Instance.new("UIGradient")
winRainbowGrad.Color = rainbowSeq
winRainbowGrad.Enabled = HUB_MENU_CFG.RainbowBorder
winRainbowGrad.Parent = winStroke

local function syncAuraBounds()
	local extraWin = math.floor(18 + HUB_MENU_CFG.AuraStrength * 26)
	winAura.Size = UDim2.new(1, extraWin * 2, 1, extraWin * 2)
	winAura.Position = UDim2.fromOffset(
		win.Position.X.Offset - extraWin,
		win.Position.Y.Offset - extraWin
	)
	winAura.Position = UDim2.new(
		win.Position.X.Scale,
		win.Position.X.Offset - extraWin,
		win.Position.Y.Scale,
		win.Position.Y.Offset - extraWin
	)
	winAura.Visible = win.Visible and HUB_MENU_CFG.RainbowAura

	local extraMini = math.floor(12 + HUB_MENU_CFG.AuraStrength * 18)
	miniAura.Size = UDim2.new(1, extraMini * 2, 1, extraMini * 2)
	miniAura.Position = UDim2.new(
		miniBtn.Position.X.Scale,
		miniBtn.Position.X.Offset - extraMini,
		miniBtn.Position.Y.Scale,
		miniBtn.Position.Y.Offset - extraMini
	)
	miniAura.Visible = miniBtn.Visible and HUB_MENU_CFG.RainbowAura
end

task.defer(function()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	if HUB_MENU_CFG.IconX and HUB_MENU_CFG.IconY then
		miniBtn.Position = UDim2.fromOffset(
			math.clamp(HUB_MENU_CFG.IconX, 0, math.max(0, vp.X - 46)),
			math.clamp(HUB_MENU_CFG.IconY, 0, math.max(0, vp.Y - 46))
		)
	end
	if HUB_MENU_CFG.WinX and HUB_MENU_CFG.WinY then
		local wx = win.AbsoluteSize.X > 0 and win.AbsoluteSize.X or 560
		local wy = win.AbsoluteSize.Y > 0 and win.AbsoluteSize.Y or 315
		win.Position = UDim2.fromOffset(
			math.clamp(HUB_MENU_CFG.WinX, 0, math.max(0, vp.X - wx)),
			math.clamp(HUB_MENU_CFG.WinY, 0, math.max(0, vp.Y - wy))
		)
	end
	syncAuraBounds()
end)

local posTimer = nil
local function autoSavePos()
	syncAuraBounds()
	if miniBtn.AbsoluteSize.X > 0 then
		HUB_MENU_CFG.IconX = math.floor(miniBtn.AbsolutePosition.X + 0.5)
		HUB_MENU_CFG.IconY = math.floor(miniBtn.AbsolutePosition.Y + 0.5)
	end
	if win.AbsoluteSize.X > 0 then
		HUB_MENU_CFG.WinX = math.floor(win.AbsolutePosition.X + 0.5)
		HUB_MENU_CFG.WinY = math.floor(win.AbsolutePosition.Y + 0.5)
	end
	if posTimer then task.cancel(posTimer) end
	posTimer = task.delay(0.15, function()
		posTimer = nil
		saveMenuAuto()
	end)
end
miniBtn:GetPropertyChangedSignal("AbsolutePosition"):Connect(autoSavePos)
win:GetPropertyChangedSignal("AbsolutePosition"):Connect(autoSavePos)
miniBtn:GetPropertyChangedSignal("Visible"):Connect(syncAuraBounds)
win:GetPropertyChangedSignal("Visible"):Connect(syncAuraBounds)

-- =========================
-- 3. CỘT TRÁI (SIDEBAR)
-- =========================
local side = Instance.new("Frame")
side.Size = UDim2.new(0, 88, 1, 0)
side.BorderSizePixel = 0
side.ZIndex = 3
side.Parent = win
Instance.new("UICorner", side).CornerRadius = UDim.new(0, 14)

local sideFix = Instance.new("Frame")
sideFix.Size = UDim2.new(0, 14, 1, 0)
sideFix.Position = UDim2.new(1, -14, 0, 0)
sideFix.BorderSizePixel = 0
sideFix.ZIndex = 3
sideFix.Parent = side

local sideSep = Instance.new("Frame")
sideSep.Size = UDim2.new(0, 1, 1, 0)
sideSep.Position = UDim2.new(1, -1, 0, 0)
sideSep.BorderSizePixel = 0
sideSep.ZIndex = 4
sideSep.Parent = side

local topLogo = Instance.new("TextLabel")
topLogo.Size = UDim2.fromOffset(36, 36)
topLogo.Position = UDim2.new(0.5, -18, 0, 10)
topLogo.Text = HUB_MENU_CFG.BrandIcon
topLogo.Font = Enum.Font.GothamBold
topLogo.TextSize = 17
topLogo.ZIndex = 4
topLogo.Parent = side
Instance.new("UICorner", topLogo).CornerRadius = UDim.new(1, 0)
local logoStroke = Instance.new("UIStroke", topLogo)
logoStroke.Thickness = 1.5

local navScroll = Instance.new("ScrollingFrame")
navScroll.Size = UDim2.new(1, -10, 1, -104)
navScroll.Position = UDim2.fromOffset(5, 52)
navScroll.BackgroundTransparency = 1
navScroll.ScrollBarThickness = 2
navScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
navScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
navScroll.ZIndex = 4
navScroll.Parent = side

local navList = Instance.new("UIListLayout", navScroll)
navList.Padding = UDim.new(0, 5)
navList.HorizontalAlignment = Enum.HorizontalAlignment.Center
navList.SortOrder = Enum.SortOrder.LayoutOrder

local avBox = Instance.new("Frame")
avBox.Size = UDim2.fromOffset(36, 36)
avBox.Position = UDim2.new(0.5, -18, 1, -44)
avBox.ZIndex = 4
avBox.Parent = side
Instance.new("UICorner", avBox).CornerRadius = UDim.new(1, 0)

local avImg = Instance.new("ImageLabel")
avImg.Size = UDim2.new(1, -4, 1, -4)
avImg.Position = UDim2.fromOffset(2, 2)
avImg.BackgroundTransparency = 1
avImg.Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150"
avImg.ZIndex = 4
avImg.Parent = avBox
Instance.new("UICorner", avImg).CornerRadius = UDim.new(1, 0)

local onlineDot = Instance.new("Frame")
onlineDot.Size = UDim2.fromOffset(9, 9)
onlineDot.Position = UDim2.new(1, -8, 1, -8)
onlineDot.BackgroundColor3 = Color3.fromRGB(90, 235, 140)
onlineDot.BorderSizePixel = 0
onlineDot.ZIndex = 5
onlineDot.Parent = avBox
Instance.new("UICorner", onlineDot).CornerRadius = UDim.new(1, 0)
local dotStroke = Instance.new("UIStroke", onlineDot)
dotStroke.Thickness = 1.5

-- =========================
-- 4. VÙNG NỘI DUNG BÊN PHẢI
-- =========================
local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -88, 1, 0)
contentArea.Position = UDim2.fromOffset(88, 0)
contentArea.BackgroundTransparency = 1
contentArea.ZIndex = 3
contentArea.Parent = win

local header = Instance.new("Frame")
header.Size = UDim2.new(1, -24, 0, 42)
header.Position = UDim2.fromOffset(12, 8)
header.BackgroundTransparency = 1
header.ZIndex = 4
header.Parent = contentArea

local headerIcon = Instance.new("TextLabel")
headerIcon.Size = UDim2.fromOffset(22, 24)
headerIcon.Position = UDim2.new(0, 0, 0.5, -12)
headerIcon.BackgroundTransparency = 1
headerIcon.Text = HUB_MENU_CFG.BrandIcon
headerIcon.TextSize = 14
headerIcon.ZIndex = 4
headerIcon.Parent = header

local headerTitle = Instance.new("TextLabel")
headerTitle.Size = UDim2.new(0, 185, 1, 0)
headerTitle.Position = UDim2.fromOffset(24, 0)
headerTitle.BackgroundTransparency = 1
headerTitle.Text = "Cài Đặt Menu"
headerTitle.Font = Enum.Font.GothamBold
headerTitle.TextSize = 15
headerTitle.TextXAlignment = Enum.TextXAlignment.Left
headerTitle.ZIndex = 4
headerTitle.Parent = header

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.fromOffset(155, 28)
searchBox.Position = UDim2.new(1, -185, 0.5, -14)
searchBox.PlaceholderText = "🔍 Tìm kiếm..."
searchBox.Text = ""
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 11.5
searchBox.ClearTextOnFocus = false
searchBox.ZIndex = 4
searchBox.Parent = header
Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 8)
local searchStroke = Instance.new("UIStroke", searchBox)
searchStroke.Thickness = 1

local dashBtn = Instance.new("TextButton")
dashBtn.Size = UDim2.fromOffset(24, 24)
dashBtn.Position = UDim2.new(1, -24, 0.5, -12)
dashBtn.BackgroundTransparency = 1
dashBtn.Text = "—"
dashBtn.Font = Enum.Font.GothamBold
dashBtn.TextSize = 14
dashBtn.ZIndex = 4
dashBtn.Parent = header

local headerLine = Instance.new("Frame")
headerLine.Size = UDim2.new(1, -24, 0, 1)
headerLine.Position = UDim2.fromOffset(12, 52)
headerLine.BorderSizePixel = 0
headerLine.ZIndex = 4
headerLine.Parent = contentArea

-- =========================
-- 5. COMPONENT BUILDER
-- =========================
local tabItems = {}
local activeTabKey = nil
local allSearchables = {}
local themeTargets = {
	cards = {},
	strokes = { searchStroke },
	buttons = {},
	textMain = { headerTitle, searchBox },
	textMuted = { dashBtn },
	accents = { logoStroke },
	pillsOn = {},
	sliderFills = {},
	sliderKnobs = {}
}

local function registerText(lbl, isMuted)
	if isMuted then
		table.insert(themeTargets.textMuted, lbl)
	else
		table.insert(themeTargets.textMain, lbl)
	end
	return lbl
end

local function selectTab(key)
	activeTabKey = key
	local target = tabItems[key]
	if not target then return end
	local th = getTheme()

	headerIcon.Text = HUB_MENU_CFG.BrandIcon
	headerIcon.TextColor3 = th.accent
	headerTitle.Text = target.fullTitle

	for k, t in pairs(tabItems) do
		local active = (k == key)
		t.scroll.Visible = active
		t.bar.Visible = active
		t.bar.BackgroundColor3 = th.accent
		t.btn.BackgroundColor3 = th.card
		t.btn.BackgroundTransparency = active and 0.25 or 1
		t.icLbl.TextColor3 = active and th.accent or th.muted
		t.txLbl.TextColor3 = active and th.text or th.muted
		t.txLbl.Font = active and Enum.Font.GothamBold or Enum.Font.GothamMedium
	end
end

local function createFeatureTab(key, ico, shortLabel, fullTitle, order)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 44)
	btn.BackgroundTransparency = 1
	btn.Text = ""
	btn.BorderSizePixel = 0
	btn.LayoutOrder = order
	btn.ZIndex = 4
	btn.Parent = navScroll
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromOffset(3, 18)
	bar.Position = UDim2.new(0, 2, 0.5, -9)
	bar.BorderSizePixel = 0
	bar.Visible = false
	bar.ZIndex = 5
	bar.Parent = btn
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local icLbl = Instance.new("TextLabel")
	icLbl.Size = UDim2.new(1, 0, 0, 18)
	icLbl.Position = UDim2.fromOffset(0, 5)
	icLbl.BackgroundTransparency = 1
	icLbl.Text = ico
	icLbl.Font = Enum.Font.GothamBold
	icLbl.TextSize = 13
	icLbl.ZIndex = 5
	icLbl.Parent = btn

	local txLbl = Instance.new("TextLabel")
	txLbl.Size = UDim2.new(1, -4, 0, 14)
	txLbl.Position = UDim2.fromOffset(2, 23)
	txLbl.BackgroundTransparency = 1
	txLbl.Text = shortLabel
	txLbl.Font = Enum.Font.GothamMedium
	txLbl.TextSize = 9.5
	txLbl.TextTruncate = Enum.TextTruncate.AtEnd
	txLbl.ZIndex = 5
	txLbl.Parent = btn

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, -24, 1, -60)
	scroll.Position = UDim2.fromOffset(12, 58)
	scroll.BackgroundTransparency = 1
	scroll.ScrollBarThickness = 3
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.Visible = false
	scroll.ZIndex = 4
	scroll.Parent = contentArea

	local cols = Instance.new("Frame")
	cols.Size = UDim2.new(1, 0, 0, 0)
	cols.AutomaticSize = Enum.AutomaticSize.Y
	cols.BackgroundTransparency = 1
	cols.ZIndex = 4
	cols.Parent = scroll

	local hLayout = Instance.new("UIListLayout", cols)
	hLayout.FillDirection = Enum.FillDirection.Horizontal
	hLayout.Padding = UDim.new(0, 10)
	hLayout.SortOrder = Enum.SortOrder.LayoutOrder

	local leftFuncCol = Instance.new("Frame")
	leftFuncCol.Size = UDim2.new(0.5, -5, 0, 0)
	leftFuncCol.AutomaticSize = Enum.AutomaticSize.Y
	leftFuncCol.BackgroundTransparency = 1
	leftFuncCol.LayoutOrder = 1
	leftFuncCol.ZIndex = 4
	leftFuncCol.Parent = cols
	local lList = Instance.new("UIListLayout", leftFuncCol)
	lList.Padding = UDim.new(0, 10)
	lList.SortOrder = Enum.SortOrder.LayoutOrder

	local rightSetCol = Instance.new("Frame")
	rightSetCol.Size = UDim2.new(0.5, -5, 0, 0)
	rightSetCol.AutomaticSize = Enum.AutomaticSize.Y
	rightSetCol.BackgroundTransparency = 1
	rightSetCol.LayoutOrder = 2
	rightSetCol.ZIndex = 4
	rightSetCol.Parent = cols
	local rList = Instance.new("UIListLayout", rightSetCol)
	rList.Padding = UDim.new(0, 10)
	rList.SortOrder = Enum.SortOrder.LayoutOrder

	tabItems[key] = {
		btn = btn, bar = bar, icLbl = icLbl, txLbl = txLbl,
		scroll = scroll, ico = ico, fullTitle = fullTitle
	}

	btn.MouseButton1Click:Connect(function()
		selectTab(key)
	end)

	return leftFuncCol, rightSetCol
end

local function makeCard(parentCol, titleText, rightBadge, order)
	local th = getTheme()
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 0)
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.BackgroundColor3 = th.card
	card.BorderSizePixel = 0
	card.LayoutOrder = order
	card.ZIndex = 4
	card.Parent = parentCol
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
	local st = Instance.new("UIStroke", card)
	st.Color = th.stroke
	st.Thickness = 1

	table.insert(themeTargets.cards, card)
	table.insert(themeTargets.strokes, st)

	local pad = Instance.new("UIPadding", card)
	pad.PaddingTop = UDim.new(0, 9)
	pad.PaddingBottom = UDim.new(0, 10)
	pad.PaddingLeft = UDim.new(0, 11)
	pad.PaddingRight = UDim.new(0, 11)

	local list = Instance.new("UIListLayout", card)
	list.Padding = UDim.new(0, 8)
	list.SortOrder = Enum.SortOrder.LayoutOrder

	local topRow = Instance.new("Frame")
	topRow.Size = UDim2.new(1, 0, 0, 18)
	topRow.BackgroundTransparency = 1
	topRow.LayoutOrder = 0
	topRow.ZIndex = 5
	topRow.Parent = card

	local tLbl = registerText(Instance.new("TextLabel"), false)
	tLbl.Size = UDim2.new(0.75, 0, 1, 0)
	tLbl.BackgroundTransparency = 1
	tLbl.Text = titleText
	tLbl.Font = Enum.Font.GothamBold
	tLbl.TextSize = 12
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.ZIndex = 5
	tLbl.Parent = topRow

	local bLbl = registerText(Instance.new("TextLabel"), true)
	bLbl.Size = UDim2.new(0.25, 0, 1, 0)
	bLbl.Position = UDim2.new(0.75, 0, 0, 0)
	bLbl.BackgroundTransparency = 1
	bLbl.Text = "—  " .. (rightBadge or "🌸")
	bLbl.Font = Enum.Font.GothamBold
	bLbl.TextSize = 11
	bLbl.TextXAlignment = Enum.TextXAlignment.Right
	bLbl.ZIndex = 5
	bLbl.Parent = topRow

	return card
end

local function addToggle(card, labelText, order, defaultOn, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 24)
	row.BackgroundTransparency = 1
	row.LayoutOrder = order
	row.ZIndex = 5
	row.Parent = card

	local lbl = registerText(Instance.new("TextLabel"), false)
	lbl.Size = UDim2.new(1, -46, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 5
	lbl.Parent = row

	local pill = Instance.new("TextButton")
	pill.Size = UDim2.fromOffset(36, 18)
	pill.Position = UDim2.new(1, -36, 0.5, -9)
	pill.Text = ""
	pill.BorderSizePixel = 0
	pill.ZIndex = 5
	pill.Parent = row
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(12, 12)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.BorderSizePixel = 0
	knob.ZIndex = 6
	knob.Parent = pill
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local stateOn = defaultOn or false
	table.insert(themeTargets.pillsOn, { pill = pill, isOn = function() return stateOn end })

	local function render(anim)
		local th = getTheme()
		pill.BackgroundColor3 = stateOn and th.accent or th.off
		local pos = stateOn and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)
		if anim then
			TweenService:Create(knob, TweenInfo.new(0.14), { Position = pos }):Play()
		else
			knob.Position = pos
		end
	end
	render(false)

	pill.MouseButton1Click:Connect(function()
		stateOn = not stateOn
		render(true)
		if callback then callback(stateOn) end
	end)

	table.insert(allSearchables, { frame = row, text = string.lower(labelText) })
	return function(newVal)
		stateOn = newVal
		render(false)
	end
end

local function addSlider(card, labelText, order, minV, maxV, step, defaultV, callback)
	local th = getTheme()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 34)
	row.BackgroundTransparency = 1
	row.LayoutOrder = order
	row.ZIndex = 5
	row.Parent = card

	local lbl = registerText(Instance.new("TextLabel"), false)
	lbl.Size = UDim2.new(1, -54, 0, 16)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 5
	lbl.Parent = row

	local box = registerText(Instance.new("TextBox"), false)
	box.Size = UDim2.fromOffset(46, 16)
	box.Position = UDim2.new(1, -46, 0, 0)
	box.BackgroundColor3 = th.hov
	box.Text = tostring(defaultV)
	box.Font = Enum.Font.GothamBold
	box.TextSize = 10
	box.ZIndex = 5
	box.Parent = row
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)
	table.insert(themeTargets.buttons, box)

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, 0, 0, 4)
	track.Position = UDim2.fromOffset(0, 24)
	track.BackgroundColor3 = th.off
	track.BorderSizePixel = 0
	track.Active = true
	track.ZIndex = 5
	track.Parent = row
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = th.accent
	fill.BorderSizePixel = 0
	fill.ZIndex = 6
	fill.Parent = track
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
	table.insert(themeTargets.sliderFills, fill)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(11, 11)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.BackgroundColor3 = th.accent
	knob.BorderSizePixel = 0
	knob.ZIndex = 7
	knob.Parent = track
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
	table.insert(themeTargets.sliderKnobs, knob)

	local function snap(n)
		n = math.clamp(n, minV, maxV)
		local inv = 1 / step
		return math.floor(n * inv + 0.5) / inv
	end

	local cur = snap(defaultV)
	local function applyV(n, fromBox, fireCb)
		cur = snap(n)
		local alpha = (cur - minV) / math.max(1e-5, maxV - minV)
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		knob.Position = UDim2.new(alpha, 0, 0.5, 0)
		if not fromBox then box.Text = tostring(cur) end
		if fireCb and callback then callback(cur) end
	end
	applyV(cur, false, false)

	box.FocusLost:Connect(function()
		local num = tonumber(box.Text)
		if num then applyV(num, false, true) else box.Text = tostring(cur) end
	end)

	local hold = false
	local function setByX(x)
		local w = track.AbsoluteSize.X
		if w > 0 then
			local alpha = math.clamp((x - track.AbsolutePosition.X) / w, 0, 1)
			applyV(minV + alpha * (maxV - minV), false, true)
		end
	end

	track.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			hold = true
			setByX(inp.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if hold and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			setByX(inp.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			hold = false
		end
	end)

	table.insert(allSearchables, { frame = row, text = string.lower(labelText) })
	return function(newVal)
		applyV(newVal, false, false)
	end
end

local function addButton(card, labelText, order, callback)
	local btn = registerText(Instance.new("TextButton"), false)
	btn.Size = UDim2.new(1, 0, 0, 27)
	btn.BackgroundColor3 = getTheme().hov
	btn.Text = labelText
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.BorderSizePixel = 0
	btn.LayoutOrder = order
	btn.ZIndex = 5
	btn.Parent = card
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
	table.insert(themeTargets.buttons, btn)

	btn.MouseButton1Click:Connect(function()
		if callback then callback(btn) end
	end)

	table.insert(allSearchables, { frame = btn, text = string.lower(labelText) })
	return btn
end

local function addInput(card, placeholder, order, initialText, onCommit)
	local box = registerText(Instance.new("TextBox"), false)
	box.Size = UDim2.new(1, 0, 0, 25)
	box.BackgroundColor3 = getTheme().hov
	box.PlaceholderText = placeholder
	box.Text = initialText or ""
	box.Font = Enum.Font.Gotham
	box.TextSize = 10.5
	box.ClearTextOnFocus = false
	box.BorderSizePixel = 0
	box.LayoutOrder = order
	box.ZIndex = 5
	box.Parent = card
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 7)
	table.insert(themeTargets.buttons, box)

	box.FocusLost:Connect(function()
		if onCommit then onCommit(box.Text, box) end
	end)

	table.insert(allSearchables, { frame = box, text = string.lower(placeholder) })
	return box
end

local function addResetButton(settingsCard, order, onResetFn)
	addButton(settingsCard, "↺  Đặt lại cấu hình", order, function(b)
		if onResetFn then onResetFn() end
		b.Text = "✓  Đã đặt lại cấu hình!"
		task.delay(1.1, function()
			if b.Parent then b.Text = "↺  Đặt lại cấu hình" end
		end)
	end)
end

-- =========================
-- 6. THẺ CÀI ĐẶT: MÀU (CÓ ĐEN & TRẮNG), ICON CHÍNH, VIỀN & HÀO QUANG RAINBOW
-- =========================
local cfgLeftCol, cfgRightCol = createFeatureTab("MenuCfg", HUB_MENU_CFG.BrandIcon, "Cài Đặt", "Cài Đặt Menu", 1)
local colorCard = makeCard(cfgLeftCol, "Màu Sắc (Đen/Trắng/Card/Chữ)", "🎨", 1)
local fxCard = makeCard(cfgRightCol, "Icon, Viền & Hào Quang Rainbow", "🌈", 1)

local function applyMenuVisuals()
	local th = getTheme()

	win.BackgroundColor3 = th.win
	side.BackgroundColor3 = th.side
	sideFix.BackgroundColor3 = th.side
	sideSep.BackgroundColor3 = th.stroke
	topLogo.BackgroundColor3 = th.card
	topLogo.Text = HUB_MENU_CFG.BrandIcon
	topLogo.TextColor3 = th.isLight and th.text or th.accent
	logoStroke.Color = th.accent
	avBox.BackgroundColor3 = th.card
	dotStroke.Color = th.side
	searchBox.BackgroundColor3 = th.card
	searchBox.PlaceholderColor3 = th.muted
	searchStroke.Color = th.stroke
	headerLine.BackgroundColor3 = th.stroke

	miniBtn.BackgroundColor3 = th.side
	miniBtn.Text = HUB_MENU_CFG.BrandIcon
	miniBtn.TextColor3 = th.isLight and th.text or th.accent

	winStroke.Thickness = HUB_MENU_CFG.RainbowWidth
	miniStroke.Thickness = HUB_MENU_CFG.RainbowWidth
	winRainbowGrad.Enabled = HUB_MENU_CFG.RainbowBorder
	miniRainbowGrad.Enabled = HUB_MENU_CFG.RainbowBorder

	if not HUB_MENU_CFG.RainbowBorder then
		winStroke.Color = th.accent
		miniStroke.Color = th.accent
		winStroke.Transparency = 0
		miniStroke.Transparency = 0
	end

	syncAuraBounds()
	if not HUB_MENU_CFG.RainbowAura then
		winAura.ImageTransparency = 1
		miniAura.ImageTransparency = 1
	end

	for _, c in ipairs(themeTargets.cards) do
		if c.Parent then
			c.BackgroundColor3 = th.card
		end
	end
	for _, s in ipairs(themeTargets.strokes) do
		if s.Parent then
			s.Color = th.stroke
		end
	end
	for _, b in ipairs(themeTargets.buttons) do
		if b.Parent then
			b.BackgroundColor3 = th.hov
		end
	end
	for _, lbl in ipairs(themeTargets.textMain) do
		if lbl.Parent then
			lbl.TextColor3 = th.text
			if lbl:IsA("TextBox") then
				lbl.PlaceholderColor3 = th.muted
			end
		end
	end
	for _, lbl in ipairs(themeTargets.textMuted) do
		if lbl.Parent then
			lbl.TextColor3 = th.muted
		end
	end
	for _, p in ipairs(themeTargets.pillsOn) do
		if p.pill.Parent then
			p.pill.BackgroundColor3 = p.isOn() and th.accent or th.off
		end
	end
	for _, f in ipairs(themeTargets.sliderFills) do
		if f.Parent then
			f.BackgroundColor3 = th.accent
		end
	end
	for _, k in ipairs(themeTargets.sliderKnobs) do
		if k.Parent then
			k.BackgroundColor3 = th.accent
		end
	end

	if activeTabKey then
		selectTab(activeTabKey)
	end
end

-- Cột trái: Mẫu màu (Đen/Trắng), Đổi màu card & Đổi màu chữ
local presetBtn = addButton(colorCard, "Mẫu màu: " .. MENU_THEMES[HUB_MENU_CFG.ThemeIndex].name, 1, function(b)
	HUB_MENU_CFG.UseCustom = false
	HUB_MENU_CFG.CustomCardColor = false
	HUB_MENU_CFG.CustomTextColor = false
	HUB_MENU_CFG.ThemeIndex = (HUB_MENU_CFG.ThemeIndex % #MENU_THEMES) + 1
	b.Text = "Mẫu màu: " .. MENU_THEMES[HUB_MENU_CFG.ThemeIndex].name
	applyMenuVisuals()
	saveMenuAuto()
end)

local setHueUI = addSlider(colorCard, "Tông màu chủ đạo (0-360)", 2, 0, 360, 1, math.floor(HUB_MENU_CFG.CustomHue * 360), function(v)
	HUB_MENU_CFG.UseCustom = true
	HUB_MENU_CFG.CustomHue = v / 360
	presetBtn.Text = "Mẫu màu: Tự chỉnh (" .. tostring(v) .. ")"
	applyMenuVisuals()
	saveMenuAuto()
end)

local setCardHueUI = addSlider(colorCard, "Màu card - Tông (0-360)", 3, 0, 360, 1, math.floor(HUB_MENU_CFG.CardHue * 360), function(v)
	HUB_MENU_CFG.CustomCardColor = true
	HUB_MENU_CFG.CardHue = v / 360
	applyMenuVisuals()
	saveMenuAuto()
end)

local setCardValUI = addSlider(colorCard, "Màu card - Độ sáng (%)", 4, 5, 98, 1, math.floor(HUB_MENU_CFG.CardVal * 100), function(v)
	HUB_MENU_CFG.CustomCardColor = true
	HUB_MENU_CFG.CardVal = v / 100
	applyMenuVisuals()
	saveMenuAuto()
end)

local setTextHueUI = addSlider(colorCard, "Màu chữ - Tông (0-360)", 5, 0, 360, 1, math.floor(HUB_MENU_CFG.TextHue * 360), function(v)
	HUB_MENU_CFG.CustomTextColor = true
	HUB_MENU_CFG.TextHue = v / 360
	applyMenuVisuals()
	saveMenuAuto()
end)

local setTextValUI = addSlider(colorCard, "Màu chữ - Độ sáng (%)", 6, 8, 100, 1, math.floor(HUB_MENU_CFG.TextVal * 100), function(v)
	HUB_MENU_CFG.CustomTextColor = true
	HUB_MENU_CFG.TextVal = v / 100
	applyMenuVisuals()
	saveMenuAuto()
end)

-- Cột phải: Thay icon chính, Bật/tắt Viền Rainbow, Hào quang Rainbow, Nháy, Độ đậm rộng & Đặt lại
local iconInputUI = addInput(fxCard, "Icon chính (vd: 🌸, 💮, ⚙️, 🔑, 📡)", 1, HUB_MENU_CFG.BrandIcon, function(txt)
	local clean = txt:match("^%s*(.-)%s*$")
	if clean ~= "" then
		HUB_MENU_CFG.BrandIcon = clean
		applyMenuVisuals()
		saveMenuAuto()
	end
end)

addButton(fxCard, "↻  Đổi nhanh icon: " .. HUB_MENU_CFG.BrandIcon, 2, function(b)
	local idx = 1
	for i, glyph in ipairs(ICON_PRESETS) do
		if glyph == HUB_MENU_CFG.BrandIcon then
			idx = (i % #ICON_PRESETS) + 1
			break
		end
	end
	HUB_MENU_CFG.BrandIcon = ICON_PRESETS[idx]
	iconInputUI.Text = HUB_MENU_CFG.BrandIcon
	applyMenuVisuals()
	saveMenuAuto()
	b.Text = "↻  Đổi nhanh icon: " .. HUB_MENU_CFG.BrandIcon
end)

local setRainbowBorderUI = addToggle(fxCard, "Bật/tắt Viền Rainbow", 3, HUB_MENU_CFG.RainbowBorder, function(on)
	HUB_MENU_CFG.RainbowBorder = on
	applyMenuVisuals()
	saveMenuAuto()
end)

local setRainbowAuraUI = addToggle(fxCard, "Bật/tắt Hào quang Rainbow", 4, HUB_MENU_CFG.RainbowAura, function(on)
	HUB_MENU_CFG.RainbowAura = on
	applyMenuVisuals()
	saveMenuAuto()
end)

local setRainbowBlinkUI = addToggle(fxCard, "Bật/tắt Nhấp nháy viền & hào quang", 5, HUB_MENU_CFG.RainbowBlink, function(on)
	HUB_MENU_CFG.RainbowBlink = on
	saveMenuAuto()
end)

local setRainbowWidthUI = addSlider(fxCard, "Độ đậm rộng Rainbow", 6, 1.0, 5.5, 0.1, HUB_MENU_CFG.RainbowWidth, function(v)
	HUB_MENU_CFG.RainbowWidth = v
	applyMenuVisuals()
	saveMenuAuto()
end)

local setAuraStrengthUI = addSlider(fxCard, "Độ tỏa hào quang Rainbow", 7, 0.1, 1.0, 0.05, HUB_MENU_CFG.AuraStrength, function(v)
	HUB_MENU_CFG.AuraStrength = v
	applyMenuVisuals()
	saveMenuAuto()
end)

local setRainbowSpeedUI = addSlider(fxCard, "Tốc độ Rainbow & nháy", 8, 0.2, 5.0, 0.1, HUB_MENU_CFG.RainbowSpeed, function(v)
	HUB_MENU_CFG.RainbowSpeed = v
	saveMenuAuto()
end)

addResetButton(fxCard, 9, function()
	local keepX, keepY = HUB_MENU_CFG.IconX, HUB_MENU_CFG.IconY
	local keepWX, keepWY = HUB_MENU_CFG.WinX, HUB_MENU_CFG.WinY
	for k, v in pairs(DEFAULT_MENU_CFG) do
		HUB_MENU_CFG[k] = v
	end
	HUB_MENU_CFG.IconX, HUB_MENU_CFG.IconY = keepX, keepY
	HUB_MENU_CFG.WinX, HUB_MENU_CFG.WinY = keepWX, keepWY
	resetModuleJSON("MenuTheme", HUB_MENU_CFG)

	presetBtn.Text = "Mẫu màu: " .. MENU_THEMES[1].name
	setHueUI(math.floor(DEFAULT_MENU_CFG.CustomHue * 360))
	setCardHueUI(math.floor(DEFAULT_MENU_CFG.CardHue * 360))
	setCardValUI(math.floor(DEFAULT_MENU_CFG.CardVal * 100))
	setTextHueUI(math.floor(DEFAULT_MENU_CFG.TextHue * 360))
	setTextValUI(math.floor(DEFAULT_MENU_CFG.TextVal * 100))
	iconInputUI.Text = DEFAULT_MENU_CFG.BrandIcon
	setRainbowBorderUI(DEFAULT_MENU_CFG.RainbowBorder)
	setRainbowAuraUI(DEFAULT_MENU_CFG.RainbowAura)
	setRainbowBlinkUI(DEFAULT_MENU_CFG.RainbowBlink)
	setRainbowWidthUI(DEFAULT_MENU_CFG.RainbowWidth)
	setAuraStrengthUI(DEFAULT_MENU_CFG.AuraStrength)
	setRainbowSpeedUI(DEFAULT_MENU_CFG.RainbowSpeed)
	applyMenuVisuals()
end)

-- =========================
-- 7. TÌM KIẾM, RAINBOW + NHÁY & THU GỌN
-- =========================
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local q = string.lower(searchBox.Text)
	for _, item in ipairs(allSearchables) do
		if item.frame.Parent then
			item.frame.Visible = (q == "" or string.find(item.text, q, 1, true) ~= nil)
		end
	end
end)

local rainbowAngle = 0
local blinkPhase = 0
local hbConn
hbConn = RunService.Heartbeat:Connect(function(dt)
	if not gui.Parent then
		if hbConn then hbConn:Disconnect() end
		return
	end

	local spd = HUB_MENU_CFG.RainbowSpeed
	if HUB_MENU_CFG.RainbowBorder or HUB_MENU_CFG.RainbowAura then
		rainbowAngle = (rainbowAngle + dt * spd * 105) % 360
		winRainbowGrad.Rotation = rainbowAngle
		miniRainbowGrad.Rotation = rainbowAngle
		winAuraGrad.Rotation = -rainbowAngle
		miniAuraGrad.Rotation = -rainbowAngle
	end

	local pulse = 1.0
	if HUB_MENU_CFG.RainbowBlink and (HUB_MENU_CFG.RainbowBorder or HUB_MENU_CFG.RainbowAura) then
		blinkPhase += dt * spd * math.pi * 2
		pulse = 0.5 + 0.5 * math.sin(blinkPhase) -- 0.0 -> 1.0
	end

	if HUB_MENU_CFG.RainbowBorder then
		local baseW = HUB_MENU_CFG.RainbowWidth
		local wScale = HUB_MENU_CFG.RainbowBlink and (0.75 + 0.45 * pulse) or 1.0
		winStroke.Thickness = baseW * wScale
		miniStroke.Thickness = baseW * wScale
		local strokeAlpha = HUB_MENU_CFG.RainbowBlink and (0.42 * (1 - pulse)) or 0
		winStroke.Transparency = strokeAlpha
		miniStroke.Transparency = strokeAlpha
	else
		winStroke.Transparency = 0
		miniStroke.Transparency = 0
	end

	if HUB_MENU_CFG.RainbowAura then
		local maxBright = math.clamp(HUB_MENU_CFG.AuraStrength, 0.1, 1.0)
		local blinkFactor = HUB_MENU_CFG.RainbowBlink and (0.35 + 0.65 * pulse) or 1.0
		-- ImageTransparency: 0 = rõ nhất, 1 = ẩn hẳn
		local alpha = math.clamp(1.0 - (maxBright * 0.72 * blinkFactor), 0.15, 0.95)
		winAura.ImageTransparency = alpha
		miniAura.ImageTransparency = alpha
	else
		winAura.ImageTransparency = 1
		miniAura.ImageTransparency = 1
	end
end)

applyMenuVisuals()
selectTab("MenuCfg")
-- API giao diện dùng chung cho các module tích hợp
local __hubEnv = (typeof(getgenv) == "function") and getgenv() or _G
__hubEnv.__312HubUI = {
    CreateTab = function(key, icon, shortLabel, fullTitle, order, leftTitle, rightTitle)
        local leftCol, rightCol = createFeatureTab(key, icon, shortLabel, fullTitle, order)
        return {
            Left = makeCard(leftCol, leftTitle or "Điều khiển chính", icon, 1),
            Right = makeCard(rightCol, rightTitle or "Tinh chỉnh & cài đặt", icon, 1)
        }
    end,
    AddToggle = addToggle,
    AddSlider = addSlider,
    AddButton = addButton,
    AddInput = addInput,
    SelectTab = selectTab
}


dashBtn.MouseButton1Click:Connect(function()
	win.Visible = false
	miniBtn.Visible = true
	syncAuraBounds()
end)

miniBtn.MouseButton1Click:Connect(function()
	miniBtn.Visible = false
	win.Visible = true
	syncAuraBounds()
end)


-- MODULE AIM
do
-- =================================================================
-- AIMBOT CHẶT + VUỐT NHANH NHẢ LIỀN + LƯU SETTINGS + MENU VIỆT HÓA
-- =================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Camera = workspace.CurrentCamera

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("CleanAimMenuGui") then
    PlayerGui.CleanAimMenuGui:Destroy()
end

-- =================================================================
-- 1. CẤU HÌNH MẶC ĐỊNH & LƯU / TẢI SETTINGS
-- =================================================================
local DefaultConfig = {
    AimbotEnabled = true,
    FOVCircleSize = 241,          -- Chỉnh từ 10 đến 420
    DotSize = 7,                  -- Chỉnh kích thước chấm tâm (2 - 36)
    Smoothness = 0,               -- 0 = Khóa chặt | >0 = Mượt hơn
    TargetPriority = "Crosshair", -- "Crosshair" | "Distance"
    MaxAimDistance = 1000,
    TargetPart = "Head",          -- "Head" | "Torso"
    CheckWall = true,
    TeamCheck = true,

    ReleaseOnSwipe = true,        -- Vuốt nhanh là nhả khóa liền
    FastSwipeDelta = 11,
    SwipeReleaseWindow = 0.28,

    ShowFOV = true,
    ShowDot = true,
    ColorIndex = 1,

    WalkSpeedEnabled = false,
    WalkSpeedValue = 16,
    ShowQuickToggle = false
}

local ColorList = {
    Color3.fromRGB(0, 215, 130),
    Color3.fromRGB(0, 175, 255),
    Color3.fromRGB(255, 85, 85),
    Color3.fromRGB(255, 200, 55),
    Color3.fromRGB(180, 100, 255)
}

local SETTINGS_ATTR = "SavedAimbotSettingsJSON"

local function cloneDefaults()
    local copy = {}
    for k, v in pairs(DefaultConfig) do
        copy[k] = v
    end
    return copy
end

local Config = cloneDefaults()

local function saveSettings()
    pcall(function()
        local payload = {
            AimbotEnabled = Config.AimbotEnabled,
            FOVCircleSize = Config.FOVCircleSize,
            DotSize = Config.DotSize,
            Smoothness = Config.Smoothness,
            TargetPriority = Config.TargetPriority,
            MaxAimDistance = Config.MaxAimDistance,
            TargetPart = Config.TargetPart,
            CheckWall = Config.CheckWall,
            TeamCheck = Config.TeamCheck,
            ReleaseOnSwipe = Config.ReleaseOnSwipe,
            ShowFOV = Config.ShowFOV,
            ShowDot = Config.ShowDot,
            ColorIndex = Config.ColorIndex,
            WalkSpeedEnabled = Config.WalkSpeedEnabled,
            WalkSpeedValue = Config.WalkSpeedValue,
            ShowQuickToggle = Config.ShowQuickToggle
        }
        local encoded = HttpService:JSONEncode(payload)
        LocalPlayer:SetAttribute(SETTINGS_ATTR, encoded)
        if type(writefile) == "function" then pcall(function() writefile("312hub_Aim.json", encoded) end) end
    end)
end

local function loadSettings()
    pcall(function()
        local raw = LocalPlayer:GetAttribute(SETTINGS_ATTR)
        if (type(raw) ~= "string" or raw == "") and type(readfile) == "function" and type(isfile) == "function" then
            pcall(function() if isfile("312hub_Aim.json") then raw = readfile("312hub_Aim.json") end end)
        end
        if type(raw) == "string" and raw ~= "" then
            local decoded = HttpService:JSONDecode(raw)
            if type(decoded) == "table" then
                for k, defaultVal in pairs(DefaultConfig) do
                    if decoded[k] ~= nil and type(decoded[k]) == type(defaultVal) then
                        Config[k] = decoded[k]
                    end
                end
                Config.FOVCircleSize = math.clamp(Config.FOVCircleSize, 10, 420)
                Config.DotSize = math.clamp(Config.DotSize, 2, 36)
                Config.Smoothness = math.clamp(Config.Smoothness, 0, 1)
                Config.MaxAimDistance = math.clamp(Config.MaxAimDistance, 100, 4000)
                Config.WalkSpeedValue = math.clamp(Config.WalkSpeedValue, 16, 60)
                Config.ColorIndex = math.clamp(Config.ColorIndex, 1, #ColorList)
                if Config.TargetPriority ~= "Crosshair" and Config.TargetPriority ~= "Distance" then
                    Config.TargetPriority = "Crosshair"
                end
                if Config.TargetPart ~= "Head" and Config.TargetPart ~= "Torso" then
                    Config.TargetPart = "Head"
                end
            end
        end
    end)
end

loadSettings()

local currentLockedPart = nil
local currentLockedChar = nil
local lastSwipeTime = 0
local lastTouchPos = nil
local lastTouchClock = 0

local function releaseTargetImmediately()
    currentLockedPart = nil
    currentLockedChar = nil
    lastSwipeTime = os.clock()
end

-- Theo dõi thao tác vuốt màn hình: vuốt nhanh là nhả khóa ngay lập tức
UserInputService.TouchStarted:Connect(function(touch)
    lastTouchPos = touch.Position
    lastTouchClock = os.clock()
end)

UserInputService.TouchMoved:Connect(function(touch)
    local now = os.clock()
    if not lastTouchPos then
        lastTouchPos = touch.Position
        lastTouchClock = now
        return
    end

    local delta = (touch.Position - lastTouchPos).Magnitude
    local dtTouch = math.max(0.001, now - lastTouchClock)
    local swipeSpeed = delta / dtTouch

    lastTouchPos = touch.Position
    lastTouchClock = now

    if Config.ReleaseOnSwipe and delta >= 3 then
        lastSwipeTime = now
        if delta >= Config.FastSwipeDelta or swipeSpeed >= 520 then
            releaseTargetImmediately()
        end
    end
end)

UserInputService.TouchEnded:Connect(function()
    lastTouchPos = nil
end)

-- =================================================================
-- 2. OVERLAY: VÒNG TRÒN FOV + CHẤM TRÒN Ở TÂM
-- =================================================================
local gui = Instance.new("ScreenGui")
gui.Name = "CleanAimMenuGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
gui.Parent = PlayerGui

local overlay = Instance.new("Frame")
overlay.Size = UDim2.fromScale(1, 1)
overlay.BackgroundTransparency = 1
overlay.Active = false
overlay.ZIndex = 1
overlay.Parent = gui

local fovCircle = Instance.new("Frame")
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.fromScale(0.5, 0.5)
fovCircle.Size = UDim2.fromOffset(Config.FOVCircleSize * 2, Config.FOVCircleSize * 2)
fovCircle.BackgroundTransparency = 1
fovCircle.Active = false
fovCircle.Visible = Config.ShowFOV
fovCircle.Parent = overlay
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)
local fovStroke = Instance.new("UIStroke", fovCircle)
fovStroke.Thickness = 1.8
fovStroke.Transparency = 0.15

local centerDot = Instance.new("Frame")
centerDot.AnchorPoint = Vector2.new(0.5, 0.5)
centerDot.Position = UDim2.fromScale(0.5, 0.5)
centerDot.Size = UDim2.fromOffset(Config.DotSize, Config.DotSize)
centerDot.BorderSizePixel = 0
centerDot.Active = false
centerDot.Visible = Config.ShowDot
centerDot.Parent = overlay
Instance.new("UICorner", centerDot).CornerRadius = UDim.new(1, 0)

local function getActiveColor()
    return ColorList[Config.ColorIndex] or ColorList[1]
end

local function syncTheme()
    local col = getActiveColor()
    fovStroke.Color = col
    centerDot.BackgroundColor3 = col
end

syncTheme()

-- =================================================================
-- 3. NÚT MỞ MENU + NÚT BẬT/TẮT NHANH
-- =================================================================
local openMenuBtn = Instance.new("TextButton")
openMenuBtn.Size = UDim2.new(0, 66, 0, 42)
openMenuBtn.Position = UDim2.new(0.02, 0, 0.36, 0)
openMenuBtn.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
openMenuBtn.Text = "MENU"
openMenuBtn.TextColor3 = Color3.fromRGB(0, 215, 130)
openMenuBtn.Font = Enum.Font.GothamBold
openMenuBtn.TextSize = 12
openMenuBtn.ZIndex = 5
openMenuBtn.Parent = gui
Instance.new("UICorner", openMenuBtn).CornerRadius = UDim.new(0, 10)
local openStroke = Instance.new("UIStroke", openMenuBtn)
openStroke.Color = Color3.fromRGB(0, 215, 130)
openStroke.Thickness = 1.5

local quickToggleBtn = Instance.new("TextButton")
quickToggleBtn.Size = UDim2.new(0, 128, 0, 38)
quickToggleBtn.Position = UDim2.new(1, -142, 0.14, 0)
quickToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
quickToggleBtn.Font = Enum.Font.GothamBold
quickToggleBtn.TextSize = 11
quickToggleBtn.ZIndex = 5
quickToggleBtn.Parent = gui
Instance.new("UICorner", quickToggleBtn).CornerRadius = UDim.new(0, 10)

local function syncAimbotButton()
    quickToggleBtn.Text = Config.AimbotEnabled and "TỰ ĐỘNG NGẮM: BẬT" or "TỰ ĐỘNG NGẮM: TẮT"
    quickToggleBtn.BackgroundColor3 = Config.AimbotEnabled and Color3.fromRGB(35, 175, 105) or Color3.fromRGB(165, 45, 55)
    quickToggleBtn.Visible = Config.ShowQuickToggle == true
end

syncAimbotButton()

-- =================================================================
-- 4. KHUNG MENU CHÍNH (VIỆT HÓA + LƯU SETTINGS)
-- =================================================================
local window = Instance.new("Frame")
window.Size = UDim2.new(0, 430, 0, 275)
window.Position = UDim2.new(0.5, -215, 0.5, -137)
window.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
window.BackgroundTransparency = 0.05
window.Visible = false
window.ZIndex = 10
window.Parent = gui
Instance.new("UICorner", window).CornerRadius = UDim.new(0, 12)
local winStroke = Instance.new("UIStroke", window)
winStroke.Color = Color3.fromRGB(55, 62, 75)
winStroke.Thickness = 1.5

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 124, 1, -16)
sidebar.Position = UDim2.new(0, 8, 0, 8)
sidebar.BackgroundColor3 = Color3.fromRGB(22, 25, 31)
sidebar.ZIndex = 11
sidebar.Parent = window
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 10)

local brandLabel = Instance.new("TextLabel")
brandLabel.Size = UDim2.new(1, -12, 0, 26)
brandLabel.Position = UDim2.new(0, 10, 0, 4)
brandLabel.BackgroundTransparency = 1
brandLabel.Text = "BẢNG ĐIỀU KHIỂN"
brandLabel.TextColor3 = Color3.fromRGB(0, 215, 130)
brandLabel.Font = Enum.Font.GothamBlack
brandLabel.TextSize = 11
brandLabel.TextXAlignment = Enum.TextXAlignment.Left
brandLabel.ZIndex = 12
brandLabel.Parent = sidebar

local function makeNavBtn(text, yPos)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -12, 0, 30)
    b.Position = UDim2.new(0, 6, 0, yPos)
    b.BackgroundColor3 = Color3.fromRGB(30, 34, 42)
    b.Text = text
    b.TextColor3 = Color3.fromRGB(225, 230, 238)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.ZIndex = 12
    b.Parent = sidebar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    return b
end

local navAim = makeNavBtn("Ngắm mục tiêu", 34)
local navVisual = makeNavBtn("Hiển thị / Vòng", 68)
local navPlayer = makeNavBtn("Nhân vật", 102)

local saveBadge = Instance.new("TextLabel")
saveBadge.Size = UDim2.new(1, -12, 0, 22)
saveBadge.Position = UDim2.new(0, 6, 0, 194)
saveBadge.BackgroundTransparency = 1
saveBadge.Text = "Tự lưu: BẬT"
saveBadge.TextColor3 = Color3.fromRGB(115, 215, 165)
saveBadge.Font = Enum.Font.GothamSemibold
saveBadge.TextSize = 10
saveBadge.ZIndex = 12
saveBadge.Parent = sidebar

local closeBtn = makeNavBtn("Đóng Menu", 224)
closeBtn.BackgroundColor3 = Color3.fromRGB(130, 38, 46)

local rightScroll = Instance.new("ScrollingFrame")
rightScroll.Size = UDim2.new(1, -148, 1, -16)
rightScroll.Position = UDim2.new(0, 140, 0, 8)
rightScroll.BackgroundColor3 = Color3.fromRGB(22, 25, 31)
rightScroll.BorderSizePixel = 0
rightScroll.ScrollBarThickness = 3
rightScroll.CanvasSize = UDim2.new(0, 0, 0, 355)
rightScroll.ZIndex = 11
rightScroll.Parent = window
Instance.new("UICorner", rightScroll).CornerRadius = UDim.new(0, 10)

local pageAim = Instance.new("Frame")
pageAim.Size = UDim2.new(1, 0, 1, 0)
pageAim.BackgroundTransparency = 1
pageAim.Visible = true
pageAim.Parent = rightScroll

local pageVisual = Instance.new("Frame")
pageVisual.Size = UDim2.new(1, 0, 1, 0)
pageVisual.BackgroundTransparency = 1
pageVisual.Visible = false
pageVisual.Parent = rightScroll

local pagePlayer = Instance.new("Frame")
pagePlayer.Size = UDim2.new(1, 0, 1, 0)
pagePlayer.BackgroundTransparency = 1
pagePlayer.Visible = false
pagePlayer.Parent = rightScroll

local function selectTab(name)
    pageAim.Visible = (name == "AIM")
    pageVisual.Visible = (name == "VIS")
    pagePlayer.Visible = (name == "PLY")

    navAim.BackgroundColor3 = (name == "AIM") and Color3.fromRGB(0, 155, 95) or Color3.fromRGB(30, 34, 42)
    navVisual.BackgroundColor3 = (name == "VIS") and Color3.fromRGB(0, 135, 200) or Color3.fromRGB(30, 34, 42)
    navPlayer.BackgroundColor3 = (name == "PLY") and Color3.fromRGB(125, 75, 205) or Color3.fromRGB(30, 34, 42)
end

navAim.MouseButton1Click:Connect(function() selectTab("AIM") end)
navVisual.MouseButton1Click:Connect(function() selectTab("VIS") end)
navPlayer.MouseButton1Click:Connect(function() selectTab("PLY") end)
selectTab("AIM")

local activeSliderDrag = nil
local sliderSyncCallbacks = {}

local function createSliderRow(parent, titleText, yPos, minVal, maxVal, initVal, stepDecimals, onChanged)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -16, 0, 44)
    card.Position = UDim2.new(0, 8, 0, yPos)
    card.BackgroundColor3 = Color3.fromRGB(28, 32, 40)
    card.ZIndex = 12
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.75, 0, 0, 20)
    lbl.Position = UDim2.new(0, 10, 0, 3)
    lbl.BackgroundTransparency = 1
    lbl.Text = titleText
    lbl.TextColor3 = Color3.fromRGB(230, 235, 242)
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 13
    lbl.Parent = card

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0.25, -10, 0, 20)
    valLbl.Position = UDim2.new(0.75, 0, 0, 3)
    valLbl.BackgroundTransparency = 1
    valLbl.TextColor3 = Color3.fromRGB(0, 215, 130)
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextSize = 11
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.ZIndex = 13
    valLbl.Parent = card

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -20, 0, 8)
    track.Position = UDim2.new(0, 10, 0, 28)
    track.BackgroundColor3 = Color3.fromRGB(48, 54, 66)
    track.ZIndex = 13
    track.Parent = card
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 215, 130)
    fill.ZIndex = 14
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local function applyValue(newVal, shouldSave)
        local mult = 10 ^ stepDecimals
        local rounded = math.clamp(math.floor(newVal * mult + 0.5) / mult, minVal, maxVal)
        local norm = (rounded - minVal) / math.max(0.0001, (maxVal - minVal))
        fill.Size = UDim2.new(math.clamp(norm, 0, 1), 0, 1, 0)
        if stepDecimals > 0 then
            valLbl.Text = string.format("%." .. stepDecimals .. "f", rounded)
        else
            valLbl.Text = tostring(math.floor(rounded))
        end
        onChanged(rounded)
        if shouldSave then
            saveSettings()
        end
    end

    local function setFromRatio(ratio)
        ratio = math.clamp(ratio, 0, 1)
        applyValue(minVal + (maxVal - minVal) * ratio, true)
    end

    applyValue(initVal, false)

    table.insert(sliderSyncCallbacks, function(valToSync)
        applyValue(valToSync, false)
    end)

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            activeSliderDrag = function(posX)
                local r = (posX - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X)
                setFromRatio(r)
            end
            activeSliderDrag(input.Position.X)
        end
    end)

    return #sliderSyncCallbacks
end

local function createOptionBtn(parent, text, yPos, onClick)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -16, 0, 32)
    b.Position = UDim2.new(0, 8, 0, yPos)
    b.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
    b.Text = text
    b.TextColor3 = Color3.fromRGB(240, 245, 250)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.ZIndex = 12
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(function()
        onClick(b)
    end)
    return b
end

local function formatPriorityText(val)
    return (val == "Crosshair") and "Ưu tiên mục tiêu: Gần tâm ngắm" or "Ưu tiên mục tiêu: Gần khoảng cách"
end

local function formatPartText(val)
    return (val == "Head") and "Điểm khóa mục tiêu: Đầu (Head)" or "Điểm khóa mục tiêu: Thân (Torso)"
end

-- Trang Ngắm mục tiêu
local fovSliderIdx = createSliderRow(pageAim, "Kích thước vòng FOV (Min 10)", 8, 10, 420, Config.FOVCircleSize, 0, function(v)
    Config.FOVCircleSize = v
end)

local smoothSliderIdx = createSliderRow(pageAim, "Độ mượt (0 = Khóa chặt)", 58, 0, 1, Config.Smoothness, 2, function(v)
    Config.Smoothness = v
end)

local distSliderIdx = createSliderRow(pageAim, "Khoảng cách ngắm tối đa", 108, 100, 4000, Config.MaxAimDistance, 0, function(v)
    Config.MaxAimDistance = v
end)

local swipeBtn = createOptionBtn(pageAim, "Vuốt nhanh nhả liền: " .. (Config.ReleaseOnSwipe and "BẬT" or "TẮT"), 158, function(btn)
    Config.ReleaseOnSwipe = not Config.ReleaseOnSwipe
    btn.Text = "Vuốt nhanh nhả liền: " .. (Config.ReleaseOnSwipe and "BẬT" or "TẮT")
    saveSettings()
end)

local priorityBtn = createOptionBtn(pageAim, formatPriorityText(Config.TargetPriority), 196, function(btn)
    Config.TargetPriority = (Config.TargetPriority == "Crosshair") and "Distance" or "Crosshair"
    btn.Text = formatPriorityText(Config.TargetPriority)
    saveSettings()
end)

local partBtn = createOptionBtn(pageAim, formatPartText(Config.TargetPart), 234, function(btn)
    Config.TargetPart = (Config.TargetPart == "Head") and "Torso" or "Head"
    btn.Text = formatPartText(Config.TargetPart)
    saveSettings()
end)

local wallBtn = createOptionBtn(pageAim, "Kiểm tra vật cản (Wall Check): " .. (Config.CheckWall and "BẬT" or "TẮT"), 272, function(btn)
    Config.CheckWall = not Config.CheckWall
    btn.Text = "Kiểm tra vật cản (Wall Check): " .. (Config.CheckWall and "BẬT" or "TẮT")
    saveSettings()
end)

local teamBtn = createOptionBtn(pageAim, "Kiểm tra đồng đội (Team Check): " .. (Config.TeamCheck and "BẬT" or "TẮT"), 310, function(btn)
    Config.TeamCheck = not Config.TeamCheck
    btn.Text = "Kiểm tra đồng đội (Team Check): " .. (Config.TeamCheck and "BẬT" or "TẮT")
    saveSettings()
end)

-- Trang Hiển thị / Vòng
local showFovBtn = createOptionBtn(pageVisual, "Vòng tròn FOV: " .. (Config.ShowFOV and "HIỆN" or "ẨN"), 8, function(btn)
    Config.ShowFOV = not Config.ShowFOV
    btn.Text = "Vòng tròn FOV: " .. (Config.ShowFOV and "HIỆN" or "ẨN")
    saveSettings()
end)

local showDotBtn = createOptionBtn(pageVisual, "Chấm tròn tâm ngắm: " .. (Config.ShowDot and "HIỆN" or "ẨN"), 46, function(btn)
    Config.ShowDot = not Config.ShowDot
    btn.Text = "Chấm tròn tâm ngắm: " .. (Config.ShowDot and "HIỆN" or "ẨN")
    saveSettings()
end)

local dotSliderIdx = createSliderRow(pageVisual, "Kích thước chấm tâm (Nhỏ / Lớn)", 84, 2, 36, Config.DotSize, 0, function(v)
    Config.DotSize = v
end)

createOptionBtn(pageVisual, "Đổi màu vòng FOV & chấm tâm", 134, function()
    Config.ColorIndex = (Config.ColorIndex % #ColorList) + 1
    syncTheme()
    saveSettings()
end)

-- Trang Nhân vật
local speedToggleBtn = createOptionBtn(pagePlayer, "Tốc độ di chuyển: " .. (Config.WalkSpeedEnabled and "BẬT" or "TẮT") .. " (" .. Config.WalkSpeedValue .. ")", 8, function(btn)
    Config.WalkSpeedEnabled = not Config.WalkSpeedEnabled
    btn.Text = "Tốc độ di chuyển: " .. (Config.WalkSpeedEnabled and "BẬT" or "TẮT") .. " (" .. Config.WalkSpeedValue .. ")"
    saveSettings()
end)

local speedSliderIdx = createSliderRow(pagePlayer, "Mức tốc độ di chuyển", 48, 16, 60, Config.WalkSpeedValue, 0, function(v)
    Config.WalkSpeedValue = v
end)

local function refreshAllMenuTexts()
    sliderSyncCallbacks[fovSliderIdx](Config.FOVCircleSize)
    sliderSyncCallbacks[smoothSliderIdx](Config.Smoothness)
    sliderSyncCallbacks[distSliderIdx](Config.MaxAimDistance)
    sliderSyncCallbacks[dotSliderIdx](Config.DotSize)
    sliderSyncCallbacks[speedSliderIdx](Config.WalkSpeedValue)

    swipeBtn.Text = "Vuốt nhanh nhả liền: " .. (Config.ReleaseOnSwipe and "BẬT" or "TẮT")
    priorityBtn.Text = formatPriorityText(Config.TargetPriority)
    partBtn.Text = formatPartText(Config.TargetPart)
    wallBtn.Text = "Kiểm tra vật cản (Wall Check): " .. (Config.CheckWall and "BẬT" or "TẮT")
    teamBtn.Text = "Kiểm tra đồng đội (Team Check): " .. (Config.TeamCheck and "BẬT" or "TẮT")

    showFovBtn.Text = "Vòng tròn FOV: " .. (Config.ShowFOV and "HIỆN" or "ẨN")
    showDotBtn.Text = "Chấm tròn tâm ngắm: " .. (Config.ShowDot and "HIỆN" or "ẨN")
    speedToggleBtn.Text = "Tốc độ di chuyển: " .. (Config.WalkSpeedEnabled and "BẬT" or "TẮT") .. " (" .. Config.WalkSpeedValue .. ")"

    syncTheme()
    syncAimbotButton()
end

createOptionBtn(pagePlayer, "Đặt lại cài đặt mặc định", 98, function()
    Config = cloneDefaults()
    refreshAllMenuTexts()
    saveSettings()
end)

local function makeDraggable(handle, target)
    local dragging, dragInput, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
        if activeSliderDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            activeSliderDrag(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            activeSliderDrag = nil
        end
    end)
end

makeDraggable(openMenuBtn, openMenuBtn)
makeDraggable(sidebar, window)

openMenuBtn.MouseButton1Click:Connect(function()
    window.Visible = not window.Visible
end)

closeBtn.MouseButton1Click:Connect(function()
    window.Visible = false
end)

quickToggleBtn.MouseButton1Click:Connect(function()
    Config.AimbotEnabled = not Config.AimbotEnabled
    if not Config.AimbotEnabled then
        releaseTargetImmediately()
    end
    syncAimbotButton()
    saveSettings()
end)

-- =================================================================
-- 5. LOGIC TÌM MỤC TIÊU & BÁM CAMERA
-- =================================================================
local function resolveBodyPart(char)
    if Config.TargetPart == "Torso" then
        return char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("HumanoidRootPart")
    else
        return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
    end
end

local function isClearLineOfSight(targetPart, targetChar)
    if not Config.CheckWall then
        return true
    end
    local origin = Camera.CFrame.Position
    local dir = targetPart.Position - origin

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ignore = {}
    if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
    if targetChar then table.insert(ignore, targetChar) end
    params.FilterDescendantsInstances = ignore

    local hit = workspace:Raycast(origin, dir, params)
    if not hit then return true end
    return targetChar ~= nil and hit.Instance:IsDescendantOf(targetChar)
end

local function findBestCandidate(screenCenter, myHRP)
    local bestPart = nil
    local bestChar = nil
    local bestScore = math.huge

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            if not (Config.TeamCheck and LocalPlayer.Team and plr.Team == LocalPlayer.Team) then
                local char = plr.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local part = char and resolveBodyPart(char)
                if hum and hum.Health > 0 and part and isClearLineOfSight(part, char) then
                    local dist3D = myHRP and (part.Position - myHRP.Position).Magnitude or 0
                    if dist3D <= Config.MaxAimDistance then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                        if onScreen and screenPos.Z > 0 then
                            local screenDist = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                            if screenDist <= Config.FOVCircleSize then
                                local metric = (Config.TargetPriority == "Crosshair") and screenDist or dist3D
                                if metric < bestScore then
                                    bestScore = metric
                                    bestPart = part
                                    bestChar = char
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    return bestPart, bestChar
end

local function getTargetPart()
    local myChar = LocalPlayer.Character
    local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)

    local recentlySwiped = Config.ReleaseOnSwipe and ((os.clock() - lastSwipeTime) <= Config.SwipeReleaseWindow)
    local bestPart, bestChar = findBestCandidate(center, myHRP)

    if recentlySwiped then
        currentLockedPart = bestPart
        currentLockedChar = bestChar
        return bestPart
    end

    if currentLockedPart and currentLockedChar and currentLockedPart.Parent and currentLockedChar.Parent then
        local hum = currentLockedChar:FindFirstChildOfClass("Humanoid")
        local part = resolveBodyPart(currentLockedChar)
        if hum and hum.Health > 0 and part and isClearLineOfSight(part, currentLockedChar) then
            local dist3D = myHRP and (part.Position - myHRP.Position).Magnitude or 0
            local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
            if dist3D <= Config.MaxAimDistance and onScreen and screenPos.Z > 0 then
                local screenDist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                if screenDist <= Config.FOVCircleSize then
                    currentLockedPart = part
                    return part
                end
            end
        end
    end

    currentLockedPart = bestPart
    currentLockedChar = bestChar
    return bestPart
end

RunService.RenderStepped:Connect(function(dt)
    local cx = Camera.ViewportSize.X * 0.5
    local cy = Camera.ViewportSize.Y * 0.5

    fovCircle.Visible = Config.ShowFOV
    fovCircle.Size = UDim2.fromOffset(Config.FOVCircleSize * 2, Config.FOVCircleSize * 2)
    fovCircle.Position = UDim2.fromOffset(cx, cy)

    centerDot.Visible = Config.ShowDot
    centerDot.Size = UDim2.fromOffset(Config.DotSize, Config.DotSize)
    centerDot.Position = UDim2.fromOffset(cx, cy)

    if Config.AimbotEnabled then
        local targetPart = getTargetPart()
        if targetPart then
            local goalCF = CFrame.lookAt(Camera.CFrame.Position, targetPart.Position)
            if Config.Smoothness <= 0.01 then
                Camera.CFrame = goalCF
            else
                local speed = math.clamp(45 * (1 - Config.Smoothness * 0.85), 4, 45)
                local alpha = 1 - math.exp(-speed * math.clamp(dt or 0.016, 0.001, 0.05))
                Camera.CFrame = Camera.CFrame:Lerp(goalCF, alpha)
            end
        end
    end

    if Config.WalkSpeedEnabled and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = Config.WalkSpeedValue
        end
    end
end)


-- Đăng ký Aim vào menu chung (hai thẻ trái/phải)
local __hub = ((typeof(getgenv) == "function") and getgenv() or _G).__312HubUI
if __hub then
    local __cards = __hub.CreateTab("Aim", "◎", "Aim", "Ngắm Mục Tiêu", 2, "Điều khiển chính", "Tinh chỉnh & hiển thị")
    __hub.AddToggle(__cards.Left, "Bật chức năng Aim", 1, Config.AimbotEnabled, function(v) Config.AimbotEnabled = v; if not v then releaseTargetImmediately() end; saveSettings(); syncAimbotButton() end)
    __hub.AddToggle(__cards.Left, "Hiện nút Aim nổi màu xanh", 2, Config.ShowQuickToggle, function(v) Config.ShowQuickToggle = v; saveSettings(); syncAimbotButton() end)
    __hub.AddToggle(__cards.Left, "Vuốt nhanh thì nhả khóa", 3, Config.ReleaseOnSwipe, function(v) Config.ReleaseOnSwipe = v; saveSettings() end)
    __hub.AddToggle(__cards.Left, "Kiểm tra đồng đội", 4, Config.TeamCheck, function(v) Config.TeamCheck = v; saveSettings() end)
    __hub.AddToggle(__cards.Left, "Kiểm tra vật cản", 5, Config.CheckWall, function(v) Config.CheckWall = v; saveSettings() end)
    __hub.AddToggle(__cards.Left, "Điều chỉnh tốc độ di chuyển", 6, Config.WalkSpeedEnabled, function(v) Config.WalkSpeedEnabled = v; saveSettings() end)
    __hub.AddButton(__cards.Left, "Đổi ưu tiên mục tiêu: " .. (Config.TargetPriority == "Crosshair" and "Gần tâm" or "Gần khoảng cách"), 7, function(b) Config.TargetPriority = Config.TargetPriority == "Crosshair" and "Distance" or "Crosshair"; b.Text = "Đổi ưu tiên mục tiêu: " .. (Config.TargetPriority == "Crosshair" and "Gần tâm" or "Gần khoảng cách"); saveSettings() end)
    __hub.AddButton(__cards.Left, "Đổi điểm khóa: " .. (Config.TargetPart == "Head" and "Đầu" or "Thân"), 8, function(b) Config.TargetPart = Config.TargetPart == "Head" and "Torso" or "Head"; b.Text = "Đổi điểm khóa: " .. (Config.TargetPart == "Head" and "Đầu" or "Thân"); saveSettings() end)
    __hub.AddButton(__cards.Left, "Đổi màu FOV & chấm tâm", 9, function() Config.ColorIndex = (Config.ColorIndex % #ColorList) + 1; syncTheme(); saveSettings() end)
    __hub.AddToggle(__cards.Right, "Hiện vòng FOV", 1, Config.ShowFOV, function(v) Config.ShowFOV = v; saveSettings() end)
    __hub.AddToggle(__cards.Right, "Hiện chấm tâm", 2, Config.ShowDot, function(v) Config.ShowDot = v; saveSettings() end)
    __hub.AddSlider(__cards.Right, "Kích thước FOV", 3, 10, 420, 1, Config.FOVCircleSize, function(v) Config.FOVCircleSize = v; saveSettings() end)
    __hub.AddSlider(__cards.Right, "Kích thước chấm tâm", 4, 2, 36, 1, Config.DotSize, function(v) Config.DotSize = v; saveSettings() end)
    __hub.AddSlider(__cards.Right, "Độ mượt", 5, 0, 1, 0.01, Config.Smoothness, function(v) Config.Smoothness = v; saveSettings() end)
    __hub.AddSlider(__cards.Right, "Khoảng cách Aim tối đa", 6, 100, 4000, 50, Config.MaxAimDistance, function(v) Config.MaxAimDistance = v; saveSettings() end)
    __hub.AddSlider(__cards.Right, "Tốc độ di chuyển", 7, 16, 60, 1, Config.WalkSpeedValue, function(v) Config.WalkSpeedValue = v; saveSettings() end)
end
openMenuBtn.Visible = false
window.Visible = false

end

-- MODULE ESP
do
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Dọn UI cũ nếu chạy lại
if playerGui:FindFirstChild("MiniHubUI") then
	playerGui.MiniHubUI:Destroy()
end
if playerGui:FindFirstChild("MiniHubESPOverlay") then
	playerGui.MiniHubESPOverlay:Destroy()
end

local CONFIG = {
	ESP_MaxDist = 1500,
	ESP_MinDist = 100,
	ESP_LimitDist = 5000,
	Tracer_X = 5, -- -100 -> 100
	Tracer_Y = 4, -- -100 -> 100
	Tracer_Above_Head = 2.2, -- Khoảng cách phía trên đỉnh đầu để chừa chỗ hiện Tên + Mét
	Tracer_Near_Dist = 80    -- Ngưỡng mét cho chế độ "GẦN"
}

-- "ENEMY" | "ALLY" | "ALL" | "NEAR"
local TRACER_MODES = { "ENEMY", "ALLY", "ALL", "NEAR" }
local TRACER_LABELS = {
	ENEMY = "Chỉ Địch",
	ALLY = "Chỉ Ta",
	ALL = "Tất cả",
	NEAR = "Gần (<80m)"
}

local state = {
	Noclip = false,
	ESP = false,
	ESP_Team = true,       -- Bật/tắt phân biệt Địch / Ta
	ESP_Name = true,       -- Bật/tắt hiển thị Tên
	ESP_Distance = true,   -- Bật/tắt hiển thị Khoảng cách (mét/studs)
	ESP_Highlight = true,  -- Bật/tắt ESP Bao quanh (Highlight)
	ESP_Box = true,        -- Bật/tắt ESP Ô vuông 2D
	ESP_Tracer = true,     -- Bật/tắt ESP Đường thẳng
	Tracer_Filter = "ENEMY"
}

-- =========================
-- 0. LƯU / TẢI SETTINGS & VỊ TRÍ UI
-- =========================
local SAVE_FILE = "MiniHub_v1_1_Config.json"
local hasFileIO = (typeof(writefile) == "function" and typeof(readfile) == "function" and typeof(isfile) == "function")
local envCache = (typeof(getgenv) == "function") and getgenv() or _G

local uiPos = {
	IconX = nil,
	IconY = nil,
	MenuX = nil,
	MenuY = nil
}

local function buildSavePayload()
	return {
		config = {
			ESP_MaxDist = CONFIG.ESP_MaxDist,
			Tracer_X = CONFIG.Tracer_X,
			Tracer_Y = CONFIG.Tracer_Y,
			Tracer_Above_Head = CONFIG.Tracer_Above_Head
		},
		state = {
			Noclip = state.Noclip,
			ESP = state.ESP,
			ESP_Team = state.ESP_Team,
			ESP_Name = state.ESP_Name,
			ESP_Distance = state.ESP_Distance,
			ESP_Highlight = state.ESP_Highlight,
			ESP_Box = state.ESP_Box,
			ESP_Tracer = state.ESP_Tracer,
			Tracer_Filter = state.Tracer_Filter
		},
		uiPos = uiPos
	}
end

local function saveAllData()
	local payload = buildSavePayload()
	envCache._MiniHubSavedData = payload
	if hasFileIO then
		pcall(function()
			local HttpService = game:GetService("HttpService")
			writefile(SAVE_FILE, HttpService:JSONEncode(payload))
		end)
	end
end

local function loadAllData()
	local decoded = nil
	if hasFileIO then
		pcall(function()
			if isfile(SAVE_FILE) then
				local raw = readfile(SAVE_FILE)
				local HttpService = game:GetService("HttpService")
				decoded = HttpService:JSONDecode(raw)
			end
		end)
	end
	if type(decoded) ~= "table" and type(envCache._MiniHubSavedData) == "table" then
		decoded = envCache._MiniHubSavedData
	end
	if type(decoded) ~= "table" then return end

	if type(decoded.config) == "table" then
		if type(decoded.config.ESP_MaxDist) == "number" then
			CONFIG.ESP_MaxDist = math.clamp(math.floor(decoded.config.ESP_MaxDist + 0.5), CONFIG.ESP_MinDist, CONFIG.ESP_LimitDist)
		end
		if type(decoded.config.Tracer_X) == "number" then
			CONFIG.Tracer_X = math.clamp(math.floor(decoded.config.Tracer_X + 0.5), -100, 100)
		end
		if type(decoded.config.Tracer_Y) == "number" then
			CONFIG.Tracer_Y = math.clamp(math.floor(decoded.config.Tracer_Y + 0.5), -100, 100)
		end
		if type(decoded.config.Tracer_Above_Head) == "number" then
			CONFIG.Tracer_Above_Head = math.clamp(decoded.config.Tracer_Above_Head, 0.5, 8)
		end
	end

	if type(decoded.state) == "table" then
		for k, v in pairs(decoded.state) do
			if type(v) == "boolean" and state[k] ~= nil then
				state[k] = v
			elseif k == "Tracer_Filter" and type(v) == "string" and TRACER_LABELS[v] then
				state.Tracer_Filter = v
			end
		end
	end

	if type(decoded.uiPos) == "table" then
		if type(decoded.uiPos.IconX) == "number" then uiPos.IconX = decoded.uiPos.IconX end
		if type(decoded.uiPos.IconY) == "number" then uiPos.IconY = decoded.uiPos.IconY end
		if type(decoded.uiPos.MenuX) == "number" then uiPos.MenuX = decoded.uiPos.MenuX end
		if type(decoded.uiPos.MenuY) == "number" then uiPos.MenuY = decoded.uiPos.MenuY end
	end
end

loadAllData()

local noclipConn = nil
local espLoopConn = nil
local espObjects = {} -- [Player] = { highlight, tag, label, box, boxStroke, tracer }
local espCharConns = {}
local toggleUpdaters = {}

-- Layer vẽ Box 2D & Đường thẳng (full màn hình, không chặn bấm nút)
local overlayGui = Instance.new("ScreenGui")
overlayGui.Name = "MiniHubESPOverlay"
overlayGui.ResetOnSpawn = false
overlayGui.IgnoreGuiInset = true
overlayGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
overlayGui.Parent = playerGui

-- =========================
-- 1. PHÂN BIỆT ĐỊCH / TA & MÀU SẮC
-- =========================
local function isTeammate(targetPlr)
	if targetPlr == player then return true end
	if player.Team ~= nil and targetPlr.Team ~= nil then
		return player.Team == targetPlr.Team
	end
	return false
end

local COLOR_ALLY = Color3.fromRGB(70, 230, 130)
local COLOR_ENEMY = Color3.fromRGB(255, 75, 75)
local COLOR_NEUTRAL = Color3.fromRGB(115, 195, 255)

local function getESPTheme(targetPlr)
	if not state.ESP_Team then
		return COLOR_NEUTRAL, ""
	end
	local ally = isTeammate(targetPlr)
	if ally then
		return COLOR_ALLY, "[TA] "
	else
		return COLOR_ENEMY, "[ĐỊCH] "
	end
end

local function formatESPText(targetPlr, distMeters)
	local _, prefix = getESPTheme(targetPlr)
	local parts = {}

	if prefix ~= "" then
		table.insert(parts, prefix:sub(1, -2))
	end
	if state.ESP_Name then
		table.insert(parts, targetPlr.DisplayName)
	end
	if state.ESP_Distance and distMeters ~= nil then
		table.insert(parts, string.format("[%dm]", distMeters))
	end

	return table.concat(parts, " ")
end

local function shouldShowTracerForPlayer(targetPlr, distMeters)
	if not state.ESP_Tracer then return false end
	local mode = state.Tracer_Filter
	if mode == "ALL" then
		return true
	elseif mode == "ENEMY" then
		return not isTeammate(targetPlr)
	elseif mode == "ALLY" then
		return isTeammate(targetPlr)
	elseif mode == "NEAR" then
		return distMeters ~= nil and distMeters <= CONFIG.Tracer_Near_Dist
	end
	return true
end

-- =========================
-- 2. LOGIC NOCLIP
-- =========================
local function setNoclip(enabled, skipSave)
	state.Noclip = enabled
	if toggleUpdaters["Noclip"] then
		toggleUpdaters["Noclip"](enabled)
	end

	if noclipConn then
		noclipConn:Disconnect()
		noclipConn = nil
	end

	if enabled then
		noclipConn = RunService.Stepped:Connect(function()
			local char = player.Character
			if char then
				for _, part in ipairs(char:GetDescendants()) do
					if part:IsA("BasePart") and part.CanCollide then
						part.CanCollide = false
					end
				end
			end
		end)
	else
		local char = player.Character
		if char then
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") and (
					part.Name == "HumanoidRootPart" or
					part.Name == "Torso" or
					part.Name == "UpperTorso" or
					part.Name == "LowerTorso"
				) then
					part.CanCollide = true
				end
			end
		end
	end

	if not skipSave then
		saveAllData()
	end
end

-- =========================
-- 3. LOGIC ESP
-- =========================
local function clearESPForPlayer(targetPlr)
	local data = espObjects[targetPlr]
	if data then
		if data.highlight then data.highlight:Destroy() end
		if data.tag then data.tag:Destroy() end
		if data.box then data.box:Destroy() end
		if data.tracer then data.tracer:Destroy() end
		espObjects[targetPlr] = nil
	end
end

local function updateBoxAndTracer(targetPlr, data, tChar, tHrp, themeColor, inRange, distMeters)
	if not data.box or not data.tracer then return end

	if targetPlr == player or not state.ESP or not inRange or not tChar or not tHrp then
		data.box.Visible = false
		data.tracer.Visible = false
		return
	end

	local rootPos = tHrp.Position
	local head = tChar:FindFirstChild("Head")
	local headTopY = head and (head.Position.Y + head.Size.Y * 0.5) or (rootPos.Y + 2.2)
	local topY = headTopY + 0.35
	local botY = rootPos.Y - 3.0

	local topScreen, topVis = Camera:WorldToViewportPoint(Vector3.new(rootPos.X, topY, rootPos.Z))
	local botScreen, botVis = Camera:WorldToViewportPoint(Vector3.new(rootPos.X, botY, rootPos.Z))

	-- Điểm đích đường thẳng nằm phía trên đầu một đoạn để chừa khoảng trống hiện Tên + Mét
	local aboveHeadWorld = Vector3.new(rootPos.X, headTopY + CONFIG.Tracer_Above_Head, rootPos.Z)
	local targetScreen, targetVis = Camera:WorldToViewportPoint(aboveHeadWorld)

	-- ESP Ô vuông 2D
	if state.ESP_Box and (topVis or botVis) and topScreen.Z > 0 and botScreen.Z > 0 then
		local boxHeight = math.clamp(math.abs(botScreen.Y - topScreen.Y), 16, 600)
		local boxWidth = math.clamp(boxHeight * 0.62, 12, 420)
		local cx = (topScreen.X + botScreen.X) * 0.5
		local cy = (topScreen.Y + botScreen.Y) * 0.5

		data.box.Size = UDim2.fromOffset(boxWidth, boxHeight)
		data.box.Position = UDim2.fromOffset(cx - boxWidth * 0.5, cy - boxHeight * 0.5)
		if data.boxStroke then
			data.boxStroke.Color = themeColor
		end
		data.box.Visible = true
	else
		data.box.Visible = false
	end

	-- ESP Đường thẳng (chỉ vẽ cho người thỏa bộ lọc, dừng cách đỉnh đầu một đoạn)
	local allowTracer = shouldShowTracerForPlayer(targetPlr, distMeters)
	if allowTracer and targetVis and targetScreen.Z > 0 then
		local viewSize = Camera.ViewportSize
		local startX = viewSize.X * (CONFIG.Tracer_X / 100)
		local startY = viewSize.Y * (CONFIG.Tracer_Y / 100)
		local endX = targetScreen.X
		local endY = targetScreen.Y

		local dx = endX - startX
		local dy = endY - startY
		local length = math.sqrt(dx * dx + dy * dy)

		if length > 2 then
			local angleDeg = math.deg(math.atan2(dy, dx))
			data.tracer.Size = UDim2.fromOffset(length, 2)
			data.tracer.Position = UDim2.fromOffset((startX + endX) * 0.5, (startY + endY) * 0.5)
			data.tracer.Rotation = angleDeg
			data.tracer.BackgroundColor3 = themeColor
			data.tracer.Visible = true
		else
			data.tracer.Visible = false
		end
	else
		data.tracer.Visible = false
	end
end

local function refreshSinglePlayerESP(targetPlr, myHrp)
	if targetPlr == player then
		clearESPForPlayer(targetPlr)
		return
	end

	local data = espObjects[targetPlr]
	if not data then return end

	local tChar = targetPlr.Character
	local tHrp = tChar and tChar:FindFirstChild("HumanoidRootPart")
	local themeColor = getESPTheme(targetPlr)

	local distMeters = nil
	if myHrp and tHrp then
		distMeters = math.floor((tHrp.Position - myHrp.Position).Magnitude + 0.5)
	end

	local inRange = (distMeters == nil) or (distMeters <= CONFIG.ESP_MaxDist)

	if data.highlight then
		data.highlight.FillColor = themeColor
		data.highlight.OutlineColor = themeColor
		data.highlight.Enabled = state.ESP and state.ESP_Highlight and inRange
	end

	if data.tag and data.label then
		local finalText = formatESPText(targetPlr, distMeters)
		data.label.TextColor3 = themeColor
		data.label.Text = finalText
		data.tag.Enabled = state.ESP and inRange and (finalText ~= "")
	end

	updateBoxAndTracer(targetPlr, data, tChar, tHrp, themeColor, inRange, distMeters)
end

local function refreshAllESPVisuals()
	if not state.ESP then return end
	local myChar = player.Character
	local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
	for targetPlr, _ in pairs(espObjects) do
		if targetPlr == player then
			clearESPForPlayer(targetPlr)
		else
			refreshSinglePlayerESP(targetPlr, myHrp)
		end
	end
end

local function createESPForCharacter(targetPlr, char)
	if not state.ESP or targetPlr == player or not char then return end
	clearESPForPlayer(targetPlr)

	local head = char:WaitForChild("Head", 3) or char:FindFirstChild("HumanoidRootPart")
	if not head then return end

	local themeColor = getESPTheme(targetPlr)

	local hl = Instance.new("Highlight")
	hl.Name = "MiniHubESP"
	hl.FillColor = themeColor
	hl.OutlineColor = themeColor
	hl.FillTransparency = 0.72
	hl.OutlineTransparency = 0
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.Enabled = state.ESP_Highlight
	hl.Adornee = char
	hl.Parent = char

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "MiniHubTag"
	billboard.Adornee = head
	billboard.Size = UDim2.new(0, 210, 0, 36)
	billboard.StudsOffset = Vector3.new(0, 2.5, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = head

	local textLbl = Instance.new("TextLabel")
	textLbl.Name = "InfoLabel"
	textLbl.Size = UDim2.new(1, 0, 1, 0)
	textLbl.BackgroundTransparency = 1
	textLbl.TextColor3 = themeColor
	textLbl.TextStrokeTransparency = 0.2
	textLbl.TextStrokeColor3 = Color3.fromRGB(10, 10, 14)
	textLbl.Font = Enum.Font.GothamBold
	textLbl.TextSize = 13
	textLbl.ZIndex = 5
	textLbl.Text = formatESPText(targetPlr, nil)
	textLbl.Parent = billboard

	local boxFrame = Instance.new("Frame")
	boxFrame.Name = "MiniHubBox"
	boxFrame.BackgroundTransparency = 1
	boxFrame.BorderSizePixel = 0
	boxFrame.ZIndex = 2
	boxFrame.Visible = false
	boxFrame.Parent = overlayGui

	local boxStroke = Instance.new("UIStroke")
	boxStroke.Thickness = 1.6
	boxStroke.Color = themeColor
	boxStroke.Transparency = 0.1
	boxStroke.Parent = boxFrame

	local tracerLine = Instance.new("Frame")
	tracerLine.Name = "MiniHubTracer"
	tracerLine.AnchorPoint = Vector2.new(0.5, 0.5)
	tracerLine.BackgroundColor3 = themeColor
	tracerLine.BackgroundTransparency = 0.25
	tracerLine.BorderSizePixel = 0
	tracerLine.ZIndex = 1
	tracerLine.Visible = false
	tracerLine.Parent = overlayGui

	espObjects[targetPlr] = {
		highlight = hl,
		tag = billboard,
		label = textLbl,
		box = boxFrame,
		boxStroke = boxStroke,
		tracer = tracerLine
	}

	local myChar = player.Character
	local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
	refreshSinglePlayerESP(targetPlr, myHrp)
end

local function hookPlayerESP(targetPlr)
	if targetPlr == player then return end
	if espCharConns[targetPlr] then
		espCharConns[targetPlr]:Disconnect()
	end

	espCharConns[targetPlr] = targetPlr.CharacterAdded:Connect(function(char)
		if state.ESP then
			task.wait(0.15)
			createESPForCharacter(targetPlr, char)
		end
	end)

	if state.ESP and targetPlr.Character then
		createESPForCharacter(targetPlr, targetPlr.Character)
	end
end

local function setESP(enabled, skipSave)
	state.ESP = enabled
	if toggleUpdaters["ESP"] then
		toggleUpdaters["ESP"](enabled)
	end

	if enabled then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player then
				hookPlayerESP(plr)
			end
		end

		if not espCharConns["_PlayerAdded"] then
			espCharConns["_PlayerAdded"] = Players.PlayerAdded:Connect(function(plr)
				if plr ~= player then
					hookPlayerESP(plr)
				end
			end)
		end

		if not espCharConns["_PlayerRemoving"] then
			espCharConns["_PlayerRemoving"] = Players.PlayerRemoving:Connect(function(plr)
				clearESPForPlayer(plr)
				if espCharConns[plr] then
					espCharConns[plr]:Disconnect()
					espCharConns[plr] = nil
				end
			end)
		end

		if not espLoopConn then
			local lastMetaUpdate = 0
			espLoopConn = RunService.RenderStepped:Connect(function()
				local now = os.clock()
				local updateMeta = (now - lastMetaUpdate >= 0.12)
				if updateMeta then
					lastMetaUpdate = now
				end

				local myChar = player.Character
				local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")

				for targetPlr, data in pairs(espObjects) do
					if targetPlr == player then
						clearESPForPlayer(targetPlr)
					elseif updateMeta then
						refreshSinglePlayerESP(targetPlr, myHrp)
					else
						local tChar = targetPlr.Character
						local tHrp = tChar and tChar:FindFirstChild("HumanoidRootPart")
						local themeColor = getESPTheme(targetPlr)
						local distMeters = nil
						if myHrp and tHrp then
							distMeters = math.floor((tHrp.Position - myHrp.Position).Magnitude + 0.5)
						end
						local inRange = (distMeters == nil) or (distMeters <= CONFIG.ESP_MaxDist)
						updateBoxAndTracer(targetPlr, data, tChar, tHrp, themeColor, inRange, distMeters)
					end
				end
			end)
		end
	else
		if espLoopConn then
			espLoopConn:Disconnect()
			espLoopConn = nil
		end
		for targetPlr, _ in pairs(espObjects) do
			clearESPForPlayer(targetPlr)
		end
		for key, conn in pairs(espCharConns) do
			if key ~= "_PlayerAdded" and key ~= "_PlayerRemoving" and conn then
				conn:Disconnect()
				espCharConns[key] = nil
			end
		end
	end

	if not skipSave then
		saveAllData()
	end
end

-- =========================
-- 4. GIAO DIỆN MENU FORM v1 + TỰ LƯU VỊ TRÍ
-- =========================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MiniHubUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local iconBtn = Instance.new("TextButton")
iconBtn.Name = "HubIcon"
iconBtn.Size = UDim2.new(0, 48, 0, 48)
iconBtn.Position = UDim2.new(0.12, 0, 0.35, 0)
iconBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
iconBtn.Text = "HUB"
iconBtn.TextColor3 = Color3.fromRGB(120, 200, 255)
iconBtn.Font = Enum.Font.GothamBlack
iconBtn.TextSize = 13
iconBtn.Active = true
iconBtn.Draggable = true
iconBtn.Parent = screenGui

Instance.new("UICorner", iconBtn).CornerRadius = UDim.new(0, 10)
local iconStroke = Instance.new("UIStroke", iconBtn)
iconStroke.Thickness = 1.5
iconStroke.Color = Color3.fromRGB(70, 130, 180)

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainMenu"
mainFrame.Size = UDim2.new(0, 248, 0, 340)
mainFrame.Position = UDim2.new(0.22, 0, 0.18, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)
local mainStroke = Instance.new("UIStroke", mainFrame)
mainStroke.Thickness = 1.5
mainStroke.Color = Color3.fromRGB(50, 50, 60)

-- Khôi phục vị trí đã lưu (kẹp an toàn theo màn hình hiện tại)
task.defer(function()
	local vp = Camera.ViewportSize
	if uiPos.IconX and uiPos.IconY then
		local ix = math.clamp(uiPos.IconX, 0, math.max(0, vp.X - iconBtn.AbsoluteSize.X))
		local iy = math.clamp(uiPos.IconY, 0, math.max(0, vp.Y - iconBtn.AbsoluteSize.Y))
		iconBtn.Position = UDim2.fromOffset(ix, iy)
	end
	if uiPos.MenuX and uiPos.MenuY then
		local mx = math.clamp(uiPos.MenuX, 0, math.max(0, vp.X - mainFrame.AbsoluteSize.X))
		local my = math.clamp(uiPos.MenuY, 0, math.max(0, vp.Y - mainFrame.AbsoluteSize.Y))
		mainFrame.Position = UDim2.fromOffset(mx, my)
	end
end)

local posSaveTimer = nil
local function scheduleSavePositions()
	uiPos.IconX = math.floor(iconBtn.AbsolutePosition.X + 0.5)
	uiPos.IconY = math.floor(iconBtn.AbsolutePosition.Y + 0.5)
	uiPos.MenuX = math.floor(mainFrame.AbsolutePosition.X + 0.5)
	uiPos.MenuY = math.floor(mainFrame.AbsolutePosition.Y + 0.5)

	if posSaveTimer then
		task.cancel(posSaveTimer)
	end
	posSaveTimer = task.delay(0.15, function()
		posSaveTimer = nil
		saveAllData()
	end)
end

iconBtn:GetPropertyChangedSignal("AbsolutePosition"):Connect(scheduleSavePositions)
mainFrame:GetPropertyChangedSignal("AbsolutePosition"):Connect(scheduleSavePositions)

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 34)
topBar.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 10)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -40, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "MINI HUB // v1.1"
titleLabel.TextColor3 = Color3.fromRGB(235, 235, 245)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 13
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = topBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -29, 0.5, -12)
closeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
closeBtn.Text = "-"
closeBtn.TextColor3 = Color3.fromRGB(220, 220, 230)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 16
closeBtn.Parent = topBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

local contentFrame = Instance.new("ScrollingFrame")
contentFrame.Size = UDim2.new(1, -16, 1, -44)
contentFrame.Position = UDim2.new(0, 8, 0, 40)
contentFrame.BackgroundTransparency = 1
contentFrame.ScrollBarThickness = 3
contentFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
contentFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
contentFrame.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 6)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = contentFrame

local function createToggleRow(labelText, syncKey, order, initialVal, onToggle)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -4, 0, 36)
	row.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = contentFrame
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

	local nameLbl = Instance.new("TextLabel")
	nameLbl.Size = UDim2.new(1, -74, 1, 0)
	nameLbl.Position = UDim2.new(0, 10, 0, 0)
	nameLbl.BackgroundTransparency = 1
	nameLbl.Text = labelText
	nameLbl.TextColor3 = Color3.fromRGB(230, 230, 240)
	nameLbl.Font = Enum.Font.GothamSemibold
	nameLbl.TextSize = 13
	nameLbl.TextXAlignment = Enum.TextXAlignment.Left
	nameLbl.Parent = row

	local stateBtn = Instance.new("TextButton")
	stateBtn.Size = UDim2.new(0, 56, 0, 24)
	stateBtn.Position = UDim2.new(1, -64, 0.5, -12)
	stateBtn.Font = Enum.Font.GothamBold
	stateBtn.TextSize = 12
	stateBtn.Parent = row
	Instance.new("UICorner", stateBtn).CornerRadius = UDim.new(0, 6)

	local active = initialVal or false
	local function paint()
		if active then
			stateBtn.Text = "ON"
			stateBtn.BackgroundColor3 = Color3.fromRGB(24, 62, 40)
			stateBtn.TextColor3 = Color3.fromRGB(90, 255, 140)
		else
			stateBtn.Text = "OFF"
			stateBtn.BackgroundColor3 = Color3.fromRGB(60, 28, 32)
			stateBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
		end
	end
	paint()

	if syncKey then
		toggleUpdaters[syncKey] = function(newVal)
			active = newVal
			paint()
		end
	end

	stateBtn.MouseButton1Click:Connect(function()
		active = not active
		paint()
		onToggle(active)
	end)
end

-- Nút chọn đối tượng có đường thẳng (Chỉ Địch / Chỉ Ta / Tất cả / Gần <80m)
local filterRow = Instance.new("Frame")
filterRow.Size = UDim2.new(1, -4, 0, 36)
filterRow.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
filterRow.BorderSizePixel = 0
filterRow.LayoutOrder = 9
filterRow.Parent = contentFrame
Instance.new("UICorner", filterRow).CornerRadius = UDim.new(0, 8)

local filterLbl = Instance.new("TextLabel")
filterLbl.Size = UDim2.new(0.46, -6, 1, 0)
filterLbl.Position = UDim2.new(0, 10, 0, 0)
filterLbl.BackgroundTransparency = 1
filterLbl.Text = "Lọc Đường"
filterLbl.TextColor3 = Color3.fromRGB(230, 230, 240)
filterLbl.Font = Enum.Font.GothamSemibold
filterLbl.TextSize = 13
filterLbl.TextXAlignment = Enum.TextXAlignment.Left
filterLbl.Parent = filterRow

local filterBtn = Instance.new("TextButton")
filterBtn.Size = UDim2.new(0, 104, 0, 24)
filterBtn.Position = UDim2.new(1, -112, 0.5, -12)
filterBtn.BackgroundColor3 = Color3.fromRGB(38, 52, 74)
filterBtn.TextColor3 = Color3.fromRGB(145, 220, 255)
filterBtn.Font = Enum.Font.GothamBold
filterBtn.TextSize = 11
filterBtn.Parent = filterRow
Instance.new("UICorner", filterBtn).CornerRadius = UDim.new(0, 6)

local function paintFilterBtn()
	filterBtn.Text = TRACER_LABELS[state.Tracer_Filter] or "Chỉ Địch"
end
paintFilterBtn()

filterBtn.MouseButton1Click:Connect(function()
	local idx = 1
	for i, mode in ipairs(TRACER_MODES) do
		if mode == state.Tracer_Filter then
			idx = i
			break
		end
	end
	idx = (idx % #TRACER_MODES) + 1
	state.Tracer_Filter = TRACER_MODES[idx]
	paintFilterBtn()
	refreshAllESPVisuals()
	saveAllData()
end)

-- Thanh trượt + nhấn thẳng vào số để gõ (-100 tới 100)
local function createAxisSliderRow(axisName, order, initialVal, onChanged)
	local minVal, maxVal = -100, 100
	local isEditingBox = false

	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -4, 0, 46)
	row.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = contentFrame
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

	local nameLbl = Instance.new("TextLabel")
	nameLbl.Size = UDim2.new(1, -76, 0, 18)
	nameLbl.Position = UDim2.new(0, 10, 0, 3)
	nameLbl.BackgroundTransparency = 1
	nameLbl.Text = axisName
	nameLbl.TextColor3 = Color3.fromRGB(230, 230, 240)
	nameLbl.Font = Enum.Font.GothamSemibold
	nameLbl.TextSize = 12
	nameLbl.TextXAlignment = Enum.TextXAlignment.Left
	nameLbl.Parent = row

	local numBox = Instance.new("TextBox")
	numBox.Size = UDim2.new(0, 56, 0, 18)
	numBox.Position = UDim2.new(1, -66, 0, 3)
	numBox.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
	numBox.TextColor3 = Color3.fromRGB(130, 220, 255)
	numBox.Font = Enum.Font.GothamBold
	numBox.TextSize = 11
	numBox.ClearTextOnFocus = true
	numBox.Parent = row
	Instance.new("UICorner", numBox).CornerRadius = UDim.new(0, 5)
	local numStroke = Instance.new("UIStroke", numBox)
	numStroke.Thickness = 1
	numStroke.Color = Color3.fromRGB(60, 95, 130)

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -20, 0, 8)
	track.Position = UDim2.new(0, 10, 0, 28)
	track.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	track.BorderSizePixel = 0
	track.Active = true
	track.Parent = row
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = Color3.fromRGB(95, 195, 255)
	fill.BorderSizePixel = 0
	fill.Parent = track
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(14, 14)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.BackgroundColor3 = Color3.fromRGB(245, 250, 255)
	knob.BorderSizePixel = 0
	knob.Parent = track
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local currentVal = math.clamp(math.floor(initialVal + 0.5), minVal, maxVal)

	local function syncVisuals(val, updateBoxText)
		local alpha = (val - minVal) / (maxVal - minVal)
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		knob.Position = UDim2.new(alpha, 0, 0.5, 0)
		if updateBoxText and not isEditingBox then
			numBox.Text = tostring(val)
		end
	end

	local function setValue(newVal, updateBoxText, skipSave)
		currentVal = math.clamp(math.floor(newVal + 0.5), minVal, maxVal)
		syncVisuals(currentVal, updateBoxText)
		onChanged(currentVal)
		if not skipSave then
			saveAllData()
		end
	end

	setValue(currentVal, true, true)

	numBox.Focused:Connect(function()
		isEditingBox = true
	end)

	numBox:GetPropertyChangedSignal("Text"):Connect(function()
		if not isEditingBox then return end
		local txt = numBox.Text
		if txt == "" or txt == "-" then return end

		local sign = ""
		local body = txt
		if body:sub(1, 1) == "-" then
			sign = "-"
			body = body:sub(2)
		end
		body = body:gsub("%D", "")
		local cleaned = sign .. body
		if cleaned ~= txt then
			numBox.Text = cleaned
			return
		end

		local parsed = tonumber(cleaned)
		if parsed then
			currentVal = math.clamp(math.floor(parsed + 0.5), minVal, maxVal)
			syncVisuals(currentVal, false)
			onChanged(currentVal)
			saveAllData()
		end
	end)

	numBox.FocusLost:Connect(function()
		isEditingBox = false
		local parsed = tonumber(numBox.Text)
		if parsed == nil then
			setValue(currentVal, true, false)
		else
			setValue(parsed, true, false)
		end
	end)

	local sliding = false
	local function updateFromPosX(posX)
		local absPos = track.AbsolutePosition.X
		local absSize = track.AbsoluteSize.X
		if absSize > 0 then
			local alpha = math.clamp((posX - absPos) / absSize, 0, 1)
			setValue(minVal + alpha * (maxVal - minVal), true, false)
		end
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			updateFromPosX(input.Position.X)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromPosX(input.Position.X)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end)
end

-- Nhập số tầm xa ESP (m) - gõ tới đâu ăn tới đó, không cần Enter
local distRow = Instance.new("Frame")
distRow.Size = UDim2.new(1, -4, 0, 36)
distRow.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
distRow.BorderSizePixel = 0
distRow.LayoutOrder = 12
distRow.Parent = contentFrame
Instance.new("UICorner", distRow).CornerRadius = UDim.new(0, 8)

local distLbl = Instance.new("TextLabel")
distLbl.Size = UDim2.new(0.55, -6, 1, 0)
distLbl.Position = UDim2.new(0, 10, 0, 0)
distLbl.BackgroundTransparency = 1
distLbl.Text = "Xa ESP (m)"
distLbl.TextColor3 = Color3.fromRGB(230, 230, 240)
distLbl.Font = Enum.Font.GothamSemibold
distLbl.TextSize = 13
distLbl.TextXAlignment = Enum.TextXAlignment.Left
distLbl.Parent = distRow

local distBox = Instance.new("TextBox")
distBox.Size = UDim2.new(0, 74, 0, 24)
distBox.Position = UDim2.new(1, -82, 0.5, -12)
distBox.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
distBox.Text = tostring(CONFIG.ESP_MaxDist)
distBox.TextColor3 = Color3.fromRGB(130, 220, 255)
distBox.PlaceholderText = "1500"
distBox.Font = Enum.Font.GothamBold
distBox.TextSize = 12
distBox.ClearTextOnFocus = true
distBox.Parent = distRow
Instance.new("UICorner", distBox).CornerRadius = UDim.new(0, 6)
local boxStroke = Instance.new("UIStroke", distBox)
boxStroke.Thickness = 1
boxStroke.Color = Color3.fromRGB(60, 95, 130)

distBox:GetPropertyChangedSignal("Text"):Connect(function()
	local digitsOnly = distBox.Text:gsub("%D", "")
	if digitsOnly ~= distBox.Text then
		distBox.Text = digitsOnly
		return
	end
	local num = tonumber(digitsOnly)
	if num and num > 0 then
		CONFIG.ESP_MaxDist = math.clamp(num, CONFIG.ESP_MinDist, CONFIG.ESP_LimitDist)
		refreshAllESPVisuals()
		saveAllData()
	end
end)

distBox.FocusLost:Connect(function()
	local digitsOnly = distBox.Text:gsub("%D", "")
	local num = tonumber(digitsOnly)
	if not num then
		num = CONFIG.ESP_MaxDist
	else
		num = math.clamp(num, CONFIG.ESP_MinDist, CONFIG.ESP_LimitDist)
	end
	CONFIG.ESP_MaxDist = num
	distBox.Text = tostring(num)
	refreshAllESPVisuals()
	saveAllData()
end)

createToggleRow("Noclip", "Noclip", 1, state.Noclip, function(val)
	setNoclip(val, false)
end)
createToggleRow("ESP Tổng", "ESP", 2, state.ESP, function(val)
	setESP(val, false)
end)
createToggleRow("ESP Địch / Ta", nil, 3, state.ESP_Team, function(val)
	state.ESP_Team = val
	refreshAllESPVisuals()
	saveAllData()
end)
createToggleRow("ESP Tên", nil, 4, state.ESP_Name, function(val)
	state.ESP_Name = val
	refreshAllESPVisuals()
	saveAllData()
end)
createToggleRow("ESP Mét", nil, 5, state.ESP_Distance, function(val)
	state.ESP_Distance = val
	refreshAllESPVisuals()
	saveAllData()
end)
createToggleRow("ESP Bao quanh", nil, 6, state.ESP_Highlight, function(val)
	state.ESP_Highlight = val
	refreshAllESPVisuals()
	saveAllData()
end)
createToggleRow("ESP Ô vuông", nil, 7, state.ESP_Box, function(val)
	state.ESP_Box = val
	refreshAllESPVisuals()
	saveAllData()
end)
createToggleRow("ESP Đường thẳng", nil, 8, state.ESP_Tracer, function(val)
	state.ESP_Tracer = val
	refreshAllESPVisuals()
	saveAllData()
end)
createAxisSliderRow("Trục X (-100 -> 100)", 10, CONFIG.Tracer_X, function(val)
	CONFIG.Tracer_X = val
	refreshAllESPVisuals()
end)
createAxisSliderRow("Trục Y (-100 -> 100)", 11, CONFIG.Tracer_Y, function(val)
	CONFIG.Tracer_Y = val
	refreshAllESPVisuals()
end)

-- Áp dụng trạng thái đã lưu khi khởi động
if state.Noclip then
	setNoclip(true, true)
end
if state.ESP then
	setESP(true, true)
end

iconBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = not mainFrame.Visible
end)

closeBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = false
end)


-- Đăng ký ESP vào menu chung
local __hub = ((typeof(getgenv) == "function") and getgenv() or _G).__312HubUI
if __hub then
    local __cards = __hub.CreateTab("ESP", "◉", "ESP", "Hiển Thị Đối Tượng", 3, "Chức năng chính", "Phạm vi & tinh chỉnh")
    __hub.AddToggle(__cards.Left, "Bật Noclip", 1, state.Noclip, function(v) setNoclip(v, false) end)
    __hub.AddToggle(__cards.Left, "Bật ESP tổng", 2, state.ESP, function(v) setESP(v, false) end)
    __hub.AddToggle(__cards.Left, "Phân biệt Địch / Ta", 3, state.ESP_Team, function(v) state.ESP_Team=v; refreshAllESPVisuals(); saveAllData() end)
    __hub.AddToggle(__cards.Left, "Hiện tên", 4, state.ESP_Name, function(v) state.ESP_Name=v; refreshAllESPVisuals(); saveAllData() end)
    __hub.AddToggle(__cards.Left, "Hiện khoảng cách", 5, state.ESP_Distance, function(v) state.ESP_Distance=v; refreshAllESPVisuals(); saveAllData() end)
    __hub.AddToggle(__cards.Left, "Hiện khung bao quanh", 6, state.ESP_Highlight, function(v) state.ESP_Highlight=v; refreshAllESPVisuals(); saveAllData() end)
    __hub.AddToggle(__cards.Left, "Hiện ô vuông", 7, state.ESP_Box, function(v) state.ESP_Box=v; refreshAllESPVisuals(); saveAllData() end)
    __hub.AddToggle(__cards.Left, "Hiện đường chỉ hướng", 8, state.ESP_Tracer, function(v) state.ESP_Tracer=v; refreshAllESPVisuals(); saveAllData() end)
    __hub.AddSlider(__cards.Right, "Khoảng cách hiển thị", 1, CONFIG.ESP_MinDist, CONFIG.ESP_LimitDist, 50, CONFIG.ESP_MaxDist, function(v) CONFIG.ESP_MaxDist=v; refreshAllESPVisuals(); saveAllData() end)
    __hub.AddSlider(__cards.Right, "Vị trí đường X", 2, -100, 100, 1, CONFIG.Tracer_X, function(v) CONFIG.Tracer_X=v; refreshAllESPVisuals(); saveAllData() end)
    __hub.AddSlider(__cards.Right, "Vị trí đường Y", 3, -100, 100, 1, CONFIG.Tracer_Y, function(v) CONFIG.Tracer_Y=v; refreshAllESPVisuals(); saveAllData() end)
    __hub.AddSlider(__cards.Right, "Độ cao trên đầu", 4, 0.5, 8, 0.1, CONFIG.Tracer_Above_Head, function(v) CONFIG.Tracer_Above_Head=v; refreshAllESPVisuals(); saveAllData() end)
    __hub.AddButton(__cards.Right, "Kiểu đường: " .. (TRACER_LABELS[state.Tracer_Filter] or state.Tracer_Filter), 5, function(b) local idx=1; for i,m in ipairs(TRACER_MODES) do if m==state.Tracer_Filter then idx=i break end end; state.Tracer_Filter=TRACER_MODES[(idx % #TRACER_MODES)+1]; b.Text="Kiểu đường: " .. (TRACER_LABELS[state.Tracer_Filter] or state.Tracer_Filter); refreshAllESPVisuals(); saveAllData() end)
end
screenGui.Enabled = false

end

-- MODULE DỊCH CHUYỂN
do
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local Camera = workspace.CurrentCamera

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if playerGui:FindFirstChild("MagicTPTestUI") then
	playerGui.MagicTPTestUI:Destroy()
end

local AIR_MODES = { "LIMIT", "NEAREST", "EDGE" }
local AIR_LABELS = {
	LIMIT = "Giới hạn khoảng cách",
	NEAREST = "Gần nhất dọc đường",
	EDGE = "Tới rìa map/đảo"
}

local EFFECT_STYLES = { "PORTAL", "WARP" }
local EFFECT_LABELS = {
	PORTAL = "Cổng A - B",
	WARP = "Cầu ép & Sét"
}

local GATE_TYPES = { "HORIZONTAL", "VERTICAL" }
local GATE_TYPE_LABELS = {
	HORIZONTAL = "Ngang",
	VERTICAL = "Dọc"
}

local COMPLEXITY_MODES = { "MINIMAL", "STANDARD", "ELABORATE" }
local COMPLEXITY_LABELS = {
	MINIMAL = "Tối giản",
	STANDARD = "Tiêu chuẩn",
	ELABORATE = "Cầu kỳ"
}

local SOUND_MODES = { "SWIFT", "THUNDER", "GATE" }
local SOUND_LABELS = {
	SWIFT = "Vút nhanh",
	THUNDER = "Sét giật",
	GATE = "Cổng mở"
}

local SOUND_IDS = {
	SWIFT = "rbxassetid://9118823105",
	THUNDER = "rbxassetid://9114221580",
	GATE = "rbxassetid://9118828562"
}

local CONFIG = {
	Max_TP_Range = 250,
	Safe_Height_Offset = 3.2,
	Max_Map_Radius = 1500,
	Pre_TP_Delay = 1.5,
	TP_Cooldown = 0.35,
	Door_Open_Time = 0.28,
	Proximity_Open_Dist = 12,
	Expand_Radius = 18,
	Portal_Size = 6.5,
	Portal_Duration = 3.5,
	Sphere_Size = 9.0,
	Effect_Intensity = 1.0,
	Effect_Density = 6,
	GateA_X = 0,
	GateA_Y = 0,
	GateA_Z = 0,
	GateB_X = 0,
	GateB_Y = 0,
	GateB_Z = 0,
	Color_Hue = 0.08,
	Color_Value = 1.0,
	Sound_Volume = 0.45,
	Sound_Pitch = 1.15
}

local state = {
	Enabled = true,
	Auto_TP_On_Tap = true,
	Air_Mode = "LIMIT",
	Climb_Top = true,
	Drop_Y = false,
	Edge_Guard = true,
	Pre_Delay_Enabled = true,
	Cooldown_Enabled = true,
	Effect_Enabled = true,
	Effect_Style = "PORTAL",
	GateA_Type = "HORIZONTAL",
	GateB_Type = "VERTICAL",
	Proximity_Door = false,
	Complexity = "ELABORATE",
	Aura_Enabled = true,
	Portal_Touch_TP = true,
	Others_Can_Enter = true,
	Show_Others_FX = true,
	Expand_Nearby = true,
	Sound_Enabled = true,
	Sound_Mode = "GATE",
	Action_Enabled = true
}

local lastDest = nil
local lastTPClock = 0
local lastRelayClock = 0
local isChargingTP = false
local isWarpingSmooth = false
local activeChargeToken = 0
local activeLinkPair = nil

local uiPos = {
	IconX = nil,
	IconY = nil,
	MenuX = nil,
	MenuY = nil
}

local SAVE_FILE = "MagicTPTest_Config.json"
local hasFileIO = (typeof(writefile) == "function" and typeof(readfile) == "function" and typeof(isfile) == "function")
local envCache = (typeof(getgenv) == "function") and getgenv() or _G

local function round1(v)
	return math.floor(v * 10 + 0.5) / 10
end

local function round2(v)
	return math.floor(v * 100 + 0.5) / 100
end

local function saveData()
	local payload = {
		config = {
			Max_TP_Range = CONFIG.Max_TP_Range,
			Safe_Height_Offset = CONFIG.Safe_Height_Offset,
			Max_Map_Radius = CONFIG.Max_Map_Radius,
			Pre_TP_Delay = CONFIG.Pre_TP_Delay,
			TP_Cooldown = CONFIG.TP_Cooldown,
			Door_Open_Time = CONFIG.Door_Open_Time,
			Proximity_Open_Dist = CONFIG.Proximity_Open_Dist,
			Expand_Radius = CONFIG.Expand_Radius,
			Portal_Size = CONFIG.Portal_Size,
			Portal_Duration = CONFIG.Portal_Duration,
			Sphere_Size = CONFIG.Sphere_Size,
			Effect_Intensity = CONFIG.Effect_Intensity,
			Effect_Density = CONFIG.Effect_Density,
			GateA_X = CONFIG.GateA_X,
			GateA_Y = CONFIG.GateA_Y,
			GateA_Z = CONFIG.GateA_Z,
			GateB_X = CONFIG.GateB_X,
			GateB_Y = CONFIG.GateB_Y,
			GateB_Z = CONFIG.GateB_Z,
			Color_Hue = CONFIG.Color_Hue,
			Color_Value = CONFIG.Color_Value,
			Sound_Volume = CONFIG.Sound_Volume,
			Sound_Pitch = CONFIG.Sound_Pitch
		},
		state = {
			Enabled = state.Enabled,
			Auto_TP_On_Tap = state.Auto_TP_On_Tap,
			Air_Mode = state.Air_Mode,
			Climb_Top = state.Climb_Top,
			Drop_Y = state.Drop_Y,
			Edge_Guard = state.Edge_Guard,
			Pre_Delay_Enabled = state.Pre_Delay_Enabled,
			Cooldown_Enabled = state.Cooldown_Enabled,
			Effect_Enabled = state.Effect_Enabled,
			Effect_Style = state.Effect_Style,
			GateA_Type = state.GateA_Type,
			GateB_Type = state.GateB_Type,
			Proximity_Door = state.Proximity_Door,
			Complexity = state.Complexity,
			Aura_Enabled = state.Aura_Enabled,
			Portal_Touch_TP = state.Portal_Touch_TP,
			Others_Can_Enter = state.Others_Can_Enter,
			Show_Others_FX = state.Show_Others_FX,
			Expand_Nearby = state.Expand_Nearby,
			Sound_Enabled = state.Sound_Enabled,
			Sound_Mode = state.Sound_Mode,
			Action_Enabled = state.Action_Enabled
		},
		lastDest = lastDest and { lastDest.X, lastDest.Y, lastDest.Z } or nil,
		uiPos = uiPos
	}
	envCache._MagicTPTestSaved = payload
	if hasFileIO then
		pcall(function()
			writefile(SAVE_FILE, HttpService:JSONEncode(payload))
		end)
	end
end

local function loadData()
	local decoded = nil
	if hasFileIO then
		pcall(function()
			if isfile(SAVE_FILE) then
				decoded = HttpService:JSONDecode(readfile(SAVE_FILE))
			end
		end)
	end
	if type(decoded) ~= "table" and type(envCache._MagicTPTestSaved) == "table" then
		decoded = envCache._MagicTPTestSaved
	end
	if type(decoded) ~= "table" then return end

	if type(decoded.config) == "table" then
		local c = decoded.config
		if type(c.Max_TP_Range) == "number" then CONFIG.Max_TP_Range = math.clamp(math.floor(c.Max_TP_Range + 0.5), 10, 50000) end
		if type(c.Safe_Height_Offset) == "number" then CONFIG.Safe_Height_Offset = math.clamp(round1(c.Safe_Height_Offset), 1, 20) end
		if type(c.Max_Map_Radius) == "number" then CONFIG.Max_Map_Radius = math.clamp(math.floor(c.Max_Map_Radius + 0.5), 50, 100000) end
		if type(c.Pre_TP_Delay) == "number" then CONFIG.Pre_TP_Delay = math.clamp(round2(c.Pre_TP_Delay), 0, 30) end
		if type(c.TP_Cooldown) == "number" then CONFIG.TP_Cooldown = math.clamp(round2(c.TP_Cooldown), 0, 30) end
		if type(c.Door_Open_Time) == "number" then CONFIG.Door_Open_Time = math.clamp(round2(c.Door_Open_Time), 0.05, 5) end
		if type(c.Proximity_Open_Dist) == "number" then CONFIG.Proximity_Open_Dist = math.clamp(round1(c.Proximity_Open_Dist), 2, 120) end
		if type(c.Expand_Radius) == "number" then CONFIG.Expand_Radius = math.clamp(math.floor(c.Expand_Radius + 0.5), 4, 150) end
		if type(c.Portal_Size) == "number" then CONFIG.Portal_Size = math.clamp(round1(c.Portal_Size), 2, 40) end
		if type(c.Portal_Duration) == "number" then CONFIG.Portal_Duration = math.clamp(round2(c.Portal_Duration), 0.4, 30) end
		if type(c.Sphere_Size) == "number" then CONFIG.Sphere_Size = math.clamp(round1(c.Sphere_Size), 2, 50) end
		if type(c.Effect_Intensity) == "number" then CONFIG.Effect_Intensity = math.clamp(round1(c.Effect_Intensity), 0.2, 5) end
		if type(c.Effect_Density) == "number" then CONFIG.Effect_Density = math.clamp(math.floor(c.Effect_Density + 0.5), 1, 24) end
		for _, k in ipairs({ "GateA_X", "GateA_Y", "GateA_Z", "GateB_X", "GateB_Y", "GateB_Z" }) do
			if type(c[k]) == "number" then CONFIG[k] = math.clamp(round1(c[k]), -80, 80) end
		end
		if type(c.Color_Hue) == "number" then CONFIG.Color_Hue = math.clamp(c.Color_Hue, 0, 1) end
		if type(c.Color_Value) == "number" then CONFIG.Color_Value = math.clamp(c.Color_Value, 0.2, 1) end
		if type(c.Sound_Volume) == "number" then CONFIG.Sound_Volume = math.clamp(round2(c.Sound_Volume), 0, 2) end
		if type(c.Sound_Pitch) == "number" then CONFIG.Sound_Pitch = math.clamp(round2(c.Sound_Pitch), 0.3, 3) end
	end

	if type(decoded.state) == "table" then
		local s = decoded.state
		if type(s.Enabled) == "boolean" then state.Enabled = s.Enabled end
		if type(s.Auto_TP_On_Tap) == "boolean" then state.Auto_TP_On_Tap = s.Auto_TP_On_Tap end
		if type(s.Air_Mode) == "string" and AIR_LABELS[s.Air_Mode] then state.Air_Mode = s.Air_Mode end
		if type(s.Climb_Top) == "boolean" then state.Climb_Top = s.Climb_Top end
		if type(s.Drop_Y) == "boolean" then state.Drop_Y = s.Drop_Y end
		if type(s.Edge_Guard) == "boolean" then state.Edge_Guard = s.Edge_Guard end
		if type(s.Pre_Delay_Enabled) == "boolean" then state.Pre_Delay_Enabled = s.Pre_Delay_Enabled end
		if type(s.Cooldown_Enabled) == "boolean" then state.Cooldown_Enabled = s.Cooldown_Enabled end
		if type(s.Effect_Enabled) == "boolean" then state.Effect_Enabled = s.Effect_Enabled end
		if type(s.Effect_Style) == "string" and EFFECT_LABELS[s.Effect_Style] then state.Effect_Style = s.Effect_Style end
		if type(s.GateA_Type) == "string" and GATE_TYPE_LABELS[s.GateA_Type] then state.GateA_Type = s.GateA_Type end
		if type(s.GateB_Type) == "string" and GATE_TYPE_LABELS[s.GateB_Type] then state.GateB_Type = s.GateB_Type end
		if type(s.Proximity_Door) == "boolean" then state.Proximity_Door = s.Proximity_Door end
		if type(s.Complexity) == "string" and COMPLEXITY_LABELS[s.Complexity] then state.Complexity = s.Complexity end
		if type(s.Aura_Enabled) == "boolean" then state.Aura_Enabled = s.Aura_Enabled end
		if type(s.Portal_Touch_TP) == "boolean" then state.Portal_Touch_TP = s.Portal_Touch_TP end
		if type(s.Others_Can_Enter) == "boolean" then state.Others_Can_Enter = s.Others_Can_Enter end
		if type(s.Show_Others_FX) == "boolean" then state.Show_Others_FX = s.Show_Others_FX end
		if type(s.Expand_Nearby) == "boolean" then state.Expand_Nearby = s.Expand_Nearby end
		if type(s.Sound_Enabled) == "boolean" then state.Sound_Enabled = s.Sound_Enabled end
		if type(s.Sound_Mode) == "string" and SOUND_LABELS[s.Sound_Mode] then state.Sound_Mode = s.Sound_Mode end
		if type(s.Action_Enabled) == "boolean" then state.Action_Enabled = s.Action_Enabled end
	end

	if type(decoded.lastDest) == "table" and #decoded.lastDest == 3 then
		local x, y, z = decoded.lastDest[1], decoded.lastDest[2], decoded.lastDest[3]
		if type(x) == "number" and type(y) == "number" and type(z) == "number" then
			lastDest = Vector3.new(x, y, z)
		end
	end

	if type(decoded.uiPos) == "table" then
		if type(decoded.uiPos.IconX) == "number" then uiPos.IconX = decoded.uiPos.IconX end
		if type(decoded.uiPos.IconY) == "number" then uiPos.IconY = decoded.uiPos.IconY end
		if type(decoded.uiPos.MenuX) == "number" then uiPos.MenuX = decoded.uiPos.MenuX end
		if type(decoded.uiPos.MenuY) == "number" then uiPos.MenuY = decoded.uiPos.MenuY end
	end
end

loadData()

local function getPaletteFromHSV(hVal, vVal)
	local h = math.clamp(hVal, 0, 1)
	local v = math.clamp(vVal, 0.2, 1)
	return {
		outer = Color3.fromHSV(h, 0.85, v),
		inner = Color3.fromHSV(h, 0.35, math.min(1, v * 1.15)),
		bolt = Color3.fromHSV((h + 0.03) % 1, 0.65, math.min(1, v * 1.1)),
		core = Color3.fromHSV(h, 0.08, 1),
		wood = Color3.fromHSV(h, 0.72, math.clamp(v * 0.32, 0.08, 0.38))
	}
end

local function getPalette()
	return getPaletteFromHSV(CONFIG.Color_Hue, CONFIG.Color_Value)
end

local function getComplexityFactor()
	if state.Complexity == "MINIMAL" then
		return 0.55
	elseif state.Complexity == "ELABORATE" then
		return 1.6
	end
	return 1.0
end

local function getCharAndHRP(plr)
	local targetPlr = plr or player
	local char = targetPlr.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	return char, hrp, hum
end

local function buildWorldParams()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character then
			table.insert(ignore, plr.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	params.IgnoreWater = false
	return params
end

local function createFXFolder(lifetime)
	local f = Instance.new("Folder")
	f.Name = "MagicTPFXGroup"
	f.Parent = workspace
	Debris:AddItem(f, (lifetime or 1.5) + 0.8)
	return f
end

local function makeFXPart(parent, shape, size, cf, col, mat, trans, life)
	local p = Instance.new("Part")
	p.Name = "MagicTPFXPart"
	p.Shape = shape
	p.Material = mat or Enum.Material.Neon
	p.Color = col
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Transparency = math.clamp(trans or 0.15, 0, 1)
	p.Parent = parent
	Debris:AddItem(p, (life or 0.5) + 0.15)
	return p
end

local function getIntensityScale()
	return math.clamp(CONFIG.Effect_Intensity, 0.2, 5) * math.clamp(getComplexityFactor(), 0.6, 1.5)
end

local function getDensityCount()
	return math.clamp(math.floor(CONFIG.Effect_Density * getComplexityFactor() + 0.5), 1, 30)
end
local syncEvent = ReplicatedStorage:FindFirstChild("PortalFXSyncEvent")
local tpOthersEvent = ReplicatedStorage:FindFirstChild("PortalFXTPOthersEvent")

local function spawnBoltBetween(parent, startPos, endPos, colMain, colCore, life, thicknessMult)
	local diff = endPos - startPos
	local totalLen = diff.Magnitude
	if totalLen < 0.15 then return end
	local dir = diff.Unit
	local rightVec = dir:Cross(Vector3.new(0, 1, 0))
	if rightVec.Magnitude < 0.05 then
		rightVec = dir:Cross(Vector3.new(1, 0, 0))
	end
	rightVec = rightVec.Unit
	local upVec = rightVec:Cross(dir).Unit

	local segCount = math.clamp(math.floor(totalLen / 3.0) + 2, 3, 12)
	local jitterAmp = math.clamp(totalLen * 0.06, 0.18, 1.4) * math.clamp(getIntensityScale(), 0.5, 1.8)
	local thick = 0.09 * (thicknessMult or 1) * math.clamp(getIntensityScale(), 0.6, 2.0)

	local pts = { startPos }
	for i = 1, segCount - 1 do
		local t = i / segCount
		local envelope = math.sin(t * math.pi)
		local n1 = (math.random() * 2 - 1) * jitterAmp * envelope
		local n2 = (math.random() * 2 - 1) * jitterAmp * envelope
		table.insert(pts, startPos + dir * (totalLen * t) + rightVec * n1 + upVec * n2)
	end
	table.insert(pts, endPos)

	local dur = life or 0.26
	for i = 1, #pts - 1 do
		local a = pts[i]
		local b = pts[i + 1]
		local segLen = math.max(0.05, (b - a).Magnitude)
		local mid = (a + b) * 0.5
		local cf = CFrame.lookAt(mid, b)
		local bolt = makeFXPart(parent, Enum.PartType.Block, Vector3.new(thick, thick, segLen), cf, (i % 2 == 0) and colCore or colMain, Enum.Material.Neon, 0.15, dur)
		TweenService:Create(bolt, TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			Size = Vector3.new(0.015, 0.015, segLen),
			Transparency = 1
		}):Play()
	end
end

local function burstLightningOutward(parent, originPos, outwardCount, maxDist, colMain, colCore)
	local count = math.min(outwardCount or getDensityCount(), 18)
	local radius = maxDist or (4.0 * math.clamp(getIntensityScale(), 0.6, 2.0))
	for i = 1, count do
		local ang = (math.pi * 2 / count) * i + (math.random() - 0.5) * 0.35
		local yOff = (math.random() * 2 - 1) * 0.45
		local dir = Vector3.new(math.cos(ang), yOff, math.sin(ang)).Unit
		local target = originPos + dir * (radius * (0.65 + math.random() * 0.45))
		spawnBoltBetween(parent, originPos, target, colMain, colCore, 0.24, 0.9)
	end
end

local function spawnAuraBurst(parent, centerPos, pal, duration, scaleMult)
	if not state.Aura_Enabled or not parent then return end
	local dur = duration or 0.55
	local m = (scaleMult or 1) * math.clamp(getIntensityScale(), 0.6, 1.8)
	local baseR = math.clamp(CONFIG.Sphere_Size * 0.42 * m, 2.2, 18)

	local outerHalo = makeFXPart(parent, Enum.PartType.Cylinder, Vector3.new(0.14, baseR * 1.4, baseR * 1.4), CFrame.new(centerPos - Vector3.new(0, 1.1, 0)) * CFrame.Angles(0, 0, math.rad(90)), pal.outer, Enum.Material.Neon, 0.35, dur)
	local innerHalo = makeFXPart(parent, Enum.PartType.Cylinder, Vector3.new(0.18, baseR * 0.85, baseR * 0.85), CFrame.new(centerPos - Vector3.new(0, 1.05, 0)) * CFrame.Angles(0, 0, math.rad(90)), pal.inner, Enum.Material.Neon, 0.25, dur)

	local plumes = {}
	local plumeCount = (state.Complexity == "MINIMAL") and 4 or ((state.Complexity == "ELABORATE") and 10 or 6)
	for i = 1, plumeCount do
		local ang = (math.pi * 2 / plumeCount) * i
		local px = math.cos(ang) * (baseR * 0.55)
		local pz = math.sin(ang) * (baseR * 0.55)
		local h = (2.6 + math.random() * 1.6) * m
		local plume = makeFXPart(parent, Enum.PartType.Block, Vector3.new(0.24 * m, h, 0.24 * m), CFrame.new(centerPos + Vector3.new(px, h * 0.35 - 1.1, pz)), (i % 2 == 0) and pal.inner or pal.outer, Enum.Material.Neon, 0.35, dur)
		table.insert(plumes, { part = plume, ang = ang, rad = baseR * 0.55, h = h })
	end

	TweenService:Create(outerHalo, TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.1, baseR * 2.1, baseR * 2.1),
		Transparency = 1
	}):Play()
	TweenService:Create(innerHalo, TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.12, baseR * 1.45, baseR * 1.45),
		Transparency = 1
	}):Play()

	local elapsed = 0
	local conn
	conn = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		if elapsed >= dur or not parent.Parent then
			if conn then conn:Disconnect() end
			return
		end
		local alpha = math.clamp(elapsed / dur, 0, 1)
		for _, item in ipairs(plumes) do
			if item.part.Parent then
				local a = item.ang + elapsed * 4.5
				local rNow = item.rad * (1 + alpha * 0.55)
				local yNow = centerPos.Y - 1.1 + (item.h * 0.5) + alpha * (1.8 * m)
				local pos = Vector3.new(centerPos.X + math.cos(a) * rNow, yNow, centerPos.Z + math.sin(a) * rNow)
				item.part.CFrame = CFrame.new(pos) * CFrame.Angles(0, -a, math.rad(8 * math.sin(elapsed * 8 + item.ang)))
				item.part.Size = Vector3.new(0.24 * m * (1 - alpha * 0.5), item.h * (1 - alpha * 0.35), 0.24 * m * (1 - alpha * 0.5))
				item.part.Transparency = math.clamp(0.35 + alpha * 0.65, 0, 1)
			end
		end
	end)
end

local function createConfigurableGate(parent, centerCF, sideLen, duration, pal, opts, onTouchCallback)
	local leafParts = {}
	local allParts = {}
	local function addPart(shape, size, localCF, col, mat, trans, leafSign)
		local p = makeFXPart(parent, shape, size, centerCF * localCF, col, mat, trans, duration)
		table.insert(allParts, { part = p, baseTrans = trans })
		if leafSign then
			table.insert(leafParts, { part = p, localCF = localCF, leafSign = leafSign })
		end
		return p
	end

	local half = sideLen * 0.5
	local railThick = math.clamp(0.16 * math.clamp(getIntensityScale(), 0.6, 1.8), 0.11, 0.34)
	local gridThick = math.clamp(0.075 * math.clamp(getIntensityScale(), 0.6, 1.6), 0.05, 0.16)

	addPart(Enum.PartType.Block, Vector3.new(sideLen * 0.94, sideLen * 0.94, 0.06), CFrame.new(0, 0, -0.02), pal.inner, Enum.Material.Neon, 0.52, nil)
	addPart(Enum.PartType.Block, Vector3.new(sideLen * 1.04, sideLen * 1.04, 0.05), CFrame.new(0, 0, 0.01), pal.outer, Enum.Material.Neon, 0.72, nil)

	addPart(Enum.PartType.Block, Vector3.new(sideLen + railThick, railThick * 1.25, railThick), CFrame.new(0, half, 0), pal.wood, Enum.Material.SmoothPlastic, 0.12, nil)
	addPart(Enum.PartType.Block, Vector3.new(sideLen + railThick, railThick * 1.25, railThick), CFrame.new(0, -half, 0), pal.wood, Enum.Material.SmoothPlastic, 0.12, nil)
	addPart(Enum.PartType.Block, Vector3.new(railThick, sideLen + railThick, railThick), CFrame.new(-half, 0, 0), pal.wood, Enum.Material.SmoothPlastic, 0.12, nil)
	addPart(Enum.PartType.Block, Vector3.new(railThick, sideLen + railThick, railThick), CFrame.new(half, 0, 0), pal.wood, Enum.Material.SmoothPlastic, 0.12, nil)

	local trimGlow = addPart(Enum.PartType.Block, Vector3.new(sideLen + railThick * 1.5, sideLen + railThick * 1.5, 0.05), CFrame.new(0, 0, 0.02), pal.outer, Enum.Material.Neon, 0.28, nil)

	local leafW = half * 0.96
	local leafH = sideLen * 0.92
	local gridDivs = (state.Complexity == "MINIMAL") and 2 or ((state.Complexity == "ELABORATE") and 4 or 3)

	for _, sign in ipairs({ -1, 1 }) do
		local baseX = sign * (half * 0.48)
		addPart(Enum.PartType.Block, Vector3.new(leafW, leafH, 0.08), CFrame.new(baseX, 0, 0.03), pal.inner, Enum.Material.Neon, 0.44, sign)
		for i = 1, gridDivs - 1 do
			local yOff = -half + (sideLen / gridDivs) * i
			addPart(Enum.PartType.Block, Vector3.new(leafW * 0.96, gridThick, gridThick), CFrame.new(baseX, yOff, 0.05), pal.wood, Enum.Material.SmoothPlastic, 0.15, sign)
		end
		addPart(Enum.PartType.Block, Vector3.new(gridThick, leafH, gridThick), CFrame.new(baseX - leafW * 0.48, 0, 0.05), pal.wood, Enum.Material.SmoothPlastic, 0.15, sign)
		addPart(Enum.PartType.Block, Vector3.new(gridThick, leafH, gridThick), CFrame.new(baseX + leafW * 0.48, 0, 0.05), pal.wood, Enum.Material.SmoothPlastic, 0.15, sign)
	end

	if state.Complexity == "ELABORATE" then
		local cOff = half * 0.85
		for _, cx in ipairs({ -cOff, cOff }) do
			for _, cy in ipairs({ -cOff, cOff }) do
				addPart(Enum.PartType.Block, Vector3.new(0.24, 0.24, 0.18), CFrame.new(cx, cy, 0.08), pal.core, Enum.Material.Neon, 0.2, nil)
			end
		end
	end

	local proxEnabled = (opts and opts.proximityDoor ~= nil) and opts.proximityDoor or state.Proximity_Door
	local proxDist = (opts and opts.proximityDist) or CONFIG.Proximity_Open_Dist
	local openDur = math.clamp((opts and opts.doorOpenTime) or CONFIG.Door_Open_Time, 0.05, math.max(0.05, duration * 0.7))
	local maxSlide = half * 0.56
	local closeBeforeEnd = 0.35
	local closeStart = math.max(openDur * 0.5, duration - closeBeforeEnd)

	local openRatio = proxEnabled and 0 or 1
	local isGateUsable = false

	local function setOpenRatio(r)
		openRatio = math.clamp(r, 0, 1)
		local eased = openRatio * openRatio * (3 - 2 * openRatio)
		for _, item in ipairs(leafParts) do
			if item.part and item.part.Parent then
				item.part.CFrame = centerCF * CFrame.new(item.leafSign * maxSlide * eased, 0, 0) * item.localCF
			end
		end
	end
	setOpenRatio(openRatio)

	local touchHitbox = nil
	if onTouchCallback then
		touchHitbox = Instance.new("Part")
		touchHitbox.Name = "MagicTPGateTouch"
		touchHitbox.Size = Vector3.new(math.max(3.2, sideLen * 0.94), math.max(3.2, sideLen * 0.94), 3.0)
		touchHitbox.CFrame = centerCF
		touchHitbox.Anchored = true
		touchHitbox.CanCollide = false
		touchHitbox.CanQuery = false
		touchHitbox.Transparency = 1
		touchHitbox.Parent = parent
		Debris:AddItem(touchHitbox, duration + 0.1)

		local lastTouchClock = 0
		touchHitbox.Touched:Connect(function(hitPart)
			if not state.Portal_Touch_TP or not isGateUsable then return end
			if openRatio < 0.45 then return end
			if isWarpingSmooth or isChargingTP then return end
			local char = player.Character
			if not char or not hitPart:IsDescendantOf(char) then return end
			local now = os.clock()
			if (now - lastTouchClock) < 0.45 then return end
			lastTouchClock = now
			onTouchCallback()
		end)
	end

	local elapsed = 0
	local animConn
	animConn = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		if elapsed >= duration or not parent.Parent then
			isGateUsable = false
			if animConn then animConn:Disconnect() end
			return
		end

		local closingPhase = (elapsed >= closeStart)
		local targetOpen = 0
		if closingPhase then
			targetOpen = 0
		elseif proxEnabled then
			local _, hrp = getCharAndHRP(player)
			if hrp and (hrp.Position - centerCF.Position).Magnitude <= proxDist then
				targetOpen = 1
			else
				targetOpen = 0
			end
		else
			targetOpen = 1
		end

		local step = dt / openDur
		if targetOpen > openRatio then
			setOpenRatio(math.min(targetOpen, openRatio + step))
		elseif targetOpen < openRatio then
			setOpenRatio(math.max(targetOpen, openRatio - step))
		end

		isGateUsable = (not closingPhase) and (openRatio >= 0.45)

		local fadeMult = 1
		if closingPhase then
			fadeMult = math.clamp(1 - (elapsed - closeStart) / closeBeforeEnd, 0, 1)
		end

		for _, item in ipairs(allParts) do
			if item.part and item.part.Parent then
				local baseVis = 1 - item.baseTrans
				local curVis = math.clamp(baseVis * fadeMult, 0, 1)
				item.part.Transparency = 1 - curVis
			end
		end
	end)

	return {
		centerPos = centerCF.Position,
		isOpen = function()
			return isGateUsable
		end,
		emitFromInside = function(rayCount)
			if not parent.Parent then return end
			local n = math.min(rayCount or getDensityCount(), 18)
			for i = 1, n do
				local rx = (math.random() * 2 - 1) * (half * 0.75)
				local ry = (math.random() * 2 - 1) * (half * 0.75)
				local startPt = (centerCF * CFrame.new(rx, ry, 0.06)).Position
				local outDir = (centerCF.RightVector * rx + centerCF.UpVector * ry + centerCF.LookVector * (sideLen * 0.45)).Unit
				local endPt = startPt + outDir * (sideLen * 0.45 * math.clamp(getIntensityScale(), 0.6, 2.0))
				spawnBoltBetween(parent, startPt, endPt, pal.outer, pal.core, 0.26, 0.95)
			end
		end,
		pulseGlow = function()
			if trimGlow and trimGlow.Parent then
				TweenService:Create(trimGlow, TweenInfo.new(0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					Size = Vector3.new(sideLen + railThick * 2.4, sideLen + railThick * 2.4, 0.08),
					Transparency = 0.05
				}):Play()
			end
		end
	}
end

local function buildSingleGateCFrame(anchorPos, gType, flatLook, isGateB)
	local look = flatLook.Magnitude > 0.01 and flatLook.Unit or Vector3.new(0, 0, -1)
	if gType == "HORIZONTAL" then
		local horizOrient = (CFrame.lookAt(Vector3.zero, look) * CFrame.Angles(math.rad(90), 0, 0)).Rotation
		local yDrop = isGateB and -2.55 or -2.55
		return CFrame.new(anchorPos + Vector3.new(0, yDrop, 0)) * horizOrient
	else
		local backDist = math.clamp(CONFIG.Portal_Size * 0.55 + 1.8, 3.2, 16)
		local vPos = isGateB and (anchorPos - look * backDist + Vector3.new(0, 1.2, 0)) or (anchorPos + look * 2.2 + Vector3.new(0, 1.2, 0))
		return CFrame.lookAt(vPos, vPos + look)
	end
end

local function createGatePair(parent, originPos, destPos, flatLook, duration, pal, opts, onTouchA, onTouchB)
	local sideLen = math.clamp(CONFIG.Portal_Size * 0.85, 2.8, 28)
	local tA = (opts and opts.gateAType) or state.GateA_Type
	local tB = (opts and opts.gateBType) or state.GateB_Type

	local offA = Vector3.new((opts and opts.aX) or CONFIG.GateA_X, (opts and opts.aY) or CONFIG.GateA_Y, (opts and opts.aZ) or CONFIG.GateA_Z)
	local offB = Vector3.new((opts and opts.bX) or CONFIG.GateB_X, (opts and opts.bY) or CONFIG.GateB_Y, (opts and opts.bZ) or CONFIG.GateB_Z)

	local cfA = buildSingleGateCFrame(originPos + offA, tA, flatLook, false)
	local cfB = buildSingleGateCFrame(destPos + offB, tB, flatLook, true)

	local doorA = createConfigurableGate(parent, cfA, sideLen, duration, pal, opts, onTouchA)
	local doorB = createConfigurableGate(parent, cfB, sideLen, duration, pal, opts, onTouchB)

	spawnBoltBetween(parent, doorA.centerPos, doorB.centerPos, pal.bolt, pal.core, 0.28, 1.0)
	return doorA, doorB, cfB
end

local function broadcastFXToOthers(originPos, destPos, flatLook)
	if not state.Show_Others_FX or not syncEvent or not syncEvent:IsA("RemoteEvent") then return end
	pcall(function()
		syncEvent:FireServer({
			ox = originPos.X, oy = originPos.Y, oz = originPos.Z,
			dx = destPos.X, dy = destPos.Y, dz = destPos.Z,
			lx = flatLook.X, lz = flatLook.Z,
			tA = state.GateA_Type,
			tB = state.GateB_Type,
			sz = CONFIG.Portal_Size,
			dur = CONFIG.Portal_Duration,
			openDur = CONFIG.Door_Open_Time,
			proxDoor = state.Proximity_Door,
			proxDist = CONFIG.Proximity_Open_Dist,
			aX = CONFIG.GateA_X, aY = CONFIG.GateA_Y, aZ = CONFIG.GateA_Z,
			bX = CONFIG.GateB_X, bY = CONFIG.GateB_Y, bZ = CONFIG.GateB_Z,
			hue = CONFIG.Color_Hue,
			val = CONFIG.Color_Value
		})
	end)
end

local function requestOthersTP(anchorPos, destPos, flatLook)
	if not state.Others_Can_Enter or not tpOthersEvent or not tpOthersEvent:IsA("RemoteEvent") then return end
	local r = math.max(2, CONFIG.Expand_Radius)
	local ids = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			local _, oHRP = getCharAndHRP(plr)
			if oHRP and (oHRP.Position - anchorPos).Magnitude <= r then
				table.insert(ids, plr.UserId)
			end
		end
	end
	if #ids == 0 then return end
	pcall(function()
		tpOthersEvent:FireServer({
			userIds = ids,
			dx = destPos.X, dy = destPos.Y, dz = destPos.Z,
			lx = flatLook.X, lz = flatLook.Z
		})
	end)
end

if syncEvent and syncEvent:IsA("RemoteEvent") then
	syncEvent.OnClientEvent:Connect(function(sender, payload)
		if sender == player or not state.Show_Others_FX or type(payload) ~= "table" then return end
		local origin = Vector3.new(payload.ox or 0, payload.oy or 0, payload.oz or 0)
		local dest = Vector3.new(payload.dx or 0, payload.dy or 0, payload.dz or 0)
		local look = Vector3.new(payload.lx or 0, 0, payload.lz or -1)
		if look.Magnitude < 0.01 then look = Vector3.new(0, 0, -1) else look = look.Unit end
		local dur = math.clamp(payload.dur or CONFIG.Portal_Duration, 0.4, 30)
		local pal = getPaletteFromHSV(payload.hue or CONFIG.Color_Hue, payload.val or CONFIG.Color_Value)
		local fxFolder = createFXFolder(dur + 0.6)
		createGatePair(fxFolder, origin, dest, look, dur, pal, {
			gateAType = payload.tA,
			gateBType = payload.tB,
			doorOpenTime = payload.openDur,
			proximityDoor = payload.proxDoor,
			proximityDist = payload.proxDist,
			aX = payload.aX, aY = payload.aY, aZ = payload.aZ,
			bX = payload.bX, bY = payload.bY, bZ = payload.bZ
		}, nil, nil)
		spawnAuraBurst(fxFolder, dest, pal, 0.55, 1.0)
	end)
end
local function runPreChargeSphere(parent, hrp, delaySec, sphereDiameter, pal)
	if delaySec <= 0.01 or not hrp then
		if hrp and state.Effect_Enabled then
			burstLightningOutward(parent, hrp.Position, getDensityCount(), sphereDiameter * 0.6, pal.bolt, pal.core)
			spawnAuraBurst(parent, hrp.Position, pal, 0.45, 0.9)
		end
		return
	end

	local startDia = math.max(2.5, sphereDiameter)
	local endDia = 1.8
	local spherePart = makeFXPart(parent, Enum.PartType.Ball, Vector3.new(startDia, startDia, startDia), CFrame.new(hrp.Position), pal.inner, Enum.Material.Neon, 0.65, delaySec + 0.35)
	local auraShell = nil
	if state.Aura_Enabled and state.Complexity ~= "MINIMAL" then
		auraShell = makeFXPart(parent, Enum.PartType.Ball, Vector3.new(startDia * 1.18, startDia * 1.18, startDia * 1.18), CFrame.new(hrp.Position), pal.outer, Enum.Material.Neon, 0.78, delaySec + 0.35)
	end

	local elapsed = 0
	local firedHitBolt = false
	local conn
	conn = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		local _, curHRP = getCharAndHRP()
		if not curHRP or not spherePart.Parent then
			if conn then conn:Disconnect() end
			return
		end

		local alpha = math.clamp(elapsed / delaySec, 0, 1)
		local smoothAlpha = alpha * alpha * (3 - 2 * alpha)
		local curDia = startDia + (endDia - startDia) * smoothAlpha
		spherePart.Size = Vector3.new(curDia, curDia, curDia)
		spherePart.CFrame = CFrame.new(curHRP.Position)
		spherePart.Transparency = 0.65 - smoothAlpha * 0.25

		if auraShell and auraShell.Parent then
			local aDia = curDia * (1.18 + 0.06 * math.sin(elapsed * 12))
			auraShell.Size = Vector3.new(aDia, aDia, aDia)
			auraShell.CFrame = CFrame.new(curHRP.Position)
			auraShell.Transparency = 0.78 - smoothAlpha * 0.18
		end

		if alpha >= 0.96 and not firedHitBolt then
			firedHitBolt = true
			if state.Effect_Enabled then
				burstLightningOutward(parent, curHRP.Position, getDensityCount(), startDia * 0.6, pal.bolt, pal.core)
				spawnAuraBurst(parent, curHRP.Position, pal, 0.45, 1.0)
			end
			TweenService:Create(spherePart, TweenInfo.new(0.16, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				Size = Vector3.new(startDia * 1.2, startDia * 1.2, startDia * 1.2),
				Transparency = 1
			}):Play()
			if auraShell and auraShell.Parent then
				TweenService:Create(auraShell, TweenInfo.new(0.16, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					Size = Vector3.new(startDia * 1.4, startDia * 1.4, startDia * 1.4),
					Transparency = 1
				}):Play()
			end
		end

		if elapsed >= delaySec then
			if conn then conn:Disconnect() end
		end
	end)

	task.wait(delaySec)
end

local function expandNearbyLightning(parent, originPos, destPos, pal)
	if not state.Expand_Nearby then return end
	local r = CONFIG.Expand_Radius

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character then
			local oHRP = plr.Character:FindFirstChild("HumanoidRootPart")
			if oHRP then
				local d1 = (oHRP.Position - originPos).Magnitude
				local d2 = (oHRP.Position - destPos).Magnitude
				if d1 <= r or d2 <= r then
					local anchor = (d2 <= d1) and destPos or originPos
					spawnBoltBetween(parent, anchor, oHRP.Position, pal.bolt, pal.core, 0.26, 0.95)
					burstLightningOutward(parent, oHRP.Position, math.max(3, math.floor(getDensityCount() * 0.6)), math.clamp(CONFIG.Sphere_Size * 0.45, 2.5, 14), pal.bolt, pal.core)
					spawnAuraBurst(parent, oHRP.Position, pal, 0.4, 0.65)
				end
			end
		end
	end
end

local function playTPSound(hrp)
	if not state.Sound_Enabled or not hrp then return end
	pcall(function()
		local snd = Instance.new("Sound")
		snd.Name = "MagicTPSound"
		snd.SoundId = SOUND_IDS[state.Sound_Mode] or SOUND_IDS.SWIFT
		snd.Volume = math.clamp(CONFIG.Sound_Volume * math.sqrt(getIntensityScale()), 0, 2)
		snd.PlaybackSpeed = math.clamp(CONFIG.Sound_Pitch, 0.3, 3)
		snd.Parent = hrp
		snd:Play()
		Debris:AddItem(snd, 2.0)
	end)
end

local function runTPAction(hum, destPos)
	if not state.Action_Enabled or not hum then return end
	pcall(function()
		local belowRes = workspace:Raycast(destPos, Vector3.new(0, -6.5, 0), buildWorldParams())
		if belowRes and not state.Drop_Y then
			hum:ChangeState(Enum.HumanoidStateType.Landed)
		else
			hum:ChangeState(Enum.HumanoidStateType.Freefall)
		end
	end)
end

local function smoothGlideHRP(hrp, startCF, endCF, duration)
	if not hrp then return end
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	if duration <= 0.01 then
		hrp.CFrame = endCF
		return
	end
	isWarpingSmooth = true
	local elapsed = 0
	while elapsed < duration do
		local dt = RunService.RenderStepped:Wait()
		elapsed += dt
		local _, curHRP = getCharAndHRP()
		if not curHRP then break end
		local t = math.clamp(elapsed / duration, 0, 1)
		local eased = t * t * (3 - 2 * t)
		curHRP.AssemblyLinearVelocity = Vector3.zero
		curHRP.AssemblyAngularVelocity = Vector3.zero
		curHRP.CFrame = startCF:Lerp(endCF, eased)
	end
	local _, finalHRP = getCharAndHRP()
	if finalHRP then
		finalHRP.AssemblyLinearVelocity = Vector3.zero
		finalHRP.AssemblyAngularVelocity = Vector3.zero
		finalHRP.CFrame = endCF
	end
	isWarpingSmooth = false
end

local function probeHighestTopAtXZ(x, z, minTopY, worldParams)
	local startY = math.max((minTopY or 0) + 250, 350)
	local res = workspace:Raycast(Vector3.new(x, startY, z), Vector3.new(0, -800, 0), worldParams)
	if res and res.Instance then
		if res.Instance:IsA("BasePart") or res.Instance.Name == "Terrain" then
			return res.Position + Vector3.new(0, CONFIG.Safe_Height_Offset, 0)
		end
	end
	return nil
end

local function probeStandingGround(xzPos, baseY, worldParams)
	local startY = math.max((baseY or 0) + 80, 160)
	local res = workspace:Raycast(Vector3.new(xzPos.X, startY, xzPos.Z), Vector3.new(0, -450, 0), worldParams)
	if res and res.Instance then
		if res.Instance:IsA("BasePart") and (res.Instance.CanCollide or res.Instance.Name == "Terrain") then
			return res.Position + Vector3.new(0, CONFIG.Safe_Height_Offset, 0)
		end
	end
	return nil
end

local function findStandableEdgePoint(originPos, flatDir, maxDist, worldParams)
	local dir = Vector3.new(flatDir.X, 0, flatDir.Z)
	if dir.Magnitude < 0.001 then
		return Vector3.new(originPos.X, originPos.Y + 1.5, originPos.Z)
	end
	dir = dir.Unit

	local allowedDist = maxDist
	if state.Edge_Guard then
		local r = CONFIG.Max_Map_Radius
		local ox, oz = originPos.X, originPos.Z
		local dx, dz = dir.X, dir.Z
		local b = 2 * (ox * dx + oz * dz)
		local c = (ox * ox + oz * oz) - (r * r)
		if c <= 0 then
			local disc = b * b - 4 * c
			if disc >= 0 then
				local tExit = (-b + math.sqrt(disc)) * 0.5
				if tExit >= 0 then
					allowedDist = math.min(allowedDist, math.max(0, tExit - 2))
				end
			end
		else
			return Vector3.new(originPos.X, originPos.Y + 1.5, originPos.Z)
		end
	end

	if allowedDist <= 1 then
		local hereFloor = probeStandingGround(originPos, originPos.Y, worldParams)
		return hereFloor or Vector3.new(originPos.X, originPos.Y + 1.5, originPos.Z)
	end

	local steps = math.clamp(math.floor(allowedDist / 4), 12, 120)
	local stepSize = allowedDist / steps
	local lastGoodPos = probeStandingGround(originPos, originPos.Y, worldParams) or Vector3.new(originPos.X, originPos.Y + 1.5, originPos.Z)

	for i = 1, steps do
		local dist = stepSize * i
		local sampleXZ = originPos + dir * dist

		local wallHit = workspace:Raycast(
			Vector3.new(lastGoodPos.X, lastGoodPos.Y - 1, lastGoodPos.Z),
			dir * (stepSize + 0.5),
			worldParams
		)
		if wallHit and wallHit.Instance and wallHit.Instance:IsA("BasePart") then
			local wallTop = probeStandingGround(wallHit.Position - dir * 1.5, wallHit.Position.Y + 12, worldParams)
			if wallTop and math.abs(wallTop.Y - lastGoodPos.Y) <= 18 then
				lastGoodPos = wallTop
			end
			break
		end

		local floorPos = probeStandingGround(sampleXZ, lastGoodPos.Y, worldParams)
		if floorPos and math.abs(floorPos.Y - lastGoodPos.Y) <= 28 then
			lastGoodPos = floorPos
		else
			local fineSteps = 6
			local fineStep = stepSize / fineSteps
			for j = 1, fineSteps - 1 do
				local subXZ = originPos + dir * (dist - stepSize + fineStep * j)
				local subFloor = probeStandingGround(subXZ, lastGoodPos.Y, worldParams)
				if subFloor and math.abs(subFloor.Y - lastGoodPos.Y) <= 28 then
					lastGoodPos = subFloor
				else
					break
				end
			end
			break
		end
	end

	return lastGoodPos
end

local function clampRadiusOnly(targetPos)
	if not state.Edge_Guard then
		return targetPos
	end
	local flatDelta = Vector3.new(targetPos.X, 0, targetPos.Z)
	if flatDelta.Magnitude > CONFIG.Max_Map_Radius then
		local clampedFlat = flatDelta.Unit * CONFIG.Max_Map_Radius
		return Vector3.new(clampedFlat.X, targetPos.Y, clampedFlat.Z)
	end
	return targetPos
end

local function clampPointToMapEdge(targetPos, originPos, worldParams)
	if not state.Edge_Guard then
		return targetPos
	end

	local params = worldParams or buildWorldParams()
	local flatDelta = Vector3.new(targetPos.X, 0, targetPos.Z)
	if flatDelta.Magnitude > CONFIG.Max_Map_Radius then
		local clampedFlat = flatDelta.Unit * CONFIG.Max_Map_Radius
		targetPos = Vector3.new(clampedFlat.X, targetPos.Y, clampedFlat.Z)
	end

	local downRes = workspace:Raycast(Vector3.new(targetPos.X, math.max(targetPos.Y + 80, 120), targetPos.Z), Vector3.new(0, -400, 0), params)
	if downRes then
		return downRes.Position + Vector3.new(0, CONFIG.Safe_Height_Offset, 0)
	end

	local dirToOrigin = originPos - targetPos
	local flatDir = Vector3.new(dirToOrigin.X, 0, dirToOrigin.Z)
	if flatDir.Magnitude > 0.01 then
		flatDir = flatDir.Unit
		local steps = 16
		local stepDist = math.min(flatDelta.Magnitude, 160) / steps
		for i = 1, steps do
			local testXZ = targetPos + flatDir * (stepDist * i)
			local probe = probeStandingGround(testXZ, targetPos.Y, params)
			if probe then
				return probe
			end
		end
	end

	return Vector3.new(originPos.X, originPos.Y + 1.5, originPos.Z)
end

local function applyDropY(pos, originPos)
	if not pos or not state.Drop_Y then
		return pos
	end
	local baseY = originPos and originPos.Y or pos.Y
	return Vector3.new(pos.X, math.min(pos.Y, baseY), pos.Z)
end

local function settleOnGroundOrSafe(candidatePos, originPos, worldParams)
	local clamped = clampRadiusOnly(candidatePos)
	local floorPos = probeStandingGround(clamped, clamped.Y, worldParams)
	if floorPos then
		return floorPos
	end
	if state.Edge_Guard then
		return clampPointToMapEdge(clamped, originPos, worldParams)
	end
	return Vector3.new(clamped.X, math.clamp(clamped.Y, originPos.Y - 30, originPos.Y + 40), clamped.Z)
end

local function computeTeleportTarget(screenPos)
	local _, hrp = getCharAndHRP()
	if not hrp then return nil end

	local originPos = hrp.Position
	local ray = Camera:ViewportPointToRay(screenPos.X, screenPos.Y)
	local worldParams = buildWorldParams()
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 10000, worldParams)

	if hit and hit.Instance and hit.Instance:IsA("BasePart") then
		local hitPos = hit.Position + Vector3.new(0, CONFIG.Safe_Height_Offset, 0)
		local delta = hitPos - originPos
		if delta.Magnitude <= CONFIG.Max_TP_Range then
			if not state.Climb_Top then
				local normalPush = (hit.Normal.Magnitude > 0.01) and (hit.Normal.Unit * 2.5) or (-ray.Direction * 2.5)
				return applyDropY(clampRadiusOnly(hit.Position + normalPush), originPos)
			end
			return applyDropY(clampPointToMapEdge(hitPos, originPos, worldParams), originPos)
		end
	end

	local farPoint = hit and hit.Position or (ray.Origin + ray.Direction * 10000)
	local dir = farPoint - originPos
	if dir.Magnitude < 0.1 then
		dir = ray.Direction
	else
		dir = dir.Unit
	end

	if state.Air_Mode == "EDGE" then
		local flatDir = Vector3.new(dir.X, 0, dir.Z)
		if flatDir.Magnitude < 0.01 then
			flatDir = Vector3.new(ray.Direction.X, 0, ray.Direction.Z)
		end
		return applyDropY(findStandableEdgePoint(originPos, flatDir, CONFIG.Max_TP_Range, worldParams), originPos)
	elseif state.Air_Mode == "LIMIT" then
		local flatDir = Vector3.new(dir.X, 0, dir.Z)
		if flatDir.Magnitude < 0.01 then
			flatDir = Vector3.new(ray.Direction.X, 0, ray.Direction.Z)
		end
		flatDir = flatDir.Unit
		local limitedXZ = originPos + flatDir * CONFIG.Max_TP_Range
		if state.Climb_Top then
			local topAtLimit = probeHighestTopAtXZ(limitedXZ.X, limitedXZ.Z, originPos.Y, worldParams)
			if topAtLimit then
				return applyDropY(clampPointToMapEdge(topAtLimit, originPos, worldParams), originPos)
			end
		end
		local settled = settleOnGroundOrSafe(Vector3.new(limitedXZ.X, originPos.Y, limitedXZ.Z), originPos, worldParams)
		return applyDropY(settled, originPos)
	else
		if state.Climb_Top then
			local screenRayDist = math.min(CONFIG.Max_TP_Range, 1200)
			local screenSampleCount = 28
			for i = 1, screenSampleCount do
				local ptOnTapRay = ray.Origin + ray.Direction * (screenRayDist * (i / screenSampleCount))
				if (ptOnTapRay - originPos).Magnitude <= CONFIG.Max_TP_Range then
					local topAtTap = probeHighestTopAtXZ(ptOnTapRay.X, ptOnTapRay.Z, ptOnTapRay.Y, worldParams)
					if topAtTap and topAtTap.Y > originPos.Y + 2 and (topAtTap - originPos).Magnitude <= CONFIG.Max_TP_Range then
						return applyDropY(clampPointToMapEdge(topAtTap, originPos, worldParams), originPos)
					end
				end
			end
		end

		local aimPoint = ray.Origin + ray.Direction * math.min(CONFIG.Max_TP_Range, 600)
		local aimDir = aimPoint - originPos
		local aimDist = math.min(aimDir.Magnitude, CONFIG.Max_TP_Range)
		if aimDist < 0.1 then
			aimDir = ray.Direction
			aimDist = CONFIG.Max_TP_Range
		else
			aimDir = aimDir.Unit
		end

		local pathHit = workspace:Raycast(originPos, aimDir * aimDist, worldParams)
		if pathHit and pathHit.Instance then
			if state.Climb_Top then
				local topAtHit = probeHighestTopAtXZ(pathHit.Position.X, pathHit.Position.Z, pathHit.Position.Y, worldParams)
				if topAtHit and (topAtHit - originPos).Magnitude <= CONFIG.Max_TP_Range then
					return applyDropY(clampPointToMapEdge(topAtHit, originPos, worldParams), originPos)
				end
			end
			local normalPush = (pathHit.Normal.Magnitude > 0.01) and (pathHit.Normal.Unit * 2.5) or (-aimDir * 2.5)
			return applyDropY(clampRadiusOnly(pathHit.Position + normalPush), originPos)
		end

		local targetAlongAim = originPos + aimDir * aimDist
		local settled = settleOnGroundOrSafe(targetAlongAim, originPos, worldParams)
		return applyDropY(settled, originPos)
	end
end

local lastPointLabelUpdater = nil

local function formatLastPointText()
	if not lastDest then
		return "Chưa có điểm"
	end
	return string.format("%.0f, %.0f, %.0f", lastDest.X, lastDest.Y, lastDest.Z)
end

local function syncLastPointUI()
	if lastPointLabelUpdater then
		lastPointLabelUpdater(formatLastPointText())
	end
end

local function canTeleportNow()
	if isChargingTP or isWarpingSmooth then return false end
	if not state.Cooldown_Enabled or CONFIG.TP_Cooldown <= 0 then
		return true
	end
	return (os.clock() - lastTPClock) >= CONFIG.TP_Cooldown
end

local function canRelayNow(doorRef)
	if isChargingTP or isWarpingSmooth then return false end
	if doorRef and doorRef.isOpen and not doorRef.isOpen() then
		return false
	end
	if not state.Cooldown_Enabled or CONFIG.TP_Cooldown <= 0 then
		return (os.clock() - lastRelayClock) >= 0.45
	end
	return (os.clock() - lastTPClock) >= CONFIG.TP_Cooldown and (os.clock() - lastRelayClock) >= 0.45
end

local function warpBetweenPortals(targetPos, lookDir, pal, doorRef, anchorPos)
	if not canRelayNow(doorRef) then return end
	local _, hrp, hum = getCharAndHRP()
	if not hrp or not targetPos then return end

	local dir = Vector3.new(lookDir.X, 0, lookDir.Z)
	if dir.Magnitude < 0.01 then dir = Vector3.new(0, 0, -1) else dir = dir.Unit end
	local safeLand = targetPos + Vector3.new(0, 1.5, 0)

	local oldPos = hrp.Position
	lastTPClock = os.clock()
	lastRelayClock = os.clock()
	lastDest = safeLand

	requestOthersTP(anchorPos or oldPos, safeLand, dir)

	local startCF = hrp.CFrame
	local endCF = CFrame.lookAt(safeLand, safeLand + dir)
	playTPSound(hrp)

	task.spawn(function()
		smoothGlideHRP(hrp, startCF, endCF, 0.075)
		local _, curHum = getCharAndHRP()
		runTPAction(curHum or hum, safeLand)
		syncLastPointUI()
		saveData()

		if state.Effect_Enabled and activeLinkPair and activeLinkPair.folder and activeLinkPair.folder.Parent then
			spawnBoltBetween(activeLinkPair.folder, oldPos, safeLand, pal.bolt, pal.core, 0.24, 0.95)
			burstLightningOutward(activeLinkPair.folder, safeLand, math.max(3, math.floor(getDensityCount() * 0.6)), CONFIG.Portal_Size * 0.5, pal.bolt, pal.core)
			spawnAuraBurst(activeLinkPair.folder, safeLand, pal, 0.5, 1.0)
			expandNearbyLightning(activeLinkPair.folder, oldPos, safeLand, pal)
		end
	end)
end

local function executeMoveAndEffects(dest, preFXFolder, preDoorA, shouldAutoMove)
	local _, hrp, hum = getCharAndHRP()
	if not hrp or not dest then return end

	local oldPos = hrp.Position
	local currentLook = hrp.CFrame.LookVector
	local flatLook = Vector3.new(currentLook.X, 0, currentLook.Z)
	if flatLook.Magnitude < 0.01 then
		flatLook = Vector3.new(0, 0, -1)
	else
		flatLook = flatLook.Unit
	end

	local pal = getPalette()
	local fxFolder = preFXFolder or createFXFolder(CONFIG.Portal_Duration + 0.8)
	activeLinkPair = { folder = fxFolder }

	local doorA = preDoorA
	local doorB = nil
	local cfB = CFrame.new(dest)

	if state.Effect_Enabled then
		if state.Effect_Style == "PORTAL" then
			local spawnedA, spawnedB, actualCFB = createGatePair(
				fxFolder,
				oldPos,
				dest,
				flatLook,
				CONFIG.Portal_Duration,
				pal,
				nil,
				function()
					warpBetweenPortals(dest, flatLook, pal, doorA, oldPos)
				end,
				function()
					warpBetweenPortals(oldPos, -flatLook, pal, doorB, dest)
				end
			)
			if not doorA then doorA = spawnedA end
			doorB = spawnedB
			cfB = actualCFB
			if doorA then
				doorA.pulseGlow()
				doorA.emitFromInside(getDensityCount())
			end
			if doorB then
				doorB.pulseGlow()
				doorB.emitFromInside(getDensityCount())
			end
			broadcastFXToOthers(oldPos, dest, flatLook)
		else
			burstLightningOutward(fxFolder, oldPos, getDensityCount(), CONFIG.Sphere_Size * 0.6, pal.bolt, pal.core)
			burstLightningOutward(fxFolder, dest, getDensityCount(), CONFIG.Sphere_Size * 0.7, pal.bolt, pal.core)
			spawnBoltBetween(fxFolder, oldPos, dest, pal.bolt, pal.core, 0.25, 1.0)
			broadcastFXToOthers(oldPos, dest, flatLook)
		end
		spawnAuraBurst(fxFolder, dest, pal, 0.55, 1.05)
		expandNearbyLightning(fxFolder, oldPos, dest, pal)
	end

	if shouldAutoMove then
		requestOthersTP(oldPos, dest, flatLook)
		playTPSound(hrp)
		local startCF = hrp.CFrame
		local endCF = CFrame.lookAt(dest, dest + flatLook)
		if state.Effect_Enabled and state.Effect_Style == "PORTAL" and state.GateB_Type == "HORIZONTAL" then
			local dropStartCF = CFrame.lookAt(cfB.Position + Vector3.new(0, 1.2, 0), cfB.Position + Vector3.new(0, 1.2, 0) + flatLook)
			hrp.CFrame = dropStartCF
			smoothGlideHRP(hrp, dropStartCF, endCF, 0.095)
		else
			smoothGlideHRP(hrp, startCF, endCF, 0.065)
		end
		runTPAction(hum, dest)
	end
end

local function startTeleportSequence(dest)
	if not dest then return end
	if not canTeleportNow() then return end
	local _, hrp = getCharAndHRP()
	if not hrp then return end

	activeChargeToken += 1
	local myToken = activeChargeToken
	local delaySec = state.Pre_Delay_Enabled and CONFIG.Pre_TP_Delay or 0
	local pal = getPalette()
	local autoMove = state.Auto_TP_On_Tap or (not state.Effect_Enabled) or (state.Effect_Style ~= "PORTAL")

	if delaySec > 0 then
		isChargingTP = true
		task.spawn(function()
			local fxFolder = createFXFolder(delaySec + CONFIG.Portal_Duration + 1.0)
			local _, curHRP = getCharAndHRP()
			local underDoor = nil
			if curHRP and state.Effect_Enabled then
				local look = curHRP.CFrame.LookVector
				local flatLook = Vector3.new(look.X, 0, look.Z)
				if flatLook.Magnitude < 0.01 then flatLook = Vector3.new(0, 0, -1) else flatLook = flatLook.Unit end
				if state.Effect_Style == "PORTAL" then
					local offA = Vector3.new(CONFIG.GateA_X, CONFIG.GateA_Y, CONFIG.GateA_Z)
					local cfA = buildSingleGateCFrame(curHRP.Position + offA, state.GateA_Type, flatLook, false)
					underDoor = createConfigurableGate(fxFolder, cfA, math.clamp(CONFIG.Portal_Size * 0.85, 2.8, 28), delaySec + CONFIG.Portal_Duration, pal, nil, function()
						warpBetweenPortals(dest, flatLook, pal, underDoor, curHRP.Position)
					end)
					underDoor.emitFromInside(math.max(2, math.floor(getDensityCount() * 0.55)))
				end
				runPreChargeSphere(fxFolder, curHRP, delaySec, CONFIG.Sphere_Size, pal)
			else
				task.wait(delaySec)
			end

			if myToken ~= activeChargeToken then return end
			isChargingTP = false
			lastTPClock = os.clock()
			lastDest = dest
			executeMoveAndEffects(dest, fxFolder, underDoor, autoMove)
			syncLastPointUI()
			saveData()
		end)
	else
		lastTPClock = os.clock()
		lastDest = dest
		executeMoveAndEffects(dest, nil, nil, autoMove)
		syncLastPointUI()
		saveData()
	end
end

local function teleportToScreenPos(screenPos)
	if not state.Enabled then return end
	local _, hrp = getCharAndHRP()
	if not hrp then return end

	local dest = computeTeleportTarget(screenPos)
	if not dest then return end
	startTeleportSequence(dest)
end

local function teleportToLastPoint()
	if not lastDest then return end
	local _, hrp = getCharAndHRP()
	if not hrp then return end
	local safeDest = state.Climb_Top and clampPointToMapEdge(lastDest, hrp.Position, buildWorldParams()) or clampRadiusOnly(lastDest)
	startTeleportSequence(applyDropY(safeDest, hrp.Position))
end
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MagicTPTestUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local iconBtn = Instance.new("TextButton")
iconBtn.Name = "TPIcon"
iconBtn.Size = UDim2.new(0, 54, 0, 36)
iconBtn.Position = UDim2.new(0.12, 0, 0.45, 0)
iconBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
iconBtn.Text = "TP"
iconBtn.TextColor3 = Color3.fromRGB(130, 215, 255)
iconBtn.Font = Enum.Font.GothamBlack
iconBtn.TextSize = 13
iconBtn.Active = true
iconBtn.Draggable = true
iconBtn.Parent = screenGui
Instance.new("UICorner", iconBtn).CornerRadius = UDim.new(0, 3)
local iconStroke = Instance.new("UIStroke", iconBtn)
iconStroke.Thickness = 1.5
iconStroke.Color = Color3.fromRGB(70, 130, 180)

local mainFrame = Instance.new("Frame")
mainFrame.Name = "TPMenu"
mainFrame.Size = UDim2.new(0, 316, 0, 276)
mainFrame.Position = UDim2.new(0.22, 0, 0.16, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 3)
local mainStroke = Instance.new("UIStroke", mainFrame)
mainStroke.Thickness = 1.5
mainStroke.Color = Color3.fromRGB(55, 65, 80)

task.defer(function()
	local vp = Camera.ViewportSize
	if uiPos.IconX and uiPos.IconY then
		local iw = iconBtn.AbsoluteSize.X > 0 and iconBtn.AbsoluteSize.X or 54
		local ih = iconBtn.AbsoluteSize.Y > 0 and iconBtn.AbsoluteSize.Y or 36
		iconBtn.Position = UDim2.fromOffset(
			math.clamp(uiPos.IconX, 0, math.max(0, vp.X - iw)),
			math.clamp(uiPos.IconY, 0, math.max(0, vp.Y - ih))
		)
	end
	if uiPos.MenuX and uiPos.MenuY then
		local mw = mainFrame.AbsoluteSize.X > 0 and mainFrame.AbsoluteSize.X or 316
		local mh = mainFrame.AbsoluteSize.Y > 0 and mainFrame.AbsoluteSize.Y or 276
		mainFrame.Position = UDim2.fromOffset(
			math.clamp(uiPos.MenuX, 0, math.max(0, vp.X - mw)),
			math.clamp(uiPos.MenuY, 0, math.max(0, vp.Y - mh))
		)
	end
end)

local posTimer = nil
local function scheduleSavePos()
	if iconBtn.AbsoluteSize.X > 0 then
		uiPos.IconX = math.floor(iconBtn.AbsolutePosition.X + 0.5)
		uiPos.IconY = math.floor(iconBtn.AbsolutePosition.Y + 0.5)
	end
	if mainFrame.AbsoluteSize.X > 0 then
		uiPos.MenuX = math.floor(mainFrame.AbsolutePosition.X + 0.5)
		uiPos.MenuY = math.floor(mainFrame.AbsolutePosition.Y + 0.5)
	end
	if posTimer then
		task.cancel(posTimer)
	end
	posTimer = task.delay(0.15, function()
		posTimer = nil
		saveData()
	end)
end

iconBtn:GetPropertyChangedSignal("AbsolutePosition"):Connect(scheduleSavePos)
mainFrame:GetPropertyChangedSignal("AbsolutePosition"):Connect(scheduleSavePos)

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 28)
topBar.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 2)

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -34, 1, 0)
titleLbl.Position = UDim2.new(0, 10, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "PHÉP TP TEST"
titleLbl.TextColor3 = Color3.fromRGB(235, 235, 245)
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 12
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = topBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 22, 0, 20)
closeBtn.Position = UDim2.new(1, -26, 0.5, -10)
closeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
closeBtn.Text = "-"
closeBtn.TextColor3 = Color3.fromRGB(220, 220, 230)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.Parent = topBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 2)

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -12, 0, 24)
tabBar.Position = UDim2.new(0, 6, 0, 32)
tabBar.BackgroundColor3 = Color3.fromRGB(26, 26, 32)
tabBar.BorderSizePixel = 0
tabBar.Parent = mainFrame
Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 2)

local tabMainBtn = Instance.new("TextButton")
tabMainBtn.Size = UDim2.new(0.5, -2, 1, -4)
tabMainBtn.Position = UDim2.new(0, 2, 0, 2)
tabMainBtn.Font = Enum.Font.GothamBold
tabMainBtn.TextSize = 11
tabMainBtn.Text = "Cài đặt TP"
tabMainBtn.Parent = tabBar
Instance.new("UICorner", tabMainBtn).CornerRadius = UDim.new(0, 2)

local tabFxBtn = Instance.new("TextButton")
tabFxBtn.Size = UDim2.new(0.5, -2, 1, -4)
tabFxBtn.Position = UDim2.new(0.5, 0, 0, 2)
tabFxBtn.Font = Enum.Font.GothamBold
tabFxBtn.TextSize = 11
tabFxBtn.Text = "Hiệu ứng"
tabFxBtn.Parent = tabBar
Instance.new("UICorner", tabFxBtn).CornerRadius = UDim.new(0, 2)

local function makePage()
	local pg = Instance.new("ScrollingFrame")
	pg.Size = UDim2.new(1, -12, 1, -62)
	pg.Position = UDim2.new(0, 6, 0, 58)
	pg.BackgroundTransparency = 1
	pg.ScrollBarThickness = 3
	pg.CanvasSize = UDim2.new(0, 0, 0, 0)
	pg.AutomaticCanvasSize = Enum.AutomaticSize.Y
	pg.Parent = mainFrame

	local lyt = Instance.new("UIListLayout")
	lyt.Padding = UDim.new(0, 5)
	lyt.SortOrder = Enum.SortOrder.LayoutOrder
	lyt.Parent = pg
	return pg
end

local mainPage = makePage()
local fxPage = makePage()
fxPage.Visible = false

local function setTab(isFx)
	mainPage.Visible = not isFx
	fxPage.Visible = isFx
	if isFx then
		tabFxBtn.BackgroundColor3 = Color3.fromRGB(45, 72, 105)
		tabFxBtn.TextColor3 = Color3.fromRGB(165, 230, 255)
		tabMainBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
		tabMainBtn.TextColor3 = Color3.fromRGB(185, 185, 200)
	else
		tabMainBtn.BackgroundColor3 = Color3.fromRGB(45, 72, 105)
		tabMainBtn.TextColor3 = Color3.fromRGB(165, 230, 255)
		tabFxBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
		tabFxBtn.TextColor3 = Color3.fromRGB(185, 185, 200)
	end
end
setTab(false)

tabMainBtn.MouseButton1Click:Connect(function() setTab(false) end)
tabFxBtn.MouseButton1Click:Connect(function() setTab(true) end)

local function makeToggle(parent, text, order, initVal, onToggle)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -4, 0, 32)
	row.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 2)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -74, 1, 0)
	lbl.Position = UDim2.new(0, 10, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = Color3.fromRGB(230, 230, 240)
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 56, 0, 22)
	btn.Position = UDim2.new(1, -64, 0.5, -11)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 2)

	local active = initVal
	local function paint()
		if active then
			btn.Text = "Bật"
			btn.BackgroundColor3 = Color3.fromRGB(24, 62, 40)
			btn.TextColor3 = Color3.fromRGB(90, 255, 140)
		else
			btn.Text = "Tắt"
			btn.BackgroundColor3 = Color3.fromRGB(60, 28, 32)
			btn.TextColor3 = Color3.fromRGB(255, 100, 100)
		end
	end
	paint()

	btn.MouseButton1Click:Connect(function()
		active = not active
		paint()
		onToggle(active)
		saveData()
	end)
end

local function makeNumBox(parent, text, order, minVal, maxVal, initVal, allowDecimal, onChanged)
	local isEditing = false
	local function roundVal(v)
		if allowDecimal then
			return math.clamp(math.floor(v * 100 + 0.5) / 100, minVal, maxVal)
		end
		return math.clamp(math.floor(v + 0.5), minVal, maxVal)
	end
	local cur = roundVal(initVal)

	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -4, 0, 32)
	row.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 2)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.56, -6, 1, 0)
	lbl.Position = UDim2.new(0, 10, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = Color3.fromRGB(230, 230, 240)
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0, 76, 0, 22)
	box.Position = UDim2.new(1, -84, 0.5, -11)
	box.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
	box.Text = tostring(cur)
	box.TextColor3 = Color3.fromRGB(130, 220, 255)
	box.Font = Enum.Font.GothamBold
	box.TextSize = 11
	box.ClearTextOnFocus = true
	box.Parent = row
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 2)
	local s = Instance.new("UIStroke", box)
	s.Thickness = 1
	s.Color = Color3.fromRGB(60, 95, 130)

	local function commit(v, forceText)
		local n = roundVal(v)
		cur = n
		if forceText and not isEditing then
			box.Text = tostring(n)
		end
		onChanged(n)
		saveData()
	end

	box.Focused:Connect(function()
		isEditing = true
	end)

	box:GetPropertyChangedSignal("Text"):Connect(function()
		if not isEditing then return end
		local cleaned = allowDecimal and box.Text:gsub("[^%d%.%-]", "") or box.Text:gsub("[^%d%-]", "")
		if cleaned ~= box.Text then
			box.Text = cleaned
			return
		end
		local num = tonumber(cleaned)
		if num then
			commit(num, false)
		end
	end)

	box.FocusLost:Connect(function()
		isEditing = false
		local num = tonumber(box.Text)
		if not num then
			box.Text = tostring(cur)
		else
			commit(num, true)
		end
	end)
end

local function makeXYZRow(parent, labelText, order, keyX, keyY, keyZ)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -4, 0, 32)
	row.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 2)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.36, -4, 1, 0)
	lbl.Position = UDim2.new(0, 8, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(230, 230, 240)
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 10
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	local axes = {
		{ k = keyX, xOff = -168, col = Color3.fromRGB(255, 130, 130) },
		{ k = keyY, xOff = -112, col = Color3.fromRGB(130, 255, 150) },
		{ k = keyZ, xOff = -56, col = Color3.fromRGB(130, 215, 255) }
	}

	for _, ax in ipairs(axes) do
		local b = Instance.new("TextBox")
		b.Size = UDim2.new(0, 50, 0, 22)
		b.Position = UDim2.new(1, ax.xOff, 0.5, -11)
		b.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
		b.Text = tostring(round1(CONFIG[ax.k]))
		b.TextColor3 = ax.col
		b.Font = Enum.Font.GothamBold
		b.TextSize = 10
		b.ClearTextOnFocus = true
		b.Parent = row
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 2)

		b.FocusLost:Connect(function()
			local n = tonumber(b.Text)
			if n then
				CONFIG[ax.k] = math.clamp(round1(n), -80, 80)
				saveData()
			end
			b.Text = tostring(round1(CONFIG[ax.k]))
		end)
	end
end

local function makeSpectrumPicker(parent, order)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -4, 0, 56)
	row.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 2)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.62, 0, 0, 16)
	lbl.Position = UDim2.new(0, 10, 0, 4)
	lbl.BackgroundTransparency = 1
	lbl.Text = "Quang phổ màu"
	lbl.TextColor3 = Color3.fromRGB(230, 230, 240)
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	local swatch = Instance.new("Frame")
	swatch.Size = UDim2.new(0, 28, 0, 14)
	swatch.Position = UDim2.new(1, -38, 0, 5)
	swatch.BorderSizePixel = 0
	swatch.Parent = row
	Instance.new("UICorner", swatch).CornerRadius = UDim.new(0, 2)
	local swStroke = Instance.new("UIStroke", swatch)
	swStroke.Thickness = 1
	swStroke.Color = Color3.fromRGB(220, 230, 240)

	local bar = Instance.new("TextButton")
	bar.Size = UDim2.new(1, -20, 0, 14)
	bar.Position = UDim2.new(0, 10, 0, 22)
	bar.Text = ""
	bar.AutoButtonColor = false
	bar.BorderSizePixel = 0
	bar.Parent = row
	Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 2)

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromHSV(0.00, 0.85, 1)),
		ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.17, 0.85, 1)),
		ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33, 0.85, 1)),
		ColorSequenceKeypoint.new(0.50, Color3.fromHSV(0.50, 0.85, 1)),
		ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.67, 0.85, 1)),
		ColorSequenceKeypoint.new(0.83, Color3.fromHSV(0.83, 0.85, 1)),
		ColorSequenceKeypoint.new(1.00, Color3.fromHSV(1.00, 0.85, 1))
	})
	grad.Parent = bar

	local huePin = Instance.new("Frame")
	huePin.Size = UDim2.new(0, 5, 1, 2)
	huePin.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	huePin.BorderSizePixel = 0
	huePin.Parent = bar

	local valBar = Instance.new("TextButton")
	valBar.Size = UDim2.new(1, -20, 0, 10)
	valBar.Position = UDim2.new(0, 10, 0, 40)
	valBar.Text = ""
	valBar.AutoButtonColor = false
	valBar.BorderSizePixel = 0
	valBar.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
	valBar.Parent = row
	Instance.new("UICorner", valBar).CornerRadius = UDim.new(0, 2)

	local valGrad = Instance.new("UIGradient")
	valGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.0, Color3.fromRGB(25, 25, 30)),
		ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 255, 255))
	})
	valGrad.Parent = valBar

	local valPin = Instance.new("Frame")
	valPin.Size = UDim2.new(0, 5, 1, 2)
	valPin.BackgroundColor3 = Color3.fromRGB(130, 220, 255)
	valPin.BorderSizePixel = 0
	valPin.Parent = valBar

	local function refreshPins()
		local p = getPalette()
		swatch.BackgroundColor3 = p.outer
		local bw = math.max(1, bar.AbsoluteSize.X)
		huePin.Position = UDim2.fromOffset(math.clamp(CONFIG.Color_Hue * bw - 2.5, 0, math.max(0, bw - 5)), -1)

		local vw = math.max(1, valBar.AbsoluteSize.X)
		local vNorm = math.clamp((CONFIG.Color_Value - 0.2) / 0.8, 0, 1)
		valPin.Position = UDim2.fromOffset(math.clamp(vNorm * vw - 2.5, 0, math.max(0, vw - 5)), -1)
	end

	task.defer(refreshPins)
	bar:GetPropertyChangedSignal("AbsoluteSize"):Connect(refreshPins)
	valBar:GetPropertyChangedSignal("AbsoluteSize"):Connect(refreshPins)

	local draggingHue = false
	local draggingVal = false

	local function updateHueAt(x)
		local w = math.max(1, bar.AbsoluteSize.X)
		local rel = math.clamp((x - bar.AbsolutePosition.X) / w, 0, 1)
		CONFIG.Color_Hue = rel
		refreshPins()
	end

	local function updateValAt(x)
		local w = math.max(1, valBar.AbsoluteSize.X)
		local rel = math.clamp((x - valBar.AbsolutePosition.X) / w, 0, 1)
		CONFIG.Color_Value = math.clamp(0.2 + rel * 0.8, 0.2, 1)
		refreshPins()
	end

	bar.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			draggingHue = true
			updateHueAt(inp.Position.X)
		end
	end)

	valBar.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			draggingVal = true
			updateValAt(inp.Position.X)
		end
	end)

	UserInputService.InputChanged:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
			if draggingHue then
				updateHueAt(inp.Position.X)
			elseif draggingVal then
				updateValAt(inp.Position.X)
			end
		end
	end)

	UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			if draggingHue or draggingVal then
				draggingHue = false
				draggingVal = false
				saveData()
			end
		end
	end)
end

makeToggle(mainPage, "Nhấn 2 lần để TP", 1, state.Enabled, function(val)
	state.Enabled = val
end)

local autoTapRow = Instance.new("Frame")
autoTapRow.Size = UDim2.new(1, -4, 0, 32)
autoTapRow.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
autoTapRow.BorderSizePixel = 0
autoTapRow.LayoutOrder = 1.5
autoTapRow.Parent = mainPage
Instance.new("UICorner", autoTapRow).CornerRadius = UDim.new(0, 2)

local autoTapLbl = Instance.new("TextLabel")
autoTapLbl.Size = UDim2.new(0.42, -6, 1, 0)
autoTapLbl.Position = UDim2.new(0, 10, 0, 0)
autoTapLbl.BackgroundTransparency = 1
autoTapLbl.Text = "Khi nhấn điểm"
autoTapLbl.TextColor3 = Color3.fromRGB(230, 230, 240)
autoTapLbl.Font = Enum.Font.GothamSemibold
autoTapLbl.TextSize = 11
autoTapLbl.TextXAlignment = Enum.TextXAlignment.Left
autoTapLbl.Parent = autoTapRow

local autoTapBtn = Instance.new("TextButton")
autoTapBtn.Size = UDim2.new(0, 142, 0, 22)
autoTapBtn.Position = UDim2.new(1, -150, 0.5, -11)
autoTapBtn.BackgroundColor3 = Color3.fromRGB(38, 56, 76)
autoTapBtn.TextColor3 = Color3.fromRGB(150, 225, 255)
autoTapBtn.Font = Enum.Font.GothamBold
autoTapBtn.TextSize = 10
autoTapBtn.Parent = autoTapRow
Instance.new("UICorner", autoTapBtn).CornerRadius = UDim.new(0, 2)

local function paintAutoTap()
	autoTapBtn.Text = state.Auto_TP_On_Tap and "Tự động TP tới" or "Chỉ chạm cổng mới TP"
end
paintAutoTap()

autoTapBtn.MouseButton1Click:Connect(function()
	state.Auto_TP_On_Tap = not state.Auto_TP_On_Tap
	paintAutoTap()
	saveData()
end)

local airRow = Instance.new("Frame")
airRow.Size = UDim2.new(1, -4, 0, 32)
airRow.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
airRow.BorderSizePixel = 0
airRow.LayoutOrder = 2
airRow.Parent = mainPage
Instance.new("UICorner", airRow).CornerRadius = UDim.new(0, 2)

local airLbl = Instance.new("TextLabel")
airLbl.Size = UDim2.new(0.38, -6, 1, 0)
airLbl.Position = UDim2.new(0, 10, 0, 0)
airLbl.BackgroundTransparency = 1
airLbl.Text = "Khoảng không"
airLbl.TextColor3 = Color3.fromRGB(230, 230, 240)
airLbl.Font = Enum.Font.GothamSemibold
airLbl.TextSize = 11
airLbl.TextXAlignment = Enum.TextXAlignment.Left
airLbl.Parent = airRow

local airBtn = Instance.new("TextButton")
airBtn.Size = UDim2.new(0, 152, 0, 22)
airBtn.Position = UDim2.new(1, -160, 0.5, -11)
airBtn.BackgroundColor3 = Color3.fromRGB(38, 52, 74)
airBtn.TextColor3 = Color3.fromRGB(145, 220, 255)
airBtn.Font = Enum.Font.GothamBold
airBtn.TextSize = 10
airBtn.Parent = airRow
Instance.new("UICorner", airBtn).CornerRadius = UDim.new(0, 2)

local function paintAirBtn()
	airBtn.Text = AIR_LABELS[state.Air_Mode] or "Giới hạn khoảng cách"
end
paintAirBtn()

airBtn.MouseButton1Click:Connect(function()
	local idx = 1
	for i, m in ipairs(AIR_MODES) do
		if m == state.Air_Mode then
			idx = i
			break
		end
	end
	idx = (idx % #AIR_MODES) + 1
	state.Air_Mode = AIR_MODES[idx]
	paintAirBtn()
	saveData()
end)

makeToggle(mainPage, "Lên đỉnh", 3, state.Climb_Top, function(val) state.Climb_Top = val end)
makeToggle(mainPage, "Ép hạ Y", 4, state.Drop_Y, function(val) state.Drop_Y = val end)
makeToggle(mainPage, "Delay trước TP", 5, state.Pre_Delay_Enabled, function(val) state.Pre_Delay_Enabled = val end)
makeNumBox(mainPage, "Giây delay TP", 6, 0, 30, CONFIG.Pre_TP_Delay, true, function(val) CONFIG.Pre_TP_Delay = val end)
makeToggle(mainPage, "Delay chờ hồi", 7, state.Cooldown_Enabled, function(val) state.Cooldown_Enabled = val end)
makeNumBox(mainPage, "Giây chờ hồi", 8, 0, 30, CONFIG.TP_Cooldown, true, function(val) CONFIG.TP_Cooldown = val end)
makeNumBox(mainPage, "Tầm TP tối đa", 9, 10, 50000, CONFIG.Max_TP_Range, false, function(val) CONFIG.Max_TP_Range = val end)
makeToggle(mainPage, "Rìa map", 10, state.Edge_Guard, function(val) state.Edge_Guard = val end)
makeNumBox(mainPage, "Bán kính rìa map", 11, 50, 100000, CONFIG.Max_Map_Radius, false, function(val) CONFIG.Max_Map_Radius = val end)

local lastPtRow = Instance.new("Frame")
lastPtRow.Size = UDim2.new(1, -4, 0, 42)
lastPtRow.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
lastPtRow.BorderSizePixel = 0
lastPtRow.LayoutOrder = 12
lastPtRow.Parent = mainPage
Instance.new("UICorner", lastPtRow).CornerRadius = UDim.new(0, 2)

local lastPtTitle = Instance.new("TextLabel")
lastPtTitle.Size = UDim2.new(1, -86, 0, 15)
lastPtTitle.Position = UDim2.new(0, 10, 0, 4)
lastPtTitle.BackgroundTransparency = 1
lastPtTitle.Text = "Điểm TP cuối cùng"
lastPtTitle.TextColor3 = Color3.fromRGB(230, 230, 240)
lastPtTitle.Font = Enum.Font.GothamSemibold
lastPtTitle.TextSize = 11
lastPtTitle.TextXAlignment = Enum.TextXAlignment.Left
lastPtTitle.Parent = lastPtRow

local lastPtCoord = Instance.new("TextLabel")
lastPtCoord.Size = UDim2.new(1, -86, 0, 15)
lastPtCoord.Position = UDim2.new(0, 10, 0, 21)
lastPtCoord.BackgroundTransparency = 1
lastPtCoord.Text = formatLastPointText()
lastPtCoord.TextColor3 = Color3.fromRGB(130, 220, 255)
lastPtCoord.Font = Enum.Font.GothamBold
lastPtCoord.TextSize = 10
lastPtCoord.TextXAlignment = Enum.TextXAlignment.Left
lastPtCoord.Parent = lastPtRow

lastPointLabelUpdater = function(txt)
	lastPtCoord.Text = txt
end

local goLastBtn = Instance.new("TextButton")
goLastBtn.Size = UDim2.new(0, 66, 0, 24)
goLastBtn.Position = UDim2.new(1, -74, 0.5, -12)
goLastBtn.BackgroundColor3 = Color3.fromRGB(38, 62, 88)
goLastBtn.Text = "TP tới"
goLastBtn.TextColor3 = Color3.fromRGB(150, 230, 255)
goLastBtn.Font = Enum.Font.GothamBold
goLastBtn.TextSize = 11
goLastBtn.Parent = lastPtRow
Instance.new("UICorner", goLastBtn).CornerRadius = UDim.new(0, 2)
goLastBtn.MouseButton1Click:Connect(function() teleportToLastPoint() end)

makeToggle(fxPage, "Hiệu ứng", 1, state.Effect_Enabled, function(val) state.Effect_Enabled = val end)

local styleRow = Instance.new("Frame")
styleRow.Size = UDim2.new(1, -4, 0, 32)
styleRow.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
styleRow.BorderSizePixel = 0
styleRow.LayoutOrder = 2
styleRow.Parent = fxPage
Instance.new("UICorner", styleRow).CornerRadius = UDim.new(0, 2)

local styleLbl = Instance.new("TextLabel")
styleLbl.Size = UDim2.new(0.42, -6, 1, 0)
styleLbl.Position = UDim2.new(0, 10, 0, 0)
styleLbl.BackgroundTransparency = 1
styleLbl.Text = "Kiểu hiệu ứng"
styleLbl.TextColor3 = Color3.fromRGB(230, 230, 240)
styleLbl.Font = Enum.Font.GothamSemibold
styleLbl.TextSize = 11
styleLbl.TextXAlignment = Enum.TextXAlignment.Left
styleLbl.Parent = styleRow

local styleBtn = Instance.new("TextButton")
styleBtn.Size = UDim2.new(0, 136, 0, 22)
styleBtn.Position = UDim2.new(1, -144, 0.5, -11)
styleBtn.BackgroundColor3 = Color3.fromRGB(58, 38, 78)
styleBtn.TextColor3 = Color3.fromRGB(225, 175, 255)
styleBtn.Font = Enum.Font.GothamBold
styleBtn.TextSize = 10
styleBtn.Parent = styleRow
Instance.new("UICorner", styleBtn).CornerRadius = UDim.new(0, 2)

local function paintStyleBtn()
	styleBtn.Text = EFFECT_LABELS[state.Effect_Style] or "Cổng A - B"
end
paintStyleBtn()

styleBtn.MouseButton1Click:Connect(function()
	local idx = 1
	for i, m in ipairs(EFFECT_STYLES) do
		if m == state.Effect_Style then idx = i break end
	end
	state.Effect_Style = EFFECT_STYLES[(idx % #EFFECT_STYLES) + 1]
	paintStyleBtn()
	saveData()
end)

local gateABRow = Instance.new("Frame")
gateABRow.Size = UDim2.new(1, -4, 0, 32)
gateABRow.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
gateABRow.BorderSizePixel = 0
gateABRow.LayoutOrder = 2.5
gateABRow.Parent = fxPage
Instance.new("UICorner", gateABRow).CornerRadius = UDim.new(0, 2)

local function makeGateTypeBtn(xOff, prefix, keyName)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.48, -6, 0, 22)
	b.Position = UDim2.new(xOff, 4, 0.5, -11)
	b.BackgroundColor3 = Color3.fromRGB(38, 56, 78)
	b.TextColor3 = Color3.fromRGB(155, 225, 255)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.Parent = gateABRow
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 2)
	local function refresh()
		b.Text = prefix .. ": " .. GATE_TYPE_LABELS[state[keyName]]
	end
	refresh()
	b.MouseButton1Click:Connect(function()
		state[keyName] = (state[keyName] == "HORIZONTAL") and "VERTICAL" or "HORIZONTAL"
		refresh()
		saveData()
	end)
end
makeGateTypeBtn(0, "Cổng A", "GateA_Type")
makeGateTypeBtn(0.5, "Cổng B", "GateB_Type")

local compRow = Instance.new("Frame")
compRow.Size = UDim2.new(1, -4, 0, 32)
compRow.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
compRow.BorderSizePixel = 0
compRow.LayoutOrder = 3
compRow.Parent = fxPage
Instance.new("UICorner", compRow).CornerRadius = UDim.new(0, 2)

local compLbl = Instance.new("TextLabel")
compLbl.Size = UDim2.new(0.42, -6, 1, 0)
compLbl.Position = UDim2.new(0, 10, 0, 0)
compLbl.BackgroundTransparency = 1
compLbl.Text = "Độ cầu kỳ"
compLbl.TextColor3 = Color3.fromRGB(230, 230, 240)
compLbl.Font = Enum.Font.GothamSemibold
compLbl.TextSize = 11
compLbl.TextXAlignment = Enum.TextXAlignment.Left
compLbl.Parent = compRow

local compBtn = Instance.new("TextButton")
compBtn.Size = UDim2.new(0, 136, 0, 22)
compBtn.Position = UDim2.new(1, -144, 0.5, -11)
compBtn.BackgroundColor3 = Color3.fromRGB(40, 56, 76)
compBtn.TextColor3 = Color3.fromRGB(160, 225, 255)
compBtn.Font = Enum.Font.GothamBold
compBtn.TextSize = 10
compBtn.Parent = compRow
Instance.new("UICorner", compBtn).CornerRadius = UDim.new(0, 2)

local function paintCompBtn()
	compBtn.Text = COMPLEXITY_LABELS[state.Complexity] or "Tiêu chuẩn"
end
paintCompBtn()

compBtn.MouseButton1Click:Connect(function()
	local idx = 1
	for i, m in ipairs(COMPLEXITY_MODES) do
		if m == state.Complexity then idx = i break end
	end
	state.Complexity = COMPLEXITY_MODES[(idx % #COMPLEXITY_MODES) + 1]
	paintCompBtn()
	saveData()
end)

makeToggle(fxPage, "Hào quang", 4, state.Aura_Enabled, function(val) state.Aura_Enabled = val end)
makeSpectrumPicker(fxPage, 5)
makeToggle(fxPage, "Chạm cổng mới TP", 6, state.Portal_Touch_TP, function(val) state.Portal_Touch_TP = val end)
makeToggle(fxPage, "Lại gần mở / Đi xa đóng", 6.2, state.Proximity_Door, function(val) state.Proximity_Door = val end)
makeNumBox(fxPage, "Khoảng cách mở cửa", 6.4, 2, 120, CONFIG.Proximity_Open_Dist, true, function(val) CONFIG.Proximity_Open_Dist = val end)
makeNumBox(fxPage, "Thời gian mở/đóng cửa", 6.6, 0.05, 5, CONFIG.Door_Open_Time, true, function(val) CONFIG.Door_Open_Time = val end)
makeXYZRow(fxPage, "Lệch A (X/Y/Z)", 6.7, "GateA_X", "GateA_Y", "GateA_Z")
makeXYZRow(fxPage, "Lệch B (X/Y/Z)", 6.8, "GateB_X", "GateB_Y", "GateB_Z")
makeNumBox(fxPage, "Kích cỡ cổng", 7, 2, 40, CONFIG.Portal_Size, true, function(val) CONFIG.Portal_Size = val end)
makeNumBox(fxPage, "Thời gian cổng", 8, 0.4, 30, CONFIG.Portal_Duration, true, function(val) CONFIG.Portal_Duration = val end)
makeNumBox(fxPage, "Cỡ cầu ép", 9, 2, 50, CONFIG.Sphere_Size, true, function(val) CONFIG.Sphere_Size = val end)
makeNumBox(fxPage, "Cường độ FX", 10, 0.2, 5, CONFIG.Effect_Intensity, true, function(val) CONFIG.Effect_Intensity = val end)
makeNumBox(fxPage, "Độ nhiều FX", 11, 1, 24, CONFIG.Effect_Density, false, function(val) CONFIG.Effect_Density = val end)
makeToggle(fxPage, "Mở rộng người gần", 12, state.Expand_Nearby, function(val) state.Expand_Nearby = val end)
makeNumBox(fxPage, "Bán kính mở rộng", 13, 4, 150, CONFIG.Expand_Radius, false, function(val) CONFIG.Expand_Radius = val end)
makeToggle(fxPage, "Người khác vào cổng", 13.3, state.Others_Can_Enter, function(val) state.Others_Can_Enter = val end)
makeToggle(fxPage, "Hiện FX cho người khác", 13.6, state.Show_Others_FX, function(val) state.Show_Others_FX = val end)
makeToggle(fxPage, "Âm thanh", 14, state.Sound_Enabled, function(val) state.Sound_Enabled = val end)

local sndModeRow = Instance.new("Frame")
sndModeRow.Size = UDim2.new(1, -4, 0, 32)
sndModeRow.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
sndModeRow.BorderSizePixel = 0
sndModeRow.LayoutOrder = 15
sndModeRow.Parent = fxPage
Instance.new("UICorner", sndModeRow).CornerRadius = UDim.new(0, 2)

local sndModeLbl = Instance.new("TextLabel")
sndModeLbl.Size = UDim2.new(0.42, -6, 1, 0)
sndModeLbl.Position = UDim2.new(0, 10, 0, 0)
sndModeLbl.BackgroundTransparency = 1
sndModeLbl.Text = "Kiểu âm thanh"
sndModeLbl.TextColor3 = Color3.fromRGB(230, 230, 240)
sndModeLbl.Font = Enum.Font.GothamSemibold
sndModeLbl.TextSize = 11
sndModeLbl.TextXAlignment = Enum.TextXAlignment.Left
sndModeLbl.Parent = sndModeRow

local sndModeBtn = Instance.new("TextButton")
sndModeBtn.Size = UDim2.new(0, 136, 0, 22)
sndModeBtn.Position = UDim2.new(1, -144, 0.5, -11)
sndModeBtn.BackgroundColor3 = Color3.fromRGB(38, 56, 72)
sndModeBtn.TextColor3 = Color3.fromRGB(150, 230, 255)
sndModeBtn.Font = Enum.Font.GothamBold
sndModeBtn.TextSize = 10
sndModeBtn.Parent = sndModeRow
Instance.new("UICorner", sndModeBtn).CornerRadius = UDim.new(0, 2)

local function paintSndModeBtn()
	sndModeBtn.Text = SOUND_LABELS[state.Sound_Mode] or "Vút nhanh"
end
paintSndModeBtn()

sndModeBtn.MouseButton1Click:Connect(function()
	local idx = 1
	for i, m in ipairs(SOUND_MODES) do
		if m == state.Sound_Mode then idx = i break end
	end
	state.Sound_Mode = SOUND_MODES[(idx % #SOUND_MODES) + 1]
	paintSndModeBtn()
	saveData()
end)

makeNumBox(fxPage, "Âm lượng", 16, 0, 2, CONFIG.Sound_Volume, true, function(val) CONFIG.Sound_Volume = val end)
makeNumBox(fxPage, "Cao độ âm", 17, 0.3, 3, CONFIG.Sound_Pitch, true, function(val) CONFIG.Sound_Pitch = val end)
makeToggle(fxPage, "Hành động", 18, state.Action_Enabled, function(val) state.Action_Enabled = val end)

local lastTapTime = 0
local lastTapPos = nil

local function isOverUI(pos)
	local guiObjs = playerGui:GetGuiObjectsAtPosition(pos.X, pos.Y)
	for _, obj in ipairs(guiObjs) do
		if obj:IsDescendantOf(screenGui) and obj.Visible then
			return true
		end
	end
	return false
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
		return
	end

	local pos = Vector2.new(input.Position.X, input.Position.Y)
	if isOverUI(pos) then return end

	local now = os.clock()
	local dt = now - lastTapTime
	local moved = lastTapPos and (pos - lastTapPos).Magnitude or 999

	if dt <= 0.32 and moved <= 35 then
		lastTapTime = 0
		lastTapPos = nil
		teleportToScreenPos(pos)
	else
		lastTapTime = now
		lastTapPos = pos
	end
end)

iconBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = not mainFrame.Visible
end)

closeBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = false
end)


-- Đăng ký Dịch chuyển vào menu chung
local __hub = ((typeof(getgenv) == "function") and getgenv() or _G).__312HubUI
if __hub then
    local __cards = __hub.CreateTab("Teleport", "↗", "Dịch Chuyển", "Dịch Chuyển & Cổng", 4, "Điều khiển dịch chuyển", "Hiệu ứng & âm thanh")
    __hub.AddToggle(__cards.Left, "Cho phép dịch chuyển", 1, state.Enabled, function(v) state.Enabled=v; saveData() end)
    __hub.AddToggle(__cards.Left, "Nhấn hai lần để dịch chuyển", 2, state.Auto_TP_On_Tap, function(v) state.Auto_TP_On_Tap=v; saveData() end)
    __hub.AddToggle(__cards.Left, "Lên đỉnh địa hình", 3, state.Climb_Top, function(v) state.Climb_Top=v; saveData() end)
    __hub.AddToggle(__cards.Left, "Ép độ cao Y", 4, state.Drop_Y, function(v) state.Drop_Y=v; saveData() end)
    __hub.AddToggle(__cards.Left, "Giới hạn rìa bản đồ", 5, state.Edge_Guard, function(v) state.Edge_Guard=v; saveData() end)
    __hub.AddToggle(__cards.Left, "Bật thời gian chờ trước TP", 6, state.Pre_Delay_Enabled, function(v) state.Pre_Delay_Enabled=v; saveData() end)
    __hub.AddSlider(__cards.Left, "Thời gian chờ trước TP", 7, 0, 30, 0.1, CONFIG.Pre_TP_Delay, function(v) CONFIG.Pre_TP_Delay=v; saveData() end)
    __hub.AddToggle(__cards.Left, "Bật hồi chiêu", 8, state.Cooldown_Enabled, function(v) state.Cooldown_Enabled=v; saveData() end)
    __hub.AddSlider(__cards.Left, "Thời gian hồi", 9, 0, 30, 0.1, CONFIG.TP_Cooldown, function(v) CONFIG.TP_Cooldown=v; saveData() end)
    __hub.AddSlider(__cards.Left, "Tầm dịch chuyển tối đa", 10, 10, 50000, 100, CONFIG.Max_TP_Range, function(v) CONFIG.Max_TP_Range=v; saveData() end)
    __hub.AddToggle(__cards.Right, "Bật hiệu ứng", 1, state.Effect_Enabled, function(v) state.Effect_Enabled=v; saveData() end)
    __hub.AddToggle(__cards.Right, "Bật hào quang", 2, state.Aura_Enabled, function(v) state.Aura_Enabled=v; saveData() end)
    __hub.AddToggle(__cards.Right, "Chạm cổng để dịch chuyển", 3, state.Portal_Touch_TP, function(v) state.Portal_Touch_TP=v; saveData() end)
    __hub.AddToggle(__cards.Right, "Lại gần mở cửa", 4, state.Proximity_Door, function(v) state.Proximity_Door=v; saveData() end)
    __hub.AddSlider(__cards.Right, "Khoảng cách mở cửa", 5, 2, 120, 1, CONFIG.Proximity_Open_Dist, function(v) CONFIG.Proximity_Open_Dist=v; saveData() end)
    __hub.AddSlider(__cards.Right, "Kích cỡ cổng", 6, 2, 40, 0.5, CONFIG.Portal_Size, function(v) CONFIG.Portal_Size=v; saveData() end)
    __hub.AddSlider(__cards.Right, "Thời gian tồn tại cổng", 7, 0.4, 30, 0.2, CONFIG.Portal_Duration, function(v) CONFIG.Portal_Duration=v; saveData() end)
    __hub.AddSlider(__cards.Right, "Cường độ hiệu ứng", 8, 0.2, 5, 0.1, CONFIG.Effect_Intensity, function(v) CONFIG.Effect_Intensity=v; saveData() end)
    __hub.AddSlider(__cards.Right, "Mật độ hiệu ứng", 9, 1, 24, 1, CONFIG.Effect_Density, function(v) CONFIG.Effect_Density=v; saveData() end)
    __hub.AddToggle(__cards.Left, "Mở rộng người ở gần", 11, state.Expand_Nearby, function(v) state.Expand_Nearby=v; saveData() end)
    __hub.AddToggle(__cards.Left, "Cho người khác vào cổng", 12, state.Others_Can_Enter, function(v) state.Others_Can_Enter=v; saveData() end)
    __hub.AddToggle(__cards.Left, "Hiện hiệu ứng cho người khác", 13, state.Show_Others_FX, function(v) state.Show_Others_FX=v; saveData() end)
    __hub.AddToggle(__cards.Left, "Bật hành động đi kèm", 14, state.Action_Enabled, function(v) state.Action_Enabled=v; saveData() end)
    __hub.AddSlider(__cards.Left, "Độ cao an toàn", 15, 1, 20, 0.1, CONFIG.Safe_Height_Offset, function(v) CONFIG.Safe_Height_Offset=v; saveData() end)
    __hub.AddSlider(__cards.Left, "Bán kính giới hạn bản đồ", 16, 50, 100000, 100, CONFIG.Max_Map_Radius, function(v) CONFIG.Max_Map_Radius=v; saveData() end)
    __hub.AddToggle(__cards.Right, "Bật âm thanh", 10, state.Sound_Enabled, function(v) state.Sound_Enabled=v; saveData() end)
    __hub.AddSlider(__cards.Right, "Âm lượng", 11, 0, 2, 0.05, CONFIG.Sound_Volume, function(v) CONFIG.Sound_Volume=v; saveData() end)
    __hub.AddSlider(__cards.Right, "Cao độ âm thanh", 12, 0.3, 3, 0.05, CONFIG.Sound_Pitch, function(v) CONFIG.Sound_Pitch=v; saveData() end)
    __hub.AddSlider(__cards.Right, "Cỡ cầu hiệu ứng", 13, 2, 50, 0.5, CONFIG.Sphere_Size, function(v) CONFIG.Sphere_Size=v; saveData() end)
    __hub.AddSlider(__cards.Right, "Thời gian mở cửa", 14, 0.05, 5, 0.05, CONFIG.Door_Open_Time, function(v) CONFIG.Door_Open_Time=v; saveData() end)
    __hub.AddSlider(__cards.Right, "Bán kính mở rộng", 15, 4, 150, 1, CONFIG.Expand_Radius, function(v) CONFIG.Expand_Radius=v; saveData() end)
    __hub.AddButton(__cards.Right, "Chế độ bay: " .. (AIR_LABELS[state.Air_Mode] or state.Air_Mode), 16, function(b) local i=1; for n,m in ipairs(AIR_MODES) do if m==state.Air_Mode then i=n break end end; state.Air_Mode=AIR_MODES[(i % #AIR_MODES)+1]; b.Text="Chế độ bay: " .. (AIR_LABELS[state.Air_Mode] or state.Air_Mode); saveData() end)
    __hub.AddButton(__cards.Right, "Kiểu hiệu ứng: " .. (EFFECT_LABELS[state.Effect_Style] or state.Effect_Style), 17, function(b) state.Effect_Style = state.Effect_Style == "PORTAL" and "WARP" or "PORTAL"; b.Text="Kiểu hiệu ứng: " .. (EFFECT_LABELS[state.Effect_Style] or state.Effect_Style); saveData() end)
    __hub.AddButton(__cards.Right, "Độ phức tạp: " .. (COMPLEXITY_LABELS[state.Complexity] or state.Complexity), 18, function(b) local i=1; for n,m in ipairs(COMPLEXITY_MODES) do if m==state.Complexity then i=n break end end; state.Complexity=COMPLEXITY_MODES[(i % #COMPLEXITY_MODES)+1]; b.Text="Độ phức tạp: " .. (COMPLEXITY_LABELS[state.Complexity] or state.Complexity); saveData() end)
    __hub.AddButton(__cards.Right, "Kiểu âm thanh: " .. (SOUND_LABELS[state.Sound_Mode] or state.Sound_Mode), 19, function(b) local i=1; for n,m in ipairs(SOUND_MODES) do if m==state.Sound_Mode then i=n break end end; state.Sound_Mode=SOUND_MODES[(i % #SOUND_MODES)+1]; b.Text="Kiểu âm thanh: " .. (SOUND_LABELS[state.Sound_Mode] or state.Sound_Mode); saveData() end)
end
screenGui.Enabled = false

end

-- MODULE VỊ TRÍ
do
pcall(function()
    local LP = game:GetService("Players").LocalPlayer
    local UIS = game:GetService("UserInputService")
    local TS = game:GetService("TweenService")
    local PG = LP:WaitForChild("PlayerGui")
    
    if PG:FindFirstChild("XVCTP") then PG.XVCTP:Destroy() end
    
    local Gui = Instance.new("ScreenGui")
    Gui.Name = "XVCTP"
    Gui.ResetOnSpawn = false
    Gui.Parent = PG
    
    local waypoints = {}
    local wpCount = 0
    local useTween = true
    
    -- Nút bật/tắt (📍)
    local Tgl = Instance.new("TextButton")
    Tgl.Size = UDim2.new(0, 50, 0, 50)
    Tgl.Position = UDim2.new(0.05, 0, 0.15, 0)
    Tgl.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    Tgl.Text = "📍"
    Tgl.TextSize = 22
    Tgl.TextColor3 = Color3.fromRGB(255, 255, 255)
    Tgl.Parent = Gui
    
    local TglC = Instance.new("UICorner")
    TglC.CornerRadius = UDim.new(0, 25)
    TglC.Parent = Tgl
    
    -- Kéo thả nút 📍
    local dragT, dInT, dStartT, sPosT
    Tgl.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragT = true dStartT = i.Position sPosT = Tgl.Position
        end
    end)
    Tgl.InputChanged:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement then dInT = i end
    end)
    UIS.InputChanged:Connect(function(i)
        if i == dInT and dragT then
            local delta = i.Position - dStartT
            Tgl.Position = UDim2.new(sPosT.X.Scale, sPosT.X.Offset + delta.X, sPosT.Y.Scale, sPosT.Y.Offset + delta.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then dragT = false end
    end)
    
    -- Khung Menu chính
    local Main = Instance.new("Frame")
    Main.Size = UDim2.new(0, 280, 0, 320)
    Main.Position = UDim2.new(0.5, -140, 0.5, -160)
    Main.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    Main.Visible = false
    Main.ClipsDescendants = true
    Main.Parent = Gui
    
    local MainC = Instance.new("UICorner")
    MainC.CornerRadius = UDim.new(0, 8)
    MainC.Parent = Main
    
    -- Thanh Tiêu Đề
    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.new(1, 0, 0, 40)
    Bar.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
    Bar.Parent = Main
    
    local BarC = Instance.new("UICorner")
    BarC.CornerRadius = UDim.new(0, 8)
    BarC.Parent = Bar
    
    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -50, 1, 0)
    Title.Position = UDim2.new(0, 10, 0, 0)
    Title.BackgroundTransparency = 1
    Title.Text = "MENU DỊCH CHUYỂN"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextSize = 14
    Title.Font = Enum.Font.SourceSansBold
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = Bar
    
    -- Kéo thả Menu
    local dragM, dInM, dStartM, sPosM
    Bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragM = true dStartM = i.Position sPosM = Main.Position
        end
    end)
    Bar.InputChanged:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement then dInM = i end
    end)
    UIS.InputChanged:Connect(function(i)
        if i == dInM and dragM then
            local delta = i.Position - dStartM
            Main.Position = UDim2.new(sPosM.X.Scale, sPosM.X.Offset + delta.X, sPosM.Y.Scale, sPosM.Y.Offset + delta.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then dragM = false end
    end)
    
    -- Nút Cài Đặt (⚙️)
    local SetBtn = Instance.new("TextButton")
    SetBtn.Size = UDim2.new(0, 30, 0, 30)
    SetBtn.Position = UDim2.new(1, -40, 0, 5)
    SetBtn.BackgroundTransparency = 1
    SetBtn.Text = "⚙️"
    SetBtn.TextSize = 18
    SetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    SetBtn.Parent = Bar
    
    local Content = Instance.new("Frame")
    Content.Size = UDim2.new(1, 0, 1, -40)
    Content.Position = UDim2.new(0, 0, 0, 40)
    Content.BackgroundTransparency = 1
    Content.Parent = Main
    
    -- Khung Giao Diện Cài Đặt
    local SetFrame = Instance.new("Frame")
    SetFrame.Size = UDim2.new(1, 0, 1, 0)
    SetFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    SetFrame.Visible = false
    SetFrame.ZIndex = 5
    SetFrame.Parent = Content
    
    local function CreateBtn(text, color, pos, sizeX, parent)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, sizeX, 0, 35)
        b.Position = pos
        b.BackgroundColor3 = color
        b.Text = text
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.Font = Enum.Font.SourceSansBold
        b.TextSize = 14
        b.Parent = parent
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = b
        return b
    end
    
    local SaveBtn = CreateBtn("Lưu Vị Trí", Color3.fromRGB(46, 204, 113), UDim2.new(0, 10, 0, 10), 125, Content)
    local ClearAllBtn = CreateBtn("Xóa Hết", Color3.fromRGB(231, 76, 60), UDim2.new(1, -135, 0, 10), 125, Content)
    
    local function CreateRow(text, pos, parent)
        local f = Instance.new("Frame")
        f.Size = UDim2.new(1, -20, 0, 40)
        f.Position = UDim2.new(0, 10, 0, pos)
        f.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        f.Parent = parent
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = f
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(0, 110, 1, 0)
        l.Position = UDim2.new(0, 10, 0, 0)
        l.BackgroundTransparency = 1
        l.Text = text
        l.TextColor3 = Color3.fromRGB(200, 200, 200)
        l.TextSize = 14
        l.Font = Enum.Font.SourceSansBold
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = f
        return f, l
    end
    
    -- Cuộn danh sách vị trí chính
    local Scroll = Instance.new("ScrollingFrame")
    Scroll.Size = UDim2.new(1, -20, 1, -65)
    Scroll.Position = UDim2.new(0, 10, 0, 55)
    Scroll.BackgroundTransparency = 1
    Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    Scroll.ScrollBarThickness = 4
    Scroll.Parent = Content
    
    local List = Instance.new("UIListLayout")
    List.Parent = Scroll
    List.Padding = UDim.new(0, 6)
    List:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        Scroll.CanvasSize = UDim2.new(0, 0, 0, List.AbsoluteContentSize.Y + 5)
    end)
    
    -- Cuộn danh sách trong Cài đặt
    local SetScroll = Instance.new("ScrollingFrame")
    SetScroll.Size = UDim2.new(1, -20, 1, -150)
    SetScroll.Position = UDim2.new(0, 10, 0, 140)
    SetScroll.BackgroundTransparency = 1
    SetScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    SetScroll.ScrollBarThickness = 4
    SetScroll.ZIndex = 6
    SetScroll.Parent = SetFrame
    
    local SetList = Instance.new("UIListLayout")
    SetList.Parent = SetScroll
    SetList.Padding = UDim.new(0, 6)
    SetList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        SetScroll.CanvasSize = UDim2.new(0, 0, 0, SetList.AbsoluteContentSize.Y + 5)
    end)
    
    local SizeRow, SizeL = CreateRow("Kích Cỡ: Vừa", 10, SetFrame)
    local SizeBtn = Instance.new("TextButton")
    SizeBtn.Size = UDim2.new(1, 0, 1, 0) SizeBtn.BackgroundTransparency = 1 SizeBtn.Text = "" SizeBtn.ZIndex = 6 SizeBtn.Parent = SizeRow
    
    local EffectRow, EffectL = CreateRow("Hiệu Ứng Bật/Tắt: Bật", 55, SetFrame)
    local EffectBtn = Instance.new("TextButton")
    EffectBtn.Size = UDim2.new(1, 0, 1, 0) EffectBtn.BackgroundTransparency = 1 EffectBtn.Text = "" EffectBtn.ZIndex = 6 EffectBtn.Parent = EffectRow
    
    local DelTitleRow, DelTitleL = CreateRow("🗑️ DANH SÁCH XÓA VỊ TRÍ", 100, SetFrame)
    DelTitleRow.BackgroundColor3 = Color3.fromRGB(40, 20, 20)
    DelTitleL.TextColor3 = Color3.fromRGB(255, 100, 100)
    SizeL.ZIndex = 6 EffectL.ZIndex = 6 DelTitleL.ZIndex = 6
    
    -- Xử lý Tệp Lưu Trữ
    local file = tostring(game.PlaceId) .. "_v2.txt"
    local function save()
        local t = {} 
        for id, cf in pairs(waypoints) do 
            t[tostring(id)] = {cf.X, cf.Y, cf.Z} 
        end
        if writefile then 
            writefile(file, game:GetService("HttpService"):JSONEncode(t)) 
        end
    end
    
    local uiRows = {}
    local function addWpUI(id, cf)
        local r, l = CreateRow("Điểm: " .. id, 0, Scroll)
        local tele = Instance.new("TextButton")
        tele.Size = UDim2.new(0, 115, 0, 25) tele.Position = UDim2.new(1, -125, 0, 7.5) tele.BackgroundColor3 = Color3.fromRGB(52, 152, 219) tele.Text = "Đến" tele.TextColor3 = Color3.fromRGB(255, 255, 255) tele.Font = Enum.Font.SourceSansBold tele.TextSize = 14 tele.ZIndex = 3 tele.Parent = r
        
        local rD, lD = CreateRow("Điểm: " .. id, 0, SetScroll) rD.ZIndex = 6 lD.ZIndex = 6
        local del = Instance.new("TextButton")
        del.Size = UDim2.new(0, 50, 0, 25) del.Position = UDim2.new(1, -60, 0, 7.5) del.BackgroundColor3 = Color3.fromRGB(231, 76, 60) del.Text = "Xóa" del.TextColor3 = Color3.fromRGB(255, 255, 255) del.Font = Enum.Font.SourceSansBold del.ZIndex = 7 del.Parent = rD
        
        uiRows[id] = {MainRow = r, SetRow = rD}
        
        tele.MouseButton1Click:Connect(function() 
            if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then 
                LP.Character.HumanoidRootPart.CFrame = waypoints[id] 
            end 
        end)
        
        del.MouseButton1Click:Connect(function() 
            if uiRows[id] then 
                uiRows[id].MainRow:Destroy() 
                uiRows[id].SetRow:Destroy() 
                uiRows[id] = nil 
            end 
            waypoints[id] = nil 
            save() 
        end)
    end
    
    -- TẢI FILE DỮ LIỆU ĐÃ LƯU
    if readfile and pcall(function() return readfile(file) end) then
        local success, data = pcall(function() return game:GetService("HttpService"):JSONDecode(readfile(file)) end)
        if success and type(data) == "table" then
            for id, pos in pairs(data) do
                local nid = tonumber(id) 
                if nid and pos[1] and pos[2] and pos[3] then
                    local cf = CFrame.new(pos[1], pos[2], pos[3])
                    waypoints[nid] = cf 
                    if nid > wpCount then wpCount = nid end 
                    addWpUI(nid, cf)
                end
            end
        end
    end
    
    SaveBtn.MouseButton1Click:Connect(function()
        if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
            wpCount = wpCount + 1 
            local cf = LP.Character.HumanoidRootPart.CFrame 
            waypoints[wpCount] = cf 
            addWpUI(wpCount, cf) 
            save()
        end
    end)
    
    ClearAllBtn.MouseButton1Click:Connect(function()
        for _, child in ipairs(Scroll:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
        for _, child in ipairs(SetScroll:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
        waypoints = {} wpCount = 0 uiRows = {} save()
    end)
    
    SetBtn.MouseButton1Click:Connect(function() SetFrame.Visible = not SetFrame.Visible end)
    
    local sizes = {UDim2.new(0, 240, 0, 260), UDim2.new(0, 280, 0, 320), UDim2.new(0, 320, 0, 380)}
    local sizeNames = {"Nhỏ", "Vừa", "Lớn"} 
    local cSize = 2
    
    SizeBtn.MouseButton1Click:Connect(function()
        cSize = cSize % 3 + 1 
        Main.Size = sizes[cSize] 
        SizeL.Text = "Kích Cỡ: " .. sizeNames[cSize]
    end)
    
    EffectBtn.MouseButton1Click:Connect(function()
        useTween = not useTween 
        if useTween then EffectL.Text = "Hiệu Ứng Bật/Tắt: Bật" else EffectL.Text = "Hiệu Ứng Bật/Tắt: Tắt" end
    end)
    
    Tgl.MouseButton1Click:Connect(function()
        if Main.Visible then
            if useTween then
                local t = TS:Create(Main, TweenInfo.new(0.2), {Size = UDim2.new(0, 0, 0, 0)}) 
                t:Play() 
                t.Completed:Connect(function() Main.Visible = false Main.Size = sizes[cSize] end)
            else 
                Main.Visible = false 
            end
        else
            if useTween then
                Main.Size = UDim2.new(0, 0, 0, 0) 
                Main.Visible = true 
                TS:Create(Main, TweenInfo.new(0.2), {Size = sizes[cSize]}):Play()
            else 
                Main.Size = sizes[cSize] 
                Main.Visible = true 
            end
        end
    end)
    local __hub = ((typeof(getgenv) == "function") and getgenv() or _G).__312HubUI
    if __hub then
        local __cards = __hub.CreateTab("Waypoints", "⌖", "Vị Trí", "Điểm Đã Lưu", 5, "Quản lý vị trí", "Danh sách điểm")
        __hub.AddButton(__cards.Left, "Lưu vị trí hiện tại", 1, function()
            if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                wpCount = wpCount + 1
                local cf = LP.Character.HumanoidRootPart.CFrame
                waypoints[wpCount] = cf
                addWpUI(wpCount, cf)
                save()
            end
        end)
        __hub.AddButton(__cards.Left, "Xóa toàn bộ vị trí", 2, function()
            for _, child in ipairs(Scroll:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
            for _, child in ipairs(SetScroll:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
            waypoints = {}; wpCount = 0; uiRows = {}; save()
        end)
        __hub.AddToggle(__cards.Left, "Dùng hiệu ứng chuyển động", 3, useTween, function(v) useTween=v end)
        local __chosenWaypoint = ""
        __hub.AddInput(__cards.Right, "Nhập mã vị trí cần thao tác", 1, "", function(txt) __chosenWaypoint = tostring(tonumber(txt) or "") end)
        __hub.AddButton(__cards.Right, "Đến vị trí theo mã", 2, function()
            local id = tonumber(__chosenWaypoint)
            if id and waypoints[id] and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then LP.Character.HumanoidRootPart.CFrame = waypoints[id] end
        end)
        __hub.AddButton(__cards.Right, "Xóa vị trí theo mã", 3, function()
            local id = tonumber(__chosenWaypoint)
            if id and waypoints[id] then
                if uiRows[id] then
                    if uiRows[id].MainRow then uiRows[id].MainRow:Destroy() end
                    if uiRows[id].SetRow then uiRows[id].SetRow:Destroy() end
                    uiRows[id] = nil
                end
                waypoints[id] = nil
                save()
            end
        end)
        __hub.AddButton(__cards.Right, "Đến vị trí mới lưu nhất", 4, function()
            local bestId = nil
            for id, cf in pairs(waypoints) do if bestId == nil or id > bestId then bestId=id end end
            if bestId and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then LP.Character.HumanoidRootPart.CFrame = waypoints[bestId] end
        end)
    end
    Gui.Enabled = false

end)

end

-- Chon tab cai dat sau khi tat ca module da dang ky xong
local __finalHub = ((typeof(getgenv) == "function") and getgenv() or _G).__312HubUI
if __finalHub then __finalHub.SelectTab("MenuCfg") end
