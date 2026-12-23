--[=[
 d888b  db    db d888888b      .d888b.      db      db    db  .d8b.  
88' Y8b 88    88   `88'        VP  `8D      88      88    88 d8' `8b 
88      88    88    88            odD'      88      88    88 88ooo88 
88  ooo 88    88    88          .88'        88      88    88 88~~~88 
88. ~8~ 88b  d88   .88.        j88.         88booo. 88b  d88 88   88    @uniquadev
 Y888P  ~Y8888P' Y888888P      888888D      Y88888P ~Y8888P' YP   YP  CONVERTER 
]=]
pcall(function()
	if not isfolder('.shadow') then makefolder('.shadow') end
	if not isfolder('songs') then makefolder('songs') end
	if not isfolder('.shadow/SavedScripts') then makefolder('.shadow/SavedScripts') end
	if not isfile('.shadow/volume') then writefile('.shadow/volume', '0.3') end
	if not isfile('.shadow/pitch') then writefile('.shadow/pitch', '1') end
	if not isfile('.shadow/textsize') then writefile('.shadow/textsize', '14') end
	if not isfile('.shadow/blur') then writefile('.shadow/blur', 'true') end
end)

-- Instances: 263 | Scripts: 6 | Modules: 0 | Tags: 0
-- Rebranded to Shadow
-- UI Credits: Shahsy
-- Usage: Given to X4V to use.

-- Better icons: Footagesus (github.com/Footagesus/Icons), Lucide set.
-- Loads a Lua module that returns real rbxassetid strings; ic() falls back to
-- the built-in asset ids when the loader isn't available.
local IconIds = {}
do
	local ok, IconsV2 = pcall(function()
		local body
		local req = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
		if type(req) == "function" then
			local r = req({Url = "https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua", Method = "GET"})
			body = r and (r.Body or r.body)
		end
		if not body then
			body = (game.HttpGet and game:HttpGet("https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua"))
				or (game.HttpGetAsync and game:HttpGetAsync("https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua"))
		end
		assert(body, "icon pack download failed")
		return loadstring(body)()
	end)
	if ok and IconsV2 and IconsV2.GetIcon then
		IconsV2.SetIconsType("lucide")
		for _, n in ipairs({
			"house", "code", "wrench", "refresh-cw", "arrow-left-right",
			"log-out", "cloud", "play", "copy", "trash-2", "terminal", "save",
			"search", "settings", "info", "folder",
			"pause", "skip-back", "skip-forward", "shuffle", "repeat"
		}) do
			local id = IconsV2.GetIcon(n)
			if not id and n == "code" then id = IconsV2.GetIcon("code-2") end
			if id then IconIds[n] = id end
		end
	end
end
local function ic(name, fallback)
	local v = IconIds[name]
	if type(v) == "string" and v ~= "" then return v end
	return fallback
end



-- ===== Universal HTTP (works across most executors) =====
local function httpget(url, method)
	method = method or "GET"
	-- Prefer dedicated request functions (more reliable than game:HttpGet on many clients)
	local req = (syn and syn.request)
		or (http and http.request)
		or http_request
		or (fluxus and fluxus.request)
		or request
	if type(req) == "function" then
		local ok, res = pcall(req, {Url = url, Method = method})
		if ok and res then
			local body = res.Body or res.body
			if body then return body end
		end
	end
	-- Fallbacks
	if type(game.HttpGet) == "function" then
		local ok, body = pcall(game.HttpGet, game, url)
		if ok and body then return body end
	end
	if type(game.HttpGetAsync) == "function" then
		local ok, body = pcall(game.HttpGetAsync, game, url)
		if ok and body then return body end
	end
	error("HTTP request failed / no supported HTTP function for: " .. tostring(url), 0)
end

local function httpjson(url)
	local body = httpget(url)
	return game:GetService("HttpService"):JSONDecode(body)
end

-- Shadow "S" logo. Paste a Creator Store image asset here (e.g. "rbxassetid://123456789")
-- to use a custom logo; left empty, a native bold "S" is drawn instead.
local SHADOW_LOGO_ID = ""

local function applyLogo(img)
	if SHADOW_LOGO_ID ~= "" then
		img.Image = SHADOW_LOGO_ID
		return
	end
	img.Image = ""
	local t = Instance.new("TextLabel")
	t.Name = "ShadowS"
	t.BackgroundTransparency = 1
	t.Size = UDim2.new(1, 0, 1, 0)
	t.Text = "S"
	t.TextColor3 = Color3.fromRGB(255, 255, 255)
	t.TextScaled = true
	t.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
	t.ZIndex = img.ZIndex
	t.Parent = img
end

local G2L = {};

-- Robust parent (gethui → CoreGui → PlayerGui, never hang forever)
local function getGuiParent()
	local ok, hui = pcall(function()
		if type(gethui) == "function" then return gethui() end
	end)
	if ok and hui then return hui end
	local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
	if ok2 and cg then return cg end
	local lp = game:GetService("Players").LocalPlayer or game:GetService("Players"):GetPropertyChangedSignal("LocalPlayer"):Wait()
	if not lp then lp = game:GetService("Players").LocalPlayer end
	local pg = lp and lp:FindFirstChild("PlayerGui")
	if not pg then
		pg = lp and lp:WaitForChild("PlayerGui", 5)
	end
	return pg or game:GetService("CoreGui")
end

local guiParent = getGuiParent()

-- Clean previous instance safely
pcall(function()
	local old = guiParent:FindFirstChild("Shadow")
	if old then old:Destroy() end
end)
pcall(function()
	local oldBlur = game.Lighting:FindFirstChild("shadowblur")
	if oldBlur then oldBlur:Destroy() end
end)

local BLUR_SIZE = 8
local o=Color3.new
local p=UDim2.new

-- ===== ScreenGui FIRST =====
G2L["1"] = Instance.new("ScreenGui")
G2L["1"].Name = "Shadow"
G2L["1"].IgnoreGuiInset = true
G2L["1"].ResetOnSpawn = false
G2L["1"].ZIndexBehavior = Enum.ZIndexBehavior.Sibling
G2L["1"].DisplayOrder = 9999
pcall(function()
	G2L["1"].ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
end)
G2L["1"].Parent = guiParent
if syn and syn.protect_gui then
	pcall(syn.protect_gui, G2L["1"])
end

-- ===== VISIBLE OPEN BUTTON IMMEDIATELY (before the rest of the tree) =====
-- If anything later errors, the user still sees this and can retry / report.
do
	local openBtn = Instance.new("TextButton")
	openBtn.Name = "open"
	openBtn.AnchorPoint = Vector2.new(0.5, 0.5)
	openBtn.Position = UDim2.new(0.5, 0, 0.15, 0)
	openBtn.Size = UDim2.new(0, 64, 0, 64) -- fixed pixel size = always visible
	openBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
	openBtn.BackgroundTransparency = 0.15
	openBtn.BorderSizePixel = 0
	openBtn.Text = ""
	openBtn.AutoButtonColor = false
	openBtn.ZIndex = 50
	openBtn.Visible = true
	openBtn.Parent = G2L["1"]
	local corner = Instance.new("UICorner")
	corner.Name = "corner"
	corner.CornerRadius = UDim.new(0.3, 0)
	corner.Parent = openBtn
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 255, 255)
	stroke.Transparency = 0.7
	stroke.Thickness = 1.5
	stroke.Parent = openBtn
	local scale = Instance.new("UIScale")
	scale.Name = "UIScale"
	scale.Scale = 1
	scale.Parent = openBtn
	-- logo / "S"
	local img = Instance.new("ImageLabel")
	img.Name = "ImageLabel"
	img.BackgroundTransparency = 1
	img.Size = UDim2.new(0.7, 0, 0.7, 0)
	img.Position = UDim2.new(0.5, 0, 0.5, 0)
	img.AnchorPoint = Vector2.new(0.5, 0.5)
	img.ScaleType = Enum.ScaleType.Fit
	img.Parent = openBtn
	pcall(applyLogo, img)
	-- store as G2L["103"] so the rest of the script (opening logic) finds it
	G2L["103"] = openBtn
	G2L["104"] = corner
	G2L["105"] = img
	G2L["106"] = scale
	-- status value early
	local st = Instance.new("StringValue")
	st.Name = "status"
	st.Value = "closed"
	st.Parent = G2L["1"]
	G2L["107"] = st
end


-- Early click handler so the button does something even if later code errors
task.defer(function()
	local openBtn = G2L["103"]
	if not openBtn then return end
	openBtn.MouseButton1Click:Connect(function()
		local main = G2L["1"] and G2L["1"]:FindFirstChild("main")
		if main and main:FindFirstChild("windows") then
			return -- full C_2 handler will take over
		end
		warn("[Shadow] UI is still loading or failed to build. Check executor console for errors above.")
		-- last-resort: show main if it exists at all
		if main then
			main.Visible = true
			pcall(function() main.GroupTransparency = 0 end)
			if G2L["107"] then G2L["107"].Value = "opened" end
		end
	end)
end)

-- StarterGui.Shadow.opening (placeholder LocalScript holder)
G2L["2"] = Instance.new("LocalScript", G2L["1"]);
G2L["2"]["Name"] = [[opening]];

-- StarterGui.Shadow.main
-- Prefer CanvasGroup; fall back to Frame if the class is missing
do
	local ok, cg = pcall(Instance.new, "CanvasGroup")
	if ok and cg then
		G2L["3"] = cg
		cg.Parent = G2L["1"]
	else
		G2L["3"] = Instance.new("Frame", G2L["1"])
	end
end
G2L["3"]["Visible"] = false;
G2L["3"]["ZIndex"] = 999;
G2L["3"]["BorderSizePixel"] = 0;
G2L["3"]["BackgroundColor3"] = Color3.fromRGB(11, 11, 11);
G2L["3"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["3"]["Size"] = UDim2.new(1, 0, 1, 0);
G2L["3"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);
G2L["3"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["3"]["Name"] = [[main]];
G2L["3"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.side
G2L["4"] = Instance.new("Frame", G2L["3"]);
G2L["4"]["BorderSizePixel"] = 0;
G2L["4"]["BackgroundColor3"] = Color3.fromRGB(16, 16, 20);
G2L["4"]["Size"] = UDim2.new(0.08, 0, 0.58, 0);
G2L["4"]["Position"] = UDim2.new(0.03037, 0, 0.13794, 0);
G2L["4"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["4"]["Name"] = [[side]];
G2L["4"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.side.tabs
G2L["5"] = Instance.new("Frame", G2L["4"]);
G2L["5"]["SizeConstraint"] = Enum.SizeConstraint.RelativeXX;
G2L["5"]["BorderSizePixel"] = 0;
G2L["5"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["5"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["5"]["Size"] = UDim2.new(0.6, 0, 3, 0);
G2L["5"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);
G2L["5"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["5"]["Name"] = [[tabs]];
G2L["5"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.side.tabs.Tab Animations / Transitions
G2L["6"] = Instance.new("LocalScript", G2L["5"]);
G2L["6"]["Name"] = [[Tab Animations / Transitions]];


-- StarterGui.Shadow.main.side.tabs.UIListLayout
G2L["7"] = Instance.new("UIListLayout", G2L["5"]);
G2L["7"]["Padding"] = UDim.new(0.14, 0);
G2L["7"]["VerticalAlignment"] = Enum.VerticalAlignment.Center;
G2L["7"]["SortOrder"] = Enum.SortOrder.LayoutOrder;


-- StarterGui.Shadow.main.side.tabs.home
G2L["8"] = Instance.new("TextButton", G2L["5"]);
G2L["8"]["SizeConstraint"] = Enum.SizeConstraint.RelativeXX;
G2L["8"]["BorderSizePixel"] = 0;
G2L["8"]["TextSize"] = 14;
G2L["8"]["TextColor3"] = Color3.fromRGB(0, 0, 0);
G2L["8"]["BackgroundColor3"] = Color3.fromRGB(0, 0, 0);
G2L["8"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["8"]["BackgroundTransparency"] = 1;
G2L["8"]["Size"] = UDim2.new(2.5, 0, 1.15, 0);
G2L["8"]["LayoutOrder"] = 1;
G2L["8"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["8"]["Text"] = [[]];
G2L["8"]["Name"] = [[home]];


-- StarterGui.Shadow.main.side.tabs.home.UICorner
G2L["9"] = Instance.new("UICorner", G2L["8"]);
G2L["9"]["CornerRadius"] = UDim.new(0.2, 0);


-- StarterGui.Shadow.main.side.tabs.home.ImageLabel
G2L["a"] = Instance.new("ImageLabel", G2L["8"]);
G2L["a"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["a"]["BorderSizePixel"] = 0;
G2L["a"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["a"]["ImageTransparency"] = 0.2;
G2L["a"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["a"]["Image"] = ic("house", [[rbxassetid://10723407389]]); -- Lucide home
G2L["a"]["Size"] = UDim2.new(0.7, 0, 0.7, 0);
G2L["a"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["a"]["BackgroundTransparency"] = 1;
G2L["a"]["Position"] = UDim2.new(0.2, 0, 0.5, 0);


-- StarterGui.Shadow.main.side.tabs.editor
G2L["b"] = Instance.new("TextButton", G2L["5"]);
G2L["b"]["SizeConstraint"] = Enum.SizeConstraint.RelativeXX;
G2L["b"]["BorderSizePixel"] = 0;
G2L["b"]["TextSize"] = 14;
G2L["b"]["TextColor3"] = Color3.fromRGB(0, 0, 0);
G2L["b"]["BackgroundColor3"] = Color3.fromRGB(0, 0, 0);
G2L["b"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["b"]["BackgroundTransparency"] = 1;
G2L["b"]["Size"] = UDim2.new(2.5, 0, 1.15, 0);
G2L["b"]["LayoutOrder"] = 2;
G2L["b"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["b"]["Text"] = [[]];
G2L["b"]["Name"] = [[editor]];


-- StarterGui.Shadow.main.side.tabs.editor.UICorner
G2L["c"] = Instance.new("UICorner", G2L["b"]);
G2L["c"]["CornerRadius"] = UDim.new(0.2, 0);


-- StarterGui.Shadow.main.side.tabs.editor.ImageLabel
G2L["d"] = Instance.new("ImageLabel", G2L["b"]);
G2L["d"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["d"]["BorderSizePixel"] = 0;
G2L["d"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["d"]["ImageTransparency"] = 0.5;
G2L["d"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["d"]["Image"] = ic("code", [[rbxassetid://10709807111]]); -- Lucide code-2
G2L["d"]["Size"] = UDim2.new(0.7, 0, 0.7, 0);
G2L["d"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["d"]["BackgroundTransparency"] = 1;
G2L["d"]["Position"] = UDim2.new(0.2, 0, 0.5, 0);


-- StarterGui.Shadow.main.side.tabs.utils
G2L["e"] = Instance.new("TextButton", G2L["5"]);
G2L["e"]["SizeConstraint"] = Enum.SizeConstraint.RelativeXX;
G2L["e"]["BorderSizePixel"] = 0;
G2L["e"]["TextSize"] = 14;
G2L["e"]["TextColor3"] = Color3.fromRGB(0, 0, 0);
G2L["e"]["BackgroundColor3"] = Color3.fromRGB(0, 0, 0);
G2L["e"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["e"]["BackgroundTransparency"] = 1;
G2L["e"]["Size"] = UDim2.new(2.5, 0, 1.15, 0);
G2L["e"]["LayoutOrder"] = 4;
G2L["e"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["e"]["Text"] = [[]];
G2L["e"]["Name"] = [[utils]];
G2L["e"]["Position"] = UDim2.new(-0.28424, 0, 0.5, 0);


-- StarterGui.Shadow.main.side.tabs.utils.UICorner
G2L["f"] = Instance.new("UICorner", G2L["e"]);
G2L["f"]["CornerRadius"] = UDim.new(0.2, 0);


-- StarterGui.Shadow.main.side.tabs.utils.ImageLabel
G2L["10"] = Instance.new("ImageLabel", G2L["e"]);
G2L["10"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["10"]["BorderSizePixel"] = 0;
G2L["10"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["10"]["ImageTransparency"] = 0.5;
G2L["10"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["10"]["Image"] = ic("wrench", [[rbxassetid://10747383470]]); -- Lucide wrench
G2L["10"]["Size"] = UDim2.new(0.8, 0, 0.8, 0);
G2L["10"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["10"]["BackgroundTransparency"] = 1;
G2L["10"]["Position"] = UDim2.new(0.2, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows
G2L["11"] = Instance.new("CanvasGroup", G2L["3"]);
G2L["11"]["BorderSizePixel"] = 0;
G2L["11"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["11"]["Size"] = UDim2.new(0.891, 0, 1, 0);
G2L["11"]["Position"] = UDim2.new(0.10863, 0, 0, 0);
G2L["11"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["11"]["Name"] = [[windows]];
G2L["11"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.windows.pages
G2L["12"] = Instance.new("LocalScript", G2L["11"]);
G2L["12"]["Name"] = [[pages]];


-- StarterGui.Shadow.main.windows.home
G2L["13"] = Instance.new("Frame", G2L["11"]);
G2L["13"]["BorderSizePixel"] = 0;
G2L["13"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["13"]["Size"] = UDim2.new(1, 0, 1, 0);
G2L["13"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["13"]["Name"] = [[home]];
G2L["13"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.windows.home.profile
G2L["14"] = Instance.new("CanvasGroup", G2L["13"]);
G2L["14"]["BorderSizePixel"] = 0;
G2L["14"]["BackgroundColor3"] = Color3.fromRGB(16, 16, 20);
G2L["14"]["Size"] = UDim2.new(0.44457, 0, 0.12224, 0);
G2L["14"]["Position"] = UDim2.new(0.04364, 0, 0.03842, 0);
G2L["14"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["14"]["Name"] = [[profile]];
G2L["14"]["BackgroundTransparency"] = 0.8;


-- StarterGui.Shadow.main.windows.home.profile.UICorner
G2L["15"] = Instance.new("UICorner", G2L["14"]);
G2L["15"]["CornerRadius"] = UDim.new(0.4, 0);


-- StarterGui.Shadow.main.windows.home.profile.avatar
G2L["16"] = Instance.new("ImageLabel", G2L["14"]);
G2L["16"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["16"]["BorderSizePixel"] = 0;
G2L["16"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["16"]["Size"] = UDim2.new(0.6, 0, 0.6, 0);
G2L["16"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["16"]["BackgroundTransparency"] = 1;
G2L["16"]["Name"] = [[avatar]];
G2L["16"]["Position"] = UDim2.new(0.05, 0, 0.2, 0);


-- StarterGui.Shadow.main.windows.home.profile.avatar.UICorner
G2L["17"] = Instance.new("UICorner", G2L["16"]);
G2L["17"]["CornerRadius"] = UDim.new(1, 0);


-- StarterGui.Shadow.main.windows.home.profile.avatar.UIStroke
G2L["18"] = Instance.new("UIStroke", G2L["16"]);
G2L["18"]["Transparency"] = 0.5;
G2L["18"]["Color"] = Color3.fromRGB(255, 255, 255);
G2L["18"]["ApplyStrokeMode"] = Enum.ApplyStrokeMode.Border;


-- StarterGui.Shadow.main.windows.home.profile.avatar.UIStroke.UIGradient
G2L["19"] = Instance.new("UIGradient", G2L["18"]);
G2L["19"]["Transparency"] = NumberSequence.new{NumberSequenceKeypoint.new(0.000, 0.5),NumberSequenceKeypoint.new(1.000, 0.5)};
G2L["19"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 111, 181)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(191, 201, 255))};


-- StarterGui.Shadow.main.windows.home.profile.playername
G2L["1a"] = Instance.new("TextLabel", G2L["14"]);
G2L["1a"]["TextWrapped"] = true;
G2L["1a"]["BorderSizePixel"] = 0;
G2L["1a"]["TextSize"] = 14;
G2L["1a"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["1a"]["TextTransparency"] = 0.2;
G2L["1a"]["TextScaled"] = true;
G2L["1a"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["1a"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.SemiBold, Enum.FontStyle.Normal);
G2L["1a"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["1a"]["BackgroundTransparency"] = 1;
G2L["1a"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["1a"]["Size"] = UDim2.new(0.68753, 0, 0.4, 0);
G2L["1a"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["1a"]["Text"] = [[Player]];
G2L["1a"]["Name"] = [[playername]];
G2L["1a"]["Position"] = UDim2.new(0.51537, 0, 0.60362, 0);


-- StarterGui.Shadow.main.windows.home.profile.welcum
G2L["1b"] = Instance.new("TextLabel", G2L["14"]);
G2L["1b"]["TextWrapped"] = true;
G2L["1b"]["BorderSizePixel"] = 0;
G2L["1b"]["TextSize"] = 14;
G2L["1b"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["1b"]["TextTransparency"] = 0.3;
G2L["1b"]["TextScaled"] = true;
G2L["1b"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["1b"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["1b"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["1b"]["BackgroundTransparency"] = 1;
G2L["1b"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["1b"]["Size"] = UDim2.new(0.54867, 0, 0.2, 0);
G2L["1b"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["1b"]["Text"] = [[Welcome,]];
G2L["1b"]["Name"] = [[welcum]];
G2L["1b"]["Position"] = UDim2.new(0.4457, 0, 0.33772, 0);


-- StarterGui.Shadow.main.windows.home.profile.UIGradient
G2L["1c"] = Instance.new("UIGradient", G2L["14"]);
G2L["1c"]["Rotation"] = 53;
G2L["1c"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(130, 130, 130))};


-- StarterGui.Shadow.main.windows.home.profile.UIStroke
G2L["1d"] = Instance.new("UIStroke", G2L["14"]);
G2L["1d"]["Transparency"] = 0.8;
G2L["1d"]["Color"] = Color3.fromRGB(255, 255, 255);
G2L["1d"]["ApplyStrokeMode"] = Enum.ApplyStrokeMode.Border;
pcall(function() G2L["1d"]["BorderStrokePosition"] = Enum.BorderStrokePosition.Inner end)


-- StarterGui.Shadow.main.windows.home.profile.UIStroke.UIGradient
G2L["1e"] = Instance.new("UIGradient", G2L["1d"]);
G2L["1e"]["Rotation"] = -106;
G2L["1e"]["Transparency"] = NumberSequence.new{NumberSequenceKeypoint.new(0.000, 0.6),NumberSequenceKeypoint.new(1.000, 0.6)};
G2L["1e"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(87, 87, 87))};


-- StarterGui.Shadow.main.windows.home.profile.decor
G2L["1f"] = Instance.new("ImageLabel", G2L["14"]);
G2L["1f"]["BorderSizePixel"] = 0;
G2L["1f"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["1f"]["ImageTransparency"] = 0.93;
G2L["1f"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["1f"]["Image"] = [[rbxassetid://96722461967569]];
G2L["1f"]["Size"] = UDim2.new(1.05, 0, 1, 0);
G2L["1f"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["1f"]["BackgroundTransparency"] = 1;
G2L["1f"]["Name"] = [[decor]];
G2L["1f"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.home.clog
G2L["20"] = Instance.new("CanvasGroup", G2L["13"]);
G2L["20"]["BorderSizePixel"] = 0;
G2L["20"]["BackgroundColor3"] = Color3.fromRGB(16, 16, 20);
G2L["20"]["Size"] = UDim2.new(0.44457, 0, 0.55752, 0);
G2L["20"]["Position"] = UDim2.new(0.04364, 0, 0.19908, 0);
G2L["20"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["20"]["Name"] = [[clog]];
G2L["20"]["BackgroundTransparency"] = 0.8;


-- StarterGui.Shadow.main.windows.home.clog.UICorner
G2L["21"] = Instance.new("UICorner", G2L["20"]);
G2L["21"]["CornerRadius"] = UDim.new(0.08, 0);


-- StarterGui.Shadow.main.windows.home.clog.ImageLabel
G2L["22"] = Instance.new("ImageLabel", G2L["20"]);
G2L["22"]["SizeConstraint"] = Enum.SizeConstraint.RelativeXX;
G2L["22"]["BorderSizePixel"] = 0;
G2L["22"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["22"]["ImageTransparency"] = 0.4;
G2L["22"]["Image"] = [[]];
G2L["22"]["ImageTransparency"] = 1;
G2L["22"]["Size"] = UDim2.new(0.06, 0, 0.06, 0);
G2L["22"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["22"]["BackgroundTransparency"] = 1;
G2L["22"]["Position"] = UDim2.new(0.887, 0, 0.07, 0);


-- StarterGui.Shadow.main.windows.home.clog.title
G2L["23"] = Instance.new("TextLabel", G2L["20"]);
G2L["23"]["TextWrapped"] = true;
G2L["23"]["BorderSizePixel"] = 0;
G2L["23"]["TextSize"] = 14;
G2L["23"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["23"]["TextTransparency"] = 0.3;
G2L["23"]["TextScaled"] = true;
G2L["23"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["23"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["23"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["23"]["BackgroundTransparency"] = 1;
G2L["23"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["23"]["Size"] = UDim2.new(0.688, 0, 0.07, 0);
G2L["23"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["23"]["Text"] = [[ChangeLog]];
G2L["23"]["Name"] = [[title]];
G2L["23"]["Position"] = UDim2.new(0.42, 0, 0.101, 0);


-- StarterGui.Shadow.main.windows.home.clog.clogs
G2L["24"] = Instance.new("ScrollingFrame", G2L["20"]);
G2L["24"]["Active"] = true;
G2L["24"]["BorderSizePixel"] = 0;
G2L["24"]["CanvasSize"] = UDim2.new(0, 0, 1, 0);
G2L["24"]["Name"] = [[clogs]];
G2L["24"]["ScrollBarImageTransparency"] = 0.7;
G2L["24"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["24"]["VerticalScrollBarPosition"] = Enum.VerticalScrollBarPosition.Left;
G2L["24"]["AutomaticCanvasSize"] = Enum.AutomaticSize.Y;
G2L["24"]["Size"] = UDim2.new(0.87375, 0, 0.79069, 0);
G2L["24"]["Position"] = UDim2.new(0.07576, 0, 0.20673, 0);
G2L["24"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["24"]["ScrollBarThickness"] = 5;
G2L["24"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.windows.home.clog.clogs.announce
G2L["25"] = Instance.new("LocalScript", G2L["24"]);
G2L["25"]["Name"] = [[announce]];


-- StarterGui.Shadow.main.windows.home.clog.clogs.UIListLayout
G2L["26"] = Instance.new("UIListLayout", G2L["24"]);
G2L["26"]["HorizontalAlignment"] = Enum.HorizontalAlignment.Right;
G2L["26"]["Padding"] = UDim.new(0.025, 0);


-- StarterGui.Shadow.main.windows.home.clog.UIStroke
G2L["27"] = Instance.new("UIStroke", G2L["20"]);
G2L["27"]["Color"] = Color3.fromRGB(255, 255, 255);
G2L["27"]["ApplyStrokeMode"] = Enum.ApplyStrokeMode.Border;
pcall(function() G2L["27"]["BorderStrokePosition"] = Enum.BorderStrokePosition.Inner end)


-- StarterGui.Shadow.main.windows.home.clog.UIStroke.UIGradient
G2L["28"] = Instance.new("UIGradient", G2L["27"]);
G2L["28"]["Rotation"] = -106;
G2L["28"]["Transparency"] = NumberSequence.new{NumberSequenceKeypoint.new(0.000, 0.9),NumberSequenceKeypoint.new(1.000, 0.9)};
G2L["28"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(87, 87, 87))};


-- StarterGui.Shadow.main.windows.home.clog.UIGradient
G2L["29"] = Instance.new("UIGradient", G2L["20"]);
G2L["29"]["Rotation"] = 53;
G2L["29"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(130, 130, 130))};


-- StarterGui.Shadow.main.windows.home.clog.decor
G2L["2a"] = Instance.new("ImageLabel", G2L["20"]);
G2L["2a"]["ZIndex"] = 0;
G2L["2a"]["BorderSizePixel"] = 0;
G2L["2a"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["2a"]["ImageTransparency"] = 0.93;
G2L["2a"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["2a"]["Image"] = [[rbxassetid://96722461967569]];
G2L["2a"]["Size"] = UDim2.new(1.05, 0, 1, 0);
G2L["2a"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["2a"]["BackgroundTransparency"] = 1;
G2L["2a"]["Name"] = [[decor]];
G2L["2a"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.home.disc
G2L["2b"] = Instance.new("CanvasGroup", G2L["13"]);
G2L["2b"]["BorderSizePixel"] = 0;
G2L["2b"]["BackgroundColor3"] = Color3.fromRGB(16, 16, 20);
G2L["2b"]["Size"] = UDim2.new(0.44457, 0, 0.16221, 0);
G2L["2b"]["Position"] = UDim2.new(0.04364, 0, 0.80053, 0);
G2L["2b"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["2b"]["Name"] = [[disc]];
G2L["2b"]["BackgroundTransparency"] = 0.8;


-- StarterGui.Shadow.main.windows.home.disc.UICorner
G2L["2c"] = Instance.new("UICorner", G2L["2b"]);
G2L["2c"]["CornerRadius"] = UDim.new(0.35, 0);


-- StarterGui.Shadow.main.windows.home.disc.ImageLabel
G2L["2d"] = Instance.new("ImageLabel", G2L["2b"]);
G2L["2d"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["2d"]["BorderSizePixel"] = 0;
G2L["2d"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["2d"]["ImageTransparency"] = 0;
G2L["2d"]["AnchorPoint"] = Vector2.new(0, 0.5);
applyLogo(G2L["2d"])
G2L["2d"]["Size"] = UDim2.new(0.55, 0, 0.55, 0);
G2L["2d"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["2d"]["BackgroundTransparency"] = 1;
G2L["2d"]["Position"] = UDim2.new(0.06, 0, 0.5, 0);
G2L["2d"]["ScaleType"] = Enum.ScaleType.Fit;


-- StarterGui.Shadow.main.windows.home.disc.ImageLabel.UIScale
G2L["2e"] = Instance.new("UIScale", G2L["2d"]);
G2L["2e"]["Scale"] = 0.98;


-- StarterGui.Shadow.main.windows.home.disc.invite
G2L["2f"] = Instance.new("TextLabel", G2L["2b"]);
G2L["2f"]["TextWrapped"] = true;
G2L["2f"]["BorderSizePixel"] = 0;
G2L["2f"]["TextSize"] = 14;
G2L["2f"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["2f"]["TextTransparency"] = 0.4;
G2L["2f"]["TextScaled"] = true;
G2L["2f"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["2f"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Heavy, Enum.FontStyle.Normal);
G2L["2f"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["2f"]["BackgroundTransparency"] = 1;
G2L["2f"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["2f"]["Size"] = UDim2.new(0.688, 0, 0.285, 0);
G2L["2f"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["2f"]["Text"] = [[.gg/EXrwmjYcU]];
G2L["2f"]["Name"] = [[invite]];
G2L["2f"]["Position"] = UDim2.new(0.55684, 0, 0.60723, 0);


-- StarterGui.Shadow.main.windows.home.disc.joinus
G2L["30"] = Instance.new("TextLabel", G2L["2b"]);
G2L["30"]["TextWrapped"] = true;
G2L["30"]["BorderSizePixel"] = 0;
G2L["30"]["TextSize"] = 14;
G2L["30"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["30"]["TextTransparency"] = 0.3;
G2L["30"]["TextScaled"] = true;
G2L["30"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["30"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["30"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["30"]["BackgroundTransparency"] = 1;
G2L["30"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["30"]["Size"] = UDim2.new(0.688, 0, 0.25, 0);
G2L["30"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["30"]["Text"] = [[Join us!]];
G2L["30"]["Name"] = [[joinus]];
G2L["30"]["Position"] = UDim2.new(0.55684, 0, 0.37919, 0);


-- StarterGui.Shadow.main.windows.home.disc.UIGradient
G2L["31"] = Instance.new("UIGradient", G2L["2b"]);
G2L["31"]["Rotation"] = 53;
G2L["31"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(130, 130, 130))};


-- StarterGui.Shadow.main.windows.home.disc.UIStroke
G2L["32"] = Instance.new("UIStroke", G2L["2b"]);
G2L["32"]["Transparency"] = 0.5;
G2L["32"]["Color"] = Color3.fromRGB(255, 255, 255);
G2L["32"]["ApplyStrokeMode"] = Enum.ApplyStrokeMode.Border;
pcall(function() G2L["32"]["BorderStrokePosition"] = Enum.BorderStrokePosition.Inner end)


-- StarterGui.Shadow.main.windows.home.disc.UIStroke.UIGradient
G2L["33"] = Instance.new("UIGradient", G2L["32"]);
G2L["33"]["Rotation"] = -106;
G2L["33"]["Transparency"] = NumberSequence.new{NumberSequenceKeypoint.new(0.000, 0.6),NumberSequenceKeypoint.new(1.000, 0.6)};
G2L["33"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(87, 87, 87))};


-- StarterGui.Shadow.main.windows.home.disc.decor
G2L["34"] = Instance.new("ImageLabel", G2L["2b"]);
G2L["34"]["BorderSizePixel"] = 0;
G2L["34"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["34"]["ImageTransparency"] = 0.93;
G2L["34"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["34"]["Image"] = [[rbxassetid://96722461967569]];
G2L["34"]["Size"] = UDim2.new(1.05, 0, 1, 0);
G2L["34"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["34"]["BackgroundTransparency"] = 1;
G2L["34"]["Name"] = [[decor]];
G2L["34"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.home.game
G2L["35"] = Instance.new("CanvasGroup", G2L["13"]);
G2L["35"]["BorderSizePixel"] = 0;
G2L["35"]["BackgroundColor3"] = Color3.fromRGB(16, 16, 20);
G2L["35"]["Size"] = UDim2.new(0.44573, 0, 0.92433, 0);
G2L["35"]["Position"] = UDim2.new(0.51734, 0, 0.03842, 0);
G2L["35"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["35"]["Name"] = [[game]];
G2L["35"]["BackgroundTransparency"] = 0.8;


-- StarterGui.Shadow.main.windows.home.game.UICorner
G2L["36"] = Instance.new("UICorner", G2L["35"]);
G2L["36"]["CornerRadius"] = UDim.new(0.06, 0);


-- StarterGui.Shadow.main.windows.home.game.title
G2L["37"] = Instance.new("TextLabel", G2L["35"]);
G2L["37"]["TextWrapped"] = true;
G2L["37"]["BorderSizePixel"] = 0;
G2L["37"]["TextSize"] = 14;
G2L["37"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["37"]["TextTransparency"] = 0.3;
G2L["37"]["TextScaled"] = true;
G2L["37"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["37"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["37"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["37"]["BackgroundTransparency"] = 1;
G2L["37"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["37"]["Size"] = UDim2.new(0.688, 0, 0.044, 0);
G2L["37"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["37"]["Text"] = [[This Game]];
G2L["37"]["Name"] = [[title]];
G2L["37"]["Position"] = UDim2.new(0.43079, 0, 0.06355, 0);


-- StarterGui.Shadow.main.windows.home.game.icon
G2L["38"] = Instance.new("ImageLabel", G2L["35"]);
G2L["38"]["BorderSizePixel"] = 0;
G2L["38"]["ScaleType"] = Enum.ScaleType.Crop;
G2L["38"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["38"]["Image"] = [[]];
G2L["38"]["ImageTransparency"] = 0.15;
G2L["38"]["Size"] = UDim2.new(0.72622, 0, 0.28428, 0);
G2L["38"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["38"]["BackgroundTransparency"] = 1;
G2L["38"]["Name"] = [[icon]];
G2L["38"]["Position"] = UDim2.new(0.04858, 0, 0.13225, 0);


-- StarterGui.Shadow.main.windows.home.game.icon.UICorner
G2L["39"] = Instance.new("UICorner", G2L["38"]);
G2L["39"]["CornerRadius"] = UDim.new(0.15, 0);


-- StarterGui.Shadow.main.windows.home.game.gamename
G2L["3a"] = Instance.new("TextLabel", G2L["35"]);
G2L["3a"]["TextWrapped"] = true;
G2L["3a"]["BorderSizePixel"] = 0;
G2L["3a"]["TextSize"] = 14;
G2L["3a"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["3a"]["TextTransparency"] = 0.15;
G2L["3a"]["TextScaled"] = true;
G2L["3a"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["3a"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["3a"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["3a"]["BackgroundTransparency"] = 1;
G2L["3a"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["3a"]["Size"] = UDim2.new(0.88802, 0, 0.044, 0);
G2L["3a"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["3a"]["Text"] = [[[EVENT] Lay on femboy's lap]];
G2L["3a"]["Name"] = [[gamename]];
G2L["3a"]["Position"] = UDim2.new(0.49259, 0, 0.45978, 0);


-- StarterGui.Shadow.main.windows.home.game.creator
G2L["3b"] = Instance.new("TextLabel", G2L["35"]);
G2L["3b"]["TextWrapped"] = true;
G2L["3b"]["BorderSizePixel"] = 0;
G2L["3b"]["TextSize"] = 14;
G2L["3b"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["3b"]["TextTransparency"] = 0.3;
G2L["3b"]["TextScaled"] = true;
G2L["3b"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["3b"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.SemiBold, Enum.FontStyle.Normal);
G2L["3b"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["3b"]["BackgroundTransparency"] = 1;
G2L["3b"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["3b"]["Size"] = UDim2.new(0.888, 0, 0.035, 0);
G2L["3b"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["3b"]["Text"] = [[By X4V]];
G2L["3b"]["Name"] = [[creator]];
G2L["3b"]["Position"] = UDim2.new(0.49259, 0, 0.5089, 0);


-- StarterGui.Shadow.main.windows.home.game.rejoin
G2L["3c"] = Instance.new("ImageButton", G2L["35"]);
G2L["3c"]["SizeConstraint"] = Enum.SizeConstraint.RelativeXX;
G2L["3c"]["BorderSizePixel"] = 0;
G2L["3c"]["ImageTransparency"] = 0.5;
G2L["3c"]["BackgroundTransparency"] = 1;
G2L["3c"]["BackgroundColor3"] = Color3.fromRGB(86, 171, 255);
G2L["3c"]["ImageColor3"] = Color3.fromRGB(86, 171, 255);
G2L["3c"]["Image"] = [[rbxassetid://116231615411840]];
G2L["3c"]["Size"] = UDim2.new(0.1, 0, 0.1, 0);
G2L["3c"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["3c"]["Name"] = [[rejoin]];
G2L["3c"]["Position"] = UDim2.new(0.8366, 0, 0.13225, 0);
G2L['3c'].MouseButton1Click:Connect(function()
game:GetService("TeleportService"):Teleport(game.PlaceId, game.Players.LocalPlayer)end)

-- StarterGui.Shadow.main.windows.home.game.rejoin.UICorner
G2L["3d"] = Instance.new("UICorner", G2L["3c"]);
G2L["3d"]["CornerRadius"] = UDim.new(1, 0);


-- StarterGui.Shadow.main.windows.home.game.rejoin.ImageLabel
G2L["3e"] = Instance.new("ImageLabel", G2L["3c"]);
G2L["3e"]["BorderSizePixel"] = 0;
G2L["3e"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["3e"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["3e"]["Image"] = ic("refresh-cw", [[rbxassetid://10734933222]]); -- Lucide refresh-cw
G2L["3e"]["Size"] = UDim2.new(0.5, 0, 0.5, 0);
G2L["3e"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["3e"]["BackgroundTransparency"] = 1;
G2L["3e"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.home.game.shop
G2L["3f"] = Instance.new("ImageButton", G2L["35"]);
G2L["3f"]["SizeConstraint"] = Enum.SizeConstraint.RelativeXX;
G2L["3f"]["BorderSizePixel"] = 0;
G2L["3f"]["ImageTransparency"] = 0.4;
G2L["3f"]["BackgroundTransparency"] = 1;
G2L["3f"]["BackgroundColor3"] = Color3.fromRGB(255, 225, 131);
G2L["3f"]["ImageColor3"] = Color3.fromRGB(255, 255, 128);
G2L["3f"]["Image"] = [[rbxassetid://116231615411840]];
G2L["3f"]["Size"] = UDim2.new(0.1, 0, 0.1, 0);
G2L["3f"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["3f"]["Name"] = [[shop]];
G2L["3f"]["Position"] = UDim2.new(0.8366, 0, 0.23806, 0);
G2L['3f'].MouseButton1Click:Connect(function()
	task.spawn(function()
		local servers, token = {}, nil
		local pages = 0
		while pages < 5 do
			pages = pages + 1
			local url = "https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Desc&limit=100&excludeFullGames=true"..(token and ("&cursor="..token) or "")
			local ok, body = pcall(httpjson, url)
			if not ok or type(body) ~= "table" then break end
			for _, v in next, body.data or {} do
				if v.playing < v.maxPlayers and v.id ~= game.JobId then
					servers[#servers + 1] = v.id
				end
			end
			token = body.nextPageCursor
			if not token then break end
		end
		if #servers > 0 then
			game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], game.Players.LocalPlayer)
		else
			warn("[Shadow] No other servers found")
		end
	end)
end)

-- StarterGui.Shadow.main.windows.home.game.shop.UICorner
G2L["40"] = Instance.new("UICorner", G2L["3f"]);
G2L["40"]["CornerRadius"] = UDim.new(1, 0);


-- StarterGui.Shadow.main.windows.home.game.shop.ImageLabel
G2L["41"] = Instance.new("ImageLabel", G2L["3f"]);
G2L["41"]["BorderSizePixel"] = 0;
G2L["41"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["41"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["41"]["Image"] = ic("arrow-left-right", [[rbxassetid://10709768019]]); -- Lucide arrow-left-right
G2L["41"]["Size"] = UDim2.new(0.5, 0, 0.5, 0);
G2L["41"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["41"]["BackgroundTransparency"] = 1;
G2L["41"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.home.game.leave
G2L["42"] = Instance.new("ImageButton", G2L["35"]);
G2L["42"]["SizeConstraint"] = Enum.SizeConstraint.RelativeXX;
G2L["42"]["BorderSizePixel"] = 0;
G2L["42"]["ImageTransparency"] = 0.5;
G2L["42"]["BackgroundTransparency"] = 1;
G2L["42"]["BackgroundColor3"] = Color3.fromRGB(20, 20, 24);
G2L["42"]["ImageColor3"] = Color3.fromRGB(20, 20, 24);
G2L["42"]["Image"] = [[rbxassetid://116231615411840]];
G2L["42"]["Size"] = UDim2.new(0.1, 0, 0.1, 0);
G2L["42"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["42"]["Name"] = [[leave]];
G2L["42"]["Position"] = UDim2.new(0.8366, 0, 0.34386, 0);
G2L['42'].MouseButton1Click:Connect(function()
	game:Shutdown()
end)

-- StarterGui.Shadow.main.windows.home.game.leave.UICorner
G2L["43"] = Instance.new("UICorner", G2L["42"]);
G2L["43"]["CornerRadius"] = UDim.new(1, 0);


-- StarterGui.Shadow.main.windows.home.game.leave.ImageLabel
G2L["44"] = Instance.new("ImageLabel", G2L["42"]);
G2L["44"]["BorderSizePixel"] = 0;
G2L["44"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["44"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["44"]["Image"] = ic("log-out", [[rbxassetid://10723434906]]); -- Lucide log-out
G2L["44"]["Size"] = UDim2.new(0.5, 0, 0.5, 0);
G2L["44"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["44"]["BackgroundTransparency"] = 1;
G2L["44"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.home.game.leave.UIScale
G2L["45"] = Instance.new("UIScale", G2L["42"]);



-- StarterGui.Shadow.main.windows.home.game.recscriptstext
G2L["46"] = Instance.new("TextLabel", G2L["35"]);
G2L["46"]["TextWrapped"] = true;
G2L["46"]["BorderSizePixel"] = 0;
G2L["46"]["TextSize"] = 14;
G2L["46"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["46"]["TextTransparency"] = 0.3;
G2L["46"]["TextScaled"] = true;
G2L["46"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["46"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.SemiBold, Enum.FontStyle.Normal);
G2L["46"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["46"]["BackgroundTransparency"] = 1;
G2L["46"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["46"]["Size"] = UDim2.new(0.888, 0, 0.035, 0);
G2L["46"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["46"]["Text"] = [[Recommended Scripts]];
G2L["46"]["Name"] = [[recscriptstext]];
G2L["46"]["Position"] = UDim2.new(0.49966, 0, 0.69642, 0);


-- StarterGui.Shadow.main.windows.home.game.recscripts
G2L["47"] = Instance.new("ScrollingFrame", G2L["35"]);
G2L["47"]["Active"] = true;
G2L["47"]["BorderSizePixel"] = 0;
G2L["47"]["CanvasSize"] = UDim2.new(0, 2, 0, 0);
G2L["47"]["Name"] = [[recscripts]];
G2L["47"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["47"]["AutomaticCanvasSize"] = Enum.AutomaticSize.X;
G2L["47"]["Size"] = UDim2.new(0.95407, 0, 0.21598, 0);
G2L["47"]["ScrollBarImageColor3"] = Color3.fromRGB(0, 0, 0);
G2L["47"]["Position"] = UDim2.new(0.04593, 0, 0.74003, 0);
G2L["47"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["47"]["ScrollBarThickness"] = 0;
G2L["47"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.windows.home.game.recscripts.UIListLayout
G2L["48"] = Instance.new("UIListLayout", G2L["47"]);
G2L["48"]["Padding"] = UDim.new(0.02, 0);
G2L["48"]["FillDirection"] = Enum.FillDirection.Horizontal;


-- StarterGui.Shadow.main.windows.home.game.UIGradient
G2L["49"] = Instance.new("UIGradient", G2L["35"]);
G2L["49"]["Rotation"] = 53;
G2L["49"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(130, 130, 130))};


-- StarterGui.Shadow.main.windows.home.game.UIStroke
G2L["4a"] = Instance.new("UIStroke", G2L["35"]);
G2L["4a"]["Transparency"] = 0.5;
G2L["4a"]["Color"] = Color3.fromRGB(255, 255, 255);
G2L["4a"]["ApplyStrokeMode"] = Enum.ApplyStrokeMode.Border;
pcall(function() G2L["4a"]["BorderStrokePosition"] = Enum.BorderStrokePosition.Inner end)


-- StarterGui.Shadow.main.windows.home.game.UIStroke.UIGradient
G2L["4b"] = Instance.new("UIGradient", G2L["4a"]);
G2L["4b"]["Rotation"] = -106;
G2L["4b"]["Transparency"] = NumberSequence.new{NumberSequenceKeypoint.new(0.000, 0.6),NumberSequenceKeypoint.new(1.000, 0.6)};
G2L["4b"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(87, 87, 87))};


-- StarterGui.Shadow.main.windows.home.game.decor
G2L["4c"] = Instance.new("ImageLabel", G2L["35"]);
G2L["4c"]["BorderSizePixel"] = 0;
G2L["4c"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["4c"]["ImageTransparency"] = 0.93;
G2L["4c"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["4c"]["Image"] = [[rbxassetid://96722461967569]];
G2L["4c"]["Size"] = UDim2.new(1.05, 0, 1, 0);
G2L["4c"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["4c"]["BackgroundTransparency"] = 1;
G2L["4c"]["Name"] = [[decor]];
G2L["4c"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.editor
G2L["4d"] = Instance.new("Frame", G2L["11"]);
G2L["4d"]["Visible"] = false;
G2L["4d"]["BorderSizePixel"] = 0;
G2L["4d"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["4d"]["Size"] = UDim2.new(1, 0, 1, 0);
G2L["4d"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["4d"]["Name"] = [[editor]];
G2L["4d"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.windows.editor.saved
G2L["4e"] = Instance.new("CanvasGroup", G2L["4d"]);
G2L["4e"]["BorderSizePixel"] = 0;
G2L["4e"]["BackgroundColor3"] = Color3.fromRGB(16, 16, 20);
G2L["4e"]["Size"] = UDim2.new(0.30163, 0, 0.94221, 0);
G2L["4e"]["Position"] = UDim2.new(0.69837, 0, 0.01393, 0);
G2L["4e"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["4e"]["Name"] = [[saved]];
G2L["4e"]["BackgroundTransparency"] = 0.8;


-- StarterGui.Shadow.main.windows.editor.saved.UICorner
G2L["4f"] = Instance.new("UICorner", G2L["4e"]);
G2L["4f"]["CornerRadius"] = UDim.new(0.08, 0);


-- StarterGui.Shadow.main.windows.editor.saved.title
G2L["50"] = Instance.new("TextLabel", G2L["4e"]);
G2L["50"]["TextWrapped"] = true;
G2L["50"]["BorderSizePixel"] = 0;
G2L["50"]["TextSize"] = 14;
G2L["50"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["50"]["TextTransparency"] = 0.3;
G2L["50"]["TextScaled"] = true;
G2L["50"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["50"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["50"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["50"]["BackgroundTransparency"] = 1;
G2L["50"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["50"]["Size"] = UDim2.new(0.688, 0, 0.06183, 0);
G2L["50"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["50"]["Text"] = [[Saved]];
G2L["50"]["Name"] = [[title]];
G2L["50"]["Position"] = UDim2.new(0.43031, 0, 0.07142, 0);


-- StarterGui.Shadow.main.windows.editor.saved.savedscripts
G2L["51"] = Instance.new("ScrollingFrame", G2L["4e"]);
G2L["51"]["Active"] = true;
G2L["51"]["BorderSizePixel"] = 0;
G2L["51"]["Name"] = [[savedscripts]];
G2L["51"]["ScrollBarImageTransparency"] = 0.7;
G2L["51"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["51"]["VerticalScrollBarPosition"] = Enum.VerticalScrollBarPosition.Left;
G2L["51"]["Size"] = UDim2.new(0.831, 0, 0.86278, 0);
G2L["51"]["Position"] = UDim2.new(0.07576, 0, 0.13722, 0);
G2L["51"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["51"]["ScrollBarThickness"] = 5;
G2L["51"]["BackgroundTransparency"] = 1;
G2L['51'].VerticalScrollBarPosition=Enum.VerticalScrollBarPosition.Right

-- StarterGui.Shadow.main.windows.editor.saved.savedscripts.UIListLayout
G2L["52"] = Instance.new("UIListLayout", G2L["51"]);
G2L["52"]["Padding"] = UDim.new(0.05, 0);


-- StarterGui.Shadow.main.windows.editor.saved.cloud
G2L["53"] = Instance.new("TextButton", G2L["4e"]);
G2L["53"]["BorderSizePixel"] = 0;
G2L["53"]["TextTransparency"] = 1;
G2L["53"]["TextSize"] = 14;
G2L["53"]["TextColor3"] = Color3.fromRGB(0, 0, 0);
G2L["53"]["BackgroundColor3"] = Color3.fromRGB(0, 0, 0);
G2L["53"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["53"]["BackgroundTransparency"] = 0.8;
G2L["53"]["Size"] = UDim2.new(0.45054, 0, 0.06551, 0);
G2L["53"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["53"]["Name"] = [[cloud]];
G2L["53"]["Position"] = UDim2.new(0.48113, 0, 0.03824, 0);


-- StarterGui.Shadow.main.windows.editor.saved.cloud.UICorner
G2L["54"] = Instance.new("UICorner", G2L["53"]);
G2L["54"]["CornerRadius"] = UDim.new(0.4, 0);


-- StarterGui.Shadow.main.windows.editor.saved.cloud.TextLabel
G2L["55"] = Instance.new("TextLabel", G2L["53"]);
G2L["55"]["TextWrapped"] = true;
G2L["55"]["BorderSizePixel"] = 0;
G2L["55"]["TextSize"] = 14;
G2L["55"]["TextTransparency"] = 0.5;
G2L["55"]["TextScaled"] = true;
G2L["55"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["55"]["FontFace"] = Font.new([[rbxasset://fonts/families/Ubuntu.json]], Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["55"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["55"]["BackgroundTransparency"] = 1;
G2L["55"]["AnchorPoint"] = Vector2.new(0, 0.5);
G2L["55"]["Size"] = UDim2.new(0.703, 0, 0.45, 0);
G2L["55"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["55"]["Text"] = [[Cloud Scripts]];
G2L["55"]["Position"] = UDim2.new(0.21714, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.editor.saved.cloud.ImageLabel
G2L["56"] = Instance.new("ImageLabel", G2L["53"]);
G2L["56"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["56"]["BorderSizePixel"] = 0;
G2L["56"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["56"]["ImageTransparency"] = 0.8;
G2L["56"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["56"]["Image"] = ic("cloud", [[rbxassetid://10709806740]]); -- Lucide cloud
G2L["56"]["Size"] = UDim2.new(0.6, 0, 0.6, 0);
G2L["56"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["56"]["BackgroundTransparency"] = 1;
G2L["56"]["Position"] = UDim2.new(0.15, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.editor.saved.UIGradient
G2L["57"] = Instance.new("UIGradient", G2L["4e"]);
G2L["57"]["Rotation"] = 53;
G2L["57"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(130, 130, 130))};


-- StarterGui.Shadow.main.windows.editor.saved.UIStroke
G2L["58"] = Instance.new("UIStroke", G2L["4e"]);
G2L["58"]["Transparency"] = 0.5;
G2L["58"]["Color"] = Color3.fromRGB(255, 255, 255);
G2L["58"]["ApplyStrokeMode"] = Enum.ApplyStrokeMode.Border;
pcall(function() G2L["58"]["BorderStrokePosition"] = Enum.BorderStrokePosition.Inner end)


-- StarterGui.Shadow.main.windows.editor.saved.UIStroke.UIGradient
G2L["59"] = Instance.new("UIGradient", G2L["58"]);
G2L["59"]["Rotation"] = -106;
G2L["59"]["Transparency"] = NumberSequence.new{NumberSequenceKeypoint.new(0.000, 0.6),NumberSequenceKeypoint.new(1.000, 0.6)};
G2L["59"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(87, 87, 87))};


-- StarterGui.Shadow.main.windows.editor.saved.decor
G2L["5a"] = Instance.new("ImageLabel", G2L["4e"]);
G2L["5a"]["BorderSizePixel"] = 0;
G2L["5a"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["5a"]["ImageTransparency"] = 0.93;
G2L["5a"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["5a"]["Image"] = [[rbxassetid://96722461967569]];
G2L["5a"]["Size"] = UDim2.new(1.05, 0, 1, 0);
G2L["5a"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["5a"]["BackgroundTransparency"] = 1;
G2L["5a"]["Name"] = [[decor]];
G2L["5a"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.editor.exec
G2L["5b"] = Instance.new("CanvasGroup", G2L["4d"]);
G2L["5b"]["BorderSizePixel"] = 0;
G2L["5b"]["BackgroundColor3"] = Color3.fromRGB(12, 12, 15); -- Monaco dark
G2L["5b"]["Size"] = UDim2.new(0.64437, 0, 0.94221, 0);
G2L["5b"]["Position"] = UDim2.new(0.04211, 0, 0.01393, 0);
G2L["5b"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["5b"]["Name"] = [[exec]];
G2L["5b"]["BackgroundTransparency"] = 0.25;


-- StarterGui.Shadow.main.windows.editor.exec.UICorner
G2L["5c"] = Instance.new("UICorner", G2L["5b"]);
G2L["5c"]["CornerRadius"] = UDim.new(0.055, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act
G2L["5d"] = Instance.new("CanvasGroup", G2L["5b"]);
G2L["5d"]["ZIndex"] = 3;
G2L["5d"]["BorderSizePixel"] = 0;
G2L["5d"]["BackgroundColor3"] = Color3.fromRGB(0, 0, 0);
G2L["5d"]["Size"] = UDim2.new(0.65421, 0, 0.09583, 0);
G2L["5d"]["Position"] = UDim2.new(0.15125, 0, 0.8445, 0);
G2L["5d"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["5d"]["Name"] = [[act]];
G2L["5d"]["BackgroundTransparency"] = 0.7;


-- StarterGui.Shadow.main.windows.editor.exec.act.UICorner
G2L["5e"] = Instance.new("UICorner", G2L["5d"]);
G2L["5e"]["CornerRadius"] = UDim.new(0.4, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.exec
G2L["5f"] = Instance.new("TextButton", G2L["5d"]);
G2L["5f"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["5f"]["BorderSizePixel"] = 0;
G2L["5f"]["TextTransparency"] = 1;
G2L["5f"]["TextSize"] = 14;
G2L["5f"]["TextColor3"] = Color3.fromRGB(0, 0, 0);
G2L["5f"]["BackgroundColor3"] = Color3.fromRGB(0, 0, 0);
G2L["5f"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["5f"]["ZIndex"] = 9;
G2L["5f"]["BackgroundTransparency"] = 0.7;
G2L["5f"]["Size"] = UDim2.new(2.5, 0, 0.7, 0);
G2L["5f"]["LayoutOrder"] = 9;
G2L["5f"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["5f"]["Name"] = [[exec]];
G2L["5f"]["Position"] = UDim2.new(0.68412, 0, 0.14706, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.exec.UICorner
G2L["60"] = Instance.new("UICorner", G2L["5f"]);
G2L["60"]["CornerRadius"] = UDim.new(0.4, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.exec.ImageLabel
G2L["61"] = Instance.new("ImageLabel", G2L["5f"]);
G2L["61"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["61"]["BorderSizePixel"] = 0;
G2L["61"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["61"]["ImageTransparency"] = 0.5;
G2L["61"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["61"]["Image"] = ic("play", [[rbxassetid://10734923549]]); -- Lucide play
G2L["61"]["Size"] = UDim2.new(0.6, 0, 0.6, 0);
G2L["61"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["61"]["BackgroundTransparency"] = 1;
G2L["61"]["Position"] = UDim2.new(0.85, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.exec.TextLabel
G2L["62"] = Instance.new("TextLabel", G2L["5f"]);
G2L["62"]["TextWrapped"] = true;
G2L["62"]["BorderSizePixel"] = 0;
G2L["62"]["TextSize"] = 14;
G2L["62"]["TextTransparency"] = 0.5;
G2L["62"]["TextScaled"] = true;
G2L["62"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["62"]["FontFace"] = Font.new([[rbxasset://fonts/families/Ubuntu.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["62"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["62"]["BackgroundTransparency"] = 1;
G2L["62"]["AnchorPoint"] = Vector2.new(0, 0.5);
G2L["62"]["Size"] = UDim2.new(0.5, 0, 0.4, 0);
G2L["62"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["62"]["Text"] = [[Execute]];
G2L["62"]["Position"] = UDim2.new(0.07094, 0, 0.45, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.copy
G2L["63"] = Instance.new("TextButton", G2L["5d"]);
G2L["63"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["63"]["BorderSizePixel"] = 0;
G2L["63"]["TextTransparency"] = 1;
G2L["63"]["TextSize"] = 14;
G2L["63"]["TextColor3"] = Color3.fromRGB(0, 0, 0);
G2L["63"]["BackgroundColor3"] = Color3.fromRGB(0, 0, 0);
G2L["63"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["63"]["BackgroundTransparency"] = 0.8;
G2L["63"]["Size"] = UDim2.new(0.7, 0, 0.7, 0);
G2L["63"]["LayoutOrder"] = 7;
G2L["63"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["63"]["Name"] = [[copy]];
G2L["63"]["Position"] = UDim2.new(0.58322, 0, 0.14706, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.copy.UICorner
G2L["64"] = Instance.new("UICorner", G2L["63"]);
G2L["64"]["CornerRadius"] = UDim.new(0.4, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.copy.ImageLabel
G2L["65"] = Instance.new("ImageLabel", G2L["63"]);
G2L["65"]["BorderSizePixel"] = 0;
G2L["65"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["65"]["ImageTransparency"] = 0.5;
G2L["65"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["65"]["Image"] = ic("copy", [[rbxassetid://10709812159]]); -- Lucide copy
G2L["65"]["Size"] = UDim2.new(0.5, 0, 0.5, 0);
G2L["65"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["65"]["BackgroundTransparency"] = 1;
G2L["65"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.clear
G2L["66"] = Instance.new("TextButton", G2L["5d"]);
G2L["66"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["66"]["BorderSizePixel"] = 0;
G2L["66"]["TextTransparency"] = 1;
G2L["66"]["TextSize"] = 14;
G2L["66"]["TextColor3"] = Color3.fromRGB(0, 0, 0);
G2L["66"]["BackgroundColor3"] = Color3.fromRGB(0, 0, 0);
G2L["66"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["66"]["BackgroundTransparency"] = 0.8;
G2L["66"]["Size"] = UDim2.new(0.7, 0, 0.7, 0);
G2L["66"]["LayoutOrder"] = 6;
G2L["66"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["66"]["Name"] = [[clear]];
G2L["66"]["Position"] = UDim2.new(0.48386, 0, 0.14706, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.clear.UICorner
G2L["67"] = Instance.new("UICorner", G2L["66"]);
G2L["67"]["CornerRadius"] = UDim.new(0.4, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.clear.ImageLabel
G2L["68"] = Instance.new("ImageLabel", G2L["66"]);
G2L["68"]["BorderSizePixel"] = 0;
G2L["68"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["68"]["ImageTransparency"] = 0.5;
G2L["68"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["68"]["Image"] = ic("trash-2", [[rbxassetid://10747362241]]); -- Lucide trash-2
G2L["68"]["Size"] = UDim2.new(0.5, 0, 0.5, 0);
G2L["68"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["68"]["BackgroundTransparency"] = 1;
G2L["68"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.console
G2L["69"] = Instance.new("TextButton", G2L["5d"]);
G2L["69"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["69"]["BorderSizePixel"] = 0;
G2L["69"]["TextTransparency"] = 1;
G2L["69"]["TextSize"] = 14;
G2L["69"]["TextColor3"] = Color3.fromRGB(0, 0, 0);
G2L["69"]["BackgroundColor3"] = Color3.fromRGB(0, 0, 0);
G2L["69"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["69"]["BackgroundTransparency"] = 0.8;
G2L["69"]["Size"] = UDim2.new(0.7, 0, 0.7, 0);
G2L["69"]["LayoutOrder"] = 4;
G2L["69"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["69"]["Name"] = [[console]];
G2L["69"]["Position"] = UDim2.new(0.12168, 0, 0.14706, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.console.UICorner
G2L["6a"] = Instance.new("UICorner", G2L["69"]);
G2L["6a"]["CornerRadius"] = UDim.new(0.4, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.console.ImageLabel
G2L["6b"] = Instance.new("ImageLabel", G2L["69"]);
G2L["6b"]["BorderSizePixel"] = 0;
G2L["6b"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["6b"]["ImageTransparency"] = 0.5;
G2L["6b"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["6b"]["Image"] = ic("terminal", [[rbxassetid://10734982144]]); -- Lucide terminal
G2L["6b"]["Size"] = UDim2.new(0.5, 0, 0.5, 0);
G2L["6b"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["6b"]["BackgroundTransparency"] = 1;
G2L["6b"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.save
G2L["6c"] = Instance.new("TextButton", G2L["5d"]);
G2L["6c"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["6c"]["BorderSizePixel"] = 0;
G2L["6c"]["TextTransparency"] = 1;
G2L["6c"]["TextSize"] = 14;
G2L["6c"]["TextColor3"] = Color3.fromRGB(0, 0, 0);
G2L["6c"]["BackgroundColor3"] = Color3.fromRGB(0, 0, 0);
G2L["6c"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["6c"]["BackgroundTransparency"] = 0.8;
G2L["6c"]["Size"] = UDim2.new(0.7, 0, 0.7, 0);
G2L["6c"]["LayoutOrder"] = 3;
G2L["6c"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["6c"]["Name"] = [[save]];
G2L["6c"]["Position"] = UDim2.new(0.01912, 0, 0.14706, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.save.UICorner
G2L["6d"] = Instance.new("UICorner", G2L["6c"]);
G2L["6d"]["CornerRadius"] = UDim.new(0.4, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.save.ImageLabel
G2L["6e"] = Instance.new("ImageLabel", G2L["6c"]);
G2L["6e"]["BorderSizePixel"] = 0;
G2L["6e"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["6e"]["ImageTransparency"] = 0.5;
G2L["6e"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["6e"]["Image"] = ic("save", [[rbxassetid://10734941499]]); -- Lucide save
G2L["6e"]["Size"] = UDim2.new(0.5, 0, 0.5, 0);
G2L["6e"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["6e"]["BackgroundTransparency"] = 1;
G2L["6e"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.Frame
G2L["6f"] = Instance.new("Frame", G2L["5d"]);
G2L["6f"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["6f"]["BorderSizePixel"] = 0;
G2L["6f"]["BackgroundColor3"] = Color3.fromRGB(0, 0, 0);
G2L["6f"]["Size"] = UDim2.new(0.05, 0, 0.6, 0);
G2L["6f"]["Position"] = UDim2.new(0.673, 0, 0.2, 0);
G2L["6f"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["6f"]["LayoutOrder"] = 8;
G2L["6f"]["BackgroundTransparency"] = 0.9;


-- StarterGui.Shadow.main.windows.editor.exec.act.Frame.UICorner
G2L["70"] = Instance.new("UICorner", G2L["6f"]);
G2L["70"]["CornerRadius"] = UDim.new(1, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.TextLabel
G2L["71"] = Instance.new("TextLabel", G2L["5d"]);
G2L["71"]["TextWrapped"] = true;
G2L["71"]["BorderSizePixel"] = 0;
G2L["71"]["TextSize"] = 14;
G2L["71"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["71"]["TextTransparency"] = 0.95;
G2L["71"]["TextScaled"] = true;
G2L["71"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["71"]["FontFace"] = Font.new([[rbxasset://fonts/families/Merriweather.json]], Enum.FontWeight.Heavy, Enum.FontStyle.Normal);
G2L["71"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["71"]["BackgroundTransparency"] = 1;
G2L["71"]["AnchorPoint"] = Vector2.new(0, 0.5);
G2L["71"]["Size"] = UDim2.new(0.253, 0, 0.25, 0);
G2L["71"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["71"]["Text"] = [[Shadow]];
G2L["71"]["LayoutOrder"] = 5;
G2L["71"]["Position"] = UDim2.new(0.21981, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.editor.exec.act.UIScale
G2L["72"] = Instance.new("UIScale", G2L["5d"]);
G2L["72"]["Scale"] = 1.06;


-- StarterGui.Shadow.main.windows.editor.exec.act.UIListLayout
G2L["73"] = Instance.new("UIListLayout", G2L["5d"]);
G2L["73"]["HorizontalAlignment"] = Enum.HorizontalAlignment.Center;
G2L["73"]["Padding"] = UDim.new(0.01, 0);
G2L["73"]["VerticalAlignment"] = Enum.VerticalAlignment.Center;
G2L["73"]["SortOrder"] = Enum.SortOrder.LayoutOrder;
G2L["73"]["FillDirection"] = Enum.FillDirection.Horizontal;


-- StarterGui.Shadow.main.windows.editor.exec.codeScroll
do -- editor block (was missing its opener)
-- ===== Shadow editor: header bar, pinned gutter, syntax highlighting, auto-indent, status bar =====
local editorTextSize = tonumber((pcall(readfile, '.shadow/textsize') and readfile('.shadow/textsize')) or 14) or 14
local EDITOR_FONT = Font.new("rbxasset://fonts/families/Inconsolata.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
local UI_FONT_BOLD = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)

-- Header: title (left) + live status (right)
local edTitle = Instance.new("TextLabel", G2L["5b"])
edTitle.Name = "editorTitle"
edTitle.BackgroundTransparency = 1
edTitle.Position = UDim2.new(0.03, 0, 0.03, 0)
edTitle.Size = UDim2.new(0.22, 0, 0.06, 0)
edTitle.Text = "Editor"
edTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
edTitle.TextTransparency = 0.25
edTitle.TextScaled = true
edTitle.TextXAlignment = Enum.TextXAlignment.Left
edTitle.FontFace = UI_FONT_BOLD

local edStatus = Instance.new("TextLabel", G2L["5b"])
edStatus.Name = "editorStatus"
edStatus.BackgroundTransparency = 1
edStatus.Position = UDim2.new(0.63, 0, 0.037, 0)
edStatus.Size = UDim2.new(0.34, 0, 0.045, 0)
edStatus.Text = "Ln 1, Col 1"
edStatus.TextColor3 = Color3.fromRGB(255, 255, 255)
edStatus.TextTransparency = 0.5
edStatus.TextScaled = true
edStatus.TextXAlignment = Enum.TextXAlignment.Right
edStatus.FontFace = EDITOR_FONT

-- Line number gutter (pinned: does not scroll sideways)
local gutter = Instance.new("Frame", G2L["5b"])
gutter.Name = "gutter"
gutter.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
gutter.BackgroundTransparency = 0.3
gutter.BorderSizePixel = 0
gutter.Position = UDim2.new(0.025, 0, 0.12, 0)
gutter.Size = UDim2.new(0, 40, 0.70, 0)
gutter.ClipsDescendants = true
Instance.new("UICorner", gutter).CornerRadius = UDim.new(0, 8)

local codeScroll = Instance.new("ScrollingFrame", G2L["5b"])
codeScroll.Name = "codeScroll"
codeScroll.BackgroundColor3 = Color3.fromRGB(12, 12, 15)
codeScroll.BackgroundTransparency = 0.15
codeScroll.BorderSizePixel = 0
codeScroll.Size = UDim2.new(0.95, -42, 0.70, 0)
codeScroll.Position = UDim2.new(0.025, 42, 0.12, 0)
codeScroll.ScrollBarThickness = 4
codeScroll.ScrollBarImageColor3 = Color3.fromRGB(120, 120, 120)
codeScroll.ScrollingDirection = Enum.ScrollingDirection.XY
codeScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
codeScroll.AutomaticCanvasSize = Enum.AutomaticSize.XY
Instance.new("UICorner", codeScroll).CornerRadius = UDim.new(0, 8)

local lineNums = Instance.new("TextLabel", gutter)
lineNums.Name = "lineNumbers"
lineNums.BackgroundTransparency = 1
lineNums.BorderSizePixel = 0
lineNums.Size = UDim2.new(1, 0, 0, 200)
lineNums.Position = UDim2.new(0, 0, 0, 6)
lineNums.TextColor3 = Color3.fromRGB(100, 100, 110)
lineNums.TextXAlignment = Enum.TextXAlignment.Right
lineNums.TextYAlignment = Enum.TextYAlignment.Top
lineNums.FontFace = EDITOR_FONT
lineNums.TextSize = editorTextSize
lineNums.Text = "1"
lineNums.TextWrapped = false
lineNums.RichText = false
do
	local pad = Instance.new("UIPadding", lineNums)
	pad.PaddingRight = UDim.new(0, 7)
end
codeScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
	lineNums.Position = UDim2.new(0, 0, 0, 6 - codeScroll.CanvasPosition.Y)
end)

-- Syntax highlight layer (sits behind the transparent TextBox)
local hl = Instance.new("TextLabel", codeScroll)
hl.Name = "highlight"
hl.BackgroundTransparency = 1
hl.BorderSizePixel = 0
hl.Active = false
hl.ZIndex = 1
hl.Position = UDim2.new(0, 8, 0, 6)
hl.Size = UDim2.new(1, -16, 0, 200)
hl.AutomaticSize = Enum.AutomaticSize.XY
hl.TextXAlignment = Enum.TextXAlignment.Left
hl.TextYAlignment = Enum.TextYAlignment.Top
hl.TextColor3 = Color3.fromRGB(212, 212, 212)
hl.FontFace = EDITOR_FONT
hl.TextSize = editorTextSize
hl.TextWrapped = false
hl.RichText = true
hl.Text = ""

-- Code TextBox
G2L["74"] = Instance.new("TextBox", codeScroll);
G2L["74"]["CursorPosition"] = -1;
G2L["74"]["Name"] = [[code]];
G2L["74"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["74"]["PlaceholderColor3"] = Color3.fromRGB(120, 120, 120);
G2L["74"]["BorderSizePixel"] = 0;
G2L["74"]["TextSize"] = editorTextSize
G2L["74"]["TextColor3"] = Color3.fromRGB(212, 212, 212);
G2L["74"]["TextYAlignment"] = Enum.TextYAlignment.Top;
G2L["74"]["BackgroundColor3"] = Color3.fromRGB(12, 12, 15);
G2L["74"]["FontFace"] = EDITOR_FONT;
G2L["74"]["PlaceholderText"] = "-- Write your Lua code here...\n-- UI made by Shahsy | discord.gg/shadowoffical";
G2L["74"]["Size"] = UDim2.new(1, -16, 0, 200);
G2L["74"]["Position"] = UDim2.new(0, 8, 0, 6);
G2L["74"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["74"]["Text"] = [[]];
G2L["74"]["BackgroundTransparency"] = 1;
G2L["74"]["ZIndex"] = 2;
G2L['74'].MultiLine = true
G2L['74'].ClearTextOnFocus = false
G2L['74'].TextWrapped = false
G2L['74'].RichText = false
G2L['74'].AutomaticSize = Enum.AutomaticSize.XY

local codeBox = G2L["74"]

-- Highlighter ------------------------------------------------------------
local COL = {
	kw = "#C586C0", str = "#CE9178", num = "#B5CEA8",
	com = "#6A9955", fn = "#DCDCAA", bi = "#4EC9B0",
}
local KW, BI = {}, {}
for w in ("and break do else elseif end false for function if in local nil not or repeat return then true until while continue"):gmatch("%a+") do KW[w] = true end
for w in ("game workspace script print warn error pcall xpcall loadstring require task wait spawn delay tick os string table math Instance Vector2 Vector3 CFrame Color3 UDim UDim2 Enum Rect Ray BrickColor TweenInfo NumberSequence ColorSequence ipairs pairs next type typeof tostring tonumber setmetatable getmetatable select unpack rawget rawset rawequal assert getgenv getrenv getfenv setfenv shared _G _VERSION self"):gmatch("[%w_]+") do BI[w] = true end

local function esc(s)
	return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"):gsub("'", "&apos;"))
end
local function paint(s, c)
	return '<font color="' .. c .. '">' .. esc(s) .. '</font>'
end

local function highlight(src)
	local out, n, i, len = {}, 0, 1, #src
	local lastSig = ""
	local function push(t) n = n + 1; out[n] = t end
	while i <= len do
		local c = src:sub(i, i)
		if c == "-" and src:sub(i + 1, i + 1) == "-" then
			local eq = src:match("^%-%-%[(=*)%[", i)
			local j
			if eq then
				local _, e = src:find("]" .. eq .. "]", i, true)
				j = e or len
			else
				j = (src:find("\n", i, true) or (len + 1)) - 1
			end
			push(paint(src:sub(i, j), COL.com)); i = j + 1; lastSig = "a"
		elseif c == '"' or c == "'" then
			local j = i + 1
			while j <= len do
				local d = src:sub(j, j)
				if d == "\\" then j = j + 2
				elseif d == c then break
				elseif d == "\n" then j = j - 1; break
				else j = j + 1 end
			end
			if j > len then j = len end
			push(paint(src:sub(i, j), COL.str)); i = j + 1; lastSig = "a"
		elseif c == "[" and src:match("^%[=*%[", i) then
			local eq = src:match("^%[(=*)%[", i)
			local _, e = src:find("]" .. eq .. "]", i, true)
			local j = e or len
			push(paint(src:sub(i, j), COL.str)); i = j + 1; lastSig = "a"
		elseif c:match("%d") or (c == "." and src:match("^%.%d", i)) then
			local num = src:match("^0[xX]%x+", i) or src:match("^%d+%.?%d*[eE][%+%-]?%d+", i) or src:match("^%d+%.?%d*", i) or src:match("^%.%d+", i)
			push(paint(num, COL.num)); i = i + #num; lastSig = "a"
		elseif c:match("[%a_]") then
			local word = src:match("^[%a_][%w_]*", i)
			local nxt = src:match("^%s*(.)", i + #word)
			if KW[word] and lastSig ~= "." and lastSig ~= ":" then
				push(paint(word, COL.kw))
			elseif lastSig == "." or lastSig == ":" then
				push(nxt == "(" and paint(word, COL.fn) or esc(word))
			elseif BI[word] then
				push(paint(word, COL.bi))
			elseif nxt == "(" then
				push(paint(word, COL.fn))
			else
				push(esc(word))
			end
			i = i + #word; lastSig = "a"
		else
			push(esc(c))
			if not c:match("%s") then lastSig = c end
			i = i + 1
		end
	end
	return table.concat(out)
end

-- Sync everything with the text -------------------------------------------
local ignoreEdit = false
local lastText = ""
local OPEN = {["("] = ")", ["{"] = "}", ["["] = "]", ['"'] = '"', ["'"] = "'"}
local CLOSE = {[")"] = true, ["}"] = true, ["]"] = true, ['"'] = true, ["'"] = true}
local QUOTE = {['"'] = true, ["'"] = true}

local function updateStatus()
	local text = codeBox.Text
	local cp = codeBox.CursorPosition
	if cp < 1 or cp > #text + 1 then cp = #text + 1 end
	local before = text:sub(1, cp - 1)
	local ln = select(2, before:gsub("\n", "")) + 1
	local lastNl = before:match(".*()\n") or 0
	local col = #before - lastNl + 1
	local lines = select(2, text:gsub("\n", "")) + 1
	edStatus.Text = ("Ln %d:%d  |  %d lines"):format(ln, col, lines)
end

local function refreshEditor()
	if ignoreEdit then return end
	local text = codeBox.Text
	local cp = codeBox.CursorPosition

	-- tabs -> 4 spaces (keeps highlight layer aligned)
	if text:find("\t", 1, true) then
		local before = text:sub(1, math.max(cp - 1, 0))
		local tabsBefore = select(2, before:gsub("\t", ""))
		ignoreEdit = true
		codeBox.Text = (text:gsub("\t", "    "))
		if cp > 0 then codeBox.CursorPosition = cp + tabsBefore * 3 end
		ignoreEdit = false
		text = codeBox.Text
		cp = codeBox.CursorPosition
	-- auto-indent: one char added and it is a newline
	elseif #text == #lastText + 1 and cp > 1 and text:sub(cp - 1, cp - 1) == "\n" then
		local upto = text:sub(1, cp - 2)
		local prevLine = upto:match("([^\n]*)$") or ""
		local indent = prevLine:match("^ *") or ""
		local opener = prevLine:match("%f[%w_]then%s*$") or prevLine:match("%f[%w_]do%s*$")
			or prevLine:match("%f[%w_]else%s*$") or prevLine:match("%f[%w_]repeat%s*$")
			or prevLine:match("function%s*[%w_%.:]*%b()%s*$") or prevLine:match("[{%(]%s*$")
		local extra = opener and "    " or ""
		if indent ~= "" or extra ~= "" then
			ignoreEdit = true
			codeBox.Text = text:sub(1, cp - 1) .. indent .. extra .. text:sub(cp)
			codeBox.CursorPosition = cp + #indent + #extra
			ignoreEdit = false
			text = codeBox.Text
		end
	-- auto-close brackets and quotes, and type-over the closing one
	elseif #text == #lastText + 1 and cp > 1 and (OPEN[text:sub(cp - 1, cp - 1)] or CLOSE[text:sub(cp - 1, cp - 1)]) then
		local ch = text:sub(cp - 1, cp - 1)
		local nxt = text:sub(cp, cp)
		local prv = text:sub(cp - 2, cp - 2)
		if CLOSE[ch] and nxt == ch then
			ignoreEdit = true
			codeBox.Text = text:sub(1, cp - 2) .. text:sub(cp)
			codeBox.CursorPosition = cp
			ignoreEdit = false
			text = codeBox.Text
		elseif OPEN[ch] and not (QUOTE[ch] and (prv:match("[%w_]") or nxt:match("[%w_]"))) then
			ignoreEdit = true
			codeBox.Text = text:sub(1, cp - 1) .. OPEN[ch] .. text:sub(cp)
			codeBox.CursorPosition = cp
			ignoreEdit = false
			text = codeBox.Text
		end
	end
	lastText = text

	-- line numbers + sizes
	local count = select(2, text:gsub("\n", "")) + 1
	local lines = table.create(count)
	for i = 1, count do lines[i] = tostring(i) end
	lineNums.Text = table.concat(lines, "\n")
	local ts = codeBox.TextSize or 14
	local h = math.max(count * (ts + 4) + 20, codeScroll.AbsoluteSize.Y)
	lineNums.Size = UDim2.new(1, 0, 0, h)
	codeBox.Size = UDim2.new(1, -16, 0, h)
	hl.Size = UDim2.new(1, -16, 0, h)

	-- highlight (skipped for very large scripts to stay smooth)
	local okHL = false
	if #text <= 25000 then
		okHL = pcall(function() hl.Text = highlight(text) end)
	end
	if okHL then
		codeBox.TextTransparency = (text == "") and 0 or 1
	else
		hl.Text = ""
		codeBox.TextTransparency = 0
	end
	updateStatus()
end

codeBox:GetPropertyChangedSignal("Text"):Connect(refreshEditor)
codeBox:GetPropertyChangedSignal("CursorPosition"):Connect(updateStatus)
codeBox:GetPropertyChangedSignal("TextSize"):Connect(function()
	lineNums.TextSize = codeBox.TextSize
	hl.TextSize = codeBox.TextSize
	refreshEditor()
end)
task.defer(refreshEditor)

-- Undo / redo / font size buttons ------------------------------------------
local history, hpos = {codeBox.Text}, 1
local function commit()
	local t = codeBox.Text
	if history[hpos] ~= t then
		for i = #history, hpos + 1, -1 do history[i] = nil end
		history[#history + 1] = t
		if #history > 60 then table.remove(history, 1) end
		hpos = #history
	end
end
codeBox:GetPropertyChangedSignal("Text"):Connect(function()
	if ignoreEdit then return end
	local snap = codeBox.Text
	task.delay(0.6, function()
		if codeBox.Text == snap then commit() end
	end)
end)
local function applyHistory(t)
	ignoreEdit = true
	codeBox.Text = t
	ignoreEdit = false
	lastText = t
	refreshEditor()
end
-- Ctrl+Z / Ctrl+Y (or Ctrl+Shift+Z) while the editor is focused
local UISed = game:GetService("UserInputService")
UISed.InputBegan:Connect(function(input)
	if not codeBox:IsFocused() or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
	local ctrl = UISed:IsKeyDown(Enum.KeyCode.LeftControl) or UISed:IsKeyDown(Enum.KeyCode.RightControl)
		or UISed:IsKeyDown(Enum.KeyCode.LeftMeta) or UISed:IsKeyDown(Enum.KeyCode.RightMeta)
	if not ctrl then return end
	local shift = UISed:IsKeyDown(Enum.KeyCode.LeftShift) or UISed:IsKeyDown(Enum.KeyCode.RightShift)
	if input.KeyCode == Enum.KeyCode.Z and not shift then
		commit()
		if hpos > 1 then hpos = hpos - 1 applyHistory(history[hpos]) end
	elseif input.KeyCode == Enum.KeyCode.Y or (input.KeyCode == Enum.KeyCode.Z and shift) then
		if hpos < #history then hpos = hpos + 1 applyHistory(history[hpos]) end
	end
end)

-- Draft autosave: the editor comes back with what you were writing
do
	local ok, draft = pcall(readfile, ".shadow/editor_draft")
	if ok and type(draft) == "string" and draft ~= "" and codeBox.Text == "" then
		codeBox.Text = draft
		history = {draft}
		hpos = 1
	end
end
codeBox:GetPropertyChangedSignal("Text"):Connect(function()
	if ignoreEdit then return end
	local snap = codeBox.Text
	task.delay(1.2, function()
		if codeBox.Text == snap then pcall(writefile, ".shadow/editor_draft", snap) end
	end)
end)

-- Current-line highlight --------------------------------------------------
local lineBar = Instance.new("Frame", codeScroll)
lineBar.Name = "currentLine"
lineBar.BorderSizePixel = 0
lineBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
lineBar.BackgroundTransparency = 0.95
lineBar.ZIndex = 0
lineBar.Size = UDim2.new(1, 0, 0, 18)
lineBar.Visible = false
local lineNumHi = Instance.new("Frame", gutter)
lineNumHi.Name = "currentLineNum"
lineNumHi.BorderSizePixel = 0
lineNumHi.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
lineNumHi.BackgroundTransparency = 0.93
lineNumHi.ZIndex = 0
lineNumHi.Size = UDim2.new(1, 0, 0, 18)
lineNumHi.Visible = false
local function updateLineBar()
	if not codeBox:IsFocused() then lineBar.Visible = false lineNumHi.Visible = false return end
	local text = codeBox.Text
	local cp = codeBox.CursorPosition
	if cp < 1 then lineBar.Visible = false lineNumHi.Visible = false return end
	local ln = select(2, text:sub(1, cp - 1):gsub("\n", "")) + 1
	local total = select(2, text:gsub("\n", "")) + 1
	local lh = (text ~= "" and hl.TextBounds.Y > 0) and (hl.TextBounds.Y / total) or ((codeBox.TextSize or 14) + 2)
	lineBar.Position = UDim2.new(0, 0, 0, 6 + (ln - 1) * lh)
	lineBar.Size = UDim2.new(1, 0, 0, lh)
	lineNumHi.Position = UDim2.new(0, 0, 0, 6 + (ln - 1) * lh - codeScroll.CanvasPosition.Y)
	lineNumHi.Size = UDim2.new(1, 0, 0, lh)
	lineBar.Visible = true
	lineNumHi.Visible = true
end
codeBox:GetPropertyChangedSignal("CursorPosition"):Connect(updateLineBar)
codeBox:GetPropertyChangedSignal("Text"):Connect(function() task.defer(updateLineBar) end)
codeBox.Focused:Connect(updateLineBar)
codeBox.FocusLost:Connect(updateLineBar)
codeScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(updateLineBar)

end -- editor block

-- StarterGui.Shadow.main.windows.editor.exec.UIGradient
G2L["75"] = Instance.new("UIGradient", G2L["5b"]);
G2L["75"]["Rotation"] = 53;
G2L["75"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(130, 130, 130))};
G2L['5f'].MouseButton1Click:Connect(function()
	local src = G2L['74'].Text or ""
	-- fix smart quotes (mobile keyboards) and invisible chars
	src = src:gsub("\226\128\156", '"'):gsub("\226\128\157", '"'):gsub("\226\128\152", "'"):gsub("\226\128\153", "'"):gsub("\194\160", " "):gsub("\226\128\139", "")
	if src:match("^%s*$") then return end
	local fn, err = loadstring(src)
	if not fn then
		warn("[Shadow] Syntax error: " .. tostring(err))
		return
	end
	local ok, rerr = pcall(fn)
	if not ok then
		warn("[Shadow] Runtime error: " .. tostring(rerr))
	end
end)
G2L['69'].MouseButton1Click:Connect(function()
	game:GetService('StarterGui'):SetCore("DevConsoleVisible", true)
end)




-- StarterGui.Shadow.main.windows.editor.exec.UIStroke
G2L["76"] = Instance.new("UIStroke", G2L["5b"]);
G2L["76"]["Transparency"] = 0.5;
G2L["76"]["Color"] = Color3.fromRGB(255, 255, 255);
G2L["76"]["ApplyStrokeMode"] = Enum.ApplyStrokeMode.Border;
pcall(function() G2L["76"]["BorderStrokePosition"] = Enum.BorderStrokePosition.Inner end)


-- StarterGui.Shadow.main.windows.editor.exec.UIStroke.UIGradient
G2L["77"] = Instance.new("UIGradient", G2L["76"]);
G2L["77"]["Rotation"] = -106;
G2L["77"]["Transparency"] = NumberSequence.new{NumberSequenceKeypoint.new(0.000, 0.6),NumberSequenceKeypoint.new(1.000, 0.6)};
G2L["77"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(87, 87, 87))};


-- StarterGui.Shadow.main.windows.editor.exec.decor
G2L["78"] = Instance.new("ImageLabel", G2L["5b"]);
G2L["78"]["BorderSizePixel"] = 0;
G2L["78"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["78"]["ImageTransparency"] = 0.93;
G2L["78"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["78"]["Image"] = [[rbxassetid://96722461967569]];
G2L["78"]["Size"] = UDim2.new(1.05, 0, 1, 0);
G2L["78"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["78"]["BackgroundTransparency"] = 1;
G2L["78"]["Name"] = [[decor]];
G2L["78"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.editor.cloud
G2L["79"] = Instance.new("CanvasGroup", G2L["4d"]);
G2L["79"]["BorderSizePixel"] = 0;
G2L["79"]["BackgroundColor3"] = Color3.fromRGB(16, 16, 20);
G2L["79"]["Size"] = UDim2.new(0.30163, 0, 0.94221, 0);
G2L["79"]["Position"] = UDim2.new(1, 0, 0.014, 0);
G2L["79"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["79"]["Name"] = [[cloud]];
G2L["79"]["BackgroundTransparency"] = 0.8;


-- StarterGui.Shadow.main.windows.editor.cloud.UICorner
G2L["7a"] = Instance.new("UICorner", G2L["79"]);
G2L["7a"]["CornerRadius"] = UDim.new(0.08, 0);


-- StarterGui.Shadow.main.windows.editor.cloud.title
G2L["7b"] = Instance.new("TextLabel", G2L["79"]);
G2L["7b"]["TextWrapped"] = true;
G2L["7b"]["BorderSizePixel"] = 0;
G2L["7b"]["TextSize"] = 14;
G2L["7b"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["7b"]["TextTransparency"] = 0.3;
G2L["7b"]["TextScaled"] = true;
G2L["7b"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["7b"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["7b"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["7b"]["BackgroundTransparency"] = 1;
G2L["7b"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["7b"]["Size"] = UDim2.new(0.688, 0, 0.06183, 0);
G2L["7b"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["7b"]["Text"] = [[Cloud]];
G2L["7b"]["Name"] = [[title]];
G2L["7b"]["Position"] = UDim2.new(0.43031, 0, 0.07142, 0);


-- StarterGui.Shadow.main.windows.editor.cloud.results
G2L["7c"] = Instance.new("ScrollingFrame", G2L["79"]);
G2L["7c"]["Active"] = true;
G2L["7c"]["BorderSizePixel"] = 0;
G2L["7c"]["Name"] = [[results]];
G2L["7c"]["ScrollBarImageTransparency"] = 0.7;
G2L["7c"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["7c"]["VerticalScrollBarPosition"] = Enum.VerticalScrollBarPosition.Left;
G2L["7c"]["Size"] = UDim2.new(0.83058, 0, 0.72993, 0);
G2L["7c"]["Position"] = UDim2.new(0.07576, 0, 0.13722, 0);
G2L["7c"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["7c"]["ScrollBarThickness"] = 5;
G2L["7c"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.windows.editor.cloud.results.UIListLayout
G2L["7d"] = Instance.new("UIListLayout", G2L["7c"]);
G2L["7d"]["Padding"] = UDim.new(0.012, 0);
G2L["7d"]["Padding"] = UDim.new(0.005, 0);


-- StarterGui.Shadow.main.windows.editor.cloud.saved
G2L["7e"] = Instance.new("TextButton", G2L["79"]);
G2L["7e"]["BorderSizePixel"] = 0;
G2L["7e"]["TextTransparency"] = 1;
G2L["7e"]["TextSize"] = 14;
G2L["7e"]["TextColor3"] = Color3.fromRGB(0, 0, 0);
G2L["7e"]["BackgroundColor3"] = Color3.fromRGB(0, 0, 0);
G2L["7e"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["7e"]["BackgroundTransparency"] = 0.8;
G2L["7e"]["Size"] = UDim2.new(0.45054, 0, 0.06551, 0);
G2L["7e"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["7e"]["Name"] = [[saved]];
G2L["7e"]["Position"] = UDim2.new(0.48113, 0, 0.03824, 0);


-- StarterGui.Shadow.main.windows.editor.cloud.saved.UICorner
G2L["7f"] = Instance.new("UICorner", G2L["7e"]);
G2L["7f"]["CornerRadius"] = UDim.new(0.4, 0);


-- StarterGui.Shadow.main.windows.editor.cloud.saved.TextLabel
G2L["80"] = Instance.new("TextLabel", G2L["7e"]);
G2L["80"]["TextWrapped"] = true;
G2L["80"]["BorderSizePixel"] = 0;
G2L["80"]["TextSize"] = 14;
G2L["80"]["TextTransparency"] = 0.5;
G2L["80"]["TextScaled"] = true;
G2L["80"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["80"]["FontFace"] = Font.new([[rbxasset://fonts/families/Ubuntu.json]], Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["80"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["80"]["BackgroundTransparency"] = 1;
G2L["80"]["AnchorPoint"] = Vector2.new(0, 0.5);
G2L["80"]["Size"] = UDim2.new(0.703, 0, 0.45, 0);
G2L["80"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["80"]["Text"] = [[Local Scripts]];
G2L["80"]["Position"] = UDim2.new(0.21714, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.editor.cloud.saved.ImageLabel
G2L["81"] = Instance.new("ImageLabel", G2L["7e"]);
G2L["81"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["81"]["BorderSizePixel"] = 0;
G2L["81"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["81"]["ImageTransparency"] = 0.8;
G2L["81"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["81"]["Image"] = ic("save", [[rbxassetid://10734941499]]); -- Lucide save
G2L["81"]["Size"] = UDim2.new(0.6, 0, 0.6, 0);
G2L["81"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["81"]["BackgroundTransparency"] = 1;
G2L["81"]["Position"] = UDim2.new(0.15, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.editor.cloud.search
G2L["82"] = Instance.new("TextButton", G2L["79"]);
G2L["82"]["BorderSizePixel"] = 0;
G2L["82"]["TextSize"] = 14;
G2L["82"]["TextColor3"] = Color3.fromRGB(0, 0, 0);
G2L["82"]["BackgroundColor3"] = Color3.fromRGB(0, 0, 0);
G2L["82"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["82"]["BackgroundTransparency"] = 0.8;
G2L["82"]["Size"] = UDim2.new(0.9, 0, 0.0835, 0);
G2L["82"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["82"]["Text"] = [[]];
G2L["82"]["Name"] = [[search]];
G2L["82"]["Position"] = UDim2.new(0.05, 0, 0.89, 0);


-- StarterGui.Shadow.main.windows.editor.cloud.search.UICorner
G2L["83"] = Instance.new("UICorner", G2L["82"]);
G2L["83"]["CornerRadius"] = UDim.new(1, 0);


-- StarterGui.Shadow.main.windows.editor.cloud.search.searchhere
G2L["84"] = Instance.new("TextBox", G2L["82"]);
G2L["84"]["Name"] = [[searchhere]];
G2L["84"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["84"]["PlaceholderColor3"] = Color3.fromRGB(255, 255, 255);
G2L["84"]["BorderSizePixel"] = 0;
G2L["84"]["TextWrapped"] = true;
G2L["84"]["TextTransparency"] = 0.3;
G2L["84"]["TextSize"] = 14;
G2L["84"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["84"]["TextScaled"] = true;
G2L["84"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["84"]["FontFace"] = Font.new([[rbxasset://fonts/families/Inconsolata.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["84"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["84"]["Size"] = UDim2.new(0.71401, 0, 0.4, 0);
G2L["84"]["Position"] = UDim2.new(0.54299, 0, 0.5, 0);
G2L["84"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["84"]["Text"] = [[Search anything]];
G2L["84"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.windows.editor.cloud.search.ImageLabel
G2L["85"] = Instance.new("ImageLabel", G2L["82"]);
G2L["85"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["85"]["BorderSizePixel"] = 0;
G2L["85"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["85"]["AnchorPoint"] = Vector2.new(0, 0.5);
G2L["85"]["Image"] = ic("search", [[rbxassetid://10734943674]]); -- Lucide search
G2L["85"]["Size"] = UDim2.new(0.65, 0, 0.65, 0);
G2L["85"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["85"]["BackgroundTransparency"] = 1;
G2L["85"]["Position"] = UDim2.new(0.05, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.editor.cloud.search.Frame
G2L["86"] = Instance.new("Frame", G2L["82"]);
G2L["86"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["86"]["BorderSizePixel"] = 0;
G2L["86"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["86"]["AnchorPoint"] = Vector2.new(0, 0.5);
G2L["86"]["Size"] = UDim2.new(0.02, 0, 0.6, 0);
G2L["86"]["Position"] = UDim2.new(0.16, 0, 0.5, 0);
G2L["86"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["86"]["BackgroundTransparency"] = 0.9;


-- StarterGui.Shadow.main.windows.editor.cloud.search.Frame.UICorner
G2L["87"] = Instance.new("UICorner", G2L["86"]);
G2L["87"]["CornerRadius"] = UDim.new(1, 0);


-- StarterGui.Shadow.main.windows.editor.cloud.UIGradient
G2L["88"] = Instance.new("UIGradient", G2L["79"]);
G2L["88"]["Rotation"] = 53;
G2L["88"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(130, 130, 130))};


-- StarterGui.Shadow.main.windows.editor.cloud.UIStroke
G2L["89"] = Instance.new("UIStroke", G2L["79"]);
G2L["89"]["Transparency"] = 0.5;
G2L["89"]["Color"] = Color3.fromRGB(255, 255, 255);
G2L["89"]["ApplyStrokeMode"] = Enum.ApplyStrokeMode.Border;
pcall(function() G2L["89"]["BorderStrokePosition"] = Enum.BorderStrokePosition.Inner end)


-- StarterGui.Shadow.main.windows.editor.cloud.UIStroke.UIGradient
G2L["8a"] = Instance.new("UIGradient", G2L["89"]);
G2L["8a"]["Rotation"] = -106;
G2L["8a"]["Transparency"] = NumberSequence.new{NumberSequenceKeypoint.new(0.000, 0.6),NumberSequenceKeypoint.new(1.000, 0.6)};
G2L["8a"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(87, 87, 87))};


-- StarterGui.Shadow.main.windows.editor.cloud.decor
G2L["8b"] = Instance.new("ImageLabel", G2L["79"]);
G2L["8b"]["BorderSizePixel"] = 0;
G2L["8b"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["8b"]["ImageTransparency"] = 0.93;
G2L["8b"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["8b"]["Image"] = [[rbxassetid://96722461967569]];
G2L["8b"]["Size"] = UDim2.new(1.05, 0, 1, 0);
G2L["8b"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["8b"]["BackgroundTransparency"] = 1;
G2L["8b"]["Name"] = [[decor]];
G2L["8b"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.editor.nf
G2L["8c"] = Instance.new("CanvasGroup", G2L["4d"]);
G2L["8c"]["Visible"] = false;
G2L["8c"]["BorderSizePixel"] = 0;
G2L["8c"]["BackgroundColor3"] = Color3.fromRGB(0, 0, 0);
G2L["8c"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["8c"]["Size"] = UDim2.new(0.5, 0, 0.3, 0);
G2L["8c"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);
G2L["8c"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["8c"]["Name"] = [[nf]];
G2L["8c"]["BackgroundTransparency"] = 0.7;


-- StarterGui.Shadow.main.windows.editor.nf.UICorner
G2L["8d"] = Instance.new("UICorner", G2L["8c"]);
G2L["8d"]["CornerRadius"] = UDim.new(0.25, 0);


-- StarterGui.Shadow.main.windows.editor.nf.TextLabel
G2L["8e"] = Instance.new("TextLabel", G2L["8c"]);
G2L["8e"]["BorderSizePixel"] = 0;
G2L["8e"]["TextSize"] = 14;
G2L["8e"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["8e"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["8e"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["8e"]["BackgroundTransparency"] = 1;
G2L["8e"]["AnchorPoint"] = Vector2.new(0.5, 0);
G2L["8e"]["Size"] = UDim2.new(0.7, 0, 0.1, 0);
G2L["8e"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["8e"]["Text"] = [[Name the script]];
G2L["8e"]["Position"] = UDim2.new(0.49694, 0, 0.29404, 0);


-- StarterGui.Shadow.main.windows.editor.nf.textbox
G2L["8f"] = Instance.new("Frame", G2L["8c"]);
G2L["8f"]["Active"] = true;
G2L["8f"]["BorderSizePixel"] = 0;
G2L["8f"]["BackgroundColor3"] = Color3.fromRGB(0, 0, 0);
G2L["8f"]["Selectable"] = true;
G2L["8f"]["AnchorPoint"] = Vector2.new(0.5, 0);
G2L["8f"]["Size"] = UDim2.new(0.85, 0, 0.3, 0);
G2L["8f"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);
G2L["8f"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["8f"]["Name"] = [[textbox]];
G2L["8f"]["BackgroundTransparency"] = 0.8;


-- StarterGui.Shadow.main.windows.editor.nf.textbox.UICorner
G2L["90"] = Instance.new("UICorner", G2L["8f"]);
G2L["90"]["CornerRadius"] = UDim.new(0.4, 0);


-- StarterGui.Shadow.main.windows.editor.nf.textbox.textarea
G2L["91"] = Instance.new("TextBox", G2L["8f"]);
G2L["91"]["Name"] = [[textarea]];
G2L["91"]["BorderSizePixel"] = 0;
G2L["91"]["TextWrapped"] = true;
G2L["91"]["TextSize"] = 14;
G2L["91"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["91"]["TextScaled"] = true;
G2L["91"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["91"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["91"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["91"]["PlaceholderText"] = [[My Amazing Script]];
G2L["91"]["Size"] = UDim2.new(0.9, 0, 0.5, 0);
G2L["91"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);
G2L["91"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["91"]["Text"] = [[Script]];
G2L["91"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.windows.utils
G2L["92"] = Instance.new("Frame", G2L["11"]);
G2L["92"]["Visible"] = false;
G2L["92"]["BorderSizePixel"] = 0;
G2L["92"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["92"]["Size"] = UDim2.new(1, 0, 1, 0);
G2L["92"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["92"]["Name"] = [[utils]];
G2L["92"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.windows.utils.window
G2L["93"] = Instance.new("CanvasGroup", G2L["92"]);
G2L["93"]["BorderSizePixel"] = 0;
G2L["93"]["BackgroundColor3"] = Color3.fromRGB(16, 16, 20);
G2L["93"]["Size"] = UDim2.new(0.6, 0, 0.74617, 0);
G2L["93"]["Position"] = UDim2.new(0.06416, 0, 0.01801, 0);
G2L["93"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["93"]["Name"] = [[window]];
G2L["93"]["BackgroundTransparency"] = 0.8;


-- StarterGui.Shadow.main.windows.utils.window.UICorner
G2L["94"] = Instance.new("UICorner", G2L["93"]);
G2L["94"]["CornerRadius"] = UDim.new(0.065, 0);


-- StarterGui.Shadow.main.windows.utils.window.main
G2L["95"] = Instance.new("CanvasGroup", G2L["93"]);
G2L["95"]["Visible"] = false;
G2L["95"]["BorderSizePixel"] = 0;
G2L["95"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["95"]["Size"] = UDim2.new(1, 0, 1, 0);
G2L["95"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["95"]["Name"] = [[main]];
G2L["95"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.windows.utils.window.main.TextLabel
G2L["96"] = Instance.new("TextLabel", G2L["95"]);
G2L["96"]["TextWrapped"] = true;
G2L["96"]["BorderSizePixel"] = 0;
G2L["96"]["TextSize"] = 14;
G2L["96"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["96"]["TextTransparency"] = 0.5;
G2L["96"]["TextScaled"] = true;
G2L["96"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["96"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.SemiBold, Enum.FontStyle.Normal);
G2L["96"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["96"]["BackgroundTransparency"] = 1;
G2L["96"]["Size"] = UDim2.new(0.5, 0, 0.04138, 0);
G2L["96"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["96"]["Text"] = [[Shadow]];
G2L["96"]["Position"] = UDim2.new(0.04074, 0, 0.06036, 0);


-- StarterGui.Shadow.main.windows.utils.window.main.TextLabel
G2L["97"] = Instance.new("TextLabel", G2L["95"]);
G2L["97"]["TextWrapped"] = true;
G2L["97"]["BorderSizePixel"] = 0;
G2L["97"]["TextSize"] = 14;
G2L["97"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["97"]["TextTransparency"] = 0.3;
G2L["97"]["TextScaled"] = true;
G2L["97"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["97"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["97"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["97"]["BackgroundTransparency"] = 1;
G2L["97"]["Size"] = UDim2.new(0.5, 0, 0.07, 0);
G2L["97"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["97"]["Text"] = [[Hot Scripts]];
G2L["97"]["Position"] = UDim2.new(0.04074, 0, 0.1006, 0);


-- StarterGui.Shadow.main.windows.utils.window.main.hot
G2L["98"] = Instance.new("ScrollingFrame", G2L["95"]);
G2L["98"]["Active"] = true;
G2L["98"]["ScrollingDirection"] = Enum.ScrollingDirection.X;
G2L["98"]["BorderSizePixel"] = 0;
G2L["98"]["CanvasSize"] = UDim2.new(0, 0, 0, 0);
G2L["98"]["Name"] = [[hot]];
G2L["98"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["98"]["AutomaticCanvasSize"] = Enum.AutomaticSize.X;
G2L["98"]["Size"] = UDim2.new(0.96033, 0, 0.28361, 0);
G2L["98"]["ScrollBarImageColor3"] = Color3.fromRGB(0, 0, 0);
G2L["98"]["Position"] = UDim2.new(0.03967, 0, 0.20483, 0);
G2L["98"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["98"]["ScrollBarThickness"] = 0;
G2L["98"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.windows.utils.window.main.hot.UIListLayout
G2L["99"] = Instance.new("UIListLayout", G2L["98"]);
G2L["99"]["Padding"] = UDim.new(0.02, 0);
G2L["99"]["FillDirection"] = Enum.FillDirection.Horizontal;


-- StarterGui.Shadow.main.windows.utils.window.main.TextLabel
G2L["9a"] = Instance.new("TextLabel", G2L["95"]);
G2L["9a"]["TextWrapped"] = true;
G2L["9a"]["BorderSizePixel"] = 0;
G2L["9a"]["TextSize"] = 14;
G2L["9a"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["9a"]["TextTransparency"] = 0.5;
G2L["9a"]["TextScaled"] = true;
G2L["9a"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["9a"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.SemiBold, Enum.FontStyle.Normal);
G2L["9a"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["9a"]["BackgroundTransparency"] = 1;
G2L["9a"]["Size"] = UDim2.new(0.5, 0, 0.04138, 0);
G2L["9a"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["9a"]["Text"] = [[Shadow Windows]];
G2L["9a"]["Position"] = UDim2.new(0.04074, 0, 0.54945, 0);


-- StarterGui.Shadow.main.windows.utils.window.main.Frame
G2L["9b"] = Instance.new("Frame", G2L["95"]);
G2L["9b"]["BorderSizePixel"] = 0;
G2L["9b"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["9b"]["Size"] = UDim2.new(0.92593, 0, 0.26897, 0);
G2L["9b"]["Position"] = UDim2.new(0.04, 0, 0.65, 0);
G2L["9b"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["9b"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.windows.utils.window.main.Frame.Frame
G2L["9c"] = Instance.new("Frame", G2L["9b"]);
G2L["9c"]["BorderSizePixel"] = 0;
G2L["9c"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["9c"]["Size"] = UDim2.new(1, 0, 1, 0);
G2L["9c"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["9c"]["BackgroundTransparency"] = 0.7;


-- StarterGui.Shadow.main.windows.utils.window.main.Frame.Frame.UICorner
G2L["9d"] = Instance.new("UICorner", G2L["9c"]);
G2L["9d"]["CornerRadius"] = UDim.new(0.15, 0);


-- StarterGui.Shadow.main.windows.utils.window.main.Frame.Frame.UIGradient
G2L["9e"] = Instance.new("UIGradient", G2L["9c"]);
G2L["9e"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(36, 36, 42)),ColorSequenceKeypoint.new(0.277, Color3.fromRGB(24, 24, 28)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(16, 16, 20))};


-- StarterGui.Shadow.main.windows.utils.window.main.Frame.ImageLabel
G2L["9f"] = Instance.new("ImageLabel", G2L["9b"]);
G2L["9f"]["BorderSizePixel"] = 0;
G2L["9f"]["SliceCenter"] = Rect.new(0, 0, 1, 1);
G2L["9f"]["SliceScale"] = 5;
G2L["9f"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["9f"]["ImageTransparency"] = 0.7;
G2L["9f"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["9f"]["Image"] = [[rbxassetid://96722461967569]];
G2L["9f"]["TileSize"] = UDim2.new(1.5, 0, 1.5, 0);
G2L["9f"]["Size"] = UDim2.new(1, 0, 1, 0);
G2L["9f"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["9f"]["BackgroundTransparency"] = 1;
G2L["9f"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.utils.window.main.Frame.ImageLabel.UIGradient
G2L["a0"] = Instance.new("UIGradient", G2L["9f"]);
G2L["a0"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(36, 36, 42)),ColorSequenceKeypoint.new(0.277, Color3.fromRGB(24, 24, 28)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(16, 16, 20))};


-- StarterGui.Shadow.main.windows.utils.window.main.Frame.ImageLabel.UICorner
G2L["a1"] = Instance.new("UICorner", G2L["9f"]);
G2L["a1"]["CornerRadius"] = UDim.new(0.15, 0);


-- StarterGui.Shadow.main.windows.utils.window.main.Frame.TextLabel
G2L["a2"] = Instance.new("TextLabel", G2L["9b"]);
G2L["a2"]["TextWrapped"] = true;
G2L["a2"]["BorderSizePixel"] = 0;
G2L["a2"]["TextSize"] = 14;
G2L["a2"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["a2"]["TextTransparency"] = 0.2;
G2L["a2"]["TextScaled"] = true;
G2L["a2"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["a2"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["a2"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["a2"]["BackgroundTransparency"] = 1;
G2L["a2"]["Size"] = UDim2.new(0.5, 0, 0.23, 0);
G2L["a2"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["a2"]["Text"] = [[Shadow External]];
G2L["a2"]["Position"] = UDim2.new(0.22, 0, 0.30327, 0);


-- StarterGui.Shadow.main.windows.utils.window.main.Frame.TextLabel
G2L["a3"] = Instance.new("TextLabel", G2L["9b"]);
G2L["a3"]["TextWrapped"] = true;
G2L["a3"]["BorderSizePixel"] = 0;
G2L["a3"]["TextSize"] = 14;
G2L["a3"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["a3"]["TextTransparency"] = 0.3;
G2L["a3"]["TextScaled"] = true;
G2L["a3"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["a3"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.SemiBold, Enum.FontStyle.Normal);
G2L["a3"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["a3"]["BackgroundTransparency"] = 1;
G2L["a3"]["Size"] = UDim2.new(0.5, 0, 0.17, 0);
G2L["a3"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["a3"]["Text"] = [[15+ Supported games]];
G2L["a3"]["Position"] = UDim2.new(0.22, 0, 0.55989, 0);


-- StarterGui.Shadow.main.windows.utils.window.main.Frame.ImageLabel
G2L["a4"] = Instance.new("ImageLabel", G2L["9b"]);
G2L["a4"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["a4"]["BorderSizePixel"] = 0;
G2L["a4"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
applyLogo(G2L["a4"])
G2L["a4"]["ImageTransparency"] = 0;
G2L["a4"]["Visible"] = true;
G2L["a4"]["Size"] = UDim2.new(0.55, 0, 0.55, 0);
G2L["a4"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["a4"]["BackgroundTransparency"] = 1;
G2L["a4"]["Position"] = UDim2.new(0.04, 0, 0.25, 0);
G2L["a4"]["ScaleType"] = Enum.ScaleType.Fit;


-- StarterGui.Shadow.main.windows.utils.window.main.Frame.ImageLabel.UICorner
G2L["a5"] = Instance.new("UICorner", G2L["a4"]);
G2L["a5"]["CornerRadius"] = UDim.new(0.4, 0);


-- StarterGui.Shadow.main.windows.utils.window.main.Frame.copywin
G2L["a6"] = Instance.new("ImageButton", G2L["9b"]);
G2L["a6"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["a6"]["BorderSizePixel"] = 0;
G2L["a6"]["ImageTransparency"] = 0.3;
G2L["a6"]["BackgroundTransparency"] = 1;
G2L["a6"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["a6"]["Image"] = ic("copy", [[rbxassetid://10709812159]]); -- Lucide copy
G2L["a6"]["Size"] = UDim2.new(0.3, 0, 0.3, 0);
G2L["a6"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["a6"]["Name"] = [[copywin]];
G2L["a6"]["Position"] = UDim2.new(0.87615, 0, 0.34993, 0);


-- StarterGui.Shadow.main.windows.utils.window.settings
G2L["a7"] = Instance.new("CanvasGroup", G2L["93"]);
G2L["a7"]["BorderSizePixel"] = 0;
G2L["a7"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["a7"]["Size"] = UDim2.new(1, 0, 1, 0);
G2L["a7"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["a7"]["Name"] = [[settings]];
G2L["a7"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.windows.utils.window.settings.options
G2L["a8"] = Instance.new("ScrollingFrame", G2L["a7"]);
G2L["a8"]["Active"] = true;
G2L["a8"]["BorderSizePixel"] = 0;
G2L["a8"]["ElasticBehavior"] = Enum.ElasticBehavior.Never;
G2L["a8"]["Name"] = [[options]];
G2L["a8"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["a8"]["AutomaticCanvasSize"] = Enum.AutomaticSize.Y;
G2L["a8"]["Size"] = UDim2.new(1, 0, 1, 0);
G2L["a8"]["ScrollBarImageColor3"] = Color3.fromRGB(0, 0, 0);
G2L["a8"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["a8"]["ScrollBarThickness"] = 0;
G2L["a8"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.windows.utils.window.settings.options.playerinfo
G2L["a9"] = Instance.new("LocalScript", G2L["a8"]);
G2L["a9"]["Name"] = [[playerinfo]];


-- StarterGui.Shadow.main.windows.utils.window.settings.options.TextLabel
G2L["aa"] = Instance.new("TextLabel", G2L["a8"]);
G2L["aa"]["TextWrapped"] = true;
G2L["aa"]["BorderSizePixel"] = 0;
G2L["aa"]["TextSize"] = 14;
G2L["aa"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["aa"]["TextTransparency"] = 0.5;
G2L["aa"]["TextScaled"] = true;
G2L["aa"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["aa"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.SemiBold, Enum.FontStyle.Normal);
G2L["aa"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["aa"]["BackgroundTransparency"] = 1;
G2L["aa"]["Size"] = UDim2.new(0.5, 0, 0.04138, 0);
G2L["aa"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["aa"]["Text"] = [[Shadow]];
G2L["aa"]["Position"] = UDim2.new(0.04074, 0, 0.06036, 0);


-- StarterGui.Shadow.main.windows.utils.window.settings.options.TextLabel
G2L["ab"] = Instance.new("TextLabel", G2L["a8"]);
G2L["ab"]["TextWrapped"] = true;
G2L["ab"]["BorderSizePixel"] = 0;
G2L["ab"]["TextSize"] = 14;
G2L["ab"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["ab"]["TextTransparency"] = 0.3;
G2L["ab"]["TextScaled"] = true;
G2L["ab"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["ab"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["ab"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["ab"]["BackgroundTransparency"] = 1;
G2L["ab"]["Size"] = UDim2.new(0.5, 0, 0.07, 0);
G2L["ab"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["ab"]["Text"] = [[Settings]];
G2L["ab"]["Position"] = UDim2.new(0.04074, 0, 0.1006, 0);


-- StarterGui.Shadow.main.windows.utils.window.settings.options.settings
G2L["ac"] = Instance.new("Frame", G2L["a8"]);
G2L["ac"]["BorderSizePixel"] = 0;
G2L["ac"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["ac"]["Size"] = UDim2.new(0.95, 0, 1, 0);
G2L["ac"]["Position"] = UDim2.new(0.025, 0, 0.2, 0);
G2L["ac"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["ac"]["Name"] = [[settings]];
G2L["ac"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.windows.utils.window.settings.options.settings.UIListLayout
G2L["ad"] = Instance.new("UIListLayout", G2L["ac"]);
G2L["ad"]["Padding"] = UDim.new(0.02, 0);


-- StarterGui.Shadow.main.windows.utils.window.about
G2L["ae"] = Instance.new("CanvasGroup", G2L["93"]);
G2L["ae"]["Visible"] = false;
G2L["ae"]["BorderSizePixel"] = 0;
G2L["ae"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["ae"]["Size"] = UDim2.new(1, 0, 1, 0);
G2L["ae"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["ae"]["Name"] = [[about]];
G2L["ae"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame
G2L["af"] = Instance.new("ScrollingFrame", G2L["ae"]);
G2L["af"]["Active"] = true;
G2L["af"]["ScrollingDirection"] = Enum.ScrollingDirection.Y;
G2L["af"]["BorderSizePixel"] = 0;
G2L["af"]["CanvasSize"] = UDim2.new(0, 0, 1.27, 0);
G2L["af"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["af"]["AutomaticCanvasSize"] = Enum.AutomaticSize.Y;
G2L["af"]["Size"] = UDim2.new(1, 0, 1, 0);
G2L["af"]["ScrollBarImageColor3"] = Color3.fromRGB(0, 0, 0);
G2L["af"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["af"]["ScrollBarThickness"] = 0;
G2L["af"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.logo
G2L["b0"] = Instance.new("ImageLabel", G2L["af"]);
G2L["b0"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["b0"]["BorderSizePixel"] = 0;
G2L["b0"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["b0"]["ImageTransparency"] = 1;
G2L["b0"]["ImageColor3"] = Color3.fromRGB(152, 77, 255);
G2L["b0"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["b0"]["Image"] = [[]];
G2L["b0"]["Size"] = UDim2.new(0.33, 0, 0.3, 0);
G2L["b0"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["b0"]["BackgroundTransparency"] = 1;
G2L["b0"]["Visible"] = false;
G2L["b0"]["Name"] = [[logo]];
G2L["b0"]["Position"] = UDim2.new(0.5, 0, 0.4, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame
G2L["b1"] = Instance.new("Frame", G2L["af"]);
G2L["b1"]["BorderSizePixel"] = 0;
G2L["b1"]["BackgroundColor3"] = Color3.fromRGB(6767, 6767, 6767);
G2L["b1"]["Size"] = UDim2.new(0.47, 0, 0.17, 0);
G2L["b1"]["Position"] = UDim2.new(0.02382, 0, 0.84919, 0);
G2L["b1"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["b1"]["BackgroundTransparency"] = 0.6;


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.UICorner
G2L["b2"] = Instance.new("UICorner", G2L["b1"]);
G2L["b2"]["CornerRadius"] = UDim.new(0.065, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.UIGradient
G2L["b3"] = Instance.new("UIGradient", G2L["b1"]);
G2L["b3"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(36, 36, 42)),ColorSequenceKeypoint.new(0.277, Color3.fromRGB(24, 24, 28)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(16, 16, 20))};


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.ImageLabel
-- X4V profile picture (Founder)
G2L["b4"] = Instance.new("ImageLabel", G2L["b1"]);
G2L["b4"]["Name"] = [[X4V_PFP]];
G2L["b4"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["b4"]["BorderSizePixel"] = 0;
G2L["b4"]["BackgroundTransparency"] = 1;
G2L["b4"]["ImageTransparency"] = 0;
G2L["b4"]["ScaleType"] = Enum.ScaleType.Crop;
G2L["b4"]["Image"] = [[https://cdn.discordapp.com/avatars/1149740153850581054/d01ab01f8631c7efb10b44b3a1bfd038.webp?size=3072]];
G2L["b4"]["Size"] = UDim2.new(0.58, 0, 0.58, 0);
G2L["b4"]["Position"] = UDim2.new(0.045, 0, 0.21, 0);
G2L["b4"]["ZIndex"] = 5;

-- Circular crop for X4V's profile picture
G2L["b5"] = Instance.new("UICorner", G2L["b4"]);
G2L["b5"]["CornerRadius"] = UDim.new(1, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.TextLabel
G2L["b6"] = Instance.new("TextLabel", G2L["b1"]);
G2L["b6"]["TextWrapped"] = true;
G2L["b6"]["BorderSizePixel"] = 0;
G2L["b6"]["TextSize"] = 14;
G2L["b6"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["b6"]["TextScaled"] = true;
G2L["b6"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["b6"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["b6"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["b6"]["BackgroundTransparency"] = 1;
G2L["b6"]["Size"] = UDim2.new(0.5, 0, 0.35, 0);
G2L["b6"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["b6"]["Text"] = [[X4V]];
G2L["b6"]["Position"] = UDim2.new(0.214, 0, 0.45523, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.TextLabel
G2L["b7"] = Instance.new("TextLabel", G2L["b1"]);
G2L["b7"]["TextWrapped"] = true;
G2L["b7"]["BorderSizePixel"] = 0;
G2L["b7"]["TextSize"] = 14;
G2L["b7"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["b7"]["TextTransparency"] = 0.3;
G2L["b7"]["TextScaled"] = true;
G2L["b7"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["b7"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["b7"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["b7"]["BackgroundTransparency"] = 1;
G2L["b7"]["Size"] = UDim2.new(0.5, 0, 0.23377, 0);
G2L["b7"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["b7"]["Text"] = [[Founder & Scripter]];
G2L["b7"]["Position"] = UDim2.new(0.21681, 0, 0.22146, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame
G2L["b8"] = Instance.new("Frame", G2L["af"]);
G2L["b8"]["BorderSizePixel"] = 0;
G2L["b8"]["BackgroundColor3"] = Color3.fromRGB(6767, 6767, 6767);
G2L["b8"]["Size"] = UDim2.new(0.47, 0, 0.17, 0);
G2L["b8"]["Position"] = UDim2.new(0.504, 0, 0.849, 0);
G2L["b8"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["b8"]["BackgroundTransparency"] = 0.6;


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.UICorner
G2L["b9"] = Instance.new("UICorner", G2L["b8"]);
G2L["b9"]["CornerRadius"] = UDim.new(0.065, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.UIGradient
G2L["ba"] = Instance.new("UIGradient", G2L["b8"]);
G2L["ba"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(24, 24, 28)),ColorSequenceKeypoint.new(0.303, Color3.fromRGB(20, 20, 24)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(14, 14, 17))};


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.TextLabel
G2L["bb"] = Instance.new("TextLabel", G2L["b8"]);
G2L["bb"]["TextWrapped"] = true;
G2L["bb"]["BorderSizePixel"] = 0;
G2L["bb"]["TextSize"] = 14;
G2L["bb"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["bb"]["TextTransparency"] = 0.3;
G2L["bb"]["TextScaled"] = true;
G2L["bb"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["bb"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["bb"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["bb"]["BackgroundTransparency"] = 1;
G2L["bb"]["Size"] = UDim2.new(0.5, 0, 0.23377, 0);
G2L["bb"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["bb"]["Text"] = [[UI Designer]];
G2L["bb"]["Position"] = UDim2.new(0.21681, 0, 0.22146, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.TextLabel
G2L["bc"] = Instance.new("TextLabel", G2L["b8"]);
G2L["bc"]["TextWrapped"] = true;
G2L["bc"]["BorderSizePixel"] = 0;
G2L["bc"]["TextSize"] = 14;
G2L["bc"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["bc"]["TextScaled"] = true;
G2L["bc"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["bc"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["bc"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["bc"]["BackgroundTransparency"] = 1;
G2L["bc"]["Size"] = UDim2.new(0.5, 0, 0.35, 0);
G2L["bc"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["bc"]["Text"] = [[Shahsy]];
G2L["bc"]["Position"] = UDim2.new(0.214, 0, 0.45523, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.ImageLabel
-- Shahsy profile picture (UI Designer)
G2L["bd"] = Instance.new("ImageLabel", G2L["b8"]);
G2L["bd"]["Name"] = [[Shahsy_PFP]];
G2L["bd"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["bd"]["BorderSizePixel"] = 0;
G2L["bd"]["BackgroundTransparency"] = 1;
G2L["bd"]["ImageTransparency"] = 0;
G2L["bd"]["ScaleType"] = Enum.ScaleType.Crop;
G2L["bd"]["Image"] = [[https://cdn.discordapp.com/avatars/1422292740796059728/33e5555258db59946a23764d49fb482a.webp?size=3072]];
G2L["bd"]["Size"] = UDim2.new(0.58, 0, 0.58, 0);
G2L["bd"]["Position"] = UDim2.new(0.045, 0, 0.21, 0);
G2L["bd"]["ZIndex"] = 5;

-- Circular crop for Shahsy's profile picture
G2L["be"] = Instance.new("UICorner", G2L["bd"]);
G2L["be"]["CornerRadius"] = UDim.new(1, 0);


-- Load Discord avatars as local custom assets (executor environments that support file APIs)
local function ShadowLoadAvatar(imageLabel, imageUrl, fileName)
    task.spawn(function()
        local success, asset = pcall(function()
            local assetGetter = getcustomasset or getsynasset
            assert(type(writefile) == "function", "writefile is unavailable")
            assert(type(assetGetter) == "function", "custom asset loader is unavailable")

            if type(isfile) ~= "function" or not isfile(fileName) then
                local imageData = httpget(imageUrl)
                assert(type(imageData) == "string" and #imageData > 0, "avatar download returned no data")
                writefile(fileName, imageData)
            end

            return assetGetter(fileName)
        end)

        if success and asset then
            imageLabel.Image = asset
        else
            warn("[Shadow] Could not load avatar " .. fileName .. ": " .. tostring(asset))
        end
    end)
end

ShadowLoadAvatar(G2L["b4"], [[https://cdn.discordapp.com/avatars/1149740153850581054/d01ab01f8631c7efb10b44b3a1bfd038.webp?size=3072]], "shadow_x4v_avatar.webp")
ShadowLoadAvatar(G2L["bd"], [[https://cdn.discordapp.com/avatars/1422292740796059728/33e5555258db59946a23764d49fb482a.webp?size=3072]], "shadow_shahsy_avatar.webp")


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.ImageLabel
G2L["bf"] = Instance.new("ImageLabel", G2L["b8"]);
G2L["bf"]["SizeConstraint"] = Enum.SizeConstraint.RelativeXX;
G2L["bf"]["BorderSizePixel"] = 0;
G2L["bf"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["bf"]["Image"] = [[]];
G2L["bf"]["ImageTransparency"] = 1;
G2L["bf"]["Size"] = UDim2.new(0.05, 0, 0.05, 0);
G2L["bf"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["bf"]["BackgroundTransparency"] = 1;
G2L["bf"]["Position"] = UDim2.new(0.03952, 0, 0.20991, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame
G2L["c0"] = Instance.new("ImageButton", G2L["af"]);
G2L["c0"]["Active"] = false;
G2L["c0"]["BorderSizePixel"] = 0;
G2L["c0"]["ScaleType"] = Enum.ScaleType.Crop;
G2L["c0"]["ImageTransparency"] = 0.5;
G2L["c0"]["BackgroundTransparency"] = 0.6;
G2L["c0"]["BackgroundColor3"] = Color3.fromRGB(6767, 6767, 6767);
G2L["c0"]["Selectable"] = false;
G2L["c0"]["Image"] = [[]];
G2L["c0"]["ImageTransparency"] = 1;
G2L["c0"]["Size"] = UDim2.new(0.47, 0, 0.5, 0);
G2L["c0"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["c0"]["Name"] = [[Frame]];
G2L["c0"]["Position"] = UDim2.new(0.024, 0, 1.04, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.UICorner
G2L["c1"] = Instance.new("UICorner", G2L["c0"]);
G2L["c1"]["CornerRadius"] = UDim.new(0.03, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.UIGradient
G2L["c2"] = Instance.new("UIGradient", G2L["c0"]);
G2L["c2"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(40, 40, 46)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(16, 16, 20))};


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.TextLabel
G2L["c3"] = Instance.new("TextLabel", G2L["c0"]);
G2L["c3"]["TextWrapped"] = true;
G2L["c3"]["BorderSizePixel"] = 0;
G2L["c3"]["TextSize"] = 14;
G2L["c3"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["c3"]["TextTransparency"] = 0.3;
G2L["c3"]["TextScaled"] = true;
G2L["c3"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["c3"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["c3"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["c3"]["BackgroundTransparency"] = 1;
G2L["c3"]["Size"] = UDim2.new(0.5, 0, 0.10827, 0);
G2L["c3"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["c3"]["Text"] = [[Discord]];
G2L["c3"]["Position"] = UDim2.new(0.04224, 0, 0.07923, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.TextLabel
G2L["c4"] = Instance.new("TextLabel", G2L["c0"]);
G2L["c4"]["TextWrapped"] = true;
G2L["c4"]["BorderSizePixel"] = 0;
G2L["c4"]["TextSize"] = 14;
G2L["c4"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["c4"]["TextTransparency"] = 0.1;
G2L["c4"]["TextScaled"] = true;
G2L["c4"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["c4"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["c4"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["c4"]["BackgroundTransparency"] = 1;
G2L["c4"]["Size"] = UDim2.new(0.57039, 0, 0.13755, 0);
G2L["c4"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["c4"]["Text"] = [[Shadow]];
G2L["c4"]["Position"] = UDim2.new(0.04224, 0, 0.71508, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.TextLabel
G2L["c5"] = Instance.new("TextLabel", G2L["c0"]);
G2L["c5"]["TextWrapped"] = true;
G2L["c5"]["BorderSizePixel"] = 0;
G2L["c5"]["TextSize"] = 14;
G2L["c5"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["c5"]["TextTransparency"] = 0.3;
G2L["c5"]["TextScaled"] = true;
G2L["c5"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["c5"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["c5"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["c5"]["BackgroundTransparency"] = 1;
G2L["c5"]["Size"] = UDim2.new(0.517, 0, 0.065, 0);
G2L["c5"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["c5"]["Text"] = [[.gg/AgME4JQdxB]];
G2L["c5"]["Position"] = UDim2.new(0.04224, 0, 0.84895, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.copydiscord
G2L["c6"] = Instance.new("ImageButton", G2L["c0"]);
G2L["c6"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["c6"]["BorderSizePixel"] = 0;
G2L["c6"]["ImageTransparency"] = 0.7;
G2L["c6"]["BackgroundTransparency"] = 1;
G2L["c6"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["c6"]["Image"] = ic("copy", [[rbxassetid://10709812159]]); -- Lucide copy
G2L["c6"]["Size"] = UDim2.new(0.1, 0, 0.1, 0);
G2L["c6"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["c6"]["Name"] = [[copydiscord]];
G2L["c6"]["Position"] = UDim2.new(0.86163, 0, 0.07948, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame
G2L["c7"] = Instance.new("Frame", G2L["af"]);
G2L["c7"]["BorderSizePixel"] = 0;
G2L["c7"]["BackgroundColor3"] = Color3.fromRGB(101, 101, 101);
G2L["c7"]["ClipsDescendants"] = true;
G2L["c7"]["Size"] = UDim2.new(0.47, 0, 0.5, 0);
G2L["c7"]["Position"] = UDim2.new(0.504, 0, 1.04, 0);
G2L["c7"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["c7"]["BackgroundTransparency"] = 0.55;


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.ImageLabel
G2L["c8"] = Instance.new("ImageLabel", G2L["c7"]);
G2L["c8"]["BorderSizePixel"] = 0;
G2L["c8"]["ScaleType"] = Enum.ScaleType.Crop;
G2L["c8"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["c8"]["ResampleMode"] = Enum.ResamplerMode.Pixelated;
G2L["c8"]["Image"] = [[]];
G2L["c8"]["Size"] = UDim2.new(1, 0, 1, 0);
G2L["c8"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["c8"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.ImageLabel.UIGradient
G2L["c9"] = Instance.new("UIGradient", G2L["c7"]);
G2L["c9"]["Rotation"] = 90;
G2L["c9"]["Transparency"] = NumberSequence.new{NumberSequenceKeypoint.new(0.000, 0.65),NumberSequenceKeypoint.new(1.000, 0.65)};
G2L["c9"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(40, 40, 46)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(16, 16, 20))};


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.ImageLabel.UICorner
G2L["ca"] = Instance.new("UICorner", G2L["c7"]);
G2L["ca"]["CornerRadius"] = UDim.new(0.03, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.TextLabel
G2L["cb"] = Instance.new("TextLabel", G2L["c7"]);
G2L["cb"]["TextWrapped"] = true;
G2L["cb"]["BorderSizePixel"] = 0;
G2L["cb"]["TextSize"] = 14;
G2L["cb"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["cb"]["TextTransparency"] = 0.3;
G2L["cb"]["TextScaled"] = true;
G2L["cb"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["cb"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["cb"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["cb"]["BackgroundTransparency"] = 1;
G2L["cb"]["Size"] = UDim2.new(0.5, 0, 0.10827, 0);
G2L["cb"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["cb"]["Text"] = [[Youtube]];
G2L["cb"]["Position"] = UDim2.new(0.04224, 0, 0.07923, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.TextLabel
G2L["cc"] = Instance.new("TextLabel", G2L["c7"]);
G2L["cc"]["TextWrapped"] = true;
G2L["cc"]["BorderSizePixel"] = 0;
G2L["cc"]["TextSize"] = 14;
G2L["cc"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["cc"]["TextTransparency"] = 0.1;
G2L["cc"]["TextScaled"] = true;
G2L["cc"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["cc"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["cc"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["cc"]["BackgroundTransparency"] = 1;
G2L["cc"]["Size"] = UDim2.new(0.51689, 0, 0.13755, 0);
G2L["cc"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["cc"]["Text"] = [[Shadow - Team dev]];
G2L["cc"]["Position"] = UDim2.new(0.04224, 0, 0.71508, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.TextLabel
G2L["cd"] = Instance.new("TextLabel", G2L["c7"]);
G2L["cd"]["TextWrapped"] = true;
G2L["cd"]["BorderSizePixel"] = 0;
G2L["cd"]["TextSize"] = 14;
G2L["cd"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["cd"]["TextTransparency"] = 0.3;
G2L["cd"]["TextScaled"] = true;
G2L["cd"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["cd"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["cd"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["cd"]["BackgroundTransparency"] = 1;
G2L["cd"]["Size"] = UDim2.new(0.517, 0, 0.065, 0);
G2L["cd"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["cd"]["Text"] = [[@X4V]];
G2L["cd"]["Position"] = UDim2.new(0.04224, 0, 0.84895, 0);


-- StarterGui.Shadow.main.windows.utils.window.about.ScrollingFrame.Frame.robloxicon
G2L["ce"] = Instance.new("ImageButton", G2L["c7"]);
G2L["ce"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["ce"]["BorderSizePixel"] = 0;
G2L["ce"]["ImageTransparency"] = 1;
G2L["ce"]["BackgroundTransparency"] = 1;
G2L["ce"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["ce"]["Image"] = [[]];
G2L["ce"]["Size"] = UDim2.new(0.1, 0, 0.1, 0);
G2L["ce"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["ce"]["Name"] = [[youtubeIconButton]];
G2L["ce"]["Position"] = UDim2.new(0.86163, 0, 0.07948, 0);


-- YouTube mark (native Roblox UI, no external image/background)
G2L["youtubeMark"] = Instance.new("Frame", G2L["c7"]);
G2L["youtubeMark"]["Name"] = [[youtubeMark]];
G2L["youtubeMark"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["youtubeMark"]["Position"] = UDim2.new(0.87, 0, 0.15, 0);
G2L["youtubeMark"]["Size"] = UDim2.new(0.12, 0, 0.12, 0);
G2L["youtubeMark"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["youtubeMark"]["BackgroundTransparency"] = 0.08;
G2L["youtubeMark"]["BorderSizePixel"] = 0;
G2L["youtubeMark"]["ZIndex"] = 5;
G2L["youtubeMarkCorner"] = Instance.new("UICorner", G2L["youtubeMark"]);
G2L["youtubeMarkCorner"]["CornerRadius"] = UDim.new(0.35, 0);

G2L["youtubePlay"] = Instance.new("TextLabel", G2L["youtubeMark"]);
G2L["youtubePlay"]["BackgroundTransparency"] = 1;
G2L["youtubePlay"]["Size"] = UDim2.new(1, 0, 1, 0);
G2L["youtubePlay"]["Position"] = UDim2.new(0, 0, 0, 0);
G2L["youtubePlay"]["Text"] = [[▶]];
G2L["youtubePlay"]["TextColor3"] = Color3.fromRGB(83, 62, 130);
G2L["youtubePlay"]["Font"] = Enum.Font.GothamBold;
G2L["youtubePlay"]["TextScaled"] = true;
G2L["youtubePlay"]["ZIndex"] = 6;

-- StarterGui.Shadow.main.windows.utils.window.UIGradient
G2L["cf"] = Instance.new("UIGradient", G2L["93"]);
G2L["cf"]["Rotation"] = 53;
G2L["cf"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(130, 130, 130))};


-- StarterGui.Shadow.main.windows.utils.window.UIStroke
G2L["d0"] = Instance.new("UIStroke", G2L["93"]);
G2L["d0"]["Transparency"] = 0.5;
G2L["d0"]["Color"] = Color3.fromRGB(255, 255, 255);
G2L["d0"]["ApplyStrokeMode"] = Enum.ApplyStrokeMode.Border;
pcall(function() G2L["d0"]["BorderStrokePosition"] = Enum.BorderStrokePosition.Inner end)


-- StarterGui.Shadow.main.windows.utils.window.UIStroke.UIGradient
G2L["d1"] = Instance.new("UIGradient", G2L["d0"]);
G2L["d1"]["Rotation"] = -106;
G2L["d1"]["Transparency"] = NumberSequence.new{NumberSequenceKeypoint.new(0.000, 0.6),NumberSequenceKeypoint.new(1.000, 0.6)};
G2L["d1"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(87, 87, 87))};


-- StarterGui.Shadow.main.windows.utils.window.decor
G2L["d2"] = Instance.new("ImageLabel", G2L["93"]);
G2L["d2"]["ZIndex"] = 0;
G2L["d2"]["BorderSizePixel"] = 0;
G2L["d2"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["d2"]["ImageTransparency"] = 0.93;
G2L["d2"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["d2"]["Image"] = [[rbxassetid://96722461967569]];
G2L["d2"]["Size"] = UDim2.new(1.05, 0, 1, 0);
G2L["d2"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["d2"]["BackgroundTransparency"] = 1;
G2L["d2"]["Name"] = [[decor]];
G2L["d2"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.utils.songlist
G2L["d3"] = Instance.new("CanvasGroup", G2L["92"]);
G2L["d3"]["BorderSizePixel"] = 0;
G2L["d3"]["BackgroundColor3"] = Color3.fromRGB(16, 16, 20);
G2L["d3"]["Size"] = UDim2.new(0.3172, 0, 0.74617, 0);
G2L["d3"]["Position"] = UDim2.new(0.68, 0, 0.018, 0);
G2L["d3"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["d3"]["Name"] = [[songlist]];
G2L["d3"]["BackgroundTransparency"] = 0.8;


-- StarterGui.Shadow.main.windows.utils.songlist.UICorner
G2L["d4"] = Instance.new("UICorner", G2L["d3"]);
G2L["d4"]["CornerRadius"] = UDim.new(0.08, 0);


-- StarterGui.Shadow.main.windows.utils.songlist.TextLabel
G2L["d5"] = Instance.new("TextLabel", G2L["d3"]);
G2L["d5"]["TextWrapped"] = true;
G2L["d5"]["BorderSizePixel"] = 0;
G2L["d5"]["TextSize"] = 14;
G2L["d5"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["d5"]["TextTransparency"] = 0.5;
G2L["d5"]["TextScaled"] = true;
G2L["d5"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["d5"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.SemiBold, Enum.FontStyle.Normal);
G2L["d5"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["d5"]["BackgroundTransparency"] = 1;
G2L["d5"]["Size"] = UDim2.new(0.5, 0, 0.04138, 0);
G2L["d5"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["d5"]["Text"] = [[Music Player]];
G2L["d5"]["Position"] = UDim2.new(0.07926, 0, 0.05633, 0);


-- StarterGui.Shadow.main.windows.utils.songlist.TextLabel
G2L["d6"] = Instance.new("TextLabel", G2L["d3"]);
G2L["d6"]["TextWrapped"] = true;
G2L["d6"]["BorderSizePixel"] = 0;
G2L["d6"]["TextSize"] = 14;
G2L["d6"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["d6"]["TextTransparency"] = 0.3;
G2L["d6"]["TextScaled"] = true;
G2L["d6"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["d6"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["d6"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["d6"]["BackgroundTransparency"] = 1;
G2L["d6"]["Size"] = UDim2.new(0.5, 0, 0.07, 0);
G2L["d6"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["d6"]["Text"] = [[Your Songs]];
G2L["d6"]["Position"] = UDim2.new(0.07926, 0, 0.1006, 0);


-- StarterGui.Shadow.main.windows.utils.songlist.songs
G2L["d7"] = Instance.new("ScrollingFrame", G2L["d3"]);
G2L["d7"]["Active"] = true;
G2L["d7"]["BorderSizePixel"] = 0;
G2L["d7"]["Name"] = [[songs]];
G2L["d7"]["ScrollBarImageTransparency"] = 0.5;
G2L["d7"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["d7"]["Size"] = UDim2.new(0.88074, 0, 0.8, 0);
G2L["d7"]["ScrollBarImageColor3"] = Color3.fromRGB(16, 16, 20);
G2L["d7"]["Position"] = UDim2.new(0.07926, 0, 0.2, 0);
G2L["d7"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["d7"]["BackgroundTransparency"] = 1;
G2L['d7'].VerticalScrollBarPosition=Enum.VerticalScrollBarPosition.Right

-- StarterGui.Shadow.main.windows.utils.songlist.songs.songslayout
G2L["d8"] = Instance.new("UIListLayout", G2L["d7"]);
G2L["d8"]["Padding"] = UDim.new(0.02, 0);
G2L["d8"]["Name"] = [[songslayout]];


-- StarterGui.Shadow.main.windows.utils.songlist.UIStroke
G2L["d9"] = Instance.new("UIStroke", G2L["d3"]);
G2L["d9"]["Transparency"] = 0.5;
G2L["d9"]["Color"] = Color3.fromRGB(255, 255, 255);
G2L["d9"]["ApplyStrokeMode"] = Enum.ApplyStrokeMode.Border;
pcall(function() G2L["d9"]["BorderStrokePosition"] = Enum.BorderStrokePosition.Inner end)


-- StarterGui.Shadow.main.windows.utils.songlist.UIStroke.UIGradient
G2L["da"] = Instance.new("UIGradient", G2L["d9"]);
G2L["da"]["Rotation"] = -106;
G2L["da"]["Transparency"] = NumberSequence.new{NumberSequenceKeypoint.new(0.000, 0.6),NumberSequenceKeypoint.new(1.000, 0.6)};
G2L["da"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(87, 87, 87))};


-- StarterGui.Shadow.main.windows.utils.songlist.UIGradient
G2L["db"] = Instance.new("UIGradient", G2L["d3"]);
G2L["db"]["Rotation"] = 53;
G2L["db"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(130, 130, 130))};


-- StarterGui.Shadow.main.windows.utils.songlist.decor
G2L["dc"] = Instance.new("ImageLabel", G2L["d3"]);
G2L["dc"]["ZIndex"] = 0;
G2L["dc"]["BorderSizePixel"] = 0;
G2L["dc"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["dc"]["ImageTransparency"] = 0.93;
G2L["dc"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["dc"]["Image"] = [[rbxassetid://96722461967569]];
G2L["dc"]["Size"] = UDim2.new(1.05, 0, 1, 0);
G2L["dc"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["dc"]["BackgroundTransparency"] = 1;
G2L["dc"]["Name"] = [[decor]];
G2L["dc"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.utils.songlist.TextLabel
G2L["dd"] = Instance.new("TextLabel", G2L["d3"]);
G2L["dd"]["TextWrapped"] = true;
G2L["dd"]["BorderSizePixel"] = 0;
G2L["dd"]["TextSize"] = 14;
G2L["dd"]["TextXAlignment"] = Enum.TextXAlignment.Right;
G2L["dd"]["TextTransparency"] = 0.3;
G2L["dd"]["TextScaled"] = true;
G2L["dd"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["dd"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["dd"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["dd"]["BackgroundTransparency"] = 1;
G2L["dd"]["Size"] = UDim2.new(0.5, 0, 0.03, 0);
G2L["dd"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["dd"]["Text"] = [[Workspace/songs]];
G2L["dd"]["Position"] = UDim2.new(0.44563, 0, 0.0484, 0);


-- StarterGui.Shadow.main.windows.utils.music
G2L["de"] = Instance.new("CanvasGroup", G2L["92"]);
G2L["de"]["BorderSizePixel"] = 0;
G2L["de"]["BackgroundColor3"] = Color3.fromRGB(16, 16, 20);
G2L["de"]["Size"] = UDim2.new(0.3172, 0, 0.17156, 0);
G2L["de"]["Position"] = UDim2.new(0.68, 0, 0.802, 0);
G2L["de"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["de"]["Name"] = [[music]];
G2L["de"]["BackgroundTransparency"] = 0.8;


-- StarterGui.Shadow.main.windows.utils.music.UICorner
G2L["df"] = Instance.new("UICorner", G2L["de"]);
G2L["df"]["CornerRadius"] = UDim.new(0.29, 0);


-- StarterGui.Shadow.main.windows.utils.music.songname
G2L["e0"] = Instance.new("TextLabel", G2L["de"]);
G2L["e0"]["TextWrapped"] = true;
G2L["e0"]["BorderSizePixel"] = 0;
G2L["e0"]["TextSize"] = 14;
G2L["e0"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["e0"]["TextTransparency"] = 0.3;
G2L["e0"]["TextScaled"] = true;
G2L["e0"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["e0"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["e0"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["e0"]["BackgroundTransparency"] = 1;
G2L["e0"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["e0"]["Size"] = UDim2.new(0.7034, 0, 0.35, 0);
G2L["e0"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["e0"]["Text"] = [[None Playing]];
G2L["e0"]["Name"] = [[songname]];
G2L["e0"]["Position"] = UDim2.new(0.42639, 0, 0.59532, 0);


-- StarterGui.Shadow.main.windows.utils.music.TextLabel
G2L["e1"] = Instance.new("TextLabel", G2L["de"]);
G2L["e1"]["TextWrapped"] = true;
G2L["e1"]["BorderSizePixel"] = 0;
G2L["e1"]["TextSize"] = 14;
G2L["e1"]["TextXAlignment"] = Enum.TextXAlignment.Left;
G2L["e1"]["TextTransparency"] = 0.6;
G2L["e1"]["TextScaled"] = true;
G2L["e1"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["e1"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.SemiBold, Enum.FontStyle.Normal);
G2L["e1"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["e1"]["BackgroundTransparency"] = 1;
G2L["e1"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["e1"]["Size"] = UDim2.new(0.703, 0, 0.2, 0);
G2L["e1"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["e1"]["Text"] = [[Playing]];
G2L["e1"]["Position"] = UDim2.new(0.42639, 0, 0.3153, 0);


-- StarterGui.Shadow.main.windows.utils.music.musicplay
G2L["e2"] = Instance.new("ImageButton", G2L["de"]);
G2L["e2"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["e2"]["BorderSizePixel"] = 0;
G2L["e2"]["ImageTransparency"] = 0.5;
G2L["e2"]["BackgroundTransparency"] = 1;
G2L["e2"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["e2"]["AnchorPoint"] = Vector2.new(0, 0.5);
G2L["e2"]["Image"] = ic("play", [[rbxassetid://10734923549]]); -- Lucide play
G2L["e2"]["Size"] = UDim2.new(0.3, 0, 0.35, 0);
G2L["e2"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["e2"]["Name"] = [[musicplay]];
G2L["e2"]["Position"] = UDim2.new(0.824, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.utils.music.UIGradient
G2L["e3"] = Instance.new("UIGradient", G2L["de"]);
G2L["e3"]["Rotation"] = 53;
G2L["e3"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(130, 130, 130))};


-- StarterGui.Shadow.main.windows.utils.music.UIStroke
G2L["e4"] = Instance.new("UIStroke", G2L["de"]);
G2L["e4"]["Transparency"] = 0.5;
G2L["e4"]["Color"] = Color3.fromRGB(255, 255, 255);
G2L["e4"]["ApplyStrokeMode"] = Enum.ApplyStrokeMode.Border;
pcall(function() G2L["e4"]["BorderStrokePosition"] = Enum.BorderStrokePosition.Inner end)


-- StarterGui.Shadow.main.windows.utils.music.UIStroke.UIGradient
G2L["e5"] = Instance.new("UIGradient", G2L["e4"]);
G2L["e5"]["Rotation"] = -106;
G2L["e5"]["Transparency"] = NumberSequence.new{NumberSequenceKeypoint.new(0.000, 0.6),NumberSequenceKeypoint.new(1.000, 0.6)};
G2L["e5"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(87, 87, 87))};


-- StarterGui.Shadow.main.windows.utils.music.decor
G2L["e6"] = Instance.new("ImageLabel", G2L["de"]);
G2L["e6"]["BorderSizePixel"] = 0;
G2L["e6"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["e6"]["ImageTransparency"] = 0.93;
G2L["e6"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["e6"]["Image"] = [[rbxassetid://96722461967569]];
G2L["e6"]["Size"] = UDim2.new(1.05, 0, 1, 0);
G2L["e6"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["e6"]["BackgroundTransparency"] = 1;
G2L["e6"]["Name"] = [[decor]];
G2L["e6"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.utils.utilities
G2L["e7"] = Instance.new("CanvasGroup", G2L["92"]);
G2L["e7"]["BorderSizePixel"] = 0;
G2L["e7"]["BackgroundColor3"] = Color3.fromRGB(24, 24, 28);
G2L["e7"]["Size"] = UDim2.new(0.6, 0, 0.17156, 0);
G2L["e7"]["Position"] = UDim2.new(0.06416, 0, 0.80166, 0);
G2L["e7"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["e7"]["Name"] = [[utilities]];
G2L["e7"]["BackgroundTransparency"] = 0.8;


-- StarterGui.Shadow.main.windows.utils.utilities.UICorner
G2L["e8"] = Instance.new("UICorner", G2L["e7"]);
G2L["e8"]["CornerRadius"] = UDim.new(0.29, 0);


-- StarterGui.Shadow.main.windows.utils.utilities.main
G2L["e9"] = Instance.new("TextButton", G2L["e7"]);
G2L["e9"]["BorderSizePixel"] = 0;
G2L["e9"]["TextSize"] = 14;
G2L["e9"]["TextColor3"] = Color3.fromRGB(0, 0, 0);
G2L["e9"]["BackgroundColor3"] = Color3.fromRGB(0, 0, 0);
G2L["e9"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["e9"]["AnchorPoint"] = Vector2.new(0, 0.5);
G2L["e9"]["BackgroundTransparency"] = 0.8;
G2L["e9"]["Size"] = UDim2.new(0.4, 0, 0.6, 0);
G2L["e9"]["LayoutOrder"] = 1;
G2L["e9"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["e9"]["Text"] = [[]];
G2L["e9"]["Name"] = [[main]];
G2L["e9"]["Position"] = UDim2.new(0.03005, 0, 0.51413, 0);


-- StarterGui.Shadow.main.windows.utils.utilities.main.UICorner
G2L["ea"] = Instance.new("UICorner", G2L["e9"]);
G2L["ea"]["CornerRadius"] = UDim.new(0.29, 0);


-- StarterGui.Shadow.main.windows.utils.utilities.main.ImageLabel
G2L["eb"] = Instance.new("ImageLabel", G2L["e9"]);
G2L["eb"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["eb"]["BorderSizePixel"] = 0;
G2L["eb"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["eb"]["ImageTransparency"] = 0.3;
G2L["eb"]["AnchorPoint"] = Vector2.new(0, 0.5);
G2L["eb"]["Image"] = ic("house", [[rbxassetid://10723407389]]); -- Lucide home
G2L["eb"]["Size"] = UDim2.new(0.45, 0, 0.45, 0);
G2L["eb"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["eb"]["BackgroundTransparency"] = 1;
G2L["eb"]["Position"] = UDim2.new(0.06, 0, 0.5, 0);
G2L["eb"]["ScaleType"] = Enum.ScaleType.Fit;


-- StarterGui.Shadow.main.windows.utils.utilities.main.TextLabel
G2L["ec"] = Instance.new("TextLabel", G2L["e9"]);
G2L["ec"]["TextWrapped"] = true;
G2L["ec"]["BorderSizePixel"] = 0;
G2L["ec"]["TextSize"] = 14;
G2L["ec"]["TextTransparency"] = 0.5;
G2L["ec"]["TextScaled"] = true;
G2L["ec"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["ec"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["ec"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["ec"]["BackgroundTransparency"] = 1;
G2L["ec"]["Size"] = UDim2.new(0.7, 0, 0.4, 0);
G2L["ec"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["ec"]["Text"] = [[Main]];
G2L["ec"]["Position"] = UDim2.new(0.20368, 0, 0.3182, 0);


-- StarterGui.Shadow.main.windows.utils.utilities.settings
G2L["ed"] = Instance.new("TextButton", G2L["e7"]);
G2L["ed"]["BorderSizePixel"] = 0;
G2L["ed"]["TextSize"] = 14;
G2L["ed"]["TextColor3"] = Color3.fromRGB(0, 0, 0);
G2L["ed"]["BackgroundColor3"] = Color3.fromRGB(0, 0, 0);
G2L["ed"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["ed"]["AnchorPoint"] = Vector2.new(0, 0.5);
G2L["ed"]["BackgroundTransparency"] = 0.8;
G2L["ed"]["Size"] = UDim2.new(0.4, 0, 0.6, 0);
G2L["ed"]["LayoutOrder"] = 2;
G2L["ed"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["ed"]["Text"] = [[]];
G2L["ed"]["Name"] = [[settings]];
G2L["ed"]["Position"] = UDim2.new(0.44494, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.utils.utilities.settings.UICorner
G2L["ee"] = Instance.new("UICorner", G2L["ed"]);
G2L["ee"]["CornerRadius"] = UDim.new(0.29, 0);


-- StarterGui.Shadow.main.windows.utils.utilities.settings.ImageLabel
G2L["ef"] = Instance.new("ImageLabel", G2L["ed"]);
G2L["ef"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["ef"]["BorderSizePixel"] = 0;
G2L["ef"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["ef"]["ImageTransparency"] = 0.5;
G2L["ef"]["AnchorPoint"] = Vector2.new(0, 0.5);
G2L["ef"]["Image"] = ic("settings", [[rbxassetid://10734950309]]); -- Lucide settings
G2L["ef"]["Size"] = UDim2.new(0.45, 0, 0.45, 0);
G2L["ef"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["ef"]["BackgroundTransparency"] = 1;
G2L["ef"]["Position"] = UDim2.new(0.06, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.utils.utilities.settings.TextLabel
G2L["f0"] = Instance.new("TextLabel", G2L["ed"]);
G2L["f0"]["TextWrapped"] = true;
G2L["f0"]["BorderSizePixel"] = 0;
G2L["f0"]["TextSize"] = 14;
G2L["f0"]["TextScaled"] = true;
G2L["f0"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["f0"]["FontFace"] = Font.new([[rbxasset://fonts/families/GothamSSm.json]], Enum.FontWeight.Medium, Enum.FontStyle.Normal);
G2L["f0"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["f0"]["BackgroundTransparency"] = 1;
G2L["f0"]["Size"] = UDim2.new(0.7, 0, 0.4, 0);
G2L["f0"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["f0"]["Text"] = [[Settings]];
G2L["f0"]["Position"] = UDim2.new(0.20368, 0, 0.3182, 0);


-- StarterGui.Shadow.main.windows.utils.utilities.about
G2L["f1"] = Instance.new("TextButton", G2L["e7"]);
G2L["f1"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["f1"]["BorderSizePixel"] = 0;
G2L["f1"]["TextSize"] = 14;
G2L["f1"]["TextColor3"] = Color3.fromRGB(0, 0, 0);
G2L["f1"]["BackgroundColor3"] = Color3.fromRGB(0, 0, 0);
G2L["f1"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["f1"]["AnchorPoint"] = Vector2.new(0, 0.5);
G2L["f1"]["BackgroundTransparency"] = 0.8;
G2L["f1"]["Size"] = UDim2.new(0.6, 0, 0.6, 0);
G2L["f1"]["LayoutOrder"] = 3;
G2L["f1"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["f1"]["Text"] = [[]];
G2L["f1"]["Name"] = [[about]];
G2L["f1"]["Position"] = UDim2.new(0.85351, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.utils.utilities.about.UICorner
G2L["f2"] = Instance.new("UICorner", G2L["f1"]);
G2L["f2"]["CornerRadius"] = UDim.new(0.29, 0);


-- StarterGui.Shadow.main.windows.utils.utilities.about.ImageLabel
G2L["f3"] = Instance.new("ImageLabel", G2L["f1"]);
G2L["f3"]["SizeConstraint"] = Enum.SizeConstraint.RelativeYY;
G2L["f3"]["BorderSizePixel"] = 0;
G2L["f3"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["f3"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["f3"]["Image"] = ic("info", [[rbxassetid://10723415903]]); -- Lucide info
G2L["f3"]["Size"] = UDim2.new(0.45, 0, 0.45, 0);
G2L["f3"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["f3"]["BackgroundTransparency"] = 1;
G2L["f3"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.windows.utils.utilities.UIGradient
G2L["f4"] = Instance.new("UIGradient", G2L["e7"]);
G2L["f4"]["Rotation"] = 53;
G2L["f4"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(130, 130, 130))};


-- StarterGui.Shadow.main.windows.utils.utilities.UIStroke
G2L["f5"] = Instance.new("UIStroke", G2L["e7"]);
G2L["f5"]["Transparency"] = 0.5;
G2L["f5"]["Color"] = Color3.fromRGB(255, 255, 255);
G2L["f5"]["ApplyStrokeMode"] = Enum.ApplyStrokeMode.Border;
pcall(function() G2L["f5"]["BorderStrokePosition"] = Enum.BorderStrokePosition.Inner end)


-- StarterGui.Shadow.main.windows.utils.utilities.UIStroke.UIGradient
G2L["f6"] = Instance.new("UIGradient", G2L["f5"]);
G2L["f6"]["Rotation"] = -106;
G2L["f6"]["Transparency"] = NumberSequence.new{NumberSequenceKeypoint.new(0.000, 0.6),NumberSequenceKeypoint.new(1.000, 0.6)};
G2L["f6"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 255, 255)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(87, 87, 87))};


-- StarterGui.Shadow.main.windows.utils.utilities.UIListLayout
G2L["f7"] = Instance.new("UIListLayout", G2L["e7"]);
G2L["f7"]["HorizontalAlignment"] = Enum.HorizontalAlignment.Center;
G2L["f7"]["Padding"] = UDim.new(0.02, 0);
G2L["f7"]["VerticalAlignment"] = Enum.VerticalAlignment.Center;
G2L["f7"]["SortOrder"] = Enum.SortOrder.LayoutOrder;
G2L["f7"]["FillDirection"] = Enum.FillDirection.Horizontal;


-- ===== Shadow: Script Hub tab (cloud scripts + search live here now) =====
do
	-- the old cloud panel and its switch button are gone from the editor
	pcall(function() G2L["79"]:Destroy() end)
	pcall(function() G2L["53"]:Destroy() end)

	local GOTHAM = "rbxasset://fonts/families/GothamSSm.json"
	local function font(w) return Font.new(GOTHAM, w or Enum.FontWeight.Medium, Enum.FontStyle.Normal) end
	local WHITE = Color3.fromRGB(255, 255, 255)

	local function mk(class, parent, props)
		local i = Instance.new(class)
		for k, v in pairs(props or {}) do i[k] = v end
		i.Parent = parent
		return i
	end
	local function round(inst, r) return mk("UICorner", inst, {CornerRadius = UDim.new(r, 0)}) end
	local function outline(inst, tr)
		return mk("UIStroke", inst, {Color = WHITE, Transparency = tr, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
	end
	local function text(parent, props, maxSize, minSize)
		props.BackgroundTransparency = 1
		props.BorderSizePixel = 0
		props.TextScaled = true
		props.TextColor3 = props.TextColor3 or WHITE
		props.FontFace = props.FontFace or font()
		local t = mk("TextLabel", parent, props)
		mk("UITextSizeConstraint", t, {MaxTextSize = maxSize or 16, MinTextSize = minSize or 7})
		return t
	end

	-- ---------- sidebar tab button (3rd slot) ----------
	local hubBtn = G2L["b"]:Clone()
	hubBtn.Name = "hub"
	hubBtn.LayoutOrder = 3
	hubBtn.ImageLabel.Image = ic("cloud", [[rbxassetid://10709806740]])
	hubBtn.Parent = G2L["5"]

	-- ---------- window ----------
	local hub = mk("Frame", G2L["11"], {
		Name = "hub", Visible = false, BorderSizePixel = 0,
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
	})
	local panel = mk("CanvasGroup", hub, {
		Name = "panel", BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(16, 16, 20), BackgroundTransparency = 0.75,
		Position = UDim2.new(0.04211, 0, 0.01393, 0), Size = UDim2.new(0.95789, 0, 0.94221, 0),
	})
	round(panel, 0.04)
	outline(panel, 0.8)

	-- header
	text(panel, {
		Name = "title", Text = "Script Hub", TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = font(Enum.FontWeight.Bold), TextTransparency = 0.1,
		Position = UDim2.new(0.03, 0, 0.03, 0), Size = UDim2.new(0.34, 0, 0.065, 0),
	}, 26)
	text(panel, {
		Name = "subtitle", Text = "Scripts from ScriptBlox, WeAreDevs and Rscripts",
		TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 0.55,
		Position = UDim2.new(0.03, 0, 0.095, 0), Size = UDim2.new(0.36, 0, 0.035, 0),
	}, 12)

	-- search bar
	local searchBar = mk("Frame", panel, {
		Name = "search", BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.55, Position = UDim2.new(0.42, 0, 0.03, 0), Size = UDim2.new(0.55, 0, 0.085, 0),
	})
	round(searchBar, 0.5)
	local searchStroke = outline(searchBar, 0.88)
	local searchIcon = mk("ImageButton", searchBar, {
		Name = "go", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5),
		SizeConstraint = Enum.SizeConstraint.RelativeYY, Size = UDim2.new(0.5, 0, 0.5, 0),
		Position = UDim2.new(0.035, 0, 0.5, 0), ImageTransparency = 0.4,
		Image = ic("search", [[rbxassetid://10734943674]]),
	})
	local searchBox = mk("TextBox", searchBar, {
		Name = "searchhere", BackgroundTransparency = 1, BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.12, 0, 0.5, 0), Size = UDim2.new(0.84, 0, 0.55, 0),
		Text = "", PlaceholderText = "Search scripts, games, hubs...", PlaceholderColor3 = Color3.fromRGB(150, 150, 155),
		TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
		TextScaled = true, FontFace = font(), TextTransparency = 0.1,
	})
	mk("UITextSizeConstraint", searchBox, {MaxTextSize = 16, MinTextSize = 7})
	searchBox.Focused:Connect(function() searchStroke.Transparency = 0.55 end)
	searchBox.FocusLost:Connect(function() searchStroke.Transparency = 0.88 end)

	-- source chips + counter
	local chipRow = mk("Frame", panel, {
		Name = "chips", BackgroundTransparency = 1, Position = UDim2.new(0.03, 0, 0.15, 0), Size = UDim2.new(0.72, 0, 0.05, 0),
	})
	mk("UIListLayout", chipRow, {
		FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0.012, 0),
		VerticalAlignment = Enum.VerticalAlignment.Center,
	})
	local counter = text(panel, {
		Name = "count", Text = "", TextXAlignment = Enum.TextXAlignment.Right, TextTransparency = 0.55,
		Position = UDim2.new(0.75, 0, 0.15, 0), Size = UDim2.new(0.22, 0, 0.05, 0),
	}, 12)

	-- results grid
	local results = mk("ScrollingFrame", panel, {
		Name = "results", Active = true, BorderSizePixel = 0, BackgroundTransparency = 1,
		Position = UDim2.new(0.03, 0, 0.22, 0), Size = UDim2.new(0.94, 0, 0.75, 0),
		ScrollBarThickness = 4, ScrollBarImageTransparency = 0.6, ScrollBarImageColor3 = WHITE,
		CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		VerticalScrollBarInset = Enum.ScrollBarInset.None,
	})
	mk("UIGridLayout", results, {
		CellSize = UDim2.new(0.488, 0, 0.19, 0), CellPadding = UDim2.new(0.012, 0, 0.025, 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	mk("UIPadding", results, {PaddingBottom = UDim.new(0.02, 0)})
	local emptyLabel = text(panel, {
		Name = "empty", Text = "", AnchorPoint = Vector2.new(0.5, 0.5), TextTransparency = 0.5,
		Position = UDim2.new(0.5, 0, 0.58, 0), Size = UDim2.new(0.6, 0, 0.05, 0),
	}, 15)

	-- ---------- popup ----------
	local overlay = mk("TextButton", panel, {
		Name = "overlay", Text = "", AutoButtonColor = false, Visible = false, ZIndex = 20,
		BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
	})
	local pop = mk("Frame", overlay, {
		Name = "popup", Active = true, ZIndex = 21, BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(20, 20, 25), BackgroundTransparency = 0.02,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0.62, 0, 0.8, 0),
	})
	round(pop, 0.05)
	outline(pop, 0.85)
	local popScale = mk("UIScale", pop, {Scale = 0.9})

	local pThumbFrame = mk("Frame", pop, {
		Name = "thumb", BorderSizePixel = 0, BackgroundColor3 = WHITE, BackgroundTransparency = 0.92,
		Position = UDim2.new(0.04, 0, 0.06, 0), Size = UDim2.new(0.2, 0, 0.27, 0),
	})
	round(pThumbFrame, 0.15)
	mk("UIAspectRatioConstraint", pThumbFrame, {AspectRatio = 1, AspectType = Enum.AspectType.FitWithinMaxSize})
	local pLogo = mk("ImageLabel", pThumbFrame, {BackgroundTransparency = 1, Size = UDim2.new(0.7, 0, 0.7, 0),
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), ScaleType = Enum.ScaleType.Fit})
	local pThumb = mk("ImageLabel", pThumbFrame, {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
		ScaleType = Enum.ScaleType.Crop, ZIndex = 2})
	round(pThumb, 0.15)

	local pTitle = text(pop, {
		Name = "ptitle", Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
		FontFace = font(Enum.FontWeight.Bold), TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.new(0.28, 0, 0.065, 0), Size = UDim2.new(0.58, 0, 0.14, 0),
	}, 22)
	local pGame = text(pop, {
		Name = "pgame", Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 0.45,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.new(0.28, 0, 0.21, 0), Size = UDim2.new(0.58, 0, 0.06, 0),
	}, 14)
	local pTags = mk("Frame", pop, {
		Name = "tags", BackgroundTransparency = 1,
		Position = UDim2.new(0.28, 0, 0.285, 0), Size = UDim2.new(0.68, 0, 0.055, 0),
	})
	mk("UIListLayout", pTags, {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0.012, 0),
		VerticalAlignment = Enum.VerticalAlignment.Center})

	local closeX = mk("TextButton", pop, {
		Name = "close", Text = "×", AutoButtonColor = false, BackgroundTransparency = 0.92, BackgroundColor3 = WHITE,
		TextColor3 = WHITE, TextScaled = true, FontFace = font(Enum.FontWeight.Bold), BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(0.965, 0, 0.045, 0), Size = UDim2.new(0.07, 0, 0.1, 0),
	})
	round(closeX, 0.5)
	mk("UIAspectRatioConstraint", closeX, {AspectRatio = 1, AspectType = Enum.AspectType.FitWithinMaxSize})
	mk("UITextSizeConstraint", closeX, {MaxTextSize = 24, MinTextSize = 8})

	text(pop, {
		Name = "cap", Text = "SCRIPT", TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 0.6,
		FontFace = font(Enum.FontWeight.Bold),
		Position = UDim2.new(0.04, 0, 0.365, 0), Size = UDim2.new(0.3, 0, 0.035, 0),
	}, 11)
	local codeBox = mk("ScrollingFrame", pop, {
		Name = "preview", Active = true, BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(10, 10, 13), BackgroundTransparency = 0.1,
		Position = UDim2.new(0.04, 0, 0.405, 0), Size = UDim2.new(0.92, 0, 0.33, 0),
		ScrollBarThickness = 3, ScrollBarImageTransparency = 0.5,
		CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	})
	round(codeBox, 0.06)
	mk("UIPadding", codeBox, {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6)})
	local codeText = mk("TextLabel", codeBox, {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		TextColor3 = Color3.fromRGB(205, 205, 210), TextSize = 13, Text = "",
		FontFace = Font.new("rbxasset://fonts/families/Inconsolata.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
	})

	local status = text(pop, {
		Name = "status", Text = "", TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.new(0.04, 0, 0.745, 0), Size = UDim2.new(0.92, 0, 0.04, 0),
	}, 12)

	local btnRow = mk("Frame", pop, {
		Name = "actions", BackgroundTransparency = 1,
		Position = UDim2.new(0.04, 0, 0.8, 0), Size = UDim2.new(0.92, 0, 0.14, 0),
	})
	mk("UIListLayout", btnRow, {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0.02, 0),
		VerticalAlignment = Enum.VerticalAlignment.Center})
	local function popBtn(name, label, widthScale, primary)
		local b = mk("TextButton", btnRow, {
			Name = name, Text = label, AutoButtonColor = false, BorderSizePixel = 0, TextScaled = true,
			FontFace = font(Enum.FontWeight.Bold),
			BackgroundColor3 = WHITE, BackgroundTransparency = primary and 0.05 or 0.9,
			TextColor3 = primary and Color3.fromRGB(16, 16, 20) or WHITE,
			Size = UDim2.new(widthScale, 0, 0.85, 0),
		})
		round(b, 0.3)
		mk("UITextSizeConstraint", b, {MaxTextSize = 15, MinTextSize = 7})
		local base = b.BackgroundTransparency
		b.MouseEnter:Connect(function() game:GetService("TweenService"):Create(b, TweenInfo.new(0.15), {BackgroundTransparency = math.max(base - (primary and 0.05 or 0.07), 0)}):Play() end)
		b.MouseLeave:Connect(function() game:GetService("TweenService"):Create(b, TweenInfo.new(0.15), {BackgroundTransparency = base}):Play() end)
		return b
	end
	local execBtn  = popBtn("execute", "Execute", 0.34, true)
	local pasteBtn = popBtn("paste", "Paste into Editor", 0.4, false)
	local copyBtn  = popBtn("copy", "Copy", 0.2, false)

	local TS = game:GetService("TweenService")
	local current = nil
	local function setStatus(msg, good)
		status.Text = msg or ""
		status.TextColor3 = good == nil and WHITE or (good and Color3.fromRGB(120, 220, 150) or Color3.fromRGB(240, 110, 110))
	end
	local function closePopup()
		if not overlay.Visible then return end
		TS:Create(popScale, TweenInfo.new(0.15), {Scale = 0.92}):Play()
		TS:Create(overlay, TweenInfo.new(0.15), {BackgroundTransparency = 1}):Play()
		current = nil
		task.delay(0.16, function()
			if current == nil then overlay.Visible = false end
		end)
	end
	overlay.MouseButton1Click:Connect(closePopup)
	closeX.MouseButton1Click:Connect(closePopup)

	local function addTag(label)
		local t = mk("TextLabel", pTags, {
			BackgroundColor3 = WHITE, BackgroundTransparency = 0.9, BorderSizePixel = 0,
			Text = label, TextColor3 = WHITE, TextTransparency = 0.15, TextScaled = true, FontFace = font(Enum.FontWeight.SemiBold),
			AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0),
		})
		round(t, 0.5)
		mk("UITextSizeConstraint", t, {MaxTextSize = 12, MinTextSize = 7})
		mk("UIPadding", t, {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})
	end

	local function openPopup(item)
		current = item
		setStatus("")
		pTitle.Text = item.title
		pGame.Text = item.game ~= "" and item.game or item.source
		pLogo.Image = item.logo
		pThumb.Image = item.thumb or ""
		for _, c in ipairs(pTags:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
		addTag(item.source)
		for _, tg in ipairs(item.tags) do addTag(tg) end
		local preview = item.ls or item.code or ""
		if #preview > 2500 then preview = preview:sub(1, 2500) .. "\n-- ... (preview truncated)" end
		codeText.Text = preview
		codeBox.CanvasPosition = Vector2.new(0, 0)
		overlay.Visible = true
		popScale.Scale = 0.9
		overlay.BackgroundTransparency = 1
		TS:Create(popScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
		TS:Create(overlay, TweenInfo.new(0.2), {BackgroundTransparency = 0.45}):Play()
	end

	execBtn.MouseButton1Click:Connect(function()
		if not current then return end
		local code = current.code or current.ls
		if not code or code == "" then setStatus("This entry has no script to run.", false) return end
		local fn, err = loadstring(code)
		if not fn then setStatus("Syntax error: " .. tostring(err), false) return end
		setStatus("Running...", nil)
		task.spawn(function()
			local ok, rerr = pcall(fn)
			if ok then setStatus("Executed.", true) else setStatus("Error: " .. tostring(rerr), false) end
		end)
	end)
	pasteBtn.MouseButton1Click:Connect(function()
		if not current then return end
		local body = current.ls or current.code
		if not body or body == "" then setStatus("This entry has no script to paste.", false) return end
		G2L["74"].Text = body
		closePopup()
		if G2L["__showTab"] then G2L["__showTab"]("editor") end
	end)
	copyBtn.MouseButton1Click:Connect(function()
		if not current then return end
		local body = current.ls or current.code
		if body and setclipboard then
			setclipboard(body)
			setStatus("Copied loadstring to clipboard.", true)
		else
			setStatus("Clipboard isn't available in this executor.", false)
		end
	end)

	-- ---------- result cards ----------
	local LOGOS = {
		ScriptBlox = "rbxassetid://117094404420446",
		WeAreDevs  = "rbxassetid://72207054198561",
		Rscripts   = "rbxassetid://92995265754379",
	}
	local filter = "All"
	local cards = {}

	local function refreshCount()
		local n = 0
		for _, c in ipairs(cards) do
			local vis = (filter == "All") or (c.item.source == filter)
			c.frame.Visible = vis
			if vis then n = n + 1 end
		end
		counter.Text = n > 0 and (n .. (n == 1 and " script" or " scripts")) or ""
		return n
	end

	local function newCard(item)
		local f = mk("TextButton", results, {
			Name = "card", Text = "", AutoButtonColor = false, BorderSizePixel = 0,
			BackgroundColor3 = WHITE, BackgroundTransparency = 0.93, LayoutOrder = #cards + 1,
		})
		round(f, 0.16)
		local st = outline(f, 0.92)
		local th = mk("Frame", f, {
			BorderSizePixel = 0, BackgroundColor3 = WHITE, BackgroundTransparency = 0.92,
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.03, 0, 0.5, 0), Size = UDim2.new(0.14, 0, 0.78, 0),
		})
		round(th, 0.2)
		mk("UIAspectRatioConstraint", th, {AspectRatio = 1, AspectType = Enum.AspectType.FitWithinMaxSize})
		mk("ImageLabel", th, {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(0.7, 0, 0.7, 0), ScaleType = Enum.ScaleType.Fit, Image = item.logo})
		if item.thumb then
			local ti = mk("ImageLabel", th, {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
				ScaleType = Enum.ScaleType.Crop, Image = item.thumb, ZIndex = 2})
			round(ti, 0.2)
		end
		text(f, {
			Text = item.title, TextXAlignment = Enum.TextXAlignment.Left, FontFace = font(Enum.FontWeight.Bold),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Position = UDim2.new(0.2, 0, 0.14, 0), Size = UDim2.new(0.52, 0, 0.4, 0),
		}, 15)
		text(f, {
			Text = item.game ~= "" and item.game or item.source, TextXAlignment = Enum.TextXAlignment.Left,
			TextTransparency = 0.5, TextTruncate = Enum.TextTruncate.AtEnd,
			Position = UDim2.new(0.2, 0, 0.58, 0), Size = UDim2.new(0.52, 0, 0.26, 0),
		}, 12)
		local badge = text(f, {
			Text = item.source, AnchorPoint = Vector2.new(1, 0.5), BackgroundTransparency = 0.9, BackgroundColor3 = WHITE,
			TextTransparency = 0.2, FontFace = font(Enum.FontWeight.SemiBold),
			Position = UDim2.new(0.97, 0, 0.5, 0), Size = UDim2.new(0.22, 0, 0.3, 0),
		}, 11)
		badge.BackgroundTransparency = 0.9
		round(badge, 0.5)
		f.MouseEnter:Connect(function()
			TS:Create(f, TweenInfo.new(0.15), {BackgroundTransparency = 0.86}):Play()
			TS:Create(st, TweenInfo.new(0.15), {Transparency = 0.7}):Play()
		end)
		f.MouseLeave:Connect(function()
			TS:Create(f, TweenInfo.new(0.15), {BackgroundTransparency = 0.93}):Play()
			TS:Create(st, TweenInfo.new(0.15), {Transparency = 0.92}):Play()
		end)
		f.MouseButton1Click:Connect(function() openPopup(item) end)
		cards[#cards + 1] = {frame = f, item = item}
		refreshCount()
	end

	-- chips
	local chipButtons = {}
	local function setFilter(name)
		filter = name
		for n, b in pairs(chipButtons) do
			local on = n == name
			TS:Create(b, TweenInfo.new(0.15), {BackgroundTransparency = on and 0.8 or 0.95, TextTransparency = on and 0.05 or 0.5}):Play()
		end
		local n = refreshCount()
		emptyLabel.Visible = n == 0
		results.CanvasPosition = Vector2.new(0, 0)
	end
	for _, name in ipairs({"All", "ScriptBlox", "WeAreDevs", "Rscripts"}) do
		local b = mk("TextButton", chipRow, {
			Text = name, AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = WHITE, BackgroundTransparency = 0.95,
			TextColor3 = WHITE, TextTransparency = 0.5, TextScaled = true, FontFace = font(Enum.FontWeight.SemiBold),
			Size = UDim2.new(name == "All" and 0.12 or 0.22, 0, 1, 0),
		})
		round(b, 0.5)
		mk("UITextSizeConstraint", b, {MaxTextSize = 13, MinTextSize = 7})
		b.MouseButton1Click:Connect(function() setFilter(name) end)
		chipButtons[name] = b
	end
	chipButtons.All.BackgroundTransparency = 0.8
	chipButtons.All.TextTransparency = 0.05

	-- ---------- data sources ----------
	local HttpService = game:GetService("HttpService")
	local searchId = 0
	local loadedOnce = false

	local function thumbFor(placeId)
		if placeId and tonumber(placeId) then
			return "rbxthumb://type=Asset&id=" .. tostring(placeId) .. "&w=150&h=150"
		end
		return nil
	end
	local function viewsTag(v)
		v = tonumber(v)
		if not v then return nil end
		if v >= 1000000 then return string.format("%.1fM views", v / 1000000) end
		if v >= 1000 then return string.format("%.1fK views", v / 1000) end
		return v .. " views"
	end
	local function loadstringFor(url) return 'loadstring(game:HttpGet("' .. url .. '"))()' end

	local function fromScriptBlox(s)
		local g = type(s.game) == "table" and s.game or {}
		local code = type(s.script) == "string" and s.script or nil
		local ls
		if code and (#code <= 600 or code:find("loadstring", 1, true)) then
			ls = code
		elseif s.slug then
			ls = loadstringFor("https://scriptblox.com/raw/" .. s.slug)
		else
			ls = code
		end
		local tags = {}
		if s.verified then tags[#tags + 1] = "Verified" end
		if s.key then tags[#tags + 1] = "Key system" end
		if s.isUniversal then tags[#tags + 1] = "Universal" end
		local vt = viewsTag(s.views); if vt then tags[#tags + 1] = vt end
		return {
			title = tostring(s.title or "Untitled"), game = tostring(g.name or ""), source = "ScriptBlox",
			logo = LOGOS.ScriptBlox, thumb = thumbFor(g.gameId), code = code, ls = ls, tags = tags,
		}
	end
	local function fromWAD(s)
		local url = s.raw or s.rawUrl
		local ls = url and loadstringFor(url) or nil
		return {
			title = tostring(s.name or s.title or "Untitled"), game = tostring(s.description or ""), source = "WeAreDevs",
			logo = LOGOS.WeAreDevs, thumb = nil, code = ls, ls = ls, tags = {},
		}
	end
	local function fromRscripts(s)
		local url = s.rawScript
		local ls = (type(url) == "string" and url:match("^https?://")) and loadstringFor(url) or nil
		local g = type(s.game) == "table" and s.game or {}
		local tags = {}
		if s.keySystem then tags[#tags + 1] = "Key system" end
		local vt = viewsTag(s.views); if vt then tags[#tags + 1] = vt end
		return {
			title = tostring(s.title or s.name or "Untitled"), game = tostring(g.title or g.name or ""), source = "Rscripts",
			logo = LOGOS.Rscripts, thumb = thumbFor(g.gameId or g.placeId), code = ls, ls = ls, tags = tags,
		}
	end

	local function getJSON(url)
		local ok, res = pcall(httpjson, url)
		return ok and res or nil
	end

	local function clearResults()
		for _, c in ipairs(cards) do c.frame:Destroy() end
		table.clear(cards)
		counter.Text = ""
		results.CanvasPosition = Vector2.new(0, 0)
	end

	local function runSources(query)
		searchId = searchId + 1
		local myId = searchId
		clearResults()
		emptyLabel.Visible = true
		emptyLabel.Text = "Searching..."
		local pending = 0
		local function finish()
			pending = pending - 1
			if myId ~= searchId then return end
			if pending <= 0 then
				emptyLabel.Text = "No scripts found"
				emptyLabel.Visible = refreshCount() == 0
			end
		end
		local function launch(fn)
			pending = pending + 1
			task.spawn(function()
				local ok, items = pcall(fn)
				if myId == searchId and ok and items then
					for _, it in ipairs(items) do
						if myId ~= searchId then break end
						newCard(it)
					end
					if #cards > 0 then emptyLabel.Visible = false end
				end
				finish()
			end)
		end
		local encoded = query and HttpService:UrlEncode(query) or nil

		launch(function()
			local url = encoded and ("https://scriptblox.com/api/script/search?q=" .. encoded .. "&max=20")
				or "https://scriptblox.com/api/script/fetch?page=1"
			local r = getJSON(url)
			local out = {}
			if r and r.result and r.result.scripts then
				for _, s in ipairs(r.result.scripts) do out[#out + 1] = fromScriptBlox(s) end
			end
			return out
		end)
		if encoded then
			launch(function()
				local r = getJSON("https://wearedevs.net/api/scripts/search?s=" .. encoded)
				local out = {}
				if r and r.scripts then
					for _, s in ipairs(r.scripts) do out[#out + 1] = fromWAD(s) end
				end
				return out
			end)
		end
		launch(function()
			local url = "https://rscripts.net/api/v2/scripts?page=1&orderBy=views&sort=desc" .. (encoded and ("&q=" .. encoded) or "")
			local r = getJSON(url)
			local out = {}
			if r and r.scripts then
				for _, s in ipairs(r.scripts) do out[#out + 1] = fromRscripts(s) end
			end
			return out
		end)
	end

	emptyLabel.Text = "Search for a script to get started"
	local function doSearch()
		local q = searchBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
		loadedOnce = true
		setFilter(filter)
		runSources(q ~= "" and q or nil)
	end
	searchBox.FocusLost:Connect(function(enter)
		if enter then doSearch() end
	end)
	searchIcon.MouseButton1Click:Connect(doSearch)

	-- load trending scripts the first time the tab is opened
	hubBtn.MouseEnter:Connect(function()
		if not loadedOnce then
			loadedOnce = true
			runSources(nil)
		end
	end)

	-- keep the old names working for any other code
	G2L["7c"] = results
	G2L["84"] = searchBox
end


-- StarterGui.Shadow.main.exit
G2L["f8"] = Instance.new("TextButton", G2L["3"]);
G2L["f8"]["SizeConstraint"] = Enum.SizeConstraint.RelativeXX;
G2L["f8"]["BorderSizePixel"] = 0;
G2L["f8"]["TextTransparency"] = 1;
G2L["f8"]["TextSize"] = 14;
G2L["f8"]["TextColor3"] = Color3.fromRGB(0, 0, 0);
G2L["f8"]["BackgroundColor3"] = Color3.fromRGB(20, 20, 24);
G2L["f8"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["f8"]["ZIndex"] = 5;
G2L["f8"]["BackgroundTransparency"] = 0.9;
G2L["f8"]["Size"] = UDim2.new(0.07, 0, 0.07, 0);
G2L["f8"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["f8"]["Name"] = [[exit]];
G2L["f8"]["Position"] = UDim2.new(0.03532, 0, 0.80696, 0);


-- StarterGui.Shadow.main.exit.UICorner
G2L["f9"] = Instance.new("UICorner", G2L["f8"]);
G2L["f9"]["CornerRadius"] = UDim.new(0.45, 0);


-- StarterGui.Shadow.main.exit.UIStroke
G2L["fa"] = Instance.new("UIStroke", G2L["f8"]);
G2L["fa"]["Transparency"] = 0.99;
G2L["fa"]["Thickness"] = 2;
G2L["fa"]["Color"] = Color3.fromRGB(255, 255, 255);
G2L["fa"]["ApplyStrokeMode"] = Enum.ApplyStrokeMode.Border;
pcall(function() G2L["fa"]["BorderStrokePosition"] = Enum.BorderStrokePosition.Inner end)


-- StarterGui.Shadow.main.exit.TextLabel
G2L["fb"] = Instance.new("TextLabel", G2L["f8"]);
G2L["fb"]["TextWrapped"] = true;
G2L["fb"]["BorderSizePixel"] = 0;
G2L["fb"]["TextSize"] = 14;
G2L["fb"]["TextTransparency"] = 0.2;
G2L["fb"]["TextScaled"] = true;
G2L["fb"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["fb"]["FontFace"] = Font.new([[rbxasset://fonts/families/FredokaOne.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
G2L["fb"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["fb"]["BackgroundTransparency"] = 1;
G2L["fb"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
G2L["fb"]["Size"] = UDim2.new(0.35, 0, 0.35, 0);
G2L["fb"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["fb"]["Text"] = [[X]];
G2L["fb"]["Position"] = UDim2.new(0.5, 0, 0.5, 0);


-- StarterGui.Shadow.main.text
G2L["fc"] = Instance.new("TextLabel", G2L["3"]);
G2L["fc"]["TextWrapped"] = true;
G2L["fc"]["BorderSizePixel"] = 0;
G2L["fc"]["TextSize"] = 14;
G2L["fc"]["TextXAlignment"] = Enum.TextXAlignment.Right;
G2L["fc"]["TextTransparency"] = 0.3;
G2L["fc"]["TextScaled"] = true;
G2L["fc"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["fc"]["FontFace"] = Font.new([[rbxasset://fonts/families/Ubuntu.json]], Enum.FontWeight.Bold, Enum.FontStyle.Normal);
G2L["fc"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
G2L["fc"]["BackgroundTransparency"] = 1;
G2L["fc"]["AnchorPoint"] = Vector2.new(1, 0.5);
G2L["fc"]["Size"] = UDim2.new(0.3, 0, 0.075, 0);
G2L["fc"]["Visible"] = false;
G2L["fc"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["fc"]["Text"] = [[Utilities]];
G2L["fc"]["Name"] = [[text]];
G2L["fc"]["Position"] = UDim2.new(1, 0, 0.5, 0);


-- StarterGui.Shadow.main.ImageLabel
G2L["fd"] = Instance.new("ImageLabel", G2L["3"]);
G2L["fd"]["BorderSizePixel"] = 0;
G2L["fd"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["fd"]["ImageTransparency"] = 1;
G2L["fd"]["ImageColor3"] = Color3.fromRGB(255, 255, 255);
G2L["fd"]["Image"] = [[]];
G2L["fd"]["Size"] = UDim2.new(0.12034, 0, 0.24631, 0);
G2L["fd"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["fd"]["BackgroundTransparency"] = 1;
G2L["fd"]["Position"] = UDim2.new(0.00963, 0, 0.75369, 0);
G2L["fd"]["Visible"] = false;


-- StarterGui.Shadow.main.scale
G2L["fe"] = Instance.new("UIScale", G2L["3"]);
G2L["fe"]["Name"] = [[scale]];


-- StarterGui.Shadow.glowing
G2L["ff"] = Instance.new("ImageLabel", G2L["1"]);
G2L["ff"]["BorderSizePixel"] = 0;
G2L["ff"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
G2L["ff"]["ImageTransparency"] = 1;
G2L["ff"]["ImageColor3"] = Color3.fromRGB(20, 20, 24);
G2L["ff"]["Image"] = [[]];
G2L["ff"]["Size"] = UDim2.new(1, 0, 1, 0);
G2L["ff"]["Visible"] = false;
G2L["ff"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["ff"]["BackgroundTransparency"] = 1;
G2L["ff"]["Name"] = [[glowing]];


-- StarterGui.Shadow.Frame
G2L["100"] = Instance.new("Frame", G2L["1"]);
G2L["100"]["ZIndex"] = 0;
G2L["100"]["BorderSizePixel"] = 0;
G2L["100"]["BackgroundColor3"] = Color3.fromRGB(51, 51, 51);
G2L["100"]["Size"] = UDim2.new(1, 0, 1, 0);
G2L["100"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
G2L["100"]["BackgroundTransparency"] = 1;


-- StarterGui.Shadow.Frame.LocalScript
G2L["101"] = Instance.new("LocalScript", G2L["100"]);



-- StarterGui.Shadow.Frame.UIGradient
G2L["102"] = Instance.new("UIGradient", G2L["100"]);
G2L["102"]["Color"] = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromRGB(20, 20, 24)),ColorSequenceKeypoint.new(1.000, Color3.fromRGB(40, 40, 46))};


-- StarterGui.Shadow.open
-- open button + status already created early (G2L["103"]..G2L["107"])
-- keep references intact; do not recreate


-- StarterGui.Shadow.opening
local function C_2()
local script = G2L["2"];
	local holding = false
	local ok = "yes"
	local shadowblur=Instance.new('BlurEffect',game.Lighting)
	shadowblur.Size=0
	shadowblur.Name='shadowblur'
	script.Parent.open.MouseButton1Click:Connect(function()
		if ok == "yes" and script.Parent.status.Value=='closed' then
			local ts = game:GetService('TweenService')
			local blurEnabled = true
			pcall(function()
				blurEnabled = readfile('.shadow/blur') == 'true'
			end)
			if blurEnabled then
				pcall(function()
					ts:Create(shadowblur,TweenInfo.new(0.5),{Size=BLUR_SIZE}):Play()
				end)
			end
			pcall(function() script.Parent.main.side.Interactable=false end)
			pcall(function()
				for _, tab in pairs(script.Parent.main.windows:GetChildren()) do
					if tab:IsA('Frame') and tab.Position ~= UDim2.new(0, 0, 0, 0) then
						tab.Visible = false
						task.delay(1, function()
							tab.Visible = true
						end)
					end
				end
			end)
			ts:Create(script.Parent.open, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1}):Play()
			local main = script.Parent.main
			main.Visible = true
			pcall(function() main.GroupTransparency = 1 end)
			local mainScale = main:FindFirstChild("scale")
			if mainScale and mainScale:IsA("UIScale") then
				mainScale.Scale = 3
				ts:Create(mainScale, TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Scale=1}):Play()
			end
			pcall(function()
				ts:Create(main, TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {GroupTransparency = 0}):Play()
			end)
			pcall(function()
				ts:Create(script.Parent.Frame, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0.3}):Play()
			end)
			
			pcall(function()
				for _, child in pairs(main:GetDescendants()) do
					if child:IsA('GuiObject') and child.Name~='decor' then
						local origY = child.Position.Y.Scale
						child.Position = UDim2.new(child.Position.X.Scale, child.Position.X.Offset, origY + 1, child.Position.Y.Offset)
						task.delay(origY * 0.3, function()
							ts:Create(child, TweenInfo.new(0.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position = UDim2.new(child.Position.X.Scale, child.Position.X.Offset, origY, child.Position.Y.Offset)}):Play()
						end)
					end
				end
			end)
			task.wait(0.5)
			script.Parent.status.Value = 'opened'
			pcall(function() script.Parent.main.side.Interactable=true end)
		end
	end)
	script.Parent.main.exit.MouseButton1Click:Connect(function()
		if script.Parent.status.Value=='opened' then
			local ts = game:GetService('TweenService')
			local mainScale = script.Parent.main:FindFirstChild("scale")
			if mainScale then
				ts:Create(mainScale,TweenInfo.new(0.3,Enum.EasingStyle.Exponential,Enum.EasingDirection.Out),{Scale=0}):Play()
			else
				script.Parent.main.Visible = false
			end
			pcall(function()
				ts:Create(script.Parent.Frame,TweenInfo.new(0.7,Enum.EasingStyle.Exponential,Enum.EasingDirection.In),{BackgroundTransparency=1}):Play()
			end)
			-- restore floating open button (fixed 64px size)
			ts:Create(script.Parent.open,TweenInfo.new(0.6,Enum.EasingStyle.Exponential,Enum.EasingDirection.Out),{
				Size=UDim2.new(0,64,0,64), BackgroundTransparency=0.15
			}):Play()
			pcall(function()
				ts:Create(shadowblur,TweenInfo.new(0.7,Enum.EasingStyle.Exponential,Enum.EasingDirection.In),{Size=0}):Play()
			end)
			script.Parent.status.Value = 'closed'
		end
	end)
	do
		script.Parent.open.InputBegan:Connect(function(input)
			if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not game:GetService("UserInputService"):GetFocusedTextBox() then
				script.Parent.open:SetAttribute("DragStart", input.Position)
				script.Parent.open:SetAttribute("StartPos", Vector2.new(script.Parent.open.Position.X.Scale, script.Parent.open.Position.Y.Scale))
				script.Parent.open:SetAttribute("IsDragging", true)
	
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then 
						script.Parent.open:SetAttribute("IsDragging", false) 
					end
				end)
			end
		end)
		game:GetService("UserInputService").InputChanged:Connect(function(input)
			if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and script.Parent.open:GetAttribute("IsDragging") then
				local parentSize = script.Parent.open.Parent.AbsoluteSize
				local delta = input.Position - script.Parent.open:GetAttribute("DragStart")
				local startPos = script.Parent.open:GetAttribute("StartPos")
				game:GetService("TweenService"):Create(script.Parent.open, TweenInfo.new(0.2, Enum.EasingStyle.Back), {
					Position = UDim2.new(
						startPos.X + (delta.X / parentSize.X), 0, 
						startPos.Y + (delta.Y / parentSize.Y), 0
					)
				}):Play()
			end
		end)
	end
	--Size x boob anims
	script.Parent.open.MouseButton1Down:Connect(function()
		task.wait(.02)
		if script.Parent.status.Value=='closed' then
			game:GetService("TweenService"):Create(script.Parent.open.UIScale, TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Scale = 0.75}):Play()
			game:GetService("TweenService"):Create(script.Parent.open.corner, TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {CornerRadius = UDim.new(0.45, 0)}):Play()
		end		
	end)
	
	script.Parent.open.MouseLeave:Connect(function()
		task.wait(.02)
		if script.Parent.status.Value=='closed' then
			game:GetService("TweenService"):Create(script.Parent.open.UIScale, TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Scale = 1}):Play()
			game:GetService("TweenService"):Create(script.Parent.open.corner, TweenInfo.new(.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {CornerRadius = UDim.new(0.3, 0)}):Play()
		end		
	end)
	
	script.Parent.open.MouseButton1Up:Connect(function()
		task.wait(.02)
		if script.Parent.status.Value=='closed' then
			game:GetService("TweenService"):Create(script.Parent.open.UIScale, TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Scale = 1}):Play()
			wait(0.05)
			game:GetService("TweenService"):Create(script.Parent.open.corner, TweenInfo.new(1, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {CornerRadius = UDim.new(0.3, 0)}):Play()
		end		
	end)
	
	-- Hold detection
	script.Parent.open.MouseButton1Down:Connect(function()
		holding = true
		local t = tick()
	
		while holding do
			if tick() - t >= 0.3 then
				ok = "no"
				break
			end
			task.wait()
		end
	end)
	script.Parent.open.MouseButton1Up:Connect(function()
		holding = false
		if ok == "no" then
			task.wait(0.1)
			ok = "yes"
		end
	end)
	script.Parent.open.MouseLeave:Connect(function()
		if holding then
			task.wait(0.05)
			ok = "yes"
		end
	end)
	
	--safezone
	script.Parent.open:GetPropertyChangedSignal("Position"):Connect(function()
		if script.Parent.open.Position.X.Scale > 0.97 then
			game:GetService('TweenService'):Create(script.Parent.open, TweenInfo.new(0.6, Enum.EasingStyle.Back), {Position = UDim2.new(0.97, 0, script.Parent.open.Position.Y.Scale, 0)}):Play()
		end
		if script.Parent.open.Position.X.Scale < 0.03 then
			game:GetService('TweenService'):Create(script.Parent.open, TweenInfo.new(0.6, Enum.EasingStyle.Back), {Position = UDim2.new(0.03, 0, script.Parent.open.Position.Y.Scale, 0)}):Play()
		end
	end)
end;
task.spawn(C_2);
-- StarterGui.Shadow.main.side.tabs.Tab Animations / Transitions
local function C_6()
local script = G2L["6"];
	local ts = game:GetService("TweenService")
	local tabs = script.Parent
	local windows = tabs.Parent.Parent.windows
	local text = tabs.Parent.Parent.text

	-- sidebar order = window order (windows are stacked vertically and slide)
	local order = {"home", "editor", "hub", "utils"}
	local labels = {home = "Main", editor = "Editor", hub = "Script Hub", utils = "Utilities"}
	local restSize = {
		home = UDim2.new(0.7, 0, 0.7), editor = UDim2.new(0.7, 0, 0.7),
		hub = UDim2.new(0.7, 0, 0.7), utils = UDim2.new(0.8, 0, 0.8),
	}
	local activeSize = {
		home = UDim2.new(1, 0, 1), editor = UDim2.new(1, 0, 1),
		hub = UDim2.new(1, 0, 1), utils = UDim2.new(1.1, 0, 1.1),
	}

	for i, n in ipairs(order) do
		windows[n].Position = UDim2.new(0, 0, i - 1)
		windows[n].Visible = true
	end

	local function show(name, showLabel)
		local active
		for i, n in ipairs(order) do if n == name then active = i end end
		for i, n in ipairs(order) do
			ts:Create(windows[n], TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Position = UDim2.new(0, 0, i - active)}):Play()
			local icon = tabs[n].ImageLabel
			if n == name then
				ts:Create(icon, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Size = activeSize[n], Position = UDim2.new(0.7, 0, 0.5), ImageTransparency = 0}):Play()
			else
				ts:Create(icon, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {ImageTransparency = 0.6}):Play()
			end
		end
		if showLabel then
			ts:Create(windows, TweenInfo.new(0.3), {GroupTransparency = 0.7}):Play()
			text.Visible = true
			text.TextTransparency = 1
			ts:Create(text, TweenInfo.new(0.2), {TextTransparency = 0.25}):Play()
			text.Text = labels[name]
		end
	end
	G2L["__showTab"] = function(name) show(name, false) end

	for _, n in ipairs(order) do
		local btn = tabs[n]
		btn.MouseEnter:Connect(function() show(n, true) end)
		btn.MouseLeave:Connect(function()
			ts:Create(btn.ImageLabel, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Size = restSize[n], Position = UDim2.new(0.2, 0, 0.5), ImageTransparency = 0}):Play()
			for _, o in ipairs(order) do
				if o ~= n then
					ts:Create(tabs[o].ImageLabel, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {ImageTransparency = 0.6}):Play()
				end
			end
			ts:Create(windows, TweenInfo.new(0.3), {GroupTransparency = 0}):Play()
			text.Visible = false
		end)
	end
end;
task.spawn(C_6);
-- StarterGui.Shadow.main.windows.pages
local function C_12()
local script = G2L["12"];
	--editor
	script.Parent.editor.exec.act.copy.MouseButton1Click:Connect(function()
		if setclipboard then
			setclipboard(G2L["74"].Text)
		end
	end)
	script.Parent.editor.exec.act.clear.MouseButton1Click:Connect(function()
		G2L["74"].Text=""
	end)
	script.Parent.editor.exec.act.save.MouseButton1Click:Connect(function()
		script.Parent.editor.nf.Visible=true
		script.Parent.editor.nf.textbox.textarea:CaptureFocus()
	end)
	script.Parent.editor.nf.textbox.textarea.FocusLost:Connect(function()
		script.Parent.editor.nf.Visible=false
	end)
	--utilities
	script.Parent.utils.window.main.Visible=true;script.Parent.utils.window.main.Position=UDim2.new(0,0,0)
	script.Parent.utils.window.settings.Visible=true;script.Parent.utils.window.settings.Position=UDim2.new(1,0,0)
	script.Parent.utils.window.about.Visible=true;script.Parent.utils.window.about.Position=UDim2.new(2,0,0)
	script.Parent.utils.utilities.main.MouseButton1Click:Connect(function()
		game:GetService('TweenService'):Create(script.Parent.utils.window.main,TweenInfo.new(0.5,Enum.EasingStyle.Exponential),{Position=UDim2.new(0,0,0)}):Play()
		game:GetService('TweenService'):Create(script.Parent.utils.window.settings,TweenInfo.new(0.5,Enum.EasingStyle.Exponential),{Position=UDim2.new(1,0,0)}):Play()
		game:GetService('TweenService'):Create(script.Parent.utils.window.about,TweenInfo.new(0.5,Enum.EasingStyle.Exponential),{Position=UDim2.new(2,0,0)}):Play()
	end)
	script.Parent.utils.utilities.settings.MouseButton1Click:Connect(function()
		game:GetService('TweenService'):Create(script.Parent.utils.window.main,TweenInfo.new(0.5,Enum.EasingStyle.Exponential),{Position=UDim2.new(-1,0,0)}):Play()
		game:GetService('TweenService'):Create(script.Parent.utils.window.settings,TweenInfo.new(0.5,Enum.EasingStyle.Exponential),{Position=UDim2.new(0,0,0)}):Play()
		game:GetService('TweenService'):Create(script.Parent.utils.window.about,TweenInfo.new(0.5,Enum.EasingStyle.Exponential),{Position=UDim2.new(1,0,0)}):Play()
	end)
	script.Parent.utils.utilities.about.MouseButton1Click:Connect(function()
		game:GetService('TweenService'):Create(script.Parent.utils.window.main,TweenInfo.new(0.5,Enum.EasingStyle.Exponential),{Position=UDim2.new(-2,0,0)}):Play()
		game:GetService('TweenService'):Create(script.Parent.utils.window.settings,TweenInfo.new(0.5,Enum.EasingStyle.Exponential),{Position=UDim2.new(-1,0,0)}):Play()
		game:GetService('TweenService'):Create(script.Parent.utils.window.about,TweenInfo.new(0.5,Enum.EasingStyle.Exponential),{Position=UDim2.new(0,0,0)}):Play()
	end)
	--home
	script.Parent.home.profile.playername.Text=game:GetService("Players").LocalPlayer.DisplayName
	script.Parent.home.profile.avatar.Image=game:GetService("Players"):GetUserThumbnailAsync(game:GetService("Players").LocalPlayer.UserId,Enum.ThumbnailType.AvatarBust,Enum.ThumbnailSize.Size420x420)
	script.Parent.home.game.gamename.Text=game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
	script.Parent.home.game.creator.Text='By '..game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Creator.Name
	script.Parent.home.game.icon.Image='rbxthumb://type=Asset&id='..game.PlaceId..'&w=768&h=432'
end;
task.spawn(C_12);
-- StarterGui.Shadow.main.windows.home.clog.clogs.announce
local function C_25()
local script = G2L["25"];
	local function announce(titl,subtitle)
		local anno = Instance.new("Frame",script.Parent)
		anno.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		anno.BackgroundTransparency = 0.9
		anno.BorderColor = BrickColor.new("Really black")
		anno.BorderColor3 = Color3.fromRGB(0, 0, 0)
		anno.BorderSizePixel = 0
		anno.Size = UDim2.new(1, -9, 0.7, 0)
		anno.Transparency = 0.9
		anno.Name = "anno"
		Instance.new('UICorner',anno).CornerRadius=UDim.new(0.1)
		local title = Instance.new("TextLabel")
		title.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
		title.Text = titl
		title.TextColor = BrickColor.new("Institutional white")
		title.TextColor3 = Color3.fromRGB(255, 255, 255)
		title.TextScaled = true
		title.TextSize = 14
		title.TextWrapped = true
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		title.BackgroundTransparency = 1
		title.BorderColor = BrickColor.new("Really black")
		title.BorderColor3 = Color3.fromRGB(0, 0, 0)
		title.BorderSizePixel = 0
		title.Position = UDim2.new(0.05, 0, 0.12, 0)
		title.Size = UDim2.new(0.9, 0, 0.16, 0)
		title.Name = "title"
		local desk = Instance.new("TextLabel")
		desk.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
		desk.Text = subtitle
		desk.TextColor = BrickColor.new("Institutional white")
		desk.TextColor3 = Color3.fromRGB(255, 255, 255)
		desk.TextSize = 12
		desk.TextWrapped = true
		desk.TextXAlignment = Enum.TextXAlignment.Left
		desk.TextYAlignment = Enum.TextYAlignment.Top
		desk.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		desk.BackgroundTransparency = 1
		desk.BorderColor = BrickColor.new("Really black")
		desk.BorderColor3 = Color3.fromRGB(0, 0, 0)
		desk.BorderSizePixel = 0
		desk.Position = UDim2.new(0.05, 0, 0.34, 0)
		desk.Size = UDim2.new(0.9, 0, 0.54, 0)
		desk.Name = "desk"
		title.Parent = anno
		desk.Parent = anno
	end
	announce('Release','Proudly introducing the official release of our Android Executor! Experience top-tier script execution right on your mobile device!')
	
end;
task.spawn(C_25);
-- StarterGui.Shadow.main.windows.utils.window.settings.options.playerinfo
local function C_a9()
local script = G2L["a9"];
	local plr = game:GetService("Players").LocalPlayer
	pcall(function()
		script.Parent.displayname.Text = plr.DisplayName
		script.Parent.playerinfo.username.Text = "@"..plr.Name
		script.Parent.playerinfo.userID.Text = tostring(plr.UserId)
		script.Parent.playerinfo.accage.Text = plr.AccountAge.." days"
	end)
	pcall(function()
		script.Parent.playerimage.Image = (game:GetService("Players"):GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.AvatarBust, Enum.ThumbnailSize.Size420x420))
	end)
end;
task.spawn(C_a9);
-- StarterGui.Shadow.Frame.LocalScript
local function C_101()
local script = G2L["101"];
	game:GetService('TweenService'):Create(script.Parent.UIGradient,TweenInfo.new(15,Enum.EasingStyle.Exponential,Enum.EasingDirection.InOut,-1,true,0),{Rotation=360}):Play()
	while true do
		for i=1,math.random(100,300) do
			local p=Instance.new('Frame',script.Parent)
			p.Size=UDim2.new(0.005,0,0.005,0)
			p.SizeConstraint=Enum.SizeConstraint.RelativeYY
			p.Position=UDim2.new(math.random(0,100)/100,0,math.random(0,100)/100,0)
			p.AnchorPoint=Vector2.new(0.5,0.5)
			p.BackgroundColor3=script.Parent.BackgroundColor3
			p.BackgroundTransparency=0.9
	
			local c=Instance.new('UICorner',p)
			c.CornerRadius=UDim.new(1,0)
	
			game:GetService('TweenService'):Create(p,TweenInfo.new(2,Enum.EasingStyle.Exponential,Enum.EasingDirection.Out),{BackgroundTransparency=1}):Play()
			task.delay(1,function()p:Destroy()end)
	
			task.wait(0.01)
		end
		task.wait(0.2)
	end
end;

local function newtoggle(title,subtitle,enabled,disabled,isenabled)
    local module = Instance.new("Frame",G2L['ac'])
    module.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
    module.BackgroundTransparency = 0.8
    module.BorderColor3 = Color3.fromRGB(0, 0, 0)
    module.BorderSizePixel = 0
    module.Position = UDim2.new(0.06, 0, -0, 0)
    module.Size = UDim2.new(1, -19, 0.3, 0)
    module.Name = "module"
    Instance.new("UICorner", module).CornerRadius = UDim.new(0.2, 0)
    local titl = Instance.new("TextLabel")
    titl.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
    titl.Text = title
    titl.TextColor3 = Color3.fromRGB(255, 255, 255)
    titl.TextScaled = true
    titl.TextSize = 14
    titl.TextWrapped = true
    titl.TextXAlignment = Enum.TextXAlignment.Left
    titl.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    titl.BackgroundTransparency = 1
    titl.BorderColor3 = Color3.fromRGB(0, 0, 0)
    titl.BorderSizePixel = 0
    titl.Position = UDim2.new(0.03, 0, 0.3, 0)
    titl.Size = UDim2.new(0.41, 0, 0.25, 0)
    local subtitl = Instance.new("TextLabel")
    subtitl.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
    subtitl.Text = subtitle
    subtitl.TextColor3 = Color3.fromRGB(255, 255, 255)
    subtitl.TextScaled = true
    subtitl.TextSize = 14
    subtitl.TextWrapped = true
    subtitl.TextXAlignment = Enum.TextXAlignment.Left
    subtitl.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    subtitl.BackgroundTransparency = 1
    subtitl.BorderColor3 = Color3.fromRGB(0, 0, 0)
    subtitl.BorderSizePixel = 0
    subtitl.Position = UDim2.new(0.03, 0, 0.57, 0)
    subtitl.Size = UDim2.new(0.41, 0, 0.23, 0)
    subtitl.Name = "subtitle"
    local toggle = Instance.new("TextButton")
    toggle.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
    toggle.Text = ""
    toggle.TextColor3 = Color3.fromRGB(0, 0, 0)
    toggle.TextSize = 14
    toggle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    toggle.BackgroundTransparency = 0.5
    toggle.BorderColor3 = Color3.fromRGB(0, 0, 0)
    toggle.BorderSizePixel = 0
    toggle.Position = UDim2.new(0.86, 0, 0.19, 0)
    toggle.Size = UDim2.new(0.118, 0,0.311, 0)
    toggle.Name = "toggle"
    Instance.new("UICorner",toggle).CornerRadius = UDim.new(1, 0)
    local toggleIcon = Instance.new("ImageLabel")
    toggleIcon.Name = "ShadowToggleIcon"
    toggleIcon.Image = ""
    toggleIcon.BackgroundTransparency = 1
    toggleIcon.ImageTransparency = 0
    toggleIcon.ScaleType = Enum.ScaleType.Fit
    toggleIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    toggleIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
    toggleIcon.Size = UDim2.new(0.72, 0, 0.72, 0)
    toggleIcon.ZIndex = 2
    local circle = Instance.new("Frame")
    circle.AnchorPoint = Vector2.new(0, 0.5)
    circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    circle.BorderColor3 = Color3.fromRGB(0, 0, 0)
    circle.BorderSizePixel = 0
    circle.Position = UDim2.new(0.03, 0, 0.5, 0)
    circle.Size = UDim2.new(0.45, 0, 0.8, 0)
    circle.Name = "circle"
    Instance.new("UICorner",circle).CornerRadius = UDim.new(1, 0)
    titl.Parent = module
    subtitl.Parent = module
    toggle.Parent = module
    toggleIcon.Parent = toggle
    circle.ZIndex = 3
    circle.Parent = toggle
    local isOn = isenabled==true
    if isOn then
        enabled()
        circle.Position=UDim2.new(0.525,0,0.5,0)
        circle.BackgroundColor3 = Color3.fromRGB(220, 220, 225)
        toggle.BackgroundColor3 = Color3.fromRGB(80, 200, 120)
        toggle.BackgroundTransparency = 0.25
    end
    toggle.MouseButton1Click:Connect(function()
        if isOn then
            isOn = false
            game:GetService('TweenService'):Create(circle,TweenInfo.new(0.1,Enum.EasingStyle.Linear,Enum.EasingDirection.Out,0,false,0),{Position=UDim2.new(0.025,0,0.5,0), BackgroundColor3=Color3.fromRGB(255, 255, 255)}):Play()
            game:GetService('TweenService'):Create(toggle,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(0,0,0),BackgroundTransparency=0.5}):Play()
            disabled()
        else
            game:GetService('TweenService'):Create(toggle,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(80,200,120),BackgroundTransparency=0.25}):Play()
            isOn = true
            game:GetService('TweenService'):Create(circle,TweenInfo.new(0.1,Enum.EasingStyle.Linear,Enum.EasingDirection.Out,0,false,0),{Position=UDim2.new(0.525,0,0.5,0), BackgroundColor3=Color3.fromRGB(220, 220, 225)}):Play()
            enabled()
        end
    end)
end
local function newtextbox(title,subtitle,focuslost)
    local module = Instance.new("Frame",G2L['ac'])
    module.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
    module.BackgroundTransparency = 0.8
    module.BorderColor3 = Color3.fromRGB(0, 0, 0)
    module.BorderSizePixel = 0
    module.Position = UDim2.new(0.06, 0, -0, 0)
    module.Size = UDim2.new(1, -19, 0.3, 0)
    module.Name = "module"
    Instance.new("UICorner", module).CornerRadius = UDim.new(0.2, 0)
    local titl = Instance.new("TextLabel")
    titl.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
    titl.Text = title
    titl.TextColor3 = Color3.fromRGB(255, 255, 255)
    titl.TextScaled = true
    titl.TextSize = 14
    titl.TextWrapped = true
    titl.TextXAlignment = Enum.TextXAlignment.Left
    titl.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    titl.BackgroundTransparency = 1
    titl.BorderColor3 = Color3.fromRGB(0, 0, 0)
    titl.BorderSizePixel = 0
    titl.Position = UDim2.new(0.03, 0, 0.3, 0)
    titl.Size = UDim2.new(0.41, 0, 0.25, 0)
    local subtitl = Instance.new("TextLabel")
    subtitl.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
    subtitl.Text = subtitle
    subtitl.TextColor3 = Color3.fromRGB(255, 255, 255)
    subtitl.TextScaled = true
    subtitl.TextSize = 14
    subtitl.TextWrapped = true
    subtitl.TextXAlignment = Enum.TextXAlignment.Left
    subtitl.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    subtitl.BackgroundTransparency = 1
    subtitl.BorderColor3 = Color3.fromRGB(0, 0, 0)
    subtitl.BorderSizePixel = 0
    subtitl.Position = UDim2.new(0.03, 0, 0.57, 0)
    subtitl.Size = UDim2.new(0.41, 0, 0.23, 0)
    subtitl.Name = "subtitle"
    local textarea = Instance.new("TextBox")
    textarea.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
    textarea.Text = ""
    textarea.PlaceholderText='     ...     '
    textarea.TextColor3=Color3.fromRGB(255, 255, 255)
    textarea.PlaceholderColor3=Color3.fromRGB(150, 150, 150)
    textarea.TextScaled=true
    textarea.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    textarea.BackgroundTransparency = 0.5
    textarea.BorderColor3 = Color3.fromRGB(0, 0, 0)
    textarea.BorderSizePixel = 0
    textarea.Position = UDim2.new(0.86, 0, 0.19, 0)
    textarea.Size = UDim2.new(0.118, 0,0.311, 0)
    textarea.Name = "textarea"
    Instance.new("UICorner",textarea).CornerRadius = UDim.new(1, 0)
    titl.Parent = module
    subtitl.Parent = module
    textarea.Parent = module
    textarea.FocusLost:Connect(function()
        focuslost(textarea)
    end)
end
local function newbutton(title,subtitle,clicked)
    local module = Instance.new("Frame",G2L['ac'])
    module.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
    module.BackgroundTransparency = 0.8
    module.BorderColor3 = Color3.fromRGB(0, 0, 0)
    module.BorderSizePixel = 0
    module.Position = UDim2.new(0.06, 0, -0, 0)
    module.Size = UDim2.new(1, -19, 0.3, 0)
    module.Name = "module"
    Instance.new("UICorner", module).CornerRadius = UDim.new(0.2, 0)
    local titl = Instance.new("TextLabel")
    titl.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
    titl.Text = title
    titl.TextColor3 = Color3.fromRGB(255, 255, 255)
    titl.TextScaled = true
    titl.TextSize = 14
    titl.TextWrapped = true
    titl.TextXAlignment = Enum.TextXAlignment.Left
    titl.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    titl.BackgroundTransparency = 1
    titl.BorderColor3 = Color3.fromRGB(0, 0, 0)
    titl.BorderSizePixel = 0
    titl.Position = UDim2.new(0.03, 0, 0.3, 0)
    titl.Size = UDim2.new(0.41, 0, 0.25, 0)
    local subtitl = Instance.new("TextLabel")
    subtitl.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
    subtitl.Text = subtitle
    subtitl.TextColor3 = Color3.fromRGB(255, 255, 255)
    subtitl.TextScaled = true
    subtitl.TextSize = 14
    subtitl.TextWrapped = true
    subtitl.TextXAlignment = Enum.TextXAlignment.Left
    subtitl.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    subtitl.BackgroundTransparency = 1
    subtitl.BorderColor3 = Color3.fromRGB(0, 0, 0)
    subtitl.BorderSizePixel = 0
    subtitl.Position = UDim2.new(0.03, 0, 0.57, 0)
    subtitl.Size = UDim2.new(0.41, 0, 0.23, 0)
    subtitl.Name = "subtitle"
    local btn = Instance.new("TextButton")
    btn.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
    btn.Text = "     Click!     "
    btn.TextColor3=Color3.fromRGB(255, 255, 255)
    btn.TextScaled=true
    btn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    btn.BackgroundTransparency = 0.5
    btn.BorderColor3 = Color3.fromRGB(0, 0, 0)
    btn.BorderSizePixel = 0
    btn.Position = UDim2.new(0.86, 0, 0.19, 0)
    btn.Size = UDim2.new(0.118, 0,0.311, 0)
    btn.Name = "btn"
    Instance.new("UICorner",btn).CornerRadius = UDim.new(1, 0)
    titl.Parent = module
    subtitl.Parent = module
    btn.Parent = module
    btn.MouseButton1Click:Connect(function()
        clicked()   
    end)
end

do
	local blurOn = true
	pcall(function()
		blurOn = readfile('.shadow/blur') == 'true'
	end)
	newtoggle('Blur','Toggle background blur effect',function()
		pcall(writefile, '.shadow/blur', 'true')
		if G2L['107'].Value=='opened'then
			pcall(function()
				game:GetService('TweenService'):Create(game.Lighting.shadowblur,TweenInfo.new(0.4),{Size=BLUR_SIZE}):Play()
			end)
		end
	end,function()
		pcall(writefile, '.shadow/blur', 'false')
		pcall(function() game.Lighting.shadowblur.Size=0 end)
	end, blurOn)
end
newtextbox('Font Size',"Change Editor's text size",function(textarea)
	G2L['74'].TextSize=tonumber(textarea.Text) or 14
	pcall(writefile, '.shadow/textsize', textarea.Text)
end)
do
	local ok, v = pcall(readfile, '.shadow/textsize')
	G2L['74'].TextSize = tonumber(ok and v or 14) or 14
end
newtextbox('Volume','Change Music volume(default-0.3)',function(textarea)
	pcall(writefile, '.shadow/volume', textarea.Text)
end)
newtextbox('Playbackspeed','Change Music pitch(default-1)',function(textarea)
	pcall(writefile, '.shadow/pitch', textarea.Text)
end)
newbutton('Rejoin','Rejoin current server',function()
game:GetService("TeleportService"):Teleport(game.PlaceId, game.Players.LocalPlayer)
end)
newbutton('Server Hop','Join other server',function()
	task.spawn(function()
		local servers, token = {}, nil
		local pages = 0
		while pages < 5 do
			pages = pages + 1
			local url = "https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Desc&limit=100&excludeFullGames=true"..(token and ("&cursor="..token) or "")
			local ok, body = pcall(httpjson, url)
			if not ok or type(body) ~= "table" then break end
			for _, v in next, body.data or {} do
				if v.playing < v.maxPlayers and v.id ~= game.JobId then
					servers[#servers + 1] = v.id
				end
			end
			token = body.nextPageCursor
			if not token then break end
		end
		if #servers > 0 then
			game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], game.Players.LocalPlayer)
		else
			warn("[Shadow] No other servers found")
		end
	end)
end)
newbutton('Console','Open developer console',function()
	game:GetService('StarterGui'):SetCore("DevConsoleVisible", true)
end)
local function addfile(name,srs)
	local fileframe = Instance.new("TextButton",G2L['51'])
	fileframe.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	fileframe.Text = ""
	fileframe.TextColor = BrickColor.new("Really black")
	fileframe.TextColor3 = Color3.fromRGB(0, 0, 0)
	fileframe.TextSize = 14
	fileframe.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	fileframe.BackgroundTransparency = 0.75
	fileframe.BorderColor = BrickColor.new("Really black")
	fileframe.BorderColor3 = Color3.fromRGB(0, 0, 0)
	fileframe.BorderSizePixel = 0
	fileframe.Size = UDim2.new(1, -7, 0.035, 0)
	fileframe.Transparency = 0.75
	fileframe.Name = "fileframe"

	local UICorner = Instance.new("UICorner",fileframe)
	UICorner.CornerRadius = UDim.new(0.2, 0)

	local filename = Instance.new("TextLabel",fileframe)
	filename.FontFace = Font.new("rbxassetid://12187365977", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	filename.TextColor = BrickColor.new("Institutional white")
	filename.TextColor3 = Color3.fromRGB(255, 255, 255)
	filename.TextScaled = true
	filename.TextSize = 14
	filename.TextWrapped = true
	filename.TextXAlignment = Enum.TextXAlignment.Left
	filename.TextYAlignment = Enum.TextYAlignment.Top
	filename.AnchorPoint = Vector2.new(0, 0.5)
	filename.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	filename.BackgroundTransparency = 1
	filename.BorderColor = BrickColor.new("Really black")
	filename.BorderColor3 = Color3.fromRGB(0, 0, 0)
	filename.BorderSizePixel = 0
	filename.Position = UDim2.new(0.11, 0, 0.5, 0)
	filename.Size = UDim2.new(0.76, 0, 0.45, 0)
	filename.Name = "filename"
	filename.Text=name
	local del = Instance.new("ImageButton",fileframe)
	del.Image = ic("trash-2", "rbxassetid://10747362241") -- Lucide trash-2
	--[[ Unsupported Type: Content For : ImageContent ]]
	del.ScaleType = Enum.ScaleType.Fit
	del.AnchorPoint = Vector2.new(1, 0.5)
	del.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	del.BackgroundTransparency = 1
	del.BorderColor = BrickColor.new("Really black")
	del.BorderColor3 = Color3.fromRGB(0, 0, 0)
	del.BorderSizePixel = 0
	del.Position = UDim2.new(0.97, 0, 0.5, 0)
	del.Size = UDim2.new(0.6, 0, 0.6, 0)
	del.SizeConstraint = Enum.SizeConstraint.RelativeYY
	del.Transparency = 1
	del.Name = "del"
	del.MouseButton1Click:Connect(function()
		delfile('.shadow/SavedScripts/'..name)
		fileframe:Destroy()
	end)
	local ImageLabel = Instance.new("ImageLabel",fileframe)
	ImageLabel.Image = ic("folder", "rbxassetid://10723387563") -- Lucide folder
	--[[ Unsupported Type: Content For : ImageContent ]]
	ImageLabel.AnchorPoint = Vector2.new(0, 0.5)
	ImageLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ImageLabel.BackgroundTransparency = 1
	ImageLabel.BorderColor = BrickColor.new("Really black")
	ImageLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ImageLabel.BorderSizePixel = 0
	ImageLabel.Position = UDim2.new(0.03, 0, 0.5, 0)
	ImageLabel.Size = UDim2.new(0.5, 0, 0.5, 0)
	ImageLabel.SizeConstraint = Enum.SizeConstraint.RelativeYY
	ImageLabel.Transparency = 1
	fileframe.MouseButton1Click:Connect(function()
		G2L['74'].Text=srs
	end)
end
for _,f in ipairs(listfiles(".shadow/SavedScripts"))do
	local fname=f:match("[^/\\]+$")
	addfile(fname,readfile(f))
end
G2L['91'].FocusLost:Connect(function()
	if G2L['91'].Text~=''then
		addfile(G2L['91'].Text,G2L['74'].Text)
		writefile('.shadow/SavedScripts/'..G2L['91'].Text,G2L['74'].Text)
	end
end)
-- ===== Shadow: key timer (Home tab) =====
do
	local TS = game:GetService("TweenService")
	local DEFAULT_HOURS = 24 -- used when no key info is set (timer starts on first run)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local GOTHAM = "rbxasset://fonts/families/GothamSSm.json"
	local function gf(w) return Font.new(GOTHAM, w, Enum.FontStyle.Normal) end

	local function readKey()
		local start, expiry
		local g = (getgenv and getgenv()) or {}
		if g.ShadowKeyExpiry then
			expiry = tonumber(g.ShadowKeyExpiry)
			start = tonumber(g.ShadowKeyStart)
		end
		if not expiry then
			local ok, raw = pcall(readfile, ".shadow/key")
			if ok and raw then
				local a, b = tostring(raw):match("(%d+),(%d+)")
				if a then start, expiry = tonumber(a), tonumber(b) end
			end
		end
		if not expiry then
			start = os.time()
			expiry = start + DEFAULT_HOURS * 3600
			pcall(writefile, ".shadow/key", start .. "," .. expiry)
		end
		return start or (expiry - DEFAULT_HOURS * 3600), expiry
	end
	local keyStart, keyExpiry = readKey()

	-- make room on the home tab: key card sits under the profile card
	G2L["20"].Position = UDim2.new(0.04364, 0, 0.335, 0)
	G2L["20"].Size = UDim2.new(0.44457, 0, 0.422, 0)

	local card = Instance.new("CanvasGroup")
	card.Name = "key"
	card.BorderSizePixel = 0
	card.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
	card.BackgroundTransparency = 0.8
	card.Position = UDim2.new(0.04364, 0, 0.18, 0)
	card.Size = UDim2.new(0.44457, 0, 0.135, 0)
	card.Parent = G2L["13"]
	Instance.new("UICorner", card).CornerRadius = UDim.new(0.2, 0)
	local cs = Instance.new("UIStroke", card)
	cs.Color = WHITE cs.Transparency = 0.85 cs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

	local function lbl(props, maxSize)
		props.BackgroundTransparency = 1
		props.TextScaled = true
		props.TextColor3 = props.TextColor3 or WHITE
		props.Parent = card
		local t = Instance.new("TextLabel")
		for k, v in pairs(props) do t[k] = v end
		local c = Instance.new("UITextSizeConstraint", t)
		c.MaxTextSize = maxSize c.MinTextSize = 6
		return t
	end
	lbl({Text = "Key", FontFace = gf(Enum.FontWeight.Bold), TextTransparency = 0.2, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.new(0.045, 0, 0.1, 0), Size = UDim2.new(0.3, 0, 0.3, 0)}, 18)
	local timeLbl = lbl({Text = "--", FontFace = gf(Enum.FontWeight.SemiBold), TextTransparency = 0.1, TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.new(0.4, 0, 0.1, 0), Size = UDim2.new(0.555, 0, 0.3, 0)}, 16)
	local sub = lbl({Text = "", FontFace = gf(Enum.FontWeight.Medium), TextTransparency = 0.55, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.new(0.045, 0, 0.72, 0), Size = UDim2.new(0.91, 0, 0.2, 0)}, 12)

	local track = Instance.new("Frame", card)
	track.Name = "track"
	track.BorderSizePixel = 0
	track.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	track.BackgroundTransparency = 0.5
	track.Position = UDim2.new(0.045, 0, 0.5, 0)
	track.Size = UDim2.new(0.91, 0, 0.15, 0)
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
	local fill = Instance.new("Frame", track)
	fill.Name = "fill"
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = Color3.fromRGB(80, 215, 125)
	fill.Size = UDim2.new(1, 0, 1, 0)
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local function fmt(s)
		if s >= 86400 then return string.format("%dd %dh left", s // 86400, (s % 86400) // 3600) end
		if s >= 3600 then return string.format("%dh %02dm left", s // 3600, (s % 3600) // 60) end
		return string.format("%dm %02ds left", s // 60, s % 60)
	end

	local tick = 0
	local function update(instant)
		tick = tick + 1
		if keyExpiry == math.huge then
			timeLbl.Text = "Lifetime"
			sub.Text = "This key never expires"
			fill.BackgroundColor3 = Color3.fromRGB(80, 215, 125)
			fill.Size = UDim2.new(1, 0, 1, 0)
			return
		end
		local left = keyExpiry - os.time()
		local frac = math.clamp(left / math.max(keyExpiry - keyStart, 1), 0, 1)
		local col
		if left <= 0 then
			timeLbl.Text = "Expired"
			sub.Text = "Set a new key length in Settings > Utilities"
			col = Color3.fromRGB(235, 90, 90)
		else
			timeLbl.Text = fmt(left)
			sub.Text = "Expires " .. os.date("%b %d, %I:%M %p", keyExpiry)
			col = frac > 0.5 and Color3.fromRGB(80, 215, 125)
				or frac > 0.2 and Color3.fromRGB(240, 200, 80)
				or Color3.fromRGB(235, 90, 90)
		end
		timeLbl.TextColor3 = col
		TS:Create(fill, TweenInfo.new(instant and 0 or 1, Enum.EasingStyle.Linear), {
			Size = UDim2.new(frac, 0, 1, 0), BackgroundColor3 = col,
			BackgroundTransparency = (left > 0 and frac < 0.1 and tick % 2 == 0) and 0.45 or 0,
		}):Play()
	end
	update(true)
	task.spawn(function()
		while card.Parent do
			update(false)
			task.wait(1)
		end
	end)

	-- Settings hook: new key length in hours (0 or "inf" = lifetime)
	G2L["__setKey"] = function(text)
		local n = tonumber(text)
		if text == "inf" or n == 0 then
			keyStart, keyExpiry = os.time(), math.huge
		elseif n and n > 0 then
			keyStart = os.time()
			keyExpiry = keyStart + math.floor(n * 3600)
			pcall(writefile, ".shadow/key", keyStart .. "," .. keyExpiry)
		else
			return
		end
		pcall(function()
			local g = getgenv()
			g.ShadowKeyStart, g.ShadowKeyExpiry = keyStart, keyExpiry
		end)
		update(true)
	end
	-- loaders can also set getgenv().ShadowKeyExpiry (unix time) before running this script
end
newtextbox('Key Timer','Hours the key lasts from now (inf = lifetime)',function(tb)
	if G2L["__setKey"] then G2L["__setKey"](tb.Text) end
end)

-- ===== Shadow: extensions + online sources (YouTube) =====
local Shadow = {version = "1.0", sources = {}, order = {}, _hooks = {}, _rows = {}}
G2L["__shadow"] = Shadow
pcall(function() getgenv().Shadow = Shadow end)
pcall(function() _G.Shadow = Shadow end)

do
	local HttpService = game:GetService("HttpService")
	local PLUGIN_DIR = ".shadow/plugins"
	local CACHE_DIR = ".shadow/cache"
	pcall(function()
		if not isfolder(PLUGIN_DIR) then makefolder(PLUGIN_DIR) end
		if not isfolder(CACHE_DIR) then makefolder(CACHE_DIR) end
	end)

	-- ---------- helpers ----------
	local function trim(s)
		return ((tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")))
	end
	Shadow.trim = trim

	local function safeRead(p)
		local ok, v = pcall(readfile, p)
		if ok and type(v) == "string" then return v end
		return nil
	end

	local function urlencode(s)
		return ((tostring(s):gsub("[^%w%-_%.~]", function(c) return string.format("%%%02X", c:byte()) end)))
	end

	local function htmlDecode(s)
		s = tostring(s or "")
		s = s:gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&quot;", '"'):gsub("&#39;", "'")
		s = s:gsub("&#(%d+);", function(n)
			local ok, ch = pcall(utf8.char, tonumber(n))
			return ok and ch or ""
		end)
		s = s:gsub("&amp;", "&")
		return s
	end

	local function jsonDecode(s)
		local ok, v = pcall(function() return HttpService:JSONDecode(s) end)
		if ok then return v end
		return nil
	end

	local function reqfn()
		return (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
	end

	-- returns body, statusCode
	local function doRequest(opts)
		local f = reqfn()
		if type(f) == "function" then
			local ok, res = pcall(f, opts)
			if ok and type(res) == "table" then
				return res.Body or res.body, tonumber(res.StatusCode or res.status_code or res.Status)
			end
		end
		if (opts.Method or "GET") == "GET" then
			local ok, body = pcall(function() return game:HttpGet(opts.Url) end)
			if ok and body then return body, 200 end
		end
		return nil, nil
	end

	-- is this string the start of an mp3 / ogg / wav file?
	local function isAudio(b)
		if type(b) ~= "string" or #b < 4 then return false end
		if b:sub(1, 3) == "ID3" or b:sub(1, 4) == "OggS" or b:sub(1, 4) == "RIFF" then return true end
		local b1, b2 = b:byte(1, 2)
		return b1 == 0xFF and b2 ~= nil and b2 >= 0xE0
	end

	Shadow.http = {request = doRequest, json = jsonDecode, urlencode = urlencode, htmlDecode = htmlDecode, isAudio = isAudio}

	-- ---------- events ----------
	function Shadow.on(event, fn)
		Shadow._hooks[event] = Shadow._hooks[event] or {}
		table.insert(Shadow._hooks[event], fn)
	end
	function Shadow._fire(event, ...)
		for _, fn in ipairs(Shadow._hooks[event] or {}) do
			local ok, err = pcall(fn, ...)
			if not ok then warn("[Shadow] extension hook '" .. tostring(event) .. "' failed: " .. tostring(err)) end
		end
	end
	function Shadow.notify(text)
		text = tostring(text)
		print("[Shadow] " .. text)
		if Shadow._notify then pcall(Shadow._notify, text) end
	end

	-- ---------- sources ----------
	function Shadow.addSource(def)
		assert(type(def) == "table" and def.id and type(def.search) == "function" and type(def.resolve) == "function",
			"addSource needs {id, search = function(query), resolve = function(track)}")
		def.id = tostring(def.id)
		def.name = def.name or def.id
		if not Shadow.sources[def.id] then table.insert(Shadow.order, def.id) end
		Shadow.sources[def.id] = def
		if Shadow._currentExt then table.insert(Shadow._currentExt.sources, def.id) end
		if Shadow._onSources then pcall(Shadow._onSources) end
	end
	-- ---------- lyrics providers (extensions can add their own; tried before the built-in ones) ----------
	Shadow.lyricProviders, Shadow.lyricOrder = {}, {}
	function Shadow.addLyricsProvider(def)
		assert(type(def) == "table" and def.id and type(def.fetch) == "function",
			"addLyricsProvider needs {id, fetch = function(info) return lrcOrPlainText end}")
		def.id = tostring(def.id)
		def.name = def.name or def.id
		if not Shadow.lyricProviders[def.id] then table.insert(Shadow.lyricOrder, def.id) end
		Shadow.lyricProviders[def.id] = def
		if Shadow._currentExt then table.insert(Shadow._currentExt.providers, def.id) end
	end
	function Shadow.removeLyricsProvider(id)
		Shadow.lyricProviders[id] = nil
		for i, v in ipairs(Shadow.lyricOrder) do
			if v == id then table.remove(Shadow.lyricOrder, i) break end
		end
	end
	function Shadow.onUnload(fn)
		if Shadow._currentExt and type(fn) == "function" then table.insert(Shadow._currentExt.unload, fn) end
	end
	function Shadow.removeSource(id)
		Shadow.sources[id] = nil
		for i, v in ipairs(Shadow.order) do
			if v == id then table.remove(Shadow.order, i) break end
		end
		if Shadow._onSources then pcall(Shadow._onSources) end
	end

	-- ---------- YouTube source ----------
	local INVIDIOUS = {"https://inv.nadeko.net", "https://yewtu.be", "https://invidious.nerdvpn.de"}

	local function ytSearch(query)
		local key = trim(safeRead(".shadow/ytkey"))
		local out = {}
		if key ~= "" then
			local url = "https://www.googleapis.com/youtube/v3/search?part=snippet&type=video&maxResults=20&q="
				.. urlencode(query) .. "&key=" .. urlencode(key)
			local body = doRequest({Url = url, Method = "GET"})
			local data = body and jsonDecode(body)
			if type(data) ~= "table" then error("YouTube API request failed (no response)", 0) end
			if data.error then error("YouTube API: " .. tostring(data.error.message or "error"), 0) end
			for _, it in ipairs(data.items or {}) do
				local id = it.id and it.id.videoId
				if id and it.snippet then
					out[#out + 1] = {id = id, title = htmlDecode(it.snippet.title), artist = htmlDecode(it.snippet.channelTitle)}
				end
			end
			return out
		end
		-- no API key: best-effort public Invidious instances
		for _, base in ipairs(INVIDIOUS) do
			local body = doRequest({Url = base .. "/api/v1/search?type=video&q=" .. urlencode(query), Method = "GET"})
			local data = body and jsonDecode(body)
			if type(data) == "table" and #data > 0 then
				for _, it in ipairs(data) do
					if it.videoId then
						out[#out + 1] = {id = it.videoId, title = htmlDecode(it.title), artist = htmlDecode(it.author)}
					end
				end
				if #out > 0 then return out end
			end
		end
		error("No API key set and no public search instance answered. Add a YouTube API key in Settings.", 0)
	end

	-- YouTube audio is m4a/webm, which Roblox cannot play, so a converter that returns mp3/ogg is required.
	-- Settings value is either a URL template ({id} / {url}) or "cobalt:https://your-instance".
	local function ytResolve(track)
		local conv = trim(safeRead(".shadow/ytconverter"))
		if conv == "" then error("Set a Converter URL in Settings to play YouTube results", 0) end
		local watch = "https://www.youtube.com/watch?v=" .. tostring(track.id)
		local base = conv:match("^[Cc]obalt:%s*(.+)$")
		if base then
			local body = doRequest({
				Url = base, Method = "POST",
				Headers = {["Content-Type"] = "application/json", ["Accept"] = "application/json"},
				Body = HttpService:JSONEncode({url = watch, downloadMode = "audio", audioFormat = "mp3"}),
			})
			local data = body and jsonDecode(body)
			if type(data) ~= "table" then error("converter gave no valid response", 0) end
			if (data.status == "tunnel" or data.status == "redirect") and data.url then return {url = data.url} end
			local why = type(data.error) == "table" and data.error.code or data.error or data.status or "failed"
			error("converter: " .. tostring(why), 0)
		end
		local url = conv:gsub("{id}", function() return tostring(track.id) end)
		url = url:gsub("{url}", function() return urlencode(watch) end)
		local body = doRequest({Url = url, Method = "GET"})
		if not body then error("converter request failed", 0) end
		if isAudio(body) then return {bytes = body} end
		local data = jsonDecode(body)
		local link = type(data) == "table" and (data.url or data.link or data.download or data.downloadUrl or data.audio)
		if type(link) == "string" then return {url = link} end
		error("converter did not return an mp3/ogg file", 0)
	end

	Shadow.addSource({id = "youtube", name = "YouTube", builtin = true, search = ytSearch, resolve = ytResolve})

	-- ---------- Audius source (free, no key, full-length mp3 streams) ----------
	local AUDIUS_HOSTS = {"https://api.audius.co", "https://discoveryprovider.audius.co"}
	local AUDIUS_APP = "Shadow"
	local function audiusKeyParam()
		local k = trim(safeRead(".shadow/audiuskey"))
		return k ~= "" and ("&api_key=" .. urlencode(k)) or ""
	end
	local function audiusSearch(query)
		local out = {}
		for _, host in ipairs(AUDIUS_HOSTS) do
			local body = doRequest({Url = host .. "/v1/tracks/search?query=" .. urlencode(query) .. "&limit=25&app_name=" .. AUDIUS_APP .. audiusKeyParam(), Method = "GET"})
			local data = body and jsonDecode(body)
			if type(data) == "table" and type(data.data) == "table" then
				for _, it in ipairs(data.data) do
					if it.id and it.title and it.is_streamable ~= false then
						out[#out + 1] = {id = tostring(it.id), title = htmlDecode(it.title), artist = htmlDecode(it.user and it.user.name or ""),
							cover = type(it.artwork) == "table" and (it.artwork["480x480"] or it.artwork["150x150"]) or nil,
							duration = tonumber(it.duration)}
					end
				end
				if #out > 0 then return out end
			end
		end
		error("Audius search failed (service unreachable or no results)", 0)
	end
	local function audiusResolve(track)
		for _, host in ipairs(AUDIUS_HOSTS) do
			local url = host .. "/v1/tracks/" .. urlencode(track.id) .. "/stream?app_name=" .. AUDIUS_APP .. "&no_redirect=true" .. audiusKeyParam()
			local body = doRequest({Url = url, Method = "GET"})
			if body then
				if isAudio(body) then return {bytes = body} end
				local data = jsonDecode(body)
				if type(data) == "table" and type(data.data) == "string" then return {url = data.data} end
			end
		end
		error("Audius didn't return a stream for this track", 0)
	end
	Shadow.addSource({id = "audius", name = "Audius (full songs)", short = "Audius", builtin = true, search = audiusSearch, resolve = audiusResolve})

	-- ---------- Deezer source (free, no key, 30s mp3 previews) ----------
	local function deezerSearch(query)
		local body = doRequest({Url = "https://api.deezer.com/search?limit=25&q=" .. urlencode(query), Method = "GET"})
		local data = body and jsonDecode(body)
		if type(data) ~= "table" then error("Deezer search failed (service unreachable)", 0) end
		if data.error then error("Deezer: " .. tostring(data.error.message or "error"), 0) end
		local out = {}
		for _, it in ipairs(data.data or {}) do
			if it.id and it.title then
				out[#out + 1] = {id = tostring(it.id), title = htmlDecode(it.title), artist = htmlDecode(it.artist and it.artist.name or ""), preview = it.preview,
					cover = it.album and (it.album.cover_big or it.album.cover_medium) or nil,
					duration = tonumber(it.duration), fullDuration = tonumber(it.duration)}
			end
		end
		return out
	end
	local function nk(x) return (tostring(x or ""):lower():gsub("[%p%s]", "")) end
	local function deezerResolve(track)
		-- Deezer only gives 30s clips, so first look for the same song as a full-length stream on Audius
		local okF, full = pcall(function()
			local res = audiusSearch((track.artist or "") .. " " .. (track.title or ""))
			local wt, wa = nk(track.title), nk(track.artist)
			for _, r in ipairs(res) do
				local rt, ra = nk(r.title), nk(r.artist)
				local artistOk = wa ~= "" and ra ~= "" and (ra:find(wa, 1, true) or wa:find(ra, 1, true))
				local durOk = track.fullDuration and r.duration and math.abs(r.duration - track.fullDuration) <= 4
				if rt == wt and (artistOk or durOk) then return audiusResolve(r) end
			end
		end)
		if okF and type(full) == "table" and (full.url or full.bytes) then return full end
		local url = track.preview
		if type(url) ~= "string" or url == "" then
			local body = doRequest({Url = "https://api.deezer.com/track/" .. urlencode(track.id), Method = "GET"})
			local data = body and jsonDecode(body)
			url = type(data) == "table" and data.preview
		end
		if type(url) ~= "string" or url == "" then error("No preview available for this track", 0) end
		return {url = url}
	end
	Shadow.addSource({id = "deezer", name = "Deezer (full song if found)", short = "Deezer", builtin = true, search = deezerSearch, resolve = deezerResolve})

	-- ---------- Jamendo source (free account key, full-length mp3, Creative Commons music) ----------
	local function jamendoSearch(query)
		local key = trim(safeRead(".shadow/jamendokey"))
		if key == "" then
			error("Jamendo needs a free client id: get one at devportal.jamendo.com and save it in the file .shadow/jamendokey", 0)
		end
		local body = doRequest({Url = "https://api.jamendo.com/v3.0/tracks/?format=json&limit=25&audioformat=mp32&client_id=" .. urlencode(key) .. "&search=" .. urlencode(query), Method = "GET"})
		local data = body and jsonDecode(body)
		if type(data) ~= "table" or type(data.results) ~= "table" then error("Jamendo search failed (service unreachable or bad client id)", 0) end
		local out = {}
		for _, it in ipairs(data.results) do
			if it.id and it.name and type(it.audio) == "string" and it.audio ~= "" then
				out[#out + 1] = {id = tostring(it.id), title = htmlDecode(it.name), artist = htmlDecode(it.artist_name or ""),
					audio = it.audio, duration = tonumber(it.duration), cover = (it.image ~= "" and it.image) or nil}
			end
		end
		return out
	end
	local function jamendoResolve(track)
		if type(track.audio) ~= "string" or track.audio == "" then error("Jamendo gave no stream for this track", 0) end
		return {url = track.audio}
	end
	Shadow.addSource({id = "jamendo", name = "Jamendo (free full songs)", short = "Jamendo", builtin = true, search = jamendoSearch, resolve = jamendoResolve})

	-- ---------- Internet Archive source (no key, full-length mp3, free/public-domain music) ----------
	local function archiveSearch(query)
		local clean = query:gsub('["\\]', " ")
		local q = 'mediatype:audio AND (title:("' .. clean .. '") OR creator:("' .. clean .. '"))'
		local url = "https://archive.org/advancedsearch.php?q=" .. urlencode(q) .. "&fl%5B%5D=identifier&fl%5B%5D=title&fl%5B%5D=creator&rows=25&output=json&sort%5B%5D=downloads+desc"
		local body = doRequest({Url = url, Method = "GET"})
		local data = body and jsonDecode(body)
		local docs = type(data) == "table" and type(data.response) == "table" and data.response.docs
		if type(docs) ~= "table" then error("Internet Archive search failed (service unreachable)", 0) end
		local out = {}
		for _, d in ipairs(docs) do
			if d.identifier and d.title then
				local who = d.creator
				if type(who) == "table" then who = who[1] end
				out[#out + 1] = {id = tostring(d.identifier), title = htmlDecode(tostring(d.title)), artist = htmlDecode(tostring(who or "")),
					cover = "https://archive.org/services/img/" .. tostring(d.identifier)}
			end
		end
		return out
	end
	local function archiveResolve(track)
		local body = doRequest({Url = "https://archive.org/metadata/" .. urlencode(track.id), Method = "GET"})
		local data = body and jsonDecode(body)
		if type(data) ~= "table" or type(data.files) ~= "table" then error("Couldn't read this Internet Archive item", 0) end
		local pick, vbr
		for _, f in ipairs(data.files) do
			local fmt2 = tostring(f.format or "")
			if fmt2:find("MP3") and f.name then
				if fmt2 == "VBR MP3" and not vbr then vbr = f end
				pick = pick or f
			end
		end
		pick = vbr or pick
		if not pick then error("No mp3 file in this Internet Archive item", 0) end
		return {url = "https://archive.org/download/" .. urlencode(track.id) .. "/" .. urlencode(pick.name):gsub("%%2F", "/")}
	end
	Shadow.addSource({id = "archive", name = "Internet Archive (free music)", short = "Archive", builtin = true, search = archiveSearch, resolve = archiveResolve})


	-- ---------- download a track to a local file (cached) ----------
	function Shadow._fetchTrack(track)
		local src = Shadow.sources[track.source]
		if not src then error("source '" .. tostring(track.source) .. "' is not loaded", 0) end
		local safeId = tostring(track.id or track.name or "track"):gsub("[^%w_%-]", "_"):sub(1, 60)
		local base = CACHE_DIR .. "/" .. tostring(track.source) .. "_" .. safeId
		for _, ext in ipairs({".mp3", ".ogg", ".wav"}) do
			local ok, exists = pcall(isfile, base .. ext)
			if ok and exists then return base .. ext end
		end
		local res = src.resolve(track)
		if type(res) == "string" then res = {url = res} end
		if type(res) ~= "table" then error("source returned nothing playable", 0) end
		if res.path then return res.path end
		local bytes = res.bytes
		if res.url then bytes = doRequest({Url = res.url, Method = "GET"}) end
		if not isAudio(bytes) then error("did not get an mp3/ogg file back", 0) end
		local ext = ".mp3"
		if bytes:sub(1, 4) == "OggS" then ext = ".ogg" elseif bytes:sub(1, 4) == "RIFF" then ext = ".wav" end
		local okW, werr = pcall(writefile, base .. ext, bytes)
		if not okW then error("couldn't save audio: " .. tostring(werr), 0) end
		return base .. ext
	end

	-- ---------- extensions (plugins) ----------
	local function wrapSetting(fn)
		return function(...)
			local before = {}
			for _, c in ipairs(G2L["ac"]:GetChildren()) do before[c] = true end
			local r = fn(...)
			for _, c in ipairs(G2L["ac"]:GetChildren()) do
				if not before[c] then table.insert(Shadow._rows, c) end
			end
			return r
		end
	end
	Shadow.settings = {toggle = wrapSetting(newtoggle), textbox = wrapSetting(newtextbox), button = wrapSetting(newbutton)}
	Shadow.gui = G2L["1"]
	Shadow.G2L = G2L

	local function runPlugin(name, code)
		local fn, err = loadstring(code, "=ext:" .. name)
		if not fn then
			warn("[Shadow] extension '" .. name .. "' has a syntax error: " .. tostring(err))
			return false, tostring(err)
		end
		local ok, perr = pcall(fn, Shadow)
		if not ok then
			warn("[Shadow] extension '" .. name .. "' failed: " .. tostring(perr))
			return false, tostring(perr)
		end
		return true
	end

	function Shadow.loadPlugins(quiet)
		for _, id in ipairs({table.unpack(Shadow.order)}) do
			local def = Shadow.sources[id]
			if def and not def.builtin then Shadow.removeSource(id) end
		end
		for _, r in ipairs(Shadow._rows) do pcall(function() r:Destroy() end) end
		Shadow._rows = {}
		Shadow._hooks = {}
		local loaded, failed = 0, 0
		local ok, files = pcall(listfiles, PLUGIN_DIR)
		if ok and type(files) == "table" then
			table.sort(files)
			for _, f in ipairs(files) do
				if f:lower():match("%.lua$") then
					local name = f:match("[^/\\]+$") or f
					local code = safeRead(f)
					if code and runPlugin(name, code) then loaded = loaded + 1 else failed = failed + 1 end
				end
			end
		end
		if not (quiet and loaded + failed == 0) then Shadow.notify("Extensions: " .. loaded .. " loaded" .. (failed > 0 and (", " .. failed .. " failed (see console)") or "")) end
		return loaded, failed
	end

	function Shadow.installFromUrl(url)
		local body = doRequest({Url = url, Method = "GET"})
		if type(body) ~= "string" or body == "" then return false, "download failed" end
		local fn, err = loadstring(body)
		if not fn then return false, "not valid Lua: " .. tostring(err) end
		local name = url:match("([^/?#]+)%.lua") or ("extension_" .. os.time())
		name = name:gsub("[^%w_%-%.]", "_")
		local okW, werr = pcall(writefile, PLUGIN_DIR .. "/" .. name .. ".lua", body)
		if not okW then return false, "couldn't save: " .. tostring(werr) end
		runPlugin(name .. ".lua", body)
		return true, name
	end

	-- ---------- settings rows ----------
	pcall(function()
		newtextbox("YouTube API Key", "Data API v3 key (type clear to remove)", function(tb)
			local t = trim(tb.Text)
			if t == "" then return end
			if t:lower() == "clear" then
				pcall(writefile, ".shadow/ytkey", "")
				Shadow.notify("YouTube API key cleared")
			else
				pcall(writefile, ".shadow/ytkey", t)
				Shadow.notify("YouTube API key saved")
			end
			tb.Text = ""
		end)
		newtextbox("Converter URL", "mp3 endpoint with {id}, or cobalt:https://host", function(tb)
			local t = trim(tb.Text)
			if t == "" then return end
			if t:lower() == "clear" then
				pcall(writefile, ".shadow/ytconverter", "")
				Shadow.notify("Converter cleared")
			else
				pcall(writefile, ".shadow/ytconverter", t)
				Shadow.notify("Converter saved")
			end
			tb.Text = ""
		end)
		newtextbox("Install Extension", "Paste a .lua link (trusted ones only)", function(tb)
			local url = trim(tb.Text)
			if url == "" then return end
			tb.Text = ""
			task.spawn(function()
				local ok, info = Shadow.installFromUrl(url)
				Shadow.notify(ok and ("Installed extension: " .. tostring(info)) or ("Install failed: " .. tostring(info)))
			end)
		end)
		newtextbox("Remove Extension", "File name in workspace/.shadow/plugins", function(tb)
			local name = trim(tb.Text)
			if name == "" then return end
			tb.Text = ""
			if not name:lower():match("%.lua$") then name = name .. ".lua" end
			local ok = pcall(delfile, PLUGIN_DIR .. "/" .. name)
			Shadow.notify(ok and ("Removed " .. name) or ("Couldn't remove " .. name))
			task.spawn(Shadow.loadPlugins)
		end)
		newbutton("Reload Extensions", "Re-run everything in .shadow/plugins", function()
			task.spawn(Shadow.loadPlugins)
		end)
		newbutton("Clear Song Cache", "Delete downloaded online songs", function()
			local ok, files = pcall(listfiles, CACHE_DIR)
			local n = 0
			if ok and type(files) == "table" then
				for _, f in ipairs(files) do if pcall(delfile, f) then n = n + 1 end end
			end
			Shadow.notify("Cleared " .. n .. " cached song(s)")
		end)
	end)
end


-- ===== Shadow: shared UI helpers (drawn icons need no assets, lyrics view) =====
Shadow._drawIcon = function(parent, z, color)
	local holder = Instance.new("Frame")
	holder.Name = "drawn" holder.BackgroundTransparency = 1 holder.BorderSizePixel = 0
	holder.AnchorPoint = Vector2.new(0.5, 0.5) holder.Position = UDim2.new(0.5, 0, 0.5, 0)
	holder.Size = UDim2.new(0.5, 0, 0.5, 0) holder.ZIndex = z holder.Parent = parent
	local parts, col = {}, color
	local function box(x, y, w, h)
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0 f.BackgroundColor3 = col f.ZIndex = z
		f.Position = UDim2.new(x, 0, y, 0) f.Size = UDim2.new(w, 0, h, 0) f.Parent = holder
		parts[#parts + 1] = f
	end
	local N = 12
	local function tri(x0, w, dir)
		for i = 0, N - 1 do
			local h = 1 - i / N
			local x = dir == 1 and (x0 + w * i / N) or (x0 + w - w * (i + 1) / N)
			box(x, (1 - h) / 2, w / N + 0.012, h)
		end
	end
	local function set(kind)
		for _, p in ipairs(parts) do p:Destroy() end
		table.clear(parts)
		if kind == "play" then tri(0.18, 0.78, 1)
		elseif kind == "pause" then box(0.15, 0.05, 0.27, 0.9) box(0.58, 0.05, 0.27, 0.9)
		elseif kind == "next" then tri(0.04, 0.68, 1) box(0.76, 0.05, 0.2, 0.9)
		elseif kind == "prev" then box(0.04, 0.05, 0.2, 0.9) tri(0.32, 0.68, -1) end
	end
	local function setColor(c)
		col = c
		for _, p in ipairs(parts) do p.BackgroundColor3 = c end
	end
	return holder, set, setColor
end

Shadow._drawHeart = function(parent, z)
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1 holder.AnchorPoint = Vector2.new(0.5, 0.5) holder.Position = UDim2.new(0.5, 0, 0.5, 0)
	holder.Size = UDim2.new(0, 14, 0, 14) holder.ZIndex = z holder.Parent = parent
	local parts = {}
	local function part(x, y, w, h, r, rot)
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0 f.Position = UDim2.new(0, x, 0, y) f.Size = UDim2.new(0, w, 0, h) f.Rotation = rot or 0 f.ZIndex = z f.Parent = holder
		if r then local c = Instance.new("UICorner") c.CornerRadius = UDim.new(r, 0) c.Parent = f end
		parts[#parts + 1] = f
	end
	part(0, 1, 8, 8, 0.5) part(6, 1, 8, 8, 0.5) part(3.2, 3.2, 7.6, 7.6, 0, 45)
	return function(on)
		for _, f in ipairs(parts) do
			f.BackgroundColor3 = on and Color3.fromRGB(255, 95, 120) or Color3.fromRGB(255, 255, 255)
			f.BackgroundTransparency = on and 0 or 0.65
		end
	end
end

-- turns a ScrollingFrame into a lyrics view; returns update(position) to call regularly.
-- The current line fills in word-flow as it is sung, lines around it get a soft blur (fake: faded text + a faint
-- same-colour outline), and synced lines can be tapped to jump to that moment.
Shadow._lyricsView = function(scroll, textSize)
	textSize = textSize or 15
	local TS = game:GetService("TweenService")
	local function F(w) return Font.new("rbxasset://fonts/families/GothamSSm.json", w, Enum.FontStyle.Normal) end
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.ScrollBarThickness = 3
	scroll.BorderSizePixel = 0
	scroll.BackgroundTransparency = 1
	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 12) lay.SortOrder = Enum.SortOrder.LayoutOrder
	lay.HorizontalAlignment = Enum.HorizontalAlignment.Center lay.Parent = scroll
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0.38, 0) pad.PaddingBottom = UDim.new(0.38, 0)
	pad.PaddingLeft = UDim.new(0, 8) pad.PaddingRight = UDim.new(0, 8) pad.Parent = scroll
	local labels, strokes, grads, built, active = {}, {}, {}, -1, -1
	local lastT = os.clock()
	local tweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	local function mkLabel(text, order)
		local t = Instance.new("TextButton")
		t.AutoButtonColor = false t.BackgroundTransparency = 1 t.BorderSizePixel = 0
		t.Size = UDim2.new(1, 0, 0, 0) t.AutomaticSize = Enum.AutomaticSize.Y
		t.TextWrapped = true t.TextSize = textSize t.FontFace = F(Enum.FontWeight.Bold)
		t.TextColor3 = Color3.fromRGB(255, 255, 255) t.TextTransparency = 0.6
		t.Text = text t.LayoutOrder = order t.ZIndex = scroll.ZIndex + 1 t.Parent = scroll
		local st = Instance.new("UIStroke")
		st.Color = Color3.fromRGB(255, 255, 255) st.Thickness = 0 st.Transparency = 1
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual st.Parent = t
		local gr = Instance.new("UIGradient")
		gr.Enabled = false gr.Parent = t
		return t, st, gr
	end
	-- text transparency, outline thickness, outline transparency by distance from the current line
	local function style(d)
		if d == 0 then return 0, 0, 1 end
		if d == 1 then return 0.42, 1, 0.8 end
		if d == 2 then return 0.55, 1.5, 0.75 end
		return 0.7, 2, 0.7
	end
	local function shade(idx)
		for i, l in ipairs(labels) do
			local d = idx == 0 and 1 or math.abs(i - idx)
			local tt, th, stt = style(d)
			if idx == 0 then tt = 0.5 end
			if d <= 8 then
				TS:Create(l, tweenInfo, {TextTransparency = tt}):Play()
				TS:Create(strokes[i], tweenInfo, {Thickness = th, Transparency = stt}):Play()
			else
				l.TextTransparency = tt strokes[i].Thickness = th strokes[i].Transparency = stt
			end
			grads[i].Enabled = (i == idx)
		end
	end
	local function rebuild(l)
		for _, x in ipairs(labels) do x:Destroy() end
		labels, strokes, grads, active = {}, {}, {}, -1
		if l.synced then
			for i, ln in ipairs(l.lines) do
				local lb, st, gr = mkLabel(ln.text ~= "" and ln.text or "· · ·", i)
				lb.Activated:Connect(function()
					local m = G2L["__music"]
					if m and m.seekTime then m.seekTime(ln.t) end
				end)
				labels[i], strokes[i], grads[i] = lb, st, gr
			end
		elseif l.plain ~= "" then
			local t, st, gr = mkLabel(l.plain, 1) t.TextTransparency = 0.12 t.FontFace = F(Enum.FontWeight.Medium) labels[1], strokes[1], grads[1] = t, st, gr
		else
			local t, st, gr = mkLabel(l.status or "No lyrics", 1) t.TextTransparency = 0.4 labels[1], strokes[1], grads[1] = t, st, gr
		end
		scroll.CanvasPosition = Vector2.new(0, 0)
	end
	local function fillTo(gr, p)
		p = math.clamp(p, 0.01, 0.94)
		gr.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(p, 0),
			NumberSequenceKeypoint.new(p + 0.05, 0.5),
			NumberSequenceKeypoint.new(1, 0.5),
		})
	end
	return function(pos)
		local m = G2L["__music"]
		if not m or not m.lyrics then return end
		local l = m.lyrics()
		if l.version ~= built then built = l.version rebuild(l) end
		if not l.synced then return end
		local now = os.clock()
		local dt = math.clamp(now - lastT, 0, 0.1)
		lastT = now
		local idx = m.lyricIndex(pos)
		if idx ~= active then
			active = idx
			shade(idx)
		end
		local cur, ln = labels[active], l.lines[active]
		if cur and ln then
			-- how far through the line the singer is (estimated from its length, capped by the next line)
			if ln.text ~= "" then
				local nxt = l.lines[active + 1]
				local est = math.max(1.2, #ln.text * 0.085)
				local dur = math.max(nxt and math.min(nxt.t - ln.t, est) or est, 0.3)
				local p = (pos + l.offset - ln.t) / dur
				if p >= 1 then grads[active].Enabled = false else grads[active].Enabled = true fillTo(grads[active], p) end
			end
			-- smooth glide to keep the line centred
			local target = cur.AbsolutePosition.Y - scroll.AbsolutePosition.Y + scroll.CanvasPosition.Y - scroll.AbsoluteSize.Y / 2 + cur.AbsoluteSize.Y / 2
			target = math.max(target, 0)
			local a = 1 - math.exp(-dt * 9)
			scroll.CanvasPosition = Vector2.new(0, scroll.CanvasPosition.Y + (target - scroll.CanvasPosition.Y) * a)
		end
	end
end

-- "- 0.0s +" lyric timing nudge; returns refresh()
Shadow._offsetControls = function(parent, z, pos)
	local box = Instance.new("Frame")
	box.BackgroundTransparency = 1 box.Position = pos box.Size = UDim2.new(0, 104, 0, 20) box.ZIndex = z box.Parent = parent
	local function F(w) return Font.new("rbxasset://fonts/families/GothamSSm.json", w, Enum.FontStyle.Normal) end
	local function mkb(txt, x)
		local b = Instance.new("TextButton")
		b.AutoButtonColor = false b.BorderSizePixel = 0 b.Text = txt b.TextSize = 14 b.FontFace = F(Enum.FontWeight.Bold)
		b.TextColor3 = Color3.fromRGB(255, 255, 255) b.BackgroundColor3 = Color3.fromRGB(255, 255, 255) b.BackgroundTransparency = 0.9
		b.Position = UDim2.new(0, x, 0, 0) b.Size = UDim2.new(0, 24, 0, 20) b.ZIndex = z + 1 b.Parent = box
		local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 6) c.Parent = b
		return b
	end
	local minus, plus = mkb("-", 0), mkb("+", 80)
	local lab = Instance.new("TextLabel")
	lab.BackgroundTransparency = 1 lab.Position = UDim2.new(0, 26, 0, 0) lab.Size = UDim2.new(0, 52, 0, 20) lab.ZIndex = z + 1
	lab.TextColor3 = Color3.fromRGB(255, 255, 255) lab.TextTransparency = 0.4 lab.TextSize = 10 lab.FontFace = F(Enum.FontWeight.Medium)
	lab.Text = "Sync 0.0s" lab.Parent = box
	local function refresh()
		local m = G2L["__music"]
		local v = m and m.lyricOffset and m.lyricOffset() or 0
		lab.Text = string.format("Sync %+.1fs", v)
	end
	local function bump(d)
		local m = G2L["__music"]
		if m and m.lyricOffset then m.lyricOffset(math.clamp(m.lyricOffset() + d, -10, 10)) end
		refresh()
	end
	local function wire(btn, d)
		local last = 0
		local function fire()
			local now = os.clock()
			if now - last < 0.25 then return end
			last = now
			bump(d)
		end
		btn.Activated:Connect(fire)
		btn.MouseButton1Click:Connect(fire)
	end
	wire(minus, -0.5) wire(plus, 0.5)
	return refresh
end

-- ===== Shadow: music player =====
local okMusic, errMusic = pcall(function()
	local TS = game:GetService("TweenService")
	local UIS = game:GetService("UserInputService")
	local RS = game:GetService("RunService")
	local WHITE = Color3.fromRGB(255, 255, 255)
	local GOTHAM = "rbxasset://fonts/families/GothamSSm.json"
	local function gf(w) return Font.new(GOTHAM, w or Enum.FontWeight.Medium, Enum.FontStyle.Normal) end
	local function mk(class, parent, props)
		local i = Instance.new(class)
		for k, v in pairs(props or {}) do i[k] = v end
		i.Parent = parent
		return i
	end
	local function round(i, r) return mk("UICorner", i, {CornerRadius = UDim.new(r, 0)}) end
	local function lbl(parent, props, maxSize)
		props.BackgroundTransparency = 1
		props.TextScaled = true
		props.TextColor3 = props.TextColor3 or WHITE
		props.FontFace = props.FontFace or gf()
		local t = mk("TextLabel", parent, props)
		mk("UITextSizeConstraint", t, {MaxTextSize = maxSize or 14, MinTextSize = 6})
		return t
	end

	local list, listCard, card = G2L["d7"], G2L["d3"], G2L["de"]

	-- re-balance the right column: song list on top, bigger player below
	listCard.Size = UDim2.new(0.3172, 0, 0.56, 0)
	card.Position = UDim2.new(0.68, 0, 0.595, 0)
	card.Size = UDim2.new(0.3172, 0, 0.385, 0)
	G2L["df"].CornerRadius = UDim.new(0.1, 0)
	for _, n in ipairs({"e0", "e1", "e2"}) do pcall(function() G2L[n]:Destroy() end) end
	G2L["d6"].Text = "Your Songs"
	G2L["dd"].Position = UDim2.new(0.3, 0, 0.0484, 0)
	list.Size = UDim2.new(0.88074, 0, 0.72, 0)
	list.ScrollBarThickness = 3
	list.CanvasSize = UDim2.new(0, 0, 0, 0)
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarImageColor3 = WHITE
	G2L["d8"].Padding = UDim.new(0, 5)

	-- icon helper (real icon when available, text glyph otherwise)
	local function iconBtn(parent, props, iconName, glyph)
		local iconColor = props.IconColor or WHITE
		props.IconColor = nil
		props.BackgroundTransparency = props.BackgroundTransparency or 1
		props.Text = ""
		props.AutoButtonColor = false
		props.BorderSizePixel = 0
		local b = mk("TextButton", parent, props)
		local img = mk("ImageLabel", b, {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0.55, 0, 0.55, 0), ScaleType = Enum.ScaleType.Fit,
			ImageColor3 = WHITE})
		local txt = lbl(b, {Text = "", Size = UDim2.new(0.6, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0), FontFace = gf(Enum.FontWeight.Bold)}, 16)
		local drawn, drawSet = Shadow._drawIcon(b, 3, iconColor)
		local drawMap = {play = "play", pause = "pause", ["skip-back"] = "prev", ["skip-forward"] = "next"}
		local function set(name, g)
			if drawMap[name] then
				img.Image = "" txt.Text = "" drawn.Visible = true drawSet(drawMap[name])
				return
			end
			drawn.Visible = false
			local id = ic(name, nil)
			if id then img.Image = id txt.Text = "" else img.Image = "" txt.Text = g end
		end
		set(iconName, glyph)
		b.MouseEnter:Connect(function() TS:Create(b, TweenInfo.new(0.12), {BackgroundTransparency = math.max(b.BackgroundTransparency - 0.08, 0)}):Play() end)
		local base = b.BackgroundTransparency
		b.MouseLeave:Connect(function() TS:Create(b, TweenInfo.new(0.12), {BackgroundTransparency = base}):Play() end)
		return b, img, txt, set
	end

	-- refresh button in the list header
	local refreshBtn = iconBtn(listCard, {
		Name = "refresh", SizeConstraint = Enum.SizeConstraint.RelativeXX, Size = UDim2.new(0.075, 0, 0.075, 0),
		Position = UDim2.new(0.86, 0, 0.04, 0), BackgroundTransparency = 0.9, BackgroundColor3 = WHITE,
	}, "refresh-cw", "R")
	round(refreshBtn, 0.5)
	local playAllBtn = iconBtn(listCard, {
		Name = "playall", SizeConstraint = Enum.SizeConstraint.RelativeXX, Size = UDim2.new(0.075, 0, 0.075, 0),
		Position = UDim2.new(0.76, 0, 0.04, 0), BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(80, 215, 125),
		IconColor = Color3.fromRGB(16, 16, 20),
	}, "play", ">")
	round(playAllBtn, 0.5)
	G2L["dd"].Size = UDim2.new(0.4, 0, 0.03, 0)

	-- ===== player card =====
	local tile = mk("Frame", card, {
		BorderSizePixel = 0, BackgroundColor3 = WHITE, BackgroundTransparency = 0.9,
		Position = UDim2.new(0.05, 0, 0.08, 0), Size = UDim2.new(0.2, 0, 0.27, 0),
	})
	round(tile, 0.2)
	mk("UIAspectRatioConstraint", tile, {AspectRatio = 1, AspectType = Enum.AspectType.FitWithinMaxSize})
	local bars = {}
	for i = 1, 4 do
		bars[i] = mk("Frame", tile, {
			BorderSizePixel = 0, BackgroundColor3 = WHITE, BackgroundTransparency = 0.15,
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0.14 + (i - 1) * 0.2, 0, 0.82, 0),
			Size = UDim2.new(0.13, 0, 0.2, 0),
		})
		round(bars[i], 0.5)
	end
	local coverImg = mk("ImageLabel", tile, {Name = "cover", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
		ScaleType = Enum.ScaleType.Crop, Image = "", Visible = false, ZIndex = 5})
	round(coverImg, 0.2)
	local artSeen = -1
	local nameLbl = lbl(card, {Name = "songname", Text = "Nothing playing", TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = gf(Enum.FontWeight.Bold), TextTruncate = Enum.TextTruncate.AtEnd, TextTransparency = 0.1,
		Position = UDim2.new(0.3, 0, 0.09, 0), Size = UDim2.new(0.46, 0, 0.15, 0)}, 16)
	local stateLbl = lbl(card, {Name = "state", Text = "Pick a song from the list", TextXAlignment = Enum.TextXAlignment.Left,
		TextTransparency = 0.55, Position = UDim2.new(0.3, 0, 0.255, 0), Size = UDim2.new(0.65, 0, 0.09, 0)}, 12)

	-- seek bar
	local seekHit = mk("TextButton", card, {
		Name = "seek", Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		Position = UDim2.new(0.05, 0, 0.405, 0), Size = UDim2.new(0.9, 0, 0.07, 0),
	})
	local seekBar = mk("Frame", seekHit, {
		BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.5,
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, 0, 0.4, 0),
	})
	round(seekBar, 0.5)
	local seekFill = mk("Frame", seekBar, {BorderSizePixel = 0, BackgroundColor3 = WHITE, Size = UDim2.new(0, 0, 1, 0)})
	round(seekFill, 0.5)
	local timeL = lbl(card, {Text = "0:00", TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 0.5,
		Position = UDim2.new(0.05, 0, 0.48, 0), Size = UDim2.new(0.25, 0, 0.065, 0)}, 11)
	local timeR = lbl(card, {Text = "0:00", TextXAlignment = Enum.TextXAlignment.Right, TextTransparency = 0.5,
		Position = UDim2.new(0.7, 0, 0.48, 0), Size = UDim2.new(0.25, 0, 0.065, 0)}, 11)

	-- controls
	local row = mk("Frame", card, {BackgroundTransparency = 1, Position = UDim2.new(0.05, 0, 0.575, 0), Size = UDim2.new(0.9, 0, 0.23, 0)})
	mk("UIListLayout", row, {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0.03, 0)})
	local function ctl(name, icon, glyph, big)
		local b, img, txt, set = iconBtn(row, {
			Name = name, Size = UDim2.new(big and 0.17 or 0.13, 0, big and 1 or 0.82, 0),
			BackgroundColor3 = WHITE, BackgroundTransparency = big and 0.05 or 1,
			IconColor = big and Color3.fromRGB(16, 16, 20) or WHITE,
		}, icon, glyph)
		mk("UIAspectRatioConstraint", b, {AspectRatio = 1, AspectType = Enum.AspectType.FitWithinMaxSize})
		round(b, 0.5)
		if big then img.ImageColor3 = Color3.fromRGB(16, 16, 20) txt.TextColor3 = Color3.fromRGB(16, 16, 20) end
		return b, img, txt, set
	end
	local shuffleB, shuffleImg, shuffleTxt = ctl("shuffle", "shuffle", "SH")
	local prevB = ctl("prev", "skip-back", "|<")
	local playB, playImg, playTxt, playSet = ctl("play", "play", ">", true)
	local nextB = ctl("next", "skip-forward", ">|")
	local repeatB, repeatImg, repeatTxt = ctl("repeat", "repeat", "LP")
	local repeatOne = lbl(repeatB, {Text = "1", Visible = false, Position = UDim2.new(0.62, 0, 0.05, 0), Size = UDim2.new(0.3, 0, 0.3, 0),
		FontFace = gf(Enum.FontWeight.Bold)}, 10)

	-- volume
	lbl(card, {Text = "Vol", TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 0.5,
		Position = UDim2.new(0.05, 0, 0.865, 0), Size = UDim2.new(0.1, 0, 0.075, 0)}, 12)
	local volHit = mk("TextButton", card, {
		Name = "volume", Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		Position = UDim2.new(0.17, 0, 0.855, 0), Size = UDim2.new(0.78, 0, 0.095, 0),
	})
	local volBar = mk("Frame", volHit, {BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.5,
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, 0, 0.35, 0)})
	round(volBar, 0.5)
	local volFill = mk("Frame", volBar, {BorderSizePixel = 0, BackgroundColor3 = WHITE, BackgroundTransparency = 0.2, Size = UDim2.new(0.3, 0, 1, 0)})
	round(volFill, 0.5)

	-- ===== state =====
	-- One engine drives both the in-menu player and the floating player (via G2L["__music"]).
	local localSongs, onlineResults = {}, {}
	local extFiles = {}
	local favs = {}
	pcall(function()
		local d = game:GetService("HttpService"):JSONDecode(readfile(".shadow/favorites.json"))
		if type(d) == "table" then favs = d end
	end)
	local function favKey(sg) return tostring(sg.source or "local") .. "|" .. tostring(sg.id or sg.name) end
	local function saveFavs() pcall(function() writefile(".shadow/favorites.json", game:GetService("HttpService"):JSONEncode(favs)) end) end
	local buildExtRows, scanExt -- filled in by the extensions section
	local viewMode = "local" -- "local" | "online"
	local view = localSongs  -- list currently shown in the menu
	local playQ, idx, sound = localSongs, nil, nil -- queue being played, position in it, current Sound
	local shuffle, loopMode = false, 1 -- loopMode: 0 off, 1 all, 2 one
	local volume = 0.3
	do
		local ok, v = pcall(readfile, ".shadow/volume")
		v = ok and tonumber(v)
		if v then volume = math.clamp(v, 0, 1) end
	end
	volFill.Size = UDim2.new(volume, 0, 1, 0)

	local activeSource = "audius"
	local playToken, loading = 0, false
	local searchSeq = 0

	local function fmt(t)
		t = math.max(math.floor(t or 0), 0)
		return string.format("%d:%02d", t // 60, t % 60)
	end
	local function pitch()
		local ok, v = pcall(readfile, ".shadow/pitch")
		return (ok and tonumber(v)) or 1
	end
	local function nowText(s)
		if s and s.artist and s.artist ~= "" then return "Now playing  •  " .. s.artist end
		return "Now playing"
	end

	local rows = {}
	local function highlightRows()
		for i, r in ipairs(rows) do
			local on = (playQ == view) and i == idx
			TS:Create(r.btn, TweenInfo.new(0.15), {BackgroundTransparency = on and 0.82 or 0.95}):Play()
			r.name.TextTransparency = on and 0 or 0.25
			r.name.TextColor3 = on and Color3.fromRGB(120, 230, 150) or WHITE
			r.dot.Visible = on
			if r.eq then r.eq.Visible = on end
			if r.img and not r.ownCover and not on then r.img.Visible = false if r.letter then r.letter.Visible = true end end
		end
	end

	-- ===== lyrics (lrclib.net, synced when available) =====
	local lyr = {lines = {}, synced = false, plain = "", status = "Play a song to load lyrics", version = 0, offset = 0}
	local lyrToken, lyrCache = 0, {}
	local lyrManual = false -- true while the person searched lyrics by hand (title-only matches are accepted)
	local HttpSvc = game:GetService("HttpService")
	local function lyrDiskPath(key)
		local h = 0
		for i = 1, #key do h = (h * 31 + key:byte(i)) % 1000000007 end
		return ".shadow/lyrics/" .. tostring(h) .. ".json"
	end
	local function lyrDiskRead(key)
		local okI, has = pcall(function() return isfile(lyrDiskPath(key)) end)
		if not okI or not has then return nil end
		local okR, raw = pcall(readfile, lyrDiskPath(key))
		if not okR then return nil end
		local okD, d = pcall(function() return HttpSvc:JSONDecode(raw) end)
		if okD and type(d) == "table" and d.k == key then return d end
		return nil
	end
	local function lyrStore(key, entry)
		lyrCache[key] = entry
		pcall(function()
			if makefolder and isfolder and not isfolder(".shadow/lyrics") then makefolder(".shadow/lyrics") end
			writefile(lyrDiskPath(key), HttpSvc:JSONEncode({k = key, synced = entry.synced, lines = entry.lines, plain = entry.plain}))
		end)
	end
	local function cleanTitle(n)
		n = tostring(n or ""):gsub("_", " ")
		n = n:gsub("%b()", " "):gsub("%b[]", " ")
		n = n:gsub("[Oo]fficial", " "):gsub("[Ll]yrics?", " "):gsub("[Mm]usic [Vv]ideo", " "):gsub("[Aa]udio", " "):gsub("%s+", " ")
		return Shadow.trim(n)
	end
	local SKIP_CREDITS = {"作词", "作曲", "编曲", "制作人", "词：", "曲："}
	local function parseLRC(text)
		local lines, offset, order = {}, 0, 0
		for line in tostring(text):gmatch("[^\r\n]+") do
			local off = line:match("^%s*%[offset:%s*([%+%-]?%d+)%s*%]")
			if off then
				offset = (tonumber(off) or 0) / 1000 -- LRC: positive offset = lyrics appear sooner
			else
				local times, rest = {}, line
				while true do
					local m, sec, after = rest:match("^%s*%[(%d+):(%d+[%.%d]*)%](.*)$")
					if not m then break end
					times[#times + 1] = tonumber(m) * 60 + tonumber(sec)
					rest = after
				end
				if #times > 0 then
					rest = rest:gsub("<%d+:%d+[%.%d]*>", "") -- enhanced-LRC per-word tags
					rest = Shadow.trim(rest)
					local skip = false
					for _, pfx in ipairs(SKIP_CREDITS) do
						if rest:sub(1, #pfx) == pfx then skip = true break end
					end
					if not skip then
						for _, t in ipairs(times) do
							order = order + 1
							lines[#lines + 1] = {t = t, text = rest, o = order}
						end
					end
				end
			end
		end
		for _, ln in ipairs(lines) do ln.t = math.max(ln.t - offset, 0) end
		table.sort(lines, function(x, y) if x.t ~= y.t then return x.t < y.t end return x.o < y.o end)
		local out = {}
		for _, ln in ipairs(lines) do
			local prev = out[#out]
			if not (prev and prev.t == ln.t and prev.text == ln.text) then out[#out + 1] = {t = ln.t, text = ln.text} end
		end
		return out
	end
	local function setLyrics(synced, lines, plain, status)
		lyr.synced, lyr.lines, lyr.plain, lyr.status = synced, lines or {}, plain or "", status or ""
		lyr.version = lyr.version + 1
	end
	local function lyrIndex(pos)
		local idx = 0
		for i, ln in ipairs(lyr.lines) do
			if ln.t <= (pos or 0) + 0.2 + lyr.offset then idx = i else break end
		end
		return idx
	end
	local lyricsShow = function() end -- assigned once the lyrics overlay exists
	local function lrcRequest(url)
		local ok, body = pcall(Shadow.http.request, {Url = url, Method = "GET"})
		if not ok or type(body) ~= "string" then return nil end
		return Shadow.http.json(body)
	end
	local NETEASE_HEADERS = {["Referer"] = "https://music.163.com/", ["User-Agent"] = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)"}
	local function jsonRequestH(url, headers)
		local ok, body = pcall(Shadow.http.request, {Url = url, Method = "GET", Headers = headers})
		if not ok or type(body) ~= "string" then return nil end
		return Shadow.http.json(body)
	end
	local function lrcPick(list)
		local synced, plain
		if type(list) == "table" then
			if list.syncedLyrics or list.plainLyrics then list = {list} end
			for _, r in ipairs(list) do
				if type(r) == "table" then
					if not synced and type(r.syncedLyrics) == "string" and r.syncedLyrics ~= "" then synced = r.syncedLyrics end
					if not plain and type(r.plainLyrics) == "string" and r.plainLyrics ~= "" then plain = r.plainLyrics end
				end
			end
		end
		return synced, plain
	end
	local function norm(x)
		x = tostring(x or ""):lower():gsub("%b()", ""):gsub("%b[]", ""):gsub("[%p%s]", "")
		return x
	end
	-- how well does an lrclib result match what is actually playing? 0 = reject (wrong song)
	local function scoreResult(r, title, artist, dur)
		if type(r) ~= "table" or r.instrumental == true then return 0 end
		local tn, an = norm(r.trackName or r.name), norm(r.artistName)
		local want, wa = norm(title), norm(artist)
		if tn == "" or want == "" then return 0 end
		local score
		if tn == want then
			score = 15
		elseif #want >= 4 and (tn:find(want, 1, true) or want:find(tn, 1, true)) and math.abs(#tn - #want) <= 6 then
			score = 8
		else
			return 0
		end
		local hasDur = dur and dur > 0 and tonumber(r.duration)
		if wa ~= "" then
			if an == "" or not (an:find(wa, 1, true) or wa:find(an, 1, true)) then return 0 end
			score = score + 6
		else
			-- artist unknown: only trust an exact title that also matches the length
			if tn ~= want then return 0 end
			if not lyrManual and (not hasDur or math.abs(r.duration - dur) > 6) then return 0 end
		end
		if hasDur then
			local diff = math.abs(r.duration - dur)
			if diff <= 3 then score = score + 6 elseif diff <= 8 then score = score + 2 elseif diff > 15 then score = score - 4 end
		end
		if type(r.syncedLyrics) == "string" and r.syncedLyrics ~= "" then score = score + 3 end
		return score
	end
	local function lyrKeyFor(s, dur, isPreview, manual)
		if manual then return "manual|" .. (s.artist or "") .. "|" .. tostring(s.name) end
		return (s.artist or "") .. "|" .. tostring(s.name) .. (isPreview and "|clip" or "") .. "|" .. tostring((dur and dur > 0) and math.floor(dur / 8) or 0)
	end
	local function fetchLyrics(s, dur, isPreview, opts)
		opts = opts or {}
		lyrToken = lyrToken + 1
		local my = lyrToken
		lyrManual = opts.manual == true
		lyr.offset = 0
		local key = lyrKeyFor(s, dur, isPreview, opts.manual)
		if not opts.force then
			local c = lyrCache[key] or lyrDiskRead(key)
			if c then
				lyrCache[key] = c
				setLyrics(c.synced, c.lines or {}, c.plain or "", c.status or "")
				return
			end
		end
		setLyrics(false, {}, "", "Searching lyrics...")

		-- artist + title ("Artist - Title" file names are common)
		local artist, title = tostring(s.artist or ""), cleanTitle(s.name)
		local a, t = title:match("^(.-)%s+%-+%s+(.+)$")
		local altArtist
		if a and t then
			if artist == "" or s.source == nil then artist = a else altArtist = a end
			title = t
		end
		title = title:gsub("%s*[Ff]eat%.?.*$", ""):gsub("%s*[Ff]t%.?.*$", "")
		title, artist = Shadow.trim(title), Shadow.trim(artist)
		if isPreview or not dur or dur <= 0 then dur = nil end -- a 30s clip says nothing about the real song length
		local enc = Shadow.http.urlencode
		local base = "https://lrclib.net/api/"

		-- show lyrics timed only when the audio really is the same recording; otherwise show them untimed
		local function publish(lines, plainFallback, listDur)
			local mismatch = dur and listDur and math.abs(listDur - dur) > 10
			if #lines > 0 and not isPreview and not mismatch then
				lyrStore(key, {synced = true, lines = lines, plain = "", status = ""})
				setLyrics(true, lines, "", "")
				return true
			end
			local plain = plainFallback and plainFallback ~= "" and (plainFallback:gsub("\r", "")) or nil
			if not plain then
				local parts = {}
				for _, ln in ipairs(lines) do if ln.text ~= "" then parts[#parts + 1] = ln.text end end
				plain = table.concat(parts, "\n")
			end
			if plain == "" then return false end
			local note = isPreview and "(30s preview clip - lyrics can't be timed)\n\n"
				or mismatch and "(This is a different version of the song - lyrics can't be timed)\n\n" or ""
			lyrStore(key, {synced = false, lines = {}, plain = note .. plain, status = ""})
			setLyrics(false, {}, note .. plain, "")
			return true
		end

		-- providers added by extensions go first
		for _, pid in ipairs(Shadow.lyricOrder or {}) do
			local prov = Shadow.lyricProviders[pid]
			if prov then
				local okP, res = pcall(prov.fetch, {title = title, artist = artist, duration = dur, source = s.source})
				if my ~= lyrToken then return end
				if okP and type(res) == "string" and Shadow.trim(res) ~= "" then
					local lines = parseLRC(res)
					if #lines >= 3 then
						if publish(lines, nil, nil) then return end
					else
						local note = isPreview and "(30s preview clip - lyrics can't be timed)\n\n" or ""
						lyrStore(key, {synced = false, lines = {}, plain = note .. res, status = ""})
						setLyrics(false, {}, note .. res, "")
						return
					end
				end
			end
		end

		-- provider 1: NetEase Cloud Music (free, no key, synced LRC) -- results are checked like the others
		local function neteaseLookup(ar)
			local q = (ar ~= "" and (ar .. " ") or "") .. title
			local d = jsonRequestH("https://music.163.com/api/search/get?type=1&limit=10&offset=0&s=" .. enc(q), NETEASE_HEADERS)
			local songs = type(d) == "table" and type(d.result) == "table" and d.result.songs
			if type(songs) ~= "table" then return nil end
			local pickId, pickScore, pickDur = nil, 0, nil
			for _, sg in ipairs(songs) do
				local names = {}
				for _, a2 in ipairs(sg.artists or sg.ar or {}) do names[#names + 1] = a2.name end
				local ms = tonumber(sg.duration or sg.dur)
				local sc = scoreResult({trackName = sg.name, artistName = table.concat(names, " "), duration = ms and ms > 0 and ms / 1000 or nil}, title, ar, dur)
				if sc > pickScore then pickId, pickScore, pickDur = sg.id, sc, (ms and ms > 0 and ms / 1000 or nil) end
			end
			if not pickId or pickScore < 15 then return nil end
			local ly = jsonRequestH("https://music.163.com/api/song/lyric?lv=1&kv=1&tv=-1&id=" .. tostring(pickId), NETEASE_HEADERS)
			local text = type(ly) == "table" and type(ly.lrc) == "table" and ly.lrc.lyric
			if type(text) == "string" and Shadow.trim(text) ~= "" then return text, pickDur end
			return nil
		end
		do
			for _, ar in ipairs({artist, altArtist or false}) do
				if ar ~= false and not (ar == "" and #title < 3) then
					local text, listDur = neteaseLookup(ar)
					if my ~= lyrToken then return end
					if text then
						local lines = parseLRC(text)
						if #lines >= 3 and publish(lines, nil, listDur) then return end
					end
				end
			end
		end

		-- provider 2: QQ Music (free, no key, synced LRC) -- same match checking
		local QQ_HEADERS = {["Referer"] = "https://y.qq.com/portal/player.html", ["User-Agent"] = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)"}
		local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
		local function b64decode(data)
			data = data:gsub("[^%w%+/=]", "")
			local out, bits, nbits = {}, 0, 0
			for c in data:gmatch(".") do
				if c == "=" then break end
				local v = B64:find(c, 1, true)
				if v then
					bits = bits * 64 + (v - 1) nbits = nbits + 6
					if nbits >= 8 then
						nbits = nbits - 8
						out[#out + 1] = string.char(math.floor(bits / 2 ^ nbits) % 256)
						bits = bits % (2 ^ nbits)
					end
				end
			end
			return table.concat(out)
		end
		local function unentity(t)
			t = t:gsub("&#(%d+);", function(n) local okC, ch = pcall(utf8.char, tonumber(n)) return okC and ch or "" end)
			t = t:gsub("&apos;", "'"):gsub("&quot;", '"'):gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&amp;", "&")
			return t
		end
		local function qqLookup(ar)
			local q = (ar ~= "" and (ar .. " ") or "") .. title
			local d = jsonRequestH("https://c.y.qq.com/soso/fcgi-bin/client_search_cp?format=json&n=10&p=1&w=" .. enc(q), QQ_HEADERS)
			local list = type(d) == "table" and type(d.data) == "table" and type(d.data.song) == "table" and d.data.song.list
			if type(list) ~= "table" then return nil end
			local pickMid, pickScore, pickDur = nil, 0, nil
			for _, sg in ipairs(list) do
				local names = {}
				for _, a2 in ipairs(sg.singer or {}) do names[#names + 1] = a2.name end
				local secs = tonumber(sg.interval)
				local sc = scoreResult({trackName = sg.songname or sg.name, artistName = table.concat(names, " "), duration = secs and secs > 0 and secs or nil}, title, ar, dur)
				if sc > pickScore and sg.songmid then pickMid, pickScore, pickDur = sg.songmid, sc, (secs and secs > 0 and secs or nil) end
			end
			if not pickMid or pickScore < 15 then return nil end
			local ly = jsonRequestH("https://c.y.qq.com/lyric/fcgi-bin/fcg_query_lyric_new.fcg?format=json&nobase64=1&songmid=" .. tostring(pickMid), QQ_HEADERS)
			local text = type(ly) == "table" and ly.lyric
			if type(text) ~= "string" or text == "" then return nil end
			if not text:find("%[%d+:%d+") then
				local okD, dec = pcall(b64decode, text)
				if okD then text = dec end
			end
			text = unentity(text)
			if text:find("%[%d+:%d+") then return text, pickDur end
			return nil
		end
		do
			for _, ar in ipairs({artist, altArtist or false}) do
				if ar ~= false and not (ar == "" and #title < 3) then
					local text, listDur = qqLookup(ar)
					if my ~= lyrToken then return end
					if text then
						local lines = parseLRC(text)
						if #lines >= 3 and publish(lines, nil, listDur) then return end
					end
				end
			end
		end

		local best, bestScore = nil, 0
		local curArtist = artist
		local function consider(list)
			if type(list) ~= "table" then return end
			if list.trackName or list.syncedLyrics or list.plainLyrics then list = {list} end
			for _, r in ipairs(list) do
				local sc = scoreResult(r, title, curArtist, dur)
				if sc > bestScore then best, bestScore = r, sc end
			end
		end
		local function good() return best ~= nil and type(best.syncedLyrics) == "string" and best.syncedLyrics ~= "" and bestScore >= 20 end
		local function runQueries(ar)
			curArtist = ar
			if ar ~= "" then
				if dur then consider(lrcRequest(base .. "get?artist_name=" .. enc(ar) .. "&track_name=" .. enc(title) .. "&duration=" .. math.floor(dur + 0.5))) end
				if not good() then consider(lrcRequest(base .. "get?artist_name=" .. enc(ar) .. "&track_name=" .. enc(title))) end
			end
			if my ~= lyrToken then return end
			if not good() then consider(lrcRequest(base .. "search?track_name=" .. enc(title) .. (ar ~= "" and ("&artist_name=" .. enc(ar)) or ""))) end
			if my ~= lyrToken then return end
			if not good() and ar ~= "" then consider(lrcRequest(base .. "search?q=" .. enc(ar .. " " .. title))) end
			if not good() and ar == "" then consider(lrcRequest(base .. "search?q=" .. enc(title))) end
		end
		runQueries(artist)
		if not good() and altArtist and norm(altArtist) ~= norm(artist) then runQueries(altArtist) end
		if my ~= lyrToken then return end

		if best then
			if type(best.syncedLyrics) == "string" and best.syncedLyrics ~= "" then
				local lines = parseLRC(best.syncedLyrics)
				if #lines > 0 and publish(lines, best.plainLyrics, tonumber(best.duration)) then return end
			end
			if type(best.plainLyrics) == "string" and best.plainLyrics ~= "" then
				local plain = best.plainLyrics:gsub("\r", "")
				lyrStore(key, {synced = false, lines = {}, plain = plain, status = ""})
				setLyrics(false, {}, plain, "")
				return
			end
		end
		-- exact artist/title lookup elsewhere (plain text)
		if artist ~= "" then
			if best then artist = curArtist end
			local d = lrcRequest("https://api.lyrics.ovh/v1/" .. enc(artist) .. "/" .. enc(title))
			if my ~= lyrToken then return end
			if type(d) == "table" and type(d.lyrics) == "string" and Shadow.trim(d.lyrics) ~= "" then
				local plain = d.lyrics:gsub("\r", "")
				lyrStore(key, {synced = false, lines = {}, plain = plain, status = ""})
				setLyrics(false, {}, plain, "")
				return
			end
		end
		-- last resort: YouTube captions (YouTube's official API has no lyrics; these are the video's subtitles)
		do
			local vid = (s.source == "youtube" and s.id) or nil
			if not vid and Shadow.sources.youtube and title ~= "" then
				local okS, res = pcall(Shadow.sources.youtube.search, (artist ~= "" and (artist .. " ") or "") .. title .. " lyrics")
				if okS and type(res) == "table" then
					for _, r in ipairs(res) do
						local hay = norm((r.title or "") .. (r.artist or ""))
						if norm(r.title or ""):find(norm(title), 1, true) and (artist == "" or hay:find(norm(artist), 1, true)) then
							vid = r.id
							break
						end
					end
				end
			end
			if my ~= lyrToken then return end
			if vid then
				for _, variant in ipairs({"&lang=en", "&lang=en&kind=asr"}) do
					local d = jsonRequestH("https://www.youtube.com/api/timedtext?fmt=json3&v=" .. enc(tostring(vid)) .. variant, nil)
					if type(d) == "table" and type(d.events) == "table" then
						local lines = {}
						for _, ev in ipairs(d.events) do
							if type(ev.segs) == "table" and ev.tStartMs then
								local parts = {}
								for _, sg in ipairs(ev.segs) do parts[#parts + 1] = sg.utf8 or "" end
								local text = Shadow.trim((table.concat(parts):gsub("\n", " ")))
								if text ~= "" and not text:match("^%[.*%]$") then lines[#lines + 1] = {t = ev.tStartMs / 1000, text = text} end
							end
						end
						if #lines >= 3 and publish(lines, nil, nil) then return end
					end
				end
			end
		end
		if my ~= lyrToken then return end
		setLyrics(false, {}, "", "No exact lyrics match for \"" .. (artist ~= "" and (artist .. " - ") or "") .. title .. "\"")
	end

	local function clipInfo(cur)
		local d = sound and sound.TimeLength or nil
		return d, (cur.source == "deezer" and d ~= nil and d <= 45)
	end
	local function lyricsSearchManual(q)
		local cur = idx and playQ[idx]
		q = Shadow.trim(tostring(q or ""))
		if not cur or q == "" then return end
		local a, t = q:match("^(.-)%s+%-+%s+(.+)$")
		if not a then a, t = "", q end
		local _, clip = clipInfo(cur)
		fetchLyrics({name = t, artist = a, source = cur.source, id = cur.id}, nil, clip, {manual = true, force = true})
		if idx and playQ[idx] == cur and (lyr.synced or lyr.plain ~= "") then
			local d, clip2 = clipInfo(cur)
			lyrStore(lyrKeyFor(cur, d, clip2), {synced = lyr.synced, lines = lyr.lines, plain = lyr.plain, status = ""})
		end
	end
	local function lyricsReload()
		local cur = idx and playQ[idx]
		if not cur then return end
		local d, clip = clipInfo(cur)
		fetchLyrics(cur, d, clip, {force = true})
	end

	-- ===== cover art (Spotify-style thumbnails) =====
	local art = {asset = nil, version = 0}
	local artCache, artToken = {}, 0
	local function setArt(a) art.asset = a art.version = art.version + 1 end
	local function loadArtUrl(url)
		if type(url) ~= "string" or url == "" then return nil end
		local getAsset = getcustomasset or getsynasset
		if not getAsset then return nil end
		local h = 0
		for i = 1, #url do h = (h * 31 + url:byte(i)) % 1000000007 end
		local base = ".shadow/cache/art_" .. tostring(h)
		for _, ext in ipairs({".jpg", ".png"}) do
			local okE, ex = pcall(isfile, base .. ext)
			if okE and ex then
				local okA, asset = pcall(getAsset, base .. ext)
				if okA and asset then return asset end
			end
		end
		local okR, bytes = pcall(Shadow.http.request, {Url = url, Method = "GET"})
		if not okR or type(bytes) ~= "string" or #bytes < 200 then return nil end
		local ext
		if bytes:sub(1, 3) == "\255\216\255" then ext = ".jpg" elseif bytes:sub(1, 4) == "\137PNG" then ext = ".png" end
		if not ext then return nil end
		if not pcall(writefile, base .. ext, bytes) then return nil end
		local okA, asset = pcall(getAsset, base .. ext)
		return okA and asset or nil
	end
	local function fetchArt(s)
		artToken = artToken + 1
		local my = artToken
		local key = (s.artist or "") .. "|" .. tostring(s.name)
		if artCache[key] ~= nil then setArt(artCache[key] or nil) return end
		setArt(nil)
		local artist, title = tostring(s.artist or ""), cleanTitle(s.name)
		local a, t = title:match("^(.-)%s+%-+%s+(.+)$")
		if a and t then
			if artist == "" or s.source == nil then artist = a end
			title = t
		end
		title = Shadow.trim((title:gsub("%s*[Ff]eat%.?.*$", "")))
		artist = Shadow.trim(artist)
		local enc = Shadow.http.urlencode
		local wantT, wantA = norm(title), norm(artist)
		local function matches(name, who)
			local nt, na = norm(name), norm(who)
			if nt == "" or not (nt == wantT or (#wantT >= 4 and (nt:find(wantT, 1, true) or wantT:find(nt, 1, true)))) then return false end
			if wantA ~= "" and not (na:find(wantA, 1, true) or wantA:find(na, 1, true)) then return false end
			return true
		end
		local asset
		local function tryUrl(u)
			if asset or my ~= artToken then return end
			asset = loadArtUrl(u)
		end
		tryUrl(s.cover)
		if s.source == "youtube" and s.id then tryUrl("https://i.ytimg.com/vi/" .. tostring(s.id) .. "/hqdefault.jpg") end
		if not asset and title ~= "" then
			local d = lrcRequest("https://itunes.apple.com/search?media=music&entity=song&limit=8&term=" .. enc((artist ~= "" and (artist .. " ") or "") .. title))
			if type(d) == "table" and type(d.results) == "table" then
				for _, r in ipairs(d.results) do
					if matches(r.trackName, r.artistName) and r.artworkUrl100 then
						tryUrl((tostring(r.artworkUrl100):gsub("100x100", "600x600")))
						if asset then break end
					end
				end
			end
		end
		if not asset and title ~= "" then
			local d = lrcRequest("https://api.deezer.com/search?limit=8&q=" .. enc((artist ~= "" and (artist .. " ") or "") .. title))
			if type(d) == "table" and type(d.data) == "table" then
				for _, r in ipairs(d.data) do
					if matches(r.title, r.artist and r.artist.name) and r.album then
						tryUrl(r.album.cover_big or r.album.cover_medium)
						if asset then break end
					end
				end
			end
		end
		if my ~= artToken then return end
		artCache[key] = asset or false
		setArt(asset)
	end

	local play
	local function pickNext(step)
		if #playQ == 0 then return nil end
		if shuffle and #playQ > 1 then
			local n = idx
			while n == idx do n = math.random(1, #playQ) end
			return n
		end
		local n = (idx or 0) + step
		if n > #playQ then n = 1 elseif n < 1 then n = #playQ end
		return n
	end

	local function setPlayIcon(playing)
		if playing then playSet("pause", "II") else playSet("play", ">") end
	end

	function play(i, list)
		if list then playQ = list end
		local s = playQ[i]
		if not s then return end
		playToken = playToken + 1
		local token = playToken
		loading = false
		if sound then sound:Stop() sound:Destroy() sound = nil end
		idx = i
		nameLbl.Text = s.name or "Unknown"
		task.spawn(fetchArt, s)
		highlightRows()

		local getAsset = getcustomasset or getsynasset
		if not getAsset then
			stateLbl.Text = "This executor can't play files (no getcustomasset)"
			setPlayIcon(false)
			return
		end

		local path = s.path
		if not path then
			-- online track: download (cached) through its source
			loading = true
			stateLbl.Text = "Loading..."
			setPlayIcon(false)
			local ok, res = pcall(Shadow._fetchTrack, s)
			if token ~= playToken then return end
			loading = false
			if not ok then
				stateLbl.Text = tostring(res):sub(1, 70)
				return
			end
			path = res
		end

		local okAsset, asset = pcall(getAsset, path)
		if not okAsset or not asset then
			stateLbl.Text = "Couldn't load this file"
			setPlayIcon(false)
			return
		end
		local snd = Instance.new("Sound")
		snd.Name = "ShadowMusic"
		snd.SoundId = asset
		snd.Volume = volume
		snd.PlaybackSpeed = pitch()
		local okParent = pcall(function() snd.Parent = workspace end)
		if not okParent or not snd.Parent then
			pcall(function() snd.Parent = game:GetService("SoundService") end)
		end
		sound = snd
		snd.Ended:Connect(function()
			if sound ~= snd then return end
			if loopMode == 2 then
				play(idx)
			elseif loopMode == 1 or idx < #playQ then
				local n = pickNext(1)
				if n then play(n) end
			else
				setPlayIcon(false)
				stateLbl.Text = "Finished"
			end
		end)
		stateLbl.Text = "Loading audio..."
		setPlayIcon(true)
		-- wait (up to 8s) for the file to load before playing
		local waited = 0
		while sound == snd and not snd.IsLoaded and waited < 8 do
			task.wait(0.1)
			waited = waited + 0.1
		end
		if token ~= playToken or sound ~= snd then return end
		snd:Play()
		stateLbl.Text = nowText(s)
		if snd.TimeLength > 0 then
			s.duration = snd.TimeLength
			for ri, r in ipairs(rows) do
				if view[ri] == s then r.len.Text = fmt(s.duration) end
			end
		end
		task.spawn(fetchLyrics, s, snd.TimeLength, s.source == "deezer" and snd.TimeLength <= 45)
		pcall(lyricsShow)
		pcall(Shadow._fire, "track", s)
		task.delay(3, function()
			if sound == snd and not snd.IsPlaying and snd.IsLoaded and snd.TimePosition == 0 and not snd.IsPaused then
				snd:Play()
			end
			if sound == snd and not snd.IsLoaded then
				stateLbl.Text = "Couldn't play this file (unsupported format?)"
				setPlayIcon(false)
			end
		end)
	end

	local function toggle()
		if not sound then
			if loading then return end
			if idx and playQ[idx] then play(idx) elseif #view > 0 then play(1, view) else stateLbl.Text = "No songs yet - add files to workspace/songs" end
			return
		end
		if sound.IsPlaying then
			sound:Pause()
			stateLbl.Text = "Paused"
			setPlayIcon(false)
		else
			sound:Resume()
			stateLbl.Text = nowText(playQ[idx])
			setPlayIcon(true)
		end
	end

	-- ===== list (local files / online results) =====
	local emptyLbl = lbl(listCard, {Name = "empty", Text = "", TextWrapped = true, TextTransparency = 0.55, Visible = false,
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.3, 0), Size = UDim2.new(0.8, 0, 0.14, 0)}, 13)

	local function setEmpty(text)
		emptyLbl.Text = text or ""
		emptyLbl.Visible = text ~= nil and text ~= ""
	end
	local function defaultEmpty()
		if #view > 0 then return "" end
		if viewMode == "ext" then return "No extensions yet\nPress the + row to create an example in workspace/extensions" end
		if viewMode == "local" then
			if #localSongs > 0 then return "No songs match your filter" end
			return "No songs yet\nPut .mp3 / .ogg / .wav files in workspace/songs, then press refresh"
		end
		return "Type a song name above and press Enter"
	end

	local function updateHeader(srcBtn)
		if viewMode == "local" then
			G2L["d6"].Text = #localSongs > 0 and ("Your Songs (" .. #localSongs .. ")") or "Your Songs"
			local total = 0
			for _, sg in ipairs(localSongs) do total = total + (sg.duration or 0) end
			local totalText = ""
			if total > 0 then
				local t = math.floor(total)
				totalText = t >= 3600 and string.format("  •  %d:%02d:%02d", t // 3600, (t % 3600) // 60, t % 60) or string.format("  •  %d:%02d", t // 60, t % 60)
			end
			G2L["dd"].Text = "Workspace/songs" .. totalText
		elseif viewMode == "ext" then
			G2L["d6"].Text = "Extensions (" .. #extFiles .. ")"
			G2L["dd"].Text = "workspace/extensions"
		else
			local src = Shadow.sources[activeSource]
			G2L["d6"].Text = #onlineResults > 0 and ("Results (" .. #onlineResults .. ")") or "Search"
			G2L["dd"].Text = src and src.name or "Online"
		end
	end

	-- local songs: filter text + sort mode decide what the list shows
	local sortModes = {"A-Z", "Z-A", "Shortest", "Longest", "Favorites"}
	local sortIdx, localFilter = 1, ""
	local function applyLocalView()
		if localFilter == "" and sortIdx == 1 then view = localSongs return end
		local out, f = {}, localFilter:lower()
		for _, sg in ipairs(localSongs) do
			local okName = f == "" or tostring(sg.name):lower():find(f, 1, true)
			if okName and (sortModes[sortIdx] ~= "Favorites" or favs[favKey(sg)]) then out[#out + 1] = sg end
		end
		local m = sortModes[sortIdx]
		table.sort(out, function(a, b)
			local an, bn = tostring(a.name):lower(), tostring(b.name):lower()
			if m == "Z-A" then return an > bn end
			if m == "Shortest" then local x, y = a.duration or 1e9, b.duration or 1e9 if x ~= y then return x < y end end
			if m == "Longest" then local x, y = a.duration or -1, b.duration or -1 if x ~= y then return x > y end end
			return an < bn
		end)
		view = out
	end

	local function clearRows()
		for _, r in ipairs(rows) do r.btn:Destroy() end
		table.clear(rows)
	end

	-- reads each local song's real length in the background (a throw-away muted Sound per file)
	local probeToken = 0
	local function probeDurations(shown)
		probeToken = probeToken + 1
		local my = probeToken
		local getAsset = getcustomasset or getsynasset
		if not getAsset then return end
		for i, sg in ipairs(shown) do
			if my ~= probeToken then return end
			if not sg.duration and sg.path then
				local okA, asset = pcall(getAsset, sg.path)
				if okA and asset then
					local sd = Instance.new("Sound")
					sd.SoundId = asset sd.Volume = 0 sd.Looped = false
					pcall(function() sd.Parent = game:GetService("SoundService") end)
					local w = 0
					while not sd.IsLoaded and w < 4 and my == probeToken do task.wait(0.1) w = w + 0.1 end
					if sd.IsLoaded and sd.TimeLength > 0 then sg.duration = sd.TimeLength end
					sd:Destroy()
					if sg.duration and rows[i] and view == shown then rows[i].len.Text = fmt(sg.duration) end
					if viewMode == "local" then updateHeader() end
				end
				task.wait(0.05)
			end
		end
	end

	local thumbToken = 0
	local function nameColor(name)
		local h = 0
		for i = 1, #name do h = (h * 31 + name:byte(i)) % 360 end
		return Color3.fromHSV(h / 360, 0.45, 0.55)
	end
	local function splitTitle(sg)
		local nm = tostring(sg.name or "Unknown")
		local a, t = nm:match("^(.-)%s+%-+%s+(.+)$")
		if a and t then return t, ((sg.artist and sg.artist ~= "") and sg.artist or a) end
		if sg.artist and sg.artist ~= "" then return nm, sg.artist end
		local src = sg.source and Shadow.sources[sg.source]
		return nm, src and (src.short or src.name) or (sg.source and tostring(sg.source)) or "Local file"
	end

	local function buildRows()
		if viewMode == "ext" then return buildExtRows() end
		clearRows()
		thumbToken = thumbToken + 1
		local myThumb = thumbToken
		local shown = view
		local GREEN = Color3.fromRGB(80, 215, 125)
		for i, sg in ipairs(shown) do
			local b = mk("TextButton", list, {
				Name = "song", Text = "", AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = i,
				BackgroundColor3 = WHITE, BackgroundTransparency = 0.95, Size = UDim2.new(1, -6, 0, 46),
			})
			round(b, 0.2)
			local accent = mk("Frame", b, {BorderSizePixel = 0, BackgroundColor3 = GREEN, Visible = false, AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(0, 3, 0, 24)})
			round(accent, 0.5)
			local title, sub = splitTitle(sg)

			-- thumbnail: cover art when we have it, otherwise a coloured tile with the first letter
			local thumb = mk("Frame", b, {BorderSizePixel = 0, BackgroundColor3 = nameColor(tostring(sg.name or "?")), ClipsDescendants = true,
				AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.new(0, 36, 0, 36)})
			round(thumb, 0.18)
			local first = title:match(utf8.charpattern) or "?"
			local letter = lbl(thumb, {Text = first:upper(), FontFace = gf(Enum.FontWeight.Bold), TextTransparency = 0.1,
				Size = UDim2.new(1, 0, 1, 0)}, 16)
			local img = mk("ImageLabel", thumb, {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ScaleType = Enum.ScaleType.Crop,
				Image = "", Visible = false, ZIndex = 2})
			local hov = mk("Frame", thumb, {BorderSizePixel = 0, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45,
				Visible = false, Size = UDim2.new(1, 0, 1, 0), ZIndex = 3})
			local _, hovSet = Shadow._drawIcon(hov, 4, WHITE)
			hovSet("play")
			local eq = mk("Frame", thumb, {BorderSizePixel = 0, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45,
				Visible = false, Size = UDim2.new(1, 0, 1, 0), ZIndex = 3})
			local eqBars = {}
			for n = 1, 3 do
				eqBars[n] = mk("Frame", eq, {BorderSizePixel = 0, BackgroundColor3 = GREEN, AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0, 9 + (n - 1) * 9, 1, -7), Size = UDim2.new(0, 3, 0, 6), ZIndex = 4})
			end

			local nm = lbl(b, {Text = title, TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 0.25, TextTruncate = Enum.TextTruncate.AtEnd,
				FontFace = gf(Enum.FontWeight.SemiBold), Position = UDim2.new(0, 54, 0, 6), Size = UDim2.new(1, -152, 0, 18)}, 14)
			lbl(b, {Text = sub, TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 0.55, TextTruncate = Enum.TextTruncate.AtEnd,
				FontFace = gf(Enum.FontWeight.Medium), Position = UDim2.new(0, 54, 0, 25), Size = UDim2.new(1, -152, 0, 14)}, 11)
			local lenLbl = lbl(b, {Text = sg.duration and fmt(sg.duration) or "", TextXAlignment = Enum.TextXAlignment.Right, TextTransparency = 0.5,
				FontFace = gf(Enum.FontWeight.Medium), Position = UDim2.new(1, -92, 0, 0), Size = UDim2.new(0, 54, 1, 0)}, 12)

			-- favourite heart
			local heartBtn = mk("TextButton", b, {Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0,
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0, 28, 0, 28), ZIndex = 5})
			local setHeart = Shadow._drawHeart(heartBtn, 6)
			local key = favKey(sg)
			setHeart(favs[key] == true)
			heartBtn.Activated:Connect(function()
				if favs[key] then favs[key] = nil else favs[key] = true end
				setHeart(favs[key] == true)
				saveFavs()
				if viewMode == "local" and sortModes[sortIdx] == "Favorites" and not favs[key] then
					applyLocalView() buildRows() updateHeader()
				end
			end)

			b.MouseEnter:Connect(function()
				if not (playQ == shown and idx == i) then
					TS:Create(b, TweenInfo.new(0.12), {BackgroundTransparency = 0.9}):Play()
					hov.Visible = true
				end
			end)
			b.MouseLeave:Connect(function()
				hov.Visible = false
				if not (playQ == shown and idx == i) then TS:Create(b, TweenInfo.new(0.12), {BackgroundTransparency = 0.95}):Play() end
			end)
			b.MouseButton1Click:Connect(function() task.spawn(play, i, shown) end)
			rows[i] = {btn = b, name = nm, dot = accent, len = lenLbl, eq = eq, eqBars = eqBars, img = img, letter = letter, ownCover = false}
		end
		setEmpty(defaultEmpty())
		highlightRows()
		task.spawn(probeDurations, shown)
		-- online results: fetch their covers one by one in the background
		task.spawn(function()
			for i, sg in ipairs(shown) do
				if myThumb ~= thumbToken then return end
				if sg.cover and rows[i] then
					local asset = loadArtUrl(sg.cover)
					if myThumb ~= thumbToken then return end
					local r = rows[i]
					if asset and r and r.img and r.img.Parent then
						r.img.Image = asset r.img.Visible = true r.ownCover = true r.letter.Visible = false
					end
				end
			end
		end)
	end

	local function scan()
		local keepName = (sound and idx and playQ[idx]) and playQ[idx].name or nil
		local wasLocalQ = playQ == localSongs
		local new = {}
		local ok, files = pcall(listfiles, "songs")
		if ok and type(files) == "table" then
			for _, f in ipairs(files) do
				local lower = f:lower()
				if lower:match("%.mp3$") or lower:match("%.wav$") or lower:match("%.ogg$") then
					local file = f:match("[^/\\]+$")
					new[#new + 1] = {path = f, file = file, name = (file:gsub("%.[^%.]+$", ""))}
				end
			end
			table.sort(new, function(a, b) return a.name:lower() < b.name:lower() end)
		end
		localSongs = new
		if wasLocalQ then
			playQ = new
			idx = nil
			if keepName then
				for i, s in ipairs(new) do
					if s.name == keepName then idx = i break end
				end
			end
		end
		if viewMode == "local" then
			applyLocalView()
			buildRows()
		end
		updateHeader()
	end

	-- ===== online search UI (mode tabs, source picker, search box) =====
	local function tabBtn(text, x, w)
		local b = mk("TextButton", listCard, {
			Text = text, AutoButtonColor = false, TextScaled = true, TextColor3 = WHITE, FontFace = gf(Enum.FontWeight.Bold),
			BackgroundColor3 = WHITE, BackgroundTransparency = 0.92, BorderSizePixel = 0,
			Position = UDim2.new(x, 0, 0.175, 0), Size = UDim2.new(w, 0, 0.055, 0),
		})
		round(b, 0.3)
		mk("UITextSizeConstraint", b, {MaxTextSize = 12, MinTextSize = 6})
		return b
	end
	local seg = mk("Frame", listCard, {Name = "segment", BorderSizePixel = 0, BackgroundColor3 = WHITE, BackgroundTransparency = 0.93,
		Position = UDim2.new(0.07926, 0, 0.1715, 0), Size = UDim2.new(0.88074, 0, 0.062, 0)})
	round(seg, 0.5)
	local tabLocal = tabBtn("Local", 0.07926, 0.29358)
	local tabOnline = tabBtn("Online", 0.37284, 0.29358)
	local tabExt = tabBtn("Extensions", 0.66642, 0.29358)
	for _, tb in ipairs({tabLocal, tabOnline, tabExt}) do round(tb, 0.5) end
	local function styleTab(btn, on)
		btn.BackgroundTransparency = on and 0.05 or 1
		btn.TextColor3 = on and Color3.fromRGB(16, 16, 20) or WHITE
	end
	local srcBtn = tabBtn("YouTube", 0.59, 0.2)
	srcBtn.BackgroundTransparency = 0.88

	local searchBox = mk("TextBox", listCard, {
		Name = "search", Text = "", PlaceholderText = "Search songs...", PlaceholderColor3 = Color3.fromRGB(150, 150, 150),
		TextColor3 = WHITE, TextScaled = true, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = gf(Enum.FontWeight.Medium), BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.5,
		BorderSizePixel = 0, Visible = false, Position = UDim2.new(0.07926, 0, 0.245, 0), Size = UDim2.new(0.71, 0, 0.065, 0),
	})
	round(searchBox, 0.3)
	mk("UITextSizeConstraint", searchBox, {MaxTextSize = 14, MinTextSize = 6})
	mk("UIPadding", searchBox, {PaddingLeft = UDim.new(0.04, 0), PaddingRight = UDim.new(0.04, 0)})
	local goBtn = mk("TextButton", listCard, {
		Text = "Go", AutoButtonColor = false, TextScaled = true, TextColor3 = Color3.fromRGB(16, 16, 20), FontFace = gf(Enum.FontWeight.Bold),
		BackgroundColor3 = WHITE, BackgroundTransparency = 0.05, BorderSizePixel = 0, Visible = false,
		Position = UDim2.new(0.80926, 0, 0.245, 0), Size = UDim2.new(0.15, 0, 0.065, 0),
	})
	round(goBtn, 0.3)
	mk("UITextSizeConstraint", goBtn, {MaxTextSize = 13, MinTextSize = 6})

	local function refreshSourceBtn()
		if viewMode == "local" then
			srcBtn.Text = "Sort: " .. sortModes[sortIdx]
			updateHeader()
			return
		end
		local src = Shadow.sources[activeSource]
		if not src then
			activeSource = Shadow.order[1]
			src = activeSource and Shadow.sources[activeSource]
		end
		srcBtn.Text = src and (src.short or src.name) or "No source"
		updateHeader()
	end

	local boxText = {["local"] = "", online = "", ext = ""}
	local settingBox = false
	local function setMode(m)
		boxText[viewMode] = searchBox.Text
		viewMode = m
		local online, isLocal, ext = m == "online", m == "local", m == "ext"
		if isLocal then applyLocalView() elseif online then view = onlineResults else view = {} end
		settingBox = true
		searchBox.Text = boxText[m] or ""
		settingBox = false
		searchBox.PlaceholderText = online and "Search songs..." or "Filter songs..."
		searchBox.Visible = not ext
		searchBox.Size = UDim2.new(online and 0.5 or 0.66, 0, 0.065, 0)
		goBtn.Visible = online
		srcBtn.Visible = not ext
		styleTab(tabLocal, isLocal)
		styleTab(tabOnline, online)
		styleTab(tabExt, ext)
		srcBtn.Position = UDim2.new(online and 0.59 or 0.76, 0, 0.245, 0)
		srcBtn.Size = UDim2.new(0.2, 0, 0.065, 0)
		emptyLbl.Position = UDim2.new(0.5, 0, ext and 0.3 or 0.45, 0)
		list.Position = UDim2.new(0.07926, 0, ext and 0.245 or 0.325, 0)
		list.Size = UDim2.new(0.88074, 0, ext and 0.70 or 0.62, 0)
		refreshSourceBtn()
		buildRows()
	end

	local function doSearch(q)
		q = Shadow.trim(q)
		if q == "" then return end
		if viewMode ~= "online" then setMode("online") end
		local src = Shadow.sources[activeSource]
		if not src then setEmpty("No source available") return end
		searchSeq = searchSeq + 1
		local my = searchSeq
		clearRows()
		setEmpty("Searching...")
		local ok, res = pcall(src.search, q)
		if my ~= searchSeq then return end
		local new = {}
		if ok and type(res) == "table" then
			for _, r in ipairs(res) do
				if type(r) == "table" then
					local t = {}
					for k, v in pairs(r) do t[k] = v end
					t.name = t.name or t.title or "Untitled"
					t.id = t.id or t.name
					t.source = src.id
					new[#new + 1] = t
				end
			end
		end
		onlineResults = new
		view = new
		Shadow._fire("search", q, src.id)
		buildRows()
		if not ok then
			setEmpty("Search failed:\n" .. tostring(res):sub(1, 110))
		elseif #new == 0 then
			setEmpty("No results")
		end
		updateHeader()
	end

	-- ===== extensions: Lua files in workspace/extensions (add song sources / lyrics providers) =====
	do
		local HttpS2 = game:GetService("HttpService")
		local extState, extEnabled = {}, {}
		pcall(function()
			local d = HttpS2:JSONDecode(readfile(".shadow/extensions.json"))
			if type(d) == "table" then extEnabled = d end
		end)
		local function saveExt() pcall(function() writefile(".shadow/extensions.json", HttpS2:JSONEncode(extEnabled)) end) end

		local function unloadExtension(name)
			local ext = extState[name]
			if not ext then return end
			for _, f in ipairs(ext.unload or {}) do pcall(f) end
			for _, id in ipairs(ext.sources or {}) do Shadow.removeSource(id) end
			for _, id in ipairs(ext.providers or {}) do Shadow.removeLyricsProvider(id) end
			extState[name] = {on = false}
		end
		local function loadExtension(name)
			local cur = extState[name]
			if cur and cur.on then return true end
			local okR, src = pcall(readfile, "extensions/" .. name)
			if not okR or type(src) ~= "string" then extState[name] = {on = false, err = "can't read the file"} return false end
			local fn, err = loadstring(src, "=" .. name)
			if not fn then
				extState[name] = {on = false, err = tostring(err)}
				warn("[Shadow] extension " .. name .. ": " .. tostring(err))
				return false
			end
			local ext = {on = true, sources = {}, providers = {}, unload = {}}
			Shadow._currentExt = ext
			local okE, errE = pcall(fn, Shadow)
			Shadow._currentExt = nil
			if not okE then
				extState[name] = ext
				unloadExtension(name)
				extState[name] = {on = false, err = tostring(errE)}
				warn("[Shadow] extension " .. name .. " failed: " .. tostring(errE))
				return false
			end
			extState[name] = ext
			return true
		end

		local EXAMPLE = [==[
-- Example Shadow extension. Switch it on in the music player's Extensions tab.
local Shadow = ... -- the Shadow API is passed in (it is also the global Shadow)

-- 1) a song source: search returns a list of tracks, resolve returns {url = "...mp3"} or {bytes = "..."}
Shadow.addSource({
	id = "example", name = "Example source", short = "Example",
	search = function(query)
		return {{id = "1", title = query .. " (demo)", artist = "Demo artist", duration = 30}}
	end,
	resolve = function(track)
		return {url = "https://example.com/song.mp3"}
	end,
})

-- 2) a lyrics provider: return an LRC string with [mm:ss.xx] times, plain text, or nil
Shadow.addLyricsProvider({
	id = "example", name = "Example lyrics",
	fetch = function(info) -- info.title, info.artist, info.duration (seconds, may be nil)
		return nil
	end,
})

Shadow.onUnload(function() print("example extension unloaded") end)
]==]
		local function createExample()
			local ok = pcall(function()
				if isfolder and not isfolder("extensions") and makefolder then makefolder("extensions") end
				if isfile and isfile("extensions/example_source.lua") then error("exists") end
				writefile("extensions/example_source.lua", EXAMPLE)
			end)
			Shadow.notify(ok and "Created extensions/example_source.lua" or "Example already exists (or files can't be written)")
		end

		local function toggleExt(name)
			local st = extState[name]
			if st and st.on then
				unloadExtension(name)
				extEnabled[name] = nil
			else
				local ok = loadExtension(name)
				extEnabled[name] = ok or nil
				if not ok then Shadow.notify("Extension error: " .. tostring((extState[name] or {}).err or "unknown"):sub(1, 60)) end
			end
			saveExt()
			buildExtRows()
		end

		buildExtRows = function()
			clearRows()
			local function addRow(i, text, status, statusColor, onClick)
				local b = mk("TextButton", list, {Name = "ext", Text = "", AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = i,
					BackgroundColor3 = WHITE, BackgroundTransparency = 0.94, Size = UDim2.new(1, -6, 0, 34)})
				round(b, 0.25)
				local nm = lbl(b, {Text = text, TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 0.2, TextTruncate = Enum.TextTruncate.AtEnd,
					FontFace = gf(Enum.FontWeight.SemiBold), Position = UDim2.new(0.04, 0, 0.2, 0), Size = UDim2.new(0.68, 0, 0.6, 0)}, 14)
				lbl(b, {Text = status or "", TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = statusColor or WHITE, TextTransparency = 0.1,
					FontFace = gf(Enum.FontWeight.Bold), Position = UDim2.new(0.74, 0, 0.2, 0), Size = UDim2.new(0.22, 0, 0.6, 0)}, 12)
				local hidden = mk("Frame", b, {Visible = false, BackgroundTransparency = 1, Size = UDim2.new(0, 1, 0, 1)}) -- keeps highlightRows happy
				local last = 0
				local function fire()
					local now = os.clock()
					if now - last < 0.3 then return end
					last = now
					task.spawn(onClick)
				end
				b.Activated:Connect(fire)
				b.MouseButton1Click:Connect(fire)
				rows[#rows + 1] = {btn = b, name = nm, dot = hidden, len = hidden}
			end
			addRow(1, "+  Create an example extension", "NEW", Color3.fromRGB(120, 230, 150), function() createExample() scanExt() end)
			for n, file in ipairs(extFiles) do
				local st = extState[file] or {}
				local label = file:gsub("%.lua$", "")
				if st.on then
					label = label .. "  •  " .. #st.sources .. " src, " .. #st.providers .. " lyr"
					addRow(n + 1, label, "ON", Color3.fromRGB(120, 230, 150), function() toggleExt(file) end)
				elseif st.err then
					addRow(n + 1, label .. "  (" .. tostring(st.err):sub(1, 40) .. ")", "ERROR", Color3.fromRGB(255, 110, 110), function() toggleExt(file) end)
				else
					addRow(n + 1, label, "OFF", WHITE, function() toggleExt(file) end)
				end
			end
			setEmpty(#extFiles == 0 and defaultEmpty() or "")
			if #extFiles == 0 then emptyLbl.Position = UDim2.new(0.5, 0, 0.42, 0) end
		end

		scanExt = function()
			pcall(function() if isfolder and makefolder and not isfolder("extensions") then makefolder("extensions") end end)
			local list2 = {}
			local ok, files = pcall(listfiles, "extensions")
			if ok and type(files) == "table" then
				for _, f in ipairs(files) do
					local file = f:match("[^/\\]+$")
					if file and file:lower():match("%.lua$") then list2[#list2 + 1] = file end
				end
			end
			table.sort(list2, function(x, y) return x:lower() < y:lower() end)
			extFiles = list2
			if viewMode == "ext" then buildExtRows() end
			updateHeader()
		end

		-- switch on the extensions that were on last time
		task.spawn(function()
			task.wait(0.3)
			scanExt()
			for _, file in ipairs(extFiles) do
				if extEnabled[file] then loadExtension(file) end
			end
			if viewMode == "ext" then buildExtRows() end
		end)
	end

	local function onTab(btn, mode)
		local last = 0
		local function fire()
			local now = os.clock()
			if now - last < 0.25 then return end
			last = now
			setMode(mode)
		end
		btn.Activated:Connect(fire)
		btn.MouseButton1Click:Connect(fire)
	end
	onTab(tabLocal, "local")
	onTab(tabOnline, "online")
	onTab(tabExt, "ext")
	srcBtn.MouseButton1Click:Connect(function()
		if viewMode == "local" then
			sortIdx = sortIdx % #sortModes + 1
			applyLocalView()
			refreshSourceBtn()
			buildRows()
			return
		end
		local n = #Shadow.order
		if n == 0 then return end
		local cur = 1
		for i, id in ipairs(Shadow.order) do if id == activeSource then cur = i end end
		activeSource = Shadow.order[(cur % n) + 1]
		refreshSourceBtn()
	end)
	searchBox.FocusLost:Connect(function(enter)
		if enter and viewMode == "online" then task.spawn(doSearch, searchBox.Text) end
	end)
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		if settingBox or viewMode ~= "local" then return end
		localFilter = searchBox.Text
		applyLocalView()
		buildRows()
		updateHeader()
	end)
	goBtn.MouseButton1Click:Connect(function() task.spawn(doSearch, searchBox.Text) end)
	refreshBtn.MouseButton1Click:Connect(function()
		if viewMode == "local" then scan()
		elseif viewMode == "ext" then scanExt()
		else task.spawn(doSearch, searchBox.Text) end
	end)

	Shadow._onSources = refreshSourceBtn
	Shadow._notify = function(t) stateLbl.Text = tostring(t):sub(1, 70) end

	scan()
	setMode("local")

	-- ===== controls (Activated works for mouse + touch / Android) =====
	local function bindClick(btn, fn)
		if not btn then return end
		btn.Active = true
		btn.AutoButtonColor = false
		-- Activated is the reliable cross-platform event
		-- Activated (mouse + touch) with MouseButton1Click as fallback; presses within 0.3s count once
		local last = 0
		local function fire(...)
			local now = os.clock()
			if now - last < 0.3 then return end
			last = now
			task.spawn(fn, ...)
		end
		btn.Activated:Connect(fire)
		btn.MouseButton1Click:Connect(fire)
	end

	bindClick(playB, toggle)
	bindClick(nextB, function()
		local n = pickNext(1)
		if n then task.spawn(play, n) end
	end)
	bindClick(prevB, function()
		if sound and sound.TimePosition > 3 then
			sound.TimePosition = 0
			return
		end
		local n = pickNext(-1)
		if n then task.spawn(play, n) end
	end)
	local function doShuffle()
		shuffle = not shuffle
		shuffleImg.ImageTransparency = shuffle and 0 or 0.65
		shuffleTxt.TextTransparency = shuffle and 0 or 0.65
		return shuffle
	end
	local function doRepeat()
		loopMode = (loopMode + 1) % 3
		repeatImg.ImageTransparency = loopMode == 0 and 0.65 or 0
		repeatTxt.TextTransparency = loopMode == 0 and 0.65 or 0
		repeatOne.Visible = loopMode == 2
		return loopMode
	end
	bindClick(shuffleB, doShuffle)
	bindClick(repeatB, doRepeat)
	shuffleImg.ImageTransparency = 0.65
	shuffleTxt.TextTransparency = 0.65

	-- drag helper for the seek and volume bars
	local function slider(hit, onValue, onDone)
		local dragging = false
		local function apply(x)
			local w = hit.AbsoluteSize.X
			if w <= 0 then return end
			onValue(math.clamp((x - hit.AbsolutePosition.X) / w, 0, 1))
		end
		hit.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				apply(input.Position.X)
			end
		end)
		UIS.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				apply(input.Position.X)
			end
		end)
		UIS.InputEnded:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				dragging = false
				if onDone then onDone() end
			end
		end)
		return function() return dragging end
	end
	local seeking = slider(seekHit, function(f)
		seekFill.Size = UDim2.new(f, 0, 1, 0)
		if sound and sound.TimeLength > 0 then sound.TimePosition = f * sound.TimeLength end
	end)
	slider(volHit, function(f)
		volume = f
		volFill.Size = UDim2.new(f, 0, 1, 0)
		if sound then sound.Volume = f end
	end, function()
		pcall(writefile, ".shadow/volume", string.format("%.2f", volume))
	end)

	-- shared API: used by the floating player and by extensions (Shadow.music)
	local api = {
		toggle = toggle,
		next = function() local n = pickNext(1) if n then task.spawn(play, n) end end,
		prev = function()
			if sound and sound.TimePosition > 3 then sound.TimePosition = 0 return end
			local n = pickNext(-1)
			if n then task.spawn(play, n) end
		end,
		info = function()
			local cur = idx and playQ[idx]
			local nm, ar = cur and cur.name or "", cur and cur.artist or ""
			local da, dt = nm:match("^(.-)%s+%-+%s+(.+)$")
			if da and dt and ar == "" then ar, nm = da, dt end
			return {
				name = nameLbl.Text,
				title = nm,
				artist = ar,
				playing = sound ~= nil and sound.IsPlaying,
				pos = sound and sound.TimePosition or 0,
				len = sound and sound.TimeLength or 0,
			}
		end,
		-- extensions: music.play({name=, source=, id=}) or music.play({name=, path="songs/x.mp3"})
		play = function(track)
			if type(track) == "table" then task.spawn(play, 1, {track}) end
		end,
		playQueue = function(list, i) task.spawn(play, i or 1, list) end,
		search = function(q, sourceId)
			if sourceId and Shadow.sources[sourceId] then activeSource = sourceId end
			searchBox.Text = tostring(q or "")
			task.spawn(doSearch, q)
		end,
		lyrics = function() return lyr end,
		lyricsSearch = lyricsSearchManual,
		lyricsReload = lyricsReload,
		lyricOffset = function(v)
			if v ~= nil then lyr.offset = tonumber(v) or 0 end
			return lyr.offset
		end,
		seekTime = function(sec)
			if sound and sound.TimeLength > 0 then sound.TimePosition = math.clamp((tonumber(sec) or 0) - lyr.offset, 0, sound.TimeLength) end
		end,
		toggleShuffle = doShuffle,
		toggleRepeat = doRepeat,
		state = function() return {shuffle = shuffle, loop = loopMode} end,
		art = function() return art end,
		seek = function(f)
			if sound and sound.TimeLength > 0 then sound.TimePosition = math.clamp(tonumber(f) or 0, 0, 1) * sound.TimeLength end
		end,
		lyricIndex = lyrIndex,
		setVolume = function(v)
			volume = math.clamp(tonumber(v) or volume, 0, 1)
			volFill.Size = UDim2.new(volume, 0, 1, 0)
			if sound then sound.Volume = volume end
		end,
	}
	G2L["__music"] = api
	Shadow.music = api

	-- lyrics button (player card) + overlay (over the song list)
	local lyrBtn = mk("TextButton", card, {Name = "lyrics", Text = "Lyrics", AutoButtonColor = false, TextScaled = true,
		TextColor3 = WHITE, FontFace = gf(Enum.FontWeight.Bold), BackgroundColor3 = WHITE, BackgroundTransparency = 0.9,
		BorderSizePixel = 0, Position = UDim2.new(0.78, 0, 0.1, 0), Size = UDim2.new(0.17, 0, 0.11, 0)})
	round(lyrBtn, 0.3)
	mk("UITextSizeConstraint", lyrBtn, {MaxTextSize = 12, MinTextSize = 6})
	local lyrFrame = mk("Frame", listCard, {Name = "lyricsview", BackgroundColor3 = Color3.fromRGB(16, 16, 20), BackgroundTransparency = 0.05,
		BorderSizePixel = 0, ZIndex = 20, Visible = false, ClipsDescendants = true, Active = true,
		Position = UDim2.new(0.04, 0, 0.04, 0), Size = UDim2.new(0.92, 0, 0.92, 0)})
	round(lyrFrame, 0.04)
	lbl(lyrFrame, {Text = "Lyrics", ZIndex = 21, TextXAlignment = Enum.TextXAlignment.Left, FontFace = gf(Enum.FontWeight.Bold),
		Position = UDim2.new(0.06, 0, 0.02, 0), Size = UDim2.new(0.22, 0, 0.07, 0)}, 16)
	local lyrClose = mk("TextButton", lyrFrame, {Text = "Close", AutoButtonColor = false, TextScaled = true, ZIndex = 21,
		TextColor3 = WHITE, FontFace = gf(Enum.FontWeight.Bold), BackgroundColor3 = WHITE, BackgroundTransparency = 0.9,
		BorderSizePixel = 0, Position = UDim2.new(0.72, 0, 0.02, 0), Size = UDim2.new(0.24, 0, 0.07, 0)})
	round(lyrClose, 0.3)
	mk("UITextSizeConstraint", lyrClose, {MaxTextSize = 12, MinTextSize = 6})
	local syncRefresh = Shadow._offsetControls(lyrFrame, 22, UDim2.new(0.3, 0, 0.02, 0))
	local lyrQuery = mk("TextBox", lyrFrame, {Name = "lyricsquery", Text = "", PlaceholderText = "Wrong lyrics? Type: artist - title",
		PlaceholderColor3 = Color3.fromRGB(150, 150, 150), TextColor3 = WHITE, TextScaled = true, ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left, FontFace = gf(Enum.FontWeight.Medium), BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.5, BorderSizePixel = 0, ZIndex = 21,
		Position = UDim2.new(0.04, 0, 0.1, 0), Size = UDim2.new(0.6, 0, 0.06, 0)})
	round(lyrQuery, 0.3)
	mk("UITextSizeConstraint", lyrQuery, {MaxTextSize = 12, MinTextSize = 6})
	mk("UIPadding", lyrQuery, {PaddingLeft = UDim.new(0.04, 0), PaddingRight = UDim.new(0.04, 0)})
	local function smallBtn(text, x, w)
		local b2 = mk("TextButton", lyrFrame, {Text = text, AutoButtonColor = false, TextScaled = true, ZIndex = 21, TextColor3 = WHITE,
			FontFace = gf(Enum.FontWeight.Bold), BackgroundColor3 = WHITE, BackgroundTransparency = 0.88, BorderSizePixel = 0,
			Position = UDim2.new(x, 0, 0.1, 0), Size = UDim2.new(w, 0, 0.06, 0)})
		round(b2, 0.3)
		mk("UITextSizeConstraint", b2, {MaxTextSize = 12, MinTextSize = 6})
		return b2
	end
	local lyrGo, lyrRetry = smallBtn("Search", 0.66, 0.15), smallBtn("Retry", 0.83, 0.13)
	local lyrScroll = mk("ScrollingFrame", lyrFrame, {ZIndex = 21, Position = UDim2.new(0.03, 0, 0.18, 0), Size = UDim2.new(0.94, 0, 0.8, 0),
		ScrollBarImageColor3 = WHITE})
	local lyrUpdate = Shadow._lyricsView(lyrScroll, 15)
	local lyrAuto = true -- open lyrics automatically when a song starts, until the user closes them
	lyricsShow = function() if lyrAuto then lyrFrame.Visible = true end end
	bindClick(lyrBtn, function() lyrFrame.Visible = not lyrFrame.Visible lyrAuto = lyrFrame.Visible end)
	bindClick(playAllBtn, function()
		if viewMode == "ext" or #view == 0 then return end
		play(shuffle and math.random(#view) or 1, view)
	end)
	bindClick(lyrClose, function() lyrFrame.Visible = false lyrAuto = false end)
	bindClick(lyrGo, function() task.spawn(api.lyricsSearch, lyrQuery.Text) end)
	bindClick(lyrRetry, function() task.spawn(api.lyricsReload) end)
	lyrQuery.FocusLost:Connect(function(enter) if enter then task.spawn(api.lyricsSearch, lyrQuery.Text) end end)

	-- ===== live updates (progress, equalizer) =====
	local acc = 0
	RS.Heartbeat:Connect(function(dt)
		acc = acc + dt
		if acc < 0.05 then return end
		acc = 0
		if lyrFrame.Visible then lyrUpdate(sound and sound.TimePosition or 0) syncRefresh() end
		if artSeen ~= art.version then
			artSeen = art.version
			coverImg.Image = art.asset or ""
			coverImg.Visible = art.asset ~= nil
			for _, b in ipairs(bars) do b.Visible = art.asset == nil end
			local pr = (playQ == view) and idx and rows[idx]
			if pr and pr.img and not pr.ownCover then
				pr.img.Image = art.asset or ""
				pr.img.Visible = art.asset ~= nil
				if pr.letter then pr.letter.Visible = art.asset == nil end
			end
		end
		do
			local tn = os.clock()
			local going = sound ~= nil and sound.IsPlaying
			for _, r in ipairs(rows) do
				if r.eqBars and r.eq.Visible then
					for n, eb in ipairs(r.eqBars) do
						eb.Size = UDim2.new(0, 3, 0, going and (4 + 14 * math.abs(math.sin(tn * (3 + n) + n))) or 5)
					end
				end
			end
		end
		local playing = sound and sound.IsPlaying
		local t = os.clock()
		for i, b in ipairs(bars) do
			local h = playing and (0.25 + 0.7 * math.abs(math.sin(t * (3 + i * 1.3) + i))) or 0.2
			b.Size = UDim2.new(0.13, 0, h * 0.7, 0)
		end
		if sound and sound.TimeLength > 0 then
			if not seeking() then seekFill.Size = UDim2.new(math.clamp(sound.TimePosition / sound.TimeLength, 0, 1), 0, 1, 0) end
			timeL.Text = fmt(sound.TimePosition)
			timeR.Text = fmt(sound.TimeLength)
		end
	end)
end)
if not okMusic then
	warn("[Shadow] music player failed to build: " .. tostring(errMusic))
	pcall(function() Shadow.notify("Music player error: " .. tostring(errMusic):sub(1, 90)) end)
end


-- ===== Shadow: floating mini music player (Spotify-style card, shown outside the menu) =====
local okMini, errMini = pcall(function()
	local UIS = game:GetService("UserInputService")
	local RS = game:GetService("RunService")
	local WHITE = Color3.fromRGB(255, 255, 255)
	local DARK = Color3.fromRGB(16, 16, 20)
	local GOTHAM = "rbxasset://fonts/families/GothamSSm.json"
	local function gf(w) return Font.new(GOTHAM, w, Enum.FontStyle.Normal) end
	local function mk(class, parent, props)
		local i = Instance.new(class)
		for k, v in pairs(props or {}) do i[k] = v end
		i.Parent = parent
		return i
	end
	local function round(i, px) return mk("UICorner", i, {CornerRadius = UDim.new(0, px)}) end
	local function api() return G2L["__music"] end
	local W, H = 340, 134

	local mini = mk("Frame", G2L["1"], {
		Name = "ShadowMiniPlayer", Visible = false, ZIndex = 1001, BorderSizePixel = 0, Active = true,
		BackgroundColor3 = Color3.fromRGB(18, 18, 22), BackgroundTransparency = 0.05,
		Position = UDim2.new(1, -W - 20, 0, 64), Size = UDim2.new(0, W, 0, H),
	})
	round(mini, 18)
	pcall(function()
		local px, py = readfile(".shadow/miniplayer_pos"):match("^(%-?%d+),(%-?%d+)$")
		if px then mini.Position = UDim2.new(0, tonumber(px), 0, tonumber(py)) end
	end)
	mk("UIStroke", mini, {Color = WHITE, Transparency = 0.88, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})

	-- drag handle: the whole top part (cover + titles)
	local drag = mk("TextButton", mini, {Name = "drag", Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		BorderSizePixel = 0, ZIndex = 1002, Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(1, 0, 0, 66)})

	-- cover art (falls back to an equalizer)
	local cover = mk("Frame", mini, {ZIndex = 1003, BackgroundColor3 = Color3.fromRGB(42, 42, 52), BorderSizePixel = 0,
		Position = UDim2.new(0, 12, 0, 12), Size = UDim2.new(0, 84, 0, 84), ClipsDescendants = true})
	round(cover, 10)
	local coverImg = mk("ImageLabel", cover, {ZIndex = 1004, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
		ScaleType = Enum.ScaleType.Crop, Image = "", Visible = false})
	local bars = {}
	for i = 1, 4 do
		bars[i] = mk("Frame", cover, {ZIndex = 1004, BorderSizePixel = 0, BackgroundColor3 = WHITE, BackgroundTransparency = 0.2,
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 20 + (i - 1) * 15, 1, -26), Size = UDim2.new(0, 9, 0, 10)})
		round(bars[i], 4)
	end

	local function text(props)
		props.ZIndex = 1004 props.BackgroundTransparency = 1 props.TextColor3 = props.TextColor3 or WHITE
		props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
		props.TextTruncate = Enum.TextTruncate.AtEnd
		return mk("TextLabel", mini, props)
	end
	local title = text({Text = "Nothing playing", FontFace = gf(Enum.FontWeight.Bold), TextSize = 15,
		Position = UDim2.new(0, 108, 0, 12), Size = UDim2.new(0, W - 122, 0, 20)})
	local artist = text({Text = "Pick a song in the menu", FontFace = gf(Enum.FontWeight.Medium), TextSize = 12, TextTransparency = 0.45,
		Position = UDim2.new(0, 108, 0, 32), Size = UDim2.new(0, W - 122, 0, 16)})
	local lyricLbl = text({Text = "", FontFace = gf(Enum.FontWeight.SemiBold), TextSize = 12, TextTransparency = 0.1,
		TextColor3 = Color3.fromRGB(120, 230, 150), Position = UDim2.new(0, 108, 0, 50), Size = UDim2.new(0, W - 122, 0, 16)})

	-- controls
	local function cbtn(x, y, size, name, kind, primary)
		local b = mk("TextButton", mini, {Name = name, ZIndex = 1003, AutoButtonColor = false, BorderSizePixel = 0, Text = "",
			BackgroundColor3 = WHITE, BackgroundTransparency = primary and 0 or 1,
			Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, size, 0, size)})
		round(b, size // 2)
		local holder, set = Shadow._drawIcon(b, 1004, primary and DARK or WHITE)
		holder.Size = UDim2.new(0.46, 0, 0.46, 0)
		set(kind)
		return b, set
	end
	local function sbtn(x, name, iconName, glyph)
		local b = mk("TextButton", mini, {Name = name, ZIndex = 1003, AutoButtonColor = false, BorderSizePixel = 0, Text = "",
			BackgroundTransparency = 1, Position = UDim2.new(0, x, 0, 72), Size = UDim2.new(0, 24, 0, 24)})
		local img = mk("ImageLabel", b, {ZIndex = 1004, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0.7, 0, 0.7, 0), ScaleType = Enum.ScaleType.Fit, ImageColor3 = WHITE})
		local txt = mk("TextLabel", b, {ZIndex = 1004, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Text = "", TextColor3 = WHITE,
			FontFace = gf(Enum.FontWeight.Bold), TextSize = 9})
		local id = ic(iconName, nil)
		if id then img.Image = id else txt.Text = glyph end
		local function setOn(on) img.ImageTransparency = on and 0 or 0.65 txt.TextTransparency = on and 0 or 0.65 end
		setOn(false)
		return b, setOn
	end
	local shuffleB, shuffleOn = sbtn(108, "shuffle", "shuffle", "SH")
	local prevB = cbtn(136, 70, 28, "prev", "prev", false)
	local playB, playSet = cbtn(168, 67, 34, "play", "play", true)
	local nextB = cbtn(208, 70, 28, "next", "next", false)
	local repeatB, repeatOn = sbtn(242, "repeat", "repeat", "LP")
	local repeatOne = mk("TextLabel", repeatB, {ZIndex = 1005, BackgroundTransparency = 1, Text = "1", TextColor3 = WHITE, Visible = false,
		FontFace = gf(Enum.FontWeight.Bold), TextSize = 9, Position = UDim2.new(0.6, 0, 0, 0), Size = UDim2.new(0.4, 0, 0.4, 0)})
	local lyrB = mk("TextButton", mini, {Name = "lyrics", ZIndex = 1003, AutoButtonColor = false, BorderSizePixel = 0, Text = "Lyrics",
		TextColor3 = WHITE, FontFace = gf(Enum.FontWeight.Bold), TextSize = 11, BackgroundColor3 = WHITE, BackgroundTransparency = 0.88,
		Position = UDim2.new(0, W - 70, 0, 71), Size = UDim2.new(0, 58, 0, 26)})
	round(lyrB, 13)

	-- progress
	local seekHit = mk("TextButton", mini, {Name = "seek", Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		ZIndex = 1003, Position = UDim2.new(0, 12, 0, 104), Size = UDim2.new(0, W - 24, 0, 16)})
	local seekBar = mk("Frame", seekHit, {ZIndex = 1003, BorderSizePixel = 0, BackgroundColor3 = WHITE, BackgroundTransparency = 0.82,
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, 0, 0, 4)})
	round(seekBar, 2)
	local fill = mk("Frame", seekBar, {ZIndex = 1004, BorderSizePixel = 0, BackgroundColor3 = WHITE, Size = UDim2.new(0, 0, 1, 0)})
	round(fill, 2)
	local knob = mk("Frame", seekBar, {ZIndex = 1005, BorderSizePixel = 0, BackgroundColor3 = WHITE, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(0, 10, 0, 10)})
	round(knob, 5)
	local timeL = text({Text = "0:00", FontFace = gf(Enum.FontWeight.Medium), TextSize = 10, TextTransparency = 0.5,
		Position = UDim2.new(0, 12, 0, 119), Size = UDim2.new(0, 60, 0, 12)})
	local timeR = text({Text = "0:00", FontFace = gf(Enum.FontWeight.Medium), TextSize = 10, TextTransparency = 0.5,
		TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(0, W - 72, 0, 119), Size = UDim2.new(0, 60, 0, 12)})

	-- lyrics panel (drops below the card)
	local panel = mk("Frame", mini, {Name = "lyricspanel", Visible = false, ZIndex = 1001, BorderSizePixel = 0, Active = true,
		BackgroundColor3 = Color3.fromRGB(18, 18, 22), BackgroundTransparency = 0.05, ClipsDescendants = true,
		Position = UDim2.new(0, 0, 1, 8), Size = UDim2.new(1, 0, 0, 250)})
	round(panel, 18)
	mk("UIStroke", panel, {Color = WHITE, Transparency = 0.88, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
	mk("TextLabel", panel, {ZIndex = 1002, BackgroundTransparency = 1, Text = "Lyrics", TextColor3 = WHITE, TextTransparency = 0.45,
		FontFace = gf(Enum.FontWeight.Bold), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.new(0, 18, 0, 10), Size = UDim2.new(0, 100, 0, 16)})
	local panelScroll = mk("ScrollingFrame", panel, {ZIndex = 1002, Position = UDim2.new(0, 10, 0, 32), Size = UDim2.new(1, -20, 1, -42),
		ScrollBarImageColor3 = WHITE})
	local syncRefresh = Shadow._offsetControls(panel, 1003, UDim2.new(1, -118, 0, 7))
	local lyrUpdate = Shadow._lyricsView(panelScroll, 16)

	-- clicks (Activated + MouseButton1Click fallback, de-duplicated)
	local function bindMini(btn, fn)
		btn.Active = true
		local last = 0
		local function fire(...)
			local now = os.clock()
			if now - last < 0.3 then return end
			last = now
			task.spawn(fn, ...)
		end
		btn.Activated:Connect(fire)
		btn.MouseButton1Click:Connect(fire)
	end
	bindMini(playB, function() if api() then api().toggle() end end)
	bindMini(nextB, function() if api() then api().next() end end)
	bindMini(prevB, function() if api() then api().prev() end end)
	bindMini(shuffleB, function() if api() and api().toggleShuffle then api().toggleShuffle() end end)
	bindMini(repeatB, function() if api() and api().toggleRepeat then api().toggleRepeat() end end)
	bindMini(lyrB, function()
		panel.Visible = not panel.Visible
		lyrB.BackgroundTransparency = panel.Visible and 0.6 or 0.88
	end)

	-- seek + drag
	local seeking, dragging, startPos, startInput = false, false, nil, nil
	local function seekTo(x)
		local w = seekHit.AbsoluteSize.X
		if w <= 0 then return end
		local f = math.clamp((x - seekHit.AbsolutePosition.X) / w, 0, 1)
		fill.Size = UDim2.new(f, 0, 1, 0)
		knob.Position = UDim2.new(f, 0, 0.5, 0)
		if api() and api().seek then api().seek(f) end
	end
	local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
	local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
	seekHit.InputBegan:Connect(function(input)
		if isPress(input) then seeking = true seekTo(input.Position.X) end
	end)
	drag.InputBegan:Connect(function(input)
		if isPress(input) then dragging = true startInput = input.Position startPos = mini.Position end
	end)
	UIS.InputChanged:Connect(function(input)
		if not isMove(input) then return end
		if seeking then seekTo(input.Position.X) end
		if dragging then
			local d = input.Position - startInput
			local cam = G2L["1"].AbsoluteSize
			local x = math.clamp(startPos.X.Offset + d.X + (startPos.X.Scale * cam.X), 0, math.max(cam.X - mini.AbsoluteSize.X, 0))
			local y = math.clamp(startPos.Y.Offset + d.Y + (startPos.Y.Scale * cam.Y), 0, math.max(cam.Y - mini.AbsoluteSize.Y, 0))
			mini.Position = UDim2.new(0, x, 0, y)
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if isPress(input) then
			if dragging then pcall(writefile, ".shadow/miniplayer_pos", string.format("%d,%d", mini.Position.X.Offset, mini.Position.Y.Offset)) end
			seeking = false dragging = false
		end
	end)

	local function fmt(t) t = math.max(math.floor(t or 0), 0) return string.format("%d:%02d", t // 60, t % 60) end
	local wasPlaying, seenArt = nil, -1
	RS.Heartbeat:Connect(function()
		if not mini.Visible or not api() then return end
		local m = api()
		local i = m.info()
		local hasTrack = i.name ~= nil and i.name ~= "" and i.name ~= "Nothing playing"
		title.Text = hasTrack and ((i.title and i.title ~= "") and i.title or i.name) or "Nothing playing"
		artist.Text = hasTrack and ((i.artist and i.artist ~= "") and i.artist or "Shadow Music") or "Pick a song in the menu"
		local a = m.art and m.art()
		if a and a.version ~= seenArt then
			seenArt = a.version
			coverImg.Image = a.asset or ""
			coverImg.Visible = a.asset ~= nil
			for _, b in ipairs(bars) do b.Visible = a.asset == nil end
		end
		timeL.Text = fmt(i.pos)
		timeR.Text = fmt(i.len)
		if not seeking then
			local f = i.len > 0 and math.clamp(i.pos / i.len, 0, 1) or 0
			fill.Size = UDim2.new(f, 0, 1, 0)
			knob.Position = UDim2.new(f, 0, 0.5, 0)
		end
		if wasPlaying ~= i.playing then
			wasPlaying = i.playing
			if i.playing then playSet("pause") else playSet("play") end
		end
		local l = m.lyrics and m.lyrics()
		if l then
			if l.synced then
				local li = m.lyricIndex(i.pos)
				lyricLbl.Text = (li > 0 and l.lines[li].text) or ""
			elseif l.plain ~= "" then
				lyricLbl.Text = "Lyrics ready - tap Lyrics"
			else
				lyricLbl.Text = hasTrack and (l.status or "") or ""
			end
		end
		if panel.Visible then lyrUpdate(i.pos) syncRefresh() end
		local st = m.state and m.state()
		if st then
			shuffleOn(st.shuffle)
			repeatOn(st.loop ~= 0)
			repeatOne.Visible = st.loop == 2
		end
		local t = os.clock()
		for n, b in ipairs(bars) do
			local h = i.playing and (8 + 30 * math.abs(math.sin(t * (3 + n * 1.3) + n))) or 8
			b.Size = UDim2.new(0, 9, 0, h)
		end
	end)

	local on = false
	pcall(function() on = readfile(".shadow/floatplayer") == "true" end)
	newtoggle("Floating Player", "Show the music player outside the menu (draggable)", function()
		pcall(writefile, ".shadow/floatplayer", "true")
		mini.Visible = true
	end, function()
		pcall(writefile, ".shadow/floatplayer", "false")
		mini.Visible = false
	end, on)
end)
if not okMini then warn("[Shadow] floating player failed to build: " .. tostring(errMini)) end


-- ===== Shadow: nicer settings rows =====
local okSet, errSet = pcall(function()
	local TS = game:GetService("TweenService")
	for _, m in ipairs(G2L['ac']:GetChildren()) do
		if m.Name == "module" then
			local st = Instance.new("UIStroke", m)
			st.Color = Color3.fromRGB(255, 255, 255) st.Transparency = 0.9 st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			for _, c in ipairs(m:GetChildren()) do
				if c:IsA("TextLabel") then
					if c.Name == "subtitle" then
						c.TextTransparency = 0.55
					else
						c.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
						c.TextTransparency = 0.1
					end
				elseif c:IsA("TextBox") then
					c.BackgroundTransparency = 0.55
					c.Size = UDim2.new(0.16, 0, 0.36, 0)
					c.Position = UDim2.new(0.8, 0, 0.17, 0)
					c.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
					c.PlaceholderText = "..."
					local pad = Instance.new("UIPadding", c)
					pad.PaddingLeft = UDim.new(0.12, 0) pad.PaddingRight = UDim.new(0.12, 0)
				elseif c:IsA("TextButton") and c.Name == "btn" then
					c.Text = "Run"
					c.BackgroundTransparency = 0.55
					c.Size = UDim2.new(0.16, 0, 0.36, 0)
					c.Position = UDim2.new(0.8, 0, 0.17, 0)
					c.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
					local base = c.BackgroundTransparency
					c.MouseEnter:Connect(function() TS:Create(c, TweenInfo.new(0.15), {BackgroundTransparency = 0.3}):Play() end)
					c.MouseLeave:Connect(function() TS:Create(c, TweenInfo.new(0.15), {BackgroundTransparency = base}):Play() end)
				elseif c:IsA("TextButton") and c.Name == "toggle" then
					c.Position = UDim2.new(0.8, 0, 0.17, 0)
					c.Size = UDim2.new(0.16, 0, 0.36, 0)
				end
			end
		end
	end
end)
if not okSet then warn("[Shadow] settings styling failed: " .. tostring(errSet)) end


-- ===== Shadow: frosted glass pass (Inset strokes, 0.5 transparency) =====
pcall(function()
	for _, d in ipairs(G2L["3"]:GetDescendants()) do
		if (d:IsA("CanvasGroup") or d:IsA("Frame")) and d.BackgroundColor3 == Color3.fromRGB(16, 16, 20)
			and d.BackgroundTransparency >= 0.7 and d.BackgroundTransparency < 1 then
			d.BackgroundTransparency = 0.5
			for _, c in ipairs(d:GetChildren()) do
				if c:IsA("UIStroke") then
					pcall(function()
						c.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
						if Enum.BorderStrokePosition then
							c.BorderStrokePosition = Enum.BorderStrokePosition.Inner
						end
					end)
				end
			end
		end
	end
end)

-- ===== load extensions from workspace/.shadow/plugins =====
pcall(function() Shadow.loadPlugins(true) end)


task.spawn(C_101);

print("[Shadow] UI loaded — look for the floating S button near the top of the screen")
return G2L["1"], require;
