--[[
    Light Hub — Universal Game Loader
    Automatically detects the current Roblox game (by Universe GameId / PlaceId)
    and loads the matching Light Hub module, with Universal fallback.
]]

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LocalPlayer = Players.LocalPlayer
end

local BaseUrl = "https://raw.githubusercontent.com/adoptmegingerbreadofficiall-gif/LightHub/main/"

local Games = {
    {
        Name = "RIVALS",
        GameIds = { 6035872082 },
        PlaceIds = { 17625359962 },
        Script = BaseUrl .. "light_hub_obf.lua",
    },
    {
        Name = "Adopt Me!",
        GameIds = { 383310974 },
        PlaceIds = { 920587237 },
        Script = BaseUrl .. "light_hub_adoptme_obf.lua",
    },
    {
        Name = "Murder Mystery 2",
        GameIds = { 66654135 },
        PlaceIds = { 142823291 },
        Script = BaseUrl .. "light_hub_mm2_obf.lua",
    },
}

local UniversalFallback = {
    Name = "Universal",
    Script = BaseUrl .. "light_hub_obf.lua",
}

local function getGuiParent()
    if typeof(gethui) == "function" then
        local ok, res = pcall(gethui)
        if ok and res and typeof(res) == "Instance" then
            if res:IsA("BasePlayerGui") or res:IsA("ScreenGui") then
                return res
            end
        end
    end
    local okCore, core = pcall(function()
        return game:GetService("CoreGui")
    end)
    if okCore and core then
        local okTest = pcall(function()
            local probe = Instance.new("Folder")
            probe.Parent = core
            probe:Destroy()
        end)
        if okTest then
            return core
        end
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local function showLoaderToast(subtitle, accentColor)
    local parent = getGuiParent()
    if not parent then
        pcall(function()
            StarterGui:SetCore("SendNotification", {
                Title = "Light Hub Loader",
                Text = tostring(subtitle),
                Duration = 3,
            })
        end)
        return
    end

    pcall(function()
        local old = parent:FindFirstChild("LightHub_LoaderToast")
        if old then old:Destroy() end
    end)

    local sg = Instance.new("ScreenGui")
    sg.Name = "LightHub_LoaderToast"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 100
    sg.Parent = parent

    local card = Instance.new("Frame")
    card.AnchorPoint = Vector2.new(0.5, 0)
    card.Position = UDim2.new(0.5, 0, 0, -70)
    card.Size = UDim2.fromOffset(300, 56)
    card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    card.BorderSizePixel = 0
    card.Parent = sg

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(226, 232, 240)
    stroke.Thickness = 1
    stroke.Parent = card

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 4, 1, -16)
    bar.Position = UDim2.fromOffset(8, 8)
    bar.BackgroundColor3 = accentColor or Color3.fromRGB(59, 130, 246)
    bar.BorderSizePixel = 0
    bar.Parent = card
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(1, 0)
    barCorner.Parent = bar

    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Position = UDim2.fromOffset(22, 8)
    title.Size = UDim2.new(1, -32, 0, 20)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color3.fromRGB(15, 23, 42)
    title.Text = "Light Hub • Universal Loader"
    title.Parent = card

    local desc = Instance.new("TextLabel")
    desc.BackgroundTransparency = 1
    desc.Position = UDim2.fromOffset(22, 28)
    desc.Size = UDim2.new(1, -32, 0, 18)
    desc.Font = Enum.Font.GothamMedium
    desc.TextSize = 12
    desc.TextXAlignment = Enum.TextXAlignment.Left
    desc.TextColor3 = Color3.fromRGB(100, 116, 139)
    desc.Text = tostring(subtitle)
    desc.Parent = card

    TweenService:Create(card, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, 0, 18),
    }):Play()

    task.delay(2.4, function()
        if sg and sg.Parent then
            local tOut = TweenService:Create(card, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
                Position = UDim2.new(0.5, 0, 0, -70),
            })
            tOut:Play()
            tOut.Completed:Wait()
            if sg and sg.Parent then
                sg:Destroy()
            end
        end
    end)
end

local function httpGetSafe(url)
    local sep = string.find(url, "?", 1, true) and "&" or "?"
    local reqUrl = url .. sep .. "t=" .. tostring(math.floor(os.time() / 15))
    local reqFn = (typeof(request) == "function" and request)
        or (typeof(http_request) == "function" and http_request)
        or (syn and typeof(syn) == "table" and typeof(syn.request) == "function" and syn.request)
        or (http and typeof(http) == "table" and typeof(http.request) == "function" and http.request)
    if reqFn then
        local okReq, res = pcall(reqFn, { Url = reqUrl, Method = "GET" })
        if okReq and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
            local status = tonumber(res.StatusCode or res.Status) or 200
            if status >= 200 and status < 300 then
                return true, res.Body
            end
        end
    end
    local ok, body = pcall(function()
        return game:HttpGet(reqUrl)
    end)
    if ok and type(body) == "string" and #body > 0 then
        return true, body
    end
    return false, tostring(body)
end

local function hasValue(list, target)
    if not list then return false end
    for _, v in ipairs(list) do
        if v == target then
            return true
        end
    end
    return false
end

local function detectGame()
    local gId = game.GameId
    local pId = game.PlaceId
    if gId == 0 then
        task.wait(0.25)
        gId = game.GameId
    end
    for _, entry in ipairs(Games) do
        if hasValue(entry.GameIds, gId) or hasValue(entry.PlaceIds, pId) then
            return entry, true
        end
    end
    return UniversalFallback, false
end

local function compileScriptFromUrl(url, chunkName)
    local okHttp, source = httpGetSafe(url)
    if not okHttp or type(source) ~= "string" or #source < 32 then
        return nil, "HTTP fetch failed"
    end
    local head = string.sub(source, 1, 256):gsub("^%s+", "")
    if head:sub(1, 1) == "<" or head:sub(1, 14) == "404: Not Found" then
        return nil, "Script not found on GitHub (404)"
    end
    local fn, compileErr = (loadstring or load)(source, chunkName or "LightHub")
    source = nil
    if not fn then
        return nil, "Compile error: " .. tostring(compileErr)
    end
    return fn, nil
end

local selected, matched = detectGame()
pcall(
    showLoaderToast,
    matched and ("Game detected: " .. selected.Name .. " — Loading...")
        or ("Universal mode (GameId: " .. tostring(game.GameId) .. ")"),
    matched and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(59, 130, 246)
)

local loadedFn, loadErr = compileScriptFromUrl(selected.Script, "LightHub_" .. selected.Name:gsub("%s+", ""))
if not loadedFn and selected.Script ~= UniversalFallback.Script then
    warn("[Light Hub Loader] " .. tostring(selected.Name) .. " failed (" .. tostring(loadErr) .. "), falling back to Universal...")
    pcall(showLoaderToast, selected.Name .. " script missing — loading Universal...", Color3.fromRGB(245, 158, 11))
    loadedFn, loadErr = compileScriptFromUrl(UniversalFallback.Script, "LightHub_Universal")
end

if loadedFn then
    task.spawn(loadedFn)
else
    warn("[Light Hub Loader] Failed to load: " .. tostring(loadErr))
    pcall(showLoaderToast, "Load error: " .. tostring(loadErr), Color3.fromRGB(239, 68, 68))
end
