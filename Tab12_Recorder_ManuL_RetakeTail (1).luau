--Note: dont use notes
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local FontKit = {}
do
    local HttpService = game:GetService("HttpService")
    local FOLDER = "SJN7_Fonts"
    local MIN_BYTES = 50000
    local WEIGHTS = {
        { name = "Regular", weight = 400, file = "Inter-Regular.otf" },
        { name = "Medium", weight = 500, file = "Inter-Medium.otf" },
        { name = "SemiBold", weight = 600, file = "Inter-SemiBold.otf" },
        { name = "Bold", weight = 700, file = "Inter-Bold.otf" },
    }
        local SOURCES = {
        "https://cdn.jsdelivr.net/gh/rsms/inter@v3.19/docs/font-files/",
        "https://raw.githubusercontent.com/rsms/inter/v3.19/docs/font-files/",
    }
    local getAsset = getcustomasset or getsynasset
    local httpRequest = (syn and syn.request) or http_request or request
    local function isFontData(body)
        if type(body) ~= "string" or #body < MIN_BYTES then
            return false
        end
        local magic = body:sub(1, 4)
        return magic == "OTTO" or magic == "\0\1\0\0" or magic == "true"
    end
    local function download(url)
        local ok, body = pcall(function()
            if httpRequest then
                local response = httpRequest({ Url = url, Method = "GET" })
                if response and response.StatusCode == 200 then
                    return response.Body
                end
                return nil
            end
            return game:HttpGet(url)
        end)
        if ok and isFontData(body) then
            return body
        end
        return nil
    end
    local function loadInter()
        if not (writefile and isfile and readfile and getAsset) then
            return nil, "executor nie ma writefile/getcustomasset"
        end
        if makefolder and isfolder and not isfolder(FOLDER) then
            makefolder(FOLDER)
        end
        local faces = {}
        for _, w in ipairs(WEIGHTS) do
            local path = FOLDER .. "/" .. w.file
                        if isfile(path) then
                local okRead, data = pcall(readfile, path)
                if not (okRead and isFontData(data)) then
                    if delfile then pcall(delfile, path) end
                end
            end
            if not isfile(path) then
                local body
                for _, base in ipairs(SOURCES) do
                    body = download(base .. w.file)
                    if body then break end
                end
                if not body then
                    return nil, "nie udalo sie pobrac " .. w.file
                end
                writefile(path, body)
            end
            faces[#faces + 1] = {
                name = w.name,
                weight = w.weight,
                style = "normal",
                assetId = getAsset(path),
            }
        end
        local familyPath = FOLDER .. "/Inter.json"
        writefile(familyPath, HttpService:JSONEncode({ name = "Inter", faces = faces }))
        return getAsset(familyPath)
    end
    local okLoad, family, reason = pcall(loadInter)
    FontKit.isInter = okLoad and family ~= nil
    if not FontKit.isInter then
        family = "rbxasset://fonts/families/BuilderSans.json"
    end
    FontKit.Regular = Font.new(family, Enum.FontWeight.Regular, Enum.FontStyle.Normal)
    FontKit.Medium = Font.new(family, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
    FontKit.SemiBold = Font.new(family, Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
    FontKit.Bold = Font.new(family, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
        function FontKit.measure(text, size, face, bounds)
        local ok, result = pcall(function()
            local params = Instance.new("GetTextBoundsParams")
            params.Text = text
            params.Font = face
            params.Size = size
            params.Width = bounds.X
            return game:GetService("TextService"):GetTextBoundsAsync(params)
        end)
        if ok and result then
            return result
        end
        return game:GetService("TextService"):GetTextSize(
            text, size, Enum.Font.BuilderSansMedium, bounds
        )
    end
end
local DEBUG_HOTKEY = Enum.UserInputType.MouseButton2
local RENDER_BIND_NAME = "DUELS_LockOnCamera"
local hotkeyEnabled = false
local lockActive = false
local lockedTarget = nil
local lockedHumanoid = nil
local selectedPlayer = nil
local autoClickEnabled = false
local targetVisibleNow = false
local showRank = false
local showWins = false
local notificationsEnabled = true
local inventoryEnabled = false
local scrapEnabled = false
local SCRAP_COLOR = Color3.fromRGB(255, 230, 80)
local SCRAP_NAMES = {
    ["clothpile"] = "Cloth",
    ["scrappile"] = "Metal",
    ["woodpile"] = "Wood",
}
local simonEnabled = true
local wardenTextEnabled = true
local objectNamesEnabled = false
local OBJECT_NAMES_RADIUS = 100 local OBJECT_NAMES_MAX = 40     local OBJECT_NAMES_COLOR = Color3.fromRGB(170, 215, 255)
local minesEnabled = false
local infiniteStaminaEnabled = false
local featureListEnabled = false
local spectatorCountEnabled = false
local MINE_ZONE_TRANSPARENCY = 0.8
local autoSplitSecondEnabled = false
local SPLIT_CLICK_LEAD = 0.005
local setSplitCommandTarget
local clearSplitCommandTarget
local refreshRoleHighlights
local clearScrapHighlights
local uiState = {
    animatedBg = true,     uiOpacity = 1,     uiBlur = 0,     beartrapHighlight = false,     bombTimerEnabled = true,     bombTimerColor = Color3.fromRGB(170, 90, 255),     sidebarCollapsed = false,     uiGlow = true,     highlightBlacklist = true,     uiSoundsEnabled = true,     blockSpectatePov = true,     recEnabled = false,     customThemeColor = nil,     blacklistColor = Color3.fromRGB(255, 220, 0),     hlFillTransparency = 1,     hlOutlineTransparency = 0,     nameSize = 11,     nameMatchColor = true,     nameColor = Color3.fromRGB(255, 255, 255),     fovRadius = 120,     aimPart = "Legs",     aimShootDelay = 0,     uiKey = Enum.KeyCode.Backquote,
    unlockKey = Enum.KeyCode.R,
    ladderKey = Enum.KeyCode.Q,
    aimKey = Enum.UserInputType.MouseButton2,     spawnKey = Enum.KeyCode.Z,                            emoteKey = Enum.KeyCode.LeftAlt,                            staminaKey = Enum.KeyCode.V,                            ragdollKey = Enum.KeyCode.B,                            featureListKey = Enum.KeyCode.F6,                            mouseBindFields = { aimKey = true, ladderKey = true, spawnKey = true, hlKey = true, emoteKey = true },
            clearableKeys = { hlKey = true, recKey = true },
    recKey = Enum.KeyCode.E,
    threeDSilentLerpSpeed = 2.5,
    threeDPredictMs = 100,
    spectatorCountEnabled = false,
}
uiState.uiKey = Enum.KeyCode.RightShift
local roleEnabled = true
local highlightAllEnabled = false
local ALL_COLOR = Color3.fromRGB(235, 235, 255)
local FORCEFIELD_COLOR = Color3.fromRGB(60, 150, 255)
local SEEKER_COLOR = Color3.fromRGB(255, 150, 0)
local WEAPON_COLORS = {
    ["knife"] = Color3.fromRGB(255, 60, 60),       ["gun"] = Color3.fromRGB(255, 80, 200),        ["hotpotatobomb"] = Color3.fromRGB(170, 90, 255), }
local WEAPON_PRIORITY = { "hotpotatobomb", "pistol", "knife", "gun" }
local function hasForceField(character)
    return character ~= nil
        and character:FindFirstChild("ForceField", true) ~= nil
end
local HP_IGNORE_ABOVE = 200
local function hasIgnoredHealth(humanoid)
    return humanoid ~= nil and humanoid.Health > HP_IGNORE_ABOVE
end
local ladderFlickSetEnabled local ladderFlickToggle
do
local ladderFlickEnabled = false
local ladderFlickCameraConn = nil
local ladderFlickStateConn = nil
local ladderFlickHumanoid = nil
local ladderFlickRotation = 0
local LADDER_FLICK_SPIN = 1440
local LADDER_FLICK_BIND = "DUELS_LadderFlickCamera"
local function ladderFlickRotate(degrees)
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end
    local rx, ry, rz = camera.CFrame:ToOrientation()
    ladderFlickRotation += degrees
    camera.CFrame = CFrame.new(camera.CFrame.Position)
        * CFrame.fromOrientation(rx, ry + math.rad(degrees), rz)
end
local function ladderFlickStopSpin()
    if ladderFlickCameraConn then
        ladderFlickCameraConn = nil
        pcall(function()
            RunService:UnbindFromRenderStep(LADDER_FLICK_BIND)
        end)
    end
end
local function ladderFlickStep(dt)
    local humanoid = ladderFlickHumanoid
    if not ladderFlickEnabled or not humanoid then
        ladderFlickStopSpin()
        return
    end
    ladderFlickRotate(LADDER_FLICK_SPIN * dt)
    local state = humanoid:GetState()
    if state ~= Enum.HumanoidStateType.Climbing then
        ladderFlickStopSpin()
        if state == Enum.HumanoidStateType.Running then
            pcall(function()
                humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end)
                                    if ladderFlickRotation ~= 0 then
                ladderFlickRotate(-ladderFlickRotation)
            end
        end
    end
end
local function ladderFlickStartSpin()
    if not ladderFlickEnabled or ladderFlickCameraConn then
        return
    end
    ladderFlickRotation = 0
    ladderFlickCameraConn = true
    RunService:BindToRenderStep(
        LADDER_FLICK_BIND,
        Enum.RenderPriority.Camera.Value + 2,
        ladderFlickStep
    )
end
local function ladderFlickDetach()
    ladderFlickStopSpin()
    if ladderFlickStateConn then
        ladderFlickStateConn:Disconnect()
        ladderFlickStateConn = nil
    end
    ladderFlickHumanoid = nil
    ladderFlickRotation = 0
end
local function ladderFlickAttach()
    ladderFlickDetach()
    local character = player.Character
    if not character then
        return
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then
        return
    end
    ladderFlickHumanoid = humanoid
        ladderFlickStateConn = humanoid.StateChanged:Connect(function(_, newState)
        if ladderFlickEnabled
            and newState == Enum.HumanoidStateType.Climbing
        then
            ladderFlickStartSpin()
        end
    end)
end
ladderFlickSetEnabled = function(state)
    ladderFlickEnabled = state and true or false
    if ladderFlickEnabled then
        ladderFlickAttach()
    else
        ladderFlickDetach()
    end
end
ladderFlickToggle = function()
    ladderFlickSetEnabled(not ladderFlickEnabled)
    return ladderFlickEnabled
end
function uiState.ladderFlickIsEnabled()
    return ladderFlickEnabled
end
player.CharacterAdded:Connect(function(character)
    ladderFlickStopSpin()
    ladderFlickHumanoid = nil
    if not ladderFlickEnabled then
        return
    end
    task.spawn(function()
        local humanoid = character:WaitForChild("Humanoid", 10)
        if humanoid and ladderFlickEnabled then
            ladderFlickAttach()
        end
    end)
end)
end
local blacklist = {}
local useBlacklist = true
uiState.teamMode = false
uiState.rootSizeOn = false
uiState.rootSize = 12 -- adjustable hitbox size, matching main.lua's default
local BLACKLIST_FILE = "duels_debug_blacklist.txt"
local COLOR_KEYS = { "knife", "gun", "bomb", "seeker", "forcefield", "scrap", "all", "blacklist", "bombtimer" }
local function getColorForKey(key)
    if key == "knife" then
        return WEAPON_COLORS["knife"]
    elseif key == "gun" then
        return WEAPON_COLORS["gun"]
    elseif key == "bomb" then
        return WEAPON_COLORS["hotpotatobomb"]
    elseif key == "seeker" then
        return SEEKER_COLOR
    elseif key == "forcefield" then
        return FORCEFIELD_COLOR
    elseif key == "scrap" then
        return SCRAP_COLOR
    elseif key == "all" then
        return ALL_COLOR
    elseif key == "blacklist" then
        return uiState.blacklistColor
    elseif key == "bombtimer" then
        return uiState.bombTimerColor
    end
    return nil
end
local function setColorForKey(key, color)
    if key == "knife" then
        WEAPON_COLORS["knife"] = color
    elseif key == "gun" then
        WEAPON_COLORS["gun"] = color
    elseif key == "bomb" then
        WEAPON_COLORS["hotpotatobomb"] = color
    elseif key == "seeker" then
        SEEKER_COLOR = color
    elseif key == "forcefield" then
        FORCEFIELD_COLOR = color
    elseif key == "scrap" then
        SCRAP_COLOR = color
    elseif key == "all" then
        ALL_COLOR = color
    elseif key == "blacklist" then
        uiState.blacklistColor = color
    elseif key == "bombtimer" then
        uiState.bombTimerColor = color
        if uiState.bombTimerSwatch then
            uiState.bombTimerSwatch.BackgroundColor3 = color
        end
    end
end
local function colorToString(color)
    return math.floor(color.R * 255 + 0.5)
        .. "," .. math.floor(color.G * 255 + 0.5)
        .. "," .. math.floor(color.B * 255 + 0.5)
end
local function stringToColor(text)
    local r, g, b = text:match("^(%d+)%s*,%s*(%d+)%s*,%s*(%d+)$")
    if r and g and b then
        return Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b))
    end
    return nil
end
function uiState.parseBind(value)
    local ok, keyCode = pcall(function()
        return Enum.KeyCode[value]
    end)
    if ok and keyCode then
        return keyCode
    end
    if value == "MouseButton2" or value == "MouseButton3" then
        return Enum.UserInputType[value]
    end
    return nil
end
function uiState.matchesBind(input, bind)
    return bind ~= nil
        and (input.KeyCode == bind or input.UserInputType == bind)
end
function uiState.setInfiniteStamina(state)
    infiniteStaminaEnabled = state and true or false
    uiState.infiniteStamina = infiniteStaminaEnabled
    pcall(function()
        player:SetAttribute("InfStamina", infiniteStaminaEnabled)
    end)
    if uiState.infiniteStaminaUpdate then
        uiState.infiniteStaminaUpdate(infiniteStaminaEnabled)
    end
    return infiniteStaminaEnabled
end
do
    local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local DEC = {}
    for i = 1, 64 do
        DEC[B64:byte(i)] = i - 1
    end
    function uiState.b64enc(data)
        local out, n = {}, 0
        for i = 1, #data, 3 do
            local a, b, c = data:byte(i, i + 2)
            local v = a * 65536 + (b or 0) * 256 + (c or 0)
            local i1, i2, i3, i4 = v // 262144 % 64, v // 4096 % 64, v // 64 % 64, v % 64
            n += 1
            out[n] = B64:sub(i1 + 1, i1 + 1) .. B64:sub(i2 + 1, i2 + 1)
                .. (b and B64:sub(i3 + 1, i3 + 1) or "=")
                .. (c and B64:sub(i4 + 1, i4 + 1) or "=")
        end
        return table.concat(out)
    end
    function uiState.b64dec(text)
        text = text:gsub("[^%w%+/=]", "")
        local out, n = {}, 0
        for i = 1, #text, 4 do
            local a, b, c, d = text:byte(i, i + 3)
            local v1, v2, v3, v4 = DEC[a], DEC[b], DEC[c], DEC[d]
            if not (v1 and v2) then
                break
            end
            local v = v1 * 262144 + v2 * 4096 + (v3 or 0) * 64 + (v4 or 0)
            local chunk = string.char(v // 65536 % 256)
            if v3 then
                chunk ..= string.char(v // 256 % 256)
            end
            if v4 then
                chunk ..= string.char(v % 256)
            end
            n += 1
            out[n] = chunk
        end
        return table.concat(out)
    end
    function uiState.clipSet(text)
        local fn = setclipboard or toclipboard or (syn and syn.write_clipboard)
            or (Clipboard and Clipboard.set)
        if type(fn) ~= "function" then
            return false
        end
        return (pcall(fn, text))
    end
    function uiState.clipGet()
        local fn = getclipboard or readclipboard or (syn and syn.get_clipboard)
            or (Clipboard and Clipboard.get)
        if type(fn) ~= "function" then
            return nil
        end
        local ok, text = pcall(fn)
        if ok and type(text) == "string" then
            return text
        end
        return nil
    end
    uiState.IMPORT_DIR = "SJN7_Import"
    uiState.EXPORT_DIR = "SJN7_Exports"
    function uiState.ensureDir(dir)
        if type(isfolder) == "function" and type(makefolder) == "function" then
            pcall(function()
                if not isfolder(dir) then
                    makefolder(dir)
                end
            end)
        end
    end
    -- .txt files from the import folder whose content starts with one of the prefixes
    function uiState.readImportFiles(prefixes)
        local found = {}
        if type(listfiles) ~= "function" or type(readfile) ~= "function"
            or type(isfolder) ~= "function"
        then
            return found
        end
        local okDir, dirExists = pcall(isfolder, uiState.IMPORT_DIR)
        if not (okDir and dirExists) then
            return found
        end
        local ok, files = pcall(listfiles, uiState.IMPORT_DIR)
        if not ok or type(files) ~= "table" then
            return found
        end
        for _, path in ipairs(files) do
            if tostring(path):lower():match("%.txt$") then
                local okRead, text = pcall(readfile, path)
                if okRead and type(text) == "string" then
                    text = text:match("^%s*(.-)%s*$")
                    for _, prefix in ipairs(prefixes) do
                        if text:sub(1, #prefix) == prefix then
                            found[#found + 1] = { text = text, path = path }
                            break
                        end
                    end
                end
            end
        end
        return found
    end
end
function uiState.buildConfigText(withToggles)
    local lines = { "[color]" }
    for _, key in ipairs(COLOR_KEYS) do
        local color = getColorForKey(key)
        if color then
            table.insert(lines, key .. "=" .. colorToString(color))
        end
    end
    table.insert(lines, "[ui]")
    table.insert(lines, "fov=" .. tostring(uiState.fovRadius))
    table.insert(lines, "aimpart=" .. tostring(uiState.aimPart))
    table.insert(lines, "aimdelay=" .. tostring(uiState.aimShootDelay))
    table.insert(lines, "silentlerp=" .. tostring(uiState.threeDSilentLerpSpeed or 2.5))
    table.insert(lines, "predictms=" .. tostring(uiState.threeDPredictMs or 100))
    table.insert(lines, "hlfill=" .. tostring(uiState.hlFillTransparency))
    table.insert(lines, "hloutline=" .. tostring(uiState.hlOutlineTransparency))
    table.insert(lines, "namesize=" .. tostring(uiState.nameSize))
    table.insert(lines, "namematch=" .. (uiState.nameMatchColor and "1" or "0"))
    table.insert(lines, "namecolor=" .. colorToString(uiState.nameColor))
    if uiState.themeName then
        table.insert(lines, "theme=" .. uiState.themeName)
    end
    if uiState.customThemeColor then
        table.insert(lines, "customtheme=" .. colorToString(uiState.customThemeColor))
    end
    table.insert(lines, "animbg=" .. (uiState.animatedBg and "1" or "0"))
    table.insert(lines, "sidebar=" .. (uiState.sidebarCollapsed and "1" or "0"))
    table.insert(lines, "gradpower=" .. tostring(uiState.gradientPower or 1))
    table.insert(lines, "uiopacity=" .. tostring(uiState.uiOpacity or 1))
    table.insert(lines, "uiblur=" .. tostring(uiState.uiBlur or 0))
    table.insert(lines, "beartraphl=" .. (uiState.beartrapHighlight and "1" or "0"))
    table.insert(lines, "bombtimer=" .. (uiState.bombTimerEnabled and "1" or "0"))
    table.insert(lines, "uiglow=" .. (uiState.uiGlow and "1" or "0"))
    table.insert(lines, "hlbl=" .. (uiState.highlightBlacklist and "1" or "0"))
    do
        local hlShow = uiState.hlShow or uiState.hlShowSaved
        if hlShow then
            local keys = {}
            for key in pairs(hlShow) do
                keys[#keys + 1] = key
            end
            table.sort(keys)
            local parts = {}
            for _, key in ipairs(keys) do
                parts[#parts + 1] = key .. ":" .. (hlShow[key] and "1" or "0")
            end
            if #parts > 0 then
                table.insert(lines, "hlshow=" .. table.concat(parts, ","))
            end
        end
    end
    do
        local opts = uiState.simonOpts or uiState.simonOptsSaved
        if opts then
            local keys = {}
            for key in pairs(opts) do
                keys[#keys + 1] = key
            end
            table.sort(keys)
            local parts = {}
            for _, key in ipairs(keys) do
                parts[#parts + 1] = key .. ":" .. (opts[key] and "1" or "0")
            end
            if #parts > 0 then
                table.insert(lines, "simonopts=" .. table.concat(parts, ","))
            end
        end
    end
    table.insert(lines, "teammode=" .. (uiState.teamMode and "1" or "0"))
    table.insert(lines, "uisound=" .. (uiState.uiSoundsEnabled and "1" or "0"))
    table.insert(lines, "autoprompt=" .. (uiState.autoPrompt and "1" or "0"))
    table.insert(lines, "emotewheel=" .. (uiState.emoteWheel and "1" or "0"))
    table.insert(lines, "wardentext=" .. (uiState.wardenText and "1" or "0"))
    table.insert(lines, "ragdolltimeon2=" .. (uiState.ragdollTimeOn and "1" or "0"))
    table.insert(lines, "rootsizeon=" .. (uiState.rootSizeOn and "1" or "0"))
    table.insert(lines, "rootsize=" .. tostring(uiState.rootSize or 12))
    table.insert(lines, "pushcd=" .. (uiState.pushCd and "1" or "0"))
    table.insert(lines, "ragdolltime2=" .. tostring(uiState.ragdollTime or 0.5))
    table.insert(lines, "knockbackreduce=" .. tostring(uiState.knockbackReduce or 1))
    table.insert(lines, "infstamina=" .. (infiniteStaminaEnabled and "1" or "0"))
    table.insert(lines, "featurelist=" .. (featureListEnabled and "1" or "0"))
    table.insert(lines, "spectatorcount=" .. (spectatorCountEnabled and "1" or "0"))
    do
        local lbShow = uiState.lbShow or uiState.lbShowSaved
        if lbShow then
            local keys = {}
            for key in pairs(lbShow) do
                keys[#keys + 1] = key
            end
            table.sort(keys)
            local parts = {}
            for _, key in ipairs(keys) do
                parts[#parts + 1] = key .. ":" .. (lbShow[key] and "1" or "0")
            end
            table.insert(lines, "lbshow=" .. table.concat(parts, ","))
        end
        local lbOn = uiState.lbEnabled
        if lbOn == nil then
            lbOn = uiState.lbEnabledSaved
        end
        if lbOn ~= nil then
            table.insert(lines, "lbenabled=" .. (lbOn and "1" or "0"))
        end
        if uiState.lbPriority then
            table.insert(lines, "lbpriority=" .. uiState.lbPriority)
        end
    end
    table.insert(lines, "uikey=" .. uiState.uiKey.Name)
    table.insert(lines, "unlockkey=" .. uiState.unlockKey.Name)
    table.insert(lines, "ladderkey=" .. uiState.ladderKey.Name)
    table.insert(lines, "aimkey=" .. uiState.aimKey.Name)
    table.insert(lines, "spawnkey=" .. uiState.spawnKey.Name)
    table.insert(lines, "staminakey=" .. uiState.staminaKey.Name)
    table.insert(lines, "featurelistkey=" .. uiState.featureListKey.Name)
    table.insert(lines, "ragdollkey=" .. uiState.ragdollKey.Name)
    table.insert(lines, "emotekey=" .. (uiState.emoteKey and uiState.emoteKey.Name or "LeftAlt"))
    table.insert(lines, "hlkey=" .. (uiState.hlKey and uiState.hlKey.Name or "none"))
    table.insert(lines, "reckey=" .. (uiState.recKey and uiState.recKey.Name or "none"))
    if uiState.panelX and uiState.panelY then
        table.insert(lines, "panel="
            .. math.floor(uiState.panelX + 0.5)
            .. "," .. math.floor(uiState.panelY + 0.5))
    end
    if withToggles and uiState.captureToggles then
        table.insert(lines, "[toggles]")
        local snapshot = uiState.captureToggles()
        local keys = {}
        for key in pairs(snapshot) do
            keys[#keys + 1] = key
        end
        table.sort(keys)
        for _, key in ipairs(keys) do
            table.insert(lines, key .. "=" .. (snapshot[key] and "1" or "0"))
        end
    end
    table.insert(lines, "[names]")
    local names = {}
    for name in pairs(blacklist) do
        table.insert(names, name)
    end
    table.sort(names)
    for _, name in ipairs(names) do
        table.insert(lines, name)
    end
    return table.concat(lines, "\n")
end
local function saveBlacklist()
    if type(writefile) ~= "function" then
        return
    end
    pcall(writefile, BLACKLIST_FILE, uiState.buildConfigText())
end
function uiState.parseConfigText(content)
    table.clear(blacklist)
    uiState.pendingToggles = nil
    local section = "names"
    for line in content:gmatch("[^\r\n]+") do
        local trimmed = line:match("^%s*(%S+)%s*$")
        if trimmed == "[color]" then
            section = "color"
        elseif trimmed == "[ui]" then
            section = "ui"
        elseif trimmed == "[names]" then
            section = "names"
        elseif trimmed == "[toggles]" then
            section = "toggles"
        elseif trimmed then
            if section == "color" then
                                local key, colorText = trimmed:match("^(%w+)=(.+)$")
                local color = colorText and stringToColor(colorText)
                if color and getColorForKey(key) then
                    setColorForKey(key, color)
                end
            elseif section == "ui" then
                local key, value = trimmed:match("^(%w+)=(.+)$")
                if key == "fov" then
                    local fov = tonumber(value)
                    if fov then
                        uiState.fovRadius = math.clamp(
                            math.floor(fov + 0.5), 20, 400
                        )
                        if uiState.applyFovSize then
                            uiState.applyFovSize()
                        end
                    end
                elseif key == "aimpart" then
                    if value == "Head" or value == "Torso" or value == "Legs" then
                        uiState.aimPart = value
                    end
                elseif key == "aimdelay" then
                    local delay = tonumber(value)
                    if delay then
                        uiState.aimShootDelay = math.clamp(math.floor(delay + 0.5), 0, 500)
                    end
                elseif key == "silentlerp" then
                    local v = tonumber(value)
                    if v then
                        uiState.threeDSilentLerpSpeed = math.clamp(v, 0, 10)
                    end
                elseif key == "predictms" then
                    local v = tonumber(value)
                    if v then
                        uiState.threeDPredictMs = math.clamp(v, 0, 500)
                    end
                elseif key == "hlfill" then
                    local v = tonumber(value)
                    if v then
                        uiState.hlFillTransparency = math.clamp(v, 0, 1)
                    end
                elseif key == "hloutline" then
                    local v = tonumber(value)
                    if v then
                        uiState.hlOutlineTransparency = math.clamp(v, 0, 1)
                    end
                elseif key == "namesize" then
                    local v = tonumber(value)
                    if v then
                        uiState.nameSize = math.clamp(math.floor(v + 0.5), 8, 20)
                    end
                elseif key == "namematch" then
                    uiState.nameMatchColor = value ~= "0"
                elseif key == "namecolor" then
                    local c = stringToColor(value)
                    if c then
                        uiState.nameColor = c
                    end
                elseif key == "theme" then
                                        uiState.themeName = value
                elseif key == "customtheme" then
                    local customColor = stringToColor(value)
                    if customColor then
                        uiState.customThemeColor = customColor
                    end
                elseif key == "sidebar" then
                    uiState.sidebarCollapsed = value == "1"
                elseif key == "animbg" then
                    uiState.animatedBg = value ~= "0"
                elseif key == "gradpower" then
                    local v = tonumber(value)
                    if v then
                        uiState.gradientPower = math.clamp(v, 0, 3)
                    end
                elseif key == "uiopacity" then
                    local v = tonumber(value)
                    if v then
                        uiState.uiOpacity = math.clamp(v, 0.2, 1)
                    end
                elseif key == "beartraphl" then
                    uiState.beartrapHighlight = value == "1"
                elseif key == "bombtimer" then
                    uiState.bombTimerEnabled = value == "1"
                elseif key == "uiblur" then
                    local v = tonumber(value)
                    if v then
                        uiState.uiBlur = math.clamp(math.floor(v + 0.5), 0, 24)
                    end
                elseif key == "uiglow" then
                    uiState.uiGlow = value ~= "0"
                elseif key == "hlbl" then
                    uiState.highlightBlacklist = value ~= "0"
                elseif key == "hlshow" then
                    uiState.hlShowSaved = uiState.hlShowSaved or {}
                    for name, flag in value:gmatch("(%w+):([01])") do
                        uiState.hlShowSaved[name] = flag == "1"
                    end
                elseif key == "simonopts" then
                    uiState.simonOptsSaved = uiState.simonOptsSaved or {}
                    for name, flag in value:gmatch("(%w+):([01])") do
                        uiState.simonOptsSaved[name] = flag == "1"
                    end
                elseif key == "teammode" then
                    uiState.teamMode = value == "1"
                elseif key == "uisound" then
                    uiState.uiSoundsEnabled = value ~= "0"
                elseif key == "autoprompt" then
                    uiState.autoPrompt = value == "1"
                elseif key == "emotewheel" then
                    uiState.emoteWheel = value == "1"
                elseif key == "emotekey" then
                    local bind = uiState.parseBind(value)
                    if bind then
                        uiState.emoteKey = bind
                    end
                elseif key == "wardentext" then
                    uiState.wardenText = value ~= "0"
                elseif key == "ragdolltimeon2" then
                    uiState.ragdollTimeOn = value == "1"
                elseif key == "rootsizeon" then
                    uiState.rootSizeOn = value == "1"
                elseif key == "rootsize" then
                    local num = tonumber(value)
                    if num then
                        uiState.rootSize = math.clamp(num, 4, 30)
                    end
                elseif key == "pushcd" then
                    uiState.pushCd = value == "1"
                elseif key == "knockbackreduce" then
                    local num = tonumber(value)
                    if num then
                        uiState.knockbackReduce = math.clamp(num, 0, 1)
                    end
                elseif key == "infstamina" then
                    infiniteStaminaEnabled = value == "1"
                    uiState.infiniteStamina = infiniteStaminaEnabled
                elseif key == "featurelist" then
                    featureListEnabled = value == "1"
                    uiState.featureListEnabled = featureListEnabled
                elseif key == "spectatorcount" then
                    spectatorCountEnabled = value == "1"
                    uiState.spectatorCountEnabled = spectatorCountEnabled
                elseif key == "staminakey" then
                    local bind = uiState.parseBind(value)
                    if bind and bind.EnumType == Enum.KeyCode then
                        uiState.staminaKey = bind
                    end
                elseif key == "featurelistkey" then
                    local bind = uiState.parseBind(value)
                    if bind and bind.EnumType == Enum.KeyCode then
                        uiState.featureListKey = bind
                    end
                elseif key == "ragdollkey" then
                    local bind = uiState.parseBind(value)
                    if bind and bind.EnumType == Enum.KeyCode then
                        uiState.ragdollKey = bind
                    end
                elseif key == "ragdolltime2" then
                    local num = tonumber(value)
                    if num then
                        uiState.ragdollTime = math.clamp(num, 0, 3)
                    end
                elseif key == "lbshow" then
                    uiState.lbShowSaved = uiState.lbShowSaved or {}
                    for name, flag in value:gmatch("(%w+):([01])") do
                        uiState.lbShowSaved[name] = flag == "1"
                    end
                elseif key == "lbenabled" then
                    uiState.lbEnabledSaved = value == "1"
                elseif key == "lbpriority" then
                    if value == "rp" or value == "wins" or value == "cell"
                        or value == "level" or value == "cash" or value == "inventory"
                    then
                        uiState.lbPriority = value
                    end
                elseif key == "panel" then
                    local x, y = value:match("^(-?%d+),(-?%d+)$")
                    if x then
                        uiState.panelX = tonumber(x)
                        uiState.panelY = tonumber(y)
                    end
                elseif key == "hlkey" then
                    uiState.hlKey = uiState.parseBind(value)
                elseif key == "reckey" then
                    uiState.recKey = uiState.parseBind(value)
                                elseif key == "uikey"
                    or key == "unlockkey"
                    or key == "ladderkey"
                    or key == "aimkey"
                    or key == "spawnkey"
                    or key == "staminakey"
                    or key == "featurelistkey"
                    or key == "ragdollkey"
                then
                    local bind = uiState.parseBind(value)
                    local allowMouse = key == "aimkey"
                        or key == "ladderkey"
                        or key == "spawnkey"
                    if bind and (allowMouse or bind.EnumType == Enum.KeyCode) then
                        if key == "uikey" then
                            uiState.uiKey = bind
                        elseif key == "unlockkey" then
                            uiState.unlockKey = bind
                        elseif key == "ladderkey" then
                            uiState.ladderKey = bind
                        elseif key == "aimkey" then
                            uiState.aimKey = bind
                        elseif key == "spawnkey" then
                            uiState.spawnKey = bind
                        elseif key == "featurelistkey" then
                            uiState.featureListKey = bind
                        elseif key == "ragdollkey" then
                            uiState.ragdollKey = bind
                        else
                            uiState.staminaKey = bind
                        end
                    end
                end
            elseif section == "toggles" then
                local key, value = trimmed:match("^(%w+)=(.+)$")
                if key then
                    uiState.pendingToggles = uiState.pendingToggles or {}
                    uiState.pendingToggles[key] = value == "1"
                end
            else
                blacklist[trimmed:lower()] = true
            end
        end
    end
end
local function loadBlacklist()
    table.clear(blacklist)
    if type(readfile) ~= "function" then
        return
    end
    local okExists, exists = pcall(isfile, BLACKLIST_FILE)
    if not (okExists and exists) then
        return
    end
    local okRead, content = pcall(readfile, BLACKLIST_FILE)
    if not okRead or type(content) ~= "string" then
        return
    end
    uiState.parseConfigText(content)
end
loadBlacklist()
-- Start each launch with the full sidebar and the neutral gray theme visible.
uiState.sidebarCollapsed = false
uiState.themeName = "Graphite"
function uiState.isTeammate(targetPlayer)
    if not uiState.teamMode or not targetPlayer or targetPlayer == player then
        return false
    end
    local myTeam = player.Team
    local theirTeam = targetPlayer.Team
    if myTeam and theirTeam then
        return myTeam == theirTeam
    end
    if player.Neutral or targetPlayer.Neutral then
        return false
    end
    return targetPlayer.TeamColor == player.TeamColor
end
local function isBlacklisted(targetPlayer, ignoreUseToggle)
    if not targetPlayer then
        return false
    end
    if not ignoreUseToggle and uiState.isTeammate(targetPlayer) then
        return true
    end
    if not useBlacklist and not ignoreUseToggle then
        return false
    end
    return blacklist[targetPlayer.Name:lower()] == true
        or blacklist[(targetPlayer.DisplayName or targetPlayer.Name):lower()] == true
end
local SEEKER_OBJECT_NAMES = {                        ["seekerhiglight"] = true,
    ["seekerhighlight"] = true,
}
local IGNORED_TOOLS = {
    ["fists"] = true,
    ["push"] = true,
}
local UI_DISPLAY_ORDER = 999999999
local VISIBLE_COLOR = Color3.fromRGB(0, 255, 80)
local HIDDEN_COLOR = Color3.fromRGB(255, 0, 0)
local LOCK_LEFT_OFFSET = 1.75
local LOCK_DOWN_OFFSET = 0.5
local gui = Instance.new("ScreenGui")
gui.Name = "LockOnDebugUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = UI_DISPLAY_ORDER
gui.IgnoreGuiInset = true
local uiContainer = nil
if type(gethui) == "function" then
    local ok, container = pcall(gethui)
    if ok and container then
        uiContainer = container
    end
end
if not uiContainer then
    local ok, coreGui = pcall(function()
        return game:GetService("CoreGui")
    end)
    if ok and coreGui then
        uiContainer = coreGui
    end
end
local parentedToContainer = false
if uiContainer then
    local ok = pcall(function()
        gui.Parent = uiContainer
    end)
    parentedToContainer = ok and gui.Parent == uiContainer
end
if not parentedToContainer then
    gui.Parent = playerGui
end
uiState.fovStyles = {
        idle = { Color3.fromRGB(255, 255, 255), 0.55, 0.97 },
    visible = { VISIBLE_COLOR, 0.05, 0.88 },
    hidden = { HIDDEN_COLOR, 0.25, 0.92 },
}
uiState.fovCircle = Instance.new("Frame")
uiState.fovCircle.Name = "AimFov"
uiState.fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
uiState.fovCircle.Position = UDim2.fromScale(0.5, 0.5)
uiState.fovCircle.Size = UDim2.fromOffset(uiState.fovRadius * 2, uiState.fovRadius * 2)
uiState.fovCircle.BackgroundColor3 = uiState.fovStyles.idle[1]
uiState.fovCircle.BackgroundTransparency = uiState.fovStyles.idle[3]
uiState.fovCircle.BorderSizePixel = 0
uiState.fovCircle.Visible = false
uiState.fovCircle.Active = false
uiState.fovCircle.Selectable = false
uiState.fovCircle.ZIndex = 1
uiState.fovCircle.Parent = gui
do
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = uiState.fovCircle
    uiState.fovStroke = Instance.new("UIStroke")
    uiState.fovStroke.Thickness = 2
    uiState.fovStroke.Color = uiState.fovStyles.idle[1]
    uiState.fovStroke.Transparency = uiState.fovStyles.idle[2]
    uiState.fovStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    uiState.fovStroke.Parent = uiState.fovCircle
end
function uiState.applyFovSize()
    local diameter = uiState.fovRadius * 2
    uiState.fovCircle.Size = UDim2.fromOffset(diameter, diameter)
end
-- Gdy lock-on faktycznie celuje kamera w cel (takze czerwone kolko + aim behind walls / wybrany gracz)
-- reczna rotacja kamery jest zablokowana. Zdejmuje sie sama, gdy lock-on przestaje celowac.
uiState.camBlockActive = false
function uiState.setCameraInputBlock(on)
    on = on and true or false
    if on == uiState.camBlockActive then
        return
    end
    uiState.camBlockActive = on
    if on then
        -- glowna blokada: czulosc myszy = 0 (dziala niezaleznie od tego, jak skrypt kamery czyta mysz)
        pcall(function()
            uiState.camSavedSens = UserInputService.MouseDeltaSensitivity
            UserInputService.MouseDeltaSensitivity = 0
        end)
        pcall(function()
            ContextActionService:BindActionAtPriority(
                "DUELS_LockOnCamBlock",
                function()
                    return Enum.ContextActionResult.Sink
                end,
                false,
                Enum.ContextActionPriority.High.Value + 200,
                Enum.UserInputType.MouseMovement,
                Enum.KeyCode.Thumbstick2
            )
        end)
    else
        pcall(function()
            if uiState.camSavedSens ~= nil then
                UserInputService.MouseDeltaSensitivity = uiState.camSavedSens
                uiState.camSavedSens = nil
            end
        end)
        pcall(function()
            ContextActionService:UnbindAction("DUELS_LockOnCamBlock")
        end)
    end
end
function uiState.setFovState(name)
    if uiState.fovStateName == name then
        return
    end
    uiState.fovStateName = name
    local style = uiState.fovStyles[name]
    uiState.fovCircle.BackgroundColor3 = style[1]
    uiState.fovStroke.Color = style[1]
    uiState.fovStroke.Transparency = style[2]
    uiState.fovCircle.BackgroundTransparency = style[3]
end
local COLORS = {
    panel = Color3.fromRGB(18, 16, 26),
    row = Color3.fromRGB(30, 27, 42),
    rowHover = Color3.fromRGB(43, 38, 60),
    border = Color3.fromRGB(54, 47, 76),
    accent = Color3.fromRGB(160, 110, 255),     switchOff = Color3.fromRGB(58, 52, 82),
    text = Color3.fromRGB(241, 237, 251),
    muted = Color3.fromRGB(144, 135, 172),
    selected = Color3.fromRGB(78, 62, 122),
    option = Color3.fromRGB(34, 31, 48),
}
local THEME_REPAINTS = {}
local function onRepaint(fn)
    table.insert(THEME_REPAINTS, fn)
end
uiState.themeOrder = {
    "Graphite", "Violet", "Indigo", "Ocean", "Aqua", "Emerald",
    "Lime", "Amber", "Sunset", "Crimson", "Rose", "Mono",
    "Midnight", "Forest", "Ember", "Orchid", "Glacier",
    "Mocha", "Teal", "Wine", "Gold", "Twilight", "Blurple",
}
-- Per-element colors. A theme that omits one falls back to its accent.
uiState.themeRoles = { "toggle", "slider", "section", "glow", "pill", "bg1", "bg2" }
function uiState.fillThemeRoles(palette)
    for _, role in ipairs(uiState.themeRoles) do
        palette[role] = palette[role] or palette.accent
    end
    return palette
end
uiState.themes = {
    Graphite = {
        panel = Color3.fromRGB(20, 20, 22), row = Color3.fromRGB(30, 30, 33),
        rowHover = Color3.fromRGB(40, 40, 44), border = Color3.fromRGB(38, 38, 42),
        accent = Color3.fromRGB(128, 130, 138), switchOff = Color3.fromRGB(52, 52, 57),
        text = Color3.fromRGB(236, 236, 239), muted = Color3.fromRGB(124, 124, 132),
        selected = Color3.fromRGB(78, 78, 86), option = Color3.fromRGB(32, 32, 36),
    },
    Violet = {
        panel = Color3.fromRGB(18, 16, 26), row = Color3.fromRGB(30, 27, 42),
        rowHover = Color3.fromRGB(43, 38, 60), border = Color3.fromRGB(54, 47, 76),
        accent = Color3.fromRGB(160, 110, 255), switchOff = Color3.fromRGB(58, 52, 82),
        text = Color3.fromRGB(241, 237, 251), muted = Color3.fromRGB(144, 135, 172),
        selected = Color3.fromRGB(78, 62, 122), option = Color3.fromRGB(34, 31, 48),
    },
    Ocean = {
        panel = Color3.fromRGB(14, 18, 26), row = Color3.fromRGB(24, 31, 44),
        rowHover = Color3.fromRGB(34, 44, 63), border = Color3.fromRGB(40, 52, 74),
        accent = Color3.fromRGB(70, 150, 255), switchOff = Color3.fromRGB(48, 60, 84),
        text = Color3.fromRGB(234, 241, 252), muted = Color3.fromRGB(118, 134, 160),
        selected = Color3.fromRGB(52, 84, 138), option = Color3.fromRGB(27, 35, 50),
    },
    Emerald = {
        panel = Color3.fromRGB(14, 22, 20), row = Color3.fromRGB(24, 35, 32),
        rowHover = Color3.fromRGB(33, 50, 45), border = Color3.fromRGB(38, 58, 52),
        accent = Color3.fromRGB(36, 184, 128), switchOff = Color3.fromRGB(46, 66, 60),
        text = Color3.fromRGB(234, 250, 244), muted = Color3.fromRGB(116, 150, 138),
        selected = Color3.fromRGB(44, 100, 80), option = Color3.fromRGB(27, 40, 36),
    },
    Crimson = {
        panel = Color3.fromRGB(24, 15, 17), row = Color3.fromRGB(38, 25, 28),
        rowHover = Color3.fromRGB(54, 35, 39), border = Color3.fromRGB(70, 44, 50),
        accent = Color3.fromRGB(255, 85, 100), switchOff = Color3.fromRGB(76, 50, 56),
        text = Color3.fromRGB(252, 238, 240), muted = Color3.fromRGB(160, 125, 131),
        selected = Color3.fromRGB(120, 48, 58), option = Color3.fromRGB(43, 29, 32),
    },
    Amber = {
        panel = Color3.fromRGB(24, 18, 14), row = Color3.fromRGB(38, 30, 23),
        rowHover = Color3.fromRGB(54, 43, 33), border = Color3.fromRGB(70, 56, 42),
        accent = Color3.fromRGB(235, 128, 52), switchOff = Color3.fromRGB(76, 62, 46),
        text = Color3.fromRGB(252, 243, 234), muted = Color3.fromRGB(160, 142, 124),
        selected = Color3.fromRGB(120, 80, 42), option = Color3.fromRGB(43, 34, 26),
    },
    Indigo = {
        panel = Color3.fromRGB(15, 15, 30), row = Color3.fromRGB(25, 25, 48),
        rowHover = Color3.fromRGB(36, 36, 68), border = Color3.fromRGB(46, 46, 86),
        accent = Color3.fromRGB(110, 110, 255), switchOff = Color3.fromRGB(52, 52, 92),
        text = Color3.fromRGB(236, 236, 253), muted = Color3.fromRGB(128, 128, 170),
        selected = Color3.fromRGB(56, 56, 128), option = Color3.fromRGB(28, 28, 54),
    },
    Aqua = {
        panel = Color3.fromRGB(12, 21, 24), row = Color3.fromRGB(21, 35, 40),
        rowHover = Color3.fromRGB(30, 50, 57), border = Color3.fromRGB(36, 60, 68),
        accent = Color3.fromRGB(34, 194, 214), switchOff = Color3.fromRGB(44, 68, 76),
        text = Color3.fromRGB(232, 248, 251), muted = Color3.fromRGB(112, 148, 158),
        selected = Color3.fromRGB(36, 92, 106), option = Color3.fromRGB(25, 40, 46),
    },
    Lime = {
        panel = Color3.fromRGB(17, 22, 13), row = Color3.fromRGB(28, 37, 21),
        rowHover = Color3.fromRGB(40, 53, 30), border = Color3.fromRGB(50, 66, 37),
        accent = Color3.fromRGB(140, 210, 60), switchOff = Color3.fromRGB(58, 74, 43),
        text = Color3.fromRGB(243, 251, 234), muted = Color3.fromRGB(130, 152, 110),
        selected = Color3.fromRGB(70, 100, 36), option = Color3.fromRGB(31, 41, 24),
    },
    Sunset = {
        panel = Color3.fromRGB(26, 16, 16), row = Color3.fromRGB(42, 26, 25),
        rowHover = Color3.fromRGB(60, 37, 35), border = Color3.fromRGB(78, 48, 45),
        accent = Color3.fromRGB(255, 112, 80), switchOff = Color3.fromRGB(84, 54, 50),
        text = Color3.fromRGB(255, 240, 234), muted = Color3.fromRGB(170, 130, 122),
        selected = Color3.fromRGB(132, 62, 48), option = Color3.fromRGB(47, 30, 29),
    },
    Rose = {
        panel = Color3.fromRGB(25, 15, 22), row = Color3.fromRGB(39, 25, 34),
        rowHover = Color3.fromRGB(55, 35, 48), border = Color3.fromRGB(72, 45, 62),
        accent = Color3.fromRGB(240, 98, 172), switchOff = Color3.fromRGB(78, 50, 68),
        text = Color3.fromRGB(252, 238, 246), muted = Color3.fromRGB(162, 126, 148),
        selected = Color3.fromRGB(122, 52, 92), option = Color3.fromRGB(44, 29, 39),
    },
    Mono = {
        panel = Color3.fromRGB(12, 12, 12), row = Color3.fromRGB(22, 22, 22),
        rowHover = Color3.fromRGB(34, 34, 34), border = Color3.fromRGB(46, 46, 46),
        accent = Color3.fromRGB(150, 150, 158), switchOff = Color3.fromRGB(58, 58, 60),
        text = Color3.fromRGB(245, 245, 247), muted = Color3.fromRGB(130, 130, 134),
        selected = Color3.fromRGB(88, 88, 92), option = Color3.fromRGB(26, 26, 26),
    },
    Midnight = {
        panel = Color3.fromRGB(15, 18, 26),
        row = Color3.fromRGB(25, 30, 42),
        rowHover = Color3.fromRGB(36, 43, 60),
        border = Color3.fromRGB(46, 55, 76),
        switchOff = Color3.fromRGB(52, 62, 84),
        text = Color3.fromRGB(233, 237, 245),
        muted = Color3.fromRGB(140, 149, 168),
        selected = Color3.fromRGB(47, 69, 122),
        option = Color3.fromRGB(30, 36, 48),
        accent = Color3.fromRGB(95, 162, 250),
        toggle = Color3.fromRGB(70, 135, 220),
        slider = Color3.fromRGB(128, 153, 255),
        section = Color3.fromRGB(178, 222, 255),
        glow = Color3.fromRGB(95, 162, 250),
        pill = Color3.fromRGB(66, 124, 200),
        bg1 = Color3.fromRGB(75, 151, 250),
        bg2 = Color3.fromRGB(75, 81, 250),
    },
    Forest = {
        panel = Color3.fromRGB(17, 26, 21),
        row = Color3.fromRGB(28, 42, 35),
        rowHover = Color3.fromRGB(40, 60, 50),
        border = Color3.fromRGB(50, 76, 64),
        switchOff = Color3.fromRGB(57, 84, 71),
        text = Color3.fromRGB(235, 245, 240),
        muted = Color3.fromRGB(144, 168, 157),
        selected = Color3.fromRGB(54, 122, 90),
        option = Color3.fromRGB(33, 48, 41),
        accent = Color3.fromRGB(91, 217, 150),
        toggle = Color3.fromRGB(69, 191, 126),
        slider = Color3.fromRGB(120, 222, 195),
        section = Color3.fromRGB(164, 222, 197),
        glow = Color3.fromRGB(91, 217, 150),
        pill = Color3.fromRGB(64, 173, 115),
        bg1 = Color3.fromRGB(65, 217, 136),
        bg2 = Color3.fromRGB(65, 217, 207),
    },
    Ember = {
        panel = Color3.fromRGB(26, 19, 15),
        row = Color3.fromRGB(42, 32, 25),
        rowHover = Color3.fromRGB(60, 46, 36),
        border = Color3.fromRGB(76, 58, 46),
        switchOff = Color3.fromRGB(84, 65, 52),
        text = Color3.fromRGB(245, 238, 233),
        muted = Color3.fromRGB(168, 151, 140),
        selected = Color3.fromRGB(122, 77, 47),
        option = Color3.fromRGB(48, 37, 30),
        accent = Color3.fromRGB(250, 145, 65),
        toggle = Color3.fromRGB(220, 120, 44),
        slider = Color3.fromRGB(255, 202, 97),
        section = Color3.fromRGB(255, 212, 148),
        glow = Color3.fromRGB(250, 145, 65),
        pill = Color3.fromRGB(200, 110, 42),
        bg1 = Color3.fromRGB(250, 145, 65),
        bg2 = Color3.fromRGB(250, 213, 65),
    },
    Orchid = {
        panel = Color3.fromRGB(22, 16, 26),
        row = Color3.fromRGB(37, 26, 42),
        rowHover = Color3.fromRGB(52, 37, 60),
        border = Color3.fromRGB(67, 47, 76),
        switchOff = Color3.fromRGB(74, 54, 84),
        text = Color3.fromRGB(241, 234, 245),
        muted = Color3.fromRGB(159, 141, 168),
        selected = Color3.fromRGB(98, 49, 122),
        option = Color3.fromRGB(43, 31, 48),
        accent = Color3.fromRGB(213, 112, 250),
        toggle = Color3.fromRGB(184, 86, 220),
        slider = Color3.fromRGB(255, 145, 229),
        section = Color3.fromRGB(232, 191, 255),
        glow = Color3.fromRGB(213, 112, 250),
        pill = Color3.fromRGB(168, 80, 200),
        bg1 = Color3.fromRGB(203, 75, 250),
        bg2 = Color3.fromRGB(250, 75, 197),
    },
    Glacier = {
        panel = Color3.fromRGB(17, 23, 26),
        row = Color3.fromRGB(28, 37, 42),
        rowHover = Color3.fromRGB(40, 53, 60),
        border = Color3.fromRGB(50, 68, 76),
        switchOff = Color3.fromRGB(57, 75, 84),
        text = Color3.fromRGB(235, 241, 245),
        muted = Color3.fromRGB(144, 160, 168),
        selected = Color3.fromRGB(54, 100, 122),
        option = Color3.fromRGB(33, 43, 48),
        accent = Color3.fromRGB(120, 211, 250),
        toggle = Color3.fromRGB(92, 182, 220),
        slider = Color3.fromRGB(153, 184, 255),
        section = Color3.fromRGB(191, 242, 255),
        glow = Color3.fromRGB(120, 211, 250),
        pill = Color3.fromRGB(86, 166, 200),
        bg1 = Color3.fromRGB(75, 197, 250),
        bg2 = Color3.fromRGB(75, 110, 250),
    },
    Mocha = {
        panel = Color3.fromRGB(26, 22, 19),
        row = Color3.fromRGB(42, 36, 31),
        rowHover = Color3.fromRGB(60, 52, 44),
        border = Color3.fromRGB(76, 66, 57),
        switchOff = Color3.fromRGB(84, 73, 63),
        text = Color3.fromRGB(245, 241, 237),
        muted = Color3.fromRGB(168, 158, 150),
        selected = Color3.fromRGB(122, 91, 64),
        option = Color3.fromRGB(48, 42, 36),
        accent = Color3.fromRGB(214, 172, 124),
        toggle = Color3.fromRGB(188, 146, 98),
        slider = Color3.fromRGB(219, 200, 154),
        section = Color3.fromRGB(219, 199, 164),
        glow = Color3.fromRGB(214, 172, 124),
        pill = Color3.fromRGB(171, 134, 91),
        bg1 = Color3.fromRGB(214, 144, 64),
        bg2 = Color3.fromRGB(214, 184, 64),
    },
    Teal = {
        panel = Color3.fromRGB(16, 26, 25),
        row = Color3.fromRGB(26, 42, 42),
        rowHover = Color3.fromRGB(37, 60, 59),
        border = Color3.fromRGB(47, 76, 76),
        switchOff = Color3.fromRGB(54, 84, 83),
        text = Color3.fromRGB(234, 245, 244),
        muted = Color3.fromRGB(141, 168, 167),
        selected = Color3.fromRGB(49, 122, 120),
        option = Color3.fromRGB(31, 48, 48),
        accent = Color3.fromRGB(46, 209, 193),
        toggle = Color3.fromRGB(29, 184, 169),
        slider = Color3.fromRGB(73, 191, 214),
        section = Color3.fromRGB(116, 214, 214),
        glow = Color3.fromRGB(46, 209, 193),
        pill = Color3.fromRGB(28, 167, 153),
        bg1 = Color3.fromRGB(46, 209, 193),
        bg2 = Color3.fromRGB(46, 155, 209),
    },
    Wine = {
        panel = Color3.fromRGB(26, 15, 18),
        row = Color3.fromRGB(42, 25, 29),
        rowHover = Color3.fromRGB(60, 36, 42),
        border = Color3.fromRGB(76, 46, 53),
        switchOff = Color3.fromRGB(84, 52, 60),
        text = Color3.fromRGB(245, 233, 236),
        muted = Color3.fromRGB(168, 140, 147),
        selected = Color3.fromRGB(122, 47, 64),
        option = Color3.fromRGB(48, 30, 34),
        accent = Color3.fromRGB(245, 103, 131),
        toggle = Color3.fromRGB(215, 78, 105),
        slider = Color3.fromRGB(250, 139, 135),
        section = Color3.fromRGB(250, 185, 202),
        glow = Color3.fromRGB(245, 103, 131),
        pill = Color3.fromRGB(196, 72, 97),
        bg1 = Color3.fromRGB(245, 73, 108),
        bg2 = Color3.fromRGB(245, 96, 73),
    },
    Gold = {
        panel = Color3.fromRGB(26, 23, 18),
        row = Color3.fromRGB(42, 38, 30),
        rowHover = Color3.fromRGB(60, 54, 43),
        border = Color3.fromRGB(76, 69, 55),
        switchOff = Color3.fromRGB(84, 77, 62),
        text = Color3.fromRGB(245, 242, 237),
        muted = Color3.fromRGB(168, 162, 149),
        selected = Color3.fromRGB(122, 102, 61),
        option = Color3.fromRGB(48, 44, 36),
        accent = Color3.fromRGB(240, 195, 91),
        toggle = Color3.fromRGB(211, 168, 67),
        slider = Color3.fromRGB(245, 228, 122),
        section = Color3.fromRGB(245, 228, 171),
        glow = Color3.fromRGB(240, 195, 91),
        pill = Color3.fromRGB(192, 153, 63),
        bg1 = Color3.fromRGB(240, 189, 72),
        bg2 = Color3.fromRGB(240, 240, 72),
    },
    Twilight = {
        panel = Color3.fromRGB(17, 16, 26),
        row = Color3.fromRGB(28, 26, 42),
        rowHover = Color3.fromRGB(39, 37, 60),
        border = Color3.fromRGB(50, 47, 76),
        switchOff = Color3.fromRGB(57, 54, 84),
        text = Color3.fromRGB(235, 234, 245),
        muted = Color3.fromRGB(144, 141, 168),
        selected = Color3.fromRGB(56, 49, 122),
        option = Color3.fromRGB(33, 31, 48),
        accent = Color3.fromRGB(119, 119, 247),
        toggle = Color3.fromRGB(91, 91, 218),
        slider = Color3.fromRGB(202, 151, 252),
        section = Color3.fromRGB(189, 196, 252),
        glow = Color3.fromRGB(119, 119, 247),
        pill = Color3.fromRGB(85, 85, 198),
        bg1 = Color3.fromRGB(74, 74, 247),
        bg2 = Color3.fromRGB(161, 74, 247),
    },
    -- Discord-style: neutral dark grey with a blurple accent.
    Blurple = {
        panel = Color3.fromRGB(30, 31, 34),
        row = Color3.fromRGB(40, 42, 46),
        rowHover = Color3.fromRGB(51, 53, 58),
        border = Color3.fromRGB(58, 60, 67),
        switchOff = Color3.fromRGB(76, 79, 87),
        text = Color3.fromRGB(242, 243, 245),
        muted = Color3.fromRGB(148, 155, 164),
        selected = Color3.fromRGB(76, 80, 138),
        option = Color3.fromRGB(36, 37, 41),
        accent = Color3.fromRGB(88, 101, 242),
        bg1 = Color3.fromRGB(62, 64, 71),
        bg2 = Color3.fromRGB(62, 64, 71),
    },
}
uiState.textSoften = 0.25
for _, palette in pairs(uiState.themes) do
    palette.text = palette.text:Lerp(palette.muted, uiState.textSoften)
end
function uiState.buildCustomTheme(accent)
    local h, s, v = accent:ToHSV()
    s = math.clamp(s, 0, 1)
    if v < 0.30 then
        v = 0.30
        accent = Color3.fromHSV(h, s, v)
    end
    local bgS = 0.38 * s
    local function tone(sat, val)
        return Color3.fromHSV(h, math.clamp(sat, 0, 1), val)
    end
    return uiState.fillThemeRoles({
        panel = tone(bgS, 0.10),
        row = tone(bgS, 0.165),
        rowHover = tone(bgS, 0.235),
        border = tone(bgS, 0.30),
        accent = accent,
        switchOff = tone(bgS, 0.33),
        text = tone(0.10 * s, 0.84),         muted = tone(0.40 * s, 0.62),
        selected = tone(0.45 + 0.35 * s, 0.48),
        option = tone(bgS * 0.95, 0.19),
    })
end
table.insert(uiState.themeOrder, "Mauve")
uiState.themes.Mauve = uiState.buildCustomTheme(Color3.fromRGB(193, 134, 186))
table.insert(uiState.themeOrder, "Custom")
uiState.themes.Custom = uiState.buildCustomTheme(
    uiState.customThemeColor or Color3.fromRGB(160, 110, 255)
)
if not uiState.themes[uiState.themeName] then
uiState.themeName = "Graphite"
end
for _, palette in pairs(uiState.themes) do
    uiState.fillThemeRoles(palette)
end
for key, color in pairs(uiState.themes[uiState.themeName]) do
    COLORS[key] = color
end
function uiState.applyTheme(name, force)
    local palette = uiState.themes[name]
    if not palette or (name == uiState.themeName and not force) then
        return
    end
        local map = {}
    for key, newColor in pairs(palette) do
        local oldColor = COLORS[key]
        if table.find(uiState.themeRoles, key) then
            oldColor = nil
        end
        if oldColor and oldColor ~= newColor then
            table.insert(map, { oldColor, newColor })
        end
    end
    for key, newColor in pairs(palette) do
        COLORS[key] = newColor
    end
    uiState.themeName = name
    local function remap(color)
        for i = 1, #map do
            local old = map[i][1]
            if math.abs(color.R - old.R) < 0.004
                and math.abs(color.G - old.G) < 0.004
                and math.abs(color.B - old.B) < 0.004
            then
                return map[i][2]
            end
        end
        return nil
    end
    local function fix(inst, prop)
        local ok, color = pcall(function()
            return inst[prop]
        end)
        if ok and typeof(color) == "Color3" then
            local replacement = remap(color)
            if replacement then
                inst[prop] = replacement
            end
        end
    end
    for _, inst in ipairs(gui:GetDescendants()) do
        if inst:IsA("GuiObject") then
            if not inst:GetAttribute("NoTheme") then
                fix(inst, "BackgroundColor3")
                if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
                    fix(inst, "TextColor3")
                end
                if inst:IsA("TextBox") then
                    fix(inst, "PlaceholderColor3")
                end
                if inst:IsA("ScrollingFrame") then
                    fix(inst, "ScrollBarImageColor3")
                end
                if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
                    fix(inst, "ImageColor3")
                end
            end
        elseif inst:IsA("UIStroke") then
            if not (inst.Parent and inst.Parent:GetAttribute("NoTheme")) then
                fix(inst, "Color")
            end
        end
    end
        for _, fn in ipairs(THEME_REPAINTS) do
        pcall(fn)
    end
end
uiState.uiSounds = {
    hover = {
        ids = {
            "rbxassetid://10066931761",
            "rbxassetid://10066942189",
            "rbxassetid://408524543",
            "rbxasset://sounds/clickfast.wav",
            "rbxasset://sounds/switch.wav",
            "rbxasset://sounds/snap.mp3",
        },
        volume = 0.12, speed = 1,
    },
    click = {
        ids = {
            "rbxassetid://6895079853",
            "rbxassetid://15675059323",
            "rbxassetid://552900451",
            "rbxasset://sounds/switch.wav",
            "rbxasset://sounds/button.wav",
            "rbxasset://sounds/snap.mp3",
        },
        volume = 0.3, speed = 1,
    },
    on = {
        ids = {
            "rbxassetid://15675059323",
            "rbxassetid://6895079853",
            "rbxasset://sounds/electronicpingshort.wav",
            "rbxasset://sounds/switch.wav",
            "rbxasset://sounds/snap.mp3",
        },
        volume = 0.3, speed = 1.2,
    },
    off = {
        ids = {
            "rbxassetid://15675059323",
            "rbxassetid://6895079853",
            "rbxasset://sounds/electronicpingshort.wav",
            "rbxasset://sounds/switch.wav",
            "rbxasset://sounds/snap.mp3",
        },
        volume = 0.28, speed = 0.8,
    },
    -- Popup notification sounds (played only while the UI is minimized/hidden).
    -- Soft, low "thock" style: built-in Roblox clicks, pitched down, quiet,
    -- with highs filtered out (soft = true). IDs are tried in order.
    notify = {
        ids = {
            "rbxasset://sounds/switch.wav",
            "rbxasset://sounds/button.wav",
            "rbxasset://sounds/clickfast.wav",
            "rbxasset://sounds/snap.mp3",
        },
        volume = 0.22, speed = 0.7, soft = true,
    },
    notifyOn = {
        ids = {
            "rbxasset://sounds/switch.wav",
            "rbxasset://sounds/button.wav",
            "rbxasset://sounds/clickfast.wav",
            "rbxasset://sounds/snap.mp3",
        },
        volume = 0.22, speed = 0.8, soft = true,
    },
    notifyOff = {
        ids = {
            "rbxasset://sounds/switch.wav",
            "rbxasset://sounds/button.wav",
            "rbxasset://sounds/clickfast.wav",
            "rbxasset://sounds/snap.mp3",
        },
        volume = 0.2, speed = 0.6, soft = true,
    },
    notifyError = {
        ids = {
            "rbxasset://sounds/button.wav",
            "rbxasset://sounds/switch.wav",
            "rbxasset://sounds/snap.mp3",
        },
        volume = 0.22, speed = 0.5, soft = true,
    },
}
do
    local ContentProvider = game:GetService("ContentProvider")
    local soundObjects = {}     local resolving = {}
    local lastHover = 0
        local function resolveSound(kind)
        if soundObjects[kind] or resolving[kind] then
            return
        end
        resolving[kind] = true
        task.spawn(function()
            local config = uiState.uiSounds[kind]
            for _, id in ipairs(config.ids) do
                local ok, sound = pcall(function()
                    local candidate = Instance.new("Sound")
                    candidate.Name = "UiSound_" .. kind
                    candidate.SoundId = id
                    candidate.Volume = config.volume
                    candidate.PlaybackSpeed = config.speed
                    if config.soft then
                        pcall(function()
                            local eq = Instance.new("EqualizerSoundEffect")
                            eq.LowGain = 2
                            eq.MidGain = -6
                            eq.HighGain = -30
                            eq.Parent = candidate
                        end)
                    end
                    candidate.Parent = gui
                    pcall(function()
                        ContentProvider:PreloadAsync({ candidate })
                    end)
                    if candidate.TimeLength > 0 then
                        return candidate
                    end
                    candidate:Destroy()
                    return nil
                end)
                if ok and sound then
                    soundObjects[kind] = sound
                    break
                end
            end
            resolving[kind] = nil
        end)
    end
    function uiState.playUiSound(kind)
        if not uiState.uiSoundsEnabled then
            return
        end
        if not uiState.uiSounds[kind] then
            return
        end
        if kind == "hover" then
            local now = os.clock()
            if now - lastHover < 0.06 then
                return
            end
            lastHover = now
        end
        local sound = soundObjects[kind]
        if not sound or not sound.Parent then
            soundObjects[kind] = nil
            resolveSound(kind)             return
        end
        pcall(function()
            sound.TimePosition = 0
            sound:Play()
        end)
    end
        for kind in pairs(uiState.uiSounds) do
        resolveSound(kind)
    end
            local function bindButtonSounds(inst)
        if not (inst:IsA("TextButton") or inst:IsA("ImageButton")) then
            return
        end
        if inst:GetAttribute("NoSound") then
            return
        end
        inst.MouseEnter:Connect(function()
            uiState.playUiSound("hover")
        end)
        inst.Activated:Connect(function()
            if not inst:GetAttribute("UiToggle") then
                uiState.playUiSound("click")
            end
        end)
    end
    gui.DescendantAdded:Connect(bindButtonSounds)
    for _, inst in ipairs(gui:GetDescendants()) do
        bindButtonSounds(inst)
    end
end
local TWEEN_FAST = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
uiState.cornerScale = 0.8
local function addCorner(parent, radius, exact)
    if not exact and radius >= 5 then
        radius = math.floor(radius * uiState.cornerScale + 0.5)
    end
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = parent
    return c
end
-- sila gradientu na wierszach/panelach: 0 = plasko (bez gradientu), 1 = stary mocny wyglad
uiState.depthStrength = 0.2
local function addDepth(parent)
    local k = uiState.depthStrength
    if k <= 0 then
        return
    end
    local function shade(loss, blue)
        local v = 255 - loss * k
        return Color3.fromRGB(v, v, v - (blue or 0) * k)
    end
    local gradient = Instance.new("UIGradient")
    gradient.Rotation = 90
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, shade(0)),
        ColorSequenceKeypoint.new(0.45, shade(23, -6)),
        ColorSequenceKeypoint.new(1, shade(79, -14)),
    })
    gradient.Parent = parent
end
local function addStroke(parent, transparency)
    local s = Instance.new("UIStroke")
    s.Color = COLORS.border
    s.Thickness = 1
    s.Transparency = transparency or 0
    s.Parent = parent
    onRepaint(function()
        s.Color = COLORS.border
    end)
    return s
end
local function addHover(button)
    button.MouseEnter:Connect(function()
        if button:GetAttribute("Flat") then
            TweenService:Create(button, TWEEN_FAST, {
                BackgroundColor3 = COLORS.rowHover,
                BackgroundTransparency = 0.55,
            }):Play()
        else
            TweenService:Create(button, TWEEN_FAST, { BackgroundColor3 = COLORS.rowHover }):Play()
        end
    end)
    button.MouseLeave:Connect(function()
        if button:GetAttribute("Flat") then
            TweenService:Create(button, TWEEN_FAST, {
                BackgroundColor3 = COLORS.row,
                BackgroundTransparency = 1,
            }):Play()
        else
            TweenService:Create(button, TWEEN_FAST, { BackgroundColor3 = COLORS.row }):Play()
        end
    end)
end
local function addPressEffect(button)
    local scale = Instance.new("UIScale")
    scale.Parent = button
    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
        then
            TweenService:Create(scale, TWEEN_FAST, { Scale = 0.97 }):Play()
        end
    end)
    button.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
        then
            TweenService:Create(scale, TWEEN_FAST, { Scale = 1 }):Play()
        end
    end)
end
function uiState.attachTooltip()
end
uiState.contentWidth = 400
uiState.sidebarW = 210
uiState.sidebarColW = 56
uiState.panelWidth = uiState.contentWidth + uiState.sidebarW
function uiState.frameWidth()
    return uiState.contentWidth
        + (uiState.sidebarCollapsed and uiState.sidebarColW or uiState.sidebarW)
end
uiState.panelH = (function()
    local camera = workspace.CurrentCamera
    local viewportH = camera and camera.ViewportSize.Y or 1080
    return math.clamp(math.floor(viewportH - 250), 400, 460)
end)()
uiState.statsH = 24
uiState.panelH += uiState.statsH
local frame = Instance.new("Frame")
frame.Name = "Panel"
frame.Size = UDim2.fromOffset(uiState.frameWidth(), uiState.panelH)
if uiState.panelX and uiState.panelY then
    local viewport = workspace.CurrentCamera
        and workspace.CurrentCamera.ViewportSize
        or Vector2.new(1920, 1080)
    frame.Position = UDim2.fromOffset(
        math.clamp(uiState.panelX, 0, math.max(0, viewport.X - uiState.frameWidth())),
        math.clamp(uiState.panelY, 0, math.max(0, viewport.Y - uiState.panelH))
    )
else
    frame.Position = UDim2.new(0, 12, 0.5, -math.floor(uiState.panelH / 2))
end
frame.BackgroundColor3 = COLORS.panel
frame.BorderSizePixel = 0
frame.ZIndex = 2
frame.Parent = gui
addCorner(frame, 12)
do
        local shadowLayers = {}
    for i = 1, 3 do
        local layer = Instance.new("Frame")
        layer.Name = "Shadow" .. i
        layer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        layer.BackgroundTransparency = 0.5 + i * 0.12
        layer.BorderSizePixel = 0
        layer.ZIndex = 1
        layer.Parent = gui
        local layerCorner = Instance.new("UICorner")
        layerCorner.CornerRadius = UDim.new(0, math.floor(12 * uiState.cornerScale + 0.5) + i * 2)
        layerCorner.Parent = layer
        shadowLayers[i] = layer
    end
    local function syncShadow()
        for i, layer in ipairs(shadowLayers) do
            local grow = i * 2
            layer.Visible = frame.Visible
            layer.Size = UDim2.new(
                frame.Size.X.Scale, frame.Size.X.Offset + grow * 2,
                frame.Size.Y.Scale, frame.Size.Y.Offset + grow * 2
            )
            layer.Position = UDim2.new(
                frame.Position.X.Scale, frame.Position.X.Offset - grow,
                frame.Position.Y.Scale, frame.Position.Y.Offset - grow + 3
            )
        end
    end
    frame:GetPropertyChangedSignal("Position"):Connect(syncShadow)
    frame:GetPropertyChangedSignal("Size"):Connect(syncShadow)
    frame:GetPropertyChangedSignal("Visible"):Connect(syncShadow)
    syncShadow()
        local logoRing = Instance.new("Frame")
    logoRing.Name = "LogoRing"
    logoRing.AnchorPoint = Vector2.new(0.5, 0.5)
    logoRing.Position = UDim2.new(0, 22, 0, 18)
    logoRing.Size = UDim2.fromOffset(22, 22)
    logoRing.BackgroundTransparency = 1
    logoRing.BorderSizePixel = 0
    logoRing.ZIndex = 4
    logoRing:SetAttribute("NoTheme", true)
    logoRing.Parent = frame
    local logoImage = Instance.new("ImageLabel")
    logoImage.Name = "LogoImage"
    logoImage.AnchorPoint = Vector2.new(0.5, 0.5)
    logoImage.Position = UDim2.fromScale(0.5, 0.5)
    logoImage.Size = UDim2.fromScale(1, 1)
    logoImage.BackgroundTransparency = 1
    logoImage.BorderSizePixel = 0
    logoImage.Image = "rbxthumb://type=Asset&id=92838785687682&w=150&h=150"
    logoImage.ScaleType = Enum.ScaleType.Fit
    logoImage.ZIndex = 5
    logoImage:SetAttribute("NoTheme", true)
    logoImage.Parent = logoRing
    uiState.logoImage = logoImage
end
local stroke = Instance.new("UIStroke")
stroke.Color = COLORS.border
stroke.Thickness = 1
stroke.Parent = frame
onRepaint(function()
    frame.BackgroundColor3 = COLORS.panel
    stroke.Color = COLORS.border
end)
do
    local GLOW_LAYERS = 4
    local glowLayers = {}
    for i = 1, GLOW_LAYERS do
        local layer = Instance.new("Frame")
        layer.Name = "Shadow" .. (10 + i)
        layer.BackgroundColor3 = COLORS.glow
        layer.BackgroundTransparency = 0.93 + i * 0.015         layer.BorderSizePixel = 0
        layer.Active = false
        layer.ZIndex = 1
        layer:SetAttribute("NoTheme", true)
        layer.Parent = gui
        local layerCorner = Instance.new("UICorner")
        layerCorner.CornerRadius = UDim.new(0, math.floor(12 * uiState.cornerScale + 0.5) + i * 2)
        layerCorner.Parent = layer
        glowLayers[i] = layer
    end
    local function syncGlow()
        for i, layer in ipairs(glowLayers) do
            local grow = i * 2
            layer.Visible = frame.Visible and uiState.uiGlow
            layer.Size = UDim2.new(
                frame.Size.X.Scale, frame.Size.X.Offset + grow * 2,
                frame.Size.Y.Scale, frame.Size.Y.Offset + grow * 2
            )
            layer.Position = UDim2.new(
                frame.Position.X.Scale, frame.Position.X.Offset - grow,
                frame.Position.Y.Scale, frame.Position.Y.Offset - grow
            )
        end
    end
    frame:GetPropertyChangedSignal("Position"):Connect(syncGlow)
    frame:GetPropertyChangedSignal("Size"):Connect(syncGlow)
    frame:GetPropertyChangedSignal("Visible"):Connect(syncGlow)
    syncGlow()
    onRepaint(function()
        for _, layer in ipairs(glowLayers) do
            layer.BackgroundColor3 = COLORS.glow
        end
    end)
    function uiState.setUiGlow(on)
        uiState.uiGlow = on and true or false
        syncGlow()
    end
end
do
        local ANGLE = 135              local HUE_SHIFT = 0.07         local ALPHA_START = 0.72       local ALPHA_END = 0.90                     local VALUE_START = 0.58       local VALUE_END = 0.40         local SAT_MIN = 0.65           local GREY_START = 0.30        local GREY_END = 0.20                      local LUM_CAP_START = 0.29
    local LUM_CAP_END = 0.22
    local CORNER_RADIUS = math.floor(12 * uiState.cornerScale + 0.5)
    local container = Instance.new("Frame")
    container.Name = "AnimatedBackground"     container.Size = UDim2.fromScale(1, 1)
    container.BackgroundColor3 = Color3.new(1, 1, 1)     container.BackgroundTransparency = 0
    container.BorderSizePixel = 0
    container.Active = false
    container.ZIndex = 2
    container.Parent = frame
    container:SetAttribute("NoTheme", true)
        local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, CORNER_RADIUS)
    corner.Parent = container
    local gradient = Instance.new("UIGradient")
    gradient.Rotation = ANGLE
    function uiState.applyGradientPower()
        local power = uiState.gradientPower or 1
        local function scaled(alpha)
            return math.clamp(1 - (1 - alpha) * power, 0, 1)
        end
        gradient.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, scaled(ALPHA_START)),
            NumberSequenceKeypoint.new(1, scaled(ALPHA_END)),
        })
    end
    uiState.applyGradientPower()
    gradient.Parent = container
            local function capLuminance(color, cap)
        local lum = 0.2126 * color.R + 0.7152 * color.G + 0.0722 * color.B
        if lum <= cap then
            return color
        end
        local k = cap / lum
        return Color3.new(color.R * k, color.G * k, color.B * k)
    end
    local function paintGradient()
        local h, s = COLORS.bg1:ToHSV()
        local colorful = s > 0.15         local shift = colorful and HUE_SHIFT or 0
        local sat = colorful and math.clamp(s * 1.15, SAT_MIN, 1) or 0
        local h2, sat2 = (h + shift) % 1, sat
        if COLORS.bg2 ~= COLORS.bg1 then
            local otherH, otherS = COLORS.bg2:ToHSV()
            h2, sat2 = otherH, math.clamp(otherS * 1.15, SAT_MIN, 1)
        end
        local first = capLuminance(
            Color3.fromHSV(h, sat, colorful and VALUE_START or GREY_START),
            LUM_CAP_START
        )
        local second = capLuminance(
            Color3.fromHSV(h2, sat2, colorful and VALUE_END or GREY_END),
            LUM_CAP_END
        )
        gradient.Color = ColorSequence.new(first, second)
    end
    paintGradient()
    onRepaint(paintGradient)
        function uiState.getPanelGradientColor()
        return gradient.Color
    end
    local minimized = false
    local function refresh()
                container.Visible = uiState.animatedBg and not minimized
    end
    function uiState.setAnimatedBg(on)
        uiState.animatedBg = on and true or false
        refresh()
    end
        function uiState.setAnimatedBgMinimized(state)
        minimized = state and true or false
        refresh()
    end
            function uiState.setAnimatedBgHidden(_state) end
    refresh() end
do
    -- UI OPACITY + BACKDROP BLUR (Settings > Theme)
    local Lighting = game:GetService("Lighting")
    local function near(a, b)
        return math.abs(a.R - b.R) < 0.004
            and math.abs(a.G - b.G) < 0.004
            and math.abs(a.B - b.B) < 0.004
    end
    -- only "surfaces" get see-through; toggles, fills, knobs, text stay solid
    local function isSurface(inst)
        if not inst:IsA("GuiObject") then
            return false
        end
        if inst == frame or inst.Name == "AnimatedBackground" then
            return true
        end
        local c = inst.BackgroundColor3
        return near(c, COLORS.panel) or near(c, COLORS.row)
            or near(c, COLORS.rowHover) or near(c, COLORS.option)
    end
    -- OpBase = transparency before scaling, OpApplied = what we wrote.
    -- If something else changed it since (hover tween, fade), take that as the new base.
    local function process(inst, opacity)
        local cur = inst.BackgroundTransparency
        local base = inst:GetAttribute("OpBase")
        local applied = inst:GetAttribute("OpApplied")
        if base == nil or applied == nil or math.abs(cur - applied) > 0.001 then
            base = cur
        end
        local new = base >= 1 and 1 or (1 - (1 - base) * opacity)
        inst:SetAttribute("OpBase", base)
        inst:SetAttribute("OpApplied", new)
        inst.BackgroundTransparency = new
    end
    local function handle(inst, opacity)
        if inst:IsA("GuiObject")
            and (inst:GetAttribute("OpBase") ~= nil or isSurface(inst))
        then
            pcall(process, inst, opacity)
        end
    end
    local function applyAll()
        local opacity = uiState.uiOpacity or 1
        handle(frame, opacity)
        for _, inst in ipairs(frame:GetDescendants()) do
            handle(inst, opacity)
        end
        for _, child in ipairs(gui:GetChildren()) do
            if child.Name:match("^Shadow[123]$") then
                handle(child, opacity)
            end
        end
    end
    local pending = false
    function uiState.applyUiOpacity()
        if pending then
            return
        end
        pending = true
        task.defer(function()
            pending = false
            applyAll()
        end)
    end
    -- elements created later (lists, rows built on demand)
    frame.DescendantAdded:Connect(function(inst)
        if (uiState.uiOpacity or 1) < 1 then
            task.defer(function()
                if inst.Parent then
                    handle(inst, uiState.uiOpacity or 1)
                end
            end)
        end
    end)
    -- backdrop blur: BlurEffect blurs the 3D world behind the whole screen
    -- (Roblox has no per-element backdrop blur); only active while the panel is open
    local blurEffect, blurTween
    local function getBlur()
        if blurEffect and blurEffect.Parent then
            return blurEffect
        end
        blurEffect = Instance.new("BlurEffect")
        blurEffect.Name = "UIBackdropBlur"
        blurEffect.Size = 0
        blurEffect.Enabled = false
        blurEffect:SetAttribute("UIBlur", true)
        blurEffect.Parent = Lighting
        return blurEffect
    end
    function uiState.updateBlur(instant)
        local want = (frame.Visible and not uiState.uiHidden) and (uiState.uiBlur or 0) or 0
        if want <= 0 and not (blurEffect and blurEffect.Parent) then
            return
        end
        local fx = getBlur()
        if blurTween then
            blurTween:Cancel()
            blurTween = nil
        end
        if want > 0 then
            fx.Enabled = true
        end
        if instant then
            fx.Size = want
            fx.Enabled = want > 0
            return
        end
        local tween = TweenService:Create(fx, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { Size = want })
        blurTween = tween
        tween.Completed:Connect(function(state)
            if state == Enum.PlaybackState.Completed and want <= 0 then
                fx.Enabled = false
            end
        end)
        tween:Play()
    end
    frame:GetPropertyChangedSignal("Visible"):Connect(function()
        uiState.updateBlur(false)
    end)
    gui.Destroying:Connect(function()
        if blurEffect then
            blurEffect:Destroy()
            blurEffect = nil
        end
    end)
    applyAll()
    uiState.updateBlur(true)
end
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 36)
titleBar.BackgroundTransparency = 1
titleBar.Active = true
titleBar.ZIndex = 3
titleBar.Parent = frame
uiState.titleText = "SJN7"
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -90, 1, 0)
titleLabel.Position = UDim2.fromOffset(40, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = uiState.titleText
titleLabel.FontFace = FontKit.Bold
titleLabel.TextSize = 14
titleLabel.TextColor3 = COLORS.text
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.ZIndex = 4
titleLabel.Parent = titleBar
local discordLabel = Instance.new("TextLabel")
discordLabel.Name = "DiscordLabel"
discordLabel.AnchorPoint = Vector2.new(0, 0.5)
discordLabel.Position = UDim2.new(0, 40 + math.max(titleLabel.TextBounds.X, 70) + 10, 0.5, 0)
discordLabel.Size = UDim2.fromOffset(150, 16)
discordLabel.BackgroundTransparency = 1
discordLabel.Text = ""
discordLabel.Visible = false
discordLabel.FontFace = FontKit.Medium
discordLabel.TextSize = 11
discordLabel.TextColor3 = COLORS.muted
discordLabel.TextXAlignment = Enum.TextXAlignment.Left
discordLabel.ZIndex = 4
discordLabel.Parent = titleBar
local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -24, 0, 1)
divider.Position = UDim2.fromOffset(12, 36)
divider.BackgroundColor3 = COLORS.border
divider.BorderSizePixel = 0
divider.ZIndex = 3
divider.Parent = frame
onRepaint(function()
    divider.BackgroundColor3 = COLORS.border
    titleLabel.TextColor3 = COLORS.text
    discordLabel.TextColor3 = COLORS.muted
end)
local activeTab = "Main"
uiState.content = Instance.new("Frame")
uiState.content.Name = "Content"
uiState.content.AnchorPoint = Vector2.new(1, 0)
uiState.content.Position = UDim2.new(1, 0, 0, 37)
uiState.content.Size = UDim2.new(0, uiState.contentWidth, 1, -37 - uiState.statsH)
uiState.content.BackgroundTransparency = 1
uiState.content.ZIndex = 3
uiState.content.Parent = frame
local tabsRow = Instance.new("Frame")
tabsRow.Name = "Sidebar"
tabsRow.Position = UDim2.fromOffset(0, 37)
tabsRow.Size = UDim2.new(0, uiState.sidebarCollapsed and uiState.sidebarColW or uiState.sidebarW, 1, -37 - uiState.statsH)
tabsRow.BackgroundTransparency = 1
tabsRow.ClipsDescendants = true
tabsRow.ZIndex = 3
tabsRow.Parent = frame
uiState.tabActiveText = Color3.fromRGB(255, 255, 255)
-- Bottom status bar: ping and FPS.
;(function()
    local bar = Instance.new("Frame")
    bar.Name = "StatsBar"
    bar.AnchorPoint = Vector2.new(0, 1)
    bar.Position = UDim2.new(0, 0, 1, 0)
    bar.Size = UDim2.new(1, 0, 0, uiState.statsH)
    bar.BackgroundTransparency = 1
    bar.ZIndex = 3
    bar.Parent = frame
    uiState.statsBar = bar
    local function makeLabel(x, width, alignment)
        local label = Instance.new("TextLabel")
        label.Position = x
        label.Size = width
        label.BackgroundTransparency = 1
        label.FontFace = FontKit.Medium
        label.TextSize = 12
        label.TextColor3 = COLORS.muted
        label.TextXAlignment = alignment
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.RichText = true
        label.ZIndex = 4
        label.Parent = bar
        return label
    end
    local left = Enum.TextXAlignment.Left
    local pingLabel = makeLabel(UDim2.fromOffset(12, 1), UDim2.new(0, 84, 1, -1), left)
    local fpsLabel = makeLabel(UDim2.fromOffset(100, 1), UDim2.new(0, 64, 1, -1), left)
    pingLabel.Text = "Ping: -"
    fpsLabel.Text = "FPS: -"
    -- Each stat has its own color; ping and FPS turn yellow / red when bad.
    local GOOD_PING, GOOD_FPS = "#5CDB7A", "#4FC8FF"
    local WARN, BAD = "#FFC54D", "#FF6464"
    local function colored(title, value, color)
        return title .. ': <font color="' .. color .. '"><b>' .. value .. '</b></font>'
    end
    onRepaint(function()
        pingLabel.TextColor3 = COLORS.muted
        fpsLabel.TextColor3 = COLORS.muted
    end)
    local stats = game:GetService("Stats")
    local function readPing()
        local ok, value = pcall(function()
            return stats.Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        if not ok then
            ok, value = pcall(function()
                return player:GetNetworkPing() * 1000
            end)
        end
        return ok and value or nil
    end
    local frames, elapsed = 0, 0
    local connection = RunService.RenderStepped:Connect(function(dt)
        frames += 1
        elapsed += dt
        if elapsed < 3 then
            return
        end
        local fps = math.floor(frames / elapsed + 0.5)
        fpsLabel.Text = colored("FPS", fps,
            fps >= 50 and GOOD_FPS or fps >= 30 and WARN or BAD)
        local ping = readPing()
        if ping then
            ping = math.floor(ping + 0.5)
            pingLabel.Text = colored("Ping", ping .. " ms",
                ping <= 90 and GOOD_PING or ping <= 180 and WARN or BAD)
        else
            pingLabel.Text = "Ping: -"
        end
        frames, elapsed = 0, 0
    end)
    function uiState.statsUnload()
        connection:Disconnect()
    end
end)()
do
            local PILL_ANGLE = 135            local PILL_HUE_SHIFT = 0.02       local PILL_VALUE_START = 0.40     local PILL_VALUE_END = 0.34       local PILL_SAT_MIN = 0.40         local PILL_SAT_MAX = 0.75         local PILL_GREY_START = 0.26      local PILL_GREY_END = 0.22        local PILL_LUM_START = 0.16       local PILL_LUM_END = 0.13         local PILL_ALPHA_START = 0.15     local PILL_ALPHA_END = 0.22       local PILL_SLIDE = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local TAB_STEP = 38 + 4           local TAB_TOP = 8
    local pill = Instance.new("Frame")
    pill.Name = "TabPill"
    pill.Position = UDim2.new(0, 6, 0, TAB_TOP)
pill.Size = UDim2.new(1, -12, 0, 38)     pill.BackgroundColor3 = Color3.new(1, 1, 1)     pill.BorderSizePixel = 0
    pill.Active = false
    pill.ZIndex = 3
    pill:SetAttribute("NoTheme", true)
    pill.Parent = tabsRow
    addCorner(pill, 8)
    local gradient = Instance.new("UIGradient")
    gradient.Rotation = PILL_ANGLE
    gradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, PILL_ALPHA_START),
        NumberSequenceKeypoint.new(1, PILL_ALPHA_END),
    })
    gradient.Parent = pill
        local function capLuminance(color, cap)
        local lum = 0.2126 * color.R + 0.7152 * color.G + 0.0722 * color.B
        if lum <= cap then
            return color
        end
        local k = cap / lum
        return Color3.new(color.R * k, color.G * k, color.B * k)
    end
    local function paintPill()
        local h, s = COLORS.pill:ToHSV()
        local colorful = s > 0.15         local sat = colorful and math.clamp(s, PILL_SAT_MIN, PILL_SAT_MAX) or 0
        local shift = colorful and PILL_HUE_SHIFT or 0
        local first = capLuminance(
            Color3.fromHSV(h, sat, colorful and PILL_VALUE_START or PILL_GREY_START),
            PILL_LUM_START
        )
        local second = capLuminance(
            Color3.fromHSV((h + shift) % 1, sat, colorful and PILL_VALUE_END or PILL_GREY_END),
            PILL_LUM_END
        )
        gradient.Color = ColorSequence.new(first, second)
    end
    paintPill()
    onRepaint(paintPill)
        function uiState.movePill(index, instant)
        local target = UDim2.new(0, 6, 0, TAB_TOP + index * TAB_STEP)
        if instant then
            pill.Position = target
        else
            TweenService:Create(pill, PILL_SLIDE, { Position = target }):Play()
        end
    end
end
uiState.sidebarFade = {}
uiState.sidebarTabs = Instance.new("Frame")
uiState.sidebarTabs.Name = "TabList"
uiState.sidebarTabs.Position = UDim2.fromOffset(6, 8)
uiState.sidebarTabs.Size = UDim2.new(1, -12, 0, 380)
uiState.sidebarTabs.BackgroundTransparency = 1
uiState.sidebarTabs.ZIndex = 3
uiState.sidebarTabs.Parent = tabsRow
do
    local tabLayout = Instance.new("UIListLayout")
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Padding = UDim.new(0, 4)
    tabLayout.Parent = uiState.sidebarTabs
end
function uiState.makeTab(name, text, index, isActive)
    local tab = Instance.new("TextButton")
    tab.Name = name
    tab.LayoutOrder = index
    tab.Size = UDim2.new(1, 0, 0, 38)
    tab.BackgroundColor3 = COLORS.accent
    tab.BackgroundTransparency = 1     tab.BorderSizePixel = 0
    tab.AutoButtonColor = false
    tab.FontFace = FontKit.SemiBold
    tab.TextSize = 13
    tab.Text = text
    tab.TextColor3 = isActive and uiState.tabActiveText or COLORS.muted
    tab.ZIndex = 3
    tab.Parent = uiState.sidebarTabs
    addCorner(tab, 6)
    addPressEffect(tab)
        tab.MouseEnter:Connect(function()
        if activeTab ~= text then
            TweenService:Create(tab, TWEEN_FAST, {
                TextColor3 = COLORS.text,
                BackgroundTransparency = 0.94,
            }):Play()
        end
    end)
    tab.MouseLeave:Connect(function()
        if activeTab ~= text then
            TweenService:Create(tab, TWEEN_FAST, {
                TextColor3 = COLORS.muted,
                BackgroundTransparency = 1,
            }):Play()
        end
    end)
    return tab
end
uiState.homeTab = uiState.makeTab("MainTab", "Main", 0, true)
local mainTab = uiState.makeTab("CombatTab", "Combat", 1, false)
uiState.visualsTab = uiState.makeTab("VisualsTab", "Visuals", 2, false)
local gameTab = uiState.makeTab("GameTab", "Game", 3, false)
local splitTab = uiState.makeTab("SplitTab", "Split", 4, false)
uiState.blacklistTab = uiState.makeTab("BlacklistTab", "Blacklist", 5, false)
uiState.recTab = uiState.makeTab("RecorderTab", "Recorder", 6, false)
local settingsTab = uiState.makeTab("SettingsTab", "Settings", 7, false)
do
    local TextService = game:GetService("TextService")
    local ICON = 20      local GAP = 12               local ICON_X = math.floor((uiState.sidebarColW - 12 - ICON) / 2 + 0.5)
        local function shape(parent, parts, x, y, w, h, round, ring, rotation)
        local f = Instance.new("Frame")
        f.Position = UDim2.fromOffset(x, y)
        f.Size = UDim2.fromOffset(w, h)
        f.BorderSizePixel = 0
        f.ZIndex = 4
        f.Active = false
        f.BackgroundTransparency = ring and 1 or 0
        f.Rotation = rotation or 0
        f.Parent = parent
        if round then
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(1, 0)
            corner.Parent = f
        end
        if ring then
            local stroke = Instance.new("UIStroke")
            stroke.Thickness = 2
            stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            stroke.Parent = f
            table.insert(parts, { stroke, "Color" })
        else
            table.insert(parts, { f, "BackgroundColor3" })
        end
        return f
    end
local SEAL_BASE64 = table.concat({
        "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"
})
local function decodeBase64(data)
    local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local out, buffer, bits = {}, 0, 0
    for i = 1, #data do
        local c = data:sub(i, i)
        if c ~= "=" then
            local value = alphabet:find(c, 1, true)
            if value then
                buffer = buffer * 64 + (value - 1)
                bits += 6
                while bits >= 8 do
                    bits -= 8
                    out[#out + 1] = string.char(math.floor(buffer / (2 ^ bits)) % 256)
                    buffer = buffer % (2 ^ bits)
                end
            end
        end
    end
    return table.concat(out)
end
local ICON_PNGS = {
    Home = table.concat({
        "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096\008\006\000\000\000\226\152\119\056\000\000\006\165\073\068\065",
        "\084\120\218\237\157\093\168\021\085\020\199\127\051\231\220\155\248\145\010\134\040\145\149\244\241\016\164\021\037\081\009\061\020\006\061\021\004\069\080\212",
        "\155\024\212\131\061\212\075\216\075\016\246\160\079\033\249\100\148\230\075\041\130\069\031\098\018\033\246\082\096\118\053\011\044\042\075\178\212\244\158\059",
        "\171\135\189\054\119\059\158\057\095\051\231\156\153\115\214\130\205\185\115\206\220\249\248\255\247\094\095\123\237\153\072\068\048\025\158\196\006\129\017\096",
        "\004\152\024\001\070\128\137\017\096\004\084\080\034\109\149\149\122\133\059\078\004\204\164\058\082\098\004\244\095\106\001\240\243\021\252\179\077\126\051\021",
        "\212\167\014\051\003\172\004\222\003\190\007\142\001\123\128\059\244\183\074\117\170\168\066\169\136\058\208\000\214\002\239\003\075\083\191\159\003\158\005\118",
        "\005\068\137\141\128\098\012\109\077\193\127\006\216\175\224\055\020\096\209\191\231\001\059\129\141\186\029\085\225\254\226\010\092\159\104\111\222\004\108\007",
        "\038\213\216\214\003\047\168\174\251\037\192\027\192\182\192\040\215\076\005\229\051\182\115\020\208\167\116\059\110\225\122\074\096\007\246\235\255\156\014\212",
        "\087\187\145\214\074\100\156\008\240\128\045\007\118\003\107\116\187\083\003\235\247\061\006\060\006\124\219\134\132\184\003\023\182\047\030\086\025\009\240\064",
        "\221\005\124\000\172\232\018\252\052\009\103\116\036\236\203\048\206\145\110\215\128\171\051\142\117\030\184\024\236\059\146\054\032\010\192\127\028\248\092\193",
        "\239\213\181\244\096\047\006\246\002\235\003\227\028\165\108\204\195\058\074\126\000\166\128\227\218\166\244\187\163\192\211\186\111\060\138\035\032\140\100\055",
        "\170\033\245\219\121\111\056\009\206\241\022\240\082\160\082\018\096\066\085\213\138\054\199\249\015\184\014\248\163\200\145\080\134\017\080\011\064\218\166\224",
        "\039\005\246\182\048\109\241\034\240\161\070\208\051\250\253\124\096\145\158\051\009\092\091\009\060\171\068\157\129\037\029\026\236\202\016\224\213\196\018\213",
        "\209\207\053\081\019\069\199\018\143\002\007\052\154\078\130\107\136\131\243\166\091\232\014\143\076\028\224\245\253\109\192\151\192\067\129\225\140\250\124\206",
        "\213\122\206\251\128\223\059\140\021\250\146\121\029\006\001\161\177\093\167\189\241\230\030\061\157\060\163\110\041\240\049\176\001\184\048\046\129\152\239\069",
        "\137\122\037\091\002\253\060\232\136\053\073\025\255\184\069\000\230\123\254\173\184\004\096\039\113\067\233\070\064\045\048\106\155\129\173\193\246\048\210\005",
        "\113\112\254\161\169\226\250\000\207\211\080\143\227\093\053\132\237\210\010\131\028\145\140\050\001\030\252\027\053\178\093\061\064\125\095\122\137\007\004\254",
        "\090\224\144\129\063\056\002\178\114\248\051\006\126\255\009\104\149\195\175\085\028\175\168\031\042\162\104\079\039\043\135\063\010\053\072\151\002\111\174\116",
        "\035\192\007\056\203\129\207\020\252\134\094\112\084\113\224\061\224\215\022\029\179\196\005\130\239\115\248\135\232\126\002\165\010\106\039\193\077\014\173\003",
        "\166\139\074\153\196\005\092\092\145\057\252\050\147\016\225\146\134\089\115\011\003\039\192\007\081\013\092\014\127\023\174\050\097\020\140\109\022\009\062\093",
        "\189\085\163\121\191\221\243\253\246\154\011\170\005\198\245\109\092\026\057\097\004\106\053\059\180\007\190\147\125\004\060\009\252\075\103\019\255\133\016\224",
        "\079\180\004\216\193\108\026\185\054\006\224\135\226\109\220\055\170\126\079\244\066\066\183\004\132\057\252\221\012\054\141\092\102\018\126\003\158\000\190\232",
        "\150\132\078\109\192\176\115\248\101\149\112\110\097\191\070\253\093\105\131\184\067\240\189\177\093\175\094\192\098\075\043\092\102\015\019\141\246\183\107\244",
        "\239\075\095\226\188\042\040\044\070\218\140\155\212\078\250\152\198\024\021\227\188\003\120\030\087\073\209\178\160\171\021\001\254\031\203\150\195\175\138\093",
        "\248\010\087\149\247\075\043\018\178\008\240\083\110\150\195\207\071\194\079\234\033\029\038\099\026\179\025\001\062\155\121\003\112\016\088\102\224\231\034\225",
        "\028\240\032\240\117\179\145\016\103\024\093\193\021\072\045\195\101\000\013\252\222\060\164\105\205\014\108\033\163\154\046\061\002\252\078\243\113\181\145\215",
        "\004\223\155\244\102\152\209\094\127\019\112\050\173\138\226\022\238\105\205\240\043\076\226\044\045\018\055\097\204\175\058\060\172\061\127\058\248\045\171\141",
        "\115\015\111\133\137\207\152\030\005\126\108\166\134\090\025\225\085\106\132\231\090\007\206\045\143\224\106\095\175\048\194\237\220\208\053\192\155\184\137\150",
        "\024\151\245\107\102\180\023\142\169\157\248\155\230\021\114\115\021\175\239\128\087\053\123\208\177\027\154\038\001\224\122\101\239\175\038\006\123\017\112\068",
        "\063\133\241\072\071\251\123\188\007\183\128\195\099\229\049\089\168\120\029\111\130\229\021\174\082\150\036\129\058\058\217\198\223\029\087\059\240\039\110\009",
        "\084\090\206\100\164\115\186\034\128\038\121\159\102\107\171\038\198\088\183\079\048\187\126\032\073\097\227\241\154\105\023\044\116\034\073\027\047\192\188\160",
        "\203\113\232\024\019\203\104\150\032\092\174\082\068\217\173\068\070\064\062\201\091\117\080\250\185\139\122\201\193\247\192\157\195\037\005\187\189\183\005\077",
        "\142\101\004\116\168\114\098\245\163\095\209\136\252\066\023\234\040\194\077\017\222\009\188\166\159\165\036\161\094\210\158\031\225\202\060\238\007\126\205\113",
        "\172\189\184\106\189\079\129\187\025\206\090\180\202\121\065\062\210\124\089\193\191\138\236\245\187\237\218\164\170\175\013\101\141\210\227\018\130\095\083\208",
        "\014\040\096\151\104\157\117\108\213\166\245\024\071\128\159\041\112\117\227\040\143\000\112\079\038\153\046\040\200\243\079\212\058\095\198\027\045\043\001\209",
        "\184\220\171\069\194\070\128\017\096\098\004\024\001\038\070\128\017\096\098\004\024\001\038\070\128\017\096\098\004\024\001\038\070\128\017\096\082\017\002\198",
        "\181\058\174\020\015\239\142\112\037\218\167\198\144\136\211\122\223\185\200\136\115\246\000\255\248\174\079\152\125\156\075\105\122\087\159\142\233\087\193\031",
        "\196\173\151\168\013\139\000\002\192\183\226\086\133\023\069\194\004\197\061\125\197\087\047\079\022\072\098\132\091\184\050\116\021\228\151\230\159\000\094\008",
        "\064\011\095\049\213\077\243\061\108\001\238\197\108\121\203\223\125\239\188\005\247\242\133\112\017\069\183\173\193\236\227\238\095\199\061\154\045\255\123\101",
        "\068\164\136\086\211\207\245\034\114\081\242\201\140\126\030\017\145\121\005\093\223\190\212\177\243\200\166\212\061\231\106\069\017\016\094\208\042\017\121\071",
        "\068\078\138\200\180\136\036\218\122\033\225\144\136\220\043\034\115\068\036\234\226\090\034\017\153\020\145\219\069\100\079\143\224\251\235\110\136\200\041\017",
        "\217\041\034\015\232\241\227\162\112\043\250\241\245\225\144\156\131\123\204\099\158\202\230\121\058\244\167\212\198\116\107\071\086\234\049\206\230\080\183\130",
        "\171\208\251\167\201\061\230\055\080\125\120\127\064\250\085\179\163\034\181\192\070\081\102\002\066\239\163\168\002\171\036\071\103\040\202\133\029\171\055\233",
        "\089\042\194\196\008\048\002\076\140\000\035\192\196\008\024\105\249\031\164\032\155\062\209\230\235\217\000\000\000\000\073\069\078\068\174\066\096\130"
    }),
    Blacklist = table.concat({
        "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096\008\006\000\000\000\226\152\119\056\000\000\012\073\073\068\065",
        "\084\120\218\237\157\107\172\029\085\021\199\127\103\206\045\182\165\180\165\149\000\002\090\229\017\161\010\034\020\141\010\150\103\021\171\060\108\085\018\141",
        "\169\143\072\080\019\037\129\196\072\120\004\065\163\006\053\017\053\081\009\062\248\160\128\160\072\020\041\052\144\034\182\084\141\165\183\104\107\027\075\213",
        "\002\034\146\075\091\177\061\231\110\063\236\181\114\023\195\153\115\102\239\153\185\103\166\220\157\076\218\156\059\103\206\236\255\122\175\189\246\218\045\231",
        "\028\083\099\120\035\153\130\096\138\000\047\233\049\210\208\247\110\101\124\238\166\008\080\046\200\246\002\024\151\203\013\144\106\043\217\122\127\045\137\211",
        "\170\153\017\086\240\028\208\237\115\223\052\096\086\234\179\221\192\255\250\124\167\045\132\084\034\078\073\128\225\244\182\001\070\193\217\015\088\000\028\007",
        "\028\011\028\003\028\014\028\010\204\000\014\052\106\167\005\140\009\017\158\004\254\014\252\021\024\005\030\003\182\002\255\237\243\155\047\073\009\072\004\008",
        "\203\233\175\004\206\000\206\006\078\017\002\020\101\018\007\060\014\252\030\088\041\215\230\148\100\184\097\017\098\024\004\072\140\110\006\056\008\056\031\088",
        "\006\188\165\135\106\233\026\253\109\237\065\043\195\000\187\212\253\237\212\125\123\128\071\128\219\128\219\129\237\230\222\100\128\234\107\052\001\210\019\124",
        "\003\112\049\112\161\016\033\013\120\146\002\188\136\004\216\203\074\212\024\112\023\240\029\096\245\048\036\098\178\008\208\054\192\191\009\184\012\184\192\072",
        "\067\055\165\150\170\028\206\120\070\150\024\247\002\095\022\021\133\177\017\174\201\004\176\234\230\008\224\042\096\133\249\188\099\188\147\097\012\037\134\037",
        "\252\237\242\158\163\102\014\227\077\036\192\136\000\012\240\041\224\026\096\158\153\116\187\102\046\121\215\168\201\221\192\087\128\235\128\189\169\185\052\130",
        "\000\250\194\071\001\223\004\150\024\142\175\123\244\221\053\204\177\022\248\036\176\174\042\149\084\118\046\072\057\168\003\044\007\214\008\248\157\030\058\183",
        "\174\067\141\112\071\092\225\213\192\037\041\231\160\150\004\072\140\122\185\014\248\169\168\156\174\000\223\162\057\163\037\239\220\005\094\006\220\008\124\087",
        "\130\195\241\050\113\043\075\005\169\161\154\014\220\012\188\095\094\062\105\024\240\089\134\090\153\104\021\240\062\224\233\148\103\055\084\002\040\248\051\129",
        "\187\129\197\098\184\166\085\012\074\022\231\086\053\116\078\163\192\089\192\019\101\016\161\040\001\084\237\204\168\016\124\151\050\126\073\031\021\096\051\159",
        "\173\010\036\080\157\136\141\192\153\066\132\066\110\106\017\002\104\148\058\013\248\181\128\095\150\151\099\035\209\044\119\245\057\227\026\038\192\156\062\094",
        "\141\043\049\222\208\057\142\202\156\159\046\066\132\088\002\104\142\165\035\198\118\121\073\156\111\245\173\077\023\172\023\087\112\061\176\005\159\241\124\086",
        "\242\058\234\246\206\151\107\001\112\060\112\146\164\059\230\103\248\250\101\016\097\053\062\113\184\055\214\069\141\037\128\250\249\215\003\159\043\001\252\052",
        "\240\187\069\170\126\006\220\015\236\136\124\238\124\224\237\146\111\058\151\137\020\118\025\014\130\206\249\199\192\135\162\131\053\231\092\232\213\150\127\047",
        "\116\126\236\113\206\141\187\248\209\049\255\127\210\057\119\149\115\238\213\169\223\108\057\231\070\228\106\059\231\018\249\204\094\137\252\077\239\075\082\207",
        "\056\212\057\119\169\115\110\171\043\111\236\145\127\063\035\191\049\018\138\103\168\004\168\209\125\021\240\071\096\118\129\120\194\166\036\118\002\055\136\191",
        "\253\084\074\247\023\137\062\091\061\018\126\179\129\143\074\066\240\096\138\101\092\237\202\221\091\037\114\014\242\140\066\009\160\015\191\015\191\112\210\141",
        "\204\233\140\155\137\255\028\184\028\216\100\212\091\021\043\085\233\116\248\209\018\169\207\041\072\004\197\224\207\098\115\058\033\076\147\068\128\127\137\128",
        "\223\137\004\191\107\128\184\020\191\024\179\201\068\203\157\138\178\143\118\161\102\182\228\168\230\150\016\063\168\051\242\090\224\090\051\191\082\037\064\031",
        "\120\008\126\141\117\086\036\215\040\183\236\000\062\000\060\200\228\045\128\244\010\024\203\074\043\216\247\063\073\188\181\092\171\107\073\128\248\106\142\103",
        "\182\081\033\049\224\111\020\207\228\065\241\034\186\067\002\191\083\098\078\167\101\164\225\107\033\054\043\143\004\168\234\057\017\191\150\074\132\011\103\245",
        "\228\233\018\065\086\150\099\207\009\126\021\153\089\157\231\187\129\095\230\049\200\033\028\112\149\209\249\033\224\171\152\063\041\047\182\175\130\111\199\053",
        "\198\099\044\036\001\058\129\133\192\163\038\199\146\151\000\054\143\179\024\120\168\097\224\187\002\170\246\029\192\061\131\164\032\201\169\219\062\109\236\064",
        "\140\234\185\076\192\159\214\064\240\099\098\016\007\124\118\064\230\118\160\004\232\143\207\195\087\153\029\024\200\017\010\254\221\192\210\134\113\126\017\239",
        "\200\153\249\191\014\248\075\191\100\093\050\192\248\182\240\229\035\007\154\068\086\008\247\236\194\047\200\183\152\156\058\155\050\192\087\063\126\135\036\218",
        "\182\005\186\201\045\147\215\250\224\032\156\147\001\092\224\128\139\034\196\080\039\113\003\240\055\038\022\180\155\000\190\198\041\075\240\053\066\215\070\168",
        "\034\197\117\057\019\075\155\173\016\021\164\147\057\076\212\207\244\000\245\163\015\124\006\095\080\251\044\213\151\135\151\009\254\019\248\197\150\141\038\058",
        "\223\032\169\139\144\069\121\197\107\017\019\085\021\221\188\018\160\159\159\035\224\119\002\117\127\075\066\253\103\242\186\099\053\005\031\124\218\249\250\008",
        "\041\080\176\151\246\115\221\147\001\092\124\078\132\001\106\227\075\193\191\055\009\186\191\074\240\059\134\153\110\021\181\020\162\074\021\240\179\140\074\207",
        "\069\000\053\034\211\240\117\156\033\001\155\190\240\061\248\026\253\042\203\250\170\006\223\050\212\110\252\202\031\001\243\081\204\078\192\023\031\247\116\225",
        "\147\062\148\091\128\175\215\015\137\124\245\190\091\041\167\178\121\152\224\167\117\249\109\145\249\179\089\018\200\246\252\110\210\135\114\011\141\225\104\005",
        "\168\159\157\226\061\012\218\102\212\004\240\173\055\184\070\092\210\016\169\030\055\082\064\094\009\192\016\096\096\036\215\227\199\254\132\095\213\170\194\248",
        "\078\054\248\150\177\246\002\191\013\084\067\105\044\131\226\128\163\035\035\192\181\017\137\190\186\130\159\086\173\107\002\223\089\191\119\084\022\225\146\062",
        "\156\124\088\160\254\199\072\000\251\016\248\150\185\214\071\216\001\240\027\011\233\101\136\147\012\195\001\126\245\043\132\000\250\172\173\129\170\171\238\224",
        "\219\185\060\110\162\124\023\064\128\249\192\001\033\042\104\004\216\063\080\253\232\179\254\085\034\001\234\000\190\157\203\127\240\021\121\161\099\134\204\033",
        "\055\001\102\051\081\196\020\162\130\158\147\151\044\131\000\117\001\223\142\177\200\249\205\202\194\179\095\036\028\003\224\094\250\239\086\111\050\248\200\119",
        "\099\231\231\066\189\160\152\209\218\135\193\175\044\162\204\002\050\006\204\054\197\106\068\235\014\126\145\249\005\037\227\118\138\190\011\213\117\177\182\163",
        "\041\156\127\064\228\252\118\103\225\153\069\128\061\066\132\016\234\234\131\095\030\241\130\117\007\095\231\050\151\137\122\088\002\009\176\051\143\004\088\119",
        "\242\169\064\009\232\154\036\094\104\252\080\119\206\215\185\028\193\068\237\106\200\226\084\166\251\218\047\025\247\143\072\119\242\248\125\208\224\182\082\057",
        "\157\188\185\032\197\110\135\097\238\092\042\008\252\082\100\204\075\046\202\249\146\077\244\118\078\137\116\061\183\102\225\221\143\000\027\035\083\017\111\020",
        "\093\217\079\076\155\004\190\086\108\039\248\061\000\049\238\251\104\136\027\170\156\187\129\137\084\108\222\188\071\087\192\095\076\239\094\061\077\228\124\197",
        "\232\068\194\023\230\147\084\018\207\229\033\128\021\155\080\059\160\247\045\203\136\166\155\168\118\084\138\047\224\197\029\190\242\228\199\158\023\102\014\034",
        "\064\091\190\248\072\160\209\081\142\095\042\238\168\085\067\077\005\095\215\199\047\010\084\063\206\104\146\127\146\081\160\144\012\160\250\202\072\125\057\007",
        "\191\115\080\137\217\212\244\130\170\223\165\192\107\008\219\253\162\096\223\159\098\206\020\153\122\239\222\211\029\134\071\154\157\128\121\119\066\118\229\222",
        "\237\206\185\153\102\087\229\076\231\220\042\185\103\111\228\078\202\029\206\185\227\098\119\036\070\092\186\027\115\093\143\029\157\121\112\112\206\185\083\083",
        "\187\075\095\112\245\219\242\159\224\055\069\175\011\084\067\202\237\135\003\159\016\174\057\160\129\137\053\173\001\122\015\126\219\081\200\134\068\197\111\027",
        "\019\075\180\193\197\185\250\183\159\068\004\100\026\112\124\030\095\033\124\071\195\192\087\021\188\031\190\143\092\232\062\001\005\251\014\124\250\122\036\011",
        "\191\126\229\233\202\201\135\226\251\108\238\079\220\134\133\093\242\221\208\146\239\097\166\148\245\119\174\001\174\036\124\059\174\122\128\039\227\247\083\103",
        "\110\210\024\084\029\173\149\194\191\072\229\123\066\094\164\105\224\235\182\211\211\128\043\002\013\175\197\232\097\001\191\239\110\201\188\015\254\070\100\004",
        "\216\034\188\205\215\048\193\087\176\014\002\110\225\197\205\195\067\230\253\245\060\152\229\217\037\169\170\104\149\232\241\216\221\241\077\000\031\241\249\087",
        "\002\111\139\152\171\198\061\155\129\215\227\151\104\251\218\207\036\039\053\001\174\174\024\128\097\131\175\237\017\126\036\224\199\116\002\080\027\249\005\252",
        "\154\202\192\052\078\222\157\242\106\068\238\004\206\171\064\010\234\096\112\167\003\063\192\247\132\139\217\202\170\115\248\067\064\070\056\168\085\129\147\100",
        "\212\122\121\185\178\218\129\169\129\030\134\171\169\006\247\016\113\183\079\035\126\031\177\018\096\049\240\000\057\187\166\036\129\032\109\194\239\022\041\165",
        "\099\160\017\217\237\248\061\089\147\025\100\105\111\208\211\197\099\041\002\190\170\171\155\067\192\015\145\000\229\024\229\250\181\146\158\045\162\138\156\001",
        "\225\076\124\251\175\050\122\004\013\122\127\125\246\012\124\155\156\043\141\247\083\164\245\206\014\252\138\217\088\072\230\032\009\004\076\169\189\130\137\126",
        "\109\069\154\041\105\131\212\155\128\143\027\206\209\046\187\069\027\237\041\232\026\137\234\179\223\043\153\222\171\077\150\178\029\201\068\074\128\143\225\055",
        "\036\134\109\203\042\208\178\236\226\084\219\174\050\198\163\206\185\021\206\185\217\061\126\179\095\187\178\094\109\203\210\201\175\233\206\185\101\206\185\135",
        "\051\218\165\021\105\089\246\197\201\106\089\150\246\028\190\015\124\132\114\154\246\089\046\220\142\111\035\127\039\240\059\226\203\001\219\146\072\059\015\191",
        "\072\116\076\074\061\020\169\012\084\123\241\027\124\095\008\043\189\249\069\180\064\219\202\068\126\244\222\130\006\044\173\079\093\074\029\108\017\155\179\022",
        "\223\048\100\027\240\111\124\157\077\199\220\063\007\191\028\122\152\004\065\139\240\155\012\143\237\145\036\043\090\146\169\246\226\049\224\084\252\118\220\168",
        "\029\161\069\026\183\170\065\155\135\111\190\180\144\242\090\193\140\027\137\104\245\152\252\024\047\236\027\218\198\215\224\207\202\144\068\093\084\047\163\022",
        "\214\198\044\167\226\171\071\162\189\194\050\090\023\143\139\031\125\031\254\200\169\178\251\241\140\167\056\055\041\249\254\024\181\099\099\150\066\046\121\025",
        "\205\187\245\005\014\145\028\202\066\170\109\222\237\050\188\175\172\211\149\170\004\191\112\204\082\182\072\158\193\068\047\184\189\084\211\162\160\101\108\144",
        "\189\170\220\151\172\199\152\140\138\189\043\045\096\044\075\060\149\008\079\073\068\251\067\035\001\181\057\054\048\082\253\105\085\196\175\036\205\176\217\164",
        "\048\168\011\001\148\008\090\007\243\097\124\079\080\253\172\211\064\240\059\198\211\251\018\240\046\074\060\184\161\076\027\144\229\162\118\241\165\124\223\194",
        "\023\236\214\245\244\164\094\092\175\204\185\013\223\174\237\046\094\124\002\032\117\147\000\107\036\181\099\212\067\192\155\241\011\219\093\195\061\227\053\086",
        "\055\106\083\110\194\175\233\222\069\117\237\148\043\063\200\205\138\235\201\248\133\138\037\169\160\107\216\231\204\116\205\187\034\145\247\021\226\086\083\182",
        "\202\153\108\002\164\085\018\248\026\203\203\069\050\170\008\148\066\098\011\027\175\140\002\095\197\167\148\021\248\198\031\101\216\075\221\169\024\159\139\063",
        "\036\237\236\084\204\208\161\252\243\095\092\202\006\217\231\062\000\124\027\095\195\179\135\073\062\085\117\024\199\217\166\069\122\033\190\145\247\249\248\034",
        "\174\172\168\054\111\133\130\061\057\053\043\026\222\034\186\253\022\038\042\255\042\087\055\117\033\128\157\108\250\176\158\147\128\119\074\164\121\060\217\007",
        "\243\132\142\093\162\098\086\137\063\191\070\220\101\171\034\043\087\055\117\035\000\041\014\077\199\010\007\227\051\153\039\072\142\233\072\224\021\248\178\247",
        "\233\244\062\083\254\121\124\166\244\009\252\254\134\013\248\012\234\070\124\011\053\059\042\243\108\154\070\128\094\041\134\126\121\245\057\066\128\185\169\207",
        "\199\240\205\002\199\050\064\109\165\164\174\022\019\175\019\001\178\188\167\086\015\123\144\087\170\210\006\184\126\147\172\049\001\250\017\006\178\207\148\167",
        "\046\220\157\103\140\208\188\225\154\006\242\100\167\034\166\198\020\001\154\051\254\015\181\101\129\026\026\002\070\188\000\000\000\000\073\069\078\068\174\066",
        "\096\130"
    }),
    Combat = table.concat({
        "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096\008\006\000\000\000\226\152\119\056\000\000\012\162\073\068\065",
        "\084\120\218\237\157\121\172\093\069\025\192\127\231\220\251\094\091\090\132\040\022\212\152\212\000\018\064\012\098\149\082\040\020\069\210\167\033\052\072\075",
        "\171\020\080\068\080\003\046\049\136\026\073\136\096\163\198\096\052\113\009\136\130\032\086\144\004\033\032\130\162\160\093\216\005\044\069\048\032\032\109\208",
        "\214\176\216\210\215\123\239\231\031\243\125\233\244\244\044\115\222\059\119\043\103\146\201\123\239\044\115\230\091\230\219\103\094\036\034\012\089\139\180\119",
        "\050\238\013\021\064\205\033\068\190\104\063\018\152\163\048\220\015\220\161\215\135\138\008\205\033\228\252\233\192\079\128\197\137\251\191\007\150\001\235\129",
        "\056\099\133\012\030\080\067\036\130\012\169\215\001\039\003\173\020\102\090\013\028\163\247\100\024\086\066\060\036\200\111\040\242\231\042\242\183\233\181\166",
        "\215\199\085\036\157\164\207\054\134\133\171\134\069\252\160\220\045\158\056\074\091\033\199\012\147\082\139\025\174\038\041\136\079\194\051\173\038\064\247\218",
        "\243\001\207\116\106\002\244\119\190\081\077\128\186\213\004\168\009\080\183\154\000\053\001\234\086\019\096\208\091\115\072\152\164\081\210\012\109\178\061\124",
        "\209\169\009\048\049\164\199\064\091\017\184\085\175\191\028\240\238\086\092\048\174\149\128\115\032\137\049\072\209\208\072\145\046\009\068\189\021\056\020\056",
        "\012\056\014\056\074\239\199\041\030\112\012\060\129\139\152\062\168\253\031\137\111\052\148\176\082\019\096\123\051\164\088\059\004\056\001\024\083\196\239\054",
        "\193\113\199\129\135\129\223\001\055\002\247\036\086\069\223\009\209\111\002\152\156\022\096\020\088\004\156\001\028\203\142\225\228\142\199\225\069\122\064\020",
        "\177\017\059\135\164\087\002\087\001\215\002\047\101\016\255\053\065\128\200\147\241\040\210\191\008\028\236\061\211\242\158\155\104\124\071\060\145\214\240\198",
        "\121\010\248\062\240\003\213\025\062\035\236\242\004\240\211\133\243\128\229\184\252\046\030\065\038\131\244\188\102\043\201\140\143\071\128\175\002\055\245\107",
        "\053\244\154\000\006\096\019\184\004\056\223\067\124\212\067\191\036\073\136\043\128\047\000\047\234\181\214\174\072\000\003\108\095\224\074\229\122\091\246\253",
        "\074\031\250\223\127\012\056\013\184\175\151\068\232\021\001\012\160\163\129\095\001\123\227\242\186\035\003\098\002\183\116\142\255\083\125\116\125\175\136\016",
        "\247\016\249\139\129\219\020\249\173\146\200\055\203\166\029\200\213\101\205\075\051\073\167\171\015\113\158\071\148\161\094\001\134\252\069\202\249\100\056\081",
        "\033\034\098\034\173\237\233\158\050\086\083\012\124\030\248\110\183\087\066\055\009\096\010\247\040\092\213\218\072\137\085\215\073\060\187\025\184\091\175\143",
        "\021\120\194\015\171\153\057\031\216\195\067\108\104\169\138\120\134\194\098\093\017\093\035\066\220\069\209\214\006\102\001\055\000\083\002\191\103\192\155\195",
        "\117\063\240\105\224\029\192\002\224\242\004\129\210\136\182\010\088\008\028\164\074\245\079\037\067\016\145\103\042\255\028\120\175\034\191\049\044\004\176\154",
        "\157\017\224\151\192\027\061\164\022\113\189\033\234\033\092\001\214\123\128\031\042\071\199\192\254\001\223\159\166\099\060\175\008\156\015\028\015\220\229\057",
        "\099\157\000\188\136\050\206\010\096\079\138\075\098\006\134\000\198\253\023\003\135\007\114\143\017\168\005\124\025\087\225\246\107\079\143\140\042\210\070\011",
        "\056\216\034\167\109\101\128\134\142\123\059\174\096\235\147\106\235\199\001\034\165\161\207\204\002\126\084\082\119\149\048\047\068\170\236\013\253\057\071\068",
        "\058\034\178\077\127\230\181\150\254\124\082\068\142\076\025\203\255\253\056\125\118\060\101\028\187\118\166\062\219\076\188\031\235\239\007\138\200\189\250\236",
        "\054\041\110\246\204\201\041\243\154\116\175\154\000\177\136\068\034\114\079\002\185\069\200\191\087\068\222\164\099\140\232\024\105\099\055\068\228\078\125\103",
        "\171\034\103\155\254\046\034\242\184\136\236\238\205\035\057\134\017\101\186\136\220\018\072\132\182\050\209\051\250\094\214\216\125\039\128\001\183\044\016\048",
        "\067\254\125\010\088\146\107\179\136\187\143\136\220\157\050\222\163\202\221\120\220\158\183\074\017\145\155\003\231\106\247\191\022\048\207\082\189\042\051\212",
        "\148\211\168\154\129\251\123\246\116\150\172\142\129\167\113\021\207\235\003\003\097\145\055\238\041\106\226\054\052\206\191\066\061\217\056\080\201\154\194\254",
        "\131\090\058\237\028\093\101\072\250\047\112\000\176\049\113\189\239\058\192\056\098\073\128\232\233\232\253\113\017\057\124\002\028\021\021\172\146\178\250\106",
        "\150\136\108\242\068\077\209\042\184\160\202\085\080\149\086\055\142\059\059\128\043\204\033\186\016\088\163\214\074\171\196\074\179\125\001\141\132\197\210\044",
        "\025\198\054\103\235\105\245\053\138\086\142\153\166\031\211\057\183\171\048\075\171\016\065\054\241\003\129\071\189\073\069\057\182\254\090\224\093\094\088\056",
        "\100\018\105\034\106\079\029\239\197\004\242\202\196\245\205\203\189\029\151\115\206\019\069\038\058\143\215\231\039\157\063\168\098\005\216\024\039\121\062\064",
        "\148\035\075\035\224\043\026\013\141\074\034\127\020\088\010\092\163\196\126\082\251\090\245\027\206\002\094\231\249\021\033\028\106\223\063\223\099\144\162\216",
        "\212\162\028\038\235\185\014\048\185\187\178\064\254\219\245\135\084\142\199\037\101\245\137\106\233\020\181\167\068\228\227\158\190\136\074\124\227\230\002\024",
        "\218\250\243\105\017\025\013\208\073\093\055\067\013\137\111\017\145\045\158\146\205\083\098\231\148\080\098\134\152\229\137\113\090\158\210\236\232\239\173\132",
        "\057\249\083\143\208\081\192\119\034\017\089\144\064\116\150\017\033\034\050\187\010\199\172\153\177\220\067\151\150\137\134\119\003\083\115\228\167\168\172\221",
        "\010\220\226\041\204\188\100\184\141\189\028\184\064\229\116\156\017\163\143\082\242\001\103\232\179\203\010\100\117\195\019\087\127\006\054\000\251\228\132\030",
        "\076\121\207\209\152\085\179\004\190\036\009\111\156\018\068\107\179\189\178\172\168\091\021\218\033\005\118\177\041\200\059\128\103\244\157\113\047\058\025\101",
        "\032\255\067\138\252\109\030\162\066\116\210\136\142\127\042\240\169\012\198\240\225\221\166\115\122\069\179\097\004\248\018\135\234\059\175\150\192\215\078\240",
        "\054\019\014\014\234\220\028\161\247\214\007\090\064\099\129\074\061\082\206\220\091\159\189\079\173\009\127\135\187\069\043\167\000\151\122\142\087\089\133\103",
        "\229\136\223\208\152\254\127\018\223\072\194\059\010\252\075\149\120\158\130\053\024\231\042\044\033\134\196\094\202\020\059\195\235\201\201\025\034\178\066\122",
        "\223\238\240\226\064\113\073\167\046\052\144\230\059\079\003\005\111\036\034\182\220\175\007\062\060\193\204\079\168\222\072\043\144\077\238\112\183\080\241\010",
        "\053\247\218\147\200\205\154\057\186\090\057\054\246\230\145\181\227\062\014\020\117\050\065\031\160\169\014\232\209\064\203\180\241\017\094\072\183\211\099\142",
        "\176\072\230\041\009\139\228\177\000\139\164\168\025\044\155\068\100\079\207\250\152\059\000\240\046\246\067\017\243\200\222\129\222\139\202\140\014\174\030\212",
        "\184\118\015\096\102\101\206\142\243\152\103\122\127\031\061\000\240\206\247\021\074\147\254\151\107\055\083\044\148\042\211\164\113\226\091\003\001\175\077\106",
        "\141\023\108\234\117\051\043\103\165\167\079\094\170\052\228\235\198\251\183\247\247\234\001\128\119\149\175\112\254\168\213\003\102\063\183\074\246\080\064\058",
        "\137\247\198\245\155\127\087\165\024\123\182\249\090\118\222\172\049\145\040\173\104\188\104\163\183\018\238\084\152\211\224\237\148\064\100\089\060\025\188\079",
        "\168\209\019\251\086\193\018\245\004\071\217\241\024\152\144\030\149\144\127\254\123\163\192\223\180\140\036\185\253\232\166\010\196\144\201\249\091\189\213\101",
        "\240\046\205\128\055\046\033\214\202\226\201\224\061\209\224\181\112\116\050\211\052\023\087\166\023\005\032\180\163\074\124\223\156\210\013\191\104\234\001\125",
        "\102\179\058\038\201\076\150\189\063\003\120\092\157\182\137\068\110\109\245\140\107\022\235\217\196\055\146\240\238\174\215\014\080\199\044\043\020\097\048\110",
        "\000\126\027\232\136\137\122\204\059\195\027\152\105\042\234\023\021\228\086\237\250\117\129\153\044\011\112\157\158\083\005\017\106\238\093\152\017\052\203\130",
        "\247\091\129\176\092\085\065\016\115\007\203\067\072\223\214\019\018\140\123\164\192\100\180\049\023\040\071\111\244\056\167\157\034\119\045\118\115\165\154\167",
        "\167\107\188\038\068\220\153\108\030\085\183\255\098\047\232\071\006\188\054\151\017\047\214\095\180\226\254\234\137\150\050\206\235\142\240\086\020\142\158\229",
        "\113\105\167\032\031\112\170\114\095\081\056\058\242\234\121\174\074\009\071\119\018\189\157\224\218\219\180\218\034\042\017\142\158\023\224\252\217\189\035\171",
        "\008\071\079\054\035\102\242\244\159\154\161\010\049\027\207\009\180\110\252\208\237\105\192\185\192\011\094\062\056\074\116\083\240\047\003\023\001\031\084\089",
        "\027\106\202\138\070\078\243\034\161\166\023\054\224\182\192\194\100\247\030\087\088\017\113\073\064\141\141\113\207\049\037\184\199\207\158\205\020\145\047\137",
        "\200\093\034\242\130\151\148\217\036\034\107\068\228\235\034\242\182\146\122\205\018\054\251\171\222\232\020\036\149\058\034\114\117\085\085\114\085\036\229\077",
        "\015\028\134\171\102\206\043\098\053\217\190\074\045\143\050\187\019\147\073\021\011\047\068\026\106\222\056\201\164\252\010\092\057\122\094\082\222\238\045\196",
        "\237\059\158\116\217\122\085\133\089\230\085\174\001\102\147\095\139\111\064\156\133\043\055\047\003\068\068\246\025\016\121\247\138\144\255\001\220\102\238\162",
        "\138\136\008\120\078\077\213\087\171\240\212\171\170\011\050\002\092\022\096\023\091\229\196\119\128\183\083\174\246\190\040\004\220\046\129\124\155\199\027\112",
        "\039\241\022\149\159\027\001\174\006\182\232\156\039\205\189\085\151\038\078\007\214\001\111\038\191\052\209\056\237\065\117\226\182\004\042\180\172\204\157\101",
        "\154\008\116\140\252\013\027\055\171\194\046\042\077\020\157\231\129\186\010\034\170\056\252\163\011\197\185\231\149\044\206\189\053\163\112\054\075\025\103\101",
        "\178\146\153\181\060\165\107\223\185\188\100\113\238\165\085\151\168\087\073\000\067\208\020\017\089\231\217\230\033\128\253\070\068\118\043\040\087\049\164\094",
        "\231\189\235\119\017\145\085\090\175\083\084\158\094\006\249\109\237\027\069\100\047\029\059\150\001\221\031\096\156\049\054\129\013\016\171\068\100\063\015\217",
        "\113\202\184\121\153\044\011\061\044\073\065\182\207\245\051\149\224\161\249\102\155\223\217\221\216\160\081\245\150\027\147\163\183\002\063\011\180\112\236\153",
        "\057\106\069\125\212\179\100\026\137\114\148\050\103\071\071\222\251\086\043\052\166\223\056\129\240\173\083\077\220\209\248\063\166\011\103\073\116\099\143\152",
        "\033\238\060\141\243\055\003\038\109\207\188\094\173\140\091\148\032\109\175\135\084\063\199\106\008\052\061\164\183\113\167\176\092\163\227\206\010\076\244\155",
        "\215\187\017\087\017\221\149\127\012\209\013\002\216\036\095\214\028\195\150\064\139\161\225\153\153\099\234\172\221\136\043\206\154\161\028\187\046\224\251\155",
        "\189\096\220\177\074\208\007\128\143\036\086\086\072\024\036\210\048\136\031\202\174\180\117\115\163\182\137\150\147\112\149\203\045\194\203\087\146\038\225\179",
        "\026\123\159\138\043\053\204\219\168\189\082\061\242\049\096\191\156\049\139\162\169\035\192\103\129\239\209\197\141\218\189\058\170\224\092\005\164\076\217\184",
        "\033\109\050\199\216\136\071\152\208\082\117\019\079\223\198\149\172\015\237\081\005\073\034\124\014\087\106\088\134\027\125\238\238\004\230\043\202\028\111\150",
        "\124\207\196\178\143\252\174\158\043\215\235\227\106\078\081\235\104\042\061\058\141\036\176\249\115\049\177\211\147\211\179\250\113\096\211\028\220\017\002\251",
        "\209\251\147\178\242\068\206\011\192\039\112\197\000\061\059\176\041\238\003\151\173\198\029\097\112\173\103\227\183\232\109\141\142\041\090\171\108\184\077\231",
        "\212\083\228\211\007\206\051\075\104\147\154\133\075\112\007\171\090\174\183\076\093\206\068\125\020\031\241\027\112\059\036\023\224\118\075\054\122\137\252\094",
        "\139\160\100\052\210\194\193\187\227\014\071\250\012\219\235\055\039\170\072\179\144\046\158\175\001\174\082\238\010\224\155\074\132\168\178\232\230\144\016\192",
        "\119\190\076\209\205\004\206\212\080\196\193\025\057\128\050\007\183\146\226\119\060\133\059\066\231\050\253\029\094\163\007\183\166\197\230\109\233\143\000\239",
        "\083\007\238\253\184\130\175\201\180\231\112\101\151\055\168\051\183\217\067\124\095\014\107\029\052\002\100\017\002\220\054\165\119\226\014\110\154\173\138\242",
        "\032\210\179\087\118\109\061\238\252\135\007\128\123\113\073\159\087\018\214\216\192\156\164\062\136\255\075\210\055\075\147\162\097\041\240\139\012\031\194\174",
        "\093\142\203\055\039\069\029\131\192\241\105\182\249\160\053\095\134\027\049\236\060\137\169\001\239\219\073\089\035\184\106\186\078\063\101\252\048\018\032\141",
        "\024\081\009\095\193\127\167\061\224\240\213\255\067\166\038\064\077\128\186\213\004\168\009\080\183\154\000\053\001\134\162\117\106\002\244\183\205\012\244\164",
        "\107\002\116\169\077\163\248\236\232\241\154\000\221\241\136\193\213\010\101\021\072\089\053\246\154\097\034\192\032\006\227\242\152\037\194\157\186\053\095\057",
        "\221\223\104\062\138\171\196\155\141\219\027\038\012\088\224\109\087\081\194\075\129\191\176\227\014\247\081\220\209\006\011\217\190\227\094\234\021\208\133\249",
        "\122\162\102\017\238\095\097\053\113\113\255\021\184\100\075\087\074\008\107\002\236\076\132\172\021\061\084\166\234\255\001\199\246\085\074\077\028\155\157\000",
        "\000\000\000\073\069\078\068\174\066\096\130"
    }),
    Visuals = table.concat({
        "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096\008\006\000\000\000\226\152\119\056\000\000\009\143\073\068\065",
        "\084\120\218\237\157\127\168\092\071\021\199\063\247\238\054\047\105\048\073\075\026\090\107\181\006\172\098\032\254\042\254\108\053\082\139\133\160\082\016\091",
        "\177\082\169\073\165\254\132\170\173\034\136\104\210\087\164\081\020\139\104\130\173\022\041\006\011\133\022\037\138\160\077\212\054\127\168\169\105\180\233\079",
        "\169\063\098\107\172\073\120\038\105\118\239\241\143\061\099\206\187\220\095\123\239\220\221\251\210\025\024\246\189\221\187\051\103\206\247\204\204\249\053\179",
        "\145\136\016\202\244\074\028\088\016\000\008\000\132\018\000\008\000\132\018\000\008\000\132\018\000\008\000\132\018\000\008\000\132\018\000\008\000\132\050\153",
        "\210\095\160\116\071\057\239\075\000\160\157\089\026\105\021\032\041\096\116\100\158\023\243\124\119\037\169\163\241\128\158\050\113\152\195\236\023\100\008\207",
        "\000\056\146\003\074\079\219\025\006\000\138\151\149\056\131\073\231\003\175\004\222\004\172\001\094\002\156\011\156\102\150\034\001\078\000\127\003\254\002\060",
        "\004\252\022\216\007\060\153\001\110\210\149\229\170\011\000\056\009\029\152\247\222\012\092\170\245\181\192\146\154\109\031\005\126\007\252\092\235\111\082\203",
        "\239\112\218\064\076\019\128\052\227\087\000\239\005\054\000\111\072\061\235\024\021\153\154\183\009\139\121\182\151\250\252\001\096\027\240\099\224\063\093\000",
        "\098\090\000\244\204\082\115\046\240\049\224\131\192\139\012\035\135\169\077\181\078\177\155\118\207\180\243\087\224\014\224\086\093\182\210\052\157\178\000\196",
        "\070\066\207\006\174\007\062\004\156\101\036\061\106\209\062\177\096\000\060\003\220\014\124\013\056\096\102\087\114\042\002\208\055\203\205\117\192\023\021\004",
        "\167\193\244\026\072\122\157\153\049\052\154\212\001\224\203\192\183\051\104\093\240\000\196\070\250\214\002\095\005\222\057\037\198\151\001\177\003\184\001\120",
        "\112\082\179\033\158\128\212\039\090\063\001\220\175\204\031\232\224\251\083\100\190\083\004\250\074\203\064\105\187\095\065\112\066\211\095\168\051\192\109\106",
        "\023\000\223\052\082\063\204\208\078\186\082\044\109\191\002\174\005\246\183\185\036\197\045\073\149\051\168\174\006\118\043\243\135\169\013\208\199\242\097\171",
        "\047\161\113\179\225\109\074\251\213\250\127\220\198\108\141\091\104\207\169\126\179\170\097\044\055\146\213\100\000\137\050\034\203\038\136\140\004\015\026\234",
        "\245\145\177\013\150\235\024\102\141\006\021\119\117\009\114\075\206\098\224\123\192\251\061\108\178\233\077\050\109\229\030\211\191\023\001\075\051\158\241\217",
        "\255\157\192\053\218\167\055\155\193\023\000\110\141\060\007\216\014\092\164\255\055\217\192\210\123\197\031\128\095\234\038\249\136\234\240\115\202\164\037\106",
        "\075\172\006\094\015\172\003\046\052\253\015\027\046\033\110\044\187\128\247\001\255\240\182\047\136\072\211\218\215\215\181\034\242\152\140\202\009\169\095\134",
        "\230\239\067\034\242\045\017\185\176\006\093\107\068\228\038\017\057\144\211\246\184\197\141\233\049\029\171\029\123\237\218\148\249\167\233\235\058\101\086\083",
        "\230\015\244\053\081\198\159\159\001\118\095\068\098\173\145\169\177\136\244\244\243\200\124\103\149\136\108\018\145\255\166\250\104\002\194\033\029\179\229\193",
        "\196\001\112\232\191\075\068\230\060\014\110\191\136\188\053\213\079\092\131\190\056\037\161\107\069\228\001\143\066\050\167\099\111\052\019\154\074\254\149\158",
        "\167\247\079\068\228\204\134\140\079\215\200\048\104\070\068\110\243\032\044\118\172\087\054\153\009\077\036\255\010\067\140\015\230\223\105\250\232\121\096\124",
        "\186\246\204\210\180\197\211\094\229\198\125\069\221\153\048\174\022\228\118\254\117\026\224\136\027\218\019\078\211\217\001\092\150\242\027\085\213\217\173\202",
        "\056\078\012\098\027\240\225\134\218\090\098\094\047\085\045\109\044\237\104\028\000\092\195\023\041\195\150\052\052\076\018\253\238\019\026\245\058\084\193\249",
        "\101\093\213\195\012\059\036\170\096\132\217\024\195\078\224\141\013\221\035\137\182\117\084\045\254\093\227\128\080\021\000\235\215\249\053\176\210\048\176\073",
        "\160\036\002\046\102\020\042\044\051\110\178\062\095\161\109\028\074\001\087\214\086\172\207\175\006\246\000\167\151\068\218\170\010\211\191\128\183\168\255\168",
        "\146\177\086\133\129\206\175\179\018\184\071\095\135\013\077\242\068\009\252\174\050\191\095\145\249\139\212\194\254\033\176\023\120\084\235\062\224\046\096\035",
        "\176\172\130\225\229\188\156\143\003\155\012\032\077\092\048\245\120\084\065\131\136\085\123\216\233\097\227\114\058\126\034\034\071\068\228\133\070\167\047\218",
        "\060\017\145\247\136\200\222\010\237\063\033\034\215\024\250\163\146\177\157\046\034\079\041\077\195\134\099\115\188\217\169\060\139\011\250\047\213\130\172\250",
        "\182\221\019\243\109\027\183\086\208\028\028\243\103\083\223\031\040\179\018\195\184\065\138\190\219\012\147\163\018\141\238\051\045\140\111\187\233\035\170\003",
        "\128\035\238\022\109\240\057\241\083\018\101\214\171\149\176\094\069\230\159\168\040\161\067\067\235\029\037\106\173\003\231\108\157\145\142\190\166\197\245\127",
        "\075\153\144\149\049\255\042\207\204\119\012\220\099\102\089\017\243\215\155\254\199\101\204\113\125\189\174\002\008\136\200\189\030\012\180\044\016\174\042\002",
        "\033\206\217\080\006\140\178\208\182\022\184\131\155\232\205\191\048\155\107\150\154\152\000\051\192\215\141\170\059\174\134\226\194\161\055\153\077\049\202\025",
        "\111\164\118\077\085\123\162\106\255\067\229\225\026\019\212\041\212\130\156\042\054\163\154\198\226\012\131\167\105\180\012\117\041\151\069\165\046\007\094\102",
        "\052\166\058\154\073\162\170\234\134\002\192\093\068\109\119\193\051\077\198\186\088\121\057\147\165\234\198\057\234\212\102\224\085\038\160\225\043\132\232\250",
        "\123\164\192\226\117\018\120\185\135\112\163\203\146\126\119\065\127\238\189\039\213\152\138\060\135\056\007\202\203\205\089\170\105\156\161\107\191\006\248\116",
        "\075\193\115\103\049\062\157\051\221\035\179\084\172\165\121\146\150\091\094\094\161\051\033\041\152\205\207\170\033\213\070\114\194\064\121\122\113\154\175\113",
        "\074\242\034\053\076\196\243\210\147\014\037\206\149\060\179\028\088\229\145\134\021\021\218\059\102\232\018\207\066\231\098\229\091\053\116\250\127\065\200\146",
        "\174\101\029\072\015\137\060\131\223\102\186\163\183\172\008\183\246\125\158\249\039\076\124\151\025\179\185\231\149\195\192\065\143\210\120\088\099\200\069\237",
        "\045\170\064\087\083\191\215\070\157\101\110\070\204\003\192\173\077\187\128\045\021\252\051\117\203\210\130\229\064\204\094\180\143\230\071\140\092\042\201\163",
        "\010\104\209\006\187\130\147\073\194\062\103\159\083\227\183\168\247\117\158\147\046\206\113\146\125\065\189\132\062\065\136\076\091\171\011\006\234\222\187\199",
        "\003\035\220\190\246\211\002\021\211\241\224\197\042\028\210\002\243\247\040\079\123\105\129\138\115\116\226\227\192\007\056\153\119\035\030\167\035\154\058\146",
        "\183\206\059\045\232\071\154\254\081\215\083\041\070\235\250\078\129\026\234\232\120\093\170\127\095\099\061\166\188\060\158\181\172\199\005\174\218\135\116\205",
        "\234\225\047\047\210\013\236\018\242\015\205\057\123\225\136\238\071\113\205\089\120\066\105\191\025\120\042\075\250\082\066\247\014\207\075\173\179\161\054\042",
        "\047\251\153\253\079\216\025\231\188\151\199\069\228\002\227\173\044\242\007\221\062\166\063\040\049\180\254\204\164\171\068\057\030\095\068\228\012\017\057\216",
        "\037\103\220\036\220\209\179\037\196\057\079\105\044\034\063\200\112\071\039\169\058\076\209\183\067\068\150\150\196\004\092\223\215\122\116\196\121\115\071\183",
        "\029\144\121\070\037\175\040\032\099\153\247\113\017\249\103\133\246\015\139\200\151\204\012\042\011\200\244\069\228\207\093\012\200\164\221\181\043\069\228\097",
        "\079\146\226\190\191\185\066\080\198\046\083\171\068\228\070\017\185\079\068\158\054\065\153\127\107\210\213\087\068\228\165\025\075\076\145\244\111\240\060\166",
        "\135\149\087\084\201\107\154\102\080\094\128\231\024\101\068\252\169\070\080\222\185\023\034\245\225\028\028\051\040\047\058\142\189\250\010\205\051\060\198\014",
        "\202\079\051\045\197\025\126\191\231\100\106\072\217\009\246\200\012\076\114\062\075\040\079\109\113\154\221\189\192\122\166\152\150\018\143\169\086\185\020\237",
        "\245\006\221\186\150\170\245\190\110\165\218\033\014\119\122\069\140\127\199\094\206\049\168\192\124\199\156\077\058\142\065\067\230\059\097\090\063\046\243\203",
        "\212\208\073\167\038\110\201\088\243\125\214\216\108\204\215\119\037\053\177\107\201\185\219\204\032\250\101\026\068\013\161\065\083\213\197\168\178\011\046\057",
        "\183\237\244\244\093\034\242\242\084\063\117\128\136\082\140\063\071\068\238\246\192\252\078\164\167\183\117\064\195\030\128\184\065\068\150\101\228\251\247\082",
        "\007\051\210\135\052\250\169\012\136\069\106\104\253\221\051\125\083\063\160\209\214\017\037\059\139\030\023\145\207\138\200\121\053\232\058\075\068\062\034\034",
        "\127\204\105\187\019\071\148\186\122\072\079\082\217\016\135\129\251\024\165\179\236\214\000\250\179\204\063\037\121\006\112\158\122\053\047\097\116\206\215\094",
        "\002\210\201\067\122\093\063\166\154\144\125\093\192\156\002\048\103\082\063\206\100\116\149\089\150\107\187\137\193\184\032\142\169\090\187\194\233\198\179\192",
        "\231\082\070\087\211\176\158\148\000\234\235\158\161\052\205\055\171\107\028\154\103\082\183\010\128\013\112\036\140\142\249\127\131\147\167\229\125\029\247\151",
        "\028\075\216\087\219\078\234\015\001\159\002\190\207\252\187\142\232\050\000\089\254\163\112\089\135\007\087\068\221\120\232\126\070\231\191\062\169\254\146\158",
        "\113\039\116\165\136\217\175\142\002\055\002\111\111\155\249\109\207\128\052\200\225\194\166\009\207\128\044\077\230\065\157\013\031\101\116\077\152\187\176\105",
        "\210\051\194\073\188\115\206\029\080\154\046\083\026\251\076\232\214\221\112\105\223\243\232\210\190\188\224\074\184\182\114\074\037\092\220\074\184\186\248\121",
        "\125\117\113\022\016\227\094\222\109\053\172\112\121\183\231\061\162\202\245\245\118\211\012\215\215\183\168\057\133\031\112\232\026\221\005\155\240\130\042\011",
        "\245\055\100\078\153\159\001\015\191\162\020\000\008\000\132\018\000\008\000\132\018\000\008\000\132\018\000\008\000\132\018\000\008\000\132\018\000\008\000\132",
        "\050\161\242\063\013\110\030\079\217\004\248\228\000\000\000\000\073\069\078\068\174\066\096\130"
    }),
    Split = table.concat({
        "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096\008\006\000\000\000\226\152\119\056\000\000\010\071\073\068\065",
        "\084\120\218\237\157\107\172\092\085\021\199\127\231\156\185\197\222\154\002\069\077\081\177\133\042\080\065\081\033\002\062\130\010\138\018\034\024\163\034\138",
        "\154\248\036\042\062\176\031\048\190\099\099\140\130\004\162\033\065\197\247\197\071\226\131\196\043\001\031\031\020\136\138\021\212\182\212\090\091\081\010\038",
        "\037\218\098\044\247\206\204\242\195\094\203\217\247\048\119\238\156\115\246\121\245\206\078\078\102\238\157\153\243\248\255\215\094\175\189\246\222\145\136\048",
        "\105\245\181\120\002\065\189\173\211\146\251\140\114\254\078\038\004\020\239\161\017\208\043\216\195\251\019\002\242\129\103\192\173\002\086\100\252\125\023\056",
        "\048\228\092\019\002\198\084\057\125\096\003\176\025\120\030\176\050\131\058\018\096\014\184\019\248\008\240\187\166\146\016\053\208\011\138\021\192\099\129\095",
        "\002\071\023\060\223\127\128\023\001\191\006\146\002\234\108\217\120\065\145\018\240\105\005\255\097\253\059\207\049\167\234\235\090\239\188\147\030\048\006\248",
        "\171\128\093\192\099\003\121\065\061\224\201\192\158\166\169\162\166\198\001\135\001\083\005\128\079\147\218\001\166\039\070\056\155\228\074\224\243\133\214\253",
        "\137\039\032\162\189\074\014\021\002\162\064\210\239\159\047\014\120\046\022\033\052\179\157\105\042\001\243\250\128\018\176\055\205\005\180\081\168\107\124\166",
        "\098\248\091\224\022\253\044\019\009\077\035\064\084\082\015\168\015\127\174\002\055\149\209\024\027\016\093\253\237\054\053\192\069\060\161\216\115\016\190\012",
        "\188\058\245\249\079\129\075\128\189\089\012\125\147\227\128\103\104\028\016\194\120\158\007\204\022\136\003\034\047\056\252\001\112\129\146\155\022\230\059\128",
        "\179\244\179\177\236\088\019\189\160\190\062\236\022\224\108\224\087\192\193\012\134\217\087\057\191\007\206\087\240\227\000\224\207\040\248\243\010\184\127\204",
        "\001\103\000\175\208\239\038\109\237\001\195\114\065\235\213\053\093\013\220\170\175\146\242\066\236\253\203\128\191\170\020\254\165\096\046\040\013\254\069\122",
        "\222\206\034\185\167\024\184\030\120\135\126\167\219\086\035\076\074\138\118\235\235\170\049\164\120\135\006\113\190\171\216\013\004\254\188\103\143\130\096\218",
        "\105\168\228\155\196\246\134\120\071\075\117\089\031\236\222\144\115\246\075\002\223\028\136\219\218\152\138\136\060\227\235\003\116\056\112\034\112\010\176\017",
        "\056\001\056\103\009\032\126\001\252\017\184\007\184\011\216\010\236\075\093\043\025\225\230\230\001\223\212\210\014\224\052\092\002\112\044\155\085\055\001\209",
        "\016\227\248\020\224\197\170\203\079\003\214\022\188\198\062\053\198\179\234\171\223\157\210\000\062\017\069\193\191\080\093\222\198\187\161\105\224\167\213\123",
        "\184\004\120\033\011\007\095\252\052\066\052\134\119\225\003\154\164\098\007\081\215\246\155\192\119\129\007\189\239\249\041\133\172\224\111\085\143\237\254\204",
        "\006\095\068\170\062\018\239\253\106\017\121\175\136\236\148\133\109\094\068\186\034\210\151\226\173\175\231\154\079\253\255\062\017\249\152\136\060\046\117\127",
        "\051\250\249\220\018\231\181\243\253\073\068\214\014\121\182\177\142\042\129\143\068\164\163\239\059\034\114\153\136\236\242\030\168\027\016\244\081\205\174\099",
        "\237\001\017\249\176\136\028\039\034\223\079\129\091\042\248\034\082\153\010\242\187\229\089\192\103\085\191\251\254\115\213\065\161\169\054\243\004\015\002\143",
        "\210\251\140\051\170\157\220\035\109\085\016\144\120\015\186\025\216\228\249\230\117\000\063\140\136\190\119\159\073\085\224\087\065\128\069\131\027\128\175\002",
        "\207\245\220\179\166\165\065\100\137\100\095\112\240\203\038\192\192\063\027\184\017\120\204\136\048\190\233\205\122\070\080\240\203\076\198\077\041\216\023\001",
        "\063\081\240\123\129\193\239\235\053\186\148\059\198\107\234\105\187\006\129\193\192\047\171\007\116\060\240\103\074\082\057\195\012\101\191\004\129\050\112\246",
        "\002\079\005\254\077\224\210\150\184\100\240\251\037\130\191\021\248\012\240\041\224\055\148\087\237\032\192\026\224\141\094\048\024\240\236\225\003\172\023\136",
        "\072\207\059\066\054\059\223\023\069\100\069\234\250\031\079\125\039\084\243\227\146\215\121\113\076\016\220\066\169\032\147\190\245\184\161\196\035\075\148\252",
        "\109\192\201\250\247\148\103\036\251\192\207\052\149\177\148\059\153\215\085\237\227\198\130\131\085\217\133\000\200\018\088\083\234\237\172\041\073\031\155\122",
        "\249\161\007\254\188\030\150\243\153\073\233\238\144\185\043\123\198\111\003\071\140\225\182\086\070\128\073\194\039\129\211\213\006\036\148\215\254\203\035\007",
        "\215\171\136\045\098\125\182\245\192\117\161\132\044\014\000\126\023\087\158\177\169\002\240\241\198\013\134\181\199\151\124\109\115\050\094\003\188\042\132\170",
        "\139\011\118\075\209\110\121\157\215\077\163\146\065\144\049\212\084\021\002\112\077\008\085\020\023\148\254\062\240\054\224\233\021\073\127\019\154\141\099\172",
        "\005\062\084\084\021\197\005\164\191\135\027\036\191\162\161\185\157\050\155\009\223\165\192\019\138\144\016\023\184\001\001\222\082\244\006\090\218\108\216\114",
        "\090\109\095\110\053\020\023\144\254\149\192\229\161\220\177\150\246\002\019\194\181\138\073\092\005\001\118\225\011\128\099\150\161\244\015\083\195\111\202\139",
        "\103\030\224\204\211\120\051\045\152\135\091\129\065\070\243\068\022\015\069\101\018\096\041\135\013\184\161\069\088\222\179\237\013\143\019\129\231\228\113\070",
        "\226\156\140\159\171\254\127\102\198\015\193\102\026\225\124\079\053\149\070\128\093\236\188\060\023\059\196\213\208\075\061\187\016\149\065\128\185\094\143\006",
        "\158\061\081\063\011\112\001\087\058\185\046\171\087\024\231\096\250\036\220\244\081\153\244\128\005\222\208\020\112\106\086\092\227\028\076\159\162\175\189\009",
        "\246\255\111\230\013\062\171\010\055\116\099\067\030\118\148\141\170\171\109\028\227\030\115\019\096\039\221\080\163\001\022\220\076\153\197\218\202\154\013\241",
        "\122\079\016\162\144\004\068\158\116\029\083\019\001\150\234\222\049\068\202\236\253\029\053\027\226\163\113\249\161\210\122\064\164\094\080\213\205\006\062\102",
        "\113\021\118\233\057\005\246\249\143\112\115\180\058\184\069\062\170\086\073\043\201\056\171\051\171\013\056\028\055\224\094\117\015\176\107\093\057\226\218\022",
        "\133\110\198\205\041\059\204\035\170\042\034\086\103\197\039\206\001\068\029\085\204\054\121\251\174\017\198\214\106\144\246\168\167\246\062\220\108\201\164\066",
        "\034\050\227\211\166\064\106\156\009\118\166\038\247\003\087\227\038\123\215\065\196\033\069\128\057\000\054\097\111\169\146\118\035\161\211\006\034\178\018\176",
        "\159\193\188\042\169\088\250\001\222\201\096\252\033\241\060\163\152\071\206\005\235\142\073\068\072\018\050\227\147\149\128\030\110\010\102\213\173\163\064\093",
        "\140\027\129\242\087\083\241\215\234\073\134\244\134\197\136\120\015\174\194\045\036\009\007\113\117\075\193\123\128\255\112\255\168\161\007\248\170\232\122\224",
        "\011\184\074\140\021\250\012\079\074\165\071\198\033\226\026\092\033\217\039\002\144\096\088\060\000\060\084\150\010\178\046\190\171\070\002\172\038\231\082\245",
        "\136\182\233\177\093\131\176\087\102\036\034\006\062\010\252\156\252\139\121\248\088\236\241\174\091\138\010\066\031\184\110\163\108\064\029\007\028\175\001\208",
        "\233\192\247\128\219\051\016\097\118\224\198\130\066\101\191\219\158\053\070\202\147\011\186\187\001\030\084\194\194\138\101\255\253\025\025\137\128\124\139\121",
        "\012\211\014\091\202\244\130\076\071\254\001\248\023\163\107\052\171\084\073\113\234\253\082\068\152\250\233\120\118\229\229\005\162\123\179\143\061\220\210\101",
        "\100\177\039\089\123\064\172\224\223\153\245\066\021\187\214\163\136\048\245\211\085\111\234\237\184\018\155\177\023\089\090\164\023\237\100\176\062\081\105\107",
        "\198\217\131\205\226\102\011\054\185\044\037\078\165\040\140\136\091\113\203\142\205\227\022\004\185\144\098\165\149\150\122\190\133\193\068\196\177\085\090\214",
        "\025\050\070\192\073\106\011\170\168\134\014\029\204\197\139\068\206\069\206\027\227\006\229\111\038\227\204\153\060\083\148\140\132\219\084\170\242\118\221\186",
        "\090\122\121\154\036\000\248\187\053\077\050\151\085\005\197\005\186\246\013\180\115\080\062\241\140\112\018\168\087\205\224\198\031\018\050\170\229\060\061\192",
        "\038\102\172\086\163\115\020\203\175\060\061\237\194\158\160\249\165\204\017\117\156\243\194\022\206\127\158\133\195\149\203\169\153\075\251\045\006\201\189\204",
        "\056\228\157\166\106\170\231\072\224\207\184\169\058\109\050\200\033\164\223\150\187\057\089\049\200\037\136\113\129\027\072\112\169\215\171\011\230\081\218\042",
        "\253\049\240\013\092\145\064\238\100\094\145\137\218\038\241\043\113\171\020\174\091\038\182\192\164\255\033\092\029\208\222\034\106\056\046\120\035\017\110\124",
        "\224\093\203\200\022\152\244\095\001\220\071\193\084\118\136\165\010\044\242\187\001\055\083\164\173\107\002\141\011\126\130\091\041\253\028\026\178\096\147\037",
        "\194\166\113\201\168\227\009\191\086\067\083\034\233\072\237\222\051\129\191\135\232\245\033\244\181\049\120\000\183\076\205\195\169\032\229\080\209\251\070\192",
        "\027\128\123\009\052\148\025\007\238\154\091\244\006\019\194\239\003\083\183\234\233\000\031\000\126\204\096\197\093\154\066\128\127\147\223\001\222\207\232\245",
        "\153\219\212\204\166\093\133\171\204\203\148\237\028\199\128\150\113\179\159\211\238\122\165\231\053\068\045\084\059\061\015\252\203\067\074\126\089\004\164\037",
        "\006\037\193\116\104\091\098\132\190\151\114\073\131\031\180\071\087\177\108\229\235\129\047\225\074\072\218\224\162\250\247\184\009\183\202\111\041\224\151\077",
        "\128\079\194\153\192\215\112\219\009\246\168\167\200\055\139\202\249\039\174\000\236\038\074\222\000\052\174\072\154\110\199\149\141\204\048\040\005\233\054\196",
        "\064\167\107\133\110\214\123\189\169\012\157\095\053\001\070\130\037\238\046\214\227\094\006\085\009\117\017\033\044\172\146\120\016\120\055\110\104\113\055\131",
        "\213\192\074\109\085\110\224\224\111\218\176\006\248\032\240\086\220\192\142\017\085\197\098\222\086\045\097\122\126\014\248\058\174\068\241\111\084\188\013\122",
        "\029\059\104\248\058\245\088\224\050\205\033\029\145\146\076\115\093\163\000\146\238\123\097\006\240\065\085\137\087\225\178\185\080\195\134\207\077\217\194\228",
        "\137\184\237\075\094\011\060\109\072\128\039\140\191\038\157\191\161\243\176\065\247\157\184\237\075\190\194\096\194\095\066\206\221\080\219\074\128\111\131\252",
        "\090\207\024\120\062\110\045\138\151\224\214\107\094\017\032\066\223\129\171\007\154\197\021\226\030\244\128\023\106\204\091\053\105\027\171\097\070\111\003\174",
        "\150\255\084\092\217\199\058\220\234\084\211\106\059\252\242\200\253\010\236\253\170\203\239\209\220\212\022\037\160\151\114\143\251\052\032\097\216\196\045\205",
        "\099\070\239\126\183\010\055\003\242\168\148\193\222\135\203\196\030\024\017\147\072\093\170\166\045\004\044\166\162\034\178\237\138\237\111\095\213\167\193\153",
        "\217\166\019\176\088\047\097\136\049\150\212\107\043\090\027\135\014\091\009\116\157\145\240\164\141\104\255\003\235\171\054\109\031\092\166\165\000\000\000\000",
        "\073\069\078\068\174\066\096\130"
    }),
    Settings = table.concat({
        "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096\008\006\000\000\000\226\152\119\056\000\000\006\157\073\068\065",
        "\084\120\218\237\157\075\136\028\085\020\134\191\170\158\025\227\036\065\013\226\099\097\064\152\217\068\093\040\026\162\019\196\103\068\084\162\040\010\234\206",
        "\133\046\116\225\082\112\151\141\232\086\023\046\092\005\087\034\146\248\000\021\084\162\024\005\221\136\081\124\096\124\141\163\193\007\198\232\152\158\238\190",
        "\046\250\092\056\185\212\212\116\059\115\235\158\170\234\003\151\234\233\153\174\186\117\254\186\231\117\255\057\157\057\231\152\072\058\201\039\042\152\000\048",
        "\001\096\034\233\100\170\197\247\158\005\063\187\009\000\213\172\248\028\024\200\040\250\157\003\250\149\061\005\045\137\130\058\162\112\125\179\211\192\022\121",
        "\253\015\112\178\224\051\253\009\000\235\055\051\185\082\228\229\192\045\192\085\192\028\112\166\188\127\028\248\022\248\000\120\013\120\087\173\010\023\211\060",
        "\053\025\128\076\041\238\106\224\113\224\198\017\063\123\024\120\002\056\168\128\024\076\000\024\207\214\015\196\199\061\009\060\170\028\109\095\192\201\148\035",
        "\118\106\116\212\251\251\129\071\128\063\099\129\208\068\000\188\242\102\129\003\192\245\202\254\119\070\060\071\095\249\129\079\128\155\128\159\099\128\048\046",
        "\000\153\065\133\187\002\155\159\001\175\003\215\001\043\226\112\255\143\248\207\030\001\118\139\175\032\000\033\091\099\078\235\078\196\050\089\202\089\176\084",
        "\173\140\240\126\250\098\118\214\171\124\031\041\173\000\023\001\207\137\226\139\242\135\112\104\157\173\107\005\100\193\077\110\053\150\059\228\098\159\123\042",
        "\108\188\018\120\095\189\183\017\171\182\039\247\125\055\240\130\188\238\201\185\207\010\116\052\144\057\049\138\003\047\003\192\043\127\010\120\016\184\007\152",
        "\007\102\012\152\162\129\220\216\034\176\019\088\086\000\188\013\092\035\175\059\027\120\189\012\248\026\184\088\086\133\215\207\155\192\101\114\189\092\128\057",
        "\042\254\231\105\224\175\082\016\156\115\069\035\151\227\121\206\185\247\156\093\217\047\243\156\145\227\165\206\185\129\115\174\031\225\090\061\057\222\038\215",
        "\218\036\199\125\037\159\057\226\156\219\017\232\244\148\145\151\056\218\211\128\151\128\005\160\043\008\091\177\251\043\114\124\043\240\101\123\101\254\049\098",
        "\118\127\237\059\003\071\251\142\138\156\252\223\012\068\103\059\128\087\128\109\171\057\236\188\036\109\127\000\216\037\039\154\081\246\052\245\064\057\184\079",
        "\131\176\113\033\098\180\230\163\171\157\114\092\145\247\191\144\050\070\039\136\196\102\068\119\023\002\143\137\078\059\163\000\224\159\158\251\087\251\144\145",
        "\088\191\043\177\185\118\146\115\017\001\240\231\188\000\056\071\249\133\223\128\095\075\138\157\014\184\075\034\170\094\056\183\188\224\034\003\137\118\230\084",
        "\133\208\162\156\016\007\231\205\193\086\224\140\010\242\149\045\018\249\248\235\044\007\243\008\245\153\009\104\219\139\230\150\151\044\183\014\245\146\204\104",
        "\162\088\170\207\188\192\209\100\018\199\030\165\184\110\110\069\102\129\205\074\249\039\074\158\196\141\148\101\149\017\059\009\086\054\175\178\242\188\083\094",
        "\002\190\047\154\219\106\078\024\224\197\160\148\107\173\252\176\073\108\177\159\115\023\248\038\034\000\254\156\139\192\047\042\015\216\006\156\093\082\083\202",
        "\128\087\129\127\149\079\040\005\192\039\020\207\000\095\042\111\062\048\018\130\102\042\228\219\161\156\029\192\135\196\171\223\251\251\255\088\174\239\075\028",
        "\243\192\233\202\082\232\080\121\026\248\029\216\183\090\120\156\151\032\125\028\184\029\248\074\064\200\013\133\161\254\245\066\048\231\131\042\012\140\229\099",
        "\014\004\186\219\021\100\203\126\076\003\199\128\059\128\031\198\001\064\167\250\159\203\005\158\146\052\188\075\228\029\162\049\067\194\061\098\138\186\050\223",
        "\195\242\132\102\027\108\058\189\114\127\082\032\251\114\196\173\065\233\166\007\124\007\060\011\092\001\028\082\185\213\216\197\056\093\195\152\150\112\106\218",
        "\144\047\200\196\238\119\085\129\236\102\134\219\138\189\013\044\028\250\115\061\036\138\213\197\184\249\192\249\246\129\031\197\230\175\171\024\167\111\178\035",
        "\023\180\046\190\032\247\060\112\239\006\148\163\181\242\015\001\215\042\083\226\070\152\139\091\043\138\028\103\067\198\106\156\061\040\152\227\172\148\164\047",
        "\089\039\008\094\249\075\082\130\088\044\176\229\121\073\221\104\109\165\054\112\075\210\047\249\243\129\055\164\124\220\027\051\171\247\249\207\148\040\125\015",
        "\240\025\017\182\036\155\072\077\244\001\196\018\067\054\132\223\064\241\057\077\111\149\144\122\032\191\247\097\248\020\195\106\235\110\081\126\039\070\082\218",
        "\084\110\168\007\225\015\134\187\088\247\049\220\215\237\040\048\194\240\214\151\011\058\082\005\120\024\184\129\033\095\040\026\073\043\165\009\170\130\155\153",
        "\041\155\061\035\017\210\094\009\015\183\075\001\015\224\111\009\049\063\098\088\191\127\089\074\027\025\241\246\023\146\000\144\138\155\089\244\004\159\203\169",
        "\204\184\099\193\223\052\138\154\104\129\155\169\051\228\126\201\060\025\049\204\172\005\000\086\185\153\089\112\116\017\205\096\050\000\106\193\205\076\158\202",
        "\071\002\160\054\220\204\038\002\080\043\110\102\221\000\088\139\007\105\133\155\153\090\042\229\134\134\231\179\192\205\180\176\105\084\009\055\212\034\055\211",
        "\066\022\030\157\027\234\176\201\205\236\024\048\061\149\114\067\173\115\051\083\075\052\110\168\117\110\102\234\017\149\027\010\246\185\153\169\071\116\110\104",
        "\093\184\153\169\037\042\055\180\014\220\204\228\121\022\021\114\067\045\115\051\083\075\020\110\104\029\184\153\022\050\226\040\220\208\186\112\051\083\075\020",
        "\110\104\093\184\153\022\254\141\042\010\055\084\219\123\203\220\204\212\035\042\055\212\139\053\110\166\005\123\095\041\055\212\034\055\211\130\221\079\198\013",
        "\181\196\205\076\045\149\113\067\045\114\051\173\132\159\107\043\053\194\150\100\173\184\153\022\050\180\024\225\098\109\184\153\077\004\064\131\096\158\155\153",
        "\188\088\084\001\049\203\052\055\147\196\253\067\171\164\038\090\226\102\154\233\031\090\037\057\215\002\055\211\092\255\208\084\244\244\170\185\153\102\251\135",
        "\182\161\115\174\105\142\106\211\001\048\207\081\109\122\231\092\048\206\081\109\066\223\208\162\240\049\053\071\181\085\125\067\045\114\084\091\211\055\084\043",
        "\220\010\071\181\021\125\067\195\146\135\037\142\234\073\134\027\050\173\232\027\106\157\163\218\216\190\161\214\057\170\125\026\220\055\180\014\253\067\027\223",
        "\055\084\175\086\203\028\213\070\247\013\245\098\153\163\218\170\190\161\004\055\109\045\076\110\092\223\080\084\169\193\042\071\181\177\125\067\245\003\099\153",
        "\163\218\200\190\161\117\232\031\218\232\190\161\214\251\135\250\255\032\109\116\223\208\048\036\180\196\081\109\085\223\080\013\132\021\142\106\171\251\134\234",
        "\064\034\053\071\181\053\125\067\195\012\094\207\053\021\071\181\213\125\067\067\243\105\154\163\218\228\175\052\175\005\071\181\233\223\041\111\158\163\218\150",
        "\111\212\054\203\081\109\011\000\097\116\164\037\105\255\208\182\001\000\198\250\135\182\017\128\162\076\058\089\255\208\041\218\045\201\026\182\182\037\010\170",
        "\069\178\050\145\009\000\237\149\255\000\163\075\104\179\175\226\170\220\000\000\000\000\073\069\078\068\174\066\096\130"
    }),
    Recorder = table.concat({
        "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096\008\006\000\000\000\226\152\119\056\000\000\009\185\073\068\065",
        "\084\120\218\237\157\123\140\092\117\021\199\063\247\206\108\161\182\208\098\149\024\077\019\076\067\033\150\248\032\090\181\136\026\049\152\002\145\167\082\031",
        "\127\040\242\143\065\107\138\018\107\076\020\021\168\017\173\018\149\104\048\033\064\106\121\004\020\077\068\139\018\067\004\148\016\043\164\176\226\035\077\040",
        "\070\169\182\052\219\013\043\221\185\115\252\227\158\147\030\047\247\206\222\153\249\221\221\153\205\239\036\055\051\059\051\247\247\056\223\223\239\188\127\119",
        "\019\017\033\210\194\081\026\089\016\001\136\000\068\138\000\068\000\034\069\000\034\000\145\034\000\017\128\072\017\128\008\064\164\008\064\004\032\082\004\032",
        "\002\016\041\002\016\001\136\020\001\088\212\212\014\208\070\050\162\115\147\197\012\064\170\151\000\217\008\239\238\020\232\234\053\146\148\244\153\148\079\117",
        "\197\103\133\207\086\140\216\188\166\129\217\018\081\219\029\231\029\208\114\140\095\011\092\000\156\169\239\095\049\066\162\072\128\067\192\223\128\071\128\159",
        "\002\127\042\153\195\088\237\000\027\248\073\192\151\128\015\001\199\142\137\158\235\002\063\001\190\010\060\049\106\032\212\001\160\013\116\128\139\129\031\002",
        "\171\244\243\142\174\250\100\004\021\177\184\203\118\249\127\129\045\192\015\070\009\132\185\000\048\230\111\001\182\059\198\183\070\216\250\041\163\142\003\226",
        "\155\192\085\110\110\141\240\181\174\037\214\011\000\091\037\023\232\022\206\180\225\113\245\029\204\098\107\003\155\129\239\054\176\019\140\063\153\227\097\183",
        "\023\016\085\000\152\137\249\026\096\015\112\220\034\113\220\196\045\164\245\192\238\002\195\134\101\190\049\115\169\050\127\122\080\079\216\026\187\070\077\204",
        "\110\195\204\151\194\069\131\162\033\081\230\108\015\216\095\203\181\179\013\120\026\248\139\234\155\227\122\233\201\178\029\096\206\203\026\096\210\201\251\144",
        "\050\223\059\071\085\250\036\211\073\165\013\128\111\011\234\076\224\119\067\138\034\211\037\203\129\155\129\075\010\223\239\000\062\090\213\071\218\099\087\092",
        "\002\076\232\096\067\049\063\211\043\213\129\183\181\237\023\129\231\245\154\113\192\180\221\130\200\002\003\032\192\071\134\012\167\024\243\215\000\015\042\207",
        "\102\221\002\203\128\077\042\202\179\050\126\183\123\196\080\222\025\048\214\227\087\059\192\051\192\111\128\135\129\199\129\253\192\097\253\110\025\240\074\096",
        "\029\112\006\240\030\224\228\130\168\026\118\071\152\071\191\193\045\140\164\015\113\100\202\182\003\108\004\110\209\049\119\116\209\082\024\231\241\192\063\202",
        "\133\175\136\191\018\125\109\137\200\095\037\167\076\134\163\142\123\255\128\136\092\042\034\203\011\253\246\186\150\136\200\057\034\114\111\069\155\131\080\087",
        "\095\015\137\200\170\194\220\231\186\082\247\219\205\174\173\078\069\031\034\034\167\184\123\255\175\189\042\000\078\016\145\131\037\013\013\202\252\189\034\242",
        "\129\066\095\045\017\105\235\171\077\042\209\247\169\126\215\046\220\115\182\136\060\030\000\132\090\204\041\185\090\250\218\022\145\155\220\002\205\006\237\163",
        "\073\203\198\028\182\187\128\055\235\107\234\148\110\166\191\201\156\076\022\039\063\059\206\219\110\233\181\011\120\043\112\163\083\106\243\021\118\110\107\127",
        "\171\085\124\094\238\198\151\014\035\011\155\244\060\183\003\031\004\014\232\223\221\030\076\171\010\107\136\083\222\045\013\041\092\001\124\182\142\163\019\200",
        "\116\053\101\251\118\224\033\213\143\029\103\068\048\074\000\120\230\027\147\210\018\183\223\175\236\162\047\208\170\152\156\041\203\137\066\251\077\197\117\076",
        "\089\119\116\197\255\086\119\064\070\152\100\086\112\000\108\096\247\040\115\218\148\039\068\090\133\149\013\176\018\056\193\121\166\029\007\070\113\071\204\058",
        "\016\190\227\196\067\072\242\187\235\122\224\038\103\150\183\066\202\181\208\206\205\179\192\039\156\253\046\021\049\166\037\026\097\061\015\120\003\240\042\093",
        "\109\255\006\158\004\126\009\220\001\076\185\208\136\148\236\180\171\084\036\156\238\196\084\008\190\116\116\065\236\080\083\051\107\196\041\012\104\005\153\085",
        "\114\145\179\020\170\172\136\243\069\100\079\141\054\247\138\200\101\110\108\073\069\123\111\233\097\141\244\107\005\217\184\223\036\034\127\214\223\204\054\101",
        "\105\133\002\192\152\255\096\129\049\101\204\218\230\238\155\213\123\051\237\167\171\239\059\133\073\223\236\076\212\034\008\198\176\029\125\048\171\138\057\214",
        "\246\069\034\114\120\008\230\047\152\025\122\067\133\247\108\098\103\027\176\085\183\119\087\183\122\203\041\187\196\153\170\166\063\102\129\143\001\183\086\004",
        "\005\069\239\187\097\064\189\086\236\247\027\192\221\026\219\201\002\139\233\070\068\144\109\251\103\069\100\105\137\087\105\043\255\092\253\221\145\001\156\187",
        "\023\245\245\147\021\059\204\250\123\172\166\147\230\251\095\227\218\185\214\173\250\110\032\111\187\241\029\096\022\206\046\013\164\249\208\108\162\223\031\003",
        "\124\219\197\071\146\001\148\098\023\184\142\188\000\032\043\180\097\138\247\103\117\051\081\142\086\169\178\125\181\154\154\217\128\099\092\112\051\244\161\018",
        "\071\202\192\184\080\003\106\131\154\112\102\081\173\084\038\081\104\199\024\254\072\205\121\249\049\222\015\252\029\120\074\003\106\173\249\076\060\013\219\145",
        "\183\211\159\040\049\021\237\253\133\001\146\031\022\173\124\127\097\231\249\247\147\026\218\078\251\232\235\120\221\001\043\088\128\060\119\008\164\019\224\008",
        "\240\175\002\211\019\039\042\094\207\240\249\100\019\011\167\234\078\040\203\083\028\000\254\051\068\054\142\113\004\000\242\220\231\225\010\249\187\002\056\049",
        "\096\110\097\101\143\246\102\122\140\099\046\043\040\025\103\000\234\076\048\100\123\139\166\170\059\212\068\094\166\153\172\050\154\082\209\064\160\109\062\165",
        "\225\138\178\246\142\113\227\232\007\116\025\103\000\132\188\076\177\040\022\196\057\096\079\185\088\255\048\230\174\144\215\124\030\160\060\133\248\114\053\083",
        "\007\217\085\099\009\128\175\148\094\087\210\166\077\236\231\001\038\105\030\239\125\037\102\168\245\121\050\121\077\078\151\049\169\220\011\041\075\055\084\132",
        "\167\019\141\106\254\211\217\243\131\050\127\134\188\062\181\104\134\154\158\121\091\201\119\115\137\156\115\212\178\058\157\188\042\099\062\179\108\065\000\176",
        "\054\206\118\113\121\047\134\082\181\076\190\192\224\085\104\179\186\226\191\014\236\115\177\250\162\120\058\111\000\145\050\073\094\072\181\027\184\083\219\158",
        "\157\047\016\066\001\096\133\092\103\149\180\107\049\250\091\244\154\232\099\130\150\124\089\162\030\235\053\037\204\055\167\107\157\238\194\126\203\086\150\234",
        "\239\039\128\207\001\183\107\127\048\015\007\058\066\137\032\099\230\230\010\198\090\008\226\050\224\054\157\172\165\250\050\094\090\154\104\073\121\075\063\238",
        "\114\222\116\049\201\099\000\092\225\148\126\063\059\160\235\174\105\242\179\015\159\113\109\055\091\198\030\048\033\099\081\209\119\247\136\088\090\251\159\018",
        "\145\231\106\180\057\037\034\087\187\182\146\146\026\029\068\100\173\136\204\184\188\194\048\249\000\235\107\163\136\236\031\151\132\140\007\224\073\045\166\106",
        "\149\048\044\113\131\056\081\068\062\175\073\156\253\142\121\007\069\228\015\034\242\053\017\121\109\201\216\252\223\150\140\249\117\159\181\066\115\049\199\218",
        "\093\035\034\127\028\016\132\005\041\204\050\006\220\168\237\076\204\081\224\100\215\074\093\197\167\184\074\053\122\100\215\124\219\091\007\040\212\170\195\028",
        "\003\097\185\136\236\116\125\116\071\025\000\191\082\174\116\140\042\043\251\179\021\220\235\187\116\014\230\111\210\241\117\250\028\103\221\202\056\255\217\151",
        "\251\044\141\092\176\202\056\083\132\223\002\174\228\232\113\209\178\242\146\142\179\241\083\023\241\180\239\186\037\070\131\153\137\155\128\157\012\158\228\169",
        "\171\160\173\126\233\043\228\085\028\211\250\119\103\148\172\160\178\096\153\129\176\221\129\210\174\232\211\151\036\074\197\056\125\101\221\086\224\199\142\065",
        "\077\122\189\254\104\211\061\228\037\048\079\019\232\140\089\218\080\004\051\113\076\223\066\158\045\219\224\086\181\149\251\021\019\242\254\042\158\015\232\000",
        "\167\145\215\011\109\115\059\039\009\176\096\234\144\213\033\237\038\047\081\188\207\057\158\018\026\128\041\242\195\206\195\070\010\109\171\174\087\016\110\037",
        "\175\249\023\202\011\115\253\149\057\192\222\008\124\015\120\012\120\031\225\242\182\211\026\126\168\059\079\043\056\126\030\056\151\252\196\101\107\024\167\173",
        "\215\017\165\251\129\247\018\166\218\172\088\078\242\040\240\011\242\028\238\036\112\016\120\065\191\059\150\060\069\184\086\099\059\027\129\119\184\251\067\142",
        "\103\082\061\104\161\191\003\026\254\209\007\151\003\223\087\239\217\143\077\220\002\121\157\246\245\146\088\088\187\071\104\225\097\005\032\068\076\196\051\047",
        "\213\029\177\094\063\155\209\221\054\165\127\047\083\000\150\085\172\190\016\165\135\038\006\031\229\232\097\238\206\000\247\183\129\031\145\151\082\222\065\094",
        "\184\059\171\159\139\003\250\133\065\118\192\105\028\077\180\055\117\072\175\087\173\101\215\077\052\180\149\099\043\117\163\234\148\016\135\244\086\171\085\118",
        "\070\097\007\252\074\251\073\202\196\084\218\035\110\179\071\227\248\077\196\067\082\167\096\139\007\051\186\206\180\052\069\221\004\243\119\107\140\105\216\249",
        "\153\114\222\167\017\225\029\186\226\143\168\152\253\120\191\058\192\007\184\078\037\127\210\072\139\121\044\086\106\216\164\180\131\116\103\001\015\016\238\124",
        "\129\151\239\171\021\148\189\206\210\146\126\172\032\175\164\062\237\172\025\089\036\204\191\046\048\243\041\136\203\125\202\252\100\046\229\094\247\097\029\215",
        "\107\172\092\008\124\064\097\158\200\063\187\097\039\240\097\154\061\222\084\251\001\081\117\030\087\099\171\100\179\218\189\019\005\037\058\202\207\140\243\161",
        "\004\116\229\127\145\242\003\031\011\066\253\062\176\105\061\112\173\154\167\227\068\191\007\174\086\139\100\100\152\223\015\000\020\228\229\187\128\075\213\081",
        "\058\137\188\090\173\095\215\190\169\085\015\121\014\250\025\245\156\239\082\107\004\198\248\145\101\069\235\200\223\180\138\193\106\113\154\164\067\192\115\061",
        "\022\208\216\002\224\039\147\208\220\019\167\066\081\171\160\132\089\044\000\080\016\057\163\248\204\184\186\001\182\005\165\118\160\201\198\255\008\058\164\189",
        "\026\041\002\016\001\136\020\001\136\000\068\138\000\068\000\034\069\000\034\000\145\034\000\017\128\072\017\128\008\064\164\008\064\004\032\082\004\032\002\016",
        "\041\002\176\056\233\127\122\110\112\177\039\067\153\118\000\000\000\000\073\069\078\068\174\066\096\130"
    }),
}
    local function loadIconAssets()
        local assets = {}
        if type(writefile) ~= "function" or type(getcustomasset) ~= "function" then
            return assets
        end
        local embeddedSealPath = "sjn7_seal.png"
        local okEmbedded = pcall(writefile, embeddedSealPath, decodeBase64(SEAL_BASE64))
        if okEmbedded then
            local okAsset, embeddedAsset = pcall(getcustomasset, embeddedSealPath)
            if okAsset and embeddedAsset then
                assets.Seal = embeddedAsset
            end
        end
        -- Keep the external file as a fallback for older executor workspaces.
        local sealPaths = { "Seal2.png", "C:/Users/manu/Downloads/Seal2.png" }
        for _, sealPath in ipairs(sealPaths) do
            local okSeal, sealAsset = pcall(getcustomasset, sealPath)
            if not assets.Seal and okSeal and sealAsset then
                assets.Seal = sealAsset
                break
            end
        end
        for kind, png in pairs(ICON_PNGS) do
            if assets[kind] then
                continue
            end
            local path = "duels_icon_" .. kind:lower() .. ".png"
            if pcall(writefile, path, png) then
                local ok, asset = pcall(getcustomasset, path)
                if ok and asset then
                    assets[kind] = asset
                end
            end
        end
        return assets
    end
    local iconAssets = loadIconAssets()
    if uiState.logoImage and iconAssets.Seal then
        uiState.logoImage.Image = iconAssets.Seal
    end
        local builders = {}
        builders.Home = function(c, p)
        shape(c, p, 8, 1, 2, 2)             shape(c, p, 6, 3, 6, 2)
        shape(c, p, 4, 5, 10, 2)
        shape(c, p, 1, 7, 16, 2)            shape(c, p, 3, 9, 4, 8)             shape(c, p, 11, 9, 4, 8)            shape(c, p, 7, 9, 4, 3)         end
        builders.Blacklist = function(c, p)
        shape(c, p, 2, 2, 14, 14, true, true)
        shape(c, p, 1, 8, 16, 2, false, false, -45)
    end
        builders.Combat = function(c, p)
        shape(c, p, 4, 4, 10, 10, true, true)
        shape(c, p, 8, 0, 2, 4)           shape(c, p, 8, 14, 2, 4)          shape(c, p, 0, 8, 4, 2)           shape(c, p, 14, 8, 4, 2)          shape(c, p, 7, 7, 4, 4, true)     end
        builders.Visuals = function(c, p)
        shape(c, p, 2, 5, 14, 8, true, true)
        shape(c, p, 6, 6, 6, 6, true)
    end
    builders.Game = builders.Visuals
        builders.Split = function(c, p)
        shape(c, p, 3, 4, 12, 12, true, true)
        shape(c, p, 8, 6, 2, 5)           shape(c, p, 8, 9, 4, 2)           shape(c, p, 7, 0, 4, 2)       end
        builders.Settings = function(c, p)
        shape(c, p, 0, 2, 18, 2)
        shape(c, p, 0, 8, 18, 2)
        shape(c, p, 0, 14, 18, 2)
        shape(c, p, 10, 0, 6, 6, true)
        shape(c, p, 3, 6, 6, 6, true)
        shape(c, p, 11, 12, 6, 6, true)
    end
    builders.Recorder = function(c, p)
        shape(c, p, 0, 3, 12, 12, true, true)
        shape(c, p, 3, 6, 6, 6, true)
        shape(c, p, 12, 6, 2, 6)
        shape(c, p, 14, 4, 3, 10)
    end
    local function decorateTab(tab, kind)
        local displayNames = {
            Combat = "Aim",
            Split = "Split Second",
            Recorder = "Recorde",
        }
        local text = displayNames[kind] or tab.Text
        local font = tab.FontFace
        local textSize = 13
        local textW = FontKit.measure(
            text, textSize, font, Vector2.new(200, 30)
        ).X
        local startX = ICON_X
                        tab.Text = ""
        local label = Instance.new("TextLabel")
        label.Name = "Label"
        label.BackgroundTransparency = 1
        label.AnchorPoint = Vector2.new(0, 0.5)
        label.Position = UDim2.new(0, startX + ICON + GAP, 0.5, 0)
        label.Size = UDim2.fromOffset(textW + 4, 20)
        label.FontFace = font
        label.TextSize = textSize
        label.Text = text
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.ZIndex = 4
        label.Active = false
        label.Parent = tab
        table.insert(uiState.sidebarFade, label)
        local container = Instance.new("Frame")
        container.Name = "Icon"
        container.BackgroundTransparency = 1
        container.AnchorPoint = Vector2.new(0, 0.5)
        container.Position = UDim2.new(0, startX, 0.5, 0)
        container.Size = UDim2.fromOffset(ICON, ICON)
        container.ZIndex = 4
        container.Active = false
        container.Parent = tab
        local parts = {}
        local asset = iconAssets[kind]
        if asset then
            local image = Instance.new("ImageLabel")
            image.Name = "Image"
            image.BackgroundTransparency = 1
            image.Size = UDim2.fromScale(1, 1)
            image.Image = asset
            image.ScaleType = Enum.ScaleType.Fit
            image.ZIndex = 4
            image.Active = false
            image.Parent = container
            table.insert(parts, { image, "ImageColor3" })
        else
            builders[kind](container, parts)
        end
                local function recolor()
            local color = tab.TextColor3
            label.TextColor3 = color
            for _, part in ipairs(parts) do
                part[1][part[2]] = color
            end
        end
        tab:GetPropertyChangedSignal("TextColor3"):Connect(recolor)
        recolor()
    end
    decorateTab(uiState.homeTab, "Home")
    decorateTab(mainTab, "Combat")
    decorateTab(uiState.visualsTab, "Visuals")
    decorateTab(gameTab, "Game")
    decorateTab(splitTab, "Split")
    decorateTab(uiState.blacklistTab, "Blacklist")
    decorateTab(uiState.recTab, "Recorder")
    decorateTab(settingsTab, "Settings")
end
do
    local SB_EXP, SB_COL = uiState.sidebarW, uiState.sidebarColW
    local SLIDE = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local FADE_OUT = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local FADE_IN = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.12)
        local separator = Instance.new("Frame")
    separator.Name = "Separator"
    separator.AnchorPoint = Vector2.new(1, 0)
    separator.Position = UDim2.new(1, 0, 0, 8)
    separator.Size = UDim2.new(0, 1, 1, -16)
    separator.BackgroundColor3 = COLORS.border
    separator.BorderSizePixel = 0
    separator.ZIndex = 3
    separator.Parent = tabsRow
    onRepaint(function()
        separator.BackgroundColor3 = COLORS.border
    end)
    uiState.version = "v6.9.3"
        local toggle = Instance.new("TextButton")
    toggle.Name = "SidebarToggle"
            toggle.AnchorPoint = Vector2.new(0.5, 0.5)
    toggle.Position = UDim2.new(0, tabsRow.Size.X.Offset, 0, 62)
    toggle.Size = UDim2.fromOffset(20, 28)
    toggle.BackgroundColor3 = COLORS.panel
    toggle.BackgroundTransparency = 1
    toggle.BorderSizePixel = 0
    toggle.AutoButtonColor = false
    toggle.Text = ""
    toggle.ZIndex = 7
    toggle.Parent = frame
    local function syncToggle()
        toggle.Position = UDim2.new(0, tabsRow.Size.X.Offset, 0, 62)
    end
    tabsRow:GetPropertyChangedSignal("Size"):Connect(syncToggle)
    toggle.Visible = tabsRow.Visible
    tabsRow:GetPropertyChangedSignal("Visible"):Connect(function()
        toggle.Visible = tabsRow.Visible
    end)
    addPressEffect(toggle)
                        local ARROW_SIZE = 12     local ARROW_SPIN = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    local ARROW_NUDGE = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local ARROW_PNG = table.concat({
        "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096\008\006\000\000\000\226\152\119\056\000\000\006\160\073\068\065",
        "\084\120\218\237\157\077\104\092\085\020\199\127\239\205\012\234\194\040\234\042\021\044\136\182\186\232\066\023\018\044\138\090\197\069\045\181\186\115\147\170",
        "\232\074\087\090\161\059\021\065\082\092\040\034\130\136\117\227\070\236\166\041\126\080\091\252\040\041\138\197\133\152\069\091\065\107\005\065\020\178\208\066",
        "\230\205\184\152\123\152\147\151\151\164\153\119\238\188\251\222\220\011\067\073\051\031\153\223\255\158\115\191\206\057\055\233\247\251\196\086\093\107\071\004",
        "\164\064\226\030\210\122\238\017\005\240\216\018\007\063\091\227\247\045\039\130\087\023\145\076\168\011\074\085\015\223\002\204\000\183\058\232\103\129\239\128",
        "\095\010\158\027\045\192\160\181\092\175\191\030\120\021\120\002\152\202\061\231\063\224\019\224\032\112\065\189\038\090\128\065\135\235\002\219\129\121\224\102",
        "\247\255\153\114\053\137\003\014\240\039\240\040\176\224\203\018\038\073\000\233\197\211\192\041\096\043\176\236\068\073\114\207\237\059\161\058\192\223\192\029",
        "\192\111\238\121\166\034\164\019\212\243\051\224\022\224\075\007\095\000\039\107\012\208\029\039\208\117\192\091\078\148\036\090\192\232\110\231\054\224\184\179",
        "\128\076\185\153\141\090\207\129\223\001\252\100\237\138\210\008\255\178\005\120\192\007\179\052\194\191\236\182\205\215\124\184\201\240\103\128\147\006\240\189",
        "\177\106\055\028\254\103\110\142\095\022\126\031\056\031\045\160\026\248\178\087\116\066\137\017\005\088\007\254\078\005\191\087\018\126\215\049\058\009\252\192",
        "\250\123\071\019\061\013\149\057\251\110\224\099\224\074\007\191\076\007\147\215\095\002\238\004\022\125\044\196\218\013\131\127\196\253\108\001\063\113\239\251",
        "\056\240\179\175\173\136\180\097\240\219\134\061\191\011\236\003\142\169\247\141\131\112\206\122\165\135\010\252\190\017\252\037\224\097\006\027\118\050\182\016",
        "\005\088\217\243\187\192\172\243\249\022\240\179\028\252\019\190\225\215\085\000\113\059\179\192\007\012\183\146\203\194\111\041\248\011\074\100\162\000\171\221",
        "\142\192\023\151\097\001\255\031\005\095\062\135\040\192\234\121\254\243\010\126\254\048\125\084\248\127\000\247\040\248\221\113\125\169\180\102\240\095\004\222",
        "\116\224\044\225\239\098\176\213\060\086\248\117\016\032\201\193\159\083\171\083\075\248\139\085\192\015\093\000\057\155\205\195\111\025\193\063\095\053\252\144",
        "\087\194\026\254\235\192\075\070\240\187\238\059\047\002\015\002\023\213\231\016\005\088\013\127\206\245\126\107\248\187\156\251\241\022\110\082\087\023\148\168",
        "\109\128\198\195\015\077\000\029\042\248\134\130\223\054\130\127\026\184\063\036\248\033\185\032\153\082\102\110\142\063\171\192\097\000\127\193\045\178\150\066",
        "\130\031\138\005\200\074\182\167\224\047\079\002\252\016\004\072\221\062\078\150\131\223\049\130\127\074\193\079\067\131\095\181\000\002\191\013\124\164\220\078",
        "\089\248\098\061\243\110\170\185\132\231\008\231\058\142\001\026\254\017\006\007\042\203\070\240\059\014\254\062\247\115\176\240\171\178\128\113\193\239\134\014",
        "\191\010\001\004\072\199\024\126\087\189\167\192\079\066\135\063\110\001\004\254\020\240\185\131\111\233\243\015\003\143\213\009\254\056\199\000\153\254\077\049",
        "\136\217\153\049\154\231\139\245\028\006\246\171\014\085\011\248\227\018\192\023\252\110\001\252\062\158\147\234\234\230\130\116\062\150\053\252\054\240\118\157",
        "\225\251\022\064\224\111\001\190\246\000\255\016\240\156\251\156\090\194\247\041\128\172\058\183\003\223\000\183\027\192\239\231\224\031\096\024\048\085\219\248",
        "\074\031\177\161\178\177\118\045\131\128\214\173\070\240\179\002\248\089\157\225\251\178\000\153\110\190\198\202\076\196\050\240\123\238\061\014\054\009\190\015",
        "\011\016\248\211\192\057\224\010\202\069\047\232\158\127\192\245\254\198\192\247\097\001\242\126\059\129\171\040\151\218\041\175\109\044\124\159\235\128\109\037",
        "\103\038\242\218\075\192\011\192\059\084\024\185\080\215\089\144\069\082\115\151\065\108\062\120\072\146\110\178\000\231\074\066\147\113\227\106\006\153\237\086",
        "\155\118\141\023\064\246\096\190\117\192\146\018\110\072\054\212\018\108\119\078\027\047\064\011\248\149\065\220\126\090\210\111\231\207\014\246\096\115\094\220",
        "\232\133\152\064\155\006\126\004\110\160\124\170\104\079\185\179\039\025\108\192\073\158\064\180\128\053\096\093\004\030\193\038\026\065\111\182\089\030\222\055",
        "\118\016\022\087\116\026\187\144\144\084\141\011\150\225\043\141\020\000\181\130\093\000\238\195\038\034\045\201\137\240\044\054\059\172\141\020\000\005\231\012",
        "\118\049\153\058\138\238\093\086\134\048\070\001\214\017\097\209\088\132\162\032\222\078\221\022\108\227\058\148\207\139\112\193\072\132\124\024\251\050\229\035",
        "\169\027\041\128\136\208\114\034\220\237\254\045\155\028\145\040\033\231\128\087\176\073\097\170\245\058\096\163\166\171\023\030\103\080\209\106\098\015\108\170",
        "\136\140\243\145\032\039\150\176\140\109\050\095\035\005\040\018\225\140\145\008\146\221\046\034\100\161\139\080\117\189\032\159\049\067\109\224\125\224\105\002",
        "\014\091\169\058\063\160\168\070\131\069\153\000\177\166\167\088\089\210\032\137\002\020\139\144\098\095\040\035\095\087\034\011\232\059\007\037\000\172\174\211",
        "\243\041\054\071\144\186\178\202\135\202\021\005\035\066\104\053\227\124\133\175\023\229\014\004\017\065\029\090\158\112\190\092\216\060\054\251\254\069\165\205",
        "\130\176\132\016\107\069\200\121\130\136\112\212\147\008\045\202\215\151\107\164\000\121\017\246\098\119\002\038\131\251\110\103\093\083\085\139\016\122\221\080",
        "\157\112\225\035\141\085\231\016\087\146\079\022\122\189\160\158\242\213\251\149\037\088\077\081\117\137\227\178\085\118\027\041\000\106\005\043\034\188\103\056",
        "\069\213\117\166\175\161\124\240\064\035\005\208\034\180\128\103\024\198\137\090\088\130\136\240\021\054\101\238\027\053\006\172\250\123\041\062\132\177\170\168",
        "\050\246\114\054\117\043\091\089\020\174\222\161\252\190\191\245\109\027\141\021\064\139\208\114\034\188\140\077\170\082\094\132\155\148\216\209\005\109\224\142",
        "\124\020\245\251\029\120\136\225\209\105\022\045\160\216\018\058\216\030\067\010\236\027\221\192\060\195\112\199\054\090\192\006\238\195\242\036\076\044\033\222",
        "\164\183\137\089\204\033\055\077\181\200\029\150\051\230\120\147\222\008\150\048\139\093\125\233\120\147\222\038\045\161\168\126\068\207\064\128\120\147\222\101",
        "\182\124\005\021\140\124\119\188\073\111\068\017\246\098\115\002\150\070\001\070\019\225\040\229\143\033\227\077\122\037\069\144\179\224\108\132\065\052\222\164",
        "\103\032\130\148\177\220\195\230\106\136\198\155\244\060\076\081\245\033\204\122\081\120\242\059\175\055\233\077\202\149\230\122\138\042\199\144\127\049\140\142",
        "\232\230\030\146\026\251\047\195\155\244\188\132\177\076\146\000\218\029\045\000\119\049\136\142\016\216\250\145\000\095\056\107\057\198\048\130\194\188\077\146",
        "\011\202\119\060\001\186\003\184\215\205\243\083\224\044\131\076\255\239\213\150\132\183\131\153\073\021\064\091\255\090\061\059\097\012\209\115\147\044\128\022",
        "\034\045\216\126\024\075\136\074\020\160\226\246\063\167\036\159\145\036\003\194\139\000\000\000\000\073\069\078\068\174\066\096\130"
    })
    local arrowAsset = nil
    if type(writefile) == "function" and type(getcustomasset) == "function" then
        if pcall(writefile, "duels_icon_arrow.png", ARROW_PNG) then
            local ok, asset = pcall(getcustomasset, "duels_icon_arrow.png")
            if ok and asset then
                arrowAsset = asset
            end
        end
    end
        local arrowHolder = Instance.new("Frame")
    arrowHolder.Name = "ArrowHolder"
    arrowHolder.AnchorPoint = Vector2.new(0.5, 0.5)
    arrowHolder.Position = UDim2.fromScale(0.5, 0.5)
    arrowHolder.Size = UDim2.fromOffset(ARROW_SIZE, ARROW_SIZE)
    arrowHolder.BackgroundTransparency = 1
    arrowHolder.BorderSizePixel = 0
    arrowHolder.Active = false
    arrowHolder.ZIndex = 5
    arrowHolder:SetAttribute("NoTheme", true)
    arrowHolder.Parent = toggle
    local arrowScale = Instance.new("UIScale")
    arrowScale.Parent = arrowHolder
            local arrowInner = Instance.new("Frame")
    arrowInner.Name = "Inner"
    arrowInner.Size = UDim2.fromScale(1, 1)
    arrowInner.BackgroundTransparency = 1
    arrowInner.BorderSizePixel = 0
    arrowInner.Active = false
    arrowInner.ZIndex = 5
    arrowInner:SetAttribute("NoTheme", true)
    arrowInner.Parent = arrowHolder
    local arrowParts = {}
    if arrowAsset then
        local image = Instance.new("ImageLabel")
        image.Name = "Arrow"
        image.BackgroundTransparency = 1
        image.Size = UDim2.fromScale(1, 1)
        image.Image = arrowAsset
        image.ScaleType = Enum.ScaleType.Fit
        image.ZIndex = 5
        image.Active = false
        image:SetAttribute("NoTheme", true)
        image.Parent = arrowInner
        table.insert(arrowParts, { image, "ImageColor3" })
    else
                local function arm(rotation, yOffset)
            local bar = Instance.new("Frame")
            bar.AnchorPoint = Vector2.new(0.5, 0.5)
            bar.Position = UDim2.new(0.5, 0, 0.5, yOffset)
            bar.Size = UDim2.fromOffset(6, 2)
            bar.Rotation = rotation
            bar.BorderSizePixel = 0
            bar.Active = false
            bar.ZIndex = 5
            bar:SetAttribute("NoTheme", true)
            bar.Parent = arrowInner
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 2)
            corner.Parent = bar
            table.insert(arrowParts, { bar, "BackgroundColor3" })
        end
                arm(-45, -2)
        arm(45, 2)
    end
    local function paintArrow(color, animate)
        for _, part in ipairs(arrowParts) do
            if animate then
                TweenService:Create(part[1], TWEEN_FAST, { [part[2]] = color }):Play()
            else
                part[1][part[2]] = color
            end
        end
    end
    paintArrow(COLORS.muted, false)
        toggle.MouseEnter:Connect(function()
        paintArrow(COLORS.text, true)
        TweenService:Create(arrowScale, ARROW_SPIN, { Scale = 1.12 }):Play()
        TweenService:Create(arrowInner, ARROW_NUDGE, {
            Position = UDim2.fromOffset(-1, 0),
        }):Play()
    end)
    toggle.MouseLeave:Connect(function()
        paintArrow(COLORS.muted, true)
        TweenService:Create(arrowScale, ARROW_SPIN, { Scale = 1 }):Play()
        TweenService:Create(arrowInner, ARROW_NUDGE, {
            Position = UDim2.fromOffset(0, 0),
        }):Play()
    end)
    onRepaint(function()
        paintArrow(COLORS.muted, false)
    end)
        function uiState.setSidebarCollapsed(collapsed, instant)
        collapsed = collapsed and true or false
        uiState.sidebarCollapsed = collapsed
        local sidebarSize = UDim2.new(0, collapsed and SB_COL or SB_EXP, 1, -37 - uiState.statsH)
        local panelSize = UDim2.fromOffset(
            uiState.frameWidth(), frame.Size.Y.Offset
        )
        local arrowRotation = collapsed and 180 or 0
        if instant then
            tabsRow.Size = sidebarSize
            frame.Size = panelSize
            arrowHolder.Rotation = arrowRotation
            for _, item in ipairs(uiState.sidebarFade) do
                item.TextTransparency = collapsed and 1 or 0
            end
            return
        end
                TweenService:Create(tabsRow, SLIDE, { Size = sidebarSize }):Play()
        TweenService:Create(frame, SLIDE, { Size = panelSize }):Play()
        TweenService:Create(arrowHolder, ARROW_SPIN, { Rotation = arrowRotation }):Play()
                        for _, item in ipairs(uiState.sidebarFade) do
            TweenService:Create(item, collapsed and FADE_OUT or FADE_IN, {
                TextTransparency = collapsed and 1 or 0,
            }):Play()
        end
        saveBlacklist()
    end
    toggle.Activated:Connect(function()
        uiState.setSidebarCollapsed(not uiState.sidebarCollapsed)
    end)
        uiState.setSidebarCollapsed(uiState.sidebarCollapsed, true)
end
local mainPage = Instance.new("ScrollingFrame")
mainPage.Name = "MainPage"
mainPage.Position = UDim2.fromOffset(0, 0)
mainPage.Size = UDim2.new(1, 0, 1, -8)
mainPage.BackgroundTransparency = 1
mainPage.BorderSizePixel = 0
mainPage.ZIndex = 3
mainPage.ScrollingDirection = Enum.ScrollingDirection.Y
mainPage.CanvasSize = UDim2.new(0, 0, 0, 0)
mainPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
mainPage.ScrollBarThickness = 3
mainPage.ScrollBarImageColor3 = COLORS.accent
mainPage.ScrollBarImageTransparency = 0.3
mainPage.Parent = uiState.content
onRepaint(function()
    mainPage.ScrollBarImageColor3 = COLORS.accent
end)
local mainPageLayout = Instance.new("UIListLayout")
mainPageLayout.SortOrder = Enum.SortOrder.LayoutOrder
mainPageLayout.Padding = UDim.new(0, 4)
mainPageLayout.Parent = mainPage
local mainPagePadding = Instance.new("UIPadding")
mainPagePadding.PaddingTop = UDim.new(0, 8)
mainPagePadding.PaddingLeft = UDim.new(0, 12)
mainPagePadding.PaddingRight = UDim.new(0, 12) mainPagePadding.PaddingBottom = UDim.new(0, 8)
mainPagePadding.Parent = mainPage
local settingsPage = Instance.new("ScrollingFrame")
settingsPage.Name = "SettingsPage"
settingsPage.Position = UDim2.fromOffset(0, 0)
settingsPage.Size = UDim2.new(1, 0, 1, -8)
settingsPage.BackgroundTransparency = 1
settingsPage.BorderSizePixel = 0
settingsPage.Visible = false
settingsPage.ZIndex = 3
settingsPage.ScrollingDirection = Enum.ScrollingDirection.Y
settingsPage.CanvasSize = UDim2.new(0, 0, 0, 0)
settingsPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
settingsPage.ScrollBarThickness = 3
settingsPage.ScrollBarImageColor3 = COLORS.accent
settingsPage.ScrollBarImageTransparency = 0.3
settingsPage.Parent = uiState.content
onRepaint(function()
    settingsPage.ScrollBarImageColor3 = COLORS.accent
end)
local settingsPageLayout = Instance.new("UIListLayout")
settingsPageLayout.SortOrder = Enum.SortOrder.LayoutOrder
settingsPageLayout.Padding = UDim.new(0, 4)
settingsPageLayout.Parent = settingsPage
local settingsPagePadding = Instance.new("UIPadding")
settingsPagePadding.PaddingTop = UDim.new(0, 8)
settingsPagePadding.PaddingLeft = UDim.new(0, 12)
settingsPagePadding.PaddingRight = UDim.new(0, 12) settingsPagePadding.Parent = settingsPage
do
    local visualsPage = Instance.new("ScrollingFrame")
    visualsPage.Name = "VisualsPage"
    visualsPage.Position = UDim2.fromOffset(0, 0)
    visualsPage.Size = UDim2.new(1, 0, 1, -8)
    visualsPage.BackgroundTransparency = 1
    visualsPage.BorderSizePixel = 0
    visualsPage.Visible = false
    visualsPage.ZIndex = 3
    visualsPage.ScrollingDirection = Enum.ScrollingDirection.Y
    visualsPage.CanvasSize = UDim2.new(0, 0, 0, 0)
    visualsPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
    visualsPage.ScrollBarThickness = 3
    visualsPage.ScrollBarImageColor3 = COLORS.accent
    visualsPage.ScrollBarImageTransparency = 0.3
    visualsPage.Parent = uiState.content
    onRepaint(function()
        visualsPage.ScrollBarImageColor3 = COLORS.accent
    end)
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 4)
    layout.Parent = visualsPage
    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 8)
    padding.PaddingLeft = UDim.new(0, 12)
    padding.PaddingRight = UDim.new(0, 12)     padding.PaddingBottom = UDim.new(0, 8)
    padding.Parent = visualsPage
    uiState.visualsPage = visualsPage
end
do
    local function makePage(name)
        local page = Instance.new("ScrollingFrame")
        page.Name = name
        page.Position = UDim2.fromOffset(0, 0)
        page.Size = UDim2.new(1, 0, 1, -8)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.Visible = false
        page.ZIndex = 3
        page.ScrollingDirection = Enum.ScrollingDirection.Y
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.ScrollBarThickness = 3
        page.ScrollBarImageColor3 = COLORS.accent
        page.ScrollBarImageTransparency = 0.3
        page.Parent = uiState.content
        onRepaint(function()
            page.ScrollBarImageColor3 = COLORS.accent
        end)
        local layout = Instance.new("UIListLayout")
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Padding = UDim.new(0, 4)
        layout.Parent = page
        local padding = Instance.new("UIPadding")
        padding.PaddingTop = UDim.new(0, 8)
        padding.PaddingLeft = UDim.new(0, 12)
        padding.PaddingRight = UDim.new(0, 12)
        padding.PaddingBottom = UDim.new(0, 8)
        padding.Parent = page
        return page
    end
    uiState.homePage = makePage("HomePage")
    uiState.blacklistPage = makePage("BlacklistPage")
    uiState.recPage = makePage("RecorderPage")
    uiState.gamePage = makePage("GamePage")
        uiState.homePage.Visible = true
    mainPage.Visible = false
end
local groups = {}
do
local function createGroup(name, order, initiallyOpen, parent)
    local container = Instance.new("Frame")
    container.Name = name .. "Group"
    container.LayoutOrder = order
    container.Size = UDim2.new(1, 0, 0, 0)
    container.AutomaticSize = Enum.AutomaticSize.Y
    container.BackgroundColor3 = COLORS.row
    container.BackgroundTransparency = 0     container.BorderSizePixel = 0
    container.ZIndex = 3
    container.Parent = parent or settingsPage
    addCorner(container, 6)
    addDepth(container)
        local containerPad = Instance.new("UIPadding")
    containerPad.PaddingTop = UDim.new(0, 4)
    containerPad.PaddingBottom = UDim.new(0, 4)
    containerPad.PaddingLeft = UDim.new(0, 4)
    containerPad.PaddingRight = UDim.new(0, 4)
    containerPad.Parent = container
    onRepaint(function()
        container.BackgroundColor3 = COLORS.row
    end)
    local containerLayout = Instance.new("UIListLayout")
    containerLayout.SortOrder = Enum.SortOrder.LayoutOrder
    containerLayout.Padding = UDim.new(0, 4)
    containerLayout.Parent = container
        local header = Instance.new("TextButton")
    header.Name = "GroupHeader"
    header.LayoutOrder = 0
    header.Size = UDim2.new(1, 0, 0, 30)
    header.BackgroundColor3 = COLORS.row
    header.BorderSizePixel = 0
    header.AutoButtonColor = false
    header.Text = ""
    header.ZIndex = 3
    header.Parent = container
    header.BackgroundTransparency = 1     addCorner(header, 6)
        header.MouseEnter:Connect(function()
        TweenService:Create(container, TWEEN_FAST, { BackgroundColor3 = COLORS.rowHover }):Play()
    end)
    header.MouseLeave:Connect(function()
        TweenService:Create(container, TWEEN_FAST, { BackgroundColor3 = COLORS.row }):Play()
    end)
    addPressEffect(header)
    local headerLabel = Instance.new("TextLabel")
    headerLabel.Size = UDim2.new(1, -40, 1, 0)
    headerLabel.Position = UDim2.fromOffset(16, 0)
    headerLabel.BackgroundTransparency = 1
    headerLabel.FontFace = FontKit.Bold
    headerLabel.TextSize = 14
    headerLabel.TextColor3 = COLORS.text
    headerLabel.TextXAlignment = Enum.TextXAlignment.Left
    headerLabel.Text = name
    headerLabel.ZIndex = 4
    headerLabel.Parent = header
        local accentBar = Instance.new("Frame")
    accentBar.Name = "Accent"
    accentBar.AnchorPoint = Vector2.new(0, 0.5)
    accentBar.Position = UDim2.new(0, 7, 0.5, 0)
    accentBar.Size = UDim2.fromOffset(3, 14)
    accentBar.BackgroundColor3 = COLORS.section
    accentBar.BorderSizePixel = 0
    accentBar.ZIndex = 4
    accentBar.Parent = header
    addCorner(accentBar, 2)
            local isOpen = initiallyOpen and true or false
    local ACCENT_SPRING = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    local function accentTargets(open)
        return {
            Size = open and UDim2.fromOffset(3, 20) or UDim2.fromOffset(3, 8),
            BackgroundColor3 = open and COLORS.section or COLORS.muted,
        }
    end
    local function setIndicator(open, instant)
        isOpen = open
        local labelPos = UDim2.fromOffset(open and 20 or 16, 0)
        if instant then
            for k, v in pairs(accentTargets(open)) do
                accentBar[k] = v
            end
            headerLabel.Position = labelPos
            return
        end
        TweenService:Create(accentBar, ACCENT_SPRING, accentTargets(open)):Play()
        TweenService:Create(headerLabel, TWEEN_FAST, { Position = labelPos }):Play()
    end
    setIndicator(isOpen, true)
        local content = Instance.new("Frame")
    content.Name = "GroupContent"
    content.LayoutOrder = 1
    content.Size = UDim2.new(1, 0, 0, 0)
    content.AutomaticSize = Enum.AutomaticSize.Y
    content.BackgroundTransparency = 1
    content.Visible = initiallyOpen and true or false
    content.ZIndex = 3
    content.Parent = container
    local contentLayout = Instance.new("UIListLayout")
    contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
    contentLayout.Padding = UDim.new(0, 4)
    contentLayout.Parent = content
        local contentPad = Instance.new("UIPadding")
    contentPad.PaddingLeft = UDim.new(0, 0)
    contentPad.PaddingRight = UDim.new(0, 0)
    contentPad.Parent = content
    onRepaint(function()
        header.BackgroundColor3 = COLORS.row
        headerLabel.TextColor3 = COLORS.text
        accentBar.BackgroundColor3 = isOpen and COLORS.section or COLORS.muted
    end)
            local function applyPad(open)
        local pad = UDim.new(0, open and 4 or 0)
        containerPad.PaddingTop = pad
        containerPad.PaddingBottom = pad
        containerPad.PaddingLeft = pad
        containerPad.PaddingRight = pad
    end
    applyPad(content.Visible)
    header.Activated:Connect(function()
        content.Visible = not content.Visible
        setIndicator(content.Visible)
        applyPad(content.Visible)
    end)
    -- search: pozwala wyszukiwarce rozwinac zwinieta grupe
    uiState.groupOpeners = uiState.groupOpeners or setmetatable({}, { __mode = "k" })
    uiState.groupOpeners[content] = function(open)
        open = open and true or false
        if content.Visible ~= open then
            content.Visible = open
            setIndicator(open)
            applyPad(open)
        end
    end
    return content
end
uiState.createGroup = createGroup
groups.blacklist = uiState.blacklistPage groups.config = createGroup("Configuration", 0, false)
groups.theme = createGroup("Theme", 1, false)
uiState.visualsGroups = {}
uiState.visualsGroups.players =
    createGroup("Players", 1, true, uiState.visualsPage)
uiState.visualsGroups.game =
    createGroup("Game", 2, true, uiState.visualsPage)
uiState.gameGroups = {}
uiState.gameGroups.maze = createGroup("Maze", 1, true, uiState.gamePage)
uiState.gameGroups.noMansLand = createGroup("No Man's Land", 2, true, uiState.gamePage)
uiState.gameGroups.yard = createGroup("Yard", 3, true, uiState.gamePage)
uiState.gameGroups.thePit = createGroup("The Pit", 4, true, uiState.gamePage)
uiState.gameGroups.other = createGroup("Other", 5, false, uiState.gamePage)
uiState.combatGroups = {}
uiState.combatGroups.main = uiState.homePage
uiState.combatGroups.pvp = mainPage
groups.colors = createGroup("Highlight Colors", 2, false)
groups.hlConfig = createGroup("Highlight Configuration", 3, false)
function uiState.buildThemePicker(parent)
    local row = Instance.new("Frame")
    row.Name = "ThemeRow"
    row.LayoutOrder = 1
    local columns = 6
    local rowCount = math.ceil(#uiState.themeOrder / columns)
    row.Size = UDim2.new(1, 0, 0, 36 + rowCount * 38)
    row.BackgroundColor3 = COLORS.row
    row.BorderSizePixel = 0
    row.ZIndex = 3
    row.Parent = parent
    addCorner(row, 6)
    addDepth(row)
    addStroke(row, 0.3)
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(0.5, -10, 0, 22)
    title.Position = UDim2.fromOffset(12, 6)
    title.BackgroundTransparency = 1
    title.FontFace = FontKit.Medium
    title.TextSize = 14
    title.TextColor3 = COLORS.text
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = "UI theme"
    title.ZIndex = 4
    title.Parent = row
    local current = Instance.new("TextLabel")
    current.AnchorPoint = Vector2.new(1, 0)
    current.Size = UDim2.new(0.5, -10, 0, 22)
    current.Position = UDim2.new(1, -12, 0, 6)
    current.BackgroundTransparency = 1
    current.FontFace = FontKit.SemiBold
    current.TextSize = 13
    current.TextColor3 = COLORS.muted
    current.TextXAlignment = Enum.TextXAlignment.Right
    current.Text = uiState.themeName
    current.ZIndex = 4
    current.Parent = row
    local swatches = {}
    local function refresh()
        current.Text = uiState.themeName
        for name, swatch in pairs(swatches) do
            local ring = swatch:FindFirstChildOfClass("UIStroke")
            if ring then
                ring.Color = COLORS.text
                ring.Transparency = (name == uiState.themeName) and 0 or 1
            end
        end
    end
    for index, name in ipairs(uiState.themeOrder) do
        local swatch = Instance.new("TextButton")
        swatch.Name = "Theme_" .. name
        swatch.AutoButtonColor = false
        swatch.Text = ""
        local col = (index - 1) % columns
        local line = math.floor((index - 1) / columns)
        swatch.Size = UDim2.fromOffset(28, 28)
        swatch.Position = UDim2.fromOffset(12 + col * 42, 34 + line * 38)
        swatch.BackgroundColor3 = uiState.themes[name].accent
        swatch.BorderSizePixel = 0
        swatch.ZIndex = 4
        swatch:SetAttribute("NoTheme", true)         swatch.Parent = row
        addCorner(swatch, 14, true)
        addPressEffect(swatch)
        local ring = Instance.new("UIStroke")
        ring.Thickness = 2
        ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        ring.Transparency = 1
        ring.Parent = swatch
        local palette = uiState.themes[name]
        if name ~= "Custom" and palette.toggle ~= palette.accent then
            swatch.BackgroundColor3 = Color3.new(1, 1, 1)
            local stripes = Instance.new("UIGradient")
            stripes.Rotation = 45
            stripes.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.00, palette.accent),
                ColorSequenceKeypoint.new(0.36, palette.accent),
                ColorSequenceKeypoint.new(0.37, palette.toggle),
                ColorSequenceKeypoint.new(0.63, palette.toggle),
                ColorSequenceKeypoint.new(0.64, palette.slider),
                ColorSequenceKeypoint.new(1.00, palette.slider),
            })
            stripes.Parent = swatch
        end
        if name == "Custom" then
                        swatch.BackgroundColor3 = Color3.new(1, 1, 1)
            local rainbow = Instance.new("UIGradient")
            rainbow.Rotation = 45
            rainbow.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 60, 60)),
                ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 200, 60)),
                ColorSequenceKeypoint.new(0.40, Color3.fromRGB(90, 230, 90)),
                ColorSequenceKeypoint.new(0.60, Color3.fromRGB(60, 200, 220)),
                ColorSequenceKeypoint.new(0.80, Color3.fromRGB(110, 110, 255)),
                ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 80, 200)),
            })
            rainbow.Parent = swatch
            local dot = Instance.new("Frame")
            dot.AnchorPoint = Vector2.new(0.5, 0.5)
            dot.Position = UDim2.fromScale(0.5, 0.5)
            dot.Size = UDim2.fromOffset(12, 12)
            dot.BackgroundColor3 = uiState.themes.Custom.accent
            dot.BorderSizePixel = 0
            dot.ZIndex = 5
            dot.Active = false
            dot:SetAttribute("NoTheme", true)
            dot.Parent = swatch
            addCorner(dot, 6, true)
            uiState.customThemeDot = dot
            local dotStroke = Instance.new("UIStroke")
            dotStroke.Color = Color3.fromRGB(255, 255, 255)
            dotStroke.Thickness = 1.5
            dotStroke.Parent = dot
        end
        swatch.Activated:Connect(function()
            if name ~= "Custom" then
                if uiState.closeRgbPicker then
                    uiState.closeRgbPicker()
                end
                uiState.applyTheme(name)
                saveBlacklist()
                return
            end
                                    if uiState.themeName ~= "Custom" then
                uiState.applyTheme("Custom")
                saveBlacklist()
            end
            local lastApply, pending, scheduled = 0, nil, false
            local function applyColor(color)
                uiState.customThemeColor = color
                uiState.themes.Custom = uiState.buildCustomTheme(color)
                if uiState.customThemeDot then
                    uiState.customThemeDot.BackgroundColor3 = uiState.themes.Custom.accent
                end
                uiState.applyTheme("Custom", true)
                lastApply = os.clock()
            end
            uiState.openRgbPicker(uiState.themes.Custom.accent, swatch, function(color, final)
                if final then
                    pending = nil
                    applyColor(color)
                    saveBlacklist()
                elseif os.clock() - lastApply >= 0.06 then
                    applyColor(color)
                else
                    pending = color
                    if not scheduled then
                        scheduled = true
                        task.delay(0.06, function()
                            scheduled = false
                            if pending then
                                local queued = pending
                                pending = nil
                                applyColor(queued)
                            end
                        end)
                    end
                end
            end)
        end)
        uiState.attachTooltip(swatch, name == "Custom" and "Custom (RGB)" or name)
        swatches[name] = swatch
    end
    onRepaint(function()
        row.BackgroundColor3 = COLORS.row
        title.TextColor3 = COLORS.text
        current.TextColor3 = COLORS.muted
        refresh()
    end)
    refresh()
end
do
    local Stats = game:GetService("Stats")

    ----------------------------------------------------------------
    -- SEKCJE: maly naglowek (kropka + NAPIS + linia) dla list toggli
    -- uzycie: uiState.makeSection(parent, "Nazwa", LayoutOrder)
    ----------------------------------------------------------------
    function uiState.makeSection(parent, text, order)
        local holder = Instance.new("Frame")
        holder.Name = "Section_" .. text
        holder.LayoutOrder = order
        holder.Size = UDim2.new(1, 0, 0, 24)
        holder.BackgroundTransparency = 1
        holder.BorderSizePixel = 0
        holder.ZIndex = 3
        holder.Parent = parent

        local dot = Instance.new("Frame")
        dot.AnchorPoint = Vector2.new(0, 0.5)
        dot.Position = UDim2.new(0, 4, 0.5, 2)
        dot.Size = UDim2.fromOffset(3, 10)
        dot.BorderSizePixel = 0
        dot.ZIndex = 4
        dot.Parent = holder
        addCorner(dot, 2)

        local upper = string.upper(text)
        local textW = FontKit.measure(upper, 11, FontKit.Bold, Vector2.new(300, 20)).X

        local label = Instance.new("TextLabel")
        label.AnchorPoint = Vector2.new(0, 0.5)
        label.Position = UDim2.new(0, 14, 0.5, 2)
        label.Size = UDim2.fromOffset(textW + 4, 16)
        label.BackgroundTransparency = 1
        label.FontFace = FontKit.Bold
        label.TextSize = 11
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Text = upper
        label.ZIndex = 4
        label.Parent = holder

        local line = Instance.new("Frame")
        line.AnchorPoint = Vector2.new(0, 0.5)
        line.Position = UDim2.new(0, 14 + textW + 12, 0.5, 2)
        line.Size = UDim2.new(1, -(14 + textW + 12 + 4), 0, 1)
        line.BorderSizePixel = 0
        line.ZIndex = 4
        line.Parent = holder

        local function repaint()
            dot.BackgroundColor3 = COLORS.accent
            label.TextColor3 = COLORS.muted
            line.BackgroundColor3 = COLORS.border
        end
        repaint()
        onRepaint(repaint)
        return holder
    end

    -- sekcje na stronie Main (LayoutOrder toggli: 11-12, 21-23)
    uiState.makeSection(uiState.homePage, "Automation", 10)
    uiState.makeSection(uiState.homePage, "Protection", 20)

end
uiState.buildThemePicker(groups.theme)
end
local splitPage = Instance.new("Frame")
splitPage.Name = "SplitPage"
splitPage.Position = UDim2.fromOffset(0, 0)
splitPage.Size = UDim2.new(1, 0, 1, -8)
splitPage.BackgroundTransparency = 1
splitPage.Visible = false
splitPage.ZIndex = 3
splitPage.Parent = uiState.content
local splitPageLayout = Instance.new("UIListLayout")
splitPageLayout.SortOrder = Enum.SortOrder.LayoutOrder
splitPageLayout.Padding = UDim.new(0, 4)
splitPageLayout.Parent = splitPage
local splitPagePadding = Instance.new("UIPadding")
splitPagePadding.PaddingTop = UDim.new(0, 8)
splitPagePadding.PaddingLeft = UDim.new(0, 12)
splitPagePadding.PaddingRight = UDim.new(0, 12)
splitPagePadding.Parent = splitPage
local function repaintTabs()
    local tabTween = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    for index, pair in ipairs({
        { uiState.homeTab, "Main" },
        { mainTab, "Combat" },
        { uiState.visualsTab, "Visuals" },
        { gameTab, "Game" },
        { splitTab, "Split" },
        { uiState.blacklistTab, "Blacklist" },
        { uiState.recTab, "Recorder" },
        { settingsTab, "Settings" },
    }) do
        local button, tabName = pair[1], pair[2]
        local isActive = activeTab == tabName
        TweenService:Create(button, tabTween, {
            BackgroundColor3 = COLORS.accent,
            BackgroundTransparency = 1,             TextColor3 = isActive and uiState.tabActiveText or COLORS.muted,
        }):Play()
        if isActive and uiState.movePill then
            uiState.movePill(index - 1)         end
    end
end
onRepaint(repaintTabs)
uiState.tabSlide = {
    offset = 0.12,       time = 0.30,         stagger = 0.01,     maxDelay = 0.3,      tweens = {},
    moved = {},          clipped = {},        runId = 0,
}
function uiState.slideWrap(child)
    local parent = child.Parent
    if parent and parent.Name == "SlideHolder" then
        return child
    end
    local holder = Instance.new("Frame")
    holder.Name = "SlideHolder"
    holder.BackgroundTransparency = 1
    holder.BorderSizePixel = 0
    holder.Active = false
    holder.LayoutOrder = child.LayoutOrder
    holder.Size = UDim2.new(child.Size.X.Scale, child.Size.X.Offset, 0, 0)
    holder.AutomaticSize = Enum.AutomaticSize.Y
    holder.ZIndex = child.ZIndex
    holder.Visible = child.Visible
    holder.Parent = parent
    child.Position = UDim2.fromOffset(0, 0)
    child.Parent = holder
        child:GetPropertyChangedSignal("Visible"):Connect(function()
        holder.Visible = child.Visible
    end)
    return child
end
function uiState.resetTabSlide()
    local slide = uiState.tabSlide
    slide.runId += 1
    for _, tween in ipairs(slide.tweens) do
        tween:Cancel()
    end
    table.clear(slide.tweens)
    for element in pairs(slide.moved) do
        if element.Parent then
            element.Position = UDim2.fromOffset(0, 0)
        end
    end
    table.clear(slide.moved)
    for container in pairs(slide.clipped) do
        if container.Parent then
            container.ClipsDescendants = false
        end
    end
    table.clear(slide.clipped)
end
function uiState.collectSlideItems(page)
    local holders = {}
    for _, child in ipairs(page:GetChildren()) do
        if child:IsA("GuiObject") then
                        local element = child.Name == "SlideHolder"
                and child:FindFirstChildWhichIsA("GuiObject")
                or uiState.slideWrap(child)
            if element then
                table.insert(holders, element)
            end
        end
    end
    table.sort(holders, function(a, b)
        return a.Parent.LayoutOrder < b.Parent.LayoutOrder
    end)
    local items = {}
    for _, element in ipairs(holders) do
        if element.Visible then
            local content = element:FindFirstChild("GroupContent")
                        local header = content and element:FindFirstChild("GroupHeader", true)
            if content and header and content.Visible then
                                uiState.slideWrap(header)
                table.insert(items, { element = header, clip = element })
                local rows = {}
                for _, child in ipairs(content:GetChildren()) do
                    if child:IsA("GuiObject") then
                        local row = child.Name == "SlideHolder"
                            and child:FindFirstChildWhichIsA("GuiObject")
                            or uiState.slideWrap(child)
                        if row then
                            table.insert(rows, row)
                        end
                    end
                end
                table.sort(rows, function(a, b)
                    return a.Parent.LayoutOrder < b.Parent.LayoutOrder
                end)
                for _, row in ipairs(rows) do
                    if row.Visible then
                        table.insert(items, { element = row, clip = element })
                    end
                end
            else
                table.insert(items, { element = element })
            end
        end
    end
    return items
end
uiState.tabAnimStyle = "fade"
do
    local FADE_TIME = 0.45
    local overlay, overlayTween
    function uiState.fadeTabPage(page)
        uiState.resetTabSlide()
        if page:IsA("ScrollingFrame") then
            page.CanvasPosition = Vector2.new(0, 0)
        end
        if not overlay or not overlay.Parent then
            overlay = Instance.new("Frame")
            overlay.Name = "TabFade"
            overlay.Size = UDim2.fromScale(1, 1)
            overlay.BorderSizePixel = 0
            overlay.Active = false
            overlay.ZIndex = 100
            overlay.Parent = uiState.content
            addCorner(overlay, 10)
        end
        if overlayTween then
            overlayTween:Cancel()
        end
        overlay.BackgroundColor3 = COLORS.panel
        overlay.BackgroundTransparency = 0
        overlay.Visible = true
        overlayTween = TweenService:Create(
            overlay,
            TweenInfo.new(FADE_TIME, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
            { BackgroundTransparency = 1 }
        )
        local thisTween = overlayTween
        thisTween.Completed:Connect(function(state)
            if state == Enum.PlaybackState.Completed and overlayTween == thisTween then
                overlay.Visible = false
            end
        end)
        thisTween:Play()
    end
end
function uiState.animateTabPage(page)
    if uiState.tabAnimStyle == "fade" then
        uiState.fadeTabPage(page)
        return
    end
    local slide = uiState.tabSlide
    uiState.resetTabSlide()
    if page:IsA("ScrollingFrame") then
                page.CanvasPosition = Vector2.new(0, 0)
    else
                page.ClipsDescendants = true
    end
    local items = uiState.collectSlideItems(page)
    local runId = slide.runId
    local lastDelay = 0
    for index, item in ipairs(items) do
        local element = item.element
        local delay = math.min((index - 1) * slide.stagger, slide.maxDelay)
        lastDelay = math.max(lastDelay, delay)
        slide.moved[element] = true
                element.Position = UDim2.new(slide.offset, 0, 0, 0)
        if item.clip then
            item.clip.ClipsDescendants = true
            slide.clipped[item.clip] = true
        end
        local tween = TweenService:Create(
            element,
            TweenInfo.new(
                slide.time,
                Enum.EasingStyle.Quint,
                Enum.EasingDirection.Out,
                0,
                false,
                delay
            ),
            { Position = UDim2.fromOffset(0, 0) }
        )
        table.insert(slide.tweens, tween)
        tween.Completed:Connect(function(state)
            if state == Enum.PlaybackState.Completed then
                slide.moved[element] = nil
            end
        end)
        tween:Play()
    end
        task.delay(lastDelay + slide.time + 0.1, function()
        if slide.runId ~= runId then
            return
        end
        for container in pairs(slide.clipped) do
            if container.Parent then
                container.ClipsDescendants = false
            end
        end
        table.clear(slide.clipped)
    end)
end
local function setTab(name, force)
        local changed = force or name ~= activeTab
    local tabSwitched = name ~= activeTab
    activeTab = name
            if tabSwitched and uiState.closeHlWindow then
        uiState.closeHlWindow()
    end
    if tabSwitched and uiState.closeAimWindow then
        uiState.closeAimWindow()
    end
        if changed and uiState.closeDropdown then
        uiState.closeDropdown()
    end
    uiState.homePage.Visible = name == "Main"
    mainPage.Visible = name == "Combat"
    uiState.blacklistPage.Visible = name == "Blacklist"
    uiState.visualsPage.Visible = name == "Visuals"
    uiState.gamePage.Visible = name == "Game"
    settingsPage.Visible = name == "Settings"
    uiState.recPage.Visible = name == "Recorder"
    splitPage.Visible = name == "Split"
    repaintTabs()
            if changed then
        local pages = {
            Main = uiState.homePage,
            Blacklist = uiState.blacklistPage,
            Combat = mainPage,
            Visuals = uiState.visualsPage,
            Game = uiState.gamePage,
            Split = splitPage,
            Settings = settingsPage,
            Recorder = uiState.recPage,
        }
        local page = pages[name]
        if page then
            uiState.animateTabPage(page)
        end
    end
end
uiState.homeTab.Activated:Connect(function()
    setTab("Main")
end)
uiState.blacklistTab.Activated:Connect(function()
    setTab("Blacklist")
end)
mainTab.Activated:Connect(function()
    setTab("Combat")
end)
uiState.visualsTab.Activated:Connect(function()
    setTab("Visuals")
end)
gameTab.Activated:Connect(function()
    setTab("Game")
end)
settingsTab.Activated:Connect(function()
    setTab("Settings")
end)
uiState.recTab.Activated:Connect(function()
    setTab("Recorder")
end)
splitTab.Activated:Connect(function()
    setTab("Split")
end)
do
    local compact = false
                local ICON_DANGER = Color3.fromRGB(255, 125, 135)
    local function makeIconButton(name, xOffset)
        local button = Instance.new("TextButton")
        button.Name = name
        button.AnchorPoint = Vector2.new(0.5, 0.5)
        button.Position = UDim2.new(1, xOffset, 0.5, 0)
        button.Size = UDim2.fromOffset(24, 24)
        button.BackgroundColor3 = COLORS.rowHover
        button.BackgroundTransparency = 1
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Text = ""
        button.ZIndex = 5
        button.Parent = titleBar
        addCorner(button, 12, true)         addPressEffect(button)
        onRepaint(function()
            button.BackgroundColor3 = COLORS.rowHover
        end)
        return button
    end
    local function makeBar(parent, width, height, rotation)
        local bar = Instance.new("Frame")
        bar.AnchorPoint = Vector2.new(0.5, 0.5)
        bar.Position = UDim2.fromScale(0.5, 0.5)
        bar.Size = UDim2.fromOffset(width, height)
        bar.Rotation = rotation
        bar.BackgroundColor3 = COLORS.muted
        bar.BorderSizePixel = 0
        bar.Active = false
        bar.ZIndex = 6
        bar.Parent = parent
        bar:SetAttribute("NoTheme", true)
        addCorner(bar, 2)
        return bar
    end
            local function makeHolder(button)
        local holder = Instance.new("Frame")
        holder.AnchorPoint = Vector2.new(0.5, 0.5)
        holder.Position = UDim2.fromScale(0.5, 0.5)
        holder.Size = UDim2.fromScale(1, 1)
        holder.BackgroundTransparency = 1
        holder.BorderSizePixel = 0
        holder.Active = false
        holder.ZIndex = 6
        holder.Parent = button
        local scale = Instance.new("UIScale")
        scale.Parent = holder
        return holder, scale
    end
    local ICON_SPIN = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            local function bindHover(button, bars, holder, scale, hoverColor, hoverRotation)
        local hovered = false
        local function paint(instant)
            local color = hovered and (hoverColor or COLORS.text) or COLORS.muted
            for _, bar in ipairs(bars) do
                if instant then
                    bar.BackgroundColor3 = color
                else
                    TweenService:Create(bar, TWEEN_FAST, { BackgroundColor3 = color }):Play()
                end
            end
        end
        button.MouseEnter:Connect(function()
            hovered = true
            paint(false)
            TweenService:Create(button, TWEEN_FAST, { BackgroundTransparency = 0.35 }):Play()
            TweenService:Create(scale, ICON_SPIN, { Scale = 1.18 }):Play()
            if hoverRotation then
                TweenService:Create(holder, ICON_SPIN, { Rotation = hoverRotation }):Play()
            end
        end)
        button.MouseLeave:Connect(function()
            hovered = false
            paint(false)
            TweenService:Create(button, TWEEN_FAST, { BackgroundTransparency = 1 }):Play()
            TweenService:Create(scale, ICON_SPIN, { Scale = 1 }):Play()
            if hoverRotation then
                TweenService:Create(holder, ICON_SPIN, { Rotation = 0 }):Play()
            end
        end)
        onRepaint(function()
            paint(true)
        end)
    end
            local chevron = makeIconButton("CompactButton", -50)
    local minHolder, minScale = makeHolder(chevron)
    local minBar = makeBar(minHolder, 12, 3, 0)
    local plusH = makeBar(minHolder, 12, 3, 0)
    local plusV = makeBar(minHolder, 12, 3, 90)
    plusH.Visible = false
    plusV.Visible = false
    bindHover(chevron, { minBar, plusH, plusV }, minHolder, minScale)
        function uiState.titleDotCompact(state)
        local compact = state and true or false
        minBar.Visible = not compact
        plusH.Visible = compact
        plusV.Visible = compact
        TweenService:Create(minHolder, ICON_SPIN, { Rotation = compact and 180 or 0 }):Play()
    end
                local closeButton = makeIconButton("CloseButton", -22)
    local closeHolder, closeScale = makeHolder(closeButton)
    local closeA = makeBar(closeHolder, 15, 3, 45)
    local closeB = makeBar(closeHolder, 15, 3, -45)
    bindHover(closeButton, { closeA, closeB }, closeHolder, closeScale, ICON_DANGER, 90)
    closeButton.Activated:Connect(function()
        if uiState.unloadRequest then
            uiState.unloadRequest()
        end
    end)
    uiState.attachTooltip(closeButton, "Unload the script and close the UI.")
                        local COMPACT_TWEEN = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local compactRun = 0
    local function setCompact(state)
        local newState = state and true or false
        if newState == compact then
            return
        end
        compact = newState
        uiState.uiCompact = compact
        compactRun += 1
        local run = compactRun
        if uiState.setAnimatedBgMinimized then
            uiState.setAnimatedBgMinimized(compact)
        end
        uiState.titleDotCompact(compact)
        local target = UDim2.fromOffset(uiState.frameWidth(), compact and 36 or uiState.panelH)
        if compact then
                        if uiState.closeDropdown then
                uiState.closeDropdown()
            end
            if uiState.closeHlWindow then
                uiState.closeHlWindow()
            end
            if uiState.closeAimWindow then
                uiState.closeAimWindow()
            end
            local listFrame = uiState.content:FindFirstChild("PlayerList")
            if listFrame then
                listFrame.Visible = false
            end
        else
            tabsRow.Visible = true
            divider.Visible = true
            uiState.statsBar.Visible = true
            setTab(activeTab, true)
        end
        if compact then
            uiState.statsBar.Visible = false
        end
        frame.ClipsDescendants = true
        local tween = TweenService:Create(frame, COMPACT_TWEEN, { Size = target })
        tween.Completed:Connect(function()
                        if run ~= compactRun then
                return
            end
            frame.ClipsDescendants = false
            if compact then
                tabsRow.Visible = false
                divider.Visible = false
                uiState.homePage.Visible = false
                mainPage.Visible = false
                uiState.blacklistPage.Visible = false
                uiState.visualsPage.Visible = false
                settingsPage.Visible = false
                uiState.recPage.Visible = false
                splitPage.Visible = false
            end
        end)
        tween:Play()
    end
    function uiState.setCompact(state)
        setCompact(state)
    end
    chevron.Activated:Connect(function()
        setCompact(not compact)
    end)
    uiState.attachTooltip(chevron, "Collapse / expand the panel.")
end
do
    local dragging = false
    local dragStart, startPos
    local DOUBLE_CLICK_TIME = 0.35
    local DOUBLE_CLICK_DIST = 8
    local lastClickTime = 0
    local lastClickPos = nil
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
        then
            local now = os.clock()
            local pos = Vector2.new(input.Position.X, input.Position.Y)
            if lastClickPos
                and now - lastClickTime <= DOUBLE_CLICK_TIME
                and (pos - lastClickPos).Magnitude <= DOUBLE_CLICK_DIST
            then
                lastClickTime = 0
                lastClickPos = nil
                dragging = false
                if uiState.setCompact then
                    uiState.setCompact(not uiState.uiCompact)
                end
                return
            end
            lastClickTime = now
            lastClickPos = pos
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                                        uiState.panelX = frame.Position.X.Offset
                    uiState.panelY = frame.Position.Y.Offset
                    saveBlacklist()
                end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging
            and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch)
        then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end
local function createToggle(name, order, initialState, parent, description, compact)
        local trackW, trackH = compact and 28 or 34, compact and 14 or 18
    local knobS, knobPad = compact and 10 or 12, compact and 2 or 3
    local knobOnPos = UDim2.new(1, -(knobS + knobPad), 0.5, 0)
    local knobOffPos = UDim2.new(0, knobPad, 0.5, 0)
    local button = Instance.new("TextButton")
    button.Name = name .. "Toggle"
    button:SetAttribute("UiToggle", true)     button.LayoutOrder = order
    button.Size = UDim2.new(1, 0, 0, compact and 24 or 30)
    button.BackgroundColor3 = COLORS.row
    button.BorderSizePixel = 0
    button.AutoButtonColor = false
    button.Text = ""
    button.ZIndex = 3
    button.Parent = parent or mainPage
    addCorner(button, 6)
    addDepth(button)
    addHover(button)
    addPressEffect(button)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, compact and -44 or -60, 1, 0)
    label.Position = UDim2.fromOffset(compact and 9 or 12, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.FontFace = FontKit.Medium
    label.TextSize = compact and 12 or 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 4
    label.Parent = button
    if description then
        uiState.attachTooltip(button, description)
    end
        local checkbox = Instance.new("Frame")
    checkbox.Name = "Checkbox"
    checkbox.AnchorPoint = Vector2.new(1, 0.5)
    checkbox.Position = UDim2.new(1, compact and -7 or -9, 0.5, 0)
    checkbox.Size = UDim2.fromOffset(trackW, trackH)
    checkbox.BackgroundColor3 = COLORS.switchOff
    checkbox.BorderSizePixel = 0
    checkbox.ZIndex = 4
    checkbox.Parent = button
    addCorner(checkbox, math.floor(trackH / 2), true)
    local checkboxStroke = Instance.new("UIStroke")
    checkboxStroke.Color = COLORS.border
    checkboxStroke.Thickness = 1
    checkboxStroke.Transparency = 0.5
    checkboxStroke.Parent = checkbox
    local checkMark = Instance.new("Frame")     checkMark.Name = "Knob"
    checkMark.AnchorPoint = Vector2.new(0, 0.5)
    checkMark.Position = knobOffPos
    checkMark.Size = UDim2.fromOffset(knobS, knobS)
    checkMark.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    checkMark.BorderSizePixel = 0
    checkMark.ZIndex = 5
    checkMark.Parent = checkbox
    addCorner(checkMark, math.floor(knobS / 2), true)
    local toggleState = initialState and true or false
                    button.Activated:Connect(function()
        local before = toggleState
        task.defer(function()
            if toggleState ~= before then
                uiState.playUiSound(toggleState and "on" or "off")
            else
                uiState.playUiSound("click")
            end
        end)
    end)
    local function update(state, instant)
        toggleState = state and true or false
        local knobPos = state and knobOnPos or knobOffPos
        local trackColor = state and COLORS.toggle or COLORS.switchOff
        if instant then
            checkbox.BackgroundColor3 = trackColor
            checkMark.Position = knobPos
            label.TextColor3 = state and COLORS.text or COLORS.muted
            return
        end
        local slide = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        TweenService:Create(checkbox, TWEEN_FAST, { BackgroundColor3 = trackColor }):Play()
        TweenService:Create(checkMark, slide, { Position = knobPos }):Play()
        label.TextColor3 = state and COLORS.text or COLORS.muted
    end
    onRepaint(function()
        button.BackgroundColor3 = COLORS.row
        checkbox.BackgroundColor3 = toggleState and COLORS.toggle or COLORS.switchOff
        checkboxStroke.Color = COLORS.border
        checkMark.Position = toggleState and knobOnPos or knobOffPos
        label.TextColor3 = toggleState and COLORS.text or COLORS.muted
    end)
    update(initialState, true)
    return button, update
end
function uiState.setToggleLabel(button, text)
    local label = button and button:FindFirstChildOfClass("TextLabel")
    if label then
        label.Text = text
    end
end
uiState.keyBoxes = {}
do
    local KEY_SHORT = {
        LeftShift = "LShift", RightShift = "RShift",
        LeftControl = "LCtrl", RightControl = "RCtrl",
        LeftAlt = "LAlt", RightAlt = "RAlt",
        Backquote = "`", Return = "Enter", Backspace = "Bksp",
        Escape = "Esc", Delete = "Del", Insert = "Ins",
        PageUp = "PgUp", PageDown = "PgDn", CapsLock = "Caps",
        Minus = "-", Equals = "=", LeftBracket = "[", RightBracket = "]",
        BackSlash = "\\", Semicolon = ";", Quote = "'",
        Comma = ",", Period = ".", Slash = "/",
        Zero = "0", One = "1", Two = "2", Three = "3", Four = "4",
        Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9",
    }
        function uiState.keyLabel(bind)
        if not bind then
            return "None"
        end
        local name = bind.Name
        if name == "MouseButton2" then
            return "RMB"
        elseif name == "MouseButton3" then
            return "MMB"
        end
        return KEY_SHORT[name] or name
    end
    function uiState.refreshKeyBoxes()
        local TextService = game:GetService("TextService")
        for field, box in pairs(uiState.keyBoxes) do
            local capturing = uiState.capturing == field
            local armed = uiState.keyBoxArmed == field
            local text = capturing and "..."
                or (armed and "sure?" or uiState.keyLabel(uiState[field]))
            local width = FontKit.measure(
                text, 11, box.FontFace, Vector2.new(200, 20)
            ).X
            box.Text = text
            box.Size = UDim2.fromOffset(math.max(22, width + 12), 20)
            box.TextColor3 = capturing and COLORS.accent
                or (armed and Color3.fromRGB(255, 205, 90) or COLORS.muted)
        end
    end
    function uiState.attachKeyBox(toggleButton, field, title)
        local box = Instance.new("TextButton")
        box.Name = "KeyBox"
        box.AnchorPoint = Vector2.new(1, 0.5)
        box.Position = UDim2.new(1, -49, 0.5, 0)         box.Size = UDim2.fromOffset(22, 20)
        box.BackgroundColor3 = COLORS.panel
        box.BorderSizePixel = 0
        box.AutoButtonColor = false
        box.FontFace = FontKit.SemiBold
        box.TextSize = 12
        box.TextColor3 = COLORS.muted
        box.ZIndex = 5
        box.Parent = toggleButton
        addCorner(box, 5)
        addStroke(box, 0.4)
        addPressEffect(box)
        onRepaint(function()
            box.BackgroundColor3 = COLORS.panel
        end)
                        box.Activated:Connect(function()
            if uiState.capturing == field then
                return
            end
            if uiState.keyBoxArmed ~= field then
                uiState.keyBoxArmed = field
                local armedAt = os.clock()
                uiState.keyBoxArmedAt = armedAt
                uiState.refreshKeyBoxes()
                task.delay(2, function()
                    if uiState.keyBoxArmed == field and uiState.keyBoxArmedAt == armedAt then
                        uiState.keyBoxArmed = nil
                        uiState.refreshKeyBoxes()
                    end
                end)
                return
            end
            uiState.keyBoxArmed = nil
            uiState.capturing = field
            uiState.refreshKeyBoxes()
            if uiState.notify then                 uiState.notify("Press a key to rebind (" .. title .. ")"
                    .. (uiState.clearableKeys[field] and " - Backspace / Del = none" or ""))
            end
        end)
                box.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton2
                and uiState.clearableKeys[field]
                and uiState.capturing ~= field
                and uiState[field] ~= nil
            then
                uiState[field] = nil
                uiState.keyBoxArmed = nil
                saveBlacklist()
                uiState.refreshKeyBoxes()
                if uiState.notify then
                    uiState.notify("Key cleared (" .. title .. ")")
                end
            end
        end)
        uiState.attachTooltip(box,
            "Click twice (the 2nd click within 2 s), then press a new key or RMB / MMB. Esc cancels.")
        uiState.keyBoxes[field] = box
        uiState.refreshKeyBoxes()
        return box
    end
end
local hotkeyButton, updateHotkey =
    createToggle("Aim lock", 5, hotkeyEnabled, uiState.combatGroups.pvp,
        "Toggles the FOV circle with the key in the box. A picked target is always aimed, even outside the circle.")
uiState.attachKeyBox(hotkeyButton, "aimKey", "Aim lock")
local clickButton, updateClick
do
    local aimLabel = hotkeyButton:FindFirstChildOfClass("TextLabel")
    if aimLabel then
        aimLabel.Size = UDim2.new(1, -60, 0, 30)
    end
    hotkeyButton.Size = UDim2.new(1, 0, 0, 62)
    local aimSwitch = hotkeyButton:FindFirstChild("Checkbox")
    if aimSwitch then
        aimSwitch.Position = UDim2.new(1, -9, 0, 15)
    end
    local aimKeyBox = hotkeyButton:FindFirstChild("KeyBox")
    if aimKeyBox then
        aimKeyBox.Position = UDim2.new(1, -49, 0, 15)
    end
    local chipRow = Instance.new("Frame")
    chipRow.Name = "AimChips"
    chipRow.Position = UDim2.fromOffset(12, 33)
    chipRow.Size = UDim2.new(1, -52, 0, 24)
    chipRow.BackgroundTransparency = 1
    chipRow.ZIndex = 4
    chipRow.Parent = hotkeyButton
    local chipLayout = Instance.new("UIListLayout")
    chipLayout.FillDirection = Enum.FillDirection.Horizontal
    chipLayout.SortOrder = Enum.SortOrder.LayoutOrder
    chipLayout.Padding = UDim.new(0, 4)
    chipLayout.Parent = chipRow
    uiState.aimChipRow = chipRow
            local function makeAimChip(name, order, initial, description)
        local button = Instance.new("TextButton")
        button.Name = name .. "Toggle"
        button:SetAttribute("UiToggle", true)
        button.LayoutOrder = order
        button.Size = UDim2.new(0, 0, 1, 0)
        button.AutomaticSize = Enum.AutomaticSize.X
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.FontFace = FontKit.Medium
        button.TextSize = 12
        button.Text = name
        button.ZIndex = 4
        button.Parent = chipRow
        addCorner(button, 6)
        addPressEffect(button)
        local chipPad = Instance.new("UIPadding")
        chipPad.PaddingLeft = UDim.new(0, 10)
        chipPad.PaddingRight = UDim.new(0, 10)
        chipPad.Parent = button
        local chip = { state = initial and true or false }
        local function paint(instant)
            local props = {
                BackgroundColor3 = chip.state and COLORS.toggle or COLORS.panel,
                BackgroundTransparency = chip.state and 0.7 or 0,
                TextColor3 = chip.state and COLORS.text or COLORS.muted,
            }
            if instant then
                for key, value in pairs(props) do
                    button[key] = value
                end
            else
                TweenService:Create(button, TWEEN_FAST, props):Play()
            end
        end
                button.Activated:Connect(function()
            local before = chip.state
            task.defer(function()
                if chip.state ~= before then
                    uiState.playUiSound(chip.state and "on" or "off")
                else
                    uiState.playUiSound("click")
                end
            end)
        end)
        button.MouseEnter:Connect(function()
            if not chip.state then
                TweenService:Create(button, TWEEN_FAST, { BackgroundColor3 = COLORS.rowHover }):Play()
            end
        end)
        button.MouseLeave:Connect(function()
            paint()
        end)
        if description then
            uiState.attachTooltip(button, description)
        end
        onRepaint(function()
            paint(true)
        end)
        paint(true)
        local function update(state, instant)
            chip.state = state and true or false
            paint(instant)
        end
        return button, update
    end
    uiState.aimBehindWall = false
    uiState.threeDClickEnabled = false
    uiState.threeDSilentLerpSpeed = uiState.threeDSilentLerpSpeed or 2.5
    uiState.threeDPredictMs = uiState.threeDPredictMs or 100
    clickButton, updateClick = makeAimChip("Auto Shoot", 1, autoClickEnabled,
        "Clicks every frame while Aim lock has a visible (green) target: Pistol (hand/backpack) or Knife (hand only).")
    uiState.aimBehindWallButton, uiState.aimBehindWallUpdate = makeAimChip(
        "Wall-Check", 2, false,
        "Keeps lock-on aimed at a target behind a wall (red circle). Auto Shoot still won't fire through walls."
    )
    uiState.threeDClickButton, uiState.threeDClickUpdate = makeAimChip(
        "Silent", 3, false,
        "Silent aim: redirects the pistol's existing FireRequest toward the selected FOV target without sending extra shots."
    )
end
do
    local players = uiState.visualsGroups.players
                local masterButton, masterUpdate = createToggle(
        "Enable Highlights", 1, true, players,
        "Master switch for player highlights. Off = no highlights at all (Danger / All are remembered)."
    )
    masterButton.Size = UDim2.new(1, 0, 0, 62)
    local masterLabel = masterButton:FindFirstChildOfClass("TextLabel")
    if masterLabel then
        masterLabel.Size = UDim2.new(1, -60, 0, 30)     end
    local masterSwitch = masterButton:FindFirstChild("Checkbox")
    if masterSwitch then
        masterSwitch.Position = UDim2.new(1, -9, 0, 15)     end
    uiState.hlMasterButton = masterButton
    uiState.hlMasterUpdate = masterUpdate
    uiState.hlMasterOn = true
            uiState.attachKeyBox(masterButton, "hlKey", "Enable Highlights").Position =
        UDim2.new(1, -49, 0, 15)
    local rowFrame = masterButton
    local row = Instance.new("Frame")     row.Name = "Chips"
    row.Position = UDim2.fromOffset(12, 33)
    row.Size = UDim2.new(1, -52, 0, 24)
    row.BackgroundTransparency = 1
    row.ZIndex = 4
    row.Parent = masterButton
    local rowLayout = Instance.new("UIListLayout")
    rowLayout.FillDirection = Enum.FillDirection.Horizontal
    rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
    rowLayout.Padding = UDim.new(0, 4)
    rowLayout.Parent = row
    uiState.hlRow = row
        local pills = {}
    local function paintPill(pill, instant)
        local on = pill.state
        local locked = uiState.hlMasterOn == false
        local props = {
            BackgroundColor3 = on and COLORS.toggle or COLORS.panel,
            BackgroundTransparency = on and 0.7 or 0,
            TextColor3 = on and COLORS.text or COLORS.muted,
            TextTransparency = locked and 0.55 or 0,
        }
        if instant then
            for key, value in pairs(props) do
                pill.button[key] = value
            end
        else
            TweenService:Create(pill.button, TWEEN_FAST, props):Play()
        end
    end
    function uiState.makeHlPill(name, order, initial, description)
        local button = Instance.new("TextButton")
        button.Name = name .. "Toggle"
        button:SetAttribute("UiToggle", true)
        button.LayoutOrder = order
                button.Size = UDim2.new(0, 0, 1, 0)
        button.AutomaticSize = Enum.AutomaticSize.X
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.FontFace = FontKit.Medium
        button.TextSize = 12
        button.Text = name
        button.ZIndex = 4
        button.Parent = row
        addCorner(button, 6)
        addPressEffect(button)
        local chipPad = Instance.new("UIPadding")
        chipPad.PaddingLeft = UDim.new(0, 10)
        chipPad.PaddingRight = UDim.new(0, 10)
        chipPad.Parent = button
        local pill = { button = button, state = initial and true or false }
        table.insert(pills, pill)
                button.Activated:Connect(function()
            local before = pill.state
            task.defer(function()
                if pill.state ~= before then
                    uiState.playUiSound(pill.state and "on" or "off")
                else
                    uiState.playUiSound("click")
                end
            end)
        end)
        button.MouseEnter:Connect(function()
            if not pill.state and uiState.hlMasterOn ~= false then
                TweenService:Create(button, TWEEN_FAST, { BackgroundColor3 = COLORS.rowHover }):Play()
            end
        end)
        button.MouseLeave:Connect(function()
            paintPill(pill)
        end)
        if description then
            uiState.attachTooltip(button, description)
        end
        onRepaint(function()
            paintPill(pill, true)
        end)
        paintPill(pill, true)
        local function update(state, instant)
            pill.state = state and true or false
            paintPill(pill, instant)
        end
        return button, update
    end
        function uiState.hlRepaintPills()
        for _, pill in ipairs(pills) do
            paintPill(pill)
        end
    end
                    ;(function()
        local WIN_W = 176
        local GAP = 8
        local OPEN_INFO = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        local CLOSE_INFO = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        local win = Instance.new("CanvasGroup")         win.Name = "HighlightSettingsWindow"
        win.Size = UDim2.new(0, WIN_W, 0, 0)
        win.AutomaticSize = Enum.AutomaticSize.Y
        win.BackgroundColor3 = COLORS.panel
        win.BorderSizePixel = 0
        win.GroupTransparency = 1
        win.Visible = false
        win.ZIndex = 2
        win.Parent = gui
        addCorner(win, 10)
        addStroke(win, 0.3)
        local winPad = Instance.new("UIPadding")
        winPad.PaddingTop = UDim.new(0, 6)
        winPad.PaddingBottom = UDim.new(0, 6)
        winPad.PaddingLeft = UDim.new(0, 6)
        winPad.PaddingRight = UDim.new(0, 6)
        winPad.Parent = win
        local winLayout = Instance.new("UIListLayout")
        winLayout.SortOrder = Enum.SortOrder.LayoutOrder
        winLayout.Padding = UDim.new(0, 3)
        winLayout.Parent = win
        local winScale = Instance.new("UIScale")         winScale.Scale = 0.94
        winScale.Parent = win
        local title = Instance.new("TextLabel")
        title.Name = "Title"
        title.LayoutOrder = 0
        title.Size = UDim2.new(1, 0, 0, 20)
        title.BackgroundTransparency = 1
        title.FontFace = FontKit.Bold
        title.TextSize = 12
        title.TextColor3 = COLORS.muted
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Text = "Highlight settings"
        title.ZIndex = 4
        title.Parent = win
        local titlePad = Instance.new("UIPadding")
        titlePad.PaddingLeft = UDim.new(0, 4)
        titlePad.Parent = title
        onRepaint(function()
            win.BackgroundColor3 = COLORS.panel
            title.TextColor3 = COLORS.muted
        end)
                local function place()
            if not win.Visible then
                return
            end
            local fPos, fSize = frame.AbsolutePosition, frame.AbsoluteSize
            local view = gui.AbsoluteSize
            local onRight = fPos.X + fSize.X + GAP + WIN_W <= view.X
            win.AnchorPoint = Vector2.new(onRight and 0 or 1, 0)
            local x = onRight and (fPos.X + fSize.X + GAP) or (fPos.X - GAP)
            local y = math.clamp(fPos.Y, 0, math.max(0, view.Y - win.AbsoluteSize.Y))
            win.Position = UDim2.fromOffset(x, y)
        end
        frame:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
        frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
        win:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
        local run = 0
        function uiState.hlWindowSet(open)
            run += 1
            local this = run
            if open then
                win.Visible = true
                place()
                TweenService:Create(win, OPEN_INFO, { GroupTransparency = 0 }):Play()
                TweenService:Create(winScale, OPEN_INFO, { Scale = 1 }):Play()
            elseif win.Visible then
                local tween = TweenService:Create(win, CLOSE_INFO, { GroupTransparency = 1 })
                TweenService:Create(winScale, CLOSE_INFO, { Scale = 0.94 }):Play()
                tween.Completed:Connect(function()
                    if run == this then
                        win.Visible = false
                    end
                end)
                tween:Play()
            end
        end
        uiState.hlSettings = win
    end)()
        local GEAR_PNG = table.concat({
            "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096\008\006\000\000\000\226\152\119\056\000\000\011\167\073\068\065",
            "\084\120\218\237\157\109\140\029\085\025\199\127\051\247\238\214\118\165\196\170\088\090\090\169\049\018\133\015\022\138\109\073\045\066\096\139\006\075\108\240",
            "\083\053\166\253\096\072\036\096\108\210\164\026\063\144\024\234\007\010\068\251\197\096\036\209\208\196\023\140\212\016\074\005\161\034\021\104\161\070\043\072",
            "\090\131\116\075\105\181\248\214\055\182\123\239\125\252\048\207\147\061\123\058\119\247\206\204\153\219\217\219\123\146\201\157\221\123\231\188\252\159\115\158",
            "\247\115\038\018\017\250\229\252\149\184\015\065\159\000\125\002\244\203\249\043\245\105\050\073\098\160\005\116\042\176\034\231\153\086\149\007\023\085\092\008",
            "\071\025\064\047\179\142\011\114\005\024\112\243\129\027\128\023\129\227\083\000\106\223\125\000\088\010\060\003\188\085\101\034\084\149\000\177\002\182\016\248",
            "\061\176\000\024\005\078\119\248\252\044\096\006\048\002\172\208\207\184\138\236\168\202\004\104\000\195\014\248\051\244\234\180\188\171\207\014\003\063\004\106",
            "\085\036\064\085\181\160\150\178\141\157\192\155\192\160\035\132\059\185\090\192\123\128\067\090\071\084\085\097\092\101\033\108\044\227\019\192\203\206\236\143",
            "\166\120\206\006\244\047\096\009\240\247\170\178\159\110\172\128\072\217\092\092\224\249\166\206\230\040\227\115\003\192\127\011\008\224\088\251\030\077\087\002",
            "\216\192\027\014\075\201\243\252\229\030\091\234\180\204\086\013\074\114\182\221\210\190\075\153\068\136\075\006\127\054\176\022\184\034\199\064\236\183\243\029",
            "\002\100\001\015\096\094\135\108\043\173\239\087\104\223\103\151\073\132\122\073\224\199\170\117\236\002\062\169\172\224\038\229\229\089\249\241\130\156\066\060",
            "\006\046\203\072\000\083\127\151\000\079\001\023\003\127\084\155\162\153\209\026\063\047\043\032\082\224\155\192\022\005\255\180\014\100\216\249\062\075\089\088",
            "\160\063\089\137\087\211\062\014\107\159\079\235\024\182\232\152\106\161\087\066\092\002\248\013\237\240\157\122\063\195\147\005\157\046\103\091\037\151\229\096",
            "\035\121\136\023\057\042\172\241\254\025\122\127\167\142\169\017\156\008\034\018\226\138\068\164\174\247\091\036\041\099\050\094\154\034\210\016\145\123\156\103",
            "\106\147\212\087\211\250\034\017\217\239\212\209\105\105\232\231\014\173\099\080\068\226\041\218\179\251\123\244\121\183\061\027\203\022\253\141\245\173\048\118",
            "\221\000\223\074\075\063\183\139\200\028\103\032\062\016\053\239\239\099\222\243\157\020\003\239\085\175\254\056\133\240\214\135\057\218\183\118\109\149\066\132",
            "\110\129\239\015\226\128\136\092\235\012\164\230\013\102\145\136\124\093\068\158\081\048\179\128\239\018\124\076\068\158\019\145\111\138\200\149\109\086\025\218",
            "\151\003\025\250\031\140\008\221\004\223\031\196\105\017\089\239\213\121\179\136\252\076\068\078\074\248\114\086\068\030\023\145\047\120\109\174\215\190\100\237",
            "\127\016\034\020\001\159\028\224\075\010\063\191\079\068\134\069\228\169\148\129\054\002\000\223\072\233\219\139\034\178\070\219\150\028\050\198\039\002\121\137",
            "\144\199\023\100\218\194\044\096\051\112\151\106\007\089\109\010\115\156\197\158\230\099\255\011\109\248\136\099\077\199\041\142\191\172\237\217\152\191\007\108",
            "\082\149\053\179\219\035\043\001\172\147\239\087\047\227\226\156\224\167\169\155\146\195\070\040\210\166\056\186\127\222\098\099\223\167\182\195\059\158\067\048",
            "\184\029\080\211\202\087\043\248\167\002\204\212\216\177\156\187\233\132\172\005\104\051\082\012\022\043\038\153\039\081\156\099\230\068\192\011\192\009\096\200",
            "\033\202\133\086\012\236\033\197\226\133\060\113\135\034\050\224\106\096\149\222\111\086\083\189\012\222\093\069\224\091\010\254\038\029\239\147\192\043\121\100",
            "\064\061\103\007\034\109\240\021\199\245\187\041\128\060\152\014\165\169\099\220\012\124\055\101\098\082\246\010\240\249\040\192\152\206\130\097\199\105\213\171",
            "\224\215\084\001\089\165\065\031\028\079\041\221\036\128\239\194\157\003\236\001\022\057\238\224\094\042\054\166\055\128\107\073\066\158\133\099\205\113\192\142",
            "\189\003\220\014\156\117\116\252\094\226\251\162\099\187\093\199\026\036\206\028\007\092\154\117\149\009\119\244\160\102\100\066\247\014\029\099\093\199\092\169",
            "\120\128\009\224\135\129\007\025\015\168\151\061\043\203\094\109\198\247\031\212\177\213\117\172\149\011\200\224\184\017\126\065\057\113\212\022\019\131\252\238",
            "\101\223\149\069\244\221\101\168\216\161\243\130\140\047\062\011\092\031\080\035\074\179\049\198\128\147\122\111\169\136\105\051\055\148\140\059\008\092\169\237",
            "\018\106\213\133\036\128\197\130\063\067\146\020\027\066\019\114\141\030\128\189\192\227\058\027\015\002\255\113\236\144\203\129\101\192\231\128\079\123\150\123",
            "\020\136\013\125\005\248\113\080\054\020\040\036\233\134\245\030\205\225\158\150\073\034\104\034\034\187\052\086\208\105\095\150\139\200\099\057\093\205\237\092",
            "\218\045\017\217\227\068\214\130\224\054\213\010\112\055\071\180\058\096\061\011\129\191\146\100\178\081\096\230\217\234\105\000\027\129\007\156\250\106\041\194",
            "\215\149\005\077\231\255\095\006\190\079\146\225\080\116\069\218\243\075\129\151\156\021\095\008\187\120\010\159\079\154\208\051\011\184\238\092\003\250\221\026",
            "\096\166\118\044\042\192\118\204\203\120\139\130\031\059\192\055\152\152\163\099\108\170\201\120\054\131\121\058\127\002\172\004\222\014\160\183\219\179\107\029",
            "\055\142\123\213\028\057\149\134\093\038\002\152\095\099\030\240\037\253\076\027\172\093\163\250\221\109\005\181\031\183\254\213\192\211\074\220\086\070\237\166",
            "\169\215\000\240\039\224\102\071\094\228\037\130\097\117\139\126\142\122\024\248\147\194\199\046\234\084\008\187\155\035\158\035\073\110\026\081\193\246\111\224",
            "\131\192\092\173\120\062\240\097\253\092\064\146\081\086\015\032\236\190\161\051\127\192\209\058\242\022\171\099\013\240\104\000\237\072\084\025\056\076\146\058",
            "\255\150\126\030\001\142\002\255\004\222\151\130\221\161\084\215\069\138\096\176\064\251\058\021\064\103\244\243\152\094\099\082\078\177\248\239\243\161\115\111",
            "\156\049\253\212\107\043\116\025\115\112\114\177\091\215\038\013\167\237\010\104\145\164\228\189\236\176\163\056\133\085\136\199\182\106\001\132\220\013\106\071",
            "\212\008\103\084\217\170\254\040\176\223\241\098\070\005\086\042\158\018\224\219\041\045\007\187\107\072\114\076\207\145\067\147\009\225\083\158\080\113\053\143",
            "\040\069\016\135\000\127\031\073\066\111\028\216\162\181\250\015\000\059\002\120\049\107\222\248\107\109\048\050\194\156\202\163\005\197\041\130\057\132\081\051",
            "\153\134\241\171\148\213\022\204\234\215\235\151\033\045\217\014\049\138\187\229\011\042\234\147\218\093\034\056\198\050\095\210\207\122\021\060\182\085\032\128",
            "\056\070\215\193\018\009\096\117\142\000\255\160\098\051\111\050\119\111\183\202\009\146\141\028\148\220\238\073\085\167\169\234\010\176\078\029\119\000\233\214",
            "\074\184\224\210\091\170\180\002\222\011\092\084\080\061\236\164\204\084\239\105\217\237\076\027\025\096\042\225\032\240\145\018\129\113\055\253\125\104\058\172",
            "\128\110\206\014\083\067\151\150\168\234\154\077\115\141\099\228\085\122\005\140\121\044\168\076\150\100\064\172\118\172\236\178\100\204\109\037\011\224\052\156",
            "\050\185\163\013\140\185\036\126\125\223\178\019\206\245\134\054\041\110\089\182\128\229\036\041\143\161\051\165\205\021\049\143\156\073\180\041\128\054\061\028",
            "\154\076\116\219\187\222\227\161\044\004\176\255\173\036\137\181\142\234\255\206\144\228\197\180\115\067\132\008\063\198\192\119\008\031\208\055\031\204\183\021",
            "\140\086\193\250\227\054\238\008\179\103\206\232\189\097\183\184\029\222\089\220\209\171\072\142\128\153\075\178\117\212\119\069\095\066\146\021\087\100\096\230",
            "\042\094\011\108\035\140\059\218\226\183\043\073\098\213\033\054\128\140\144\184\158\015\051\238\142\062\172\215\081\085\040\118\208\129\059\186\093\072\210\013",
            "\200\220\008\252\150\196\223\061\089\025\080\130\125\138\137\129\244\060\252\243\052\112\029\240\231\130\068\048\240\047\085\023\196\252\002\190\038\115\232\189",
            "\009\092\197\120\070\070\187\226\099\151\158\188\219\225\062\048\011\068\199\206\238\194\186\179\195\113\064\127\243\173\000\001\121\011\160\031\017\145\171\028",
            "\063\122\150\064\120\236\248\222\231\137\200\095\002\004\231\199\052\048\255\144\183\187\211\199\034\078\233\107\219\184\070\220\001\079\174\051\049\184\156\038",
            "\128\205\117\252\115\157\173\069\082\019\173\173\075\129\223\001\095\100\060\182\090\115\250\227\039\102\185\124\217\226\177\055\002\207\147\156\057\212\044\040",
            "\167\172\205\109\029\040\035\045\015\187\246\088\004\076\075\049\170\063\169\051\165\104\212\201\157\173\143\164\236\243\157\236\090\036\034\091\157\212\150\016",
            "\125\105\233\074\138\117\070\071\221\072\075\201\170\074\090\048\253\049\194\100\166\185\059\041\207\002\079\104\221\123\084\168\157\208\223\013\041\207\093\002",
            "\220\010\124\094\093\027\066\152\248\130\141\229\046\146\052\151\096\137\089\101\164\038\066\018\180\094\076\216\212\068\191\158\099\076\204\140\187\196\251\077",
            "\232\212\196\183\129\143\049\030\221\146\042\018\192\210\182\063\075\146\066\024\114\183\140\107\033\215\038\033\020\132\221\171\102\089\223\095\005\030\034\112",
            "\118\116\025\251\185\132\100\171\082\025\238\138\154\055\251\196\179\222\107\037\181\139\010\242\240\149\007\092\001\054\051\214\001\063\162\183\246\138\217\088",
            "\214\019\120\143\064\040\002\152\000\190\026\248\003\019\211\244\122\161\184\025\123\203\073\118\201\004\073\155\233\111\210\203\046\140\043\179\073\047\086\055",
            "\129\025\093\219\020\252\038\189\249\094\002\203\085\090\164\099\053\143\234\064\145\241\022\057\080\181\165\086\239\024\112\175\010\222\006\189\187\071\216\088",
            "\173\157\105\125\175\051\254\220\222\213\254\081\005\249\229\065\144\163\010\178\018\192\248\253\199\073\014\167\184\200\233\084\175\003\159\070\008\027\243\009",
            "\146\237\081\175\101\149\011\089\089\144\017\096\153\130\127\138\138\196\086\207\067\177\221\056\167\020\139\101\121\220\030\089\009\096\096\111\039\073\164\029",
            "\010\096\146\155\055\181\155\167\155\187\033\197\162\171\096\072\177\216\078\142\189\209\113\142\006\033\073\218\090\065\114\092\087\094\163\196\229\165\053\071",
            "\203\104\117\001\120\223\117\157\103\018\185\071\150\173\080\076\050\251\136\226\156\192\069\036\081\171\187\129\251\115\016\193\061\187\237\062\146\205\116\175",
            "\058\132\112\079\218\013\001\122\195\209\227\107\036\081\173\175\105\219\113\014\125\222\192\191\095\049\200\117\094\092\130\102\117\142\173\028\212\191\119\075",
            "\121\101\159\136\220\045\034\179\167\251\177\149\101\028\220\234\214\123\157\136\060\160\039\223\054\010\028\220\218\018\145\191\137\200\015\068\228\038\047\084",
            "\088\159\238\007\183\134\062\186\056\074\057\065\055\022\145\215\114\196\115\173\173\227\078\091\180\001\109\090\031\093\092\230\225\221\131\122\255\155\028\097",
            "\069\255\236\232\250\020\128\077\235\195\187\167\034\130\177\144\141\025\059\111\191\123\056\071\166\133\017\235\105\173\035\206\216\255\141\078\092\187\052\240",
            "\167\202\138\200\163\029\217\193\077\027\128\173\122\063\202\196\151\249\100\209\022\132\036\246\075\078\117\249\112\006\227\072\028\205\204\094\222\051\170\247",
            "\091\117\076\022\241\011\022\068\041\227\188\032\011\094\108\032\217\154\057\139\100\163\199\078\231\251\044\101\164\064\127\178\018\207\192\221\169\125\158\165",
            "\099\216\224\248\255\131\199\112\203\012\094\092\079\146\161\176\023\120\061\163\190\045\030\001\226\046\016\192\236\147\189\036\169\242\075\128\095\051\158\019",
            "\027\060\163\186\172\051\062\109\057\255\015\120\196\243\162\102\101\035\071\061\063\084\039\126\039\251\205\145\028\214\169\181\241\186\094\080\226\203\064\203",
            "\012\156\136\199\251\037\231\243\135\148\144\089\158\179\152\196\027\057\193\019\079\022\148\182\085\171\236\083\110\133\252\193\107\099\087\023\115\238\102\145",
            "\078\218\117\083\036\243\120\107\187\242\050\232\170\134\014\221\020\249\093\036\199\229\011\231\030\007\144\118\217\111\006\148\127\047\164\188\221\247\061\079",
            "\128\097\005\240\093\167\175\209\020\151\061\127\150\100\255\194\112\159\000\249\150\191\189\206\118\132\241\035\208\178\020\123\161\115\255\117\182\005\100\128",
            "\251\074\243\253\036\091\127\058\121\165\249\076\146\077\020\149\127\165\121\149\009\016\074\253\171\044\248\221\208\130\066\104\081\238\233\131\089\217\107\087",
            "\052\153\094\094\001\061\095\226\062\004\125\002\244\009\208\047\231\175\252\031\019\147\079\200\091\148\020\128\000\000\000\000\073\069\078\068\174\066\096\130"
    })
    local gearAsset = nil
    if type(writefile) == "function" and type(getcustomasset) == "function" then
        if pcall(writefile, "duels_icon_gear.png", GEAR_PNG) then
            local ok, asset = pcall(getcustomasset, "duels_icon_gear.png")
            if ok and asset then
                gearAsset = asset
            end
        end
    end
    uiState.gearAsset = gearAsset
    local gear = Instance.new("TextButton")
    gear.Name = "HighlightSettingsButton"
    gear.AnchorPoint = Vector2.new(1, 0.5)
    gear.Position = UDim2.new(1, -9, 0, 45)     gear.Size = UDim2.fromOffset(24, 24)
    gear.BackgroundColor3 = COLORS.panel
    gear.BorderSizePixel = 0
    gear.AutoButtonColor = false
    gear.Text = ""
    gear.ZIndex = 4
    gear.Parent = rowFrame
    addCorner(gear, 6)
    addPressEffect(gear)
    onRepaint(function()
        gear.BackgroundColor3 = COLORS.panel
    end)
    uiState.attachTooltip(gear, "Highlight settings: choose what is shown above highlighted players.")
    local gearIcon = nil
    local gearFallback = {}
    if gearAsset then
        gearIcon = Instance.new("ImageLabel")
        gearIcon.BackgroundTransparency = 1
        gearIcon.Image = gearAsset
        gearIcon.ScaleType = Enum.ScaleType.Fit
        gearIcon.AnchorPoint = Vector2.new(0.5, 0.5)
        gearIcon.Position = UDim2.fromScale(0.5, 0.5)
        gearIcon.Size = UDim2.fromOffset(18, 18)
        gearIcon.ZIndex = 4
        gearIcon.Active = false
        gearIcon.Parent = gear
    else
        gearIcon = Instance.new("Frame")
        gearIcon.BackgroundTransparency = 1
        gearIcon.AnchorPoint = Vector2.new(0.5, 0.5)
        gearIcon.Position = UDim2.fromScale(0.5, 0.5)
        gearIcon.Size = UDim2.fromOffset(18, 18)
        gearIcon.ZIndex = 4
        gearIcon.Active = false
        gearIcon.Parent = gear
        local ring = Instance.new("Frame")
        ring.AnchorPoint = Vector2.new(0.5, 0.5)
        ring.Position = UDim2.fromScale(0.5, 0.5)
        ring.Size = UDim2.fromOffset(12, 12)
        ring.BackgroundTransparency = 1
        ring.BorderSizePixel = 0
        ring.ZIndex = 4
        ring.Parent = gearIcon
        addCorner(ring, 6, true)
        local ringStroke = Instance.new("UIStroke")
        ringStroke.Thickness = 3
        ringStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        ringStroke.Parent = ring
        table.insert(gearFallback, ringStroke)
        for i = 0, 3 do
            local tooth = Instance.new("Frame")
            tooth.AnchorPoint = Vector2.new(0.5, 0.5)
            tooth.Position = UDim2.fromScale(0.5, 0.5)
            tooth.Size = UDim2.fromOffset(18, 3)
            tooth.Rotation = i * 45
            tooth.BorderSizePixel = 0
            tooth.ZIndex = 4
            tooth.Parent = gearIcon
            table.insert(gearFallback, tooth)
        end
    end
    local panelOpen = false
    local GEAR_TWEEN = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    local function paintGear(hover)
        local color = panelOpen and COLORS.accent or (hover and COLORS.text or COLORS.muted)
        if gearAsset then
            TweenService:Create(gearIcon, TWEEN_FAST, { ImageColor3 = color }):Play()
        else
            for _, part in ipairs(gearFallback) do
                if part:IsA("UIStroke") then
                    part.Color = color
                else
                    part.BackgroundColor3 = color
                end
            end
        end
    end
    gear.MouseEnter:Connect(function()
        paintGear(true)
    end)
    gear.MouseLeave:Connect(function()
        paintGear(false)
    end)
    onRepaint(function()
        local color = panelOpen and COLORS.accent or COLORS.muted
        if gearAsset then
            gearIcon.ImageColor3 = color
        else
            for _, part in ipairs(gearFallback) do
                if part:IsA("UIStroke") then
                    part.Color = color
                else
                    part.BackgroundColor3 = color
                end
            end
        end
    end)
                local function setPanelOpen(state, hovered)
        if state == panelOpen then
            return
        end
        panelOpen = state
        uiState.hlWindowSet(state)
        paintGear(hovered)
        TweenService:Create(gearIcon, GEAR_TWEEN, { Rotation = state and 90 or 0 }):Play()
    end
    gear.Activated:Connect(function()
        setPanelOpen(not panelOpen, true)
    end)
    function uiState.closeHlWindow()
        setPanelOpen(false, false)
    end
    frame:GetPropertyChangedSignal("Visible"):Connect(function()
        if not frame.Visible then
            uiState.closeHlWindow()
        end
    end)
    players:GetPropertyChangedSignal("Visible"):Connect(function()
        if not players.Visible then
            uiState.closeHlWindow()
        end
    end)
end
do
    local gearAsset = uiState.gearAsset
    local aimGear = Instance.new("TextButton")
    aimGear.Name = "AimSettingsButton"
    aimGear.AnchorPoint = Vector2.new(1, 0.5)
    aimGear.Position = UDim2.new(1, -9, 0, 45)
    aimGear.Size = UDim2.fromOffset(24, 24)
    aimGear.BackgroundColor3 = COLORS.panel
    aimGear.BorderSizePixel = 0
    aimGear.AutoButtonColor = false
    aimGear.Text = ""
    aimGear.ZIndex = 4
    aimGear.Parent = hotkeyButton
    addCorner(aimGear, 6)
    addPressEffect(aimGear)
    uiState.attachTooltip(aimGear, "Aim lock settings: target part, FOV size, shoot delay.")
    local icon
    local fallback = {}
    if gearAsset then
        icon = Instance.new("ImageLabel")
        icon.BackgroundTransparency = 1
        icon.Image = gearAsset
        icon.ScaleType = Enum.ScaleType.Fit
    else
        icon = Instance.new("Frame")
        icon.BackgroundTransparency = 1
        local ring = Instance.new("Frame")
        ring.AnchorPoint = Vector2.new(0.5, 0.5)
        ring.Position = UDim2.fromScale(0.5, 0.5)
        ring.Size = UDim2.fromOffset(12, 12)
        ring.BackgroundTransparency = 1
        ring.BorderSizePixel = 0
        ring.ZIndex = 4
        ring.Parent = icon
        addCorner(ring, 6, true)
        local ringStroke = Instance.new("UIStroke")
        ringStroke.Thickness = 3
        ringStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        ringStroke.Parent = ring
        table.insert(fallback, ringStroke)
        for i = 0, 3 do
            local tooth = Instance.new("Frame")
            tooth.AnchorPoint = Vector2.new(0.5, 0.5)
            tooth.Position = UDim2.fromScale(0.5, 0.5)
            tooth.Size = UDim2.fromOffset(18, 3)
            tooth.Rotation = i * 45
            tooth.BorderSizePixel = 0
            tooth.ZIndex = 4
            tooth.Parent = icon
            table.insert(fallback, tooth)
        end
    end
    icon.AnchorPoint = Vector2.new(0.5, 0.5)
    icon.Position = UDim2.fromScale(0.5, 0.5)
    icon.Size = UDim2.fromOffset(18, 18)
    icon.ZIndex = 4
    icon.Active = false
    icon.Parent = aimGear
    local function paintAimGear(color)
        if gearAsset then
            TweenService:Create(icon, TWEEN_FAST, { ImageColor3 = color }):Play()
            return
        end
        for _, part in ipairs(fallback) do
            if part:IsA("UIStroke") then
                part.Color = color
            else
                part.BackgroundColor3 = color
            end
        end
    end
    aimGear.MouseEnter:Connect(function()
        paintAimGear(COLORS.text)
    end)
    aimGear.MouseLeave:Connect(function()
        paintAimGear(uiState.aimWindowOpen and COLORS.text or COLORS.muted)
    end)
    onRepaint(function()
        aimGear.BackgroundColor3 = COLORS.panel
        if gearAsset then
            icon.ImageColor3 = COLORS.muted
        else
            for _, part in ipairs(fallback) do
                if part:IsA("UIStroke") then
                    part.Color = COLORS.muted
                else
                    part.BackgroundColor3 = COLORS.muted
                end
            end
        end
    end)
    paintAimGear(COLORS.muted)
    uiState.aimSettingsButton = aimGear
                        ;(function()
        local WIN_W = 240
        local GAP = 8
        local OPEN_INFO = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        local CLOSE_INFO = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        local GEAR_TWEEN = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        local win = Instance.new("CanvasGroup")
        win.Name = "AimSettingsWindow"
        win.Size = UDim2.new(0, WIN_W, 0, 0)
        win.AutomaticSize = Enum.AutomaticSize.Y
        win.BackgroundColor3 = COLORS.panel
        win.BorderSizePixel = 0
        win.GroupTransparency = 1
        win.Visible = false
        win.ZIndex = 2
        win.Parent = gui
        addCorner(win, 10)
        addStroke(win, 0.3)
        local winPad = Instance.new("UIPadding")
        winPad.PaddingTop = UDim.new(0, 6)
        winPad.PaddingBottom = UDim.new(0, 6)
        winPad.PaddingLeft = UDim.new(0, 6)
        winPad.PaddingRight = UDim.new(0, 6)
        winPad.Parent = win
        local winLayout = Instance.new("UIListLayout")
        winLayout.SortOrder = Enum.SortOrder.LayoutOrder
        winLayout.Padding = UDim.new(0, 3)
        winLayout.Parent = win
        local winScale = Instance.new("UIScale")
        winScale.Scale = 0.94
        winScale.Parent = win
        local title = Instance.new("TextLabel")
        title.Name = "Title"
        title.LayoutOrder = 0
        title.Size = UDim2.new(1, 0, 0, 20)
        title.BackgroundTransparency = 1
        title.FontFace = FontKit.Bold
        title.TextSize = 12
        title.TextColor3 = COLORS.muted
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Text = "Aim lock settings"
        title.ZIndex = 4
        title.Parent = win
        local titlePad = Instance.new("UIPadding")
        titlePad.PaddingLeft = UDim.new(0, 4)
        titlePad.Parent = title
        onRepaint(function()
            win.BackgroundColor3 = COLORS.panel
            title.TextColor3 = COLORS.muted
        end)
                local partRow = Instance.new("Frame")
        partRow.Name = "TargetPartRow"
        partRow.LayoutOrder = 1
        partRow.Size = UDim2.new(1, 0, 0, 30)
        partRow.BackgroundColor3 = COLORS.row
        partRow.BorderSizePixel = 0
        partRow.ZIndex = 3
        partRow.Parent = win
        addCorner(partRow, 6)
        addHover(partRow)
        local partLabel = Instance.new("TextLabel")
        partLabel.Size = UDim2.new(0, 50, 1, 0)
        partLabel.Position = UDim2.fromOffset(9, 0)
        partLabel.BackgroundTransparency = 1
        partLabel.FontFace = FontKit.Medium
        partLabel.TextSize = 12
        partLabel.TextColor3 = COLORS.text
        partLabel.TextXAlignment = Enum.TextXAlignment.Left
        partLabel.Text = "Target"
        partLabel.ZIndex = 4
        partLabel.Parent = partRow
        local partHolder = Instance.new("Frame")
        partHolder.AnchorPoint = Vector2.new(1, 0.5)
        partHolder.Position = UDim2.new(1, -5, 0.5, 0)
        partHolder.Size = UDim2.new(0, 0, 0, 22)
        partHolder.AutomaticSize = Enum.AutomaticSize.X
        partHolder.BackgroundTransparency = 1
        partHolder.ZIndex = 4
        partHolder.Parent = partRow
        local partLayout = Instance.new("UIListLayout")
        partLayout.FillDirection = Enum.FillDirection.Horizontal
        partLayout.SortOrder = Enum.SortOrder.LayoutOrder
        partLayout.Padding = UDim.new(0, 3)
        partLayout.Parent = partHolder
        onRepaint(function()
            partRow.BackgroundColor3 = COLORS.row
            partLabel.TextColor3 = COLORS.text
        end)
        local partButtons = {}
        local function paintPart(instant)
            for name, button in pairs(partButtons) do
                local selected = uiState.aimPart == name
                local props = {
                    BackgroundColor3 = selected and COLORS.toggle or COLORS.panel,
                    BackgroundTransparency = selected and 0.7 or 0,
                    TextColor3 = selected and COLORS.text or COLORS.muted,
                }
                if instant then
                    for key, value in pairs(props) do
                        button[key] = value
                    end
                else
                    TweenService:Create(button, TWEEN_FAST, props):Play()
                end
            end
        end
        for index, name in ipairs({ "Head", "Torso", "Legs" }) do
            local button = Instance.new("TextButton")
            button.Name = name .. "Part"
            button.LayoutOrder = index
            button.Size = UDim2.new(0, 0, 1, 0)
            button.AutomaticSize = Enum.AutomaticSize.X
            button.BorderSizePixel = 0
            button.AutoButtonColor = false
            button.FontFace = FontKit.Medium
            button.TextSize = 12
            button.Text = name
            button.ZIndex = 5
            button.Parent = partHolder
            addCorner(button, 6)
            addPressEffect(button)
            local buttonPad = Instance.new("UIPadding")
            buttonPad.PaddingLeft = UDim.new(0, 7)
            buttonPad.PaddingRight = UDim.new(0, 7)
            buttonPad.Parent = button
            partButtons[name] = button
            button.MouseEnter:Connect(function()
                if uiState.aimPart ~= name then
                    TweenService:Create(button, TWEEN_FAST, { BackgroundColor3 = COLORS.rowHover }):Play()
                end
            end)
            button.MouseLeave:Connect(function()
                paintPart(false)
            end)
            button.Activated:Connect(function()
                uiState.playUiSound("click")
                uiState.aimPart = name
                paintPart(false)
                saveBlacklist()
            end)
        end
        onRepaint(function()
            paintPart(true)
        end)
        paintPart(true)
        uiState.attachTooltip(partRow, "Where Aim lock points: head, torso, or legs.")
                        local function makeSlider(order, text, min, max, step, key, format, onChange)
            local row = Instance.new("Frame")
            row.Name = key .. "Row"
            row.LayoutOrder = order
            row.Size = UDim2.new(1, 0, 0, 30)
            row.BackgroundColor3 = COLORS.row
            row.BorderSizePixel = 0
            row.ZIndex = 3
            row.Parent = win
            addCorner(row, 6)
            addHover(row)
            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0, 72, 1, 0)
            label.Position = UDim2.fromOffset(9, 0)
            label.BackgroundTransparency = 1
            label.FontFace = FontKit.Medium
            label.TextSize = 12
            label.TextColor3 = COLORS.text
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Text = text
            label.ZIndex = 4
            label.Parent = row
            local track = Instance.new("Frame")
            track.Name = "Track"
            track.AnchorPoint = Vector2.new(0, 0.5)
            track.Position = UDim2.new(0, 84, 0.5, 0)
            track.Size = UDim2.new(1, -134, 0, 6)
            track.BackgroundColor3 = COLORS.panel
            track.BorderSizePixel = 0
            track.ZIndex = 4
            track.Parent = row
            addCorner(track, 3)
            local fill = Instance.new("Frame")
            fill.Name = "Fill"
            fill.Size = UDim2.new(0.3, 0, 1, 0)
            fill.BackgroundColor3 = COLORS.slider
            fill.BorderSizePixel = 0
            fill.ZIndex = 5
            fill.Parent = track
            addCorner(fill, 3)
            local knob = Instance.new("Frame")
            knob.Name = "Knob"
            knob.AnchorPoint = Vector2.new(0.5, 0.5)
            knob.Position = UDim2.new(0.3, 0, 0.5, 0)
            knob.Size = UDim2.fromOffset(10, 14)
            knob.BackgroundColor3 = COLORS.text
            knob.BorderSizePixel = 0
            knob.ZIndex = 6
            knob.Parent = track
            addCorner(knob, 3)
            local valueLabel = Instance.new("TextLabel")
            valueLabel.Name = "Value"
            valueLabel.AnchorPoint = Vector2.new(1, 0.5)
            valueLabel.Position = UDim2.new(1, -7, 0.5, 0)
            valueLabel.Size = UDim2.fromOffset(44, 22)
            valueLabel.BackgroundTransparency = 1
            valueLabel.FontFace = FontKit.SemiBold
            valueLabel.TextSize = 12
            valueLabel.TextColor3 = COLORS.text
            valueLabel.TextXAlignment = Enum.TextXAlignment.Right
            valueLabel.ZIndex = 4
            valueLabel.Parent = row
            onRepaint(function()
                row.BackgroundColor3 = COLORS.row
                label.TextColor3 = COLORS.text
                valueLabel.TextColor3 = COLORS.text
                fill.BackgroundColor3 = COLORS.slider
                knob.BackgroundColor3 = COLORS.text
            end)
            local function show()
                local value = uiState[key]
                local rel = (value - min) / (max - min)
                fill.Size = UDim2.new(rel, 0, 1, 0)
                knob.Position = UDim2.new(rel, 0, 0.5, 0)
                valueLabel.Text = format(value)
            end
            local function apply(value)
                uiState[key] = math.clamp(math.floor(value / step + 0.5) * step, min, max)
                if onChange then
                    onChange(uiState[key])
                end
                show()
            end
                                    local hit = Instance.new("Frame")
            hit.Name = "Hit"
            hit.Position = UDim2.new(0, 80, 0, 0)
            hit.Size = UDim2.new(1, -128, 1, 0)
            hit.BackgroundTransparency = 1
            hit.BorderSizePixel = 0
            hit.Active = true
            hit.ZIndex = 8
            hit.Parent = row
            local KNOB_IDLE = UDim2.fromOffset(10, 14)
            local KNOB_HELD = UDim2.fromOffset(14, 20)
            local dragging = false
            local dragInput = nil
            local moveConn, endConn = nil, nil
            local function fromInput(x)
                local rel = (x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
                apply(min + math.clamp(rel, 0, 1) * (max - min))
            end
            local function stopDrag()
                if not dragging then
                    return
                end
                dragging = false
                dragInput = nil
                if moveConn then
                    moveConn:Disconnect()
                    moveConn = nil
                end
                if endConn then
                    endConn:Disconnect()
                    endConn = nil
                end
                TweenService:Create(knob, TWEEN_FAST, { Size = KNOB_IDLE }):Play()
                saveBlacklist()
            end
            local function startDrag(input)
                fromInput(input.Position.X)
                if dragging then
                    return
                end
                dragging = true
                dragInput = input
                TweenService:Create(knob, TWEEN_FAST, { Size = KNOB_HELD }):Play()
                moveConn = UserInputService.InputChanged:Connect(function(changed)
                    if not dragging then
                        return
                    end
                                        if dragInput.UserInputType == Enum.UserInputType.MouseButton1
                        and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                    then
                        stopDrag()
                        return
                    end
                    if changed.UserInputType == Enum.UserInputType.MouseMovement
                        or changed == dragInput
                    then
                        fromInput(changed.Position.X)
                    end
                end)
                endConn = UserInputService.InputEnded:Connect(function(ended)
                    if ended == dragInput
                        or (dragInput.UserInputType == Enum.UserInputType.MouseButton1
                            and ended.UserInputType == Enum.UserInputType.MouseButton1)
                    then
                        stopDrag()
                    end
                end)
            end
            hit.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch
                then
                    startDrag(input)
                end
            end)
                        win:GetPropertyChangedSignal("Visible"):Connect(function()
                if not win.Visible then
                    stopDrag()
                end
            end)
            show()
            return show
        end
                        local FOV_MIN, FOV_MAX = 20, 400
        local showFov = makeSlider(2, "FOV size", FOV_MIN, FOV_MAX, 1, "fovRadius", function(value)
            return tostring(value)
        end, function()
            uiState.applyFovSize()
        end)
        local showDelay = makeSlider(3, "Shoot delay", 0, 500, 10, "aimShootDelay", function(value)
            return tostring(value) .. " ms"
        end)
        local showLerp = makeSlider(4, "Silent lerp", 0, 10, 0.5, "threeDSilentLerpSpeed", function(value)
            return value <= 0 and "off" or tostring(value)
        end)
        local showPredict = makeSlider(5, "Predict", 0, 500, 10, "threeDPredictMs", function(value)
            return tostring(value) .. " ms"
        end)
                function uiState.aimSettingsSync()
            paintPart(true)
            showFov()
            showDelay()
            showLerp()
            showPredict()
        end
                function uiState.setFov(value)
            uiState.fovRadius = math.clamp(math.floor(value + 0.5), FOV_MIN, FOV_MAX)
            uiState.applyFovSize()
            showFov()
            saveBlacklist()
        end
        function uiState.aimSettingsApply(part, delay)
            if part == "Head" or part == "Torso" or part == "Legs" then
                uiState.aimPart = part
            end
            if delay then
                uiState.aimShootDelay = math.clamp(math.floor(delay + 0.5), 0, 500)
            end
            uiState.aimSettingsSync()
            saveBlacklist()
        end
                local function place()
            if not win.Visible then
                return
            end
            local fPos, fSize = frame.AbsolutePosition, frame.AbsoluteSize
            local view = gui.AbsoluteSize
            local onRight = fPos.X + fSize.X + GAP + WIN_W <= view.X
            win.AnchorPoint = Vector2.new(onRight and 0 or 1, 0)
            local x = onRight and (fPos.X + fSize.X + GAP) or (fPos.X - GAP)
            local y = math.clamp(fPos.Y, 0, math.max(0, view.Y - win.AbsoluteSize.Y))
            win.Position = UDim2.fromOffset(x, y)
        end
        frame:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
        frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
        win:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
        local run = 0
        function uiState.aimWindowSet(open)
            run = run + 1
            local this = run
            if open then
                win.Visible = true
                place()
                TweenService:Create(win, OPEN_INFO, { GroupTransparency = 0 }):Play()
                TweenService:Create(winScale, OPEN_INFO, { Scale = 1 }):Play()
            elseif win.Visible then
                local tween = TweenService:Create(win, CLOSE_INFO, { GroupTransparency = 1 })
                TweenService:Create(winScale, CLOSE_INFO, { Scale = 0.94 }):Play()
                tween.Completed:Connect(function()
                    if run == this then
                        win.Visible = false
                    end
                end)
                tween:Play()
            end
        end
                        uiState.aimWindowOpen = false
        local function setOpen(state)
            if state == uiState.aimWindowOpen then
                return
            end
            uiState.aimWindowOpen = state
            uiState.aimWindowSet(state)
            paintAimGear(state and COLORS.text or COLORS.muted)
            TweenService:Create(icon, GEAR_TWEEN, { Rotation = state and 90 or 0 }):Play()
        end
        aimGear.Activated:Connect(function()
            uiState.playUiSound("click")
            setOpen(not uiState.aimWindowOpen)
        end)
        function uiState.closeAimWindow()
            setOpen(false)
        end
        frame:GetPropertyChangedSignal("Visible"):Connect(function()
            if not frame.Visible then
                uiState.closeAimWindow()
            end
        end)
        uiState.combatGroups.pvp:GetPropertyChangedSignal("Visible"):Connect(function()
            if not uiState.combatGroups.pvp.Visible then
                uiState.closeAimWindow()
            end
        end)
    end)()
end
do
    -- Compact movable overlay: lists only features that are active right now.
    local overlay = Instance.new("Frame")
    overlay.Name = "ActiveFeaturesOverlay"
    overlay.Size = UDim2.fromOffset(190, 34)
    overlay.Position = UDim2.fromOffset(24, 180)
    overlay.BackgroundColor3 = COLORS.panel
    overlay.BorderSizePixel = 0
    overlay.Visible = false
    overlay.Active = true
    overlay.ZIndex = 40
    overlay.Parent = gui
    addCorner(overlay, 7)
    addStroke(overlay, 0.6)
    local overlayTitle = Instance.new("TextLabel")
    overlayTitle.Size = UDim2.new(1, -12, 0, 25)
    overlayTitle.Position = UDim2.fromOffset(8, 0)
    overlayTitle.BackgroundTransparency = 1
    overlayTitle.Text = "Active Features"
    overlayTitle.FontFace = FontKit.SemiBold
    overlayTitle.TextSize = 12
    overlayTitle.TextColor3 = COLORS.text
    overlayTitle.TextXAlignment = Enum.TextXAlignment.Left
    overlayTitle.ZIndex = 41
    overlayTitle.Parent = overlay
    local list = Instance.new("Frame")
    list.Name = "List"
    list.Position = UDim2.fromOffset(8, 27)
    list.Size = UDim2.new(1, -16, 1, -31)
    list.BackgroundTransparency = 1
    list.AutomaticSize = Enum.AutomaticSize.Y
    list.ZIndex = 41
    list.Parent = overlay
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 2)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = list
    local function paint()
        overlay.BackgroundColor3 = COLORS.panel
        overlayTitle.TextColor3 = COLORS.text
        for _, child in ipairs(list:GetChildren()) do
            if child:IsA("TextLabel") then
                child.TextColor3 = COLORS.muted
            end
        end
    end
    onRepaint(paint)

    local function keyText(bind)
        return bind and (uiState.keyLabel and uiState.keyLabel(bind) or bind.Name) or "Click"
    end
    local function refresh()
        for _, child in ipairs(list:GetChildren()) do
            if child:IsA("TextLabel") then
                child:Destroy()
            end
        end
        local active = {}
        local function add(name, enabled, bind)
            if enabled then
                active[#active + 1] = { name, keyText(bind) }
            end
        end
        add("Aim lock", hotkeyEnabled, uiState.aimKey)
        add("Auto shoot", autoClickEnabled, uiState.aimKey)
        add("Silent aim", uiState.threeDClickEnabled, uiState.aimKey)
        add("Infinite Stamina", infiniteStaminaEnabled, uiState.staminaKey)
        add("Ragdoll settings", uiState.ragdollTimeOn, uiState.ragdollKey)
        add("Auto Ladder Flick", uiState.ladderMaster, uiState.ladderKey)
        add("Auto Pick Ups", uiState.autoPrompt, nil)
        add("Inventory", inventoryEnabled, nil)
        add("Danger only", roleEnabled, nil)
        add("All player highlights", highlightAllEnabled, nil)
        add("Scrap ESP", scrapEnabled, nil)
        add("Mine field ESP", minesEnabled, nil)
        add("Maze ESP", uiState.mazeMapOn, nil)
        add("Auto Simon", simonEnabled, nil)
        add("Rank", showRank, nil)
        add("Wins & Level", showWins, nil)
        add("Device", uiState.showDevice, nil)
        add("Account Age", uiState.showAge, nil)
        add("Assigned Cell", uiState.showCell, nil)
        add("Full Bright", uiState.fullBright, nil)
        table.sort(active, function(a, b) return a[1] < b[1] end)
        for index, entry in ipairs(active) do
            local row = Instance.new("TextLabel")
            row.LayoutOrder = index
            row.Size = UDim2.new(1, 0, 0, 18)
            row.BackgroundTransparency = 1
            row.FontFace = FontKit.Medium
            row.TextSize = 11
            row.TextColor3 = COLORS.muted
            row.TextXAlignment = Enum.TextXAlignment.Left
            row.Text = entry[1] .. "  [" .. entry[2] .. "]"
            row.ZIndex = 41
            row.Parent = list
        end
        local rows = #active
        overlay.Size = UDim2.fromOffset(190, math.max(34, 34 + rows * 20))
        overlay.Visible = featureListEnabled
    end
    function uiState.setFeatureList(state)
        featureListEnabled = state and true or false
        uiState.featureListEnabled = featureListEnabled
        if uiState.featureListUpdate then
            uiState.featureListUpdate(featureListEnabled)
        end
        refresh()
        return featureListEnabled
    end
    local dragging, dragStart, startPos = false, nil, nil
    overlay.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
        then
            dragging = true
            dragStart = input.Position
            startPos = overlay.Position
        end
    end)
    overlay.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
        then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            overlay.Position = UDim2.fromOffset(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y)
        end
    end)
    local featureListButton, featureListUpdate = createToggle(
        "Active Features List", 3, featureListEnabled, uiState.visualsGroups.players,
        "Shows a small movable overlay with currently active features and their keybinds."
    )
    uiState.featureListUpdate = featureListUpdate
    uiState.attachKeyBox(featureListButton, "featureListKey", "Active Features List")
    featureListButton.Activated:Connect(function()
        local enabled = uiState.setFeatureList(not featureListEnabled)
        saveBlacklist()
        notifyToggle("Active Features List on", "Active Features List off", enabled)
    end)
    uiState.setFeatureList(featureListEnabled)
    RunService.Heartbeat:Connect(function()
        if featureListEnabled then
            refresh()
        end
    end)
end
do
    -- Live spectator counter. The game replicates the current player's Watchers attribute.
    local spectatorFrame = Instance.new("Frame")
    spectatorFrame.Name = "SpectatorCount"
    spectatorFrame.Size = UDim2.fromOffset(240, 40)
    spectatorFrame.Position = UDim2.new(1, -210, 0, 46)
    spectatorFrame.BackgroundColor3 = COLORS.panel
    spectatorFrame.BorderSizePixel = 0
    spectatorFrame.Visible = false
    spectatorFrame.Active = true
    spectatorFrame.ZIndex = 35
    spectatorFrame.Parent = gui
    addCorner(spectatorFrame, 7)
    addStroke(spectatorFrame, 0.6)

    local spectatorLabel = Instance.new("TextLabel")
    spectatorLabel.Size = UDim2.new(1, -16, 0, 25)
    spectatorLabel.Position = UDim2.fromOffset(8, 0)
    spectatorLabel.BackgroundTransparency = 1
    spectatorLabel.FontFace = FontKit.SemiBold
    spectatorLabel.TextSize = 12
    spectatorLabel.TextXAlignment = Enum.TextXAlignment.Left
    spectatorLabel.ZIndex = 36
    spectatorLabel.Parent = spectatorFrame

    local spectatorList = Instance.new("Frame")
    spectatorList.Name = "List"
    spectatorList.Position = UDim2.fromOffset(8, 27)
    spectatorList.Size = UDim2.new(1, -16, 0, 0)
    spectatorList.AutomaticSize = Enum.AutomaticSize.Y
    spectatorList.BackgroundTransparency = 1
    spectatorList.ZIndex = 36
    spectatorList.Parent = spectatorFrame
    local spectatorLayout = Instance.new("UIListLayout")
    spectatorLayout.Padding = UDim.new(0, 3)
    spectatorLayout.SortOrder = Enum.SortOrder.LayoutOrder
    spectatorLayout.Parent = spectatorList

    local function refreshSpectatorCount()
        local count = math.max(0, math.floor(tonumber(player:GetAttribute("Watchers")) or 0))
        local detected = {}
        for _, candidate in ipairs(Players:GetPlayers()) do
            if candidate ~= player
                and tonumber(candidate:GetAttribute("SpectateTargetUserId")) == player.UserId then
                detected[#detected + 1] = candidate
            end
        end
        table.sort(detected, function(a, b)
            return string.lower(a.Name) < string.lower(b.Name)
        end)

        for _, child in ipairs(spectatorList:GetChildren()) do
            if child:IsA("Frame") then
                child:Destroy()
            end
        end

        spectatorLabel.Text = ("Spectators: %d"):format(count)
        spectatorLabel.TextColor3 = count > 0 and Color3.fromRGB(255, 120, 120) or COLORS.muted
        for index, candidate in ipairs(detected) do
            local row = Instance.new("Frame")
            row.Name = "Spectator_" .. candidate.UserId
            row.LayoutOrder = index
            row.Size = UDim2.new(1, 0, 0, 30)
            row.BackgroundTransparency = 1
            row.ZIndex = 37
            row.Parent = spectatorList

            local avatar = Instance.new("ImageLabel")
            avatar.Size = UDim2.fromOffset(26, 26)
            avatar.Position = UDim2.fromOffset(0, 2)
            avatar.BackgroundColor3 = COLORS.row
            avatar.BackgroundTransparency = 0
            avatar.BorderSizePixel = 0
            avatar.ZIndex = 38
            avatar.Parent = row
            addCorner(avatar, 13)

            local name = Instance.new("TextLabel")
            name.Size = UDim2.new(1, -34, 1, 0)
            name.Position = UDim2.fromOffset(34, 0)
            name.BackgroundTransparency = 1
            name.FontFace = FontKit.Medium
            name.TextSize = 11
            name.TextColor3 = COLORS.text
            name.TextXAlignment = Enum.TextXAlignment.Left
            name.TextTruncate = Enum.TextTruncate.AtEnd
            name.Text = candidate.Name .. " (" .. candidate.DisplayName .. ")"
            name.ZIndex = 38
            name.Parent = row

            task.spawn(function()
                local ok, image = pcall(function()
                    return Players:GetUserThumbnailAsync(
                        candidate.UserId,
                        Enum.ThumbnailType.HeadShot,
                        Enum.ThumbnailSize.Size48x48
                    )
                end)
                if ok and row.Parent then
                    avatar.Image = image
                end
            end)
        end

        local hidden = math.max(0, count - #detected)
        if hidden > 0 then
            local row = Instance.new("Frame")
            row.Name = "UnknownSpectators"
            row.LayoutOrder = #detected + 1
            row.Size = UDim2.new(1, 0, 0, 24)
            row.BackgroundTransparency = 1
            row.ZIndex = 37
            row.Parent = spectatorList
            local label = Instance.new("TextLabel")
            label.Size = UDim2.fromScale(1, 1)
            label.BackgroundTransparency = 1
            label.FontFace = FontKit.Medium
            label.TextSize = 10
            label.TextColor3 = COLORS.muted
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Text = ("+%d spectator identity hidden by the game"):format(hidden)
            label.ZIndex = 38
            label.Parent = row
        end
        spectatorFrame.Size = UDim2.fromOffset(240, math.max(40, 40 + #detected * 33 + (hidden > 0 and 27 or 0)))
        spectatorFrame.Visible = spectatorCountEnabled
    end

    onRepaint(function()
        spectatorFrame.BackgroundColor3 = COLORS.panel
        spectatorLabel.TextColor3 = (tonumber(player:GetAttribute("Watchers")) or 0) > 0
            and Color3.fromRGB(255, 120, 120) or COLORS.muted
    end)
    local function watchPlayer(candidate)
        candidate:GetAttributeChangedSignal("SpectateTargetUserId"):Connect(refreshSpectatorCount)
    end
    for _, candidate in ipairs(Players:GetPlayers()) do
        watchPlayer(candidate)
    end
    Players.PlayerAdded:Connect(function(candidate)
        watchPlayer(candidate)
        refreshSpectatorCount()
    end)
    Players.PlayerRemoving:Connect(refreshSpectatorCount)
    player:GetAttributeChangedSignal("Watchers"):Connect(refreshSpectatorCount)
    local dragging, dragStart, startPos = false, nil, nil
    spectatorFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = spectatorFrame.Position
        end
    end)
    spectatorFrame.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            local view = gui.AbsoluteSize
            local width = spectatorFrame.AbsoluteSize.X
            local height = spectatorFrame.AbsoluteSize.Y
            local x = math.clamp(startPos.X.Offset + delta.X, 0, math.max(0, view.X - width))
            local y = math.clamp(startPos.Y.Offset + delta.Y, 0, math.max(0, view.Y - height))
            spectatorFrame.Position = UDim2.fromOffset(x, y)
        end
    end)
    function uiState.setSpectatorCount(state)
        spectatorCountEnabled = state and true or false
        uiState.spectatorCountEnabled = spectatorCountEnabled
        if uiState.spectatorCountUpdate then
            uiState.spectatorCountUpdate(spectatorCountEnabled)
        end
        refreshSpectatorCount()
        return spectatorCountEnabled
    end
    refreshSpectatorCount()

    local spectatorButton, spectatorUpdate = createToggle(
        "Spectator Count", 4, spectatorCountEnabled, uiState.visualsGroups.players,
        "Shows how many players are currently spectating you."
    )
    uiState.spectatorCountUpdate = spectatorUpdate
    spectatorButton.Activated:Connect(function()
        local enabled = uiState.setSpectatorCount(not spectatorCountEnabled)
        saveBlacklist()
        notifyToggle("Spectator Count on", "Spectator Count off", enabled)
    end)
end
local inventoryButton, updateInventory =
    createToggle("Inventory", 4, inventoryEnabled, uiState.hlSettings,
        "Shows what every player is holding above their head.", true)
local allButton, updateAll =
    uiState.makeHlPill("All", 1, highlightAllEnabled,
        "Highlights every player, including those without a role.")
local roleButton, updateRole =
    uiState.makeHlPill("Danger only", 2, roleEnabled,
        "Colors players by role: Knife, Gun, Seeker, Bomb, ForceField.")
local scrapButton, updateScrap =
    createToggle("Scrap ESP", 2, scrapEnabled, uiState.visualsGroups.game,
        "Highlights scrap piles and labels them (Cloth / Metal / Wood).")
local simonButton, updateSimon =
    createToggle("Auto Simon", 11, simonEnabled, uiState.combatGroups.main,
        "Automatically reacts to Simon Says commands.")

uiState.simonOpts = {
    deathOrder = true, mines = true, duel = true,
    crouch = true, jump = true, dance = true, sprint = true,
    dontMove = true, move = true, walk = true, findSeat = true,
    blockFake = true, mazeMap = true,
}
for key, value in pairs(uiState.simonOptsSaved or {}) do
    if uiState.simonOpts[key] ~= nil then
        uiState.simonOpts[key] = value
    end
end
do
    local SIMON_OPT_LIST = {
        { "deathOrder", "Death Order", "Death Order: Highlights + Aim lock + Auto Shoot." },
        { "dontMove", "Block on \"Dont Move\"", "Blocks movement keys when Simon says 'don't move'." },
        { "move", "Block on \"Move\"", "Blocks movement keys on 'move' commands." },
        { "crouch", "Auto crouch", "Auto crouch on 'Simon says crouch'." },
        { "jump", "Auto Jump", "Auto jump on 'Simon says jump'." },
        { "dance", "Auto Dance", "Auto dance on 'Simon says dance'." },
        { "sprint", "Sprint", "Auto sprint on 'Simon says sprint'." },
        { "walk", "Auto Sprint Block", "Blocks sprint (Shift) on 'walk' commands." },
        { "findSeat", "Auto Musical chairs block", "Seat barrier + input lock on 'find a seat'." },
        { "mines", "Auto mine field ESP", "Turns Mine field ESP on for 'memorize the mines'." },
        { "mazeMap", "Auto Maze ESP", "Turns Maze ESP on when the timer drops below 4 s on 'memorize the way out'." },
        { "duel", "Duel target", "Aim lock + Auto Shoot when your name + duel is called." },
        { "blockFake", "Block fake dance/sprint", "Blocks dance/sprint when Simon did NOT say it." },
    }
    local WIN_W = 210
    local GAP = 8
    local OPEN_INFO = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local CLOSE_INFO = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

    local win = Instance.new("CanvasGroup")
    win.Name = "SimonSettingsWindow"
    win.Size = UDim2.new(0, WIN_W, 0, 0)
    win.AutomaticSize = Enum.AutomaticSize.Y
    win.BackgroundColor3 = COLORS.panel
    win.BorderSizePixel = 0
    win.GroupTransparency = 1
    win.Visible = false
    win.ZIndex = 2
    win.Parent = gui
    addCorner(win, 10)
    addStroke(win, 0.3)
    local winPad = Instance.new("UIPadding")
    winPad.PaddingTop = UDim.new(0, 6)
    winPad.PaddingBottom = UDim.new(0, 6)
    winPad.PaddingLeft = UDim.new(0, 6)
    winPad.PaddingRight = UDim.new(0, 6)
    winPad.Parent = win
    local winLayout = Instance.new("UIListLayout")
    winLayout.SortOrder = Enum.SortOrder.LayoutOrder
    winLayout.Padding = UDim.new(0, 3)
    winLayout.Parent = win
    local winScale = Instance.new("UIScale")
    winScale.Scale = 0.94
    winScale.Parent = win

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.LayoutOrder = 0
    title.Size = UDim2.new(1, 0, 0, 20)
    title.BackgroundTransparency = 1
    title.FontFace = FontKit.Bold
    title.TextSize = 12
    title.TextColor3 = COLORS.muted
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = "Auto Simon settings"
    title.ZIndex = 4
    title.Parent = win
    local titlePad = Instance.new("UIPadding")
    titlePad.PaddingLeft = UDim.new(0, 4)
    titlePad.Parent = title
    onRepaint(function()
        win.BackgroundColor3 = COLORS.panel
        title.TextColor3 = COLORS.muted
    end)

    for i, opt in ipairs(SIMON_OPT_LIST) do
        local key = opt[1]
        local btn, upd = createToggle(opt[2], i, uiState.simonOpts[key], win, opt[3], true)
        btn.Activated:Connect(function()
            uiState.simonOpts[key] = not uiState.simonOpts[key]
            upd(uiState.simonOpts[key])
            saveBlacklist()
        end)
    end

    local function place()
        if not win.Visible then
            return
        end
        local fPos, fSize = frame.AbsolutePosition, frame.AbsoluteSize
        local view = gui.AbsoluteSize
        local onRight = fPos.X + fSize.X + GAP + WIN_W <= view.X
        win.AnchorPoint = Vector2.new(onRight and 0 or 1, 0)
        local x = onRight and (fPos.X + fSize.X + GAP) or (fPos.X - GAP)
        local y = math.clamp(fPos.Y, 0, math.max(0, view.Y - win.AbsoluteSize.Y))
        win.Position = UDim2.fromOffset(x, y)
    end
    frame:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
    frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
    win:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)

    local run = 0
    local isOpen = false
    local function setOpen(open)
        if open == isOpen then
            return
        end
        isOpen = open
        run += 1
        local this = run
        if open then
            win.Visible = true
            place()
            TweenService:Create(win, OPEN_INFO, { GroupTransparency = 0 }):Play()
            TweenService:Create(winScale, OPEN_INFO, { Scale = 1 }):Play()
        elseif win.Visible then
            local tween = TweenService:Create(win, CLOSE_INFO, { GroupTransparency = 1 })
            TweenService:Create(winScale, CLOSE_INFO, { Scale = 0.94 }):Play()
            tween.Completed:Connect(function()
                if run == this then
                    win.Visible = false
                end
            end)
            tween:Play()
        end
    end

    local gearAsset = uiState.gearAsset
    local gear = Instance.new("TextButton")
    gear.Name = "SimonSettingsButton"
    gear.AnchorPoint = Vector2.new(1, 0.5)
    gear.Position = UDim2.new(1, -50, 0.5, 0)
    gear.Size = UDim2.fromOffset(24, 24)
    gear.BackgroundColor3 = COLORS.panel
    gear.BorderSizePixel = 0
    gear.AutoButtonColor = false
    gear.Text = ""
    gear.ZIndex = 4
    gear.Parent = simonButton
    addCorner(gear, 6)
    addPressEffect(gear)
    uiState.attachTooltip(gear, "Auto Simon settings: choose which commands are handled.")
    local gearIcon
    local gearFallback = {}
    if gearAsset then
        gearIcon = Instance.new("ImageLabel")
        gearIcon.BackgroundTransparency = 1
        gearIcon.Image = gearAsset
        gearIcon.ScaleType = Enum.ScaleType.Fit
    else
        gearIcon = Instance.new("Frame")
        gearIcon.BackgroundTransparency = 1
        local ring = Instance.new("Frame")
        ring.AnchorPoint = Vector2.new(0.5, 0.5)
        ring.Position = UDim2.fromScale(0.5, 0.5)
        ring.Size = UDim2.fromOffset(12, 12)
        ring.BackgroundTransparency = 1
        ring.BorderSizePixel = 0
        ring.ZIndex = 4
        ring.Parent = gearIcon
        addCorner(ring, 6, true)
        local ringStroke = Instance.new("UIStroke")
        ringStroke.Thickness = 3
        ringStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        ringStroke.Parent = ring
        table.insert(gearFallback, ringStroke)
        for i = 0, 3 do
            local tooth = Instance.new("Frame")
            tooth.AnchorPoint = Vector2.new(0.5, 0.5)
            tooth.Position = UDim2.fromScale(0.5, 0.5)
            tooth.Size = UDim2.fromOffset(18, 3)
            tooth.Rotation = i * 45
            tooth.BorderSizePixel = 0
            tooth.ZIndex = 4
            tooth.Parent = gearIcon
            table.insert(gearFallback, tooth)
        end
    end
    gearIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    gearIcon.Position = UDim2.fromScale(0.5, 0.5)
    gearIcon.Size = UDim2.fromOffset(18, 18)
    gearIcon.ZIndex = 4
    gearIcon.Active = false
    gearIcon.Parent = gear

    local GEAR_TWEEN = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    local gearHover = false
    local function paintGear(animate)
        local color = isOpen and COLORS.accent or (gearHover and COLORS.text or COLORS.muted)
        if gearAsset then
            if animate then
                TweenService:Create(gearIcon, TWEEN_FAST, { ImageColor3 = color }):Play()
            else
                gearIcon.ImageColor3 = color
            end
        else
            for _, part in ipairs(gearFallback) do
                if part:IsA("UIStroke") then
                    part.Color = color
                else
                    part.BackgroundColor3 = color
                end
            end
        end
    end
    paintGear(false)
    onRepaint(function()
        gear.BackgroundColor3 = COLORS.panel
        paintGear(false)
    end)
    gear.MouseEnter:Connect(function()
        gearHover = true
        paintGear(true)
    end)
    gear.MouseLeave:Connect(function()
        gearHover = false
        paintGear(true)
    end)
    local function applyOpen(state)
        if state == isOpen then
            return
        end
        setOpen(state)
        paintGear(true)
        TweenService:Create(gearIcon, GEAR_TWEEN, { Rotation = state and 90 or 0 }):Play()
    end
    gear.Activated:Connect(function()
        uiState.playUiSound("click")
        applyOpen(not isOpen)
    end)
    frame:GetPropertyChangedSignal("Visible"):Connect(function()
        if not frame.Visible then
            applyOpen(false)
        end
    end)
    uiState.combatGroups.main:GetPropertyChangedSignal("Visible"):Connect(function()
        if not uiState.combatGroups.main.Visible then
            applyOpen(false)
        end
    end)
end
local minesButton, updateMines =
    createToggle("Mine field ESP", 1, minesEnabled, uiState.visualsGroups.game,
        "Highlights parts whose name contains 'mine' or 'eye'.")
do
    local MAP_WHITE = Color3.fromRGB(205, 240, 212)
    local MAP_BLACK = Color3.fromRGB(44, 50, 52)
    local MAP_TOLERANCE = 6
    local DOOR_COLOR = Color3.fromRGB(0, 255, 80)   -- biale elementy mapy (drzwi)
    local GATE_COLOR = Color3.fromRGB(255, 220, 0)  -- kazdy inny kolor niz biel/czern (gate)
    local mapUpdate = nil
    local highlights = {}

    local function clearHighlights()
        for _, highlight in ipairs(highlights) do
            highlight:Destroy()
        end
        highlights = {}
    end

    local function colorMatch(a, b, tol)
        return math.abs(a.R * 255 - b.R * 255) <= tol
            and math.abs(a.G * 255 - b.G * 255) <= tol
            and math.abs(a.B * 255 - b.B * 255) <= tol
    end

    local function addHighlight(target, color)
        local highlight = Instance.new("Highlight")
        highlight.Name = "MazeDoorHighlight"
        highlight.Adornee = target
        highlight.FillColor = color
        highlight.FillTransparency = 0.45
        highlight.OutlineColor = color
        highlight.OutlineTransparency = 0
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Parent = gui
        table.insert(highlights, highlight)
    end

    -- E_1_1__1_2 (mapa) -> D_1_1__1_2 (workspace.MazeArena.Doors)
    local function findDoor(doors, name)
        local rest = string.match(name, "^E_(.+)$")
        if rest then
            return doors:FindFirstChild("D_" .. rest), rest
        end
        return doors:FindFirstChild(name) or doors:FindFirstChild("D_" .. name), name
    end

    local function buildMap()
        local mapRoot, doors = nil, nil
        local okFind = pcall(function()
            mapRoot = workspace.MazeArena.MapBoardW.Map
            doors = workspace.MazeArena:FindFirstChild("Doors")
        end)
        if not okFind or not mapRoot then
            notify("Map not found: Workspace.MazeArena.MapBoardW.Map", Color3.fromRGB(255, 90, 90))
            return false
        end
        if not doors then
            notify("Doors not found: Workspace.MazeArena.Doors", Color3.fromRGB(255, 90, 90))
            return false
        end

        clearHighlights()
        local seen = {}
        local whiteCount, gateCount = 0, 0
        for _, obj in ipairs(mapRoot:GetDescendants()) do
            if obj:IsA("GuiObject") and obj.Visible
                and obj.AbsoluteSize.X > 0 and obj.AbsoluteSize.Y > 0
                and obj.BackgroundTransparency < 1 then
                local c = obj.BackgroundColor3
                local isBlack = colorMatch(c, MAP_BLACK, MAP_TOLERANCE)
                local isWhite = colorMatch(c, MAP_WHITE, MAP_TOLERANCE) and not isBlack
                if not isBlack then
                    local door, key = findDoor(doors, obj.Name)
                    if door and not seen[key] then
                        seen[key] = true
                        if isWhite then
                            addHighlight(door, DOOR_COLOR)
                            whiteCount += 1
                        else
                            -- zolty: tylko dziecko "Gate" w D_..., nie caly obiekt
                            local okGate, gate = pcall(function()
                                return door.Gate
                            end)
                            if okGate and gate then
                                addHighlight(gate, GATE_COLOR)
                                gateCount += 1
                            end
                        end
                    end
                end
            end
        end

        if #highlights == 0 then
            notify("Maze ESP: no matching doors found", Color3.fromRGB(255, 90, 90))
            return false
        end
        return true
    end

    local function buildMapWithRetry()
        -- MazeArena and its ScreenGui can appear a few frames apart.
        for attempt = 1, 3 do
            local ok, built = pcall(buildMap)
            if ok and built == true then
                return true
            end
            if attempt < 3 then
                task.wait(0.15)
            end
        end
        return false
    end

    local button, update = createToggle(
        "Maze ESP", 6, false, uiState.visualsGroups.game,
        "Highlights maze doors from MazeArena.MapBoardW.Map: white = green, any other (non-black) color = yellow gate. Click again to clear."
    )
    mapUpdate = update
    uiState.mazeMapOn = false
    uiState.mazeMapSet = function(state)
        uiState.mazeMapOn = state and true or false
        if uiState.mazeMapOn then
            task.defer(function()
                uiState.mazeMapOn = buildMapWithRetry()
                update(uiState.mazeMapOn)
                if uiState.gameMazeUpdate then
                    uiState.gameMazeUpdate(uiState.mazeMapOn)
                end
            end)
        else
            clearHighlights()
            update(false)
            if uiState.gameMazeUpdate then
                uiState.gameMazeUpdate(false)
            end
        end
        return uiState.mazeMapOn
    end
    button.Activated:Connect(function()
        uiState.mazeMapSet(not uiState.mazeMapOn)
    end)
    -- uzywane przez 'memorize the way out' (zawsze przebudowuje highlighty)
    uiState.mazeMapBuild = function()
        task.defer(function()
            uiState.mazeMapOn = buildMapWithRetry()
            update(uiState.mazeMapOn)
            if uiState.gameMazeUpdate then
                uiState.gameMazeUpdate(uiState.mazeMapOn)
            end
        end)
    end
end
do
    local mazeGameButton, mazeGameUpdate = createToggle(
        "Maze ESP", 1, false, uiState.gameGroups.maze,
        "Map-specific Maze ESP from the Visuals tab."
    )
    uiState.gameMazeUpdate = mazeGameUpdate
    mazeGameButton.Activated:Connect(function()
        local enabled = uiState.mazeMapSet and uiState.mazeMapSet(not uiState.mazeMapOn)
        mazeGameUpdate(enabled == true)
    end)

    local mineGameButton, mineGameUpdate = createToggle(
        "Mine field ESP", 1, minesEnabled, uiState.gameGroups.noMansLand,
        "Map-specific Mine field ESP from the Visuals tab."
    )
    uiState.gameMineUpdate = mineGameUpdate
    mineGameButton.Activated:Connect(function()
        if uiState.minesSet then
            mineGameUpdate(uiState.minesSet(not minesEnabled) == true)
        end
    end)

    local function addGamePlaceholder(parent, order, text)
        local note = Instance.new("TextLabel")
        note.Name = "Placeholder"
        note.LayoutOrder = order
        note.Size = UDim2.new(1, 0, 0, 24)
        note.BackgroundTransparency = 1
        note.Text = text
        note.FontFace = FontKit.Medium
        note.TextSize = 12
        note.TextColor3 = COLORS.muted
        note.TextXAlignment = Enum.TextXAlignment.Left
        note.TextWrapped = true
        note.ZIndex = 4
        note.Parent = parent
        local padding = Instance.new("UIPadding")
        padding.PaddingLeft = UDim.new(0, 12)
        padding.PaddingRight = UDim.new(0, 12)
        padding.Parent = note
        onRepaint(function()
            note.TextColor3 = COLORS.muted
        end)
    end
    addGamePlaceholder(uiState.gameGroups.yard, 1, "No Yard options yet.")
    addGamePlaceholder(uiState.gameGroups.thePit, 1, "No The Pit options yet.")
    addGamePlaceholder(uiState.gameGroups.other, 1, "No additional map options yet.")

    -- Maze and Mine field are now owned by the Game tab. Remove the old
    -- duplicate rows from Visuals while keeping their runtime connections.
    for _, rowName in ipairs({ "Maze ESPToggle", "Mine field ESPToggle" }) do
        local oldRow = uiState.visualsGroups.game:FindFirstChild(rowName)
        if oldRow then
            oldRow:Destroy()
        end
    end
end
do
    local button, update = createToggle(
        "Better Leaderboard", 5, false, uiState.visualsGroups.game,
        "Replaces the Roblox player list with People / Wins / Rank / RP / Cell. Tab shows or hides it."
    )
    uiState.betterLbButton = button
    uiState.betterLbUpdate = update
end
do
    local button, update = createToggle(
        "Hearts", 1, true, uiState.hlSettings,
        "Shows 'Lives: N' above highlighted players (read from Players.<player>.Lives).", true
    )
    uiState.heartsButton = button
    uiState.heartsUpdate = update
end
do
    local button, update = createToggle(
        "3D Lines", 8, false, uiState.hlSettings,
        "Draws 3D lines from you to highlighted players; line color matches their highlight.", true
    )
    uiState.linesButton = button
    uiState.linesUpdate = update
end
do
    local button, update = createToggle(
        "Rank", 2, false, uiState.hlSettings,
        "Shows RankName and RankRP on one line above highlighted players.", true
    )
    uiState.rankButton = button
    uiState.rankUpdate = update
end
do
    local button, update = createToggle(
        "Wins & Level", 3, false, uiState.hlSettings,
        "Shows OwnWins lv.Level above highlighted players.", true
    )
    uiState.winsButton = button
    uiState.winsUpdate = update
end
do
    uiState.showDevice = false
    local button, update = createToggle(
        "Device", 5, false, uiState.hlSettings,
        "Shows the player's DeviceClass above highlighted players.", true
    )
    uiState.deviceButton = button
    uiState.deviceUpdate = update
end
do
    uiState.showAge = false
    local button, update = createToggle(
        "Account Age", 6, false, uiState.hlSettings,
        "Shows the player's AccountAge (in days) above highlighted players.", true
    )
    uiState.ageButton = button
    uiState.ageUpdate = update
end
do
    uiState.showCell = false
    local button, update = createToggle(
        "Assigned Cell", 7, false, uiState.hlSettings,
        "Shows the player's AssignedCell above highlighted players.", true
    )
    uiState.cellButton = button
    uiState.cellUpdate = update
end
local paletteFrame = Instance.new("Frame")
paletteFrame.Name = "ColorPalette"
paletteFrame.Size = UDim2.fromOffset(168, 116)
paletteFrame.BackgroundColor3 = COLORS.panel
paletteFrame.BorderSizePixel = 0
paletteFrame.ZIndex = 20
paletteFrame.Visible = false
paletteFrame.Parent = gui
addCorner(paletteFrame, 10)
local paletteStroke = Instance.new("UIStroke")
paletteStroke.Color = COLORS.border
paletteStroke.Thickness = 1
paletteStroke.Parent = paletteFrame
onRepaint(function()
    paletteFrame.BackgroundColor3 = COLORS.panel
    paletteStroke.Color = COLORS.border
end)
local paletteGrid = Instance.new("UIGridLayout")
paletteGrid.CellSize = UDim2.fromOffset(22, 22)
paletteGrid.CellPadding = UDim2.fromOffset(4, 4)
paletteGrid.SortOrder = Enum.SortOrder.LayoutOrder
paletteGrid.Parent = paletteFrame
local palettePadding = Instance.new("UIPadding")
palettePadding.PaddingTop = UDim.new(0, 8)
palettePadding.PaddingLeft = UDim.new(0, 8)
palettePadding.PaddingRight = UDim.new(0, 8)
palettePadding.PaddingBottom = UDim.new(0, 8)
palettePadding.Parent = paletteFrame
do
    local picker = Instance.new("Frame")
    picker.Name = "RgbPicker"
    picker.Size = UDim2.fromOffset(196, 176)
    picker.BackgroundColor3 = COLORS.panel
    picker.BorderSizePixel = 0
    picker.ZIndex = 22
    picker.Visible = false
    picker.Parent = gui
    addCorner(picker, 10)
    local pickerStroke = Instance.new("UIStroke")
    pickerStroke.Color = COLORS.border
    pickerStroke.Thickness = 1
    pickerStroke.Parent = picker
    onRepaint(function()
        picker.BackgroundColor3 = COLORS.panel
        pickerStroke.Color = COLORS.border
    end)
    local preview = Instance.new("Frame")
    preview.Position = UDim2.fromOffset(10, 10)
    preview.Size = UDim2.fromOffset(40, 26)
    preview.BorderSizePixel = 0
    preview.ZIndex = 23
    preview:SetAttribute("NoTheme", true)
    preview.Parent = picker
    addCorner(preview, 6)
    local hexBox = Instance.new("TextBox")
    hexBox.Position = UDim2.fromOffset(58, 10)
    hexBox.Size = UDim2.new(1, -68, 0, 26)
    hexBox.BackgroundColor3 = COLORS.row
    hexBox.BorderSizePixel = 0
    hexBox.ClearTextOnFocus = false
    hexBox.FontFace = FontKit.Medium
    hexBox.TextSize = 14
    hexBox.TextColor3 = COLORS.text
    hexBox.PlaceholderText = "#RRGGBB"
    hexBox.ZIndex = 23
    hexBox.Parent = picker
    addCorner(hexBox, 6)
    onRepaint(function()
        hexBox.BackgroundColor3 = COLORS.row
        hexBox.TextColor3 = COLORS.text
    end)
    local current = Color3.new(1, 1, 1)
    local onChangeCb = nil
    local channelRows = {}
    local dragging = nil     local dragConn = nil
    local CHANNELS = {
        { name = "R", color = Color3.fromRGB(255, 90, 90) },
        { name = "G", color = Color3.fromRGB(90, 220, 110) },
        { name = "B", color = Color3.fromRGB(90, 150, 255) },
    }
    local function channelValue(index)
        if index == 1 then
            return math.floor(current.R * 255 + 0.5)
        elseif index == 2 then
            return math.floor(current.G * 255 + 0.5)
        end
        return math.floor(current.B * 255 + 0.5)
    end
    local function refreshUi(skipHex)
        preview.BackgroundColor3 = current
        for index, row in ipairs(channelRows) do
            local value = channelValue(index)
            local alpha = value / 255
            row.fill.Size = UDim2.new(alpha, 0, 1, 0)
            row.knob.Position = UDim2.new(alpha, 0, 0.5, 0)
            row.value.Text = tostring(value)
        end
        if not skipHex then
            hexBox.Text = string.format(
                "#%02X%02X%02X",
                channelValue(1), channelValue(2), channelValue(3)
            )
        end
    end
    local function fire(final)
        if onChangeCb then
            onChangeCb(current, final)
        end
    end
    local function setChannel(index, value)
        local r, g, b = channelValue(1), channelValue(2), channelValue(3)
        value = math.clamp(math.floor(value + 0.5), 0, 255)
        if index == 1 then
            r = value
        elseif index == 2 then
            g = value
        else
            b = value
        end
        current = Color3.fromRGB(r, g, b)
        refreshUi(false)
        fire(false)
    end
    local function stopDrag()
        if dragConn then
            dragConn:Disconnect()
            dragConn = nil
        end
        if dragging then
            dragging = nil
            fire(true)
        end
    end
    for index, channel in ipairs(CHANNELS) do
        local y = 46 + (index - 1) * 28
        local label = Instance.new("TextLabel")
        label.Position = UDim2.fromOffset(10, y)
        label.Size = UDim2.fromOffset(14, 20)
        label.BackgroundTransparency = 1
        label.FontFace = FontKit.SemiBold
        label.TextSize = 13
        label.TextColor3 = channel.color
        label.Text = channel.name
        label.ZIndex = 23
        label.Parent = picker
        label:SetAttribute("NoTheme", true)
                local hit = Instance.new("TextButton")
        hit.Position = UDim2.fromOffset(28, y)
        hit.Size = UDim2.new(1, -74, 0, 20)
        hit.BackgroundTransparency = 1
        hit.Text = ""
        hit.AutoButtonColor = false
        hit.ZIndex = 23
        hit.Parent = picker
        local track = Instance.new("Frame")
        track.AnchorPoint = Vector2.new(0, 0.5)
        track.Position = UDim2.fromScale(0, 0.5)
        track.Size = UDim2.new(1, 0, 0, 6)
        track.BackgroundColor3 = COLORS.switchOff
        track.BorderSizePixel = 0
        track.ZIndex = 23
        track.Parent = hit
        addCorner(track, 3)
        local fill = Instance.new("Frame")
        fill.Size = UDim2.fromScale(0, 1)
        fill.BackgroundColor3 = channel.color
        fill.BorderSizePixel = 0
        fill.ZIndex = 24
        fill.Parent = track
        fill:SetAttribute("NoTheme", true)
        addCorner(fill, 3)
        local knob = Instance.new("Frame")
        knob.AnchorPoint = Vector2.new(0.5, 0.5)
        knob.Size = UDim2.fromOffset(14, 14)
        knob.BackgroundColor3 = Color3.fromRGB(245, 245, 248)
        knob.BorderSizePixel = 0
        knob.ZIndex = 25
        knob.Parent = track
        knob:SetAttribute("NoTheme", true)
        addCorner(knob, 7, true)
        onRepaint(function()
            track.BackgroundColor3 = COLORS.switchOff
        end)
        local valueLabel = Instance.new("TextLabel")
        valueLabel.AnchorPoint = Vector2.new(1, 0)
        valueLabel.Position = UDim2.new(1, -10, 0, y)
        valueLabel.Size = UDim2.fromOffset(34, 20)
        valueLabel.BackgroundTransparency = 1
        valueLabel.FontFace = FontKit.SemiBold
        valueLabel.TextSize = 13
        valueLabel.TextColor3 = COLORS.muted
        valueLabel.TextXAlignment = Enum.TextXAlignment.Right
        valueLabel.ZIndex = 23
        valueLabel.Parent = picker
        onRepaint(function()
            valueLabel.TextColor3 = COLORS.muted
        end)
        channelRows[index] = { fill = fill, knob = knob, value = valueLabel }
        local function fromInput(positionX)
            local alpha = math.clamp(
                (positionX - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1),
                0, 1
            )
            setChannel(index, alpha * 255)
        end
        hit.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch
            then
                dragging = index
                fromInput(input.Position.X)
                if dragConn then
                    dragConn:Disconnect()
                end
                dragConn = UserInputService.InputChanged:Connect(function(changed)
                    if dragging == index
                        and (changed.UserInputType == Enum.UserInputType.MouseMovement
                            or changed.UserInputType == Enum.UserInputType.Touch)
                    then
                        fromInput(changed.Position.X)
                    end
                end)
            end
        end)
    end
    UserInputService.InputEnded:Connect(function(input)
        if dragging
            and (input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch)
        then
            stopDrag()
        end
    end)
        hexBox.FocusLost:Connect(function()
        local text = hexBox.Text:gsub("#", ""):gsub("%s", "")
        local r, g, b = text:match("^(%x%x)(%x%x)(%x%x)$")
        if r then
            current = Color3.fromRGB(
                tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)
            )
            refreshUi(false)
            fire(true)
        else
            refreshUi(false)         end
    end)
    local doneButton = Instance.new("TextButton")
    doneButton.AnchorPoint = Vector2.new(0.5, 1)
    doneButton.Position = UDim2.new(0.5, 0, 1, -10)
    doneButton.Size = UDim2.new(1, -20, 0, 26)
    doneButton.BackgroundColor3 = COLORS.accent
    doneButton.BorderSizePixel = 0
    doneButton.AutoButtonColor = false
    doneButton.FontFace = FontKit.SemiBold
    doneButton.TextSize = 13
    doneButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    doneButton.Text = "Done"
    doneButton.ZIndex = 23
    doneButton.Parent = picker
    addCorner(doneButton, 6)
    addPressEffect(doneButton)
    onRepaint(function()
        doneButton.BackgroundColor3 = COLORS.accent
    end)
    function uiState.closeRgbPicker()
        stopDrag()
        picker.Visible = false
        onChangeCb = nil
    end
    doneButton.Activated:Connect(function()
        if onChangeCb then
            fire(true)
        end
        uiState.closeRgbPicker()
    end)
        function uiState.openRgbPicker(startColor, anchor, callback)
        stopDrag()
        onChangeCb = nil
        current = startColor
        refreshUi(false)
        onChangeCb = callback
        local viewport = workspace.CurrentCamera
            and workspace.CurrentCamera.ViewportSize
            or Vector2.new(1920, 1080)
        local pos = anchor.AbsolutePosition
        picker.Position = UDim2.fromOffset(
            math.max(4, pos.X - 204),
            math.clamp(pos.Y - 4, 4, viewport.Y - 184)
        )
        picker.Visible = true
    end
end
local PALETTE = {
    Color3.fromRGB(255, 60, 60),
    Color3.fromRGB(255, 150, 0),
    Color3.fromRGB(255, 230, 80),
    Color3.fromRGB(90, 230, 90),
    Color3.fromRGB(60, 200, 180),
    Color3.fromRGB(80, 160, 255),
    Color3.fromRGB(130, 90, 255),
    Color3.fromRGB(255, 80, 200),
    Color3.fromRGB(255, 255, 255),
    Color3.fromRGB(200, 200, 210),
    Color3.fromRGB(130, 130, 140),
    Color3.fromRGB(70, 70, 80),
    Color3.fromRGB(20, 20, 25),
    Color3.fromRGB(160, 120, 60),
    Color3.fromRGB(0, 255, 80),
    Color3.fromRGB(235, 60, 60),
    Color3.fromRGB(60, 130, 255),
    Color3.fromRGB(235, 235, 255),
}
local paletteSlot = nil
local function hidePalette()
    paletteSlot = nil
    paletteFrame.Visible = false
end
local function showPalette(slot, swatch)
    paletteSlot = slot
    paletteFrame.Visible = true
        local viewport = workspace.CurrentCamera
        and workspace.CurrentCamera.ViewportSize
        or Vector2.new(1920, 1080)
    local pos = swatch.AbsolutePosition
    paletteFrame.Position = UDim2.fromOffset(
        math.max(4, pos.X - 184),
        math.clamp(pos.Y - 4, 4, viewport.Y - 126)
    )
end
for index, color in ipairs(PALETTE) do
    local paletteSwatch = Instance.new("TextButton")
    paletteSwatch.Name = "PaletteColor" .. index
    paletteSwatch.LayoutOrder = index
    paletteSwatch.BackgroundColor3 = color
    paletteSwatch.BorderSizePixel = 0
    paletteSwatch.Text = ""
    paletteSwatch.AutoButtonColor = false
    paletteSwatch.ZIndex = 21
    paletteSwatch.Parent = paletteFrame
    addCorner(paletteSwatch, 11, true)
    local paletteSwatchStroke = Instance.new("UIStroke")
    paletteSwatchStroke.Color = COLORS.border
    paletteSwatchStroke.Transparency = 0.3
    paletteSwatchStroke.Thickness = 1
    paletteSwatchStroke.Parent = paletteSwatch
    paletteSwatch.Activated:Connect(function()
        if paletteSlot then
            paletteSlot.set(color)
                        if paletteSlot.swatch then
                paletteSlot.swatch.BackgroundColor3 = color
            end
                                    if refreshRoleHighlights then
                refreshRoleHighlights()
            end
            if clearScrapHighlights then
                clearScrapHighlights()
            end
                        saveBlacklist()
        end
        hidePalette()
    end)
end
do
    local customTile = Instance.new("TextButton")
    customTile.Name = "PaletteCustom"
    customTile.LayoutOrder = #PALETTE + 1
    customTile.BackgroundColor3 = Color3.new(1, 1, 1)
    customTile.BorderSizePixel = 0
    customTile.Text = ""
    customTile.AutoButtonColor = false
    customTile.ZIndex = 21
    customTile.Parent = paletteFrame
    customTile:SetAttribute("NoTheme", true)
    addCorner(customTile, 11, true)
    local rainbow = Instance.new("UIGradient")
    rainbow.Rotation = 45
    rainbow.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 60, 60)),
        ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 200, 60)),
        ColorSequenceKeypoint.new(0.40, Color3.fromRGB(90, 230, 90)),
        ColorSequenceKeypoint.new(0.60, Color3.fromRGB(60, 200, 220)),
        ColorSequenceKeypoint.new(0.80, Color3.fromRGB(110, 110, 255)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 80, 200)),
    })
    rainbow.Parent = customTile
    customTile.Activated:Connect(function()
        local slot = paletteSlot
        if not slot then
            return
        end
        local anchor = slot.swatch or customTile
        hidePalette()
        uiState.openRgbPicker(slot.get(), anchor, function(color, final)
            slot.set(color)
            if slot.swatch then
                slot.swatch.BackgroundColor3 = color
            end
                        if final then
                if refreshRoleHighlights then
                    refreshRoleHighlights()
                end
                if clearScrapHighlights then
                    clearScrapHighlights()
                end
                saveBlacklist()
            end
        end)
    end)
    uiState.attachTooltip(customTile, "Custom RGB")
end
local COLOR_SLOTS = {
    {
        name = "Knife",
        get = function() return WEAPON_COLORS["knife"] end,
        set = function(color) WEAPON_COLORS["knife"] = color end,
    },
    {
        name = "Gun",
        get = function() return WEAPON_COLORS["gun"] end,
        set = function(color) WEAPON_COLORS["gun"] = color end,
    },
    {
        name = "Bomb",
        get = function() return WEAPON_COLORS["hotpotatobomb"] end,
        set = function(color) WEAPON_COLORS["hotpotatobomb"] = color end,
    },
    {
        name = "Seeker",
        get = function() return SEEKER_COLOR end,
        set = function(color) SEEKER_COLOR = color end,
    },
    {
        name = "ForceField",
        get = function() return FORCEFIELD_COLOR end,
        set = function(color) FORCEFIELD_COLOR = color end,
    },
    {
        name = "Scrap ESP",
        get = function() return SCRAP_COLOR end,
        set = function(color) SCRAP_COLOR = color end,
    },
    {
        name = "All players",
        get = function() return ALL_COLOR end,
        set = function(color) ALL_COLOR = color end,
    },
    {
        name = "Blacklist",
        get = function() return uiState.blacklistColor end,
        set = function(color) uiState.blacklistColor = color end,
    },
}
for slotOrder, slot in ipairs(COLOR_SLOTS) do
    local slotRow = Instance.new("Frame")
    slotRow.Name = slot.name .. "ColorRow"
    slotRow.LayoutOrder = slotOrder + 1
    slotRow.Size = UDim2.new(1, 0, 0, 22)
    slotRow.BackgroundColor3 = COLORS.row
    slotRow.BorderSizePixel = 0
    slotRow.ZIndex = 3
    slotRow.Parent = groups.colors
    addCorner(slotRow, 6)
    addHover(slotRow)
    onRepaint(function()
        slotRow.BackgroundColor3 = COLORS.row
    end)
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, -60, 1, 0)
    nameLabel.Position = UDim2.fromOffset(10, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.FontFace = FontKit.Medium
    nameLabel.TextSize = 13
    nameLabel.TextColor3 = COLORS.text
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.Text = slot.name
    nameLabel.ZIndex = 4
    nameLabel.Parent = slotRow
    onRepaint(function()
        nameLabel.TextColor3 = COLORS.text
    end)
    local swatch = Instance.new("TextButton")
    swatch.Name = "Swatch"
    swatch.AnchorPoint = Vector2.new(1, 0.5)
    swatch.Position = UDim2.new(1, -6, 0.5, 0)
    swatch.Size = UDim2.fromOffset(40, 20)
    swatch.BackgroundColor3 = slot.get()
    swatch.BorderSizePixel = 0
    swatch.Text = ""
    swatch.AutoButtonColor = false
    swatch.ZIndex = 4
    swatch.Parent = slotRow
    addCorner(swatch, 10, true)
    local swatchStroke = Instance.new("UIStroke")
    swatchStroke.Color = COLORS.border
    swatchStroke.Thickness = 1
    swatchStroke.Parent = swatch
    onRepaint(function()
        swatchStroke.Color = COLORS.border
    end)
    swatch.Activated:Connect(function()
        if paletteFrame.Visible and paletteSlot == slot then
            hidePalette()
        else
            if uiState.closeRgbPicker then
                uiState.closeRgbPicker()
            end
            showPalette(slot, swatch)
        end
    end)
        slot.swatch = swatch
end
do
    local cfg = groups.hlConfig
    local syncers = {}
    local KNOB_IDLE = UDim2.fromOffset(10, 14)
    local KNOB_HELD = UDim2.fromOffset(14, 20)
    local function makeSlider(order, text, min, max, step, get, set, format, onChange, tip, parent)
        local row = Instance.new("Frame")
        row.Name = text:gsub("%s", "") .. "Row"
        row.LayoutOrder = order
        row.Size = UDim2.new(1, 0, 0, 30)
        row.BackgroundColor3 = COLORS.row
        row.BorderSizePixel = 0
        row.ZIndex = 3
        row.Parent = parent or cfg
        addCorner(row, 6)
        addHover(row)
        if tip then
            uiState.attachTooltip(row, tip)
        end
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0, 112, 1, 0)
        label.Position = UDim2.fromOffset(10, 0)
        label.BackgroundTransparency = 1
        label.FontFace = FontKit.Medium
        label.TextSize = 12
        label.TextColor3 = COLORS.text
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Text = text
        label.ZIndex = 4
        label.Parent = row
        local track = Instance.new("Frame")
        track.Name = "Track"
        track.AnchorPoint = Vector2.new(0, 0.5)
        track.Position = UDim2.new(0, 126, 0.5, 0)
        track.Size = UDim2.new(1, -184, 0, 6)
        track.BackgroundColor3 = COLORS.panel
        track.BorderSizePixel = 0
        track.ZIndex = 4
        track.Parent = row
        addCorner(track, 3)
        local fill = Instance.new("Frame")
        fill.Name = "Fill"
        fill.Size = UDim2.fromScale(0, 1)
        fill.BackgroundColor3 = COLORS.slider
        fill.BorderSizePixel = 0
        fill.ZIndex = 5
        fill.Parent = track
        addCorner(fill, 3)
        local knob = Instance.new("Frame")
        knob.Name = "Knob"
        knob.AnchorPoint = Vector2.new(0.5, 0.5)
        knob.Position = UDim2.fromScale(0, 0.5)
        knob.Size = KNOB_IDLE
        knob.BackgroundColor3 = COLORS.text
        knob.BorderSizePixel = 0
        knob.ZIndex = 6
        knob.Parent = track
        addCorner(knob, 3)
        local valueLabel = Instance.new("TextLabel")
        valueLabel.Name = "Value"
        valueLabel.AnchorPoint = Vector2.new(1, 0.5)
        valueLabel.Position = UDim2.new(1, -8, 0.5, 0)
        valueLabel.Size = UDim2.fromOffset(44, 22)
        valueLabel.BackgroundTransparency = 1
        valueLabel.FontFace = FontKit.SemiBold
        valueLabel.TextSize = 12
        valueLabel.TextColor3 = COLORS.text
        valueLabel.TextXAlignment = Enum.TextXAlignment.Right
        valueLabel.ZIndex = 4
        valueLabel.Parent = row
        onRepaint(function()
            row.BackgroundColor3 = COLORS.row
            label.TextColor3 = COLORS.text
            valueLabel.TextColor3 = COLORS.text
            track.BackgroundColor3 = COLORS.panel
            fill.BackgroundColor3 = COLORS.slider
            knob.BackgroundColor3 = COLORS.text
        end)
        local function show()
            local rel = (get() - min) / (max - min)
            fill.Size = UDim2.new(rel, 0, 1, 0)
            knob.Position = UDim2.new(rel, 0, 0.5, 0)
            valueLabel.Text = format(get())
        end
        local function apply(value)
            value = math.clamp(math.floor(value / step + 0.5) * step, min, max)
            value = math.floor(value * 1000 + 0.5) / 1000
            set(value)
            show()
            onChange(value, false)
        end
        show()
        table.insert(syncers, show)
        local hit = Instance.new("Frame")
        hit.Name = "Hit"
        hit.Position = UDim2.new(0, 122, 0, 0)
        hit.Size = UDim2.new(1, -178, 1, 0)
        hit.BackgroundTransparency = 1
        hit.BorderSizePixel = 0
        hit.Active = true
        hit.ZIndex = 8
        hit.Parent = row
        local dragging, dragInput, moveConn, endConn = false, nil, nil, nil
        local function fromInput(x)
            local rel = (x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
            apply(min + math.clamp(rel, 0, 1) * (max - min))
        end
        local function stopDrag()
            if not dragging then
                return
            end
            dragging = false
            dragInput = nil
            if moveConn then
                moveConn:Disconnect()
                moveConn = nil
            end
            if endConn then
                endConn:Disconnect()
                endConn = nil
            end
            TweenService:Create(knob, TWEEN_FAST, { Size = KNOB_IDLE }):Play()
            onChange(get(), true)
            saveBlacklist()
        end
        hit.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1
                and input.UserInputType ~= Enum.UserInputType.Touch
            then
                return
            end
            fromInput(input.Position.X)
            if dragging then
                return
            end
            dragging = true
            dragInput = input
            TweenService:Create(knob, TWEEN_FAST, { Size = KNOB_HELD }):Play()
            moveConn = UserInputService.InputChanged:Connect(function(changed)
                if not dragging then
                    return
                end
                if dragInput.UserInputType == Enum.UserInputType.MouseButton1
                    and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                then
                    stopDrag()
                    return
                end
                if changed.UserInputType == Enum.UserInputType.MouseMovement
                    or changed == dragInput
                then
                    fromInput(changed.Position.X)
                end
            end)
            endConn = UserInputService.InputEnded:Connect(function(ended)
                if ended == dragInput
                    or (dragInput.UserInputType == Enum.UserInputType.MouseButton1
                        and ended.UserInputType == Enum.UserInputType.MouseButton1)
                then
                    stopDrag()
                end
            end)
        end)
        return row
    end
    uiState.makeSlider = makeSlider
    local function percent(v)
        return string.format("%d%%", math.floor(v * 100 + 0.5))
    end
    local function styleChanged()
        if uiState.applyHighlightStyle then
            uiState.applyHighlightStyle()
        end
    end
    function uiState.addGradientSlider(parent, order)
        makeSlider(order, "Gradient power", 0, 3, 0.1,
            function() return uiState.gradientPower or 1 end,
            function(v) uiState.gradientPower = v end,
            percent,
            uiState.applyGradientPower,
            "Strength of the panel's background gradient. 100% = default.",
            parent)
    end
    function uiState.addThemeSliders(parent, order)
        makeSlider(order, "UI opacity", 0.2, 1, 0.05,
            function() return uiState.uiOpacity or 1 end,
            function(v) uiState.uiOpacity = v end,
            percent,
            function() uiState.applyUiOpacity() end,
            "Panel transparency. 100% = solid, lower = see-through.",
            parent)
        makeSlider(order + 1, "Background blur", 0, 24, 1,
            function() return uiState.uiBlur or 0 end,
            function(v) uiState.uiBlur = v end,
            function(v) return v <= 0 and "Off" or tostring(math.floor(v + 0.5)) end,
            function() uiState.updateBlur(true) end,
            "Blurs the game behind the panel while it is open. Roblox can't blur per element, so the whole screen gets blurred.",
            parent)
    end
    function uiState.resetThemeSliders()
        uiState.uiOpacity = 1
        uiState.uiBlur = 0
        uiState.applyUiOpacity()
        uiState.updateBlur(true)
        for _, show in ipairs(syncers) do
            show()
        end
    end
    function uiState.resetGradientPower()
        uiState.gradientPower = 1
        uiState.applyGradientPower()
        for _, show in ipairs(syncers) do
            show()
        end
    end
    makeSlider(1, "Fill transparency", 0, 1, 0.05,
        function() return uiState.hlFillTransparency end,
        function(v) uiState.hlFillTransparency = v end,
        percent, styleChanged,
        "Transparency of the highlight fill. 100% = no fill, only the outline.")
    makeSlider(2, "Outline transparency", 0, 1, 0.05,
        function() return uiState.hlOutlineTransparency end,
        function(v) uiState.hlOutlineTransparency = v end,
        percent, styleChanged,
        "Transparency of the highlight outline. 0% = fully visible.")
    makeSlider(3, "Name size", 8, 20, 1,
        function() return uiState.nameSize end,
        function(v) uiState.nameSize = v end,
        function(v) return tostring(math.floor(v + 0.5)) end,
        function()
            if refreshRoleHighlights then
                refreshRoleHighlights()
            end
        end,
        "Text size of the name shown above highlighted players.")
    local matchButton, matchUpdate = createToggle(
        "Name matches highlight", 4, uiState.nameMatchColor, cfg,
        "When on, the name uses the highlight color. Turn off to pick your own Name Color."
    )
    local colorRow = Instance.new("Frame")
    colorRow.Name = "NameColorRow"
    colorRow.LayoutOrder = 5
    colorRow.Size = UDim2.new(1, 0, 0, 22)
    colorRow.BackgroundColor3 = COLORS.row
    colorRow.BorderSizePixel = 0
    colorRow.ZIndex = 3
    colorRow.Parent = cfg
    addCorner(colorRow, 6)
    addHover(colorRow)
    local colorLabel = Instance.new("TextLabel")
    colorLabel.Size = UDim2.new(1, -60, 1, 0)
    colorLabel.Position = UDim2.fromOffset(10, 0)
    colorLabel.BackgroundTransparency = 1
    colorLabel.FontFace = FontKit.Medium
    colorLabel.TextSize = 13
    colorLabel.TextColor3 = COLORS.text
    colorLabel.TextXAlignment = Enum.TextXAlignment.Left
    colorLabel.Text = "Name color"
    colorLabel.ZIndex = 4
    colorLabel.Parent = colorRow
    local colorSwatch = Instance.new("TextButton")
    colorSwatch.Name = "Swatch"
    colorSwatch.AnchorPoint = Vector2.new(1, 0.5)
    colorSwatch.Position = UDim2.new(1, -6, 0.5, 0)
    colorSwatch.Size = UDim2.fromOffset(40, 20)
    colorSwatch.BackgroundColor3 = uiState.nameColor
    colorSwatch.BorderSizePixel = 0
    colorSwatch.Text = ""
    colorSwatch.AutoButtonColor = false
    colorSwatch.ZIndex = 4
    colorSwatch.Parent = colorRow
    addCorner(colorSwatch, 10, true)
    local colorStroke = Instance.new("UIStroke")
    colorStroke.Color = COLORS.border
    colorStroke.Thickness = 1
    colorStroke.Parent = colorSwatch
    uiState.attachTooltip(colorRow, "Color of the name text (used when Name matches highlight is off).")
    local nameSlot = {
        name = "Name color",
        get = function() return uiState.nameColor end,
        set = function(color) uiState.nameColor = color end,
        swatch = colorSwatch,
    }
    local function refreshColorRow()
        local dim = uiState.nameMatchColor
        colorLabel.TextTransparency = dim and 0.55 or 0
        colorSwatch.BackgroundTransparency = dim and 0.6 or 0
        colorSwatch.BackgroundColor3 = uiState.nameColor
    end
    refreshColorRow()
    onRepaint(function()
        colorRow.BackgroundColor3 = COLORS.row
        colorLabel.TextColor3 = COLORS.text
        colorStroke.Color = COLORS.border
    end)
    colorSwatch.Activated:Connect(function()
        if paletteFrame.Visible and paletteSlot == nameSlot then
            hidePalette()
        else
            if uiState.closeRgbPicker then
                uiState.closeRgbPicker()
            end
            showPalette(nameSlot, colorSwatch)
        end
    end)
    matchButton.Activated:Connect(function()
        uiState.nameMatchColor = not uiState.nameMatchColor
        matchUpdate(uiState.nameMatchColor)
        refreshColorRow()
        if refreshRoleHighlights then
            refreshRoleHighlights()
        end
        saveBlacklist()
    end)
    local resetButton = Instance.new("TextButton")
    resetButton.Name = "ResetHighlightConfig"
    resetButton.LayoutOrder = 6
    resetButton.Size = UDim2.new(1, 0, 0, 26)
    resetButton.BackgroundColor3 = COLORS.row
    resetButton.BorderSizePixel = 0
    resetButton.AutoButtonColor = false
    resetButton.FontFace = FontKit.SemiBold
    resetButton.TextSize = 13
    resetButton.TextColor3 = COLORS.text
    resetButton.Text = "Reset to defaults"
    resetButton.ZIndex = 3
    resetButton.Parent = cfg
    addCorner(resetButton, 6)
    addDepth(resetButton)
    addHover(resetButton)
    addPressEffect(resetButton)
    onRepaint(function()
        resetButton.BackgroundColor3 = COLORS.row
        resetButton.TextColor3 = COLORS.text
    end)
    resetButton.Activated:Connect(function()
        uiState.hlFillTransparency = 1
        uiState.hlOutlineTransparency = 0
        uiState.nameSize = 11
        uiState.nameMatchColor = true
        uiState.nameColor = Color3.fromRGB(255, 255, 255)
        for _, show in ipairs(syncers) do
            show()
        end
        matchUpdate(true)
        refreshColorRow()
        styleChanged()
        if refreshRoleHighlights then
            refreshRoleHighlights()
        end
        saveBlacklist()
    end)
end
local antiLagButton, updateAntiLag =
    createToggle("Anti Lag", 10, false, uiState.visualsGroups.game,
        "Max FPS: removes lighting, textures, shadows, particles and effects. Everything is restored when off.")
do
    local button, update = createToggle(
        "Full Bright", 11, false, uiState.visualsGroups.game,
        "Maximum brightness: no darkness, fog or color tint - everything is lit. Restored when off."
    )
    uiState.fullBrightButton = button
    uiState.fullBrightUpdate = update
end
do
    local button, update = createToggle(
        "Free Emote Wheel", 2, uiState.emoteWheel == true, uiState.visualsGroups.players,
        "Opens the game's emote wheel with the key in the box. The chosen emote is played through the server."
    )
    uiState.emoteWheelButton = button
    uiState.emoteWheelUpdate = update
    uiState.attachKeyBox(button, "emoteKey", "Free Emote Wheel")
end
local blacklistButton = Instance.new("TextButton")
blacklistButton.Name = "BlacklistButton"
blacklistButton.LayoutOrder = 1
blacklistButton.Size = UDim2.new(1, 0, 0, 26)
blacklistButton.BackgroundColor3 = COLORS.row
blacklistButton.BorderSizePixel = 0
blacklistButton.AutoButtonColor = false
blacklistButton.FontFace = FontKit.SemiBold
blacklistButton.TextSize = 14
blacklistButton.Text = "Blacklist"
blacklistButton.TextColor3 = COLORS.text
blacklistButton.ZIndex = 3
blacklistButton.Parent = groups.blacklist
addCorner(blacklistButton, 6)
addDepth(blacklistButton)
addStroke(blacklistButton, 0.3)
addHover(blacklistButton)
addPressEffect(blacklistButton)
onRepaint(function()
    blacklistButton.BackgroundColor3 = COLORS.row
    blacklistButton.TextColor3 = COLORS.text
end)
local ladderFlickButton, updateLadderFlick =
    createToggle("Auto Ladder Flick", 12, false, uiState.combatGroups.main)
uiState.attachKeyBox(ladderFlickButton, "ladderKey", "Auto Ladder Flick")
uiState.ladderUpdate = updateLadderFlick
do
    local staminaButton, staminaUpdate = createToggle(
        "Infinite Stamina", 22, infiniteStaminaEnabled, uiState.combatGroups.main,
        "Sets the local player's InfStamina attribute. Press the keybind to toggle it."
    )
    uiState.infiniteStaminaUpdate = staminaUpdate
    uiState.infiniteStaminaButton = staminaButton
    uiState.attachKeyBox(staminaButton, "staminaKey", "Infinite Stamina")
    staminaButton.Activated:Connect(function()
        local enabled = uiState.setInfiniteStamina(not infiniteStaminaEnabled)
        saveBlacklist()
        notifyToggle("Infinite Stamina on", "Infinite Stamina off", enabled)
    end)
    uiState.setInfiniteStamina(infiniteStaminaEnabled)
end
do
    local button, update = createToggle(
        "Auto Pick Ups", 13, uiState.autoPrompt == true, uiState.combatGroups.main,
        "Instantly triggers every proximity prompt in range whose ActionText is 'Pick Up'."
    )
    uiState.autoPromptButton = button
    uiState.autoPromptUpdate = update
end
do
    local button, update = createToggle(
        "Anti Ragdoll Model", 21, false, uiState.combatGroups.main,
        "Press the key in the box or click to spawn a pipe that traps your character."
    )
    uiState.spawnModelButton = button
    uiState.spawnModelUpdate = update
    uiState.attachKeyBox(button, "spawnKey", "Anti Ragdoll Model")
end
do
    local KNOCKBACK_DAMP_TIME = 0.4
    local stateConn = nil
    local dampConn = nil
    uiState.ragdollTime = uiState.ragdollTime or 0.5
    -- 0 = knockback untouched, 1 = horizontal knockback fully cancelled
    if uiState.knockbackReduce == nil then
        uiState.knockbackReduce = 1
    end
    if uiState.ragdollTimeOn == nil then
        uiState.ragdollTimeOn = true
    end
    local function active()
        return uiState.ragdollTimeOn
    end
    local function stopDamp()
        if dampConn then
            dampConn:Disconnect()
            dampConn = nil
        end
    end
    local function startDamp(root, extra)
        if uiState.knockbackReduce <= 0 or not root then
            return
        end
        stopDamp()
        local character = root.Parent
        local startedAt = os.clock()
        local duration = (extra or 0) + KNOCKBACK_DAMP_TIME
        dampConn = RunService.Heartbeat:Connect(function()
            if not active() or not root.Parent or os.clock() - startedAt > duration then
                stopDamp()
                return
            end
            local keep = 1 - uiState.knockbackReduce
            -- all body parts: during a ragdoll the limbs fly off on their own
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") and not part.Anchored then
                    local v = part.AssemblyLinearVelocity
                    part.AssemblyLinearVelocity = Vector3.new(v.X * keep, v.Y, v.Z * keep)
                end
            end
        end)
    end
    local function isBadState(state)
        return state == Enum.HumanoidStateType.Ragdoll
            or state == Enum.HumanoidStateType.FallingDown
            or state == Enum.HumanoidStateType.PlatformStanding
    end
    local function recover(found)
        local character = found.Parent
        local root = character and character:FindFirstChild("HumanoidRootPart")
        found.PlatformStand = false
        found:ChangeState(Enum.HumanoidStateType.GettingUp)
        if root then
            root.Anchored = false
        end
        startDamp(root, 0)
    end
    local function handleBad(found)
        local wait_ = uiState.ragdollTimeOn and uiState.ragdollTime or 0
        -- cancel knockback already during the ragdoll, not only after getting up
        local rootNow = found.Parent and found.Parent:FindFirstChild("HumanoidRootPart")
        startDamp(rootNow, wait_)
        if wait_ <= 0 then
            recover(found)
            return
        end
        task.delay(wait_, function()
            if active() and found.Parent and isBadState(found:GetState()) then
                recover(found)
            end
        end)
    end
    local function detach()
        if stateConn then
            stateConn:Disconnect()
            stateConn = nil
        end
        stopDamp()
    end
    local function attach()
        detach()
        local character = player.Character
        local found = character and character:FindFirstChildOfClass("Humanoid")
        if not found then
            return
        end
        if isBadState(found:GetState()) then
            handleBad(found)
        end
        stateConn = found.StateChanged:Connect(function(_, newState)
            if active() and isBadState(newState) then
                handleBad(found)
            end
        end)
    end
    local function refresh()
        if active() then
            attach()
        else
            detach()
        end
    end
        player.CharacterAdded:Connect(function(character)
        if not active() then
            return
        end
        detach()
        task.spawn(function()
            character:WaitForChild("Humanoid", 10)
            if active() and player.Character == character then
                attach()
            end
        end)
    end)

    -- Ragdoll Time: toggle + slider (czas ragdolla w sekundach; 0 = bez ragdolla)
    local timeButton, timeUpdate = createToggle(
        "Ragdoll settings", 25, uiState.ragdollTimeOn, uiState.combatGroups.main,
        "Limits how long you stay ragdolled: you get up after the time set on the slider."
    )
    uiState.attachKeyBox(timeButton, "ragdollKey", "Ragdoll settings")
    function uiState.ragdollTimeSet(state)
        uiState.ragdollTimeOn = state and true or false
        timeUpdate(uiState.ragdollTimeOn)
        if uiState.ragdollSlidersRefresh then
            uiState.ragdollSlidersRefresh()
        end
        refresh()
        return uiState.ragdollTimeOn
    end
    timeButton.Activated:Connect(function()
        local on = uiState.ragdollTimeSet(not uiState.ragdollTimeOn)
        saveBlacklist()
        if uiState.notify then
            uiState.notify(on and "Ragdoll settings on" or "Ragdoll settings off",
                on and Color3.fromRGB(80, 220, 120) or COLORS.muted)
        end
    end)
    if uiState.makeSlider then
        uiState.ragdollSliderRows = {}
        uiState.ragdollSliderRows[1] = uiState.makeSlider(26, "Ragdoll duration", 0, 3, 0.05,
            function() return uiState.ragdollTime end,
            function(v) uiState.ragdollTime = v end,
            function(v) return string.format("%.2fs", v) end,
            function() end,
            "How long (seconds) you stay ragdolled when Ragdoll Time is on. 0 = get up instantly.",
            uiState.combatGroups.main)
        uiState.ragdollSliderRows[2] = uiState.makeSlider(27, "Ragdoll knockback", 0, 1, 0.05,
            function() return uiState.knockbackReduce end,
            function(v) uiState.knockbackReduce = v end,
            function(v)
                if v <= 0 then
                    return "Off"
                end
                return string.format("-%d%%", math.floor(v * 100 + 0.5))
            end,
            function() end,
            "How much of the horizontal knockback is cancelled right after you get up from a ragdoll. Off = no change, -100% = no knockback.",
            uiState.combatGroups.main)
        function uiState.ragdollSlidersRefresh()
            for _, row in ipairs(uiState.ragdollSliderRows) do
                row.Visible = uiState.ragdollTimeOn == true
            end
        end
        uiState.ragdollSlidersRefresh()
    end
    refresh()

    function uiState.antiRagdollUnload()
        uiState.ragdollTimeOn = false
        detach()
    end
end

-- Bigger Hitboxes: expands other players' HumanoidRootPart using the Aim-tab slider.
-- Original size, transparency, and collision are restored when disabled or unloaded.
do
    local originals = setmetatable({}, { __mode = "k" }) -- part -> original properties
    local conn = nil
    local acc = 0

    local function restorePart(part)
        local data = originals[part]
        originals[part] = nil
        if data and part.Parent then
            pcall(function()
                part.Size = data.size
                part.Transparency = data.transparency
                part.CanCollide = data.canCollide
            end)
        end
    end

    local function restoreAll()
        for part in pairs(originals) do
            restorePart(part)
        end
    end

    local function apply()
        local size = Vector3.new(uiState.rootSize, uiState.rootSize, uiState.rootSize)
        local seen = {}
        for _, other in ipairs(Players:GetPlayers()) do
            if other ~= player then
                local char = other.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                if root and root:IsA("BasePart") then
                    if uiState.isTeammate and uiState.isTeammate(other) then
                        restorePart(root)
                    else
                        seen[root] = true
                        if not originals[root] then
                            originals[root] = {
                                size = root.Size,
                                transparency = root.Transparency,
                                canCollide = root.CanCollide,
                            }
                        end
                        if root.Size ~= size then
                            root.Size = size
                        end
                        if root.Transparency ~= 0.7 then
                            root.Transparency = 0.7
                        end
                        if root.CanCollide then
                            root.CanCollide = false
                        end
                    end
                end
            end
        end
        for part in pairs(originals) do
            if not seen[part] then
                restorePart(part)
            end
        end
    end

    local function refresh()
        if uiState.rootSizeOn then
            if not conn then
                acc = 0
                conn = RunService.Heartbeat:Connect(function(dt)
                    acc += dt
                    if acc < 0.1 then
                        return
                    end
                    acc = 0
                    pcall(apply)
                end)
            end
            pcall(apply)
        else
            if conn then
                conn:Disconnect()
                conn = nil
            end
            restoreAll()
        end
    end

    local rootButton, rootUpdate = createToggle(
        "Bigger Hitboxes", 30, uiState.rootSizeOn, uiState.combatGroups.pvp,
        "Enlarges other players' HumanoidRootPart; your own character is never changed (teammates excluded when Blacklist Team is on)."
    )
    uiState.makeSlider(31, "Hitbox Size", 4, 30, 1,
        function() return uiState.rootSize end,
        function(v) uiState.rootSize = math.clamp(v, 4, 30) end,
        function(v) return string.format("%d", math.floor(v + 0.5)) end,
        function() end,
        "The square size applied to other players' HumanoidRootPart while Bigger Hitboxes is enabled.",
        uiState.combatGroups.pvp)
    do
        local note = Instance.new("TextLabel")
        note.Name = "BiggerHitboxesNote"
        note.LayoutOrder = 32
        note.Size = UDim2.new(1, 0, 0, 16)
        note.BackgroundTransparency = 1
        note.Text = "Doesnt work for gun / fists / push"
        note.FontFace = FontKit.Medium
        note.TextSize = 12
        note.TextColor3 = COLORS.muted -- onRepaint tylko rejestruje callback, wiec kolor ustawiamy od razu
        note.TextXAlignment = Enum.TextXAlignment.Left
        note.ZIndex = 4
        note.Parent = uiState.combatGroups.pvp
        local notePad = Instance.new("UIPadding")
        notePad.PaddingLeft = UDim.new(0, 12)
        notePad.Parent = note
        onRepaint(function()
            note.TextColor3 = COLORS.muted
        end)
    end
    function uiState.rootSizeSet(state)
        uiState.rootSizeOn = state and true or false
        rootUpdate(uiState.rootSizeOn)
        refresh()
        return uiState.rootSizeOn
    end
    rootButton.Activated:Connect(function()
        local on = uiState.rootSizeSet(not uiState.rootSizeOn)
        saveBlacklist()
        if uiState.notify then
            uiState.notify(on and "Bigger Hitboxes on" or "Bigger Hitboxes off",
                on and Color3.fromRGB(80, 220, 120) or COLORS.muted)
        end
    end)
    refresh()

    function uiState.rootSizeUnload()
        uiState.rootSizeOn = false
        if conn then
            conn:Disconnect()
            conn = nil
        end
        restoreAll()
    end
end
do
    uiState.autoPunchOn = false
    uiState.autoPunchRadius = 6
    local AP_INTERVAL = 0.2
    local AP_TOOLS = { "Fists", "Knife" }
    local conn = nil
    local lastClick = 0
    local clicking = false

    local function hasToolEquipped()
        local char = player.Character
        if not char then
            return false
        end
        for _, toolName in ipairs(AP_TOOLS) do
            local tool = char:FindFirstChild(toolName)
            if tool and tool:IsA("Tool") then
                return true
            end
        end
        return false
    end

    local function playerInRadius()
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then
            return false
        end
        for _, other in ipairs(Players:GetPlayers()) do
            if other ~= player and not (uiState.isTeammate and uiState.isTeammate(other)) then
                local oChar = other.Character
                local oRoot = oChar and oChar:FindFirstChild("HumanoidRootPart")
                local oHum = oChar and oChar:FindFirstChildOfClass("Humanoid")
                if oRoot and oHum and oHum.Health > 0
                    and (oRoot.Position - root.Position).Magnitude <= uiState.autoPunchRadius
                then
                    return true
                end
            end
        end
        return false
    end

    local function clickScreenCenter()
        local camera = workspace.CurrentCamera
        if not camera or clicking then
            return
        end
        clicking = true
        local size = camera.ViewportSize
        local x, y = size.X / 2, size.Y / 2
        task.spawn(function()
            pcall(function()
                VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 0)
            end)
            task.wait()
            pcall(function()
                VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 0)
            end)
            clicking = false
        end)
    end

    local function tick()
        local now = os.clock()
        if now - lastClick < AP_INTERVAL then
            return
        end
        if hasToolEquipped() and playerInRadius() then
            lastClick = now
            clickScreenCenter()
        end
    end

    local punchButton, punchUpdate = createToggle(
        "Auto Hit", 32, false, uiState.combatGroups.pvp,
        "While Fists or Knife is equipped and a player is inside the radius, clicks the middle of the screen every 0.2 s."
    )
    uiState.makeSlider(33, "Hit radius", 3, 30, 1,
        function() return uiState.autoPunchRadius end,
        function(v) uiState.autoPunchRadius = v end,
        function(v) return string.format("%d studs", math.floor(v + 0.5)) end,
        function() end,
        "How close (in studs) a player must be for Auto Hit to click.",
        uiState.combatGroups.pvp)

    function uiState.autoPunchSet(state)
        uiState.autoPunchOn = state and true or false
        punchUpdate(uiState.autoPunchOn)
        if conn then
            conn:Disconnect()
            conn = nil
        end
        if uiState.autoPunchOn then
            conn = RunService.Heartbeat:Connect(tick)
        end
        return uiState.autoPunchOn
    end
    punchButton.Activated:Connect(function()
        local on = uiState.autoPunchSet(not uiState.autoPunchOn)
        if uiState.notify then
            uiState.notify(on and "Auto Hit on" or "Auto Hit off",
                on and Color3.fromRGB(80, 220, 120) or COLORS.muted)
        end
    end)
    function uiState.autoPunchUnload()
        uiState.autoPunchSet(false)
    end
end
local dropdownButton = Instance.new("TextButton")
dropdownButton.Name = "TargetDropdown"
dropdownButton.LayoutOrder = 7
dropdownButton.Size = UDim2.new(1, 0, 0, 30)
dropdownButton.BackgroundColor3 = COLORS.row
dropdownButton.BorderSizePixel = 0
dropdownButton.Text = ""
dropdownButton.AutoButtonColor = false
dropdownButton.ZIndex = 3
dropdownButton.Parent = uiState.combatGroups.pvp
addCorner(dropdownButton, 6)
addDepth(dropdownButton)
addHover(dropdownButton)
local dropdownLabel = Instance.new("TextLabel")
dropdownLabel.Name = "TargetLabel"
dropdownLabel.Size = UDim2.new(1, -60, 1, 0)
dropdownLabel.Position = UDim2.fromOffset(12, 0)
dropdownLabel.BackgroundTransparency = 1
dropdownLabel.TextColor3 = COLORS.text
dropdownLabel.TextSize = 14
dropdownLabel.FontFace = FontKit.Medium
dropdownLabel.TextXAlignment = Enum.TextXAlignment.Left
dropdownLabel.TextTruncate = Enum.TextTruncate.AtEnd
dropdownLabel.RichText = true
dropdownLabel.Text = "Target   Any in FOV"
dropdownLabel.ZIndex = 4
dropdownLabel.Parent = dropdownButton
onRepaint(function()
    dropdownButton.BackgroundColor3 = COLORS.row
    dropdownLabel.TextColor3 = COLORS.text
end)
local dropdownArrow = Instance.new("TextLabel")
dropdownArrow.AnchorPoint = Vector2.new(1, 0.5)
dropdownArrow.Size = UDim2.fromOffset(16, 16)
dropdownArrow.Position = UDim2.new(1, -10, 0.5, 0) dropdownArrow.BackgroundTransparency = 1
dropdownArrow.Text = "▼"
dropdownArrow.Font = Enum.Font.Arial
dropdownArrow.TextSize = 8
dropdownArrow.TextColor3 = COLORS.muted
dropdownArrow.ZIndex = 4
dropdownArrow.Parent = dropdownButton
onRepaint(function()
    dropdownArrow.TextColor3 = COLORS.muted
end)
local listFrame = Instance.new("Frame")
listFrame.Name = "PlayerList"
listFrame.Size = UDim2.new(1, -24, 0, 290)
listFrame.Position = UDim2.fromOffset(12, 394)
listFrame.BackgroundColor3 = COLORS.panel
listFrame.BorderSizePixel = 0
listFrame.Visible = false
listFrame.ZIndex = 10
listFrame.Parent = uiState.content
addCorner(listFrame, 8)
do
    local dd = { query = "", maxHeight = 290 }
    uiState.dd = dd
        function dd.rgb(c)
        return string.format("rgb(%d,%d,%d)",
            math.floor(c.R * 255 + 0.5),
            math.floor(c.G * 255 + 0.5),
            math.floor(c.B * 255 + 0.5))
    end
    function dd.esc(s)
        s = string.gsub(s, "&", "&amp;")
        s = string.gsub(s, "<", "&lt;")
        s = string.gsub(s, ">", "&gt;")
        return s
    end
        function dd.matches(p)
        local q = dd.query
        if q == "" then
            return true
        end
        return string.find(string.lower(p.DisplayName), q, 1, true) ~= nil
            or string.find(string.lower(p.Name), q, 1, true) ~= nil
    end
    local listStroke = Instance.new("UIStroke")
    listStroke.Color = COLORS.border
    listStroke.Thickness = 1
    listStroke.Parent = listFrame
        local searchHolder = Instance.new("Frame")
    searchHolder.Name = "SearchHolder"
    searchHolder.Position = UDim2.fromOffset(6, 6)
    searchHolder.Size = UDim2.new(1, -12, 0, 28)
    searchHolder.BackgroundColor3 = COLORS.row
    searchHolder.BorderSizePixel = 0
    searchHolder.ZIndex = 11
    searchHolder.Parent = listFrame
    addCorner(searchHolder, 6)
    local searchStroke = Instance.new("UIStroke")
    searchStroke.Color = COLORS.border
    searchStroke.Thickness = 1
    searchStroke.Parent = searchHolder
    local searchBox = Instance.new("TextBox")
    searchBox.Name = "SearchBox"
    searchBox.Position = UDim2.fromOffset(10, 0)
    searchBox.Size = UDim2.new(1, -36, 1, 0)
    searchBox.BackgroundTransparency = 1
    searchBox.BorderSizePixel = 0
    searchBox.FontFace = FontKit.Medium
    searchBox.TextSize = 14
    searchBox.TextColor3 = COLORS.text
    searchBox.PlaceholderText = "Search player..."
    searchBox.PlaceholderColor3 = COLORS.muted
    searchBox.Text = ""
    searchBox.ClearTextOnFocus = false
    searchBox.TextXAlignment = Enum.TextXAlignment.Left
    searchBox.ZIndex = 12
    searchBox.Parent = searchHolder
    local clearBtn = Instance.new("TextButton")
    clearBtn.Name = "ClearSearch"
    clearBtn.AnchorPoint = Vector2.new(1, 0.5)
    clearBtn.Position = UDim2.new(1, -4, 0.5, 0)
    clearBtn.Size = UDim2.fromOffset(22, 22)
    clearBtn.BackgroundTransparency = 1
    clearBtn.AutoButtonColor = false
    clearBtn.FontFace = FontKit.Medium
    clearBtn.TextSize = 20
    clearBtn.Text = "×"
    clearBtn.TextColor3 = COLORS.muted
    clearBtn.Visible = false
    clearBtn.ZIndex = 13
    clearBtn.Parent = searchHolder
    searchBox.Focused:Connect(function()
        searchStroke.Color = COLORS.accent
    end)
    searchBox.FocusLost:Connect(function()
        searchStroke.Color = COLORS.border
    end)
    clearBtn.Activated:Connect(function()
        searchBox.Text = ""
        searchBox:CaptureFocus()
    end)
        local scroll = Instance.new("ScrollingFrame")
    scroll.Name = "Scroll"
    scroll.Position = UDim2.fromOffset(0, 40)
    scroll.Size = UDim2.new(1, 0, 1, -40)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = COLORS.accent
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.ZIndex = 11
    scroll.Parent = listFrame
    local listLayout = Instance.new("UIListLayout")
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Padding = UDim.new(0, 2)
    listLayout.Parent = scroll
    local listPadding = Instance.new("UIPadding")
    listPadding.PaddingTop = UDim.new(0, 2)
    listPadding.PaddingBottom = UDim.new(0, 4)
    listPadding.PaddingLeft = UDim.new(0, 6)
    listPadding.PaddingRight = UDim.new(0, 6)
    listPadding.Parent = scroll
        local emptyLabel = Instance.new("TextLabel")
    emptyLabel.Name = "Empty"
    emptyLabel.LayoutOrder = 1
    emptyLabel.Size = UDim2.new(1, 0, 0, 28)
    emptyLabel.BackgroundTransparency = 1
    emptyLabel.FontFace = FontKit.Regular
    emptyLabel.TextSize = 13
    emptyLabel.TextColor3 = COLORS.muted
    emptyLabel.Text = "No players found"
    emptyLabel.Visible = false
    emptyLabel.ZIndex = 12
    emptyLabel.Parent = scroll
        function dd.fit()
        local h = 40 + listLayout.AbsoluteContentSize.Y + 8
        listFrame.Size = UDim2.new(1, -24, 0, math.clamp(h, 96, dd.maxHeight))
    end
    listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(dd.fit)
        function dd.makeRow(rowName, order, text, active, textColor, onClick)
        local option = Instance.new("TextButton")
        option.Name = rowName
        option.LayoutOrder = order
        option.Size = UDim2.new(1, 0, 0, 28)
        option.BackgroundColor3 = active and COLORS.selected or COLORS.rowHover
        option.BackgroundTransparency = active and 0 or 1
        option.BorderSizePixel = 0
        option.AutoButtonColor = false
        option.RichText = true
        option.Text = text
        option.TextColor3 = textColor or COLORS.text
        option.TextSize = 14
        option.FontFace = active and FontKit.SemiBold or FontKit.Medium
        option.TextXAlignment = Enum.TextXAlignment.Left
        option.TextTruncate = Enum.TextTruncate.AtEnd
        option.ZIndex = 12
        option.Parent = scroll
        addCorner(option, 6)
        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 12)
        pad.PaddingRight = UDim.new(0, 8)
        pad.Parent = option
        if active then
                        local bar = Instance.new("Frame")
            bar.AnchorPoint = Vector2.new(0, 0.5)
            bar.Position = UDim2.new(0, -9, 0.5, 0)
            bar.Size = UDim2.new(0, 3, 0.6, 0)
            bar.BackgroundColor3 = COLORS.accent
            bar.BorderSizePixel = 0
            bar.ZIndex = 13
            bar.Parent = option
            addCorner(bar, 2)
        else
            option.MouseEnter:Connect(function()
                TweenService:Create(option, TWEEN_FAST, { BackgroundTransparency = 0 }):Play()
            end)
            option.MouseLeave:Connect(function()
                TweenService:Create(option, TWEEN_FAST, { BackgroundTransparency = 1 }):Play()
            end)
        end
        if not dd.firstClick then
            dd.firstClick = onClick         end
        option.Activated:Connect(onClick)
        return option
    end
    dd.scroll = scroll
    dd.searchBox = searchBox
    dd.clearBtn = clearBtn
    dd.emptyLabel = emptyLabel
    onRepaint(function()
        listFrame.BackgroundColor3 = COLORS.panel
        listStroke.Color = COLORS.border
        searchHolder.BackgroundColor3 = COLORS.row
        searchStroke.Color = searchBox:IsFocused() and COLORS.accent or COLORS.border
        searchBox.TextColor3 = COLORS.text
        searchBox.PlaceholderColor3 = COLORS.muted
        clearBtn.TextColor3 = COLORS.muted
        emptyLabel.TextColor3 = COLORS.muted
        scroll.ScrollBarImageColor3 = COLORS.accent
    end)
end
local notify
do
local activeNotifications = {}
local NOTIF_WIDTH = 250
local NOTIF_HEIGHT = 50
local NOTIF_DURATION = 3
local NOTIF_GAP = 8
local NOTIF_BG_ALPHA = 0.14
local NOTIF_GREEN = Color3.fromRGB(80, 220, 120) local NOTIF_RED = Color3.fromRGB(255, 85, 85)    local NOTIF_WHITE = Color3.fromRGB(255, 255, 255)
local NOTIF_GREEN_TEXT = Color3.fromRGB(150, 232, 170)
local NOTIF_RED_TEXT = Color3.fromRGB(255, 150, 150)
local NOTIF_TITLE_TINT = 0.55
local function relayoutNotifications()
    for index, note in ipairs(activeNotifications) do
        local slotY = 12 + (index - 1) * (NOTIF_HEIGHT + NOTIF_GAP)
        TweenService:Create(note, TWEEN_FAST, {
            Position = UDim2.new(1, -(NOTIF_WIDTH + 12), 1, -(slotY + NOTIF_HEIGHT)),
        }):Play()
    end
end
function notify(text, textColor)
        if not notificationsEnabled then
        return
    end
    local index = #activeNotifications + 1
    local slotY = 12 + (index - 1) * (NOTIF_HEIGHT + NOTIF_GAP)
    local title = text
    local subtitle = nil
    local subtitleColor = nil
    local lineColor = COLORS.accent
    local titleColor = NOTIF_WHITE
    if textColor == NOTIF_GREEN or textColor == COLORS.muted then
        local isOn = textColor == NOTIF_GREEN
        local base = string.match(text, isOn and "^(.-) on$" or "^(.-) off$")
        if base and base ~= "" then
            title = base
            subtitle = isOn and "Enabled" or "Disabled"
        end
        local stateText = isOn and NOTIF_GREEN_TEXT or NOTIF_RED_TEXT
        subtitleColor = stateText
        titleColor = NOTIF_WHITE:Lerp(stateText, NOTIF_TITLE_TINT)
        lineColor = isOn and NOTIF_GREEN or NOTIF_RED
    elseif textColor == NOTIF_RED then
        lineColor = NOTIF_RED
        titleColor = NOTIF_WHITE:Lerp(NOTIF_RED_TEXT, NOTIF_TITLE_TINT)
    end
        do
        local soundKind = "notify"
        if textColor == NOTIF_GREEN then
            soundKind = "notifyOn"
        elseif textColor == COLORS.muted then
            soundKind = "notifyOff"
        elseif textColor == NOTIF_RED then
            soundKind = "notifyError"
        end
        if uiState.playUiSound and (uiState.uiCompact or uiState.uiHidden) then
            uiState.playUiSound(soundKind)
        end
    end
    local note = Instance.new("Frame")
    note.Name = "Notification"
    note.Size = UDim2.fromOffset(NOTIF_WIDTH, NOTIF_HEIGHT)
    note.BackgroundColor3 = COLORS.panel
    note.BorderSizePixel = 0
    note.ZIndex = 30
    note.Parent = gui
    addCorner(note, 14)
    local noteScale = Instance.new("UIScale")
    noteScale.Scale = 0.94
    noteScale.Parent = note
        local tint = Instance.new("Frame")
    tint.Name = "Tint"
    tint.Size = UDim2.fromScale(1, 1)
    tint.BackgroundColor3 = NOTIF_WHITE     tint.BorderSizePixel = 0
    tint.Active = false
    tint.ZIndex = 30
    tint.Parent = note
    addCorner(tint, 14)
    local tintGradient = Instance.new("UIGradient")
    tintGradient.Rotation = 135
    tintGradient.Color = uiState.getPanelGradientColor
        and uiState.getPanelGradientColor()
        or ColorSequence.new(COLORS.accent)
    tintGradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.62),
        NumberSequenceKeypoint.new(1, 0.88),
    })
    tintGradient.Parent = tint
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.BackgroundTransparency = 1
    titleLabel.FontFace = FontKit.SemiBold
    titleLabel.TextSize = 13
    titleLabel.TextColor3 = titleColor
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Text = title
    titleLabel.ZIndex = 31
    titleLabel.Active = false
    if subtitle then
        titleLabel.Position = UDim2.fromOffset(16, 9)
        titleLabel.Size = UDim2.new(1, -32, 0, 16)
        titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    else
                titleLabel.Position = UDim2.fromOffset(16, 0)
        titleLabel.Size = UDim2.new(1, -32, 1, -8)
        titleLabel.TextYAlignment = Enum.TextYAlignment.Center
        titleLabel.TextWrapped = true
        titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    end
    titleLabel.Parent = note
    local subLabel = nil
    if subtitle then
        subLabel = Instance.new("TextLabel")
        subLabel.Name = "Subtitle"
        subLabel.Position = UDim2.fromOffset(16, 26)
        subLabel.Size = UDim2.new(1, -32, 0, 14)
        subLabel.BackgroundTransparency = 1
        subLabel.FontFace = FontKit.Medium
        subLabel.TextSize = 11
        subLabel.TextColor3 = subtitleColor
        subLabel.TextXAlignment = Enum.TextXAlignment.Left
        subLabel.Text = subtitle
        subLabel.ZIndex = 31
        subLabel.Active = false
        subLabel.Parent = note
    end
        local track = Instance.new("Frame")
    track.Name = "Track"
    track.AnchorPoint = Vector2.new(0, 1)
    track.Position = UDim2.new(0, 14, 1, -5)
    track.Size = UDim2.new(1, -28, 0, 2)
    track.BackgroundColor3 = NOTIF_WHITE
    track.BackgroundTransparency = 1
    track.BorderSizePixel = 0
    track.ZIndex = 31
    track.Parent = note
    addCorner(track, 1)
        local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.fromScale(1, 1)
    fill.BackgroundColor3 = NOTIF_WHITE     fill.BackgroundTransparency = 1
    fill.BorderSizePixel = 0
    fill.ZIndex = 32
    fill.Parent = track
    addCorner(fill, 1)
    local fillGradient = Instance.new("UIGradient")
    fillGradient.Color = ColorSequence.new(lineColor, lineColor:Lerp(NOTIF_WHITE, 0.3))
    fillGradient.Parent = fill
        note.Position = UDim2.new(1, 12, 1, -(slotY + NOTIF_HEIGHT))
    note.BackgroundTransparency = 1
    tint.BackgroundTransparency = 1
    titleLabel.TextTransparency = 1
    if subLabel then
        subLabel.TextTransparency = 1
    end
    table.insert(activeNotifications, note)
        local enter = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    TweenService:Create(note, enter, {
        Position = UDim2.new(1, -(NOTIF_WIDTH + 12), 1, -(slotY + NOTIF_HEIGHT)),
        BackgroundTransparency = NOTIF_BG_ALPHA,
    }):Play()
    TweenService:Create(noteScale, enter, { Scale = 1 }):Play()
    TweenService:Create(tint, TWEEN_FAST, { BackgroundTransparency = 0 }):Play()
    TweenService:Create(titleLabel, TWEEN_FAST, { TextTransparency = 0 }):Play()
    if subLabel then
        TweenService:Create(subLabel, TWEEN_FAST, { TextTransparency = 0 }):Play()
    end
    TweenService:Create(track, TWEEN_FAST, { BackgroundTransparency = 0.9 }):Play()
    TweenService:Create(fill, TWEEN_FAST, { BackgroundTransparency = 0 }):Play()
        TweenService:Create(fill, TweenInfo.new(NOTIF_DURATION, Enum.EasingStyle.Linear), {
        Size = UDim2.fromScale(0, 1),
    }):Play()
    task.delay(NOTIF_DURATION, function()
                local exit = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        TweenService:Create(note, exit, {
            Position = UDim2.new(1, 12, note.Position.Y.Scale, note.Position.Y.Offset),
            BackgroundTransparency = 1,
        }):Play()
        TweenService:Create(noteScale, exit, { Scale = 0.96 }):Play()
        TweenService:Create(tint, exit, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(titleLabel, exit, { TextTransparency = 1 }):Play()
        if subLabel then
            TweenService:Create(subLabel, exit, { TextTransparency = 1 }):Play()
        end
        TweenService:Create(track, exit, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(fill, exit, { BackgroundTransparency = 1 }):Play()
        task.wait(0.3)
        local noteIndex = table.find(activeNotifications, note)
        if noteIndex then
            table.remove(activeNotifications, noteIndex)
        end
        relayoutNotifications()
        note:Destroy()
    end)
end
end
uiState.notify = notify
local function notifyToggle(onText, offText, state)
    notify(state and onText or offText,
        state and Color3.fromRGB(80, 220, 120) or COLORS.muted)
end
do
local splitButton, updateSplit =
    createToggle("Auto Split Second", 1, autoSplitSecondEnabled, splitPage)
local manualButton, updateManual =
    createToggle("Manual", 2, false, splitPage)
uiState.splitUpdate = updateSplit
uiState.manualUpdate = updateManual
local splitManualMode = false
local splitHintLabel = Instance.new("TextLabel")
splitHintLabel.Name = "SplitHint"
splitHintLabel.LayoutOrder = 0
splitHintLabel.Size = UDim2.new(1, 0, 0, 22)
splitHintLabel.BackgroundTransparency = 1
splitHintLabel.FontFace = FontKit.Medium
splitHintLabel.TextSize = 12
splitHintLabel.TextColor3 = COLORS.muted
splitHintLabel.TextXAlignment = Enum.TextXAlignment.Left
splitHintLabel.Text = "Move your cursor over the split second button!"
splitHintLabel.ZIndex = 4
splitHintLabel.Parent = splitPage
onRepaint(function()
    splitHintLabel.TextColor3 = COLORS.muted
end)
local targetRow = Instance.new("Frame")
targetRow.Name = "SplitTargetRow"
targetRow.LayoutOrder = 3
targetRow.Size = UDim2.new(1, 0, 0, 30)
targetRow.BackgroundColor3 = COLORS.row
targetRow.BorderSizePixel = 0
targetRow.ZIndex = 3
targetRow.Visible = splitManualMode targetRow.Parent = splitPage
addCorner(targetRow, 6)
local targetLabel = Instance.new("TextLabel")
targetLabel.Size = UDim2.new(0, 80, 1, 0)
targetLabel.Position = UDim2.fromOffset(10, 0)
targetLabel.BackgroundTransparency = 1
targetLabel.FontFace = FontKit.Medium
targetLabel.TextSize = 14
targetLabel.TextColor3 = COLORS.text
targetLabel.TextXAlignment = Enum.TextXAlignment.Left
targetLabel.Text = "Target"
targetLabel.ZIndex = 4
targetLabel.Parent = targetRow
local targetBox = Instance.new("TextBox")
targetBox.Name = "SplitTargetBox"
targetBox.AnchorPoint = Vector2.new(1, 0.5)
targetBox.Position = UDim2.new(1, -8, 0.5, 0)
targetBox.Size = UDim2.new(0, 110, 0, 22)
targetBox.BackgroundColor3 = COLORS.panel
targetBox.BorderSizePixel = 0
targetBox.FontFace = FontKit.Medium
targetBox.TextSize = 13
targetBox.TextColor3 = COLORS.text
targetBox.PlaceholderText = "e.g. 88.8"
targetBox.PlaceholderColor3 = COLORS.muted
targetBox.Text = ""
targetBox.ClearTextOnFocus = false
targetBox.TextXAlignment = Enum.TextXAlignment.Center
targetBox.ZIndex = 4
targetBox.Parent = targetRow
addCorner(targetBox, 4)
local splitDebugLabel = Instance.new("TextLabel")
splitDebugLabel.Name = "SplitDebug"
splitDebugLabel.LayoutOrder = 4
splitDebugLabel.Size = UDim2.new(1, 0, 0, 22)
splitDebugLabel.BackgroundTransparency = 1
splitDebugLabel.FontFace = FontKit.Medium
splitDebugLabel.TextSize = 12
splitDebugLabel.TextColor3 = COLORS.muted
splitDebugLabel.TextXAlignment = Enum.TextXAlignment.Left
splitDebugLabel.Text = "Clock: (none)"
splitDebugLabel.ZIndex = 4
splitDebugLabel.Parent = splitPage
onRepaint(function()
    splitDebugLabel.TextColor3 = COLORS.muted
end)
local splitCommandDebug = Instance.new("TextLabel")
splitCommandDebug.Name = "SplitCommandDebug"
splitCommandDebug.LayoutOrder = 5
splitCommandDebug.Size = UDim2.new(1, 0, 0, 22)
splitCommandDebug.BackgroundTransparency = 1
splitCommandDebug.FontFace = FontKit.Medium
splitCommandDebug.TextSize = 12
splitCommandDebug.TextColor3 = COLORS.muted
splitCommandDebug.TextXAlignment = Enum.TextXAlignment.Left
splitCommandDebug.Text = "Command: -"
splitCommandDebug.ZIndex = 4
splitCommandDebug.Parent = splitPage
onRepaint(function()
    splitCommandDebug.TextColor3 = COLORS.muted
end)
local splitStatusLabel = Instance.new("TextLabel")
splitStatusLabel.Name = "SplitStatus"
splitStatusLabel.LayoutOrder = 6
splitStatusLabel.Size = UDim2.new(1, 0, 0, 22)
splitStatusLabel.BackgroundTransparency = 1
splitStatusLabel.FontFace = FontKit.Medium
splitStatusLabel.TextSize = 12
splitStatusLabel.TextColor3 = COLORS.muted
splitStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
splitStatusLabel.Text = "Status: -"
splitStatusLabel.ZIndex = 4
splitStatusLabel.Parent = splitPage
onRepaint(function()
    splitStatusLabel.TextColor3 = COLORS.muted
end)
local offsetButton, updateOffset =
    createToggle("Offset", 7, false, splitPage)
local splitOffsetEnabled = false
local splitOffset = 0
local OFFSET_MIN, OFFSET_MAX, OFFSET_STEP = -0.10, 0.10, 0.01
local offsetRow = Instance.new("Frame")
offsetRow.Name = "OffsetRow"
offsetRow.LayoutOrder = 8
offsetRow.Size = UDim2.new(1, 0, 0, 30)
offsetRow.BackgroundColor3 = COLORS.row
offsetRow.BorderSizePixel = 0
offsetRow.ZIndex = 3
offsetRow.Parent = splitPage
addCorner(offsetRow, 6)
local offsetLabel = Instance.new("TextLabel")
offsetLabel.Size = UDim2.new(0, 56, 1, 0)
offsetLabel.Position = UDim2.fromOffset(10, 0)
offsetLabel.BackgroundTransparency = 1
offsetLabel.FontFace = FontKit.Medium
offsetLabel.TextSize = 14
offsetLabel.TextColor3 = COLORS.text
offsetLabel.TextXAlignment = Enum.TextXAlignment.Left
offsetLabel.Text = "Offset"
offsetLabel.ZIndex = 4
offsetLabel.Parent = offsetRow
local offsetTrack = Instance.new("Frame")
offsetTrack.Name = "OffsetTrack"
offsetTrack.AnchorPoint = Vector2.new(0, 0.5)
offsetTrack.Position = UDim2.new(0, 70, 0.5, 0)
offsetTrack.Size = UDim2.new(1, -135, 0, 6)
offsetTrack.BackgroundColor3 = COLORS.panel
offsetTrack.BorderSizePixel = 0
offsetTrack.ZIndex = 4
offsetTrack.Parent = offsetRow
addCorner(offsetTrack, 3)
local offsetFill = Instance.new("Frame")
offsetFill.Name = "OffsetFill"
offsetFill.Size = UDim2.new(0.5, 0, 1, 0) offsetFill.BackgroundColor3 = COLORS.slider
offsetFill.BorderSizePixel = 0
offsetFill.ZIndex = 5
offsetFill.Parent = offsetTrack
addCorner(offsetFill, 3)
onRepaint(function()
    offsetFill.BackgroundColor3 = COLORS.slider
end)
local offsetKnob = Instance.new("Frame")
offsetKnob.Name = "OffsetKnob"
offsetKnob.AnchorPoint = Vector2.new(0.5, 0.5)
offsetKnob.Position = UDim2.new(0.5, 0, 0.5, 0) offsetKnob.Size = UDim2.new(0, 10, 0, 14)
offsetKnob.BackgroundColor3 = COLORS.text
offsetKnob.BorderSizePixel = 0
offsetKnob.ZIndex = 6
offsetKnob.Parent = offsetTrack
addCorner(offsetKnob, 3)
local offsetValue = Instance.new("TextLabel")
offsetValue.Name = "OffsetValue"
offsetValue.AnchorPoint = Vector2.new(1, 0.5)
offsetValue.Position = UDim2.new(1, -8, 0.5, 0)
offsetValue.Size = UDim2.new(0, 55, 0, 22)
offsetValue.BackgroundTransparency = 1
offsetValue.FontFace = FontKit.SemiBold
offsetValue.TextSize = 13
offsetValue.TextColor3 = COLORS.text
offsetValue.TextXAlignment = Enum.TextXAlignment.Right
offsetValue.Text = "+0.00"
offsetValue.ZIndex = 4
offsetValue.Parent = offsetRow
onRepaint(function()
    offsetRow.BackgroundColor3 = COLORS.row
    offsetLabel.TextColor3 = COLORS.text
    offsetValue.TextColor3 = COLORS.text
end)
local function formatOffset(value)
    if value >= 0 then
        return string.format("+%.2f", value)
    end
    return string.format("-%.2f", -value)
end
local function setSplitOffset(value)
    value = math.clamp(value, OFFSET_MIN, OFFSET_MAX)
        value = math.floor(value / OFFSET_STEP + 0.5) * OFFSET_STEP
    splitOffset = value
    local rel = (value - OFFSET_MIN) / (OFFSET_MAX - OFFSET_MIN)
    offsetKnob.Position = UDim2.new(rel, 0, 0.5, 0)
    offsetFill.Size = UDim2.new(rel, 0, 1, 0)
    offsetValue.Text = formatOffset(value)
end
setSplitOffset(0)
local offsetDragging = false
local function offsetFromInput(x)
    local rel = (x - offsetTrack.AbsolutePosition.X)
        / math.max(offsetTrack.AbsoluteSize.X, 1)
    setSplitOffset(OFFSET_MIN + math.clamp(rel, 0, 1)
        * (OFFSET_MAX - OFFSET_MIN))
end
offsetTrack.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
    then
        offsetDragging = true
        offsetFromInput(input.Position.X)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if offsetDragging
        and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch)
    then
        offsetFromInput(input.Position.X)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
    then
        offsetDragging = false
    end
end)
offsetButton.Activated:Connect(function()
    splitOffsetEnabled = not splitOffsetEnabled
    updateOffset(splitOffsetEnabled)
    notifyToggle("Offset on (" .. formatOffset(splitOffset) .. ")",
        "Offset off", splitOffsetEnabled)
end)
function uiState.setManual(value)
    splitManualMode = value and true or false
    updateManual(splitManualMode)
    targetRow.Visible = splitManualMode
end
manualButton.Activated:Connect(function()
    splitManualMode = not splitManualMode
    updateManual(splitManualMode)
    targetRow.Visible = splitManualMode
    notifyToggle("Manual target", "Command target", splitManualMode)
end)
splitButton.Activated:Connect(function()
    autoSplitSecondEnabled = not autoSplitSecondEnabled
    updateSplit(autoSplitSecondEnabled)
    notifyToggle("Auto Split Second on", "Auto Split Second off",
        autoSplitSecondEnabled)
end)
local splitCommandTarget = nil
function clearSplitCommandTarget()
    if splitCommandTarget ~= nil then
        splitCommandTarget = nil
        splitCommandDebug.Text = "Command: (none)"
    end
end
function setSplitCommandTarget(capturedText)
        local value = tonumber((capturedText:gsub("%.+$", "")))
    if value then
        splitCommandTarget = value
        splitCommandDebug.Text = "Command: stop at " .. value
    else
        splitCommandDebug.Text = "Command: " .. capturedText .. " (invalid)"
    end
end
local function getNearestClock()
    local timeTables = workspace:FindFirstChild("TimeTables")
    local character = player.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not timeTables or not myRoot then
        return nil, nil
    end
    local nearest = nil
    local nearestDistance = math.huge
    for _, inst in ipairs(timeTables:GetChildren()) do
                if inst.Name:lower():match("^timetable%d+$") then
            if inst:IsA("PVInstance") then
                local distance = (inst:GetPivot().Position - myRoot.Position).Magnitude
                if distance < nearestDistance then
                    nearestDistance = distance
                    nearest = inst
                end
            end
        end
    end
    if not nearest then
        return nil, nil
    end
    local screen = nearest:FindFirstChild("ClockScreen", true)
    local clockGui = screen and screen:FindFirstChild("Gui")
    local digits = clockGui and clockGui:FindFirstChild("Digits")
    return nearest.Name, digits
end
local function parseDigitsText(text)
    if type(text) ~= "string" then
        return nil
    end
    local cleaned = text:gsub(":", "."):gsub(",", ".")
    return tonumber(cleaned:match("^%s*(%d+%.?%d*)%s*$"))
end
local function sendMouseClick()
    local mousePos = UserInputService:GetMouseLocation()
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(mousePos.X, mousePos.Y, 0, true, game, 0)
    end)
    task.wait()
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(mousePos.X, mousePos.Y, 0, false, game, 0)
    end)
end
local splitArmed = true
local splitHeartbeat
local splitWasOn = false
splitHeartbeat = RunService.Heartbeat:Connect(function()
    if not gui.Parent then
        splitHeartbeat:Disconnect()         return
    end
            if not autoSplitSecondEnabled then
        if splitWasOn then
            splitWasOn = false
            splitDebugLabel.Text = "Clock: (Auto Split Second off)"
            splitStatusLabel.Text = "Status: off"
        end
        return
    end
    if not splitWasOn then
        splitWasOn = true
        splitArmed = true     end
    local timetableName, digits = getNearestClock()
    local text = digits and digits.Text or ""
    if timetableName then
        splitDebugLabel.Text = "Clock (" .. timetableName .. "): "
            .. (text ~= "" and text or "(none)")
    else
        splitDebugLabel.Text = "Clock: (no timetable)"
    end
    local value = parseDigitsText(text)
    local status
    if value == 88.88 then
        splitArmed = true         status = "pre-round (88.88), waiting"
    elseif value then
                                local target
        if splitManualMode then
            target = tonumber((targetBox.Text:gsub(",", ".")))
        else
            target = splitCommandTarget
        end
        if target and splitOffsetEnabled then
            target = target + splitOffset
        end
        if not target then
            status = splitManualMode and "enter target"
                or "waiting for command (stop the clock at N)"
        elseif not splitArmed then
            status = "clicked, waiting for clock reset"
        elseif value + SPLIT_CLICK_LEAD >= target then
            splitArmed = false
            if not splitManualMode then
                splitCommandTarget = nil
            end
            status = "CLICK @ " .. text
            task.spawn(function()
                sendMouseClick()
                notify("Auto Split: click @ " .. text)
            end)
        else
            status = string.format("waiting: %.2f < %g", value, target)
        end
    else
        status = "can't read clock (bad format?)"
    end
    splitStatusLabel.Text = "Status: " .. status
end)
end
local function stopLock()
    lockActive = false
    lockedTarget = nil
    lockedHumanoid = nil
    targetVisibleNow = false
    uiState.fovCircle.Visible = false
    uiState.fovStateName = nil
    uiState.setCameraInputBlock(false)
    RunService:UnbindFromRenderStep(RENDER_BIND_NAME)
end
local visibilityParams = RaycastParams.new()
visibilityParams.FilterType = Enum.RaycastFilterType.Exclude
visibilityParams.IgnoreWater = true
local visibilityCharacter = nil
local function canSeeTarget(targetCharacter, myCharacter, targetRoot)
    local camera = workspace.CurrentCamera
    if not camera then
        return false
    end
                local myRoot = myCharacter
        and myCharacter:FindFirstChild("HumanoidRootPart")
    local origin = myRoot and myRoot.Position or camera.CFrame.Position
    local targetPosition = targetRoot.Position
            if visibilityCharacter ~= myCharacter then
        visibilityCharacter = myCharacter
        visibilityParams.FilterDescendantsInstances = { myCharacter }
    end
    local result = workspace:Raycast(
        origin,
        targetPosition - origin,
        visibilityParams
    )
    return result == nil
        or result.Instance:IsDescendantOf(targetCharacter)
end
uiState.aimLegParts = {
    "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg",
    "Left Leg", "Right Leg",
}
function uiState.aimPartPoint(targetRoot, camera)
    local character = targetRoot.Parent
    local mode = uiState.aimPart
    if mode == "Head" and character then
        local head = character:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
            return head.Position, false
        end
    elseif mode == "Legs" and character then
        local sum, count = Vector3.zero, 0
        for _, name in ipairs(uiState.aimLegParts) do
            local part = character:FindFirstChild(name)
            if part and part:IsA("BasePart") then
                sum = sum + part.Position
                count = count + 1
            end
        end
        if count > 0 then
            return sum / count, false
        end
    end
    return targetRoot.Position, true
end
function uiState.legacyAimAtTarget(targetRoot, camera)
    local velocity = targetRoot.AssemblyLinearVelocity
    local lead = velocity * 0.06
    if lead.Magnitude > 3 then
        lead = lead.Unit * 3
    end
    local point, isTorso = uiState.aimPartPoint(targetRoot, camera)
    local aimPoint = point + lead
        - camera.CFrame.RightVector * LOCK_LEFT_OFFSET
    if isTorso then
        aimPoint = aimPoint - Vector3.yAxis * LOCK_DOWN_OFFSET
    end
    local origin = camera.CFrame.Position
    camera.CFrame = CFrame.lookAt(origin, aimPoint, Vector3.yAxis)
    uiState.aimOnTarget = true
    uiState.aimedThisFrame = true
end
local THREED_MAX_LEAD = 20 -- max studs of prediction
function uiState.threeDLeadTime()
    -- Predict oparty TYLKO na predkosci celu (bez pingu).
    -- lead = AssemblyLinearVelocity * (Predict / 1000)
    local baseMs = uiState.threeDPredictMs
    if baseMs == nil then
        baseMs = (uiState.threeDPrediction or 0.06) * 1000
    end
    return math.clamp(baseMs / 1000, 0, 0.6)
end
function uiState.aimAtTarget(targetRoot, camera)
    local velocity = targetRoot.AssemblyLinearVelocity
    local lead = velocity * 0.06
    if lead.Magnitude > 3 then
        lead = lead.Unit * 3
    end
    local point, isTorso = uiState.aimPartPoint(targetRoot, camera)
    local aimPoint = point + lead
        - camera.CFrame.RightVector * LOCK_LEFT_OFFSET
    if isTorso then
        aimPoint = aimPoint - Vector3.yAxis * LOCK_DOWN_OFFSET
    end
    local origin = camera.CFrame.Position
    camera.CFrame = CFrame.lookAt(origin, aimPoint, Vector3.yAxis)
    uiState.aimOnTarget = true
    uiState.aimedThisFrame = true
end
uiState.fovPlayers = {}
for _, otherPlayer in ipairs(Players:GetPlayers()) do
    if otherPlayer ~= player then
        table.insert(uiState.fovPlayers, otherPlayer)
    end
end
uiState.fovConnections = {
    Players.PlayerAdded:Connect(function(otherPlayer)
        if otherPlayer ~= player then
            table.insert(uiState.fovPlayers, otherPlayer)
        end
    end),
    Players.PlayerRemoving:Connect(function(otherPlayer)
        local index = table.find(uiState.fovPlayers, otherPlayer)
        if index then
            table.remove(uiState.fovPlayers, index)
        end
    end),
}
gui.Destroying:Connect(function()
    uiState.setCameraInputBlock(false)
    for _, connection in ipairs(uiState.fovConnections) do
        connection:Disconnect()
    end
    table.clear(uiState.fovConnections)
end)
function uiState.fovStepInner()
    local character = player.Character
    local camera = workspace.CurrentCamera
    if not character or not camera then
        lockedTarget = nil
        lockedHumanoid = nil
        targetVisibleNow = false
        uiState.setFovState("idle")
        return
    end
    local viewport = camera.ViewportSize
    local centerX, centerY = viewport.X / 2, viewport.Y / 2
    local radius = uiState.fovRadius
    local visRoot, visHumanoid, visDist = nil, nil, math.huge
    local hidRoot, hidHumanoid, hidDist = nil, nil, math.huge
    local hasSelected = selectedPlayer ~= nil
                    if lockedTarget and lockedHumanoid and lockedTarget.Parent then
        local heldCharacter = lockedTarget.Parent
        local heldPlayer = Players:GetPlayerFromCharacter(heldCharacter)
        local heldValid = lockedHumanoid.Health > 0
            and not hasIgnoredHealth(lockedHumanoid)
            and not isBlacklisted(heldPlayer)
            and not hasForceField(heldCharacter)
            and (not hasSelected or (
                heldPlayer == selectedPlayer
                and selectedPlayer.Character == heldCharacter
            ))
        if heldValid then
                        local heldVisible = canSeeTarget(heldCharacter, character, lockedTarget)
            targetVisibleNow = heldVisible
            uiState.setFovState(heldVisible and "visible" or "hidden")
            if heldVisible or hasSelected or uiState.aimBehindWall then
                uiState.aimAtTarget(lockedTarget, camera)
            end
            return
        end
    end
    for _, otherPlayer in ipairs(uiState.fovPlayers) do
                if hasSelected and otherPlayer ~= selectedPlayer then
            continue
        end
        local otherCharacter = otherPlayer.Character
        local root = otherCharacter
            and otherCharacter:FindFirstChild("HumanoidRootPart")
        if root then
                        local screenPoint, onScreen = camera:WorldToViewportPoint(root.Position)
            local dist = math.huge
            if onScreen then
                local dx = screenPoint.X - centerX
                local dy = screenPoint.Y - centerY
                dist = math.sqrt(dx * dx + dy * dy)
            end
                        local inCircle = onScreen and dist <= radius
            local canPick = hasSelected or inCircle
                                    if canPick and (hasSelected or dist < math.max(visDist, hidDist)) then
                local humanoid =
                    otherCharacter:FindFirstChildOfClass("Humanoid")
                if humanoid and humanoid.Health > 0
                    and not hasIgnoredHealth(humanoid)
                    and not isBlacklisted(otherPlayer)
                    and not hasForceField(otherCharacter)
                then
                    if canSeeTarget(otherCharacter, character, root) then
                        if hasSelected or dist < visDist then
                            visRoot, visHumanoid, visDist = root, humanoid, dist
                        end
                    elseif hasSelected or dist < hidDist then
                        hidRoot, hidHumanoid, hidDist = root, humanoid, dist
                    end
                end
            end
        end
    end
    if visRoot then
        lockedTarget, lockedHumanoid = visRoot, visHumanoid
        targetVisibleNow = true
        uiState.setFovState("visible")
                uiState.aimAtTarget(visRoot, camera)
    elseif hidRoot then
        lockedTarget, lockedHumanoid = hidRoot, hidHumanoid
        targetVisibleNow = false
        uiState.setFovState("hidden")
                                if hasSelected or uiState.aimBehindWall then
            uiState.aimAtTarget(hidRoot, camera)
        end
    else
        lockedTarget, lockedHumanoid = nil, nil
        targetVisibleNow = false
        uiState.setFovState("idle")
    end
end
function uiState.fovStep()
    uiState.aimedThisFrame = false
    uiState.fovStepInner()
    uiState.setCameraInputBlock(uiState.aimedThisFrame)
end
local function startLock()
    if lockActive then
        return
    end
    lockActive = true
    lockedTarget = nil
    lockedHumanoid = nil
    targetVisibleNow = false
    uiState.fovStateName = nil
    uiState.setFovState("idle")
    uiState.fovCircle.Visible = true
    RunService:BindToRenderStep(
        RENDER_BIND_NAME,
        Enum.RenderPriority.Camera.Value + 10,
        uiState.fovStep
    )
end
local function toggleLock()
    if not hotkeyEnabled then
        return
    end
    if lockActive then
        stopLock()
    else
        startLock()
    end
end
local dropdownOpen = false
local function closeDropdown()
    dropdownOpen = false
    listFrame.Visible = false
    uiState.dd.searchBox:ReleaseFocus()
    TweenService:Create(dropdownArrow, TWEEN_FAST, { Rotation = 0 }):Play()
end
local listMode = "target"
local clearHealthGuis
local refreshPlayerList
local function updateDropdownButton()
    local label = selectedPlayer
        and selectedPlayer.DisplayName
        or "Any in FOV"
    local dd = uiState.dd
    dropdownLabel.Text = string.format(
        '<font color="%s">Target</font>   %s',
        dd.rgb(COLORS.muted), dd.esc(label)
    )
end
local function selectPlayer(newPlayer)
    selectedPlayer = newPlayer
    updateDropdownButton()
    end
function uiState.setTargetPlayer(newPlayer)
    selectPlayer(newPlayer)
end
function uiState.getTargetPlayer()
    return selectedPlayer
end
local function clearList()
    local dd = uiState.dd
    dd.firstClick = nil
    for _, child in ipairs(dd.scroll:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
end
local function addOption(text, order, optionPlayer)
    local dd = uiState.dd
    if optionPlayer then
        text = dd.esc(text)
                if optionPlayer.Name ~= optionPlayer.DisplayName then
            text = text .. string.format(
                '  <font color="%s" size="11">@%s</font>',
                dd.rgb(COLORS.muted), dd.esc(optionPlayer.Name)
            )
        end
    end
    dd.makeRow("Option", order, text, selectedPlayer == optionPlayer, COLORS.text, function()
        selectPlayer(optionPlayer)
        closeDropdown()
    end)
end
local refreshSavedBlacklist
local function addBlacklistOption(text, order, optionPlayer)
    local dd = uiState.dd
    local ignored = isBlacklisted(optionPlayer, true)
    text = dd.esc(text)
    if optionPlayer.Name ~= optionPlayer.DisplayName then
        text = text .. string.format(
            '  <font color="%s" size="11">@%s</font>',
            dd.rgb(COLORS.muted), dd.esc(optionPlayer.Name)
        )
    end
    dd.makeRow(
        "BlacklistOption", order, text, ignored,
        ignored and Color3.fromRGB(255, 150, 160) or COLORS.text,
        function()
            if isBlacklisted(optionPlayer, true) then
                blacklist[optionPlayer.Name:lower()] = nil
                notify(optionPlayer.DisplayName .. " unignored")
            else
                blacklist[optionPlayer.Name:lower()] = true
                notify(optionPlayer.DisplayName .. " ignored", Color3.fromRGB(255, 85, 85))
                                clearHealthGuis()
            end
            saveBlacklist()
                        if refreshRoleHighlights then
                refreshRoleHighlights()
            end
            if refreshSavedBlacklist then
                refreshSavedBlacklist()
            end
            refreshPlayerList()
        end
    )
end
function uiState.toggleBlacklistPlayer(optionPlayer)
    local nowIgnored
    if isBlacklisted(optionPlayer, true) then
        blacklist[optionPlayer.Name:lower()] = nil
        notify(optionPlayer.DisplayName .. " unignored")
        nowIgnored = false
    else
        blacklist[optionPlayer.Name:lower()] = true
        notify(optionPlayer.DisplayName .. " ignored", Color3.fromRGB(255, 85, 85))
        if clearHealthGuis then
            clearHealthGuis()
        end
        nowIgnored = true
    end
    saveBlacklist()
    if refreshRoleHighlights then
        refreshRoleHighlights()
    end
    if refreshSavedBlacklist then
        refreshSavedBlacklist()
    end
    if dropdownOpen then
        refreshPlayerList()
    end
    return nowIgnored
end
function refreshPlayerList()
    clearList()
    local dd = uiState.dd
        local others = {}
    for _, otherPlayer in ipairs(Players:GetPlayers()) do
        if otherPlayer ~= player and dd.matches(otherPlayer) then
            table.insert(others, otherPlayer)
        end
    end
    table.sort(others, function(a, b)
        return a.DisplayName:lower() < b.DisplayName:lower()
    end)
    local shown = 0
    if listMode == "blacklist" then
                dd.searchBox.PlaceholderText = "Search player to ignore..."
        for index, otherPlayer in ipairs(others) do
            local label = otherPlayer.DisplayName
            if isBlacklisted(otherPlayer, true) then
                label = label .. " [IGNORED]"
            end
            addBlacklistOption(label, index, otherPlayer)
            shown = shown + 1
        end
    else
        dd.searchBox.PlaceholderText = "Search player..."
                if dd.query == "" or string.find("any in fov", dd.query, 1, true) then
            addOption("Any in FOV", 0, nil)
            shown = shown + 1
        end
        for index, otherPlayer in ipairs(others) do
            local label = otherPlayer.DisplayName
                        if isBlacklisted(otherPlayer, true) then
                label = label .. " [IGNORED]"
            end
            addOption(label, index, otherPlayer)
            shown = shown + 1
        end
    end
    dd.emptyLabel.Visible = shown == 0
    dd.fit()
end
local function setDropdownOpen(open, mode)
    dropdownOpen = open
    if mode then
        listMode = mode
    end
    listFrame.Visible = open
        TweenService:Create(dropdownArrow, TWEEN_FAST, {
        Rotation = (open and listMode == "target") and 180 or 0,
    }):Play()
    local dd = uiState.dd
    if open then
                        local anchorButton = listMode == "blacklist"
            and blacklistButton
            or dropdownButton
        local pos = anchorButton.AbsolutePosition
        local base = uiState.content.AbsolutePosition
        listFrame.Position = UDim2.fromOffset(
            math.max(4, pos.X - base.X),
            pos.Y - base.Y + anchorButton.AbsoluteSize.Y + 4
        )
                dd.searchBox.Text = ""
        refreshPlayerList()
                task.delay(0.05, function()
            if dropdownOpen and listFrame.Visible then
                dd.searchBox:CaptureFocus()
            end
        end)
    else
        dd.searchBox:ReleaseFocus()
    end
end
do
    local dd = uiState.dd
    dd.searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local text = dd.searchBox.Text
        dd.query = string.lower(string.match(text, "^%s*(.-)%s*$"))
        dd.clearBtn.Visible = text ~= ""
        if dropdownOpen then
            refreshPlayerList()
        end
    end)
    dd.searchBox.FocusLost:Connect(function(enterPressed)
        if enterPressed
            and dropdownOpen
            and listMode == "target"
            and dd.query ~= ""
            and dd.firstClick
        then
            dd.firstClick()
        end
    end)
        onRepaint(updateDropdownButton)
    updateDropdownButton()
end
dropdownButton.Activated:Connect(function()
        local shouldOpen = not (dropdownOpen and listMode == "target")
    setDropdownOpen(shouldOpen, "target")
end)
blacklistButton.Activated:Connect(function()
    local shouldOpen = not (dropdownOpen and listMode == "blacklist")
    setDropdownOpen(shouldOpen, "blacklist")
end)
function uiState.closeDropdown()
    if dropdownOpen then
        setDropdownOpen(false)
    end
end
Players.PlayerAdded:Connect(function()
    if dropdownOpen then
        refreshPlayerList()
    end
end)
Players.PlayerRemoving:Connect(function(leavingPlayer)
    if leavingPlayer == selectedPlayer then
        selectPlayer(nil)
    end
    if dropdownOpen then
        task.defer(refreshPlayerList)
    end
end)
onRepaint(function()
    if dropdownOpen then
        refreshPlayerList()
    end
end)
do
        local notificationsButton, updateNotifications =
        createToggle("Show Notifications", 3, notificationsEnabled, groups.config)
    uiState.notificationsUpdate = updateNotifications
    notificationsButton.Activated:Connect(function()
        notificationsEnabled = not notificationsEnabled
        updateNotifications(notificationsEnabled)
        notifyToggle("Notifications shown", "Notifications hidden",
            notificationsEnabled)
    end)
        local animBgButton, updateAnimBg =
        createToggle("Background Gradient", 4, uiState.animatedBg, groups.config)
    animBgButton.Activated:Connect(function()
        uiState.setAnimatedBg(not uiState.animatedBg)
        updateAnimBg(uiState.animatedBg)
        saveBlacklist()
        notifyToggle("Background gradient on", "Background gradient off",
            uiState.animatedBg)
    end)
    uiState.addGradientSlider(groups.config, 5)
    uiState.addThemeSliders(groups.theme, 2)
        do
        local glowButton, updateGlow =
            createToggle("UI Glow", 6, uiState.uiGlow, groups.config,
                "Soft bloom glow around the panel in the theme's accent color.")
        glowButton.Activated:Connect(function()
            uiState.setUiGlow(not uiState.uiGlow)
            updateGlow(uiState.uiGlow)
            saveBlacklist()
            notifyToggle("UI glow on", "UI glow off", uiState.uiGlow)
        end)
    end
        uiState.hlBlacklistButton, uiState.updateHlBlacklist =
        createToggle("Highlight Blacklist", 3, uiState.highlightBlacklist,
            uiState.blacklistPage,
            "Yellow highlight for blacklisted players.")
        do
        local soundButton, updateSound =
            createToggle("UI Sounds", 7, uiState.uiSoundsEnabled, groups.config,
                "Soft sounds for hovering, clicking and toggling UI elements.")
        soundButton.Activated:Connect(function()
            uiState.uiSoundsEnabled = not uiState.uiSoundsEnabled
            updateSound(uiState.uiSoundsEnabled)
            saveBlacklist()
            notifyToggle("UI sounds on", "UI sounds off", uiState.uiSoundsEnabled)
        end)
                function uiState.setUiSounds(state)
            uiState.uiSoundsEnabled = state and true or false
            updateSound(uiState.uiSoundsEnabled)
        end
    end
        local useBlacklistButton, updateUseBlacklist =
        createToggle("Use Blacklist", 2, useBlacklist, groups.blacklist)
    uiState.useBlacklistUpdate = updateUseBlacklist
    useBlacklistButton.Activated:Connect(function()
        useBlacklist = not useBlacklist
        updateUseBlacklist(useBlacklist)
        notifyToggle("Blacklist in use", "Blacklist ignored", useBlacklist)
        refreshPlayerList()
        if refreshRoleHighlights then
            refreshRoleHighlights()
        end
    end)
    do
        local function countTeammates()
            local count = 0
            for _, otherPlayer in ipairs(Players:GetPlayers()) do
                if uiState.isTeammate(otherPlayer) then
                    count += 1
                end
            end
            return count
        end
        local teamModeButton, updateTeamMode =
            createToggle("Blacklist Team", 4, uiState.teamMode, groups.blacklist,
                "Treats every player on your team as blacklisted.")
        uiState.teamModeUpdate = updateTeamMode
        teamModeButton.Activated:Connect(function()
            uiState.teamMode = not uiState.teamMode
            updateTeamMode(uiState.teamMode)
            saveBlacklist()
            notifyToggle("Blacklist Team on: " .. countTeammates() .. " teammates matched",
                "Blacklist Team off", uiState.teamMode)
            refreshPlayerList()
            if refreshRoleHighlights then
                refreshRoleHighlights()
            end
        end)
        local teamConns = {}
        local function watchTeam(otherPlayer)
            table.insert(teamConns, otherPlayer:GetPropertyChangedSignal("Team"):Connect(function()
                if uiState.teamMode and refreshRoleHighlights then
                    refreshRoleHighlights()
                end
            end))
        end
        for _, otherPlayer in ipairs(Players:GetPlayers()) do
            watchTeam(otherPlayer)
        end
        table.insert(teamConns, Players.PlayerAdded:Connect(watchTeam))
        function uiState.teamModeUnload()
            for _, connection in ipairs(teamConns) do
                connection:Disconnect()
            end
            table.clear(teamConns)
        end
    end
    local savedList = Instance.new("Frame")
    savedList.Name = "SavedBlacklist"
    savedList.LayoutOrder = 5
    savedList.Size = UDim2.new(1, 0, 0, 0)
    savedList.AutomaticSize = Enum.AutomaticSize.Y
    savedList.BackgroundColor3 = COLORS.row
    savedList.BorderSizePixel = 0
    savedList.ZIndex = 3
    savedList.Parent = groups.blacklist
    addCorner(savedList, 6)
    local savedLayout = Instance.new("UIListLayout")
    savedLayout.SortOrder = Enum.SortOrder.LayoutOrder
    savedLayout.Padding = UDim.new(0, 2)
    savedLayout.Parent = savedList
    local savedPad = Instance.new("UIPadding")
    savedPad.PaddingTop = UDim.new(0, 4)
    savedPad.PaddingBottom = UDim.new(0, 4)
    savedPad.PaddingLeft = UDim.new(0, 6)
    savedPad.PaddingRight = UDim.new(0, 6)
    savedPad.Parent = savedList
    onRepaint(function()
        savedList.BackgroundColor3 = COLORS.row
    end)
    local function rebuildSavedList()
                for _, child in ipairs(savedList:GetChildren()) do
            if child:IsA("TextButton") or child:IsA("TextLabel") then
                child:Destroy()
            end
        end
        local names = {}
        for name in pairs(blacklist) do
            names[#names + 1] = name
        end
        table.sort(names)
        local header = Instance.new("TextLabel")
        header.LayoutOrder = 0
        header.Size = UDim2.new(1, 0, 0, 16)
        header.BackgroundTransparency = 1
        header.FontFace = FontKit.SemiBold
        header.TextSize = 11
        header.TextColor3 = COLORS.muted
        header.TextXAlignment = Enum.TextXAlignment.Left
        header.Text = "SAVED BLACKLIST (" .. #names .. ")"
        header.ZIndex = 4
        header.Parent = savedList
        onRepaint(function()
            header.TextColor3 = COLORS.muted
        end)
        if #names == 0 then
            local empty = Instance.new("TextLabel")
            empty.LayoutOrder = 1
            empty.Size = UDim2.new(1, 0, 0, 18)
            empty.BackgroundTransparency = 1
            empty.FontFace = FontKit.Regular
            empty.TextSize = 13
            empty.TextColor3 = COLORS.muted
            empty.TextXAlignment = Enum.TextXAlignment.Left
            empty.Text = "No saved players"
            empty.ZIndex = 4
            empty.Parent = savedList
            return
        end
        for index, name in ipairs(names) do
            local row = Instance.new("TextButton")
            row.Name = "SavedRow"
            row.LayoutOrder = index
            row.Size = UDim2.new(1, 0, 0, 20)
            row.BackgroundColor3 = COLORS.option
            row.BorderSizePixel = 0
            row.AutoButtonColor = true
            row.FontFace = FontKit.Medium
            row.TextSize = 12
            row.TextColor3 = Color3.fromRGB(255, 150, 160)
            row.TextXAlignment = Enum.TextXAlignment.Left
            row.TextTruncate = Enum.TextTruncate.AtEnd
            row.Text = name .. "  (click to remove)"
            row.ZIndex = 4
            row.Parent = savedList
            addCorner(row, 4)
            local rowPad = Instance.new("UIPadding")
            rowPad.PaddingLeft = UDim.new(0, 6)
            rowPad.Parent = row
            row.MouseEnter:Connect(function()
                TweenService:Create(row, TWEEN_FAST, {
                    BackgroundColor3 = COLORS.rowHover,
                }):Play()
            end)
            row.MouseLeave:Connect(function()
                TweenService:Create(row, TWEEN_FAST, {
                    BackgroundColor3 = COLORS.option,
                }):Play()
            end)
            onRepaint(function()
                row.BackgroundColor3 = COLORS.option
            end)
            row.Activated:Connect(function()
                blacklist[name] = nil
                saveBlacklist()
                rebuildSavedList()
                refreshPlayerList()
                notify(name .. " removed from blacklist")
                if refreshRoleHighlights then
                    refreshRoleHighlights()
                end
            end)
        end
    end
    refreshSavedBlacklist = rebuildSavedList
    rebuildSavedList()
end
uiState.tag = {
    tags = {},              ANCHOR_STUDS = 1.4,     WIDTH = 200,
    HEIGHT = 340,           MAX_DISTANCE = 450,
}
function uiState.tag.get(targetPlayer)
    local tag = uiState.tag.tags[targetPlayer]
    if tag and tag.gui.Parent then
        return tag
    end
    local gui3d = Instance.new("BillboardGui")
    gui3d.Name = "PlayerTag"
    gui3d.Size = UDim2.fromOffset(uiState.tag.WIDTH, uiState.tag.HEIGHT)
    gui3d.StudsOffsetWorldSpace = Vector3.new(0, uiState.tag.ANCHOR_STUDS, 0)
    gui3d.AlwaysOnTop = true     gui3d.ResetOnSpawn = false
    gui3d.MaxDistance = uiState.tag.MAX_DISTANCE
        local list = Instance.new("Frame")
    list.Name = "Stack"
    list.AnchorPoint = Vector2.new(0.5, 1)
    list.Position = UDim2.fromScale(0.5, 0.5)
    list.Size = UDim2.fromScale(1, 0)
    list.AutomaticSize = Enum.AutomaticSize.Y
    list.BackgroundTransparency = 1
    list.Parent = gui3d
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.Padding = UDim.new(0, 2)
    layout.Parent = list
    gui3d.Parent = playerGui
    tag = { gui = gui3d, list = list, slots = {}, player = targetPlayer }
    uiState.tag.tags[targetPlayer] = tag
    return tag
end
function uiState.tag.destroySlot(slot)
    local tag = slot.tag
    if tag.slots[slot.slotName] == slot then
        tag.slots[slot.slotName] = nil
    end
    slot.frame:Destroy()
    if next(tag.slots) == nil then
        tag.gui:Destroy()
        if uiState.tag.tags[tag.player] == tag then
            uiState.tag.tags[tag.player] = nil
        end
    end
end
uiState.tag.slotMeta = {
    __index = function(_, key)
        if key == "Destroy" then
            return uiState.tag.destroySlot
        end
        return nil
    end,
    __newindex = function(self, key, value)
        if key == "Adornee" then
            self.tag.gui.Adornee = value
        elseif key == "Enabled" then
            self.frame.Visible = value and true or false
        end
    end,
}
function uiState.tag.slot(targetPlayer, slotName, order)
    local tag = uiState.tag.get(targetPlayer)
    local existing = tag.slots[slotName]
    if existing then
        return existing
    end
    local frame = Instance.new("Frame")
    frame.Name = slotName
    frame.LayoutOrder = order
    frame.Size = UDim2.fromScale(1, 0)
    frame.AutomaticSize = Enum.AutomaticSize.Y
    frame.BackgroundTransparency = 1
    frame.Parent = tag.list
        local inner = Instance.new("UIListLayout")
    inner.SortOrder = Enum.SortOrder.LayoutOrder
    inner.VerticalAlignment = Enum.VerticalAlignment.Bottom
    inner.HorizontalAlignment = Enum.HorizontalAlignment.Center
    inner.Padding = UDim.new(0, 2)
    inner.Parent = frame
    local slot = setmetatable(
        { frame = frame, tag = tag, slotName = slotName },
        uiState.tag.slotMeta
    )
    tag.slots[slotName] = slot
    return slot
end
function uiState.tag.styleChip(label, padX, padY)
    label.BackgroundColor3 = Color3.fromRGB(18, 19, 27)
    label.BackgroundTransparency = 0.62     label.BorderSizePixel = 0
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, padX)
    pad.PaddingRight = UDim.new(0, padX)
    pad.PaddingTop = UDim.new(0, padY)
    pad.PaddingBottom = UDim.new(0, padY)
    pad.Parent = label
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent = label
end
function uiState.toHex(color)
    return string.format(
        "#%02X%02X%02X",
        math.floor(color.R * 255 + 0.5),
        math.floor(color.G * 255 + 0.5),
        math.floor(color.B * 255 + 0.5)
    )
end
function uiState.rankColor(rankName)
    local n = string.lower(tostring(rankName))
    local tiers = {
        { "grandmaster", Color3.fromRGB(255, 90, 90) },
        { "champion", Color3.fromRGB(255, 120, 90) },
        { "legend", Color3.fromRGB(255, 160, 60) },
        { "master", Color3.fromRGB(205, 125, 255) },
        { "diamond", Color3.fromRGB(110, 200, 255) },
        { "platinum", Color3.fromRGB(100, 230, 215) },
        { "emerald", Color3.fromRGB(80, 220, 130) },
        { "gold", Color3.fromRGB(255, 205, 60) },
        { "silver", Color3.fromRGB(205, 210, 222) },
        { "bronze", Color3.fromRGB(215, 140, 80) },
        { "iron", Color3.fromRGB(165, 165, 175) },
        { "unranked", Color3.fromRGB(160, 160, 170) },
    }
    for _, tier in ipairs(tiers) do
        if string.find(n, tier[1], 1, true) then
            return tier[2]
        end
    end
    return Color3.fromRGB(215, 220, 240) end
function uiState.toolColor(toolName)
    local n = string.lower(tostring(toolName))
    local function has(...)
        for _, word in ipairs({ ... }) do
            if string.find(n, word, 1, true) then
                return true
            end
        end
        return false
    end
    if has("knife", "sword", "blade", "dagger", "axe") then
        return Color3.fromRGB(255, 125, 125)
    elseif has("gun", "pistol", "rifle", "revolver", "shotgun", "sniper", "blaster") then
        return Color3.fromRGB(255, 196, 90)
    elseif has("trap", "bomb", "grenade", "mine") then
        return Color3.fromRGB(255, 150, 90)
    elseif has("heal", "med", "potion", "bandage") then
        return Color3.fromRGB(120, 235, 150)
    end
    return Color3.fromRGB(240, 242, 250)
end
function uiState.livesColor(count)
    if count >= 3 then
        return Color3.fromRGB(120, 235, 140)
    elseif count == 2 then
        return Color3.fromRGB(255, 215, 90)
    elseif count == 1 then
        return Color3.fromRGB(255, 115, 115)
    end
    return Color3.fromRGB(150, 152, 165)
end
local inventoryGuis = {}
local function getToolCounts(targetPlayer)
    local counts, order = {}, {}
    local function add(container)
        if not container then
            return
        end
        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") and not IGNORED_TOOLS[item.Name:lower()] then
                if not counts[item.Name] then
                    counts[item.Name] = 0
                    table.insert(order, item.Name)
                end
                counts[item.Name] += 1
            end
        end
    end
    add(targetPlayer:FindFirstChildOfClass("Backpack"))     add(targetPlayer.Character)
    table.sort(order)
    return counts, order
end
local function destroyInventoryGui(targetPlayer)
    local data = inventoryGuis[targetPlayer]
    if data then
        data.gui:Destroy()
        inventoryGuis[targetPlayer] = nil
    end
end
local function createInventoryGui(targetPlayer)
    local slot = uiState.tag.slot(targetPlayer, "Inventory", 1)
    local list = Instance.new("Frame")
    list.Name = "List"
    list.Size = UDim2.fromScale(1, 0)
    list.AutomaticSize = Enum.AutomaticSize.Y
    list.BackgroundTransparency = 1
    list.Parent = slot.frame
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.Padding = UDim.new(0, 2)
    layout.Parent = list
    local data = { gui = slot, list = list, signature = nil }
    inventoryGuis[targetPlayer] = data
    return data
end
local function updatePlayerInventory(targetPlayer)
    local character = targetPlayer.Character
    local adornee = character and (
        character:FindFirstChild("Head")
        or character:FindFirstChild("HumanoidRootPart")
    )
    if not adornee then
        destroyInventoryGui(targetPlayer)
        return
    end
    local data = inventoryGuis[targetPlayer] or createInventoryGui(targetPlayer)
    data.gui.Adornee = adornee
    data.gui.Enabled = true
    local counts, order = getToolCounts(targetPlayer)
        local parts = {}
    for _, name in ipairs(order) do
        table.insert(parts, name .. "x" .. counts[name])
    end
    local signature = table.concat(parts, "|")
    if signature == data.signature then
        return
    end
    data.signature = signature
    for _, child in ipairs(data.list:GetChildren()) do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end
    if #order == 0 then
        local empty = Instance.new("TextLabel")
        empty.LayoutOrder = 1
        empty.Size = UDim2.new(1, 0, 0, 18)
        empty.BackgroundTransparency = 1
        empty.FontFace = FontKit.Regular
        empty.TextSize = 14
        empty.TextColor3 = Color3.fromRGB(170, 170, 170)
        empty.TextStrokeTransparency = 0.5
        empty.Text = "(empty)"
        empty.Parent = data.list
        return
    end
    for index, name in ipairs(order) do
        local label = Instance.new("TextLabel")
        label.LayoutOrder = index
        label.Size = UDim2.fromOffset(0, 14)
        label.AutomaticSize = Enum.AutomaticSize.X         label.FontFace = FontKit.SemiBold
        label.TextSize = 11
        label.TextColor3 = uiState.toolColor(name)
        label.TextStrokeColor3 = Color3.new(0, 0, 0)
        label.TextStrokeTransparency = 0.3         label.Text = counts[name] > 1 and (name .. " x" .. counts[name]) or name
        label.Parent = data.list
        uiState.tag.styleChip(label, 5, 0)
    end
end
local function clearAllInventories()
    for targetPlayer in pairs(inventoryGuis) do
        destroyInventoryGui(targetPlayer)
    end
end
do
    -- Shared event-driven index of workspace objects (replaces per-second full-tree scans)
    local sets = { trap = {}, mine = {} }
    local started, lastResync, resyncing = false, 0, false
    local lastUsed, addedConn, removingConn = 0, nil, nil
    local function classify(inst)
        local name = inst.Name
        if name == "MineZone" or name == "MineOutline" or name == "DUELS_MineZones" then
            return
        end
        local lower = name:lower()
        if lower:find("beartrap_", 1, true)
            and (inst:IsA("BasePart") or inst:IsA("Model"))
        then
            sets.trap[inst] = true
        end
        if (lower:find("mine", 1, true) or lower:find("eye", 1, true))
            and (inst:IsA("Model") or inst:IsA("BasePart"))
        then
            sets.mine[inst] = true
        end
    end
    local function resync()
        if resyncing then
            return
        end
        resyncing = true
        lastResync = os.clock()
        task.spawn(function()
            local list = workspace:GetDescendants()
            for i = 1, #list do
                classify(list[i])
                if i % 3000 == 0 then
                    task.wait()
                end
            end
            for _, set in pairs(sets) do
                for inst in pairs(set) do
                    if not inst:IsDescendantOf(workspace) then
                        set[inst] = nil
                    end
                end
            end
            resyncing = false
        end)
    end
    local function stop()
        started = false
        if addedConn then
            addedConn:Disconnect()
            addedConn = nil
        end
        if removingConn then
            removingConn:Disconnect()
            removingConn = nil
        end
        table.clear(sets.trap)
        table.clear(sets.mine)
    end
    local function onAdded(inst)
        -- nobody asked for the index in the last 10 s (feature off): stop listening
        if os.clock() - lastUsed > 10 then
            stop()
            return
        end
        classify(inst)
    end
    local function start()
        started = true
        addedConn = workspace.DescendantAdded:Connect(onAdded)
        removingConn = workspace.DescendantRemoving:Connect(function(inst)
            sets.trap[inst] = nil
            sets.mine[inst] = nil
        end)
        resync()
    end
    uiState.wsIndex = {}
    -- returns a snapshot array, safe to iterate while the scene changes
    function uiState.wsIndex.get(kind)
        lastUsed = os.clock()
        if not started then
            start()
        elseif os.clock() - lastResync > 20 then
            resync()
        end
        local list = {}
        for inst in pairs(sets[kind]) do
            list[#list + 1] = inst
        end
        return list
    end
end
task.spawn(function()
    while true do
        if inventoryEnabled then
            for _, otherPlayer in ipairs(Players:GetPlayers()) do
                if otherPlayer ~= player then
                                        if isBlacklisted(otherPlayer) then
                        destroyInventoryGui(otherPlayer)
                    else
                        updatePlayerInventory(otherPlayer)
                    end
                end
            end
        end
        task.wait(0.25)
    end
end)
Players.PlayerRemoving:Connect(destroyInventoryGui)
do
    local function findStatObject(targetPlayer, key)
        local direct = targetPlayer:FindFirstChild(key)
        if direct and direct:IsA("ValueBase") then
            return direct
        end
        local leaderstats = targetPlayer:FindFirstChild("leaderstats")
        if leaderstats then
            local stat = leaderstats:FindFirstChild(key)
            if stat and stat:IsA("ValueBase") then
                return stat
            end
        end
        local recursive = targetPlayer:FindFirstChild(key, true)
        if recursive and recursive:IsA("ValueBase") then
            return recursive
        end
        return nil
    end
    function uiState.readPlayerStat(targetPlayer, key)
        if not targetPlayer then
            return nil
        end
        local ok, attribute = pcall(function()
            return targetPlayer:GetAttribute(key)
        end)
        if ok and attribute ~= nil then
            return attribute
        end
                local propertyOk, property = pcall(function()
            return targetPlayer[key]
        end)
        if propertyOk
            and (type(property) == "number" or type(property) == "string")
        then
            return property
        end
        local object = findStatObject(targetPlayer, key)
        if object and object:IsA("ValueBase") then
            return object.Value
        end
        return nil
    end
    function uiState.readPlayerNumber(targetPlayer, key)
        local value = uiState.readPlayerStat(targetPlayer, key)
        if type(value) == "number" then
            return value
        elseif type(value) == "string" then
            return tonumber(value)
        end
        return nil
    end
        local RICH_TEXT_ESCAPE = {
        ["&"] = "&amp;",
        ["<"] = "&lt;",
        [">"] = "&gt;",
    }
    function uiState.escapeRichText(value)
        return (tostring(value):gsub("[&<>]", RICH_TEXT_ESCAPE))
    end
end
uiState.origDisplayType = setmetatable({}, { __mode = "k" })
function uiState.setDefaultNameHidden(targetPlayer, hidden)
    local character = targetPlayer and targetPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then
        return
    end
    if hidden then
        if uiState.origDisplayType[humanoid] == nil then
            uiState.origDisplayType[humanoid] = humanoid.DisplayDistanceType
        end
        if humanoid.DisplayDistanceType ~= Enum.HumanoidDisplayDistanceType.None then
            humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        end
    else
        local original = uiState.origDisplayType[humanoid]
        if original ~= nil then
            humanoid.DisplayDistanceType = original
            uiState.origDisplayType[humanoid] = nil
        end
    end
end
local nameGuis = {}
local function destroyNameGui(targetPlayer)
    local data = nameGuis[targetPlayer]
    if data then
        data.gui:Destroy()
        nameGuis[targetPlayer] = nil
        uiState.setDefaultNameHidden(targetPlayer, false)     end
end
local function clearNameGuis()
    for targetPlayer in pairs(nameGuis) do
        destroyNameGui(targetPlayer)
    end
end
do
    local statConnections = {}     local statObjects = {}
            local STAT_NAMES = {
        Lives = true,
        RankName = true,
        RankRP = true,
        OwnWins = true,
        Level = true,
        DeviceClass = true,
        AssignedCell = true,
    }
    local function requestRefresh()
        if refreshRoleHighlights then
            refreshRoleHighlights()
        end
    end
    local function bindValue(targetPlayer, object)
        if not STAT_NAMES[object.Name] or not object:IsA("ValueBase") then
            return
        end
        local watched = statObjects[targetPlayer]
        if watched[object] then
            return
        end
        watched[object] = true
        table.insert(
            statConnections[targetPlayer],
            object.Changed:Connect(requestRefresh)
        )
    end
    local function bindContainer(targetPlayer, container)
        for _, child in ipairs(container:GetChildren()) do
            bindValue(targetPlayer, child)
        end
    end
    function uiState.watchNameStats(targetPlayer)
        if statConnections[targetPlayer] then
            return
        end
        statObjects[targetPlayer] = {}
        local list = {}
        statConnections[targetPlayer] = list
        table.insert(
            list,
            targetPlayer.AttributeChanged:Connect(function(attribute)
                if STAT_NAMES[attribute] then
                    requestRefresh()
                end
            end)
        )
        bindContainer(targetPlayer, targetPlayer)
        local leaderstats = targetPlayer:FindFirstChild("leaderstats")
        if leaderstats then
            bindContainer(targetPlayer, leaderstats)
        end
        table.insert(list, targetPlayer.ChildAdded:Connect(function(child)
            bindValue(targetPlayer, child)
            if child.Name == "leaderstats" then
                bindContainer(targetPlayer, child)
            end
        end))
    end
    function uiState.clearNameStatWatchers(targetPlayer)
        local list = statConnections[targetPlayer]
        if not list then
            return
        end
        for _, connection in ipairs(list) do
            connection:Disconnect()
        end
        statConnections[targetPlayer] = nil
        statObjects[targetPlayer] = nil
    end
    function uiState.clearAllNameStatWatchers()
        local players = {}
        for targetPlayer in pairs(statConnections) do
            table.insert(players, targetPlayer)
        end
        for _, targetPlayer in ipairs(players) do
            uiState.clearNameStatWatchers(targetPlayer)
        end
    end
end
local function formatStatValue(value)
    if value == nil then
        return nil
    end
    if type(value) == "number" then
        if value % 1 == 0 then
            return tostring(math.floor(value))
        end
        return string.format("%.1f", value)
    end
    return tostring(value)
end
local function buildNameLines(targetPlayer, roleName)
    local name = uiState.escapeRichText(
        targetPlayer.DisplayName or targetPlayer.Name
    )
    if roleName then
        name = name .. ": " .. uiState.escapeRichText(roleName)
    end
    local lines = { name }
    if showRank then
        local rankName = uiState.readPlayerStat(targetPlayer, "RankName")
        local rankRP = uiState.readPlayerStat(targetPlayer, "RankRP")
        if rankName ~= nil or rankRP ~= nil then
            local left = rankName ~= nil
                and uiState.escapeRichText(rankName)
                or "?"
            local right = uiState.escapeRichText(formatStatValue(rankRP) or "?")
                        local rankHex = rankName ~= nil
                and uiState.toHex(uiState.rankColor(rankName))
                or "#C8CCDC"
            table.insert(
                lines,
                '<font color="' .. rankHex .. '">' .. left .. "</font>"
                    .. ' <font color="#8C93A8">|</font> '
                    .. '<font color="#FFFFFF">' .. right .. "</font>"
                    .. ' <font color="#8C93A8">RP</font>'
            )
        end
    end
    if showWins then
        local wins = uiState.readPlayerStat(targetPlayer, "OwnWins")
        local level = uiState.readPlayerStat(targetPlayer, "Level")
        if wins ~= nil or level ~= nil then
            local winsText = uiState.escapeRichText(formatStatValue(wins) or "?")
            local levelText = uiState.escapeRichText(formatStatValue(level) or "?")
            table.insert(
                lines,
                '<font color="#FFD84D">' .. winsText .. "</font>"
                    .. ' <font color="#8C93A8">wins</font>'
                    .. ' <font color="#8C93A8">-</font> '
                    .. '<font color="#8C93A8">lv.</font>'
                    .. '<font color="#7FD8FF">' .. levelText .. "</font>"
            )
        end
    end
    if uiState.showDevice then
        local device = uiState.readPlayerStat(targetPlayer, "DeviceClass")
        table.insert(
            lines,
            '<font color="#8C93A8">Device</font> '
                .. '<font color="#9CF29C">'
                .. uiState.escapeRichText(device ~= nil and tostring(device) or "?")
                .. "</font>"
        )
    end
    if uiState.showAge then
        local age = uiState.readPlayerStat(targetPlayer, "AccountAge")
        table.insert(
            lines,
            '<font color="#FFB86B">'
                .. uiState.escapeRichText(age ~= nil and formatStatValue(age) or "?")
                .. "</font>"
                .. ' <font color="#8C93A8">days</font>'
        )
    end
    if uiState.showCell then
        local cell = uiState.readPlayerStat(targetPlayer, "AssignedCell")
                if typeof(cell) == "Instance" then
            cell = cell.Name
        end
        table.insert(
            lines,
            '<font color="#8C93A8">Cell</font> '
                .. '<font color="#7FE0D0">'
                .. uiState.escapeRichText(cell ~= nil and tostring(cell) or "?")
                .. "</font>"
        )
    end
    return lines
end
function uiState.applyNameLines(data, lines, nameColor)
    local rows = data.rows
    for index, line in ipairs(lines) do
        local row = rows[index]
        if not row then
            row = Instance.new("TextLabel")
            row.Name = "Row" .. index
            row.LayoutOrder = index
            row.BackgroundTransparency = 1
            row.AutomaticSize = Enum.AutomaticSize.X
            row.FontFace = FontKit.SemiBold
            row.RichText = true             row.TextWrapped = false
            row.TextXAlignment = Enum.TextXAlignment.Center
            row.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
            row.TextStrokeTransparency = 0.3             row.Parent = data.chip
            rows[index] = row
        end
        local nameSize = uiState.nameSize or 11
        row.Size = UDim2.fromOffset(0, index == 1 and (nameSize + 3) or (nameSize + 1))
        row.TextSize = index == 1 and nameSize or math.max(nameSize - 1, 8)
        row.TextColor3 = index == 1
            and (uiState.nameMatchColor and nameColor or uiState.nameColor)
            or Color3.fromRGB(230, 233, 245)
        row.Text = line
    end
        for index = #lines + 1, #rows do
        rows[index]:Destroy()
        rows[index] = nil
    end
end
local function createNameGui(targetPlayer)
    local slot = uiState.tag.slot(targetPlayer, "Name", 2)
        local chip = Instance.new("Frame")
    chip.Name = "Chip"
    chip.AutomaticSize = Enum.AutomaticSize.XY
    chip.Size = UDim2.fromOffset(0, 0)
    chip.Parent = slot.frame
    uiState.tag.styleChip(chip, 6, 2)
    local rowsLayout = Instance.new("UIListLayout")
    rowsLayout.SortOrder = Enum.SortOrder.LayoutOrder
    rowsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    rowsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    rowsLayout.Padding = UDim.new(0, 1)
    rowsLayout.Parent = chip
    local limit = Instance.new("UISizeConstraint")
    limit.MaxSize = Vector2.new(uiState.tag.WIDTH - 10, 200)
    limit.Parent = chip
    local data = { gui = slot, chip = chip, rows = {} }
    nameGuis[targetPlayer] = data
    uiState.applyNameLines(
        data,
        buildNameLines(targetPlayer, nil),
        Color3.fromRGB(255, 255, 255)
    )
    uiState.watchNameStats(targetPlayer)
    return data
end
function uiState.refreshNameLabelsForAll()
    if refreshRoleHighlights then
        refreshRoleHighlights()
    end
end
Players.PlayerRemoving:Connect(function(targetPlayer)
    destroyNameGui(targetPlayer)
    if uiState.clearNameStatWatchers then
        uiState.clearNameStatWatchers(targetPlayer)
    end
end)
local roleHighlights = {} local seekerObjects = {}
do
local seekerAdornee = {}
local function trackSeekerObject(inst)
    if not SEEKER_OBJECT_NAMES[inst.Name:lower()] then
        return
    end
    if seekerObjects[inst] then
        return
    end
    seekerObjects[inst] = true
                local ok, connection = pcall(function()
        return inst:GetPropertyChangedSignal("Adornee"):Connect(function()
            if refreshRoleHighlights then
                refreshRoleHighlights()
            end
        end)
    end)
    if ok and connection then
        seekerAdornee[inst] = connection
    end
    if refreshRoleHighlights then
        refreshRoleHighlights()
    end
end
for _, inst in ipairs(workspace:GetDescendants()) do
    trackSeekerObject(inst)
end
workspace.DescendantAdded:Connect(trackSeekerObject)
workspace.DescendantRemoving:Connect(function(inst)
    local connection = seekerAdornee[inst]
    if connection then
        connection:Disconnect()
        seekerAdornee[inst] = nil
    end
    if seekerObjects[inst] then
        seekerObjects[inst] = nil
        if refreshRoleHighlights then
            refreshRoleHighlights()
        end
    end
end)
end
local function getWeaponColor(targetPlayer)
    local found = {}
    local function scan(container)
        if not container then
            return
        end
        for _, item in ipairs(container:GetDescendants()) do
            local name = item.Name:lower()
                                    if name == "hotpotatobomb" then
                found["hotpotatobomb"] = true
            elseif item:IsA("Tool") then
                                                found[name] = true
            end
        end
    end
    scan(targetPlayer:FindFirstChildOfClass("Backpack"))
    scan(targetPlayer.Character)
    for _, weaponName in ipairs(WEAPON_PRIORITY) do
        if found[weaponName] then
            if weaponName == "pistol" then
                return WEAPON_COLORS["gun"]
            end
            return WEAPON_COLORS[weaponName]
        end
    end
    return nil
end
local function getWeaponRole(targetPlayer)
    local found = {}
    local function scan(container)
        if not container then
            return
        end
        for _, item in ipairs(container:GetDescendants()) do
            local name = item.Name:lower()
                                    if name == "hotpotatobomb" then
                found["hotpotatobomb"] = true
            elseif item:IsA("Tool") then
                                                found[name] = true
            end
        end
    end
    scan(targetPlayer:FindFirstChildOfClass("Backpack"))
    scan(targetPlayer.Character)
    for _, weaponName in ipairs(WEAPON_PRIORITY) do
        if found[weaponName] then
            if weaponName == "hotpotatobomb" then
                return "Bomb"
            end
            return weaponName:sub(1, 1):upper() .. weaponName:sub(2)
        end
    end
    return nil
end
local function removeRoleHighlight(adornee)
    local highlight = roleHighlights[adornee]
    if highlight then
        highlight:Destroy()
        roleHighlights[adornee] = nil
    end
end
local function clearRoleHighlights()
    for adornee in pairs(roleHighlights) do
        removeRoleHighlight(adornee)
    end
end
local function applyRoleHighlight(adornee, color)
    local highlight = roleHighlights[adornee]
    if not highlight then
        highlight = Instance.new("Highlight")
        highlight.Name = "RoleHighlight"
        highlight.Adornee = adornee
        highlight.FillTransparency = 1         highlight.OutlineTransparency = 0
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop         highlight.Parent = gui
        roleHighlights[adornee] = highlight
    end
    highlight.FillColor = color
    highlight.OutlineColor = color
    highlight.FillTransparency = uiState.hlFillTransparency
    highlight.OutlineTransparency = uiState.hlOutlineTransparency
end
function uiState.applyHighlightStyle()
    for _, h in pairs(roleHighlights) do
        h.FillTransparency = uiState.hlFillTransparency
        h.OutlineTransparency = uiState.hlOutlineTransparency
    end
    if uiState.applyScrapHighlightStyle then
        uiState.applyScrapHighlightStyle()
    end
end
local function updateRoleHighlights()
    local desired = {}           local desiredRoles = {}
                    uiState.blacklistColor = uiState.blacklistColor or Color3.fromRGB(255, 220, 0)
    for _, otherPlayer in ipairs(Players:GetPlayers()) do
        if otherPlayer ~= player and isBlacklisted(otherPlayer) then
            local character = otherPlayer.Character
            local humanoid = character
                and character:FindFirstChildOfClass("Humanoid")
                        if uiState.highlightBlacklist
                and character and not hasIgnoredHealth(humanoid)
            then
                desired[character] = uiState.blacklistColor
                desiredRoles[character] = "Blacklist"
            end
        elseif otherPlayer ~= player then
            local character = otherPlayer.Character
            if character then
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                                if not hasIgnoredHealth(humanoid) then
                    local color = roleEnabled and getWeaponColor(otherPlayer) or nil
                                                                                if not color and hasForceField(character) then
                        color = FORCEFIELD_COLOR
                    end
                    if color then
                        desired[character] = color
                        desiredRoles[character] = getWeaponRole(otherPlayer)
                    end
                end
            end
        end
    end
        for obj in pairs(seekerObjects) do
        local ok, adornee = pcall(function()
            return obj.Adornee
        end)
        if roleEnabled and ok and adornee and adornee ~= player.Character then
            local seekerCharacter = adornee:IsA("Model")
                and adornee or adornee:FindFirstAncestorOfClass("Model")
            local seekerHumanoid = seekerCharacter
                and seekerCharacter:FindFirstChildOfClass("Humanoid")
            if not hasIgnoredHealth(seekerHumanoid) then
                                local ownerBlacklisted = false
                for _, otherPlayer in ipairs(Players:GetPlayers()) do
                    if isBlacklisted(otherPlayer)
                        and otherPlayer.Character
                        and adornee:IsDescendantOf(otherPlayer.Character)
                    then
                        ownerBlacklisted = true
                        break
                    end
                end
                if not ownerBlacklisted then
                    desired[adornee] = SEEKER_COLOR
                    desiredRoles[adornee] = "Seeker"
                end
            end
        end
    end
            if highlightAllEnabled then
        local roleAdornees = {}
        for adornee in pairs(desired) do
            table.insert(roleAdornees, adornee)
        end
        for _, otherPlayer in ipairs(Players:GetPlayers()) do
            if otherPlayer ~= player and not isBlacklisted(otherPlayer) then
                local character = otherPlayer.Character
                local humanoid = character
                    and character:FindFirstChildOfClass("Humanoid")
                if humanoid and humanoid.Health > 0
                    and not hasIgnoredHealth(humanoid)
                then
                                        local hasRole = false
                    for _, adornee in ipairs(roleAdornees) do
                        if adornee == character
                            or adornee:IsDescendantOf(character)
                            or character:IsDescendantOf(adornee)
                        then
                            hasRole = true
                            break
                        end
                    end
                    if not hasRole then
                        desired[character] = ALL_COLOR
                    end
                end
            end
        end
    end
        for adornee in pairs(roleHighlights) do
        if not desired[adornee] or not adornee:IsDescendantOf(workspace) then
            removeRoleHighlight(adornee)
        end
    end
        for adornee, color in pairs(desired) do
        if adornee:IsDescendantOf(workspace) then
            applyRoleHighlight(adornee, color)
        end
    end
        for _, otherPlayer in ipairs(Players:GetPlayers()) do
        if otherPlayer ~= player then
            local character = otherPlayer.Character
            local head = character and (
                character:FindFirstChild("Head")
                or character:FindFirstChild("HumanoidRootPart")
            )
            local humanoid = character
                and character:FindFirstChildOfClass("Humanoid")
            local color = character and desired[character]
            if color and head and humanoid and humanoid.Health > 0
                and not hasIgnoredHealth(humanoid)
            then
                local data = nameGuis[otherPlayer] or createNameGui(otherPlayer)
                data.gui.Adornee = head
                data.gui.Enabled = true
                                uiState.setDefaultNameHidden(otherPlayer, true)
                                local roleName = character and desiredRoles[character]
                                uiState.applyNameLines(
                    data,
                    buildNameLines(otherPlayer, roleName),
                    color:Lerp(Color3.new(1, 1, 1), 0.3)
                )
            else
                destroyNameGui(otherPlayer)
            end
        end
    end
end
do
local roleRefreshQueued = false
refreshRoleHighlights = function()
    if not (roleEnabled or highlightAllEnabled) then
                        if uiState.refreshHighlightDependents then
            uiState.refreshHighlightDependents()
        end
        return
    end
    if roleRefreshQueued then
        return
    end
    roleRefreshQueued = true
    task.defer(function()
        roleRefreshQueued = false
        if roleEnabled or highlightAllEnabled then
            updateRoleHighlights()
        end
                        if uiState.refreshHighlightDependents then
            uiState.refreshHighlightDependents()
        end
    end)
end
local playerConnections = {}    local characterConnections = {} local backpackConnections = {}
local function disconnectAll(list)
    if not list then
        return
    end
    for _, connection in ipairs(list) do
        connection:Disconnect()
    end
end
local function isRelevantRoleObject(inst)
    if inst:IsA("Tool") then
        return true
    end
    if inst.Name == "ForceField" then
        return true
    end
    return inst.Name:lower() == "hotpotatobomb"
end
local function watchCharacter(targetPlayer, character)
    disconnectAll(characterConnections[targetPlayer])
    characterConnections[targetPlayer] = nil
    if not character then
        return
    end
    local list = {}
    local function onDescendantChange(inst)
        if isRelevantRoleObject(inst) then
            refreshRoleHighlights()
        end
    end
    table.insert(list, character.DescendantAdded:Connect(onDescendantChange))
    table.insert(list, character.DescendantRemoving:Connect(onDescendantChange))
        local function watchHumanoid(inst)
        if not inst or not inst:IsA("Humanoid") then
            return
        end
        table.insert(list, inst.Died:Connect(function()
            refreshRoleHighlights()
        end))
                        local wasIgnored = hasIgnoredHealth(inst)
        table.insert(list, inst:GetPropertyChangedSignal("Health"):Connect(function()
            local isIgnored = hasIgnoredHealth(inst)
            if isIgnored ~= wasIgnored then
                                local droppedBelowLimit = wasIgnored and not isIgnored
                wasIgnored = isIgnored
                refreshRoleHighlights()
                if droppedBelowLimit then
                    notify(
                        targetPlayer.Name .. ": HP "
                            .. math.floor(inst.Health + 0.5) .. " (<=200)",
                        Color3.fromRGB(80, 220, 120)
                    )
                end
            end
        end))
        refreshRoleHighlights()
    end
    watchHumanoid(character:FindFirstChildOfClass("Humanoid"))
    table.insert(list, character.ChildAdded:Connect(watchHumanoid))
    characterConnections[targetPlayer] = list
end
local function watchBackpack(targetPlayer, backpack)
    disconnectAll(backpackConnections[targetPlayer])
    backpackConnections[targetPlayer] = nil
    if not backpack then
        return
    end
    local function onDescendantChange(inst)
        if isRelevantRoleObject(inst) then
            refreshRoleHighlights()
        end
    end
    backpackConnections[targetPlayer] = {
        backpack.DescendantAdded:Connect(onDescendantChange),
        backpack.DescendantRemoving:Connect(onDescendantChange),
    }
end
local function watchPlayer(targetPlayer)
    if targetPlayer == player then
        return
    end
    disconnectAll(playerConnections[targetPlayer])
    playerConnections[targetPlayer] = nil
    local list = {}
    table.insert(list, targetPlayer.CharacterAdded:Connect(function(character)
        watchCharacter(targetPlayer, character)
        watchBackpack(targetPlayer, targetPlayer:FindFirstChildOfClass("Backpack"))
        refreshRoleHighlights()
    end))
    table.insert(list, targetPlayer.CharacterRemoving:Connect(function()
                disconnectAll(characterConnections[targetPlayer])
        disconnectAll(backpackConnections[targetPlayer])
        characterConnections[targetPlayer] = nil
        backpackConnections[targetPlayer] = nil
        refreshRoleHighlights()
    end))
        table.insert(list, targetPlayer.ChildAdded:Connect(function(inst)
        if inst:IsA("Backpack") then
            watchBackpack(targetPlayer, inst)
            refreshRoleHighlights()
        end
    end))
    table.insert(list, targetPlayer.ChildRemoved:Connect(function(inst)
        if inst:IsA("Backpack") then
            disconnectAll(backpackConnections[targetPlayer])
            backpackConnections[targetPlayer] = nil
            refreshRoleHighlights()
        end
    end))
    playerConnections[targetPlayer] = list
    watchCharacter(targetPlayer, targetPlayer.Character)
    watchBackpack(targetPlayer, targetPlayer:FindFirstChildOfClass("Backpack"))
end
for _, otherPlayer in ipairs(Players:GetPlayers()) do
    watchPlayer(otherPlayer)
end
Players.PlayerAdded:Connect(watchPlayer)
Players.PlayerRemoving:Connect(function(targetPlayer)
    if targetPlayer == player then
        return
    end
    disconnectAll(playerConnections[targetPlayer])
    disconnectAll(characterConnections[targetPlayer])
    disconnectAll(backpackConnections[targetPlayer])
    playerConnections[targetPlayer] = nil
    characterConnections[targetPlayer] = nil
    backpackConnections[targetPlayer] = nil
    refreshRoleHighlights()
end)
refreshRoleHighlights()
end
do
    local BEARTRAP_COLOR = Color3.fromRGB(255, 150, 60)     local LOCAL_TRAP_COLOR = Color3.fromRGB(90, 200, 130)     local beartrapHighlights = {}     local beartrapLabels = {}
            local function getPlayerFromTrapName(instName)
        local username = instName:lower():match("beartrap_(.+)")
        if not username or username == "" then
            return nil
        end
        for _, otherPlayer in ipairs(Players:GetPlayers()) do
            if otherPlayer.Name:lower() == username then
                return otherPlayer
            end
        end
        return nil
    end
    local function getTrapColor(targetPlayer)
                        if targetPlayer == player then
            return LOCAL_TRAP_COLOR
        end
        local character = targetPlayer.Character
        local highlight = character and roleHighlights[character]
        if highlight then
            return highlight.FillColor
        end
        local color = getWeaponColor(targetPlayer)
        if color then
            return color
        end
        if hasForceField(character) then
            return FORCEFIELD_COLOR
        end
        return BEARTRAP_COLOR
    end
    local function removeBeartrapVisual(inst)
        local highlight = beartrapHighlights[inst]
        if highlight then
            highlight:Destroy()
            beartrapHighlights[inst] = nil
        end
        local label = beartrapLabels[inst]
        if label then
            label:Destroy()
            beartrapLabels[inst] = nil
        end
    end
    function uiState.clearBeartrapHighlights()
        for inst in pairs(beartrapHighlights) do
            removeBeartrapVisual(inst)
        end
        for inst in pairs(beartrapLabels) do
            removeBeartrapVisual(inst)
        end
    end
    local function getLabelAdornee(inst)
        if inst:IsA("BasePart") then
            return inst
        end
        return inst.PrimaryPart
            or inst:FindFirstChildWhichIsA("BasePart", true)
    end
    local function applyBeartrapVisual(inst, displayName, color)
                local highlight = beartrapHighlights[inst]
        if not highlight then
            highlight = Instance.new("Highlight")
            highlight.Name = "BeartrapHighlight"
            highlight.Adornee = inst
            highlight.FillTransparency = 1
            highlight.OutlineTransparency = 0
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.Parent = gui
            beartrapHighlights[inst] = highlight
        end
        highlight.FillColor = color
        highlight.OutlineColor = color
                local label = beartrapLabels[inst]
        local adornee = getLabelAdornee(inst)
        if not adornee then
            if label then
                label:Destroy()
                beartrapLabels[inst] = nil
            end
            return
        end
                if label and (
            not label.Parent
            or not label.Adornee
            or not label.Adornee.Parent
        ) then
            label:Destroy()
            beartrapLabels[inst] = nil
            label = nil
        end
        if not label then
            label = Instance.new("BillboardGui")
            label.Name = "BeartrapNameLabel"
            label.Size = UDim2.fromOffset(160, 18)
            label.StudsOffsetWorldSpace = Vector3.new(0, 2, 0)
            label.AlwaysOnTop = true
            label.ResetOnSpawn = false
            label.MaxDistance = 500
            label.Adornee = adornee
            local text = Instance.new("TextLabel")
            text.Size = UDim2.fromScale(1, 1)
            text.BackgroundTransparency = 1
            text.FontFace = FontKit.Bold
            text.TextSize = 13
            text.TextStrokeColor3 = Color3.new(0, 0, 0)
            text.TextStrokeTransparency = 0.15
            text.TextTruncate = Enum.TextTruncate.AtEnd
            text.Parent = label
            label.Parent = playerGui
            beartrapLabels[inst] = label
        end
        local text = label:FindFirstChildOfClass("TextLabel")
        if text then
            text.Text = displayName .. " trap"
            text.TextColor3 = color:Lerp(Color3.new(1, 1, 1), 0.3)
        end
    end
    local function updateBeartraps()
        if not uiState.beartrapHighlight then
            uiState.clearBeartrapHighlights()
            return
        end
        local wanted = {}
        for _, inst in ipairs(uiState.wsIndex.get("trap")) do
            if inst:IsDescendantOf(workspace)
                and inst.Name:lower():find("beartrap_", 1, true)
            then
                local targetPlayer = getPlayerFromTrapName(inst.Name)
                if targetPlayer and not isBlacklisted(targetPlayer) then
                    wanted[inst] = {
                        displayName = targetPlayer.DisplayName or targetPlayer.Name,
                        color = getTrapColor(targetPlayer),
                    }
                end
            end
        end
                for inst in pairs(beartrapHighlights) do
            if not wanted[inst] then
                removeBeartrapVisual(inst)
            end
        end
        for inst in pairs(beartrapLabels) do
            if not wanted[inst] then
                removeBeartrapVisual(inst)
            end
        end
                for inst, info in pairs(wanted) do
            applyBeartrapVisual(inst, info.displayName, info.color)
        end
    end
    function uiState.refreshBeartraps()
        updateBeartraps()
    end
    task.spawn(function()
        while gui.Parent do
            if uiState.beartrapHighlight then
                updateBeartraps()
            else
                uiState.clearBeartrapHighlights()
            end
            task.wait(5)
        end
    end)
    local beartrapButton, updateBeartrapToggle =
        createToggle("Beartraps ESP", 7, uiState.beartrapHighlight, uiState.visualsGroups.game,
            "Highlights and labels beartraps with the owner's name. Refreshes every 5 s.")
    beartrapButton.Activated:Connect(function()
        uiState.beartrapHighlight = not uiState.beartrapHighlight
        updateBeartrapToggle(uiState.beartrapHighlight)
        saveBlacklist()
        notifyToggle("Beartraps ESP on", "Beartraps ESP off", uiState.beartrapHighlight)
        uiState.refreshBeartraps()
    end)
end
do
local healthGuis = {}
local function destroyHealthGui(targetPlayer)
    local data = healthGuis[targetPlayer]
    if data then
        data.gui:Destroy()
        healthGuis[targetPlayer] = nil
    end
end
function clearHealthGuis()
    for targetPlayer in pairs(healthGuis) do
        destroyHealthGui(targetPlayer)
    end
end
local function createHealthGui(targetPlayer)
    local slot = uiState.tag.slot(targetPlayer, "Health", 4)
        local bar = Instance.new("Frame")
    bar.Name = "Bar"
    bar.Size = UDim2.fromOffset(46, 4)
    bar.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
    bar.BackgroundTransparency = 0.4
    bar.BorderSizePixel = 0
    bar.ClipsDescendants = true
    bar.Parent = slot.frame
    addCorner(bar, 2)
    local barOutline = Instance.new("UIStroke")
    barOutline.Thickness = 1
    barOutline.Color = Color3.fromRGB(0, 0, 0)
    barOutline.Transparency = 0.5
    barOutline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    barOutline.Parent = bar
    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale(1, 1)
    fill.BackgroundColor3 = Color3.fromRGB(70, 230, 110)
    fill.BorderSizePixel = 0
    fill.Parent = bar
    addCorner(fill, 2)
    local data = { gui = slot, fill = fill }
    healthGuis[targetPlayer] = data
    return data
end
local function updateHealthGui(targetPlayer)
    local character = targetPlayer.Character
    local humanoid = character
        and character:FindFirstChildOfClass("Humanoid")
    local head = character and (
        character:FindFirstChild("Head")
        or character:FindFirstChild("HumanoidRootPart")
    )
    if not humanoid or not head or humanoid.Health <= 0
        or hasIgnoredHealth(humanoid)
    then
        destroyHealthGui(targetPlayer)
        return
    end
    local data = healthGuis[targetPlayer] or createHealthGui(targetPlayer)
    data.gui.Adornee = head
    local maxHealth = math.max(humanoid.MaxHealth, 1)
    local ratio = math.clamp(humanoid.Health / maxHealth, 0, 1)
    data.fill.Size = UDim2.fromScale(ratio, 1)
        local green = Color3.fromRGB(70, 230, 110)
    local yellow = Color3.fromRGB(255, 210, 50)
    local red = Color3.fromRGB(235, 60, 60)
    if ratio >= 0.5 then
        data.fill.BackgroundColor3 = yellow:Lerp(green, (ratio - 0.5) * 2)
    else
        data.fill.BackgroundColor3 = red:Lerp(yellow, ratio * 2)
    end
end
local hb = {
    wanted = {},         playerConns = {},     charConns = {},   }
local function disconnectList(list)
    if list then
        for _, connection in ipairs(list) do
            connection:Disconnect()
        end
    end
end
function hb.computeWanted()
    local wanted = hb.wanted
    table.clear(wanted)
    if highlightAllEnabled then
        for _, otherPlayer in ipairs(Players:GetPlayers()) do
            if otherPlayer ~= player and not isBlacklisted(otherPlayer) then
                wanted[otherPlayer] = true
            end
        end
    elseif roleEnabled then
                                for adornee in pairs(roleHighlights) do
            local character = adornee
                        if not character:IsA("Model")
                or not character:FindFirstChildOfClass("Humanoid")
            then
                character = adornee:FindFirstAncestorOfClass("Model")
            end
            local otherPlayer = character
                and Players:GetPlayerFromCharacter(character)
            if otherPlayer
                and otherPlayer ~= player
                and not isBlacklisted(otherPlayer)
            then
                wanted[otherPlayer] = true
            end
        end
    end
end
function hb.onHealthEvent(targetPlayer)
    if hb.wanted[targetPlayer] then
        updateHealthGui(targetPlayer)
    end
end
function hb.refreshAll()
    hb.computeWanted()
    for targetPlayer in pairs(healthGuis) do
        if not hb.wanted[targetPlayer] then
            destroyHealthGui(targetPlayer)
        end
    end
    for targetPlayer in pairs(hb.wanted) do
        updateHealthGui(targetPlayer)
    end
end
uiState.healthRefreshAll = hb.refreshAll
function hb.watchCharacter(targetPlayer, character)
    disconnectList(hb.charConns[targetPlayer])
    local list = {}
    hb.charConns[targetPlayer] = list
    local function hook(humanoid)
        local function onChange()
            hb.onHealthEvent(targetPlayer)
        end
        table.insert(list, humanoid:GetPropertyChangedSignal("Health"):Connect(onChange))
        table.insert(list, humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(onChange))
        table.insert(list, humanoid.Died:Connect(onChange))
        onChange()
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        hook(humanoid)
    else
                task.spawn(function()
            local found = character:WaitForChild("Humanoid", 10)
            if found and hb.charConns[targetPlayer] == list then
                hook(found)
            end
        end)
    end
end
function hb.watchPlayer(targetPlayer)
    if targetPlayer == player or hb.playerConns[targetPlayer] then
        return
    end
    hb.playerConns[targetPlayer] = {
        targetPlayer.CharacterAdded:Connect(function(character)
            hb.watchCharacter(targetPlayer, character)
        end),
                targetPlayer.CharacterRemoving:Connect(function()
            destroyHealthGui(targetPlayer)
        end),
    }
    if targetPlayer.Character then
        hb.watchCharacter(targetPlayer, targetPlayer.Character)
    end
end
function hb.unwatchPlayer(targetPlayer)
    disconnectList(hb.playerConns[targetPlayer])
    disconnectList(hb.charConns[targetPlayer])
    hb.playerConns[targetPlayer] = nil
    hb.charConns[targetPlayer] = nil
    hb.wanted[targetPlayer] = nil
    destroyHealthGui(targetPlayer)
end
for _, existing in ipairs(Players:GetPlayers()) do
    hb.watchPlayer(existing)
end
Players.PlayerAdded:Connect(hb.watchPlayer)
Players.PlayerRemoving:Connect(hb.unwatchPlayer)
gui.Destroying:Connect(function()
    for targetPlayer in pairs(hb.playerConns) do
        hb.unwatchPlayer(targetPlayer)
    end
end)
end
do
local scrapHighlights = {} local scrapLabels = {}
function uiState.applyScrapHighlightStyle()
    for _, h in pairs(scrapHighlights) do
        h.FillTransparency = uiState.hlFillTransparency
        h.OutlineTransparency = uiState.hlOutlineTransparency
    end
end
local function getScrapLabelAdornee(inst)
        if inst:IsA("BasePart") then
        return inst
    end
    return inst.PrimaryPart
        or inst:FindFirstChildWhichIsA("BasePart", true)
end
local function removeScrapLabel(inst)
    local label = scrapLabels[inst]
    if label then
        label:Destroy()
        scrapLabels[inst] = nil
    end
end
local function removeScrapHighlight(inst)
    local highlight = scrapHighlights[inst]
    if highlight then
        highlight:Destroy()
        scrapHighlights[inst] = nil
    end
    removeScrapLabel(inst)
end
function clearScrapHighlights()
    for inst in pairs(scrapHighlights) do
        removeScrapHighlight(inst)
    end
end
local function applyScrapHighlight(inst)
    local highlight = scrapHighlights[inst]
    if not highlight then
        highlight = Instance.new("Highlight")
        highlight.Name = "ScrapHighlight"
        highlight.Adornee = inst
        highlight.FillTransparency = 1         highlight.OutlineTransparency = 0
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop         highlight.FillColor = SCRAP_COLOR
        highlight.OutlineColor = SCRAP_COLOR
        highlight.Parent = gui
        scrapHighlights[inst] = highlight
    end
    highlight.FillTransparency = uiState.hlFillTransparency
    highlight.OutlineTransparency = uiState.hlOutlineTransparency
                        local label = scrapLabels[inst]
    local labelAdornee = label and label.Adornee
    if label
        and (
            not label.Parent
            or not labelAdornee
            or not labelAdornee.Parent
        )
    then
        removeScrapLabel(inst)
    end
    if not scrapLabels[inst] then
        local adornee = getScrapLabelAdornee(inst)
        if adornee then
            local gui3d = Instance.new("BillboardGui")
            gui3d.Name = "ScrapNameLabel"
            gui3d.Size = UDim2.fromOffset(110, 16)
            gui3d.StudsOffsetWorldSpace = Vector3.new(0, 2, 0)
            gui3d.AlwaysOnTop = true
            gui3d.MaxDistance = 250
            gui3d.ResetOnSpawn = false
            local text = Instance.new("TextLabel")
            text.Size = UDim2.fromScale(1, 1)
            text.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
            text.BackgroundTransparency = 0.4
            text.BorderSizePixel = 0
            text.FontFace = FontKit.Medium
            text.TextSize = 12
            text.TextColor3 = SCRAP_COLOR
            text.TextStrokeTransparency = 0.6
            text.TextTruncate = Enum.TextTruncate.AtEnd
            text.Text = SCRAP_NAMES[inst.Name:lower()] or inst.Name
            text.Parent = gui3d
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0, 3)
            c.Parent = text
            gui3d.Adornee = adornee
            gui3d.Parent = playerGui
            scrapLabels[inst] = gui3d
        end
    end
end
local function updateScrapHighlights()
        for inst in pairs(scrapHighlights) do
        if not inst:IsDescendantOf(workspace) then
            removeScrapHighlight(inst)
        end
    end
    local folder = workspace:FindFirstChild("ScrapPieces")
    if not folder then
        return
    end
    for _, inst in ipairs(folder:GetDescendants()) do
                        if inst:IsA("Model") then
            applyScrapHighlight(inst)
        elseif inst:IsA("BasePart")
            and not inst:FindFirstAncestorOfClass("Model")
        then
            applyScrapHighlight(inst)
        end
    end
end
task.spawn(function()
    while true do
        if scrapEnabled then
            updateScrapHighlights()
        end
        task.wait(2)     end
end)
end
local clearObjectNameLabels
do
local objectNameLabels = {}     local objectNameCandidates = {} local lastCandidateScan = 0
local function getObjectNameAdornee(inst)
        if inst:IsA("BasePart") then
        return inst
    end
    return inst.PrimaryPart
        or inst:FindFirstChildWhichIsA("BasePart", true)
end
local function removeObjectNameLabel(inst)
    local label = objectNameLabels[inst]
    if label then
        label:Destroy()
        objectNameLabels[inst] = nil
    end
end
function clearObjectNameLabels()
    for inst in pairs(objectNameLabels) do
        removeObjectNameLabel(inst)
    end
end
local function applyObjectNameLabel(inst)
        local label = objectNameLabels[inst]
    local labelAdornee = label and label.Adornee
    if label
        and (
            not label.Parent
            or not labelAdornee
            or not labelAdornee.Parent
        )
    then
        removeObjectNameLabel(inst)
    end
    if objectNameLabels[inst] then
        return
    end
    local anchor = getObjectNameAdornee(inst)
    if not anchor then
        return
    end
    local gui3d = Instance.new("BillboardGui")
    gui3d.Name = "ObjectLabel"
    gui3d.Size = UDim2.fromOffset(240, 16)     gui3d.StudsOffsetWorldSpace = Vector3.new(0, anchor.Size.Y / 2 + 2, 0)
    gui3d.AlwaysOnTop = true
    gui3d.MaxDistance = OBJECT_NAMES_RADIUS
    gui3d.ResetOnSpawn = false
    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
    text.BackgroundTransparency = 0.4
    text.BorderSizePixel = 0
    text.FontFace = FontKit.Medium
    text.TextSize = 12
    text.TextColor3 = OBJECT_NAMES_COLOR
    text.TextStrokeTransparency = 0.6
    text.TextTruncate = Enum.TextTruncate.AtEnd
            local ok, fullPath = pcall(function()
        return inst:GetFullName()
    end)
    text.Text = ok and fullPath or inst.Name
    text.Parent = gui3d
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 3)
    c.Parent = text
    gui3d.Adornee = anchor
    gui3d.Parent = playerGui
    objectNameLabels[inst] = gui3d
end
local function updateObjectNames(myRoot)
        for inst in pairs(objectNameLabels) do
        if not inst:IsDescendantOf(workspace) then
            removeObjectNameLabel(inst)
        end
    end
    local rootPos = myRoot.Position
    local now = os.clock()
            if now - lastCandidateScan >= 15 then
        lastCandidateScan = now
        table.clear(objectNameCandidates)
                local characters = {}
        for _, otherPlayer in ipairs(Players:GetPlayers()) do
            if otherPlayer.Character then
                characters[otherPlayer.Character] = true
            end
        end
        for _, inst in ipairs(workspace:GetDescendants()) do
            if (inst:IsA("Model") or inst:IsA("BasePart"))
                and not inst:IsA("Terrain")
            then
                                local ancestor = inst
                local insideCharacter = false
                while ancestor and ancestor ~= workspace do
                    if characters[ancestor] then
                        insideCharacter = true
                        break
                    end
                    ancestor = ancestor.Parent
                end
                if not insideCharacter then
                    table.insert(objectNameCandidates, inst)
                end
            end
        end
    end
        local near = {}
    for _, inst in ipairs(objectNameCandidates) do
        local anchor = getObjectNameAdornee(inst)
        if anchor and anchor.Parent then
            local dist = (anchor.Position - rootPos).Magnitude
            if dist <= OBJECT_NAMES_RADIUS then
                table.insert(near, { inst = inst, dist = dist })
            end
        end
    end
    table.sort(near, function(a, b)
        return a.dist < b.dist
    end)
    local wanted = {}
    for index = 1, math.min(#near, OBJECT_NAMES_MAX) do
        local entry = near[index]
        wanted[entry.inst] = true
        applyObjectNameLabel(entry.inst)
    end
        for inst in pairs(objectNameLabels) do
        if not wanted[inst] then
            removeObjectNameLabel(inst)
        end
    end
end
task.spawn(function()
    while true do
        if objectNamesEnabled then
            local character = player.Character
            local myRoot = character
                and character:FindFirstChild("HumanoidRootPart")
            if myRoot then
                updateObjectNames(myRoot)
            end
        end
        task.wait(0.5)
    end
end)
end
local clearMineZones
do
local minesFolder = nil
local mineZones = {}
local MINE_OUTLINE_COLOR = Color3.fromRGB(0, 255, 170)
local function getMineBounds(inst)
    if inst:IsA("BasePart") then
        return inst.CFrame, inst.Size
    end
        local cf, size = inst:GetBoundingBox()
    return cf, size
end
local function removeMineZone(inst)
    local zone = mineZones[inst]
    if zone then
        zone:Destroy()
        mineZones[inst] = nil
    end
end
function clearMineZones()
    for inst in pairs(mineZones) do
        removeMineZone(inst)
    end
        if minesFolder then
        minesFolder:Destroy()
        minesFolder = nil
    end
end
local function sanitizeMineClone(clone)
    local doomed = {}
    for _, child in ipairs(clone:GetDescendants()) do
        if child:IsA("BaseScript")
            or child:IsA("Sound")
            or child:IsA("ParticleEmitter")
            or child:IsA("Fire")
            or child:IsA("Smoke")
            or child:IsA("Light")
            or child:IsA("Explosion")
        then
            table.insert(doomed, child)
        end
    end
    for _, child in ipairs(doomed) do
        child:Destroy()
    end
end
local function applyMineZone(inst, folder)
    local zone = mineZones[inst]
        if zone and not zone.Parent then
        removeMineZone(inst)
        zone = nil
    end
    if zone then
        return
    end
        pcall(function()
        inst.Archivable = true
    end)
    zone = inst:Clone()
    if not zone then
                local cf, size = getMineBounds(inst)
        zone = Instance.new("Part")
        zone.Size = size
        zone.CFrame = cf + Vector3.new(0, 1, 0)
        zone.Transparency = MINE_ZONE_TRANSPARENCY
    end
    sanitizeMineClone(zone)
    if zone:IsA("Model") then
        for _, part in ipairs(zone:GetDescendants()) do
            if part:IsA("BasePart") then
                part.Anchored = true
                part.CanCollide = false                 part.CanQuery = false                   part.CanTouch = false
                                if part.Transparency < 1 then
                    part.Transparency = MINE_ZONE_TRANSPARENCY
                end
            end
        end
        zone:PivotTo(inst:GetPivot() + Vector3.new(0, 1, 0))
    elseif zone:IsA("BasePart") then
        zone.Anchored = true
        zone.CanCollide = false
        zone.CanQuery = false
        zone.CanTouch = false
        zone.CastShadow = false
        if zone.Transparency < 1 then
            zone.Transparency = MINE_ZONE_TRANSPARENCY
        end
        zone.CFrame = inst.CFrame + Vector3.new(0, 1, 0)
    end
        local outline = Instance.new("Highlight")
    outline.Name = "MineOutline"
    outline.FillTransparency = 1
    outline.OutlineTransparency = 0
    outline.FillColor = MINE_OUTLINE_COLOR
    outline.OutlineColor = MINE_OUTLINE_COLOR
    outline.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    outline.Adornee = zone
    outline.Parent = zone
    zone.Name = "MineZone"
    zone.Parent = folder
    mineZones[inst] = zone
end
local function updateMineZones()
    if not minesFolder or not minesFolder.Parent then
        minesFolder = Instance.new("Folder")
        minesFolder.Name = "DUELS_MineZones"
        minesFolder.Parent = workspace
    end
            local matches = {}
    local matchedModels = {}
    for _, inst in ipairs(uiState.wsIndex.get("mine")) do
        if not inst:IsDescendantOf(workspace) then
            continue
        end
        local name = inst.Name:lower()
                                local isOwnObject = minesFolder
            and (inst == minesFolder or inst:IsDescendantOf(minesFolder))
        if not isOwnObject
            and (name:find("mine") or name:find("eye"))
            and (inst:IsA("Model") or inst:IsA("BasePart"))
        then
            table.insert(matches, inst)
            if inst:IsA("Model") then
                matchedModels[inst] = true
            end
        end
    end
        for _, inst in ipairs(matches) do
        local skip = false
        if inst:IsA("BasePart") then
            local model = inst:FindFirstAncestorOfClass("Model")
            if model and matchedModels[model] then
                skip = true
            end
        end
        if not skip then
            applyMineZone(inst, minesFolder)
        end
    end
end
task.spawn(function()
    while true do
        if minesEnabled then
            updateMineZones()
        end
        task.wait(1)
    end
end)
end
uiState.lastSimonText = nil
uiState.deathOrderAllWasOn = nil
uiState.simonCommandId = 0
local pendingSprintId = nil
local SIMON_BLOCK_KEYS = {
    ["SimonBlockMove"] = {
        Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D,
        Enum.KeyCode.Space,
        Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.Left, Enum.KeyCode.Right,
                Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift,
    },
    ["SimonBlockDance"] = { Enum.KeyCode.B },
    ["SimonBlockSprint"] = { Enum.KeyCode.LeftControl, Enum.KeyCode.RightControl },
    ["SimonBlockWalk"] = { Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift },
}
local SIMON_BLOCK_NAMES = { "SimonBlockMove", "SimonBlockDance", "SimonBlockSprint", "SimonBlockWalk" }
uiState.simonBlocksActive = false
uiState.simonBlockSetAt = 0
uiState.simonHiddenGrace = 0.3
uiState.finishBackWallPadding = 10
function uiState.inFinishBackWall()
    local map = workspace:FindFirstChild("Map")
    local arena = map and map:FindFirstChild("SimonRaceArena")
    local part = arena and arena:FindFirstChild("FinishBackWall")
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not part or not root then
        return false
    end
    local cf, size
    if part:IsA("BasePart") then
        cf, size = part.CFrame, part.Size
    elseif part:IsA("Model") then
        local ok, bboxCf, bboxSize = pcall(function()
            return part:GetBoundingBox()
        end)
        if not ok or not bboxCf then
            return false
        end
        cf, size = bboxCf, bboxSize
    else
        return false
    end
    local localPos = cf:Inverse() * root.Position
    local pad = uiState.finishBackWallPadding
    return math.abs(localPos.X) <= size.X / 2 + pad
        and math.abs(localPos.Y) <= size.Y / 2 + pad
        and math.abs(localPos.Z) <= size.Z / 2 + pad
end
local function clearSimonBlocks()
    for _, actionName in ipairs(SIMON_BLOCK_NAMES) do
        pcall(function()
            ContextActionService:UnbindAction(actionName)
        end)
    end
    uiState.simonBlocksActive = false
end
local function setSimonBlock(actionName)
    if uiState.inFinishBackWall() then
        return
    end
    local keyCodes = SIMON_BLOCK_KEYS[actionName]
            ContextActionService:BindActionAtPriority(
        actionName,
        function()
            return Enum.ContextActionResult.Sink
        end,
        false,
        Enum.ContextActionPriority.High.Value + 1000,
        unpack(keyCodes)
    )
    uiState.simonBlocksActive = true
    uiState.simonBlockSetAt = os.clock()
end
local function simonPressKey(keyCode, duration)
    if uiState.inFinishBackWall() then
        return
    end
    task.spawn(function()
        pcall(function()
            VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
        end)
        task.wait(duration)
        pcall(function()
            VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
        end)
    end)
end
-- Auto crouch: gra moze uzywac Ctrl albo C, a crouch jest utrzymywany klawiszem.
-- Probujemy po kolei, sprawdzamy czy postac faktycznie kuca i trzymamy klawisz
-- do nastepnej komendy Simona (max 6 s), zeby nie wstac przed sprawdzeniem.
uiState.simonCrouchKey = nil
function uiState.simonCrouch(commandId)
    if uiState.inFinishBackWall() then
        return
    end
    local character = player.Character
    local hum = character and character:FindFirstChildOfClass("Humanoid")
    if not hum then
        return
    end
    local function snapshot()
        return {
            walk = hum.WalkSpeed,
            hip = hum.HipHeight,
            cam = hum.CameraOffset,
        }
    end
    local function isCrouching(base)
        if hum.WalkSpeed < base.walk - 0.5 then
            return true
        end
        if math.abs(hum.HipHeight - base.hip) > 0.05 then
            return true
        end
        if (hum.CameraOffset - base.cam).Magnitude > 0.05 then
            return true
        end
        for name, value in pairs(character:GetAttributes()) do
            if value == true and tostring(name):lower():find("crouch", 1, true) then
                return true
            end
        end
        local ok, tracks = pcall(function()
            return hum:GetPlayingAnimationTracks()
        end)
        if ok and tracks then
            for _, track in ipairs(tracks) do
                local trackName = (track.Name or ""):lower()
                local animName = track.Animation and (track.Animation.Name or ""):lower() or ""
                if trackName:find("crouch", 1, true) or animName:find("crouch", 1, true) then
                    return true
                end
            end
        end
        return false
    end
    local function setKey(key, down)
        pcall(function()
            VirtualInputManager:SendKeyEvent(down, key, false, game)
        end)
    end
    task.spawn(function()
        local held = {}
        local base = snapshot()
        local candidates = { Enum.KeyCode.LeftControl, Enum.KeyCode.C }
        if uiState.simonCrouchKey then
            candidates = { uiState.simonCrouchKey }
        end
        local worked = false
        for _, key in ipairs(candidates) do
            setKey(key, true)
            held[#held + 1] = key
            task.wait(0.3)
            if isCrouching(base) or uiState.simonCrouchKey then
                uiState.simonCrouchKey = key
                worked = true
                break
            end
            setKey(key, false)
            held[#held] = nil
            task.wait(0.1)
        end
        if not worked then
            -- brak widocznego efektu: trzymamy oba klawisze naraz
            for _, key in ipairs({ Enum.KeyCode.LeftControl, Enum.KeyCode.C }) do
                setKey(key, true)
                held[#held + 1] = key
            end
        end
        local startedAt = os.clock()
        while os.clock() - startedAt < 6
            and uiState.simonCommandId == commandId
            and hum.Parent
        do
            task.wait(0.05)
        end
        for _, key in ipairs(held) do
            setKey(key, false)
        end
    end)
end
do
    local posConn = nil
    local function onPosition()
        if uiState.simonBlocksActive and uiState.inFinishBackWall() then
            clearSimonBlocks()
        end
    end
    local function bindRoot(character)
        if posConn then
            posConn:Disconnect()
            posConn = nil
        end
        local root = character and character:WaitForChild("HumanoidRootPart", 10)
        if root then
            posConn = root:GetPropertyChangedSignal("Position"):Connect(onPosition)
        end
    end
    task.spawn(bindRoot, player.Character)
    player.CharacterAdded:Connect(bindRoot)
end
local buildSeatBarrier
local clearSeatBarrier
do
local SEAT_BARRIER_HEIGHT = 26
local SEAT_BARRIER_SEGMENTS = 40
local SEAT_BARRIER_SHRINK = 3 local SEAT_BARRIER_TRANSPARENCY = 0.8 local SEAT_BARRIER_COLOR = Color3.fromRGB(163, 162, 165) local SEAT_BARRIER_OVERLAP = 0.6
local seatBarrierFolder = nil
local seatBarrierActive = false
local seatLastCenter = nil
local seatLastRadius = nil
local function getChairRingGeometry()
    local ring = workspace:FindFirstChild("ChairRing")
    if not ring then
        return nil, nil
    end
    local positions = {}
    for _, inst in ipairs(ring:GetChildren()) do
        if inst.Name:match("^Chair_%d+$") then
            local ok, pos = pcall(function()
                if inst:IsA("BasePart") then
                    return inst.Position
                end
                return inst:GetPivot().Position
            end)
            if ok and pos then
                positions[#positions + 1] = pos
            end
        end
    end
    if #positions < 3 then
        return nil, nil
    end
        local center = Vector3.zero
    for _, pos in ipairs(positions) do
        center += pos
    end
    center /= #positions
        local radius = 0
    for _, pos in ipairs(positions) do
        radius += (pos - center).Magnitude
    end
    radius /= #positions
    return center, radius
end
local function buildSeatBarrierSegments(center, radius)
    if seatBarrierFolder then
        seatBarrierFolder:Destroy()
    end
    seatBarrierFolder = Instance.new("Folder")
    seatBarrierFolder.Name = "SeatBarrier"
    seatBarrierFolder.Parent = workspace
        local wallMidY = center.Y + SEAT_BARRIER_HEIGHT / 2 - 2
                local skinOk = pcall(function()
        local anchor = Instance.new("Part")
        anchor.Name = "SeatBarrierAnchor"
        anchor.Anchored = true
        anchor.CanCollide = false
        anchor.CanQuery = false
        anchor.CanTouch = false
        anchor.CastShadow = false
        anchor.Transparency = 1
        anchor.Size = Vector3.new(0.2, 0.2, 0.2)
        anchor.CFrame = CFrame.new(center.X, wallMidY, center.Z)
        anchor.Parent = seatBarrierFolder
        local tube = Instance.new("CylinderHandleAdornment")
        tube.Name = "SeatBarrierSkin"
        tube.Adornee = anchor
                tube.CFrame = CFrame.Angles(math.pi / 2, 0, 0)
        tube.Height = SEAT_BARRIER_HEIGHT
        tube.Radius = radius + 0.5
        tube.InnerRadius = math.max(radius - 0.5, 0)
        tube.Color3 = SEAT_BARRIER_COLOR
        tube.Transparency = SEAT_BARRIER_TRANSPARENCY
        tube.AlwaysOnTop = false
        tube.ZIndex = 1
        tube.Parent = anchor
    end)
    for i = 0, SEAT_BARRIER_SEGMENTS - 1 do
        local a1 = (i / SEAT_BARRIER_SEGMENTS) * math.pi * 2
        local a2 = ((i + 1) / SEAT_BARRIER_SEGMENTS) * math.pi * 2
        local mid = (a1 + a2) / 2
        local length = 2 * math.sin((a2 - a1) / 2) * radius
            + SEAT_BARRIER_OVERLAP
        local pos = Vector3.new(
            center.X + math.cos(mid) * radius,
            wallMidY,
            center.Z + math.sin(mid) * radius
        )
        local segment = Instance.new("Part")
        segment.Name = "SeatBarrierSegment"
        segment.Anchored = true
        segment.CanCollide = true
        segment.CanQuery = false         segment.CanTouch = false
                segment.Transparency = skinOk and 1 or SEAT_BARRIER_TRANSPARENCY
        segment.Color = SEAT_BARRIER_COLOR
        segment.CastShadow = false
                segment.Size = Vector3.new(1, SEAT_BARRIER_HEIGHT, length)
        segment.CFrame = CFrame.lookAt(pos, Vector3.new(
            center.X + math.cos(a1) * radius,
            wallMidY,
            center.Z + math.sin(a1) * radius
        ))
        segment.Parent = seatBarrierFolder
    end
end
clearSeatBarrier = function()
    seatBarrierActive = false
    if seatBarrierFolder then
        seatBarrierFolder:Destroy()
        seatBarrierFolder = nil
    end
    seatLastCenter = nil
    seatLastRadius = nil
end
buildSeatBarrier = function()
    seatBarrierActive = true
    uiState.seatBarrierSetAt = os.clock()
    seatLastCenter = nil
    seatLastRadius = nil
end
function uiState.seatBarrierIsActive()
    return seatBarrierActive
end
task.spawn(function()
    while true do
        if seatBarrierActive then
            local center, radius = getChairRingGeometry()
            if center then
                radius = math.max(radius - SEAT_BARRIER_SHRINK, 1)
                local changed = seatLastCenter == nil
                    or (center - seatLastCenter).Magnitude > 0.5
                    or math.abs(radius - seatLastRadius) > 0.5
                if changed then
                    seatLastCenter = center
                    seatLastRadius = radius
                    buildSeatBarrierSegments(center, radius)
                end
            elseif seatBarrierFolder
                and #seatBarrierFolder:GetChildren() > 0
            then
                                seatBarrierFolder:Destroy()
                seatBarrierFolder = nil
            end
        end
        task.wait(0.5)
    end
end)
end
do
            local SPAWN_MODEL_EXTEND_DOWN = 5
    local SPAWN_MODEL_HEIGHT = 18 + SPAWN_MODEL_EXTEND_DOWN
    local SPAWN_MODEL_RADIUS = 3.0
    local SPAWN_MODEL_SEGMENTS = 24
    local SPAWN_MODEL_OVERLAP = 0.6
    local SPAWN_MODEL_COLOR = Color3.fromRGB(120, 200, 255)
                local SPAWN_MODEL_COLLIDER_TRANSPARENCY = 1
                local SPAWN_MODEL_VISUAL_TRANSPARENCY = 0.8
    local SPAWN_MODEL_VISUAL_SEGMENTS = 40
    local SPAWN_MODEL_VISUAL_THICKNESS = 0.05
    local enabled = false
    local modelFolder = nil
    local function clearModel()
        if modelFolder then
            modelFolder:Destroy()
            modelFolder = nil
        end
                local stale = workspace:FindFirstChild("SpawnModel")
        if stale then
            stale:Destroy()
        end
    end
    clearModel()
    local function addPart(name, size, cframe, collide, transparency)
        local part = Instance.new("Part")
        part.Name = name
        part.Anchored = true
        part.CanCollide = collide
        part.CanQuery = false         part.CanTouch = false
        part.CastShadow = false
        part.Material = Enum.Material.SmoothPlastic
        part.Transparency = transparency
        part.Color = SPAWN_MODEL_COLOR
        part.Size = size
        part.CFrame = cframe
        part.Parent = modelFolder
        return part
    end
    local function spawnModel()
        clearModel()
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root then
            return false
        end
        modelFolder = Instance.new("Folder")
        modelFolder.Name = "SpawnModel"
        modelFolder.Parent = workspace
        local center = root.Position
        local bottomY = center.Y - 3 - SPAWN_MODEL_EXTEND_DOWN
        local wallMidY = bottomY + SPAWN_MODEL_HEIGHT / 2
        for i = 0, SPAWN_MODEL_SEGMENTS - 1 do
            local a1 = (i / SPAWN_MODEL_SEGMENTS) * math.pi * 2
            local a2 = ((i + 1) / SPAWN_MODEL_SEGMENTS) * math.pi * 2
            local mid = (a1 + a2) / 2
            local length = 2 * math.sin((a2 - a1) / 2) * SPAWN_MODEL_RADIUS
                + SPAWN_MODEL_OVERLAP
            local pos = Vector3.new(
                center.X + math.cos(mid) * SPAWN_MODEL_RADIUS,
                wallMidY,
                center.Z + math.sin(mid) * SPAWN_MODEL_RADIUS
            )
            addPart(
                "SpawnModelWall",
                Vector3.new(1, SPAWN_MODEL_HEIGHT, length),
                CFrame.lookAt(pos, Vector3.new(
                    center.X + math.cos(a1) * SPAWN_MODEL_RADIUS,
                    wallMidY,
                    center.Z + math.sin(a1) * SPAWN_MODEL_RADIUS
                )),
                true,
                SPAWN_MODEL_COLLIDER_TRANSPARENCY
            )
        end
                                        local skinOk = pcall(function()
            local anchor = addPart(
                "SpawnModelAnchor",
                Vector3.new(0.2, 0.2, 0.2),
                CFrame.new(center.X, wallMidY, center.Z),
                false,
                1
            )
            local tube = Instance.new("CylinderHandleAdornment")
            tube.Name = "SpawnModelSkin"
            tube.Adornee = anchor
                        tube.CFrame = CFrame.Angles(math.pi / 2, 0, 0)
            tube.Height = SPAWN_MODEL_HEIGHT
            tube.Radius = SPAWN_MODEL_RADIUS + 0.5
            tube.InnerRadius = SPAWN_MODEL_RADIUS - 0.5
            tube.Color3 = SPAWN_MODEL_COLOR
            tube.Transparency = SPAWN_MODEL_VISUAL_TRANSPARENCY
            tube.AlwaysOnTop = false
            tube.ZIndex = 1
            tube.Parent = anchor
        end)
                if not skinOk then
            local visualCount = SPAWN_MODEL_VISUAL_SEGMENTS
            local visualChord = 2 * math.sin(math.pi / visualCount) * SPAWN_MODEL_RADIUS
            for i = 0, visualCount - 1 do
                local a1 = (i / visualCount) * math.pi * 2
                local a2 = ((i + 1) / visualCount) * math.pi * 2
                local mid = (a1 + a2) / 2
                local pos = Vector3.new(
                    center.X + math.cos(mid) * SPAWN_MODEL_RADIUS,
                    wallMidY,
                    center.Z + math.sin(mid) * SPAWN_MODEL_RADIUS
                )
                addPart(
                    "SpawnModelSkin",
                                        Vector3.new(
                        SPAWN_MODEL_VISUAL_THICKNESS,
                        SPAWN_MODEL_HEIGHT,
                        visualChord + 0.02
                    ),
                    CFrame.lookAt(pos, Vector3.new(
                        center.X + math.cos(a1) * SPAWN_MODEL_RADIUS,
                        wallMidY,
                        center.Z + math.sin(a1) * SPAWN_MODEL_RADIUS
                    )),
                    false,
                    SPAWN_MODEL_VISUAL_TRANSPARENCY
                )
            end
        end
        return true
    end
    function uiState.spawnModelGet()
        return enabled
    end
    function uiState.spawnModelSet(state)
        enabled = state and true or false
        if enabled then
            if not spawnModel() then
                enabled = false
                notify("Spawn Model: no character")
            end
        else
            clearModel()
        end
        if uiState.spawnModelUpdate then
            uiState.spawnModelUpdate(enabled)
        end
        return enabled
    end
    function uiState.spawnModelToggle()
        return uiState.spawnModelSet(not enabled)
    end
        player.CharacterAdded:Connect(function(character)
        if not enabled then
            return
        end
        clearModel()
        task.spawn(function()
            local root = character:WaitForChild("HumanoidRootPart", 10)
            if root and enabled then
                spawnModel()
            end
        end)
    end)
end
local function hasWord(text, word)
    return text:find(word, 1, true) ~= nil
end
function uiState.hasWholeWord(text, word, allowPlural)
    if word == "" then
        return false
    end
    local init = 1
    while true do
        local first, last = text:find(word, init, true)
        if not first then
            return false
        end
        local before = first == 1 and "" or text:sub(first - 1, first - 1)
        local after = text:sub(last + 1, last + 1)
        if allowPlural and after == "s" then
            after = text:sub(last + 2, last + 2)
        end
        if not before:match("[%w_]") and not after:match("[%w_]") then
            return true
        end
        init = first + 1
    end
end
uiState.simonActionDelay = 0.5
uiState.findSeatBlockTime = 0.5
local function handleSimonText(rawText)
        if uiState.inFinishBackWall() then
        uiState.simonCommandId = uiState.simonCommandId + 1
        pendingSprintId = nil
        clearSimonBlocks()
        clearSeatBarrier()
        return
    end
        local t = rawText:lower():gsub("['`’]", "")
            t = t:gsub("%f[%a]do%s+not%f[%A]", "dont")
    uiState.simonCommandId = uiState.simonCommandId + 1
    clearSimonBlocks()
            clearSeatBarrier()
        if uiState.simonOpts.deathOrder and hasWord(t, "death order") then
                if uiState.deathOrderAllWasOn == nil then
            uiState.deathOrderAllWasOn = highlightAllEnabled
        end
        if not highlightAllEnabled then
            highlightAllEnabled = true
            updateAll(true)
            refreshRoleHighlights()
        end
        if not hotkeyEnabled then
            hotkeyEnabled = true
            updateHotkey(true)
        end
        if not autoClickEnabled then
            autoClickEnabled = true
            updateClick(true)
        end
        notify("Death Order: Highlights + Aim lock + Auto Shoot")
    end
    if uiState.simonOpts.mines and hasWord(t, "simon says") and hasWord(t, "memorize") and hasWord(t, "mine") then
        if not minesEnabled then
            minesEnabled = true
            updateMines(true)
            if uiState.finishZoneSync then
                uiState.finishZoneSync()
            end
            notify("Memorize the mines: Mine field ESP on")
        end
    end
    if uiState.simonOpts.mazeMap and hasWord(t, "simon says") and hasWord(t, "memorize")
        and t:find("way out", 1, true)
    then
        local myId = uiState.simonCommandId
        task.spawn(function()
            local previous
            local startedAt = os.clock()
            while uiState.simonCommandId == myId and os.clock() - startedAt < 30 do
                local simon = playerGui:FindFirstChild("SimonUI")
                local main = simon and simon:FindFirstChild("Main")
                local timer = main and main:FindFirstChild("ReactTimer")
                local value = timer and tonumber(tostring(timer.Text):match("%d+%.?%d*"))
                if value then
                    -- stary, nieruchomy tekst timera nie odpala; liczy sie dopiero odliczanie
                    if previous and value < previous and value > 0 and value < 4 then
                        if uiState.mazeMapBuild then
                            uiState.mazeMapBuild()
                            notify("Memorize the way out: Maze ESP on")
                        end
                        return
                    end
                    previous = value
                end
                task.wait(0.03)
            end
        end)
    end
                            local myName = (player.DisplayName:lower():gsub("['`’]", ""))
    if uiState.simonOpts.duel
        and uiState.hasWholeWord(t, myName, false)
        and uiState.hasWholeWord(t, "duel", true)
        and not uiState.hasWholeWord(t, "obby", true)
    then
        if not hotkeyEnabled then
            hotkeyEnabled = true
            updateHotkey(true)
        end
        if not autoClickEnabled then
            autoClickEnabled = true
            updateClick(true)
        end
        notify("Targeted: Aim lock + Auto Shoot")
    end
                        local stopAtValue = hasWord(t, "simon")
        and t:match("stop[^%d]*at%s+([%d%.]+)")
    if stopAtValue then
        setSplitCommandTarget(stopAtValue)
    else
        clearSplitCommandTarget()
    end
                            if hasWord(t, "dont") and uiState.hasWholeWord(t, "move", false) then
        local myId = uiState.simonCommandId
        task.delay(1.3, function()
            if uiState.simonOpts.dontMove and uiState.simonCommandId == myId then
                setSimonBlock("SimonBlockMove")
            end
        end)
    elseif uiState.simonOpts.findSeat and t:match("^%s*find a seat%.?%s*$") then
                                                        setSimonBlock("SimonBlockMove")
        local seatId = uiState.simonCommandId
        task.delay(uiState.findSeatBlockTime, function()
            if uiState.simonCommandId == seatId then
                clearSimonBlocks()
            end
        end)
        buildSeatBarrier()
    elseif uiState.simonOpts.move and uiState.hasWholeWord(t, "move", false) then
        setSimonBlock("SimonBlockMove")
    end
    local simonSays = hasWord(t, "simon says")
    local isForbidden = hasWord(t, "dont")
            if uiState.simonOpts.walk and hasWord(t, "walk") then
        setSimonBlock("SimonBlockWalk")
    end
                local timedAction = t:match("^%s*simon%s+says%s+(%a+)%s*%.?%s*$")
    if (timedAction == "jump" or timedAction == "crouch" or timedAction == "dance")
        and uiState.simonOpts[timedAction] then
                        local myId = uiState.simonCommandId
        task.delay(uiState.simonActionDelay, function()
            if uiState.simonCommandId ~= myId then
                return
            end
            if timedAction == "jump" then
                simonPressKey(Enum.KeyCode.Space, 0)
                notify("Auto Jumped")
            elseif timedAction == "crouch" then
                uiState.simonCrouch(myId)
                notify("Auto Crouched")
            else
                simonPressKey(Enum.KeyCode.B, 0)
                notify("Auto Danced")
            end
        end)
    elseif simonSays and not isForbidden then
                if hasWord(t, "sprint") then
                                                local myId = uiState.simonCommandId
            pendingSprintId = myId
            task.delay(1.7, function()
                if uiState.simonOpts.sprint and uiState.simonCommandId == myId and pendingSprintId == myId then
                    pendingSprintId = nil
                    simonPressKey(Enum.KeyCode.LeftShift, 1)
                    notify("Auto Sprinted")
                end
            end)
        end
    else
                if not uiState.simonOpts.blockFake then
            -- blokowanie wylaczone
        elseif hasWord(t, "dance") then
            setSimonBlock("SimonBlockDance")
        elseif hasWord(t, "sprint") then
            setSimonBlock("SimonBlockSprint")
        end
    end
end
UserInputService.InputBegan:Connect(function(input, _gameProcessed)
    if input.UserInputType ~= Enum.UserInputType.Keyboard then
        return
    end
    if input.KeyCode == Enum.KeyCode.LeftShift
        or input.KeyCode == Enum.KeyCode.RightShift
    then
        pendingSprintId = nil
    end
end)
local function getSimonLabel()
    local simon = playerGui:FindFirstChild("SimonUI")
    if not simon then
        return nil
    end
        local main = simon:FindFirstChild("Main")
    local announce = main and main:FindFirstChild("AnnounceFrame")
    local label = announce and announce:FindFirstChild("TextLabel")
    if label then
        return label
    end
            local announceAny = simon:FindFirstChild("AnnounceFrame", true)
    label = announceAny and announceAny:FindFirstChild("TextLabel", true)
    if label then
        return label
    end
        announceAny = playerGui:FindFirstChild("AnnounceFrame", true)
    label = announceAny and announceAny:FindFirstChild("TextLabel", true)
    if label and label.Text:match("%S") then
        return label
    end
        local best, bestLength = nil, 0
    for _, desc in ipairs(simon:GetDescendants()) do
        if desc:IsA("TextLabel") then
            local trimmed = desc.Text:match("^%s*(.-)%s*$")
            if #trimmed > bestLength then
                best = desc
                bestLength = #trimmed
            end
        end
    end
    return best
end
task.spawn(function()
        local nextSimonDebug = 0
                local lastSplitText = nil
                local AUTO_OFF_COMMAND = "simon has taken the guns back"
    local lastRoundText = nil
    local function handleSplitText(rawText)
        local t = rawText:lower()
        local stopAtValue = hasWord(t, "simon")
            and t:match("stop[^%d]*at%s+([%d%.]+)")
        if stopAtValue then
            setSplitCommandTarget(stopAtValue)
        else
            clearSplitCommandTarget()
        end
    end
            local boundLabel = nil
    local textConn = nil
    local uiConnections = {}
    local active = true
        local function debugMissingLabel()
        if os.clock() < nextSimonDebug then
            return
        end
        nextSimonDebug = os.clock() + 10
        local simon = playerGui:FindFirstChild("SimonUI")
        if not simon then
            return
        end
        local labelCount = 0
        for _, desc in ipairs(simon:GetDescendants()) do
            if desc:IsA("TextLabel") then
                labelCount += 1
            end
        end
                        if labelCount == 0 then
            local names = {}
            for _, desc in ipairs(simon:GetDescendants()) do
                names[#names + 1] = desc.ClassName .. ":" .. desc.Name
            end
        end
    end
        local function onTextChanged(text)
        if not active then
            return
        end
                                if text ~= lastRoundText then
            lastRoundText = text
            if text and text:match("%S") then
                                                local lowered = text:lower():gsub("%s+", " ")
                if lowered:find(AUTO_OFF_COMMAND, 1, true) then
                    if hotkeyEnabled then
                        hotkeyEnabled = false
                        updateHotkey(false)
                        stopLock()
                    end
                    if autoClickEnabled then
                        autoClickEnabled = false
                        updateClick(false)
                    end
                                                            if uiState.deathOrderAllWasOn == false and highlightAllEnabled then
                        highlightAllEnabled = false
                        updateAll(false)
                        if roleEnabled then
                            clearHealthGuis()
                            refreshRoleHighlights()
                        else
                            clearHealthGuis()
                            clearRoleHighlights()
                            clearNameGuis()
                            if uiState.refreshHighlightDependents then
                                uiState.refreshHighlightDependents()
                            end
                        end
                    end
                    uiState.deathOrderAllWasOn = nil
                    notify("Aim lock + Auto Shoot off")
                end
            end
        end
                if simonEnabled and text ~= uiState.lastSimonText then
            uiState.lastSimonText = text
            if text then
                                                if text:match("%S") then
                    handleSimonText(text)
                end
            else
                                                clearSimonBlocks()
                clearSeatBarrier()
                uiState.deathOrderAllWasOn = nil
            end
        end
                        if autoSplitSecondEnabled and text ~= lastSplitText then
            lastSplitText = text
            if text and text:match("%S") then
                handleSplitText(text)
            end
        end
    end
            local function bindLabel()
        if not active then
            return
        end
        local label = getSimonLabel()
        if label == boundLabel then
            return
        end
        if textConn then
            textConn:Disconnect()
            textConn = nil
        end
        boundLabel = label
        if label then
            textConn = label:GetPropertyChangedSignal("Text"):Connect(function()
                onTextChanged(label.Text)
            end)
                        onTextChanged(label.Text)
        else
            if simonEnabled then
                debugMissingLabel()
            end
            onTextChanged(nil)
        end
    end
            local function onGuiChange(inst)
        if inst.Name == "SimonUI" or inst:FindFirstAncestor("SimonUI") then
            task.defer(bindLabel)
        end
    end
    table.insert(uiConnections, playerGui.DescendantAdded:Connect(onGuiChange))
    table.insert(uiConnections, playerGui.DescendantRemoving:Connect(onGuiChange))
                local function getAnnounceFrame()
        local simon = playerGui:FindFirstChild("SimonUI")
        local main = simon and simon:FindFirstChild("Main")
        local frame = main and main:FindFirstChild("AnnounceFrame")
            or (simon and simon:FindFirstChild("AnnounceFrame", true))
            or playerGui:FindFirstChild("AnnounceFrame", true)
        if frame and frame:IsA("GuiObject") then
            return frame
        end
        return nil
    end
    local hiddenSince = nil
    local function isAnnounceHidden()
        local node = boundLabel
        if node and node.Parent then
            while node and node ~= playerGui do
                if node:IsA("GuiObject") and node.Visible == false then
                    return true
                end
                if node:IsA("ScreenGui") and node.Enabled == false then
                    return true
                end
                node = node.Parent
            end
        end
        local frame = getAnnounceFrame()
        return frame ~= nil and frame.Visible == false
    end
    table.insert(uiConnections, RunService.Heartbeat:Connect(function()
        local blocksOn = uiState.simonBlocksActive
        local barrierOn = uiState.seatBarrierIsActive and uiState.seatBarrierIsActive()
        if not active or not (blocksOn or barrierOn) then
            hiddenSince = nil
            return
        end
        if not isAnnounceHidden() then
            hiddenSince = nil
            return
        end
        local now = os.clock()
        hiddenSince = hiddenSince or now
        if blocksOn
            and now - math.max(hiddenSince, uiState.simonBlockSetAt) >= uiState.simonHiddenGrace
        then
            clearSimonBlocks()
            notify("Unlocked Input (announcement hidden)")
        end
        if barrierOn
            and now - math.max(hiddenSince, uiState.seatBarrierSetAt or 0) >= uiState.simonHiddenGrace
        then
            clearSeatBarrier()
            notify("Seat Barrier removed (announcement hidden)")
        end
    end))
        bindLabel()
        function uiState.simonRefresh()
        if not active then
            return
        end
        local label = getSimonLabel()
        onTextChanged(label and label.Text)
    end
    function uiState.simonUnload()
        active = false
        if textConn then
            textConn:Disconnect()
            textConn = nil
        end
        for _, connection in ipairs(uiConnections) do
            connection:Disconnect()
        end
        table.clear(uiConnections)
        boundLabel = nil
    end
end)
;(function()
local Lighting = game:GetService("Lighting")
local antiLagOn = false
local fullBrightOn = false
local generation = 0
local function getProp(inst, prop)
    local ok, value = pcall(function()
        return inst[prop]
    end)
    if ok then
        return true, value
    end
    if type(gethiddenproperty) == "function" then
        local ok2, value2 = pcall(gethiddenproperty, inst, prop)
        if ok2 then
            return true, value2
        end
    end
    return false, nil
end
local function writeProp(inst, prop, value)
    if pcall(function()
        inst[prop] = value
    end) then
        return true
    end
    if type(sethiddenproperty) == "function" then
        return (pcall(sethiddenproperty, inst, prop, value))
    end
    return false
end
local alSaved = setmetatable({}, { __mode = "k" }) local fbSaved = setmetatable({}, { __mode = "k" })
local function setSaved(store, inst, prop, value)
    local rec = store[inst]
    if not rec then
        rec = {}
        store[inst] = rec
    end
    if rec[prop] == nil then
        local ok, current = getProp(inst, prop)
        if not ok then
            return
        end
        rec[prop] = current
    end
    writeProp(inst, prop, value)
end
local function restoreStore(store)
    for inst, rec in pairs(store) do
        for prop, value in pairs(rec) do
            writeProp(inst, prop, value)
        end
    end
    table.clear(store)
end
local removed = {}
local function removeFromTree(inst)
    if removed[inst] then
        return
    end
    local parent = inst.Parent
    if not parent then
        return
    end
    removed[inst] = parent
    inst.Parent = nil
end
local function restoreRemoved()
    for inst, parent in pairs(removed) do
        if parent:IsDescendantOf(game) then
            pcall(function()
                inst.Parent = parent
            end)
        end
    end
    table.clear(removed)
end
local function isCharacterPart(inst)
    local model = inst:FindFirstAncestorOfClass("Model")
    return model ~= nil and Players:GetPlayerFromCharacter(model) ~= nil
end
local function isLightingEffect(inst)
    if inst:GetAttribute("UIBlur") then
        return false
    end
    return inst:IsA("PostEffect")
        or inst:IsA("Atmosphere")
        or inst:IsA("Sky")
end
local function applyToInstance(inst)
    if inst:IsA("BasePart") then
        if inst:IsA("Terrain") or isCharacterPart(inst) then
            return
        end
        setSaved(alSaved, inst, "Material", Enum.Material.Plastic)
        setSaved(alSaved, inst, "Reflectance", 0)
        setSaved(alSaved, inst, "CastShadow", false)
        if inst:IsA("MeshPart") then
            setSaved(alSaved, inst, "TextureID", "")
            setSaved(alSaved, inst, "RenderFidelity", Enum.RenderFidelity.Performance)
        end
    elseif inst:IsA("Decal") then         if not isCharacterPart(inst) then
            setSaved(alSaved, inst, "Transparency", 1)
        end
    elseif inst:IsA("SurfaceAppearance") then
        if not isCharacterPart(inst) then
            removeFromTree(inst)
        end
    elseif inst:IsA("SpecialMesh") then
        if not isCharacterPart(inst) then
            setSaved(alSaved, inst, "TextureId", "")
        end
    elseif inst:IsA("ParticleEmitter")
        or inst:IsA("Trail")
        or inst:IsA("Fire")
        or inst:IsA("Smoke")
        or inst:IsA("Sparkles")
        or inst:IsA("Light")         or inst:IsA("Clouds")
        or inst:IsA("PostEffect")     then
        setSaved(alSaved, inst, "Enabled", false)
    elseif inst:IsA("Explosion") then
        setSaved(alSaved, inst, "Visible", false)
    end
end
local function scanWorkspace(myGeneration)
    local list = workspace:GetDescendants()
    for index = 1, #list do
        if generation ~= myGeneration then
            return
        end
        local inst = list[index]
        if inst.Parent then
            applyToInstance(inst)
        end
        if index % 1500 == 0 then
            task.wait()
        end
    end
end
local workspaceConn = nil
local savedQuality = nil
local function applyTerrainAndQuality()
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        setSaved(alSaved, terrain, "WaterWaveSize", 0)
        setSaved(alSaved, terrain, "WaterWaveSpeed", 0)
        setSaved(alSaved, terrain, "WaterReflectance", 0)
        setSaved(alSaved, terrain, "Decoration", false)     end
    pcall(function()
        local rendering = settings().Rendering
        if savedQuality == nil then
            savedQuality = rendering.QualityLevel
        end
        rendering.QualityLevel = Enum.QualityLevel.Level01
    end)
end
local function restoreQuality()
    if savedQuality == nil then
        return
    end
    local quality = savedQuality
    savedQuality = nil
    pcall(function()
        settings().Rendering.QualityLevel = quality
    end)
end
local LIGHT_PROPS = {
    "GlobalShadows", "FogEnd", "ShadowSoftness",
    "Brightness", "Ambient", "OutdoorAmbient", "ClockTime",
    "ExposureCompensation", "ColorShift_Top", "ColorShift_Bottom",
}
local FULL_BRIGHT_AMBIENT = Color3.fromRGB(178, 178, 178)
local lightBase = nil local lightWritten = {} local lightConns = {}
local lightChildConn = nil
local function same(a, b)
    if typeof(a) == "number" and typeof(b) == "number" then
        return math.abs(a - b) <= math.max(1e-4, math.abs(b) * 1e-6)
    end
    if typeof(a) == "Color3" and typeof(b) == "Color3" then
        return math.abs(a.R - b.R) < 1e-4
            and math.abs(a.G - b.G) < 1e-4
            and math.abs(a.B - b.B) < 1e-4
    end
    return a == b
end
local function desiredLighting()
    local d = {}
    for _, prop in ipairs(LIGHT_PROPS) do
        d[prop] = lightBase[prop]
    end
    if antiLagOn then
        d.GlobalShadows = false
        d.FogEnd = 9e9
        d.ShadowSoftness = 0
    end
    if fullBrightOn then
        d.GlobalShadows = false
        d.FogEnd = 9e9
        d.Brightness = 2
        d.ClockTime = 14
        d.Ambient = FULL_BRIGHT_AMBIENT
        d.OutdoorAmbient = FULL_BRIGHT_AMBIENT
        d.ExposureCompensation = 0
        d.ColorShift_Top = Color3.new(0, 0, 0)
        d.ColorShift_Bottom = Color3.new(0, 0, 0)
    end
    return d
end
local function applyLighting()
    if not lightBase then
        return
    end
    local d = desiredLighting()
    for _, prop in ipairs(LIGHT_PROPS) do
        local want = d[prop]
        if want ~= nil then
            local ok, current = pcall(function()
                return Lighting[prop]
            end)
            if ok and not same(current, want) then
                pcall(function()
                    Lighting[prop] = want
                end)
                                local _, written = pcall(function()
                    return Lighting[prop]
                end)
                lightWritten[prop] = written
            else
                lightWritten[prop] = current
            end
        end
    end
end
local function onLightingChanged(prop)
    if not lightBase then
        return
    end
    local ok, current = pcall(function()
        return Lighting[prop]
    end)
    if not ok or same(current, lightWritten[prop]) then
        return
    end
    lightBase[prop] = current
    applyLighting()
end
local function tweakEffectForFullBright(inst)
    if inst:GetAttribute("UIBlur") then
        return
    end
    if inst:IsA("PostEffect") then
        setSaved(fbSaved, inst, "Enabled", false)
    elseif inst:IsA("Atmosphere") then
        setSaved(fbSaved, inst, "Density", 0)
        setSaved(fbSaved, inst, "Haze", 0)
        setSaved(fbSaved, inst, "Glare", 0)
    end
end
local function tweakAllEffectsForFullBright()
    for _, container in ipairs({ Lighting, workspace.CurrentCamera }) do
        if container then
            for _, child in ipairs(container:GetChildren()) do
                tweakEffectForFullBright(child)
            end
        end
    end
end
local function onLightingChild(child)
    if not isLightingEffect(child) then
        return
    end
    if antiLagOn then
        task.defer(removeFromTree, child)
    end
    if fullBrightOn then
        tweakEffectForFullBright(child)
    end
end
local function syncLighting()
    local needed = antiLagOn or fullBrightOn
    if needed and not lightBase then
        lightBase = {}
        table.clear(lightWritten)
        for _, prop in ipairs(LIGHT_PROPS) do
            local ok, value = pcall(function()
                return Lighting[prop]
            end)
            if ok then
                lightBase[prop] = value
            end
            table.insert(lightConns, Lighting:GetPropertyChangedSignal(prop):Connect(function()
                onLightingChanged(prop)
            end))
        end
        lightChildConn = Lighting.ChildAdded:Connect(onLightingChild)
    end
    if needed then
        applyLighting()
    elseif lightBase then
                local base = lightBase
        lightBase = nil
        for _, connection in ipairs(lightConns) do
            connection:Disconnect()
        end
        table.clear(lightConns)
        if lightChildConn then
            lightChildConn:Disconnect()
            lightChildConn = nil
        end
        for _, prop in ipairs(LIGHT_PROPS) do
            if base[prop] ~= nil then
                pcall(function()
                    Lighting[prop] = base[prop]
                end)
            end
        end
        table.clear(lightWritten)
    end
end
function uiState.antiLagGet()
    return antiLagOn
end
function uiState.antiLagSet(state)
    state = state and true or false
    if state == antiLagOn then
        return antiLagOn
    end
    antiLagOn = state
    generation += 1
    if state then
        applyTerrainAndQuality()
                for _, child in ipairs(Lighting:GetChildren()) do
            if isLightingEffect(child) then
                removeFromTree(child)
            end
        end
                workspaceConn = workspace.DescendantAdded:Connect(function(inst)
            if antiLagOn then
                applyToInstance(inst)
            end
        end)
        local myGeneration = generation
        task.spawn(scanWorkspace, myGeneration)
    else
        if workspaceConn then
            workspaceConn:Disconnect()
            workspaceConn = nil
        end
        restoreStore(alSaved)
        restoreRemoved()
        restoreQuality()
    end
    syncLighting()
    return antiLagOn
end
function uiState.antiLagToggle()
    return uiState.antiLagSet(not antiLagOn)
end
function uiState.fullBrightGet()
    return fullBrightOn
end
function uiState.fullBrightSet(state)
    state = state and true or false
    if state == fullBrightOn then
        return fullBrightOn
    end
    fullBrightOn = state
    if state then
        tweakAllEffectsForFullBright()
    else
        restoreStore(fbSaved)
    end
    syncLighting()
    return fullBrightOn
end
function uiState.fullBrightToggle()
    return uiState.fullBrightSet(not fullBrightOn)
end
function uiState.lightingUnload()
    uiState.antiLagSet(false)
    uiState.fullBrightSet(false)
end
uiState.fullBrightButton.Activated:Connect(function()
    local on = uiState.fullBrightToggle()
    if uiState.fullBrightUpdate then
        uiState.fullBrightUpdate(on)
    end
    notifyToggle("Full Bright on", "Full Bright off", on)
end)
end)()
do
    local button = Instance.new("TextButton")
    button.Name = "Manual1v1Button"
    button.LayoutOrder = 8
    button.Size = UDim2.new(1, 0, 0, 30)
    button.BackgroundColor3 = COLORS.row
    button.BorderSizePixel = 0
    button.TextColor3 = COLORS.text
    button.TextSize = 14
    button.FontFace = FontKit.SemiBold
    button.AutoButtonColor = false
    button.Text = "1v1 mode"
    button.ZIndex = 3
    button.Parent = uiState.combatGroups.pvp
    addCorner(button, 6)
    addDepth(button)
    addStroke(button, 0.3)
    addHover(button)
    addPressEffect(button)
    onRepaint(function()
        button.BackgroundColor3 = COLORS.row
        button.TextColor3 = COLORS.text
    end)
    -- silent = true: bez notyfikacji "No 1v1 opponent found" (uzywane przez auto-trigger)
    local function run1v1(silent)
        local alive = {}
        for _, p in ipairs(Players:GetPlayers()) do
            local humanoid = p.Character
                and p.Character:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health > 0
                and not hasIgnoredHealth(humanoid)
            then
                table.insert(alive, p)
            end
        end
        local opponent
        if #alive == 2 then
            if alive[1] == player then
                opponent = alive[2]
            elseif alive[2] == player then
                opponent = alive[1]
            end
        end
        if not opponent then
            if not silent then
                notify("No 1v1 opponent found")
            end
            return false
        end
        notify("1v1 mode")
        if not hotkeyEnabled then
            hotkeyEnabled = true
            updateHotkey(true)
        end
        if not autoClickEnabled then
            autoClickEnabled = true
            updateClick(true)
        end
        selectPlayer(opponent)
        return true
    end
    uiState.run1v1 = run1v1
    button.Activated:Connect(function()
        run1v1(false)
    end)
end
;(function()
    -- CHANGE SPECTATE POV
    -- Zamiast usuwac SpectatePovSender, hookuje FireServer na SpectatePovFeed
    -- i podmienia rotacje kamery (oraz opcjonalnie punkt celowania) na zlerpowana.
    uiState.povRotSpeed = 12.8  -- im nizej, tym wolniejszy lerp (nie zapisuje sie)
    uiState.povAimSpeed = 0     -- 0 = aim bez wygladzania (Off)
    uiState.povTurnSpeed = 260  -- stopnie/s, limit predkosci kamery; 0 = bez limitu
    uiState.changeSpectatePov = false

    local RESET_GAP = 0.5 -- przerwa miedzy wysylkami > tyle s = start od aktualnej kamery
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    local povButton, updatePov = createToggle(
        "Change spectate-pov", 9, false,
        uiState.combatGroups.pvp,
        "Smooths the camera rotation that SpectatePovSender sends to spectators. Use the gear for lerp settings (not saved)."
    )

    local feedRemote
    local hookInstalled = false
    local renderConn
    local smoothCF, smoothAim
    local lastSend = 0

    local function resolveFeed()
        if feedRemote and feedRemote.Parent then
            return feedRemote
        end
        local ok, remote = pcall(function()
            return ReplicatedStorage:WaitForChild("Remotes", 5)
                :WaitForChild("Game", 5)
                :WaitForChild("SpectatePovFeed", 5)
        end)
        if ok and remote then
            feedRemote = remote
        end
        return feedRemote
    end

    local function installHook()
        if hookInstalled then
            return true
        end
        if type(hookmetamethod) ~= "function"
            or type(getnamecallmethod) ~= "function"
            or type(newcclosure) ~= "function" then
            return false
        end
        local feed = resolveFeed()
        if not feed then
            return false
        end
        local old
        old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            if self == feed and uiState.changeSpectatePov
                and getnamecallmethod() == "FireServer"
                and not (type(checkcaller) == "function" and checkcaller()) then
                local args = table.pack(...)
                local cf = args[1]
                if typeof(cf) == "CFrame" then
                    local now = os.clock()
                    local step = now - lastSend
                    if step > RESET_GAP then
                        smoothCF = cf
                        smoothAim = nil
                        step = 0.05
                    end
                    lastSend = now
                    if smoothCF then
                        -- rotacja z lerpa, pozycja prawdziwa
                        args[1] = CFrame.new(cf.Position) * (smoothCF - smoothCF.Position)
                    end
                    local aimSpeed = uiState.povAimSpeed or 0
                    if aimSpeed > 0 and typeof(args[2]) == "Vector3" then
                        if not smoothAim then
                            smoothAim = args[2]
                        else
                            local a = 1 - math.exp(-aimSpeed * step)
                            smoothAim = smoothAim:Lerp(args[2], a)
                        end
                        args[2] = smoothAim
                    end
                    return old(self, table.unpack(args, 1, args.n))
                end
            end
            return old(self, ...)
        end))
        hookInstalled = true
        return true
    end

    local function startRender()
        if renderConn then
            return
        end
        renderConn = RunService.RenderStepped:Connect(function(dt)
            local cam = workspace.CurrentCamera
            if not cam then
                return
            end
            local target = cam.CFrame
            if not smoothCF then
                smoothCF = target
                return
            end
            local alpha = 1 - math.exp(-(uiState.povRotSpeed or 0.6) * dt)
            -- limit predkosci katowej: czas dogonienia rosnie wraz z katem obrotu
            local turn = uiState.povTurnSpeed or 0
            if turn > 0 then
                local _, angle = smoothCF:ToObjectSpace(target):ToAxisAngle()
                angle = math.abs(angle)
                if angle > 1e-4 then
                    local capAlpha = math.rad(turn) * dt / angle
                    if capAlpha < alpha then
                        alpha = capAlpha
                    end
                end
            end
            smoothCF = smoothCF:Lerp(target, alpha)
        end)
    end

    local function stopRender()
        if renderConn then
            renderConn:Disconnect()
            renderConn = nil
        end
        smoothCF = nil
        smoothAim = nil
    end

    local function refreshSliders() end

    local function setChangePov(state)
        state = state and true or false
        if state and not installHook() then
            uiState.changeSpectatePov = false
            updatePov(false)
            refreshSliders()
            if uiState.notify then
                uiState.notify("Change spectate-pov: hook unavailable", Color3.fromRGB(255, 120, 120))
            end
            return false
        end
        uiState.changeSpectatePov = state
        updatePov(state)
        if state then
            smoothCF, smoothAim = nil, nil
            startRender()
        else
            stopRender()
        end
        refreshSliders()
        return state
    end
    -- nazwy zostawione dla presetow i unloadu
    uiState.blockSpectatePovSet = setChangePov

    local function speedText(v)
        return string.format("%.1f", v)
    end

    -- ===== ZEBATKA + WYSKAKUJACE OKNO USTAWIEN =====
    local win
    do
        local gearAsset = uiState.gearAsset
        local WIN_W, GAP = 320, 8
        local OPEN_INFO = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        local CLOSE_INFO = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        local GEAR_TWEEN = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

        win = Instance.new("CanvasGroup")
        win.Name = "ChangePovSettingsWindow"
        win.Size = UDim2.new(0, WIN_W, 0, 0)
        win.AutomaticSize = Enum.AutomaticSize.Y
        win.BackgroundColor3 = COLORS.panel
        win.BorderSizePixel = 0
        win.GroupTransparency = 1
        win.Visible = false
        win.ZIndex = 2
        win.Parent = gui
        addCorner(win, 10)
        addStroke(win, 0.3)
        local winPad = Instance.new("UIPadding")
        winPad.PaddingTop = UDim.new(0, 6)
        winPad.PaddingBottom = UDim.new(0, 6)
        winPad.PaddingLeft = UDim.new(0, 6)
        winPad.PaddingRight = UDim.new(0, 6)
        winPad.Parent = win
        local winLayout = Instance.new("UIListLayout")
        winLayout.SortOrder = Enum.SortOrder.LayoutOrder
        winLayout.Padding = UDim.new(0, 3)
        winLayout.Parent = win
        local winScale = Instance.new("UIScale")
        winScale.Scale = 0.94
        winScale.Parent = win
        local title = Instance.new("TextLabel")
        title.Name = "Title"
        title.LayoutOrder = 0
        title.Size = UDim2.new(1, 0, 0, 20)
        title.BackgroundTransparency = 1
        title.FontFace = FontKit.Bold
        title.TextSize = 14
        title.TextColor3 = COLORS.muted
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Text = "Change spectate-pov settings"
        title.ZIndex = 4
        title.Parent = win
        local titlePad = Instance.new("UIPadding")
        titlePad.PaddingLeft = UDim.new(0, 4)
        titlePad.Parent = title
        onRepaint(function()
            win.BackgroundColor3 = COLORS.panel
            title.TextColor3 = COLORS.muted
        end)

        -- zebatka w rzedzie togglea (po lewej od przelacznika)
        local povLabel = povButton:FindFirstChildOfClass("TextLabel")
        if povLabel then
            povLabel.Size = UDim2.new(1, -92, 1, 0)
        end
        local gear = Instance.new("TextButton")
        gear.Name = "ChangePovSettingsButton"
        gear.AnchorPoint = Vector2.new(1, 0.5)
        gear.Position = UDim2.new(1, -50, 0.5, 0)
        gear.Size = UDim2.fromOffset(24, 24)
        gear.BackgroundColor3 = COLORS.panel
        gear.BorderSizePixel = 0
        gear.AutoButtonColor = false
        gear.Text = ""
        gear.ZIndex = 6
        gear.Parent = povButton
        addCorner(gear, 6)
        addPressEffect(gear)
        uiState.attachTooltip(gear, "Change spectate-pov settings: lerp, aim lerp, turn speed.")
        local icon
        local fallback = {}
        if gearAsset then
            icon = Instance.new("ImageLabel")
            icon.BackgroundTransparency = 1
            icon.Image = gearAsset
            icon.ScaleType = Enum.ScaleType.Fit
        else
            icon = Instance.new("Frame")
            icon.BackgroundTransparency = 1
            local ring = Instance.new("Frame")
            ring.AnchorPoint = Vector2.new(0.5, 0.5)
            ring.Position = UDim2.fromScale(0.5, 0.5)
            ring.Size = UDim2.fromOffset(12, 12)
            ring.BackgroundTransparency = 1
            ring.BorderSizePixel = 0
            ring.ZIndex = 6
            ring.Parent = icon
            addCorner(ring, 6, true)
            local ringStroke = Instance.new("UIStroke")
            ringStroke.Thickness = 3
            ringStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            ringStroke.Parent = ring
            table.insert(fallback, ringStroke)
            for i = 0, 3 do
                local tooth = Instance.new("Frame")
                tooth.AnchorPoint = Vector2.new(0.5, 0.5)
                tooth.Position = UDim2.fromScale(0.5, 0.5)
                tooth.Size = UDim2.fromOffset(18, 3)
                tooth.Rotation = i * 45
                tooth.BorderSizePixel = 0
                tooth.ZIndex = 6
                tooth.Parent = icon
                table.insert(fallback, tooth)
            end
        end
        icon.AnchorPoint = Vector2.new(0.5, 0.5)
        icon.Position = UDim2.fromScale(0.5, 0.5)
        icon.Size = UDim2.fromOffset(18, 18)
        icon.ZIndex = 6
        icon.Active = false
        icon.Parent = gear

        local winOpen = false
        local function paintGear(color)
            if gearAsset then
                TweenService:Create(icon, TWEEN_FAST, { ImageColor3 = color }):Play()
                return
            end
            for _, part in ipairs(fallback) do
                if part:IsA("UIStroke") then
                    part.Color = color
                else
                    part.BackgroundColor3 = color
                end
            end
        end
        gear.MouseEnter:Connect(function()
            paintGear(COLORS.text)
        end)
        gear.MouseLeave:Connect(function()
            paintGear(winOpen and COLORS.text or COLORS.muted)
        end)
        onRepaint(function()
            gear.BackgroundColor3 = COLORS.panel
            local color = winOpen and COLORS.text or COLORS.muted
            if gearAsset then
                icon.ImageColor3 = color
            else
                for _, part in ipairs(fallback) do
                    if part:IsA("UIStroke") then
                        part.Color = color
                    else
                        part.BackgroundColor3 = color
                    end
                end
            end
        end)
        paintGear(COLORS.muted)

        local function place()
            if not win.Visible then
                return
            end
            local fPos, fSize = frame.AbsolutePosition, frame.AbsoluteSize
            local view = gui.AbsoluteSize
            local onRight = fPos.X + fSize.X + GAP + WIN_W <= view.X
            win.AnchorPoint = Vector2.new(onRight and 0 or 1, 0)
            local x = onRight and (fPos.X + fSize.X + GAP) or (fPos.X - GAP)
            local y = math.clamp(fPos.Y, 0, math.max(0, view.Y - win.AbsoluteSize.Y))
            win.Position = UDim2.fromOffset(x, y)
        end
        frame:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
        frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
        win:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)

        local run = 0
        local function setOpen(state)
            if state == winOpen then
                return
            end
            winOpen = state
            run = run + 1
            local this = run
            if state then
                win.Visible = true
                place()
                TweenService:Create(win, OPEN_INFO, { GroupTransparency = 0 }):Play()
                TweenService:Create(winScale, OPEN_INFO, { Scale = 1 }):Play()
            elseif win.Visible then
                local tween = TweenService:Create(win, CLOSE_INFO, { GroupTransparency = 1 })
                TweenService:Create(winScale, CLOSE_INFO, { Scale = 0.94 }):Play()
                tween.Completed:Connect(function()
                    if run == this then
                        win.Visible = false
                    end
                end)
                tween:Play()
            end
            paintGear(state and COLORS.text or COLORS.muted)
            TweenService:Create(icon, GEAR_TWEEN, { Rotation = state and 90 or 0 }):Play()
        end
        gear.Activated:Connect(function()
            uiState.playUiSound("click")
            setOpen(not winOpen)
        end)
        uiState.closeChangePovWindow = function()
            setOpen(false)
        end
        frame:GetPropertyChangedSignal("Visible"):Connect(function()
            if not frame.Visible then
                setOpen(false)
            end
        end)
        uiState.combatGroups.pvp:GetPropertyChangedSignal("Visible"):Connect(function()
            if not uiState.combatGroups.pvp.Visible then
                setOpen(false)
            end
        end)
    end

    if uiState.makeSlider then
        uiState.makeSlider(1, "POV lerp", 0.1, 20, 0.1,
            function() return uiState.povRotSpeed end,
            function(v) uiState.povRotSpeed = v end,
            speedText,
            function() end,
            "Camera rotation lerp speed. Lower = slower, heavier lag behind your real camera (1.0 is about 1 s, 0.5 about 2 s).",
            win)
        uiState.makeSlider(2, "POV aim lerp", 0, 20, 0.1,
            function() return uiState.povAimSpeed end,
            function(v) uiState.povAimSpeed = v end,
            function(v)
                if v <= 0 then
                    return "Off"
                end
                return speedText(v)
            end,
            function() end,
            "Lerp speed of the aim point sent to spectators. Off = aim is sent unsmoothed.",
            win)
        uiState.makeSlider(3, "POV turn speed", 0, 720, 10,
            function() return uiState.povTurnSpeed end,
            function(v) uiState.povTurnSpeed = v end,
            function(v)
                if v <= 0 then
                    return "Off"
                end
                return string.format("%d", math.floor(v + 0.5))
            end,
            function() end,
            "Max camera turn speed sent to spectators, in degrees per second. The bigger the camera rotation, the longer the lerp takes (180 deg at 90 = 2 s). Off = no limit.",
            win)
    end
    refreshSliders()

    -- potwierdzenie przy wylaczaniu
    local confirmModal
    do
        local modal = Instance.new("Frame")
        modal.Name = "ChangePovConfirm"
        modal.Size = UDim2.fromScale(1, 1)
        modal.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        modal.BackgroundTransparency = 0.55
        modal.BorderSizePixel = 0
        modal.Visible = false
        modal.Active = true
        modal.ZIndex = 60
        modal.Parent = gui
        local dialog = Instance.new("Frame")
        dialog.Name = "Dialog"
        dialog.AnchorPoint = Vector2.new(0.5, 0.5)
        dialog.Position = UDim2.fromScale(0.5, 0.5)
        dialog.Size = UDim2.fromOffset(280, 160)
        dialog.BackgroundColor3 = COLORS.panel
        dialog.BorderSizePixel = 0
        dialog.ZIndex = 61
        dialog.Parent = modal
        addCorner(dialog, 10)
        local stroke = Instance.new("UIStroke")
        stroke.Color = COLORS.border
        stroke.Thickness = 1
        stroke.Parent = dialog
        local title = Instance.new("TextLabel")
        title.Position = UDim2.fromOffset(14, 12)
        title.Size = UDim2.new(1, -28, 0, 22)
        title.BackgroundTransparency = 1
        title.FontFace = FontKit.SemiBold
        title.TextSize = 17
        title.TextColor3 = COLORS.text
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Text = "Are you sure?"
        title.ZIndex = 62
        title.Parent = dialog
        local subtitle = Instance.new("TextLabel")
        subtitle.Position = UDim2.fromOffset(14, 112)
        subtitle.Size = UDim2.new(1, -28, 0, 34)
        subtitle.BackgroundTransparency = 1
        subtitle.FontFace = FontKit.Medium
        subtitle.TextSize = 13
        subtitle.TextColor3 = COLORS.muted
        subtitle.TextXAlignment = Enum.TextXAlignment.Left
        subtitle.TextYAlignment = Enum.TextYAlignment.Top
        subtitle.TextWrapped = true
        subtitle.Text = "Turn this off only if you know what it does."
        subtitle.ZIndex = 62
        subtitle.Parent = dialog
        local cancelButton = Instance.new("TextButton")
        cancelButton.Name = "CancelDisable"
        cancelButton.Position = UDim2.fromOffset(14, 64)
        cancelButton.Size = UDim2.fromOffset(120, 30)
        cancelButton.BackgroundColor3 = COLORS.row
        cancelButton.BorderSizePixel = 0
        cancelButton.AutoButtonColor = false
        cancelButton.FontFace = FontKit.SemiBold
        cancelButton.TextSize = 15
        cancelButton.TextColor3 = COLORS.text
        cancelButton.Text = "Cancel"
        cancelButton.ZIndex = 62
        cancelButton.Parent = dialog
        addCorner(cancelButton, 6)
        addHover(cancelButton)
        addPressEffect(cancelButton)
        local disableButton = Instance.new("TextButton")
        disableButton.Name = "ConfirmDisable"
        disableButton.Position = UDim2.fromOffset(146, 64)
        disableButton.Size = UDim2.fromOffset(120, 30)
        disableButton.BackgroundColor3 = Color3.fromRGB(70, 32, 40)
        disableButton.BorderSizePixel = 0
        disableButton.AutoButtonColor = false
        disableButton.FontFace = FontKit.SemiBold
        disableButton.TextSize = 15
        disableButton.TextColor3 = Color3.fromRGB(255, 140, 150)
        disableButton.Text = "Disable"
        disableButton.ZIndex = 62
        disableButton.Parent = dialog
        addCorner(disableButton, 6)
        addHover(disableButton)
        addPressEffect(disableButton)
        onRepaint(function()
            dialog.BackgroundColor3 = COLORS.panel
            stroke.Color = COLORS.border
            title.TextColor3 = COLORS.text
            subtitle.TextColor3 = COLORS.muted
            cancelButton.BackgroundColor3 = COLORS.row
            cancelButton.TextColor3 = COLORS.text
            disableButton.BackgroundColor3 = Color3.fromRGB(70, 32, 40)
            disableButton.TextColor3 = Color3.fromRGB(255, 140, 150)
        end)
        cancelButton.Activated:Connect(function()
            modal.Visible = false
        end)
        disableButton.Activated:Connect(function()
            modal.Visible = false
            local on = setChangePov(false)
            notifyToggle("Change spectate-pov on", "Change spectate-pov off", on)
        end)
        confirmModal = modal
    end

    povButton.Activated:Connect(function()
        if uiState.changeSpectatePov then
            confirmModal.Visible = true
            return
        end
        local on = setChangePov(true)
        notifyToggle("Change spectate-pov on", "Change spectate-pov off", on)
    end)

    function uiState.blockSpectatePovUnload()
        confirmModal.Visible = false
        setChangePov(false)
        if uiState.closeChangePovWindow then
            uiState.closeChangePovWindow()
        end
    end

    -- domyslnie wlaczone (nie zapisuje sie); w tle, bo szukanie remote'a moze chwile potrwac
    task.spawn(function()
        setChangePov(true)
    end)
end)()
uiState.hlBlacklistButton.Activated:Connect(function()
    uiState.highlightBlacklist = not uiState.highlightBlacklist
    uiState.updateHlBlacklist(uiState.highlightBlacklist)
    saveBlacklist()
    notifyToggle("Blacklist highlight on", "Blacklist highlight off",
        uiState.highlightBlacklist)
            if not uiState.highlightBlacklist
        and not (roleEnabled or highlightAllEnabled)
    then
        clearRoleHighlights()
        clearNameGuis()
    end
    refreshRoleHighlights()
end)
hotkeyButton.Activated:Connect(function()
    hotkeyEnabled = not hotkeyEnabled
    updateHotkey(hotkeyEnabled)
    notifyToggle("Aim lock enabled", "Aim lock disabled", hotkeyEnabled)
    if not hotkeyEnabled then
        stopLock()
    end
end)
clickButton.Activated:Connect(function()
    autoClickEnabled = not autoClickEnabled
    updateClick(autoClickEnabled)
    notifyToggle("Auto Shoot enabled", "Auto Shoot disabled", autoClickEnabled)
end)
if uiState.aimBehindWallButton then
    uiState.aimBehindWallButton.Activated:Connect(function()
        uiState.aimBehindWall = not uiState.aimBehindWall
        if uiState.aimBehindWallUpdate then
            uiState.aimBehindWallUpdate(uiState.aimBehindWall)
        end
        notifyToggle(
            "Wall-Check on",
            "Wall-Check off",
            uiState.aimBehindWall
        )
    end)
end
if uiState.threeDClickButton then
    uiState.threeDClickButton.Activated:Connect(function()
        uiState.threeDClickEnabled = not uiState.threeDClickEnabled
        uiState.threeDClickUpdate(uiState.threeDClickEnabled)
        uiState.silentPullTarget = nil
        uiState.silentPullRot = nil
        notifyToggle("Silent enabled (light camera pull)", "Silent disabled", uiState.threeDClickEnabled)
    end)
end
inventoryButton.Activated:Connect(function()
    inventoryEnabled = not inventoryEnabled
    updateInventory(inventoryEnabled)
    notifyToggle("Inventories shown", "Inventories hidden", inventoryEnabled)
    if not inventoryEnabled then
        clearAllInventories()
    end
end)
scrapButton.Activated:Connect(function()
    scrapEnabled = not scrapEnabled
    updateScrap(scrapEnabled)
    notifyToggle("Scrap ESP on", "Scrap ESP off", scrapEnabled)
    if not scrapEnabled then
        clearScrapHighlights()
    end
end)
do
    local function setRank(state)
        showRank = state and true or false
        if uiState.rankUpdate then
            uiState.rankUpdate(showRank)
        end
        if uiState.refreshNameLabelsForAll then
            uiState.refreshNameLabelsForAll()
        end
        return showRank
    end
    local function setWins(state)
        showWins = state and true or false
        if uiState.winsUpdate then
            uiState.winsUpdate(showWins)
        end
        if uiState.refreshNameLabelsForAll then
            uiState.refreshNameLabelsForAll()
        end
        return showWins
    end
    local function setDevice(state)
        uiState.showDevice = state and true or false
        if uiState.deviceUpdate then
            uiState.deviceUpdate(uiState.showDevice)
        end
        if uiState.refreshNameLabelsForAll then
            uiState.refreshNameLabelsForAll()
        end
        return uiState.showDevice
    end
    local function setAge(state)
        uiState.showAge = state and true or false
        if uiState.ageUpdate then
            uiState.ageUpdate(uiState.showAge)
        end
        if uiState.refreshNameLabelsForAll then
            uiState.refreshNameLabelsForAll()
        end
        return uiState.showAge
    end
    local function setCell(state)
        uiState.showCell = state and true or false
        if uiState.cellUpdate then
            uiState.cellUpdate(uiState.showCell)
        end
        if uiState.refreshNameLabelsForAll then
            uiState.refreshNameLabelsForAll()
        end
        return uiState.showCell
    end
    uiState.cellSet = setCell
    uiState.rankSet = setRank
    uiState.winsSet = setWins
    uiState.deviceSet = setDevice
    uiState.ageSet = setAge
    uiState.rankButton.Activated:Connect(function()
        notifyToggle("Rank on", "Rank off", setRank(not showRank))
    end)
    uiState.winsButton.Activated:Connect(function()
        notifyToggle("Wins & Level on", "Wins & Level off", setWins(not showWins))
    end)
    uiState.deviceButton.Activated:Connect(function()
        notifyToggle("Device on", "Device off", setDevice(not uiState.showDevice))
    end)
    uiState.ageButton.Activated:Connect(function()
        notifyToggle("Account Age on", "Account Age off", setAge(not uiState.showAge))
    end)
    uiState.cellButton.Activated:Connect(function()
        notifyToggle("Assigned Cell on", "Assigned Cell off", setCell(not uiState.showCell))
    end)
end
uiState.minesSet = function(state)
    minesEnabled = state and true or false
    updateMines(minesEnabled)
    if uiState.gameMineUpdate then
        uiState.gameMineUpdate(minesEnabled)
    end
    if not minesEnabled then
        clearMineZones()
    end
    if uiState.finishZoneSync then
        uiState.finishZoneSync()
    end
    return minesEnabled
end
minesButton.Activated:Connect(function()
    local enabled = uiState.minesSet(not minesEnabled)
    notifyToggle("Mine field ESP on", "Mine field ESP off", minesEnabled)
end)
simonButton.Activated:Connect(function()
    simonEnabled = not simonEnabled
    updateSimon(simonEnabled)
    notifyToggle("Auto Simon enabled", "Auto Simon disabled", simonEnabled)
    if not simonEnabled then
        clearSimonBlocks()
        clearSeatBarrier()
        uiState.lastSimonText = nil
    elseif uiState.simonRefresh then
                uiState.simonRefresh()
    end
end)
ladderFlickButton.Activated:Connect(function()
    uiState.ladderMaster = not uiState.ladderMaster
    ladderFlickSetEnabled(uiState.ladderMaster)
    updateLadderFlick(uiState.ladderMaster)
    notifyToggle("Auto Ladder Flick on", "Auto Ladder Flick off", uiState.ladderMaster)
end)
uiState.spawnModelButton.Activated:Connect(function()
    local on = uiState.spawnModelToggle()
    notifyToggle("Spawn Model on", "Spawn Model off", on)
end)
antiLagButton.Activated:Connect(function()
    local on = uiState.antiLagToggle()
    updateAntiLag(on)
    notifyToggle("Anti Lag enabled", "Anti Lag disabled", on)
end)
;(function()
    local StarterGui = game:GetService("StarterGui")
    uiState.lbShow = {
        crew = true, wins = true, level = true, rank = true, rp = true,
        cash = true, lives = true, cell = true, age = true, device = true, chat = true,
        inventory = true, friends = true, blacklist = true,
    }
    uiState.lbPriority = uiState.lbPriority or "wins"
    if uiState.lbShowSaved then
        for key, value in pairs(uiState.lbShowSaved) do
            if uiState.lbShow[key] ~= nil then
                uiState.lbShow[key] = value
            end
        end
    end
    local MAX_COL_W = 240
    local FRIEND_COLOR = Color3.fromRGB(110, 230, 130)
    local BLACKLIST_COLOR = Color3.fromRGB(255, 150, 50)
    local COLUMNS = {
        { key = "people", name = "People", align = Enum.TextXAlignment.Left },
        { key = "crew", name = "Crew", align = Enum.TextXAlignment.Center },
        { key = "wins", name = "Wins", align = Enum.TextXAlignment.Center },
        { key = "level", name = "Level", align = Enum.TextXAlignment.Center },
        { key = "rank", name = "Rank", align = Enum.TextXAlignment.Center },
        { key = "rp", name = "RP", align = Enum.TextXAlignment.Center },
        { key = "cash", name = "Cash", align = Enum.TextXAlignment.Center },
        { key = "lives", name = "Lives", align = Enum.TextXAlignment.Center },
        { key = "cell", name = "Cell", align = Enum.TextXAlignment.Center },
        { key = "age", name = "Age (d)", align = Enum.TextXAlignment.Center },
        { key = "device", name = "Device", align = Enum.TextXAlignment.Center },
        { key = "chat", name = "Chat", align = Enum.TextXAlignment.Center },
        { key = "inventory", name = "Inventory", align = Enum.TextXAlignment.Left },
    }
    local function columnOn(index)
        local key = COLUMNS[index].key
        return key == "people" or uiState.lbShow[key] == true
    end
    local REFRESH_INTERVAL = 7
    local ROW_H = 24
    local MAX_SCROLL_H = 432
    local PAD = 8
    local COL_PAD = 10
    local ROW_SIZE, HEADER_SIZE = 13, 11
    local enabled = false
    local visible = true
    local refreshing = false
    local dirty = false
    local refresh
    local generation = 0
    local friendCache = {}
    local friendPending = {}
    local lbGui, panel, panelStroke, divider, headerFrame, headerCells, scroll
    uiState.lbBar = { H = 0, lines = {} } -- pasek z przyciskiem X i napisem usuniety
    local rows = {}
    local widths = {}
    local measureCache = {}
    local inputConn = nil
    local coreWasEnabled = false
    local function fmt(value)
        if value == nil then
            return "-"
        end
        if typeof(value) == "Instance" then
            return value.Name
        end
        if type(value) == "number" then
            if value % 1 == 0 then
                return tostring(math.floor(value))
            end
            return string.format("%.1f", value)
        end
        return tostring(value)
    end
    local function isFriend(targetPlayer)
        local userId = targetPlayer.UserId
        local entry = friendCache[userId]
        if (not entry or os.clock() - entry.at > 60) and not friendPending[userId] then
            friendPending[userId] = true
            task.spawn(function()
                local ok, result = pcall(function()
                    return player:IsFriendsWith(userId)
                end)
                friendPending[userId] = nil
                local old = friendCache[userId]
                local value = ok and result == true
                friendCache[userId] = { value = value, at = os.clock() }
                if enabled and (not old or old.value ~= value) then
                    task.defer(refresh)
                end
            end)
        end
        return entry ~= nil and entry.value
    end
    local SKULL = " \u{1F480}"
    local function fmtCash(value)
        if type(value) ~= "number" then
            return fmt(value)
        end
        local text = tostring(math.floor(value))
        local formatted = text:reverse():gsub("(%d%d%d)", "%1,"):reverse()
        return (formatted:gsub("^,", ""))
    end
    local EYE = " \u{1F441}\u{FE0F}"
    -- GameState buckets for the stats strip. Only InRound and Waiting are
    -- confirmed by this script; any other value is counted nowhere unless listed.
    uiState.lbStats = {
        H = 18,
        spectating = { Waiting = true, Spectating = true },
        dead = { Dead = true, Dying = true, Died = true, Eliminated = true, Out = true },
    }
    function uiState.lbReadState(targetPlayer)
        local state = uiState.readPlayerStat(targetPlayer, "GameState")
        if state == nil then
            return nil
        end
        return tostring(state)
    end
    local function stateIcon(state)
        if state == nil then
            return ""
        end
        if state == "Waiting" then
            return EYE
        elseif state ~= "InRound" then
            return SKULL
        end
        return ""
    end
    do
        local CHAT_YES = "\u{2705}"
        local CHAT_NO = "\u{274C}"
        local function readAgeChecked(targetPlayer)
            local okAttr, attr = pcall(function()
                return targetPlayer:GetAttribute("AgeChecked")
            end)
            if okAttr and attr ~= nil then
                return attr
            end
            local okProp, prop = pcall(function()
                return targetPlayer.AgeChecked
            end)
            if okProp and prop ~= nil then
                if typeof(prop) == "EnumItem" then
                    return prop.Name
                elseif typeof(prop) == "Instance" then
                    if prop:IsA("ValueBase") then
                        return prop.Value
                    end
                else
                    return prop
                end
            end
            local object = targetPlayer:FindFirstChild("AgeChecked", true)
            if object and object:IsA("ValueBase") then
                return object.Value
            end
            return nil
        end
        local chatDebugDone = false
        local function chatDebug()
            if chatDebugDone then
                return
            end
            chatDebugDone = true
            local found = {}
            for name, value in pairs(player:GetAttributes()) do
                local lower = string.lower(name)
                if lower:find("age") or lower:find("chat") then
                    found[#found + 1] = "attribute " .. name .. "=" .. tostring(value)
                end
            end
            for _, inst in ipairs(player:GetDescendants()) do
                local lower = string.lower(inst.Name)
                if lower:find("age") or lower:find("chat") then
                    local extra = inst:IsA("ValueBase") and ("=" .. tostring(inst.Value)) or ""
                    found[#found + 1] = inst.ClassName .. " " .. inst:GetFullName() .. extra
                end
            end
        end
        function uiState.lbChatText(targetPlayer)
            local value = readAgeChecked(targetPlayer)
            if value == nil and targetPlayer == player then
                chatDebug()
            end
            if value == true then
                return CHAT_YES
            elseif value == false then
                return CHAT_NO
            elseif value == nil then
                return "-"
            end
            local text = string.lower(tostring(value))
            if text == "checked" then
                return CHAT_YES
            elseif text == "unchecked" then
                return CHAT_NO
            end
            return tostring(value)
        end
    end
    local function inventoryText(targetPlayer)
        local counts, order = getToolCounts(targetPlayer)
        local parts = {}
        for _, name in ipairs(order) do
            parts[#parts + 1] = counts[name] > 1 and (name .. " x" .. counts[name]) or name
        end
        return #parts > 0 and table.concat(parts, ", ") or "-"
    end
    ;(function()
        local cache = {}
        local connections = {}
        local STATIC = {
            { "crew", "CrewTitleText", fmt },
            { "wins", "OwnWins", fmt },
            { "level", "Level", fmt },
            { "rank", "RankName", fmt },
            { "rp", "RankRP", fmt },
            { "cash", "OwnCash", fmtCash },
            { "cell", "AssignedCell", fmt },
            { "age", "AccountAge", fmt },
            { "device", "DeviceClass", fmt },
        }
        local NUM_STATS = {
            rp = "RankRP", wins = "OwnWins", level = "Level", cash = "OwnCash",
        }
        local function fillStatic(entry, targetPlayer)
            local texts = entry.texts
            for _, spec in ipairs(STATIC) do
                local key = spec[1]
                if texts[key] == nil or texts[key] == "-" then
                    texts[key] = spec[3](uiState.readPlayerStat(targetPlayer, spec[2]))
                end
            end
            if texts.chat == nil or texts.chat == "-" then
                texts.chat = uiState.lbChatText(targetPlayer)
            end
            if entry.rankName == nil then
                entry.rankName = uiState.readPlayerStat(targetPlayer, "RankName")
            end
            if entry.teamColor == nil then
                local team = targetPlayer.Team
                entry.teamColor = team and team.TeamColor.Color or nil
            end
            local nums = entry.nums
            for key, stat in pairs(NUM_STATS) do
                if nums[key] == nil then
                    nums[key] = uiState.readPlayerNumber(targetPlayer, stat)
                end
            end
            if nums.cell == nil then
                local raw = uiState.readPlayerStat(targetPlayer, "AssignedCell")
                if raw ~= nil then
                    nums.cell = tonumber(raw) or tonumber(tostring(raw):match("%d+"))
                end
            end
        end
        local function fillDynamic(entry, targetPlayer)
            entry.state = uiState.lbReadState(targetPlayer)
            entry.texts.people = targetPlayer.DisplayName .. stateIcon(entry.state)
            local lives = uiState.readPlayerNumber(targetPlayer, "Lives")
            entry.nums.lives = lives and math.floor(lives) or 0
            entry.texts.lives = tostring(entry.nums.lives)
            if uiState.lbShow.inventory then
                entry.texts.inventory = inventoryText(targetPlayer)
            else
                entry.texts.inventory = "-"
            end
            if uiState.lbPriority == "inventory" then
                local counts, order = getToolCounts(targetPlayer)
                local total = 0
                for _, name in ipairs(order) do
                    total += counts[name]
                end
                entry.invCount = total
            end
        end
        function uiState.lbEntry(targetPlayer)
            local entry = cache[targetPlayer]
            if not entry then
                entry = { player = targetPlayer, texts = {}, nums = {} }
                cache[targetPlayer] = entry
                fillStatic(entry, targetPlayer)
                fillDynamic(entry, targetPlayer)
            end
            return entry
        end
        function uiState.lbRefreshPlayer(targetPlayer)
            local entry = cache[targetPlayer]
            if not entry then
                uiState.lbEntry(targetPlayer)
                return
            end
            fillStatic(entry, targetPlayer)
            fillDynamic(entry, targetPlayer)
        end
        function uiState.lbTick()
            for _, targetPlayer in ipairs(Players:GetPlayers()) do
                uiState.lbRefreshPlayer(targetPlayer)
            end
        end
        function uiState.lbPaintHeader()
            if not headerCells then
                return
            end
            for index, column in ipairs(COLUMNS) do
                local label = headerCells[index]
                if label then
                    label.TextColor3 = column.key == uiState.lbPriority
                        and COLORS.accent or COLORS.muted
                end
            end
        end
        local function sortValue(entry, key)
            local value
            if key == "inventory" then
                value = entry.invCount
            else
                value = entry.nums[key]
            end
            if value == nil then
                return key == "cell" and math.huge or -math.huge
            end
            return value
        end
        function uiState.lbCompare(a, b)
            local key = uiState.lbPriority
            local av, bv = sortValue(a, key), sortValue(b, key)
            if av ~= bv then
                if key == "cell" then
                    return av < bv
                end
                return av > bv
            end
            return string.lower(a.player.DisplayName) < string.lower(b.player.DisplayName)
        end
        function uiState.lbClear()
            table.clear(cache)
        end
        local menuRoot = nil
        local function closeMenu()
            if menuRoot then
                menuRoot:Destroy()
                menuRoot = nil
            end
        end
        uiState.lbCloseMenu = closeMenu
        function uiState.lbConnect()
            uiState.lbDisconnect()
            connections[#connections + 1] = Players.PlayerAdded:Connect(function(newPlayer)
                for _, delay in ipairs({ 0, 1.5, 5 }) do
                    task.delay(delay, function()
                        if enabled and newPlayer.Parent == Players then
                            uiState.lbRefreshPlayer(newPlayer)
                            if refresh then
                                refresh()
                            end
                        end
                    end)
                end
            end)
            connections[#connections + 1] = Players.PlayerRemoving:Connect(function(leaving)
                cache[leaving] = nil
                task.delay(0.25, function()
                    if enabled and refresh then
                        refresh()
                    end
                end)
            end)
        end
        function uiState.lbDisconnect()
            for _, connection in ipairs(connections) do
                connection:Disconnect()
            end
            table.clear(connections)
            closeMenu()
        end
        local MENU_W, ITEM_H, HEAD_H, GAP, MENU_PAD = 176, 26, 20, 2, 6
        local function addMenuItem(menu, order, text, color, callback)
            local button = Instance.new("TextButton")
            button.Name = "Item" .. order
            button.LayoutOrder = order
            button.ZIndex = 52
            button.Size = UDim2.new(1, 0, 0, ITEM_H)
            button.BackgroundColor3 = COLORS.selected
            button.BackgroundTransparency = 1
            button.BorderSizePixel = 0
            button.AutoButtonColor = false
            button.FontFace = FontKit.Medium
            button.TextSize = 13
            button.TextColor3 = color
            button.TextXAlignment = Enum.TextXAlignment.Left
            button.Text = text
            local padding = Instance.new("UIPadding")
            padding.PaddingLeft = UDim.new(0, 8)
            padding.Parent = button
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 6)
            corner.Parent = button
            button.MouseEnter:Connect(function()
                button.BackgroundTransparency = 0.5
            end)
            button.MouseLeave:Connect(function()
                button.BackgroundTransparency = 1
            end)
            button.Activated:Connect(function()
                if uiState.playUiSound then
                    uiState.playUiSound("click")
                end
                closeMenu()
                callback()
            end)
            button.Parent = menu
        end
        function uiState.lbOpenMenu(row, target)
            closeMenu()
            if not (lbGui and panel) then
                return
            end
            local items = {}
            local blacklisted = isBlacklisted(target, true)
            items[#items + 1] = {
                blacklisted and "Remove from blacklist" or "Add to blacklist",
                blacklisted and COLORS.text or BLACKLIST_COLOR,
                function()
                    uiState.toggleBlacklistPlayer(target)
                    if refresh then
                        task.spawn(refresh)
                    end
                end,
            }
            local isTarget = uiState.getTargetPlayer() == target
            items[#items + 1] = {
                isTarget and "Clear Target" or "Set as Target",
                COLORS.text,
                function()
                    if isTarget then
                        uiState.setTargetPlayer(nil)
                        notify("Target cleared")
                    else
                        uiState.setTargetPlayer(target)
                        notify(target.DisplayName .. " set as target")
                    end
                end,
            }
            if not isFriend(target) then
                items[#items + 1] = {
                    "Send friend request",
                    FRIEND_COLOR,
                    function()
                        local ok = pcall(function()
                            StarterGui:SetCore("PromptSendFriendRequest", target)
                        end)
                        if not ok then
                            pcall(function()
                                player:RequestFriendship(target)
                            end)
                        end
                    end,
                }
            end
            local catcher = Instance.new("Frame")
            catcher.Name = "RowMenuCatcher"
            catcher.Position = UDim2.fromOffset(-4000, -4000)
            catcher.Size = UDim2.fromOffset(8000, 8000)
            catcher.BackgroundTransparency = 1
            catcher.BorderSizePixel = 0
            catcher.Active = true
            catcher.ZIndex = 50
            catcher.Parent = panel
            menuRoot = catcher
            catcher.InputBegan:Connect(function(input)
                local kind = input.UserInputType
                if kind == Enum.UserInputType.MouseButton1
                    or kind == Enum.UserInputType.MouseButton2
                    or kind == Enum.UserInputType.Touch
                then
                    closeMenu()
                end
            end)
            local height = MENU_PAD * 2 + HEAD_H + #items * (ITEM_H + GAP)
            local panelPos = panel.AbsolutePosition
            local view = lbGui.AbsoluteSize
            local absX = panelPos.X - MENU_W - 6
            if absX < 4 then
                absX = panelPos.X + 8
            end
            local absY = math.clamp(row.frame.AbsolutePosition.Y, 4, math.max(4, view.Y - height))
            local menu = Instance.new("Frame")
            menu.Name = "RowMenu"
            menu.Position = UDim2.fromOffset(4000 + absX - panelPos.X, 4000 + absY - panelPos.Y)
            menu.Size = UDim2.fromOffset(MENU_W, height)
            menu.BackgroundColor3 = COLORS.panel
            menu.BorderSizePixel = 0
            menu.Active = true
            menu.ZIndex = 51
            menu.Parent = catcher
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 8)
            corner.Parent = menu
            local stroke = Instance.new("UIStroke")
            stroke.Color = COLORS.border
            stroke.Thickness = 1
            stroke.Parent = menu
            local padding = Instance.new("UIPadding")
            padding.PaddingTop = UDim.new(0, MENU_PAD)
            padding.PaddingBottom = UDim.new(0, MENU_PAD)
            padding.PaddingLeft = UDim.new(0, MENU_PAD)
            padding.PaddingRight = UDim.new(0, MENU_PAD)
            padding.Parent = menu
            local layout = Instance.new("UIListLayout")
            layout.SortOrder = Enum.SortOrder.LayoutOrder
            layout.Padding = UDim.new(0, GAP)
            layout.Parent = menu
            local head = Instance.new("TextLabel")
            head.LayoutOrder = 0
            head.ZIndex = 52
            head.Size = UDim2.new(1, 0, 0, HEAD_H)
            head.BackgroundTransparency = 1
            head.FontFace = FontKit.Bold
            head.TextSize = 12
            head.TextColor3 = COLORS.muted
            head.TextXAlignment = Enum.TextXAlignment.Left
            head.TextTruncate = Enum.TextTruncate.AtEnd
            head.Text = target.DisplayName
                .. (target.Name ~= target.DisplayName and (" (@" .. target.Name .. ")") or "")
            local headPad = Instance.new("UIPadding")
            headPad.PaddingLeft = UDim.new(0, 8)
            headPad.Parent = head
            head.Parent = menu
            for index, item in ipairs(items) do
                addMenuItem(menu, index, item[1], item[2], item[3])
            end
        end
        function uiState.lbRowStyle(row, hover)
            local frame = row.frame
            if row.player ~= nil and row.player == player then
                frame.BackgroundColor3 = COLORS.selected
                frame.BackgroundTransparency = 0.45
            elseif hover and row.player then
                frame.BackgroundColor3 = COLORS.rowHover
                frame.BackgroundTransparency = 0.25
            elseif (row.index or 0) % 2 == 0 then
                frame.BackgroundColor3 = COLORS.row
                frame.BackgroundTransparency = 0.72
            else
                frame.BackgroundTransparency = 1
            end
        end
        function uiState.lbInitRow(row)
            local frame = row.frame
            frame.Active = true
            local team = Instance.new("Frame")
            team.Name = "TeamColor"
            team.AnchorPoint = Vector2.new(0, 0.5)
            team.Position = UDim2.new(0, PAD + 1, 0.5, 0)
            team.Size = UDim2.fromOffset(4, ROW_H - 10)
            team.BorderSizePixel = 0
            team.Visible = false
            team.Active = false
            team.ZIndex = 2
            local teamCorner = Instance.new("UICorner")
            teamCorner.CornerRadius = UDim.new(0, 2)
            teamCorner.Parent = team
            team.Parent = frame
            row.team = team
            frame.MouseEnter:Connect(function()
                if row.player and row.player ~= player then
                    uiState.lbRowStyle(row, true)
                end
            end)
            frame.MouseLeave:Connect(function()
                uiState.lbRowStyle(row, false)
            end)
            frame.InputBegan:Connect(function(input)
                local kind = input.UserInputType
                if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
                    local target = row.player
                    if target and target ~= player and target.Parent == Players then
                        uiState.lbOpenMenu(row, target)
                    end
                end
            end)
        end
    end)()
    local function cellColor(key, entry)
        if key == "wins" then
            return Color3.fromRGB(255, 216, 77)
        elseif key == "level" then
            return Color3.fromRGB(127, 216, 255)
        elseif key == "rank" then
            return entry.rankName ~= nil and uiState.rankColor(entry.rankName) or COLORS.muted
        elseif key == "crew" then
            return Color3.fromRGB(196, 176, 255)
        elseif key == "cash" then
            return Color3.fromRGB(120, 230, 150)
        elseif key == "lives" then
            return uiState.livesColor(entry.nums.lives or 0)
        elseif key == "cell" then
            return Color3.fromRGB(127, 224, 208)
        elseif key == "age" then
            return Color3.fromRGB(255, 184, 107)
        elseif key == "device" then
            return Color3.fromRGB(156, 242, 156)
        elseif key == "inventory" then
            return COLORS.muted
        end
        return COLORS.text
    end
    local function textWidth(text, size, face, tag)
        local key = size .. "|" .. (tag or "") .. "|" .. text
        local cached = measureCache[key]
        if cached then
            return cached
        end
        local bounds = FontKit.measure(text, size, face, Vector2.new(1000, 100))
        local width = math.ceil(bounds.X)
        measureCache[key] = width
        return width
    end
    uiState.lbStats.tiers = {
        { "PLAYERS", "ALIVE", "DEAD", "SPECTATING", "  \u{00B7}  " },
        { "PLAYERS", "ALIVE", "DEAD", "SPEC", " \u{00B7} " },
        { "P", "A", "D", "S", " \u{00B7} " },
    }
    function uiState.lbStats.render()
        local st = uiState.lbStats
        local statsLabel = st.label
        if not (statsLabel and panel) then
            return
        end
        local c = st.counts
        if not c then
            statsLabel.Text = ""
            return
        end
        local avail = panel.Size.X.Offset - PAD * 2 - COL_PAD * 2
        local values = { c.players, c.alive, c.dead, c.spectating }
        local tier = st.tiers[#st.tiers]
        for _, candidate in ipairs(st.tiers) do
            local parts = {}
            for i = 1, 4 do
                parts[i] = candidate[i] .. " " .. values[i]
            end
            if textWidth(table.concat(parts, candidate[5]), 11, FontKit.Medium, "stat") <= avail then
                tier = candidate
                break
            end
        end
        local numberColors = {
            COLORS.text,
            Color3.fromRGB(120, 230, 150),
            Color3.fromRGB(235, 110, 110),
            Color3.fromRGB(127, 216, 255),
        }
        local muted = COLORS.muted:ToHex()
        local parts = {}
        for i = 1, 4 do
            local dot = ""
            parts[i] = dot .. '<font color="#' .. muted .. '">' .. tier[i] .. '</font> <b><font color="#'
                .. numberColors[i]:ToHex() .. '">' .. values[i] .. "</font></b>"
        end
        statsLabel.Text = table.concat(parts, '<font color="#' .. muted .. '">' .. tier[5] .. "</font>")
    end
    local function makeCells(parent, header)
        local cells = {}
        for index, column in ipairs(COLUMNS) do
            local label = Instance.new("TextLabel")
            label.BackgroundTransparency = 1
            label.Size = UDim2.fromOffset(60, ROW_H)
            label.FontFace = header and FontKit.Bold or FontKit.Medium
            label.TextSize = header and HEADER_SIZE or ROW_SIZE
            label.TextXAlignment = column.align
            label.TextWrapped = false
            label.TextTruncate = Enum.TextTruncate.AtEnd
            label.TextColor3 = header and COLORS.muted or COLORS.text
            label.Text = header and column.name or ""
            local padding = Instance.new("UIPadding")
            padding.PaddingLeft = UDim.new(0, COL_PAD)
            padding.PaddingRight = UDim.new(0, COL_PAD)
            padding.Parent = label
            label.Parent = parent
            cells[index] = label
        end
        return cells
    end
    local function placeCells(cells)
        local x = PAD
        for index, label in ipairs(cells) do
            if columnOn(index) then
                label.Visible = true
                label.Position = UDim2.fromOffset(x, 0)
                label.Size = UDim2.fromOffset(widths[index], ROW_H)
                x += widths[index]
            else
                label.Visible = false
            end
        end
    end
    local function totalWidth()
        local total = PAD * 2
        for _, width in ipairs(widths) do
            total += width
        end
        return total
    end
    local function createRow(index)
        local frame = Instance.new("Frame")
        frame.Name = "Row" .. index
        frame.LayoutOrder = index
        frame.Size = UDim2.fromOffset(totalWidth(), ROW_H)
        frame.BackgroundColor3 = COLORS.selected
        frame.BackgroundTransparency = 1
        frame.BorderSizePixel = 0
        frame.Parent = scroll
        local rowCorner = Instance.new("UICorner")
        rowCorner.CornerRadius = UDim.new(0, 6)
        rowCorner.Parent = frame
        local row = { frame = frame, cells = makeCells(frame, false), index = index }
        uiState.lbRowStyle(row, false)
        rows[index] = row
        uiState.lbInitRow(row)
        return row
    end
    local function repaint()
        if not panel then
            return
        end
        panel.BackgroundColor3 = COLORS.panel
        panelStroke.Color = COLORS.border
        divider.BackgroundColor3 = COLORS.border
        if scroll then
            scroll.ScrollBarImageColor3 = COLORS.border
        end
        if uiState.lbStats.line then
            uiState.lbStats.line.BackgroundColor3 = COLORS.border
        end
        uiState.lbStats.render()
        if uiState.lbBar.paintX then
            uiState.lbBar.paintX(false)
        end
        if uiState.lbBar.title then
            uiState.lbBar.title.TextColor3 = COLORS.muted
        end
        uiState.lbPaintHeader()
        for _, row in ipairs(rows) do
            uiState.lbRowStyle(row, false)
            row.cells[1].TextColor3 = row.nameColor or COLORS.text
        end
    end
    onRepaint(repaint)
    local function build()
        lbGui = Instance.new("ScreenGui")
        lbGui.Name = "BetterLeaderboard"
        lbGui.ResetOnSpawn = false
        lbGui.DisplayOrder = 10
        local container = nil
        if type(gethui) == "function" then
            local ok, result = pcall(gethui)
            if ok and result then
                container = result
            end
        end
        lbGui.Parent = container or playerGui
        panel = Instance.new("Frame")
        panel.Name = "Panel"
        panel.AnchorPoint = Vector2.new(1, 0)
        panel.Position = UDim2.new(1, -10, 0, 10)
        panel.BackgroundColor3 = COLORS.panel
        panel.BackgroundTransparency = 0.08
        panel.BorderSizePixel = 0
        panel.Visible = visible
        panel.Parent = lbGui
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 12)
        corner.Parent = panel
        panelStroke = Instance.new("UIStroke")
        panelStroke.Color = COLORS.border
        panelStroke.Thickness = 1
        panelStroke.Transparency = 0.4
        panelStroke.Parent = panel
        headerFrame = Instance.new("Frame")
        headerFrame.Name = "Header"
        headerFrame.Position = UDim2.fromOffset(0, 3 + uiState.lbBar.H)
        headerFrame.BackgroundTransparency = 1
        headerFrame.Parent = panel
        headerCells = makeCells(headerFrame, true)
        divider = Instance.new("Frame")
        divider.Name = "Divider"
        divider.BackgroundColor3 = COLORS.border
        divider.BackgroundTransparency = 0.2
        divider.BorderSizePixel = 0
        divider.Position = UDim2.fromOffset(PAD, ROW_H + 3 + uiState.lbBar.H)
        divider.Parent = panel
        scroll = Instance.new("ScrollingFrame")
        scroll.Name = "Rows"
        scroll.Position = UDim2.fromOffset(0, ROW_H + 5 + uiState.lbBar.H)
        scroll.BackgroundTransparency = 1
        scroll.BorderSizePixel = 0
        scroll.ScrollBarThickness = 3
        scroll.ScrollBarImageColor3 = COLORS.border
        scroll.ScrollBarImageTransparency = 0.3
        scroll.CanvasSize = UDim2.new()
        scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        scroll.Parent = panel
        local layout = Instance.new("UIListLayout")
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = scroll
        local statsLabel = Instance.new("TextLabel")
        uiState.lbStats.label = statsLabel
        statsLabel.Name = "RoundStats"
        statsLabel.BackgroundTransparency = 1
        statsLabel.FontFace = FontKit.Medium
        statsLabel.TextSize = 11
        statsLabel.RichText = true
        statsLabel.TextXAlignment = Enum.TextXAlignment.Center
        statsLabel.TextTruncate = Enum.TextTruncate.AtEnd
        statsLabel.TextColor3 = COLORS.muted
        statsLabel.Text = ""
        statsLabel.Active = false
        local statsPad = Instance.new("UIPadding")
        statsPad.PaddingLeft = UDim.new(0, COL_PAD)
        statsPad.PaddingRight = UDim.new(0, COL_PAD)
        statsPad.Parent = statsLabel
        statsLabel.Parent = panel
        local statsLine = Instance.new("Frame")
        statsLine.Name = "RoundStatsLine"
        statsLine.BackgroundColor3 = COLORS.border
        statsLine.BackgroundTransparency = 0.2
        statsLine.BorderSizePixel = 0
        statsLine.Parent = panel
        uiState.lbStats.line = statsLine
    end
    refresh = function()
        if not (enabled and panel and scroll) then
            return
        end
        if refreshing then
            dirty = true
            return
        end
        refreshing = true
        local myGeneration = generation
        pcall(function()
            if StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList) then
                StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
            end
        end)
        local list = {}
        for _, targetPlayer in ipairs(Players:GetPlayers()) do
            local entry = uiState.lbEntry(targetPlayer)
            if uiState.lbShow.blacklist and isBlacklisted(targetPlayer, true) then
                entry.tag = "blacklist"
            elseif uiState.lbShow.friends and targetPlayer ~= player
                and isFriend(targetPlayer)
            then
                entry.tag = "friend"
            else
                entry.tag = nil
            end
            list[#list + 1] = entry
        end
        table.sort(list, uiState.lbCompare)
        local newWidths = {}
        for index, column in ipairs(COLUMNS) do
            if columnOn(index) then
                local widest = textWidth(column.name, HEADER_SIZE, FontKit.Bold)
                for _, entry in ipairs(list) do
                    local bold = column.key == "people" and entry.player == player
                    widest = math.max(widest, textWidth(entry.texts[column.key], ROW_SIZE,
                        bold and FontKit.Bold or FontKit.Medium, bold and "b" or nil))
                end
                newWidths[index] = math.min(widest + COL_PAD * 2, MAX_COL_W)
            else
                newWidths[index] = 0
            end
        end
        if not (enabled and generation == myGeneration and panel and scroll) then
            refreshing = false
            return
        end
        widths = newWidths
        local total = totalWidth()
        for index, entry in ipairs(list) do
            local targetPlayer = entry.player
            local row = rows[index] or createRow(index)
            row.frame.Visible = true
            row.player = targetPlayer
            if row.team then
                if entry.teamColor then
                    row.team.BackgroundColor3 = entry.teamColor
                    row.team.Visible = true
                else
                    row.team.Visible = false
                end
            end
            row.frame.Size = UDim2.fromOffset(total, ROW_H)
            uiState.lbRowStyle(row, false)
            for column, definition in ipairs(COLUMNS) do
                row.cells[column].Text = entry.texts[definition.key]
                row.cells[column].TextColor3 = cellColor(definition.key, entry)
            end
            row.nameColor = entry.tag == "blacklist" and BLACKLIST_COLOR
                or entry.tag == "friend" and FRIEND_COLOR or nil
            row.cells[1].TextColor3 = row.nameColor or COLORS.text
            row.cells[1].FontFace = targetPlayer == player and FontKit.Bold or FontKit.Medium
            placeCells(row.cells)
        end
        for index = #list + 1, #rows do
            rows[index].frame.Visible = false
            rows[index].player = nil
        end
        placeCells(headerCells)
        uiState.lbPaintHeader()
        local alive, dead, spectating = 0, 0, 0
        for _, entry in ipairs(list) do
            local state = entry.state
            if state == "InRound" then
                alive += 1
            elseif state ~= nil and uiState.lbStats.spectating[state] then
                spectating += 1
            elseif state ~= nil and uiState.lbStats.dead[state] then
                dead += 1
            end
        end
        uiState.lbStats.counts = { players = #list, alive = alive, dead = dead, spectating = spectating }
        local scrollH = math.min(#list * ROW_H, MAX_SCROLL_H)
        headerFrame.Size = UDim2.fromOffset(total, ROW_H)
        divider.Size = UDim2.fromOffset(total - PAD * 2, 1)
        scroll.Size = UDim2.fromOffset(total, scrollH)
        local statH = uiState.lbStats.H
        panel.Size = UDim2.fromOffset(total, ROW_H + 5 + uiState.lbBar.H + scrollH + statH + 2)
        local statY = ROW_H + 5 + uiState.lbBar.H + scrollH
        uiState.lbStats.line.Position = UDim2.fromOffset(PAD, statY)
        uiState.lbStats.line.Size = UDim2.fromOffset(total - PAD * 2, 1)
        uiState.lbStats.label.Position = UDim2.fromOffset(PAD, statY + 1)
        uiState.lbStats.label.Size = UDim2.fromOffset(total - PAD * 2, statH - 1)
        uiState.lbStats.render()
        panel.Visible = visible
        refreshing = false
        if dirty then
            dirty = false
            task.defer(refresh)
        end
    end
    local function setEnabled(state)
        state = state and true or false
        if state == enabled then
            return enabled
        end
        enabled = state
        generation += 1
        if enabled then
            local ok, current = pcall(function()
                return StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList)
            end)
            coreWasEnabled = ok and current or false
            refreshing = false
            dirty = false
            build()
            uiState.lbConnect()
            local myGeneration = generation
            task.spawn(function()
                while enabled and generation == myGeneration do
                    uiState.lbTick()
                    refresh()
                    task.wait(REFRESH_INTERVAL)
                end
            end)
            inputConn = UserInputService.InputBegan:Connect(function(input)
                if input.KeyCode == Enum.KeyCode.Tab
                    and not UserInputService:GetFocusedTextBox()
                then
                    visible = not visible
                    if uiState.lbCloseMenu then
                        uiState.lbCloseMenu()
                    end
                    if panel then
                        panel.Visible = visible
                    end
                    if visible then
                        task.spawn(refresh)
                    end
                end
            end)
        else
            if inputConn then
                inputConn:Disconnect()
                inputConn = nil
            end
            if lbGui then
                lbGui:Destroy()
                lbGui, panel, panelStroke, divider = nil, nil, nil, nil
                headerFrame, headerCells, scroll = nil, nil, nil
                uiState.lbStats.label, uiState.lbStats.counts, uiState.lbStats.line = nil, nil, nil
                uiState.lbBar.button, uiState.lbBar.title = nil, nil
                uiState.lbBar.paintX = nil
            end
            uiState.lbDisconnect()
            uiState.lbClear()
            table.clear(rows)
            table.clear(widths)
            refreshing = false
            if coreWasEnabled then
                pcall(function()
                    StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true)
                end)
            end
            coreWasEnabled = false
        end
        if uiState.betterLbUpdate then
            uiState.betterLbUpdate(enabled)
        end
        return enabled
    end
    uiState.betterLbSet = setEnabled
    ;(function()
        local WIN_W = 176
        local GAP = 8
        local OPEN_INFO = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        local CLOSE_INFO = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        local GEAR_TWEEN = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        local win = Instance.new("CanvasGroup")
        win.Name = "LeaderboardSettingsWindow"
        win.Size = UDim2.new(0, WIN_W, 0, 0)
        win.AutomaticSize = Enum.AutomaticSize.Y
        win.BackgroundColor3 = COLORS.panel
        win.BorderSizePixel = 0
        win.GroupTransparency = 1
        win.Visible = false
        win.ZIndex = 2
        win.Parent = gui
        addCorner(win, 10)
        addStroke(win, 0.3)
        local winPad = Instance.new("UIPadding")
        winPad.PaddingTop = UDim.new(0, 6)
        winPad.PaddingBottom = UDim.new(0, 6)
        winPad.PaddingLeft = UDim.new(0, 6)
        winPad.PaddingRight = UDim.new(0, 6)
        winPad.Parent = win
        local winLayout = Instance.new("UIListLayout")
        winLayout.SortOrder = Enum.SortOrder.LayoutOrder
        winLayout.Padding = UDim.new(0, 3)
        winLayout.Parent = win
        local winScale = Instance.new("UIScale")
        winScale.Scale = 0.94
        winScale.Parent = win
        local title = Instance.new("TextLabel")
        title.Name = "Title"
        title.LayoutOrder = 0
        title.Size = UDim2.new(1, 0, 0, 20)
        title.BackgroundTransparency = 1
        title.FontFace = FontKit.Bold
        title.TextSize = 12
        title.TextColor3 = COLORS.muted
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Text = "Leaderboard settings"
        title.ZIndex = 4
        title.Parent = win
        local titlePad = Instance.new("UIPadding")
        titlePad.PaddingLeft = UDim.new(0, 4)
        titlePad.Parent = title
        onRepaint(function()
            win.BackgroundColor3 = COLORS.panel
            title.TextColor3 = COLORS.muted
        end)
        local function addOption(name, order, key, description)
            local button, update = createToggle(
                name, order, uiState.lbShow[key], win, description, true
            )
            button.Activated:Connect(function()
                uiState.lbShow[key] = not uiState.lbShow[key]
                update(uiState.lbShow[key])
                saveBlacklist()
                if enabled then
                    task.spawn(function()
                        uiState.lbTick()
                        refresh()
                    end)
                end
            end)
        end
        addOption("Crew Title", 1, "crew", "Shows the player's CrewTitleText.")
        addOption("Wins", 2, "wins", "Shows the Wins column (OwnWins).")
        addOption("Level", 3, "level", "Shows the Level column.")
        addOption("Rank", 4, "rank", "Shows the Rank column (RankName).")
        addOption("RP", 5, "rp", "Shows the RP column (RankRP).")
        addOption("Cash", 6, "cash", "Shows the player's OwnCash.")
        addOption("Lives", 7, "lives", "Shows the player's Lives (same source as the Hearts highlight).")
        addOption("Cell", 8, "cell", "Shows the Cell column (AssignedCell).")
        addOption("Account Age", 9, "age", "Shows the account age in days.")
        addOption("Device", 10, "device", "Shows the player's DeviceClass.")
        addOption("Can Chat", 11, "chat", "Shows the Chat column (AgeChecked): \u{2705} Checked, \u{274C} Unchecked.")
        addOption("Inventory", 12, "inventory", "Shows the tools the player is carrying.")
        addOption("Friends", 13, "friends", "Colors the names of your Roblox friends green.")
        addOption("Blacklist", 14, "blacklist", "Colors the names of players on your blacklist orange.")
        ;(function()
            local ORDER = { "rp", "wins", "cell", "level", "cash", "inventory" }
            local NAMES = {
                rp = "RP", wins = "Wins", cell = "Cell",
                level = "Level", cash = "Cash", inventory = "Inventory",
            }
            local row = Instance.new("TextButton")
            row.Name = "PriorityRow"
            row.LayoutOrder = 15
            row.Size = UDim2.new(1, 0, 0, 24)
            row.BackgroundColor3 = COLORS.row
            row.BorderSizePixel = 0
            row.AutoButtonColor = false
            row.Text = ""
            row.ZIndex = 3
            row.Parent = win
            addCorner(row, 6)
            addHover(row)
            addPressEffect(row)
            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0.5, 0, 1, 0)
            label.Position = UDim2.fromOffset(9, 0)
            label.BackgroundTransparency = 1
            label.Text = "Priority"
            label.FontFace = FontKit.Medium
            label.TextSize = 12
            label.TextColor3 = COLORS.text
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.ZIndex = 4
            label.Parent = row
            local value = Instance.new("TextLabel")
            value.AnchorPoint = Vector2.new(1, 0)
            value.Position = UDim2.new(1, -9, 0, 0)
            value.Size = UDim2.new(0.5, 0, 1, 0)
            value.BackgroundTransparency = 1
            value.FontFace = FontKit.SemiBold
            value.TextSize = 12
            value.TextColor3 = COLORS.accent
            value.TextXAlignment = Enum.TextXAlignment.Right
            value.ZIndex = 4
            value.Parent = row
            local function paint()
                value.Text = NAMES[uiState.lbPriority] or "Wins"
                row.BackgroundColor3 = COLORS.row
                label.TextColor3 = COLORS.text
                value.TextColor3 = COLORS.accent
            end
            paint()
            onRepaint(paint)
            uiState.attachTooltip(row, "Sorts the leaderboard. Click to cycle: RP, Wins, Cell, Level, Cash, Inventory.")
            row.Activated:Connect(function()
                uiState.playUiSound("click")
                local index = table.find(ORDER, uiState.lbPriority) or 2
                uiState.lbPriority = ORDER[index % #ORDER + 1]
                paint()
                saveBlacklist()
                if enabled then
                    task.spawn(function()
                        uiState.lbTick()
                        refresh()
                    end)
                end
            end)
        end)()
        local function place()
            if not win.Visible then
                return
            end
            local fPos, fSize = frame.AbsolutePosition, frame.AbsoluteSize
            local view = gui.AbsoluteSize
            local onRight = fPos.X + fSize.X + GAP + WIN_W <= view.X
            win.AnchorPoint = Vector2.new(onRight and 0 or 1, 0)
            local x = onRight and (fPos.X + fSize.X + GAP) or (fPos.X - GAP)
            local y = math.clamp(fPos.Y, 0, math.max(0, view.Y - win.AbsoluteSize.Y))
            win.Position = UDim2.fromOffset(x, y)
        end
        frame:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
        frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
        win:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
        local run = 0
        local function windowSet(open)
            run += 1
            local this = run
            if open then
                win.Visible = true
                place()
                TweenService:Create(win, OPEN_INFO, { GroupTransparency = 0 }):Play()
                TweenService:Create(winScale, OPEN_INFO, { Scale = 1 }):Play()
            elseif win.Visible then
                local tween = TweenService:Create(win, CLOSE_INFO, { GroupTransparency = 1 })
                TweenService:Create(winScale, CLOSE_INFO, { Scale = 0.94 }):Play()
                tween.Completed:Connect(function()
                    if run == this then
                        win.Visible = false
                    end
                end)
                tween:Play()
            end
        end
        local toggleButton = uiState.betterLbButton
        local gear = Instance.new("TextButton")
        gear.Name = "LeaderboardSettingsButton"
        gear.AnchorPoint = Vector2.new(1, 0.5)
        gear.Position = UDim2.new(1, -49, 0.5, 0)
        gear.Size = UDim2.fromOffset(24, 24)
        gear.BackgroundColor3 = COLORS.panel
        gear.BorderSizePixel = 0
        gear.AutoButtonColor = false
        gear.Text = ""
        gear.ZIndex = 5
        gear.Parent = toggleButton
        addCorner(gear, 6)
        addPressEffect(gear)
        uiState.attachTooltip(gear, "Leaderboard settings: choose columns and name colors.")
        local icon
        local fallback = {}
        if uiState.gearAsset then
            icon = Instance.new("ImageLabel")
            icon.BackgroundTransparency = 1
            icon.Image = uiState.gearAsset
            icon.ScaleType = Enum.ScaleType.Fit
        else
            icon = Instance.new("Frame")
            icon.BackgroundTransparency = 1
            local ring = Instance.new("Frame")
            ring.AnchorPoint = Vector2.new(0.5, 0.5)
            ring.Position = UDim2.fromScale(0.5, 0.5)
            ring.Size = UDim2.fromOffset(12, 12)
            ring.BackgroundTransparency = 1
            ring.BorderSizePixel = 0
            ring.ZIndex = 5
            ring.Parent = icon
            addCorner(ring, 6, true)
            local ringStroke = Instance.new("UIStroke")
            ringStroke.Thickness = 3
            ringStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            ringStroke.Parent = ring
            table.insert(fallback, ringStroke)
            for i = 0, 3 do
                local tooth = Instance.new("Frame")
                tooth.AnchorPoint = Vector2.new(0.5, 0.5)
                tooth.Position = UDim2.fromScale(0.5, 0.5)
                tooth.Size = UDim2.fromOffset(18, 3)
                tooth.Rotation = i * 45
                tooth.BorderSizePixel = 0
                tooth.ZIndex = 5
                tooth.Parent = icon
                table.insert(fallback, tooth)
            end
        end
        icon.AnchorPoint = Vector2.new(0.5, 0.5)
        icon.Position = UDim2.fromScale(0.5, 0.5)
        icon.Size = UDim2.fromOffset(18, 18)
        icon.ZIndex = 5
        icon.Active = false
        icon.Parent = gear
        local open = false
        local function paintGear()
            local color = open and COLORS.text or COLORS.muted
            gear.BackgroundColor3 = COLORS.panel
            if uiState.gearAsset then
                icon.ImageColor3 = color
            else
                for _, part in ipairs(fallback) do
                    if part:IsA("UIStroke") then
                        part.Color = color
                    else
                        part.BackgroundColor3 = color
                    end
                end
            end
        end
        onRepaint(paintGear)
        paintGear()
        local function setOpen(state)
            if state == open then
                return
            end
            open = state
            if state and uiState.closeHlWindow then
                uiState.closeHlWindow()
            end
            windowSet(state)
            paintGear()
            TweenService:Create(icon, GEAR_TWEEN, { Rotation = state and 90 or 0 }):Play()
        end
        gear.Activated:Connect(function()
            uiState.playUiSound("click")
            setOpen(not open)
        end)
        frame:GetPropertyChangedSignal("Visible"):Connect(function()
            if not frame.Visible then
                setOpen(false)
            end
        end)
        local gameGroup = uiState.visualsGroups.game
        gameGroup:GetPropertyChangedSignal("Visible"):Connect(function()
            if not gameGroup.Visible then
                setOpen(false)
            end
        end)
        if uiState.hlSettings then
            uiState.hlSettings:GetPropertyChangedSignal("Visible"):Connect(function()
                if uiState.hlSettings.Visible then
                    setOpen(false)
                end
            end)
        end
    end)()
    uiState.betterLbButton.Activated:Connect(function()
        local on = setEnabled(not enabled)
        uiState.lbEnabled = on
        saveBlacklist()
        notifyToggle("Better Leaderboard on", "Better Leaderboard off", on)
    end)
    if uiState.lbEnabledSaved then
        uiState.lbEnabled = true
        task.defer(setEnabled, true)
    end
end)()
do
    local function unloadAll()
        if uiState.setInfiniteStamina then
            uiState.setInfiniteStamina(false)
        end
        uiState.threeDClickEnabled = false
        hotkeyEnabled = false
        stopLock()
        RunService:UnbindFromRenderStep("DUELS_AutoShoot")
        autoClickEnabled = false
        uiState.statsUnload()
        uiState.heartsUnload()
        uiState.linesUnload()
        inventoryEnabled = false
        clearAllInventories()
        roleEnabled = false
        highlightAllEnabled = false
        showRank = false
        showWins = false
        uiState.showDevice = false
        uiState.showAge = false
        uiState.showCell = false
        uiState.aimBehindWall = false
        clearRoleHighlights()
        uiState.beartrapHighlight = false
        if uiState.clearBeartrapHighlights then
            uiState.clearBeartrapHighlights()
        end
        clearHealthGuis()
        clearNameGuis()
        if uiState.clearAllNameStatWatchers then
            uiState.clearAllNameStatWatchers()
        end
        scrapEnabled = false
        clearScrapHighlights()
        objectNamesEnabled = false
        clearObjectNameLabels()
                        if uiState.finishZoneUnload then
            uiState.finishZoneUnload()
        end
        minesEnabled = false
        clearMineZones()
        simonEnabled = false
        if uiState.simonUnload then
            uiState.simonUnload()
        end
        clearSimonBlocks()
        clearSeatBarrier()
        uiState.lastSimonText = nil
        uiState.deathOrderAllWasOn = nil
        autoSplitSecondEnabled = false
        uiState.spawnModelSet(false)
        uiState.ladderMaster = false
        ladderFlickSetEnabled(false)
        if uiState.blockSpectatePovUnload then
            uiState.blockSpectatePovUnload()
        end
        if uiState.antiRagdollUnload then
            uiState.antiRagdollUnload()
        end
        if uiState.autoPunchUnload then
            uiState.autoPunchUnload()
        end
        if uiState.rootSizeUnload then
            uiState.rootSizeUnload()
        end
        uiState.lightingUnload()
        if uiState.wardenTextUnload then
            uiState.wardenTextUnload()
        end
        if uiState.pushCdUnload then
            uiState.pushCdUnload()
        end
        if uiState.autoPromptUnload then
            uiState.autoPromptUnload()
        end
        if uiState.emoteWheelUnload then
            uiState.emoteWheelUnload()
        end
        if uiState.teamModeUnload then
            uiState.teamModeUnload()
        end
        if uiState.betterLbSet then
            uiState.betterLbSet(false)
        end
        gui:Destroy()
    end
    local function createUnloadModal()
        local modal = Instance.new("Frame")
    modal.Name = "UnloadConfirm"
    modal.Size = UDim2.fromScale(1, 1)
    modal.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    modal.BackgroundTransparency = 0.55
    modal.BorderSizePixel = 0
    modal.Visible = false
    modal.ZIndex = 40
    modal.Parent = gui
    local dialog = Instance.new("Frame")
    dialog.Name = "Dialog"
    dialog.AnchorPoint = Vector2.new(0.5, 0.5)
    dialog.Position = UDim2.fromScale(0.5, 0.5)
    dialog.Size = UDim2.fromOffset(220, 110)
    dialog.BackgroundColor3 = COLORS.panel
    dialog.BorderSizePixel = 0
    dialog.ZIndex = 41
    dialog.Parent = modal
    addCorner(dialog, 10)
    local dialogStroke = Instance.new("UIStroke")
    dialogStroke.Color = COLORS.border
    dialogStroke.Thickness = 1
    dialogStroke.Parent = dialog
    onRepaint(function()
        dialog.BackgroundColor3 = COLORS.panel
        dialogStroke.Color = COLORS.border
    end)
    local question = Instance.new("TextLabel")
    question.Size = UDim2.new(1, -20, 0, 40)
    question.Position = UDim2.fromOffset(10, 10)
    question.BackgroundTransparency = 1
    question.FontFace = FontKit.SemiBold
    question.TextSize = 15
    question.TextColor3 = COLORS.text
    question.Text = "Unload the script?"
    question.ZIndex = 42
    question.Parent = dialog
    local yesButton = Instance.new("TextButton")
    yesButton.Name = "ConfirmUnload"
    yesButton.Position = UDim2.fromOffset(12, 66)
    yesButton.Size = UDim2.fromOffset(92, 30)
    yesButton.BackgroundColor3 = Color3.fromRGB(70, 32, 40)
    yesButton.BorderSizePixel = 0
    yesButton.AutoButtonColor = false
    yesButton.FontFace = FontKit.SemiBold
    yesButton.TextSize = 13
    yesButton.TextColor3 = Color3.fromRGB(255, 140, 150)
    yesButton.Text = "Unload"
    yesButton.ZIndex = 42
    yesButton.Parent = dialog
    addCorner(yesButton, 6)
    addHover(yesButton)
    addPressEffect(yesButton)
    local cancelButton = Instance.new("TextButton")
    cancelButton.Name = "CancelUnload"
    cancelButton.Position = UDim2.fromOffset(116, 66)
    cancelButton.Size = UDim2.fromOffset(92, 30)
    cancelButton.BackgroundColor3 = COLORS.row
    cancelButton.BorderSizePixel = 0
    cancelButton.AutoButtonColor = false
    cancelButton.FontFace = FontKit.SemiBold
    cancelButton.TextSize = 13
    cancelButton.TextColor3 = COLORS.text
    cancelButton.Text = "Cancel"
    cancelButton.ZIndex = 42
    cancelButton.Parent = dialog
    addCorner(cancelButton, 6)
    addHover(cancelButton)
    addPressEffect(cancelButton)
    onRepaint(function()
        question.TextColor3 = COLORS.text
        cancelButton.BackgroundColor3 = COLORS.row
        cancelButton.TextColor3 = COLORS.text
    end)
    cancelButton.Activated:Connect(function()
        modal.Visible = false
    end)
    yesButton.Activated:Connect(function()
        modal.Visible = false
        unloadAll()
    end)
        function uiState.unloadRequest()
        modal.Visible = true
    end
    end
    createUnloadModal()
end
do
    local function createPresetsUI()
    local applyPreset
    local DEFAULTS = {
        aim = false, shoot = false, inventory = false,
        role = true, all = false, scrap = false,
        simon = true, objectNames = false, mines = false,
        antiLag = false, fullBright = false, split = false, manual = false,
        ladder = false, notifications = true, useBlacklist = true, teamMode = false,
        blockSpectatePov = true,
        fov = 120, hearts = false, lines = false,
        spawnModel = false, rank = false, wins = false, device = false, age = false, cell = false,
        aimBehindWall = false,
        aimPart = "Legs", aimDelay = 0,
        infiniteStamina = false,
        featureList = false,
        spectatorCount = false,
        silent = false,
    }
    applyPreset = function(state)
        hotkeyEnabled = state.aim
        updateHotkey(hotkeyEnabled)
        if not hotkeyEnabled then
            stopLock()
        end
        autoClickEnabled = state.shoot
        updateClick(autoClickEnabled)
        if uiState.setInfiniteStamina then
            uiState.setInfiniteStamina(state.infiniteStamina == true)
        end
        if uiState.setFeatureList then
            uiState.setFeatureList(state.featureList == true)
        end
        if uiState.setSpectatorCount then
            uiState.setSpectatorCount(state.spectatorCount == true)
        end
        uiState.threeDClickEnabled = state.silent == true
        if uiState.threeDClickUpdate then
            uiState.threeDClickUpdate(uiState.threeDClickEnabled)
        end
        uiState.aimBehindWall = state.aimBehindWall and true or false
        if uiState.aimBehindWallUpdate then
            uiState.aimBehindWallUpdate(uiState.aimBehindWall)
        end
        if uiState.aimSettingsApply then
            uiState.aimSettingsApply(state.aimPart, state.aimDelay)
        end
        uiState.heartsSet(state.hearts)
        uiState.linesSet(state.lines)
        uiState.rankSet(state.rank)
        uiState.winsSet(state.wins)
        uiState.deviceSet(state.device)
        uiState.ageSet(state.age)
        uiState.cellSet(state.cell)
        inventoryEnabled = state.inventory
        updateInventory(inventoryEnabled)
        if not inventoryEnabled then
            clearAllInventories()
        end
        roleEnabled = state.role
        updateRole(roleEnabled)
        highlightAllEnabled = state.all
        updateAll(highlightAllEnabled)
        uiState.deathOrderAllWasOn = nil
        if uiState.hlMasterSync then
            uiState.hlMasterSync()
        end
        if roleEnabled or highlightAllEnabled then
            refreshRoleHighlights()
        else
            clearRoleHighlights()
            clearNameGuis()
            clearHealthGuis()
            if uiState.refreshHighlightDependents then
                uiState.refreshHighlightDependents()
            end
        end
        scrapEnabled = state.scrap
        updateScrap(scrapEnabled)
        if not scrapEnabled then
            clearScrapHighlights()
        end
        simonEnabled = state.simon
        updateSimon(simonEnabled)
        if not simonEnabled then
            clearSimonBlocks()
            clearSeatBarrier()
            uiState.lastSimonText = nil
        end
                if not state.keepObjectNames then
            objectNamesEnabled = false
            clearObjectNameLabels()
        end
        minesEnabled = state.mines
        updateMines(minesEnabled)
        if not minesEnabled then
            clearMineZones()
        end
        if uiState.finishZoneSync then
            uiState.finishZoneSync()
        end
        uiState.antiLagSet(state.antiLag)
        updateAntiLag(state.antiLag and true or false)
        uiState.fullBrightSet(state.fullBright)
        if uiState.fullBrightUpdate then
            uiState.fullBrightUpdate(state.fullBright and true or false)
        end
        uiState.ladderMaster = state.ladder and true or false
        ladderFlickSetEnabled(state.ladder)
        if uiState.ladderUpdate then
            uiState.ladderUpdate(state.ladder)
        end
        if uiState.blockSpectatePovSet then
            uiState.blockSpectatePovSet(state.blockSpectatePov)
        end
        uiState.spawnModelSet(state.spawnModel)
        autoSplitSecondEnabled = state.split
        if uiState.splitUpdate then
            uiState.splitUpdate(state.split)
        end
        if uiState.setManual then
            uiState.setManual(state.manual)
        end
        notificationsEnabled = state.notifications
        if uiState.notificationsUpdate then
            uiState.notificationsUpdate(notificationsEnabled)
        end
        useBlacklist = state.useBlacklist
        if uiState.useBlacklistUpdate then
            uiState.useBlacklistUpdate(useBlacklist)
        end
        uiState.teamMode = state.teamMode == true
        if uiState.teamModeUpdate then
            uiState.teamModeUpdate(uiState.teamMode)
        end
        if state.fov and uiState.setFov then
            uiState.setFov(state.fov)
        end
    end
    local function preset(overrides)
        local state = {}
        for key, value in pairs(DEFAULTS) do
            state[key] = value
        end
        for key, value in pairs(overrides) do
            state[key] = value
        end
        return state
    end
    uiState.captureToggles = function()
        local function flag(getter)
            return getter ~= nil and getter() and true or false
        end
        return {
            aim = hotkeyEnabled and true or false,
            shoot = autoClickEnabled and true or false,
            inventory = inventoryEnabled and true or false,
            role = roleEnabled and true or false,
            all = highlightAllEnabled and true or false,
            scrap = scrapEnabled and true or false,
            simon = simonEnabled and true or false,
            mines = minesEnabled and true or false,
            split = autoSplitSecondEnabled and true or false,
            manual = splitManualMode and true or false,
            notifications = notificationsEnabled and true or false,
            useBlacklist = useBlacklist and true or false,
            teamMode = uiState.teamMode and true or false,
            blockSpectatePov = uiState.blockSpectatePov and true or false,
            aimBehindWall = uiState.aimBehindWall and true or false,
            ladder = flag(uiState.ladderFlickIsEnabled),
            rank = showRank and true or false,
            wins = showWins and true or false,
            device = uiState.showDevice and true or false,
            age = uiState.showAge and true or false,
            cell = uiState.showCell and true or false,
            hearts = flag(uiState.heartsGet),
            lines = flag(uiState.linesGet),
            antiLag = flag(uiState.antiLagGet),
            fullBright = flag(uiState.fullBrightGet),
            spawnModel = flag(uiState.spawnModelGet),
            infiniteStamina = infiniteStaminaEnabled and true or false,
            featureList = featureListEnabled and true or false,
            spectatorCount = spectatorCountEnabled and true or false,
            silent = uiState.threeDClickEnabled and true or false,
        }
    end
    -- Loads a config text and pushes it into the live UI (also used for load-on-startup).
    uiState.applyConfigText = function(text)
        local function step(fn)
            local ok, err = pcall(fn)
            if not ok then
                warn("[config] " .. tostring(err))
            end
        end
        step(function()
            uiState.parseConfigText(text)
        end)
        step(function()
            for _, slot in ipairs(COLOR_SLOTS) do
                if slot.swatch then
                    slot.swatch.BackgroundColor3 = slot.get()
                end
            end
            if uiState.bombTimerSwatch then
                uiState.bombTimerSwatch.BackgroundColor3 = uiState.bombTimerColor
            end
        end)
        step(function()
            local pairsToSync = {
                { uiState.hlShow, uiState.hlShowSaved },
                { uiState.simonOpts, uiState.simonOptsSaved },
                { uiState.lbShow, uiState.lbShowSaved },
            }
            for _, pair in ipairs(pairsToSync) do
                local live, saved = pair[1], pair[2]
                if live and saved then
                    for key, value in pairs(saved) do
                        if live[key] ~= nil then
                            live[key] = value
                        end
                    end
                end
            end
            if uiState.lbEnabledSaved ~= nil and uiState.betterLbSet then
                uiState.betterLbSet(uiState.lbEnabledSaved)
            end
        end)
        step(function()
            if uiState.setFov then
                uiState.setFov(uiState.fovRadius)
            end
            if uiState.aimSettingsApply then
                uiState.aimSettingsApply(uiState.aimPart, uiState.aimShootDelay)
            end
        end)
        step(function()
            uiState.setAnimatedBg(uiState.animatedBg)
            uiState.setUiGlow(uiState.uiGlow)
            uiState.setUiSounds(uiState.uiSoundsEnabled)
            if uiState.applyGradientPower then
                uiState.applyGradientPower()
            end
            if uiState.applyUiOpacity then
                uiState.applyUiOpacity()
            end
            if uiState.updateBlur then
                uiState.updateBlur(true)
            end
            if uiState.themeName then
                uiState.applyTheme(uiState.themeName, true)
            end
            if uiState.updateHlBlacklist then
                uiState.updateHlBlacklist(uiState.highlightBlacklist)
            end
        end)
        step(function()
            if uiState.refreshKeybinds then
                uiState.refreshKeybinds()
            end
            if uiState.setFeatureList then
                uiState.setFeatureList(featureListEnabled)
            end
            if uiState.setSpectatorCount then
                uiState.setSpectatorCount(spectatorCountEnabled)
            end
            if uiState.panelX and uiState.panelY then
                frame.Position = UDim2.fromOffset(uiState.panelX, uiState.panelY)
            end
        end)
        step(function()
            local pending = uiState.pendingToggles
            if pending then
                local state = {}
                for key, value in pairs(DEFAULTS) do
                    state[key] = value
                end
                for key, value in pairs(uiState.captureToggles()) do
                    state[key] = value
                end
                for key, value in pairs(pending) do
                    state[key] = value
                end
                state.fov = uiState.fovRadius
                state.aimPart = uiState.aimPart
                state.aimDelay = uiState.aimShootDelay
                state.keepObjectNames = true
                applyPreset(state)
            end
            uiState.pendingToggles = nil
        end)
        step(function()
            if refreshSavedBlacklist then
                refreshSavedBlacklist()
            end
            if refreshPlayerList then
                refreshPlayerList()
            end
            if uiState.refreshNameLabelsForAll then
                uiState.refreshNameLabelsForAll()
            end
            if refreshRoleHighlights then
                refreshRoleHighlights()
            end
            if clearScrapHighlights and not scrapEnabled then
                clearScrapHighlights()
            end
        end)
        saveBlacklist()
    end
        local resetButton = Instance.new("TextButton")
    resetButton.Name = "ResetDefaultsButton"
    resetButton.LayoutOrder = 8
    resetButton.Size = UDim2.new(1, 0, 0, 26)
    resetButton.BackgroundColor3 = COLORS.row
    resetButton.BorderSizePixel = 0
    resetButton.AutoButtonColor = false
    resetButton.FontFace = FontKit.SemiBold
    resetButton.TextSize = 13
    resetButton.TextColor3 = COLORS.text
    resetButton.Text = "Reset to defaults"
    resetButton.ZIndex = 3
    resetButton.Parent = groups.config
    addCorner(resetButton, 6)
    addStroke(resetButton, 0.3)
    addHover(resetButton)
    addPressEffect(resetButton)
    onRepaint(function()
        resetButton.BackgroundColor3 = COLORS.row
        resetButton.TextColor3 = COLORS.text
    end)
    uiState.attachTooltip(resetButton,
        "Restores toggles, colors, hotkeys and panel position.")
    resetButton.Activated:Connect(function()
        applyPreset(preset({}))
        setColorForKey("knife", Color3.fromRGB(255, 60, 60))
        setColorForKey("gun", Color3.fromRGB(255, 80, 200))
        setColorForKey("bomb", Color3.fromRGB(170, 90, 255))
        setColorForKey("bombtimer", Color3.fromRGB(170, 90, 255))
        setColorForKey("seeker", Color3.fromRGB(255, 150, 0))
        setColorForKey("forcefield", Color3.fromRGB(60, 150, 255))
        setColorForKey("scrap", Color3.fromRGB(255, 230, 80))
        setColorForKey("all", Color3.fromRGB(235, 235, 255))
        setColorForKey("blacklist", Color3.fromRGB(255, 220, 0))
        for _, slot in ipairs(COLOR_SLOTS) do
            if slot.swatch then
                slot.swatch.BackgroundColor3 = slot.get()
            end
        end
        if uiState.setFov then
            uiState.setFov(120)
        end
        uiState.ragdollTime = 0.5
        uiState.knockbackReduce = 1
        if uiState.rootSizeSet then
            uiState.rootSizeSet(false)
        end
        if uiState.ragdollTimeSet then
            uiState.ragdollTimeSet(true)
        end
        uiState.resetGradientPower()
        uiState.resetThemeSliders()
        if uiState.emoteWheelSet then
            uiState.emoteWheelSet(false)
        end
        uiState.uiKey = Enum.KeyCode.RightShift
        uiState.unlockKey = Enum.KeyCode.R
        uiState.ladderKey = Enum.KeyCode.Q
        uiState.aimKey = Enum.UserInputType.MouseButton2
        uiState.spawnKey = Enum.KeyCode.Z
        uiState.emoteKey = Enum.KeyCode.LeftAlt
        uiState.hlKey = nil
        uiState.recKey = Enum.KeyCode.E
        if uiState.recSetEnabled then
            uiState.recSetEnabled(false)
        end
        uiState.panelX = nil
        uiState.panelY = nil
        frame.Position = UDim2.new(0, 12, 0.5, -math.floor(uiState.panelH / 2))
        if uiState.refreshKeybinds then
            uiState.refreshKeybinds()
        end
        if refreshRoleHighlights then
            refreshRoleHighlights()
        end
        if clearScrapHighlights then
            clearScrapHighlights()
        end
        saveBlacklist()
        notify("Reset to defaults", COLORS.accent)
    end)
            local settingsPresetButton = Instance.new("TextButton")
    settingsPresetButton.Name = "SettingsPresetButton"
    settingsPresetButton.LayoutOrder = 9
    settingsPresetButton.Size = UDim2.new(1, 0, 0, 26)
    settingsPresetButton.BackgroundColor3 = COLORS.row
    settingsPresetButton.BorderSizePixel = 0
    settingsPresetButton.AutoButtonColor = false
    settingsPresetButton.FontFace = FontKit.SemiBold
    settingsPresetButton.TextSize = 13
    settingsPresetButton.TextColor3 = COLORS.text
    settingsPresetButton.Text = "Settings preset"
    settingsPresetButton.ZIndex = 3
    settingsPresetButton.Parent = groups.config
    addCorner(settingsPresetButton, 6)
    addStroke(settingsPresetButton, 0.3)
    addHover(settingsPresetButton)
    addPressEffect(settingsPresetButton)
    onRepaint(function()
        settingsPresetButton.BackgroundColor3 = COLORS.row
        settingsPresetButton.TextColor3 = COLORS.text
    end)
    settingsPresetButton.Activated:Connect(function()
                setColorForKey("knife", Color3.fromRGB(255, 60, 60))
        setColorForKey("gun", Color3.fromRGB(255, 80, 200))
        setColorForKey("bomb", Color3.fromRGB(170, 90, 255))
        setColorForKey("bombtimer", Color3.fromRGB(170, 90, 255))
        setColorForKey("seeker", Color3.fromRGB(255, 150, 0))
        setColorForKey("forcefield", Color3.fromRGB(60, 150, 255))
        setColorForKey("scrap", Color3.fromRGB(255, 230, 80))
        setColorForKey("all", Color3.fromRGB(169, 169, 169))
        setColorForKey("blacklist", Color3.fromRGB(90, 230, 90))
        for _, slot in ipairs(COLOR_SLOTS) do
            if slot.swatch then
                slot.swatch.BackgroundColor3 = slot.get()
            end
        end
                uiState.setAnimatedBg(true)
        uiState.setUiGlow(true)
        uiState.resetGradientPower()
        uiState.highlightBlacklist = false
        if uiState.updateHlBlacklist then
            uiState.updateHlBlacklist(false)
        end
        uiState.setUiSounds(true)
        uiState.customThemeColor = Color3.fromRGB(193, 134, 186)
        uiState.applyTheme("Mauve", true)
        if uiState.setFov then
            uiState.setFov(257)
        end
        uiState.uiKey = Enum.KeyCode.RightShift
        uiState.unlockKey = Enum.KeyCode.R
        uiState.ladderKey = Enum.KeyCode.Q
        uiState.aimKey = Enum.UserInputType.MouseButton2
        uiState.spawnKey = Enum.KeyCode.Z
        uiState.emoteKey = Enum.KeyCode.LeftAlt
        uiState.hlKey = nil
        uiState.recKey = Enum.KeyCode.E
        if uiState.recSetEnabled then
            uiState.recSetEnabled(false)
        end
        if uiState.refreshKeybinds then
            uiState.refreshKeybinds()
        end
        uiState.panelX, uiState.panelY = 93, 415
        frame.Position = UDim2.fromOffset(93, 415)
                table.clear(blacklist)
        if refreshSavedBlacklist then
            refreshSavedBlacklist()
        end
        if refreshPlayerList then
            refreshPlayerList()
        end
                if not roleEnabled and not highlightAllEnabled then
            clearRoleHighlights()
            clearNameGuis()
        end
        if refreshRoleHighlights then
            refreshRoleHighlights()
        end
        if clearScrapHighlights then
            clearScrapHighlights()
        end
        saveBlacklist()
        notify("Settings preset applied", COLORS.accent)
    end)
    end
    createPresetsUI()
end
roleButton.Activated:Connect(function()
    if uiState.hlMasterOn == false then
        return     end
    roleEnabled = not roleEnabled
    updateRole(roleEnabled)
    notifyToggle("Danger only on", "Danger only off", roleEnabled)
    if roleEnabled or highlightAllEnabled then
        refreshRoleHighlights()
    else
        clearRoleHighlights()
        clearNameGuis()
        clearHealthGuis()
        if uiState.refreshHighlightDependents then
            uiState.refreshHighlightDependents()
        end
    end
end)
allButton.Activated:Connect(function()
    if uiState.hlMasterOn == false then
        return     end
    highlightAllEnabled = not highlightAllEnabled
    updateAll(highlightAllEnabled)
    notifyToggle("Highlight All on", "Highlight All off", highlightAllEnabled)
    if highlightAllEnabled then
        refreshRoleHighlights()
    elseif roleEnabled then
        clearHealthGuis()
        refreshRoleHighlights()
    else
        clearHealthGuis()
        clearRoleHighlights()
        clearNameGuis()
        if uiState.refreshHighlightDependents then
            uiState.refreshHighlightDependents()
        end
    end
end)
do
    local saved = { role = true, all = false }
    local function setMaster(on)
        if on == uiState.hlMasterOn then
            return
        end
        uiState.hlMasterOn = on
        uiState.hlMasterUpdate(on)
        if on then
            roleEnabled = saved.role
            highlightAllEnabled = saved.all
                        if not roleEnabled and not highlightAllEnabled then
                roleEnabled = true
            end
            updateRole(roleEnabled)
            updateAll(highlightAllEnabled)
            uiState.hlRepaintPills()
            refreshRoleHighlights()
        else
            saved.role = roleEnabled
            saved.all = highlightAllEnabled
            roleEnabled = false
            highlightAllEnabled = false
            updateRole(false)
            updateAll(false)
            uiState.hlRepaintPills()
            clearRoleHighlights()
            clearNameGuis()
            clearHealthGuis()
            if uiState.refreshHighlightDependents then
                uiState.refreshHighlightDependents()
            end
        end
    end
    function uiState.hlToggleMaster()
        setMaster(not uiState.hlMasterOn)
        notifyToggle("Highlights enabled", "Highlights disabled", uiState.hlMasterOn)
    end
    uiState.hlMasterButton.Activated:Connect(uiState.hlToggleMaster)
        function uiState.hlMasterSync()
        if roleEnabled or highlightAllEnabled then
            uiState.hlMasterOn = true
            uiState.hlMasterUpdate(true)
            uiState.hlRepaintPills()
        end
    end
end
;(function()
    local MIN_SCALE = 0.86     local SHOW_TIME = 0.28
    local HIDE_TIME = 0.2
    local progress = Instance.new("NumberValue")     progress.Value = frame.Visible and 1 or 0
    local shown = frame.Visible
    uiState.uiHidden = not shown
    local shownPosition = frame.Position
        local panelScale = Instance.new("UIScale")
    panelScale.Parent = frame
    local shadowScales = {}
    for _, child in ipairs(gui:GetChildren()) do
        if child.Name:match("^Shadow%d+$") then
            local shadowScale = Instance.new("UIScale")
            shadowScale.Parent = child
            table.insert(shadowScales, shadowScale)
        end
    end
    local originals = {}     local currentTween = nil
    local function collect()
        table.clear(originals)
        local function add(inst, prop)
            local value = inst[prop]
            if value < 1 then
                table.insert(originals, { inst, prop, value })
            end
        end
        local function scan(inst)
            if inst:IsA("GuiObject") then
                add(inst, "BackgroundTransparency")
                if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
                    add(inst, "TextTransparency")
                elseif inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
                    add(inst, "ImageTransparency")
                end
            elseif inst:IsA("UIStroke") then
                add(inst, "Transparency")
            end
        end
        for _, descendant in ipairs(frame:GetDescendants()) do
            scan(descendant)
        end
                for _, child in ipairs(gui:GetChildren()) do
            if child.Name:match("^Shadow%d+$") then
                scan(child)
            end
        end
    end
    local function apply(value)
        local scale = MIN_SCALE + (1 - MIN_SCALE) * value
        panelScale.Scale = scale
        for _, shadowScale in ipairs(shadowScales) do
            shadowScale.Scale = scale
        end
                        frame.Position = UDim2.new(
            shownPosition.X.Scale,
            shownPosition.X.Offset + frame.Size.X.Offset * (1 - scale) / 2,
            shownPosition.Y.Scale,
            shownPosition.Y.Offset + frame.Size.Y.Offset * (1 - scale) / 2
        )
        local fade = 1 - math.clamp(value, 0, 1)
        for _, entry in ipairs(originals) do
            local inst, prop, original = entry[1], entry[2], entry[3]
            pcall(function()
                inst[prop] = original + (1 - original) * fade
            end)
        end
    end
    progress.Changed:Connect(apply)
    local function setShown(state)
        if state == shown then
            return
        end
        shown = state
        uiState.uiHidden = not state
        if uiState.updateBlur then
            uiState.updateBlur(false)
        end
        if currentTween then
            currentTween:Cancel()
        end
        if not state then
                        if progress.Value >= 0.999 then
                shownPosition = frame.Position
                collect()
            end
            pcall(hidePalette)
            if uiState.closeHlWindow then
                uiState.closeHlWindow()
            end
            if uiState.closeAimWindow then
                uiState.closeAimWindow()
            end
        else
            if uiState.setAnimatedBgHidden then
                uiState.setAnimatedBgHidden(false)             end
            frame.Visible = true
            if #originals == 0 then
                collect()
            end
        end
        currentTween = TweenService:Create(
            progress,
            TweenInfo.new(
                state and SHOW_TIME or HIDE_TIME,
                state and Enum.EasingStyle.Back or Enum.EasingStyle.Quad,
                state and Enum.EasingDirection.Out or Enum.EasingDirection.In
            ),
            { Value = state and 1 or 0 }
        )
        local thisTween = currentTween
        thisTween.Completed:Connect(function(playbackState)
            if playbackState == Enum.PlaybackState.Completed and not shown then
                frame.Visible = false
                if uiState.setAnimatedBgHidden then
                    uiState.setAnimatedBgHidden(true)                 end
                                frame.Position = shownPosition
            end
        end)
        thisTween:Play()
    end
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if uiState.capturing then
            return
        end
        if input.KeyCode == uiState.uiKey and not gameProcessed then
            if gui.Parent then
                setShown(not shown)
            end
        end
    end)
end)()
do
    local bindRows = {}
    local function keyName(keyCode)
        if not keyCode then
            return "?"
        end
        local name = keyCode.Name
        return name:gsub("(%l)(%u)", "%1 %2")
    end
    local function refresh()
        uiState.refreshKeyBoxes()
        for field, row in pairs(bindRows) do
            row.button.Text = "[ " .. keyName(uiState[field]) .. " ]"
            row.button.TextColor3 = uiState.capturing == field
                and COLORS.accent or COLORS.muted
        end
    end
    local function addBindRow(field, title, order)
        local row = Instance.new("Frame")
        row.Name = field .. "Row"
        row.LayoutOrder = order
        row.Size = UDim2.new(1, 0, 0, 26)
        row.BackgroundColor3 = COLORS.row
        row.BorderSizePixel = 0
        row.ZIndex = 3
        row.Parent = groups.config
        addCorner(row, 6)
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.58, 0, 1, 0)
        label.Position = UDim2.fromOffset(8, 0)
        label.BackgroundTransparency = 1
        label.FontFace = FontKit.Medium
        label.TextSize = 12
        label.TextColor3 = COLORS.text
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Text = title
        label.ZIndex = 4
        label.Parent = row
        local button = Instance.new("TextButton")
        button.Name = "BindButton"
        button.AnchorPoint = Vector2.new(1, 0.5)
        button.Position = UDim2.new(1, -6, 0.5, 0)
        button.Size = UDim2.new(0, 82, 0, 20)
        button.BackgroundColor3 = COLORS.panel
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.FontFace = FontKit.SemiBold
        button.TextSize = 11
        button.TextColor3 = COLORS.muted
        button.ZIndex = 4
        button.Parent = row
        addCorner(button, 5)
        addStroke(button, 0.4)
        addHover(button)
        addPressEffect(button)
        bindRows[field] = { button = button }
        button.Activated:Connect(function()
            uiState.capturing = field
            button.Text = "[ ... ]"
            button.TextColor3 = COLORS.accent
            notify("Press a key to rebind (" .. title .. ")")
        end)
        uiState.attachTooltip(button, "Click, then press a new key. Esc cancels.")
    end
    addBindRow("uiKey", "Show / Hide UI", 1)
    addBindRow("unlockKey", "Unlock Input", 2)
    function uiState.refreshKeybinds()
        refresh()
    end
    refresh()
end
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if uiState.capturing then
        return
    end
    if input.KeyCode == uiState.uiKey then
                return
    end
        if uiState.matchesBind(input, uiState.aimKey)
        and (input.UserInputType ~= Enum.UserInputType.Keyboard or not gameProcessed)
    then
        toggleLock()
        return
    end
        if input.KeyCode == uiState.unlockKey and not gameProcessed then
        clearSimonBlocks()
        notify("Unlocked Input")
    end
        if uiState.matchesBind(input, uiState.hlKey)
        and (input.UserInputType ~= Enum.UserInputType.Keyboard or not gameProcessed)
        and uiState.hlToggleMaster
    then
        uiState.hlToggleMaster()
        return
    end
        if uiState.matchesBind(input, uiState.ladderKey) and not gameProcessed then
        if uiState.ladderMaster then
            local on = ladderFlickToggle()
            notifyToggle("Auto Ladder Flick on", "Auto Ladder Flick off", on)
        end
    end
        if uiState.matchesBind(input, uiState.spawnKey) and not gameProcessed then
        local on = uiState.spawnModelToggle()
        notifyToggle("Spawn Model on", "Spawn Model off", on)
    end
    if uiState.matchesBind(input, uiState.staminaKey) and not gameProcessed then
        local on = uiState.setInfiniteStamina(not infiniteStaminaEnabled)
        saveBlacklist()
        notifyToggle("Infinite Stamina on", "Infinite Stamina off", on)
    end
    if uiState.matchesBind(input, uiState.ragdollKey) and not gameProcessed then
        local on = uiState.ragdollTimeSet(not uiState.ragdollTimeOn)
        saveBlacklist()
        notifyToggle("Ragdoll settings on", "Ragdoll settings off", on)
    end
    if uiState.matchesBind(input, uiState.featureListKey) and not gameProcessed then
        local on = uiState.setFeatureList(not featureListEnabled)
        saveBlacklist()
        notifyToggle("Active Features List on", "Active Features List off", on)
    end
end)
UserInputService.InputBegan:Connect(function(input)
    if not uiState.capturing then
        return
    end
    local field = uiState.capturing
    uiState.capturing = nil
    uiState.bindCaptureAt = os.clock()
    local bind = nil
    local clear = false
    if input.KeyCode == Enum.KeyCode.Escape then
        bind = nil     elseif uiState.clearableKeys[field]
        and (input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete)
    then
        clear = true     elseif input.KeyCode ~= Enum.KeyCode.Unknown then
        bind = input.KeyCode
    elseif uiState.mouseBindFields[field]
        and (input.UserInputType == Enum.UserInputType.MouseButton2
            or input.UserInputType == Enum.UserInputType.MouseButton3)
    then
        bind = input.UserInputType     end
    if clear then
        uiState[field] = nil
        saveBlacklist()
        notify("Key cleared")
    elseif bind then
        uiState[field] = bind
        saveBlacklist()
        notify("Key rebound")
    end
    if uiState.refreshKeybinds then
        uiState.refreshKeybinds()
    end
end)
;(function()
local function sendPress(x, y, pressed)
    VirtualInputManager:SendMouseButtonEvent(x, y, 0, pressed, game, 0)
end
local function hasShootTool()
    local character = player.Character
    local pistolInHand = false
    if character then
        for _, item in ipairs(character:GetChildren()) do
            if item:IsA("Tool") then
                local name = item.Name:lower()
                if name == "knife" then
                    return true
                elseif name == "pistol" then
                    pistolInHand = true
                end
            end
        end
    end
    if pistolInHand then
        return true
    end
    local backpack = player:FindFirstChildOfClass("Backpack")
    if backpack then
        for _, item in ipairs(backpack:GetChildren()) do
            if item:IsA("Tool") and item.Name:lower() == "pistol" then
                return true
            end
        end
    end
    return false
end
local THREED_DIR_SCALE = 500
local THREED_SEND_HIT_PART = true
local THREED_FIRE_COOLDOWN = 0.1 -- ~10 strzalow/s; spam co klatke gubil strzaly
local threeDLastFire = 0
local threeDLastFireTarget = nil
local function findThreeDEvent(character)
    local tool = character and character:FindFirstChild("Pistol")
    if not (tool and tool:IsA("Tool")) then
        return nil
    end
    local event = tool:FindFirstChild("FireRequest")
    if event and event:IsA("RemoteEvent") then
        return event
    end
    return nil
end
local function equipPistolIfNeeded(character)
    if not character then
        return false
    end
    for _, item in ipairs(character:GetChildren()) do
        if item:IsA("Tool") and item.Name:lower() == "pistol" then
            return false
        end
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local backpack = player:FindFirstChildOfClass("Backpack")
    if not (humanoid and backpack) then
        return false
    end
    for _, item in ipairs(backpack:GetChildren()) do
        if item:IsA("Tool") and item.Name:lower() == "pistol" then
            pcall(function()
                humanoid:EquipTool(item)
            end)
            return true
        end
    end
    return false
end
local function threeDHitPart(targetRoot, camera)
    local character = targetRoot.Parent
    local mode = uiState.aimPart
    if character then
        if mode == "Head" then
            local head = character:FindFirstChild("Head")
            if head and head:IsA("BasePart") then
                return head
            end
        elseif mode == "Upper" then
            local part = character:FindFirstChild("UpperTorso")
                or character:FindFirstChild("Torso")
            if part and part:IsA("BasePart") then
                return part
            end
        elseif mode == "Legs" then
            -- same single leg that aimPartPoint aims at (nearest to camera)
            local bestPart, bestScore
            local camPos = camera and camera.CFrame.Position
            for _, name in ipairs(uiState.aimLegParts) do
                local part = character:FindFirstChild(name)
                if part and part:IsA("BasePart") then
                    local score = camPos and (part.Position - camPos).Magnitude or 0
                    if bestScore == nil or score < bestScore then
                        bestPart, bestScore = part, score
                    end
                end
            end
            if bestPart then
                return bestPart
            end
        end
    end
    return targetRoot
end
-- Buduje argumenty FireRequest (origin, direction, czas, hitPart, hitPosition)
-- dla silenta. Sam nic nie wysyla.
local function buildThreeDShot(camera, targetRoot)
    local point = uiState.aimPartPoint(targetRoot, camera)
    local velocity = targetRoot.AssemblyLinearVelocity
    local lead = velocity * uiState.threeDLeadTime()
    if lead.Magnitude > THREED_MAX_LEAD then
        lead = lead.Unit * THREED_MAX_LEAD
    end
    -- Strzal wychodzi z glowy postaci, a nie z kamery. W trzeciej osobie
    -- kamera jest kilkanascie studow za graczem (czesto za sciana), wiec
    -- serwerowy raycast z origin kamery nie trafial / byl odrzucany.
    local originPart = player.Character
        and (player.Character:FindFirstChild("Head")
            or player.Character:FindFirstChild("HumanoidRootPart"))
    local origin = originPart and originPart.Position or camera.CFrame.Position
    local hitPosition = point + lead
    -- never the exact center: always a bit to the left or right of the aim point
    local toTarget = hitPosition - origin
    local side = toTarget:Cross(Vector3.yAxis)
    if side.Magnitude < 1e-3 then
        side = camera.CFrame.RightVector
    end
    side = side.Unit
    hitPosition = hitPosition + side * uiState.randomSide()
    local direction = (hitPosition - origin).Unit * THREED_DIR_SCALE
    return origin,
        direction,
        workspace:GetServerTimeNow(),
        THREED_SEND_HIT_PART and threeDHitPart(targetRoot, camera) or nil,
        hitPosition
end
-- Wybor celu dla hooka: gracz w kole FOV (najblizszy srodka ekranu), z tymi
-- samymi filtrami co lock. Dziala tez bez aktywnego locka.
local function threeDPickTarget(camera)
    local character = player.Character
    if not character then
        return nil
    end
    -- aktywny lock ma pierwszenstwo (spojnosc z kamera)
    if lockActive and lockedTarget and lockedTarget.Parent and lockedHumanoid
        and lockedHumanoid.Health > 0 and not hasIgnoredHealth(lockedHumanoid)
        and (targetVisibleNow or uiState.aimBehindWall) then
        return lockedTarget
    end
    local viewport = camera.ViewportSize
    local centerX, centerY = viewport.X / 2, viewport.Y / 2
    local radius = uiState.fovRadius
    local hasSelected = selectedPlayer ~= nil
    local visRoot, visDist = nil, math.huge
    local hidRoot, hidDist = nil, math.huge
    for _, otherPlayer in ipairs(uiState.fovPlayers) do
        if hasSelected and otherPlayer ~= selectedPlayer then
            continue
        end
        local otherCharacter = otherPlayer.Character
        local root = otherCharacter
            and otherCharacter:FindFirstChild("HumanoidRootPart")
        if root then
            local screenPoint, onScreen = camera:WorldToViewportPoint(root.Position)
            local dist = math.huge
            if onScreen then
                local dx = screenPoint.X - centerX
                local dy = screenPoint.Y - centerY
                dist = math.sqrt(dx * dx + dy * dy)
            end
            local canPick = hasSelected or (onScreen and dist <= radius)
            if canPick and (hasSelected or dist < math.max(visDist, hidDist)) then
                local humanoid = otherCharacter:FindFirstChildOfClass("Humanoid")
                if humanoid and humanoid.Health > 0
                    and not hasIgnoredHealth(humanoid)
                    and not isBlacklisted(otherPlayer)
                    and not hasForceField(otherCharacter)
                then
                    if canSeeTarget(otherCharacter, character, root) then
                        if hasSelected or dist < visDist then
                            visRoot, visDist = root, dist
                        end
                    elseif hasSelected or dist < hidDist then
                        hidRoot, hidDist = root, dist
                    end
                end
            end
        end
    end
    if visRoot then
        return visRoot
    end
    if hidRoot and (hasSelected or uiState.aimBehindWall) then
        return hidRoot
    end
    return nil
end
-- Hook na FireServer pistoletu: gdy gra sama wysyla FireRequest, podmieniamy
-- argumenty na te z silenta (tak samo jak hook SpectatePovFeed).
local function installThreeDHook()
    if uiState.threeDHooked then
        return true
    end
    if uiState.threeDHookFailed then
        return false
    end
    if type(hookmetamethod) ~= "function"
        or type(getnamecallmethod) ~= "function"
        or type(newcclosure) ~= "function" then
        uiState.threeDHookFailed = true
        return false
    end
    local old
    old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        if uiState.threeDClickEnabled and getnamecallmethod() == "FireServer"
            and not (type(checkcaller) == "function" and checkcaller()) then
            local ok, shot = pcall(function()
                if self.Name ~= "FireRequest" then
                    return nil
                end
                local tool = self.Parent
                local character = player.Character
                if not (tool and character and tool.Name == "Pistol"
                    and tool.Parent == character) then
                    return nil
                end
                local camera = workspace.CurrentCamera
                if not camera then
                    return nil
                end
                local targetRoot = threeDPickTarget(camera)
                if not targetRoot then
                    return nil
                end
                return table.pack(buildThreeDShot(camera, targetRoot))
            end)
            if ok and shot then
                return old(self, table.unpack(shot, 1, shot.n))
            end
        end
        return old(self, ...)
    end))
    uiState.threeDHooked = true
    return true
end
local function fireThreeD(event, camera, targetRoot)
    local now = os.clock()
    if threeDLastFireTarget == targetRoot
        and now - threeDLastFire < THREED_FIRE_COOLDOWN
    then
        return
    end
    threeDLastFire = now
    threeDLastFireTarget = targetRoot
    if installThreeDHook() then
        -- nie wolamy FireRequest sami: klikamy, pistolet wysyla go sam,
        -- a hook podmienia argumenty
        local viewport = camera.ViewportSize
        sendPress(viewport.X / 2, viewport.Y / 2, true)
        sendPress(viewport.X / 2, viewport.Y / 2, false)
        return
    end
    -- fallback gdy executor nie ma hookmetamethod: stary sposob (bezposredni FireServer)
    pcall(function()
        event:FireServer(buildThreeDShot(camera, targetRoot))
    end)
end
local equipRetryAt = 0
local function autoClick()
    local character = player.Character
    local humanoid = lockedHumanoid
        local threeD = uiState.threeDClickEnabled == true
        local shouldShoot = (autoClickEnabled or threeD)
        and lockActive
        and targetVisibleNow
        and lockedTarget ~= nil
        and character ~= nil
        and humanoid ~= nil
        and humanoid.Health > 0
        and not hasIgnoredHealth(humanoid)
    if not shouldShoot then
        uiState.aimShootSince = nil
        return
    end
        local threeDEvent = threeD and findThreeDEvent(character) or nil
    if threeD then
        if not threeDEvent then
            -- pistol lezy w plecaku? Zaloz go, zeby Silent mial z czego strzelac.
            local nowT = os.clock()
            if nowT - equipRetryAt > 0.5 then
                equipRetryAt = nowT
                if equipPistolIfNeeded(character) then
                    threeDEvent = findThreeDEvent(character)
                end
            end
            if not threeDEvent then
                uiState.aimShootSince = nil
                return
            end
        end
    elseif not hasShootTool() then
        uiState.aimShootSince = nil
        return
    end
        local targetCharacter = lockedTarget.Parent
    if not targetCharacter
        or not canSeeTarget(targetCharacter, character, lockedTarget)
    then
        uiState.aimShootSince = nil
        return
    end
    local camera = workspace.CurrentCamera
    if not camera then
        uiState.aimShootSince = nil
        return
    end
            if uiState.aimOnTarget == false then
        uiState.aimShootSince = nil
        return
    end
            if uiState.aimShootDelay > 0 then
        local now = os.clock()
        if uiState.aimShootSince == nil or uiState.aimShootTarget ~= lockedTarget then
            uiState.aimShootSince = now
            uiState.aimShootTarget = lockedTarget
        end
        if (now - uiState.aimShootSince) * 1000 < uiState.aimShootDelay then
            return
        end
    else
        uiState.aimShootSince = nil
    end
    local viewport = camera.ViewportSize
    if threeD then
        fireThreeD(threeDEvent, camera, lockedTarget)
        return
    end
    local x, y = viewport.X / 2, viewport.Y / 2
    sendPress(x, y, true)
    sendPress(x, y, false)
end
RunService:UnbindFromRenderStep("DUELS_AutoShoot")
RunService:BindToRenderStep(
    "DUELS_AutoShoot",
    Enum.RenderPriority.Camera.Value + 11,
    autoClick
)
end)()
;(function()
local active = true
local heartsEnabled = true
local lifeGuis = {}    local connections = {}
local livesWatched = {}
local refreshHearts
local function bindLivesValue(targetPlayer)
    local value = targetPlayer:FindFirstChild("Lives")
    if not value then
        local leaderstats = targetPlayer:FindFirstChild("leaderstats")
        if leaderstats then
            value = leaderstats:FindFirstChild("Lives")
        end
    end
    if not (value and value:IsA("ValueBase")) then
        return
    end
    if livesWatched[targetPlayer] == value then
        return
    end
    livesWatched[targetPlayer] = value
    table.insert(connections, value.Changed:Connect(function()
        if active and refreshHearts then
            refreshHearts(targetPlayer)
        end
    end))
        if active and refreshHearts then
        refreshHearts(targetPlayer)
    end
end
local function watchHumanoid(targetPlayer, humanoid)
    humanoid.Died:Connect(function()
        if not active then
            return
        end
        if refreshHearts then
            refreshHearts(targetPlayer)
        end
    end)
end
local function watchPlayer(targetPlayer)
    bindLivesValue(targetPlayer)
    table.insert(connections, targetPlayer.ChildAdded:Connect(function(child)
        if child.Name == "Lives" or child.Name == "leaderstats" then
            bindLivesValue(targetPlayer)
        end
    end))
    table.insert(
        connections,
        targetPlayer:GetAttributeChangedSignal("Lives"):Connect(function()
            if active and refreshHearts then
                refreshHearts(targetPlayer)
            end
        end)
    )
    local function onCharacter(character)
        local humanoid = character:WaitForChild("Humanoid", 10)
        if humanoid and active then
            watchHumanoid(targetPlayer, humanoid)
        end
        task.spawn(function()
            character:WaitForChild("HumanoidRootPart", 10)
            if refreshHearts then
                refreshHearts(targetPlayer)
            end
        end)
    end
    table.insert(connections, targetPlayer.CharacterAdded:Connect(function(character)
        task.spawn(onCharacter, character)
    end))
    if targetPlayer.Character then
        task.spawn(onCharacter, targetPlayer.Character)
    end
end
for _, existing in ipairs(Players:GetPlayers()) do
    watchPlayer(existing)
end
table.insert(connections, Players.PlayerAdded:Connect(watchPlayer))
local function destroyLifeGui(targetPlayer)
    local data = lifeGuis[targetPlayer]
    if data then
        data.gui:Destroy()
        lifeGuis[targetPlayer] = nil
    end
    livesWatched[targetPlayer] = nil
end
local function clearLifeGuis()
    for targetPlayer in pairs(lifeGuis) do
        destroyLifeGui(targetPlayer)
    end
end
table.insert(connections, Players.PlayerRemoving:Connect(destroyLifeGui))
local function createLifeGui(targetPlayer)
    local slot = uiState.tag.slot(targetPlayer, "Lives", 3)
    local text = Instance.new("TextLabel")
    text.Name = "Text"
    text.AutomaticSize = Enum.AutomaticSize.XY
    text.Size = UDim2.fromOffset(0, 0)
    text.FontFace = FontKit.SemiBold
    text.TextSize = 11
    text.TextColor3 = Color3.fromRGB(255, 130, 130)
    text.TextStrokeColor3 = Color3.new(0, 0, 0)
    text.TextStrokeTransparency = 0.3
    text.TextXAlignment = Enum.TextXAlignment.Center
    text.Text = "Lives: 0"
    text.Parent = slot.frame
    uiState.tag.styleChip(text, 5, 0)
    local data = { gui = slot, text = text, last = nil }
    lifeGuis[targetPlayer] = data
    return data
end
refreshHearts = function(targetPlayer)
    local character = targetPlayer ~= player and targetPlayer.Character
    local humanoid = character
        and character:FindFirstChildOfClass("Humanoid")
    local head = character and (
        character:FindFirstChild("Head")
        or character:FindFirstChild("HumanoidRootPart")
    )
    local lives = uiState.readPlayerNumber(targetPlayer, "Lives")
    local count = lives and math.floor(lives) or 0
    local label = "Lives: " .. tostring(count)
    if active and heartsEnabled
        and humanoid and head
        and humanoid.Health > 0
        and nameGuis[targetPlayer] ~= nil         and not isBlacklisted(targetPlayer)
        and not hasIgnoredHealth(humanoid)
    then
        local data = lifeGuis[targetPlayer] or createLifeGui(targetPlayer)
        data.gui.Adornee = head
        if data.last ~= label then
            data.text.Text = label
            data.text.TextColor3 = uiState.livesColor(count)
            data.last = label
        end
    else
        destroyLifeGui(targetPlayer)
    end
end
local function refreshAllHearts()
    for _, targetPlayer in ipairs(Players:GetPlayers()) do
        refreshHearts(targetPlayer)
    end
end
function uiState.heartsSet(state)
    heartsEnabled = state and true or false
    if uiState.heartsUpdate then
        uiState.heartsUpdate(heartsEnabled)
    end
    if heartsEnabled then
        refreshAllHearts()
    else
        clearLifeGuis()
    end
    return heartsEnabled
end
function uiState.heartsGet()
    return heartsEnabled
end
function uiState.heartsToggle()
    return uiState.heartsSet(not heartsEnabled)
end
uiState.refreshHeartsForAll = refreshAllHearts
function uiState.heartsUnload()
    active = false
    heartsEnabled = false
    clearLifeGuis()
    for _, connection in ipairs(connections) do
        connection:Disconnect()
    end
    table.clear(connections)
    table.clear(livesWatched)
end
uiState.heartsButton.Activated:Connect(function()
    local on = uiState.heartsToggle()
    notifyToggle("Hearts on", "Hearts off", on)
end)
refreshAllHearts()
end)()
; (function()
    local linesEnabled = false
    local active = true
        local lines = {}
    local linesFolder = nil
    local localAttachment = nil
    local function getLinesFolder()
        if not linesFolder or not linesFolder.Parent then
            linesFolder = Instance.new("Folder")
            linesFolder.Name = "SJN7ShowLines"
            linesFolder.Parent = workspace
        end
        return linesFolder
    end
            local function getPlayerFromAdornee(adornee)
        local current = adornee
        while current and current ~= workspace do
            if current:IsA("Model") then
                local owner = Players:GetPlayerFromCharacter(current)
                if owner then
                    return owner
                end
            end
            current = current.Parent
        end
        return nil
    end
        local function getHighlightColor(targetPlayer)
        for adornee, highlight in pairs(roleHighlights) do
            if adornee and adornee.Parent
                and getPlayerFromAdornee(adornee) == targetPlayer
            then
                return highlight.FillColor
            end
        end
        return nil
    end
                    local LINE_SAT_BOOST = 1.35
    local function vibrantColor(color)
        local r, g, b = color.R, color.G, color.B
        local avg = (r + g + b) / 3
        return Color3.new(
            math.clamp(avg + (r - avg) * LINE_SAT_BOOST, 0, 1),
            math.clamp(avg + (g - avg) * LINE_SAT_BOOST, 0, 1),
            math.clamp(avg + (b - avg) * LINE_SAT_BOOST, 0, 1)
        )
    end
    local function newAttachment(name, root)
        local att = Instance.new("Attachment")
        att.Name = name
        att.Position = Vector3.new(0, 1, 0)         att.Parent = root
        return att
    end
    local function ensureLocalAttachment(root)
        if localAttachment and localAttachment.Parent == root then
            return localAttachment
        end
        if localAttachment then
            pcall(function() localAttachment:Destroy() end)
        end
        localAttachment = newAttachment("ShowLinesOrigin", root)
        return localAttachment
    end
    local function ensureTargetAttachment(data, root)
        if data.attachment and data.attachment.Parent == root then
            return data.attachment
        end
        if data.attachment then
            pcall(function() data.attachment:Destroy() end)
        end
        data.attachment = newAttachment("ShowLinesTarget", root)
        return data.attachment
    end
    local function destroyLine(targetPlayer)
        local data = lines[targetPlayer]
        if data then
            if data.beam then
                pcall(function() data.beam:Destroy() end)
            end
            if data.attachment then
                pcall(function() data.attachment:Destroy() end)
            end
            lines[targetPlayer] = nil
        end
    end
    local function clearLines()
        for targetPlayer in pairs(lines) do
            destroyLine(targetPlayer)
        end
        if localAttachment then
            pcall(function() localAttachment:Destroy() end)
            localAttachment = nil
        end
        if linesFolder then
            pcall(function() linesFolder:Destroy() end)
            linesFolder = nil
        end
    end
    local function updateLines()
        local character = player.Character
        local myRoot = character and character:FindFirstChild("HumanoidRootPart")
        if not linesEnabled or not myRoot then
            clearLines()
            return
        end
        local origin = ensureLocalAttachment(myRoot)
                local wanted = {}
        for _, otherPlayer in ipairs(Players:GetPlayers()) do
            if otherPlayer ~= player and not isBlacklisted(otherPlayer) then
                local otherCharacter = otherPlayer.Character
                local root = otherCharacter
                    and otherCharacter:FindFirstChild("HumanoidRootPart")
                local humanoid = otherCharacter
                    and otherCharacter:FindFirstChildOfClass("Humanoid")
                local color = getHighlightColor(otherPlayer)
                if color and root and humanoid and humanoid.Health > 0
                    and not hasIgnoredHealth(humanoid)
                then
                    wanted[otherPlayer] = { color = color, root = root }
                end
            end
        end
                for targetPlayer in pairs(lines) do
            if not wanted[targetPlayer] then
                destroyLine(targetPlayer)
            end
        end
                for targetPlayer, info in pairs(wanted) do
            local data = lines[targetPlayer]
            if not data then
                local targetAtt = newAttachment("ShowLinesTarget", info.root)
                local beam = Instance.new("Beam")
                beam.Name = "ShowLine_" .. targetPlayer.Name
                beam.Attachment0 = origin
                beam.Attachment1 = targetAtt
                beam.FaceCamera = true
                beam.Width0 = 0.09
                beam.Width1 = 0.09
                beam.LightEmission = 0                 beam.LightInfluence = 0
                beam.Parent = getLinesFolder()
                data = { beam = beam, attachment = targetAtt, color = nil }
                lines[targetPlayer] = data
            else
                data.beam.Attachment0 = origin
                data.beam.Attachment1 = ensureTargetAttachment(data, info.root)
            end
                                    if data.color ~= info.color then
                data.color = info.color
                data.beam.Color = ColorSequence.new(vibrantColor(info.color))
            end
        end
    end
            local function refreshLines()
        if not active or not linesEnabled then
            return
        end
        updateLines()
    end
    uiState.refreshLinesForAll = refreshLines
            function uiState.refreshHighlightDependents()
        if uiState.healthRefreshAll then
            uiState.healthRefreshAll()
        end
        if uiState.refreshHeartsForAll then
            uiState.refreshHeartsForAll()
        end
        if uiState.refreshLinesForAll then
            uiState.refreshLinesForAll()
        end
    end
    function uiState.linesSet(state)
        linesEnabled = state and true or false
        if uiState.linesUpdate then
            uiState.linesUpdate(linesEnabled)
        end
        if linesEnabled then
            refreshLines()
        else
            clearLines()
        end
        return linesEnabled
    end
    function uiState.linesGet()
        return linesEnabled
    end
    function uiState.linesToggle()
        return uiState.linesSet(not linesEnabled)
    end
    local lineConnections = {}
    local function watchLinePlayer(targetPlayer)
        if targetPlayer == player then
            return
        end
        table.insert(lineConnections, targetPlayer.CharacterAdded:Connect(function()
            task.defer(refreshLines)
        end))
        table.insert(lineConnections, targetPlayer.CharacterRemoving:Connect(function()
            task.defer(refreshLines)
        end))
    end
    for _, otherPlayer in ipairs(Players:GetPlayers()) do
        watchLinePlayer(otherPlayer)
    end
    table.insert(lineConnections, Players.PlayerAdded:Connect(function(otherPlayer)
        watchLinePlayer(otherPlayer)
        task.defer(refreshLines)
    end))
    table.insert(lineConnections, Players.PlayerRemoving:Connect(function()
        task.defer(refreshLines)
    end))
        table.insert(lineConnections, player.CharacterAdded:Connect(function()
        task.defer(refreshLines)
    end))
    table.insert(lineConnections, player.CharacterRemoving:Connect(function()
        task.defer(refreshLines)
    end))
    function uiState.linesUnload()
        active = false
        linesEnabled = false
        clearLines()
        for _, connection in ipairs(lineConnections) do
            connection:Disconnect()
        end
        table.clear(lineConnections)
    end
    uiState.linesButton.Activated:Connect(function()
        local on = uiState.linesToggle()
        notifyToggle("3D Lines on", "3D Lines off", on)
    end)
end)()
; (function()
    local inFinishZone = false
    local simonWasOnBeforeZone = false     local rootConn = nil
    local tracking = false                 local active = true
    local connections = {}
                local function wantTracking()
        return active and (minesEnabled or inFinishZone)
    end
    local function getFinishPart()
        local arena = workspace:FindFirstChild("MinefieldArena")
        if not arena then
            return nil
        end
        local part = arena:FindFirstChild("FinishFloor")
        if part and (part:IsA("BasePart") or part:IsA("Model")) then
            return part
        end
        return nil
    end
    local function isInFinishZone(position)
        local part = getFinishPart()
        if not part or not position then
            return false
        end
        local cf, size
        if part:IsA("BasePart") then
            cf, size = part.CFrame, part.Size
        else
            local ok, bboxCf, bboxSize = pcall(function()
                return part:GetBoundingBox()
            end)
            if not ok or not bboxCf then
                return false
            end
            cf, size = bboxCf, bboxSize
        end
                        local localPos = cf:Inverse() * position
        return math.abs(localPos.X) <= size.X / 2
            and math.abs(localPos.Z) <= size.Z / 2
    end
        local syncTracking
            local function checkZone(forceOutside)
        if not active or not wantTracking() then
            return
        end
        local character = player.Character
        local root = character
            and character:FindFirstChild("HumanoidRootPart")
        local inside = forceOutside and false
            or isInFinishZone(root and root.Position)
        if inside == inFinishZone then
            return
        end
        inFinishZone = inside
        if inside then
                        simonWasOnBeforeZone = simonEnabled
            if simonEnabled then
                simonEnabled = false
                updateSimon(false)
                clearSimonBlocks()
                clearSeatBarrier()
                uiState.lastSimonText = nil
            end
            if minesEnabled then
                minesEnabled = false
                updateMines(false)
                clearMineZones()
            end
            notify("Finish reached: Auto Simon + Mine field ESP off",
                Color3.fromRGB(255, 180, 80))
        else
                                    if simonWasOnBeforeZone and not simonEnabled then
                simonEnabled = true
                updateSimon(true)
                if uiState.simonRefresh then
                    uiState.simonRefresh()
                end
                notify("Auto Simon back on", Color3.fromRGB(80, 220, 120))
            end
            simonWasOnBeforeZone = false
        end
                syncTracking()
    end
    local function detachRoot()
        if rootConn then
            rootConn:Disconnect()
            rootConn = nil
        end
    end
            syncTracking = function()
        if not active then
            return
        end
        local want = wantTracking()
        if want == tracking then
            return
        end
        tracking = want
        if not want then
            detachRoot()
            return
        end
        local character = player.Character
        if not character then
            return
        end
        task.spawn(function()
            local root = character:WaitForChild("HumanoidRootPart", 10)
            if not root or not active or not tracking then
                return
            end
            detachRoot()
            rootConn = root:GetPropertyChangedSignal("Position"):Connect(checkZone)
            checkZone()         end)
    end
        uiState.finishZoneSync = syncTracking
    table.insert(connections, player.CharacterAdded:Connect(function()
        inFinishZone = false
        simonWasOnBeforeZone = false
        tracking = false         syncTracking()
    end))
    table.insert(connections, player.CharacterRemoving:Connect(function()
                checkZone(true)
        tracking = false
        syncTracking()
        detachRoot()
    end))
        table.insert(connections, workspace.DescendantAdded:Connect(function(inst)
        if inst.Name == "FinishFloor" or inst.Name == "MinefieldArena" then
            task.defer(checkZone)
        end
    end))
        syncTracking()
    function uiState.finishZoneUnload()
        active = false
        tracking = false
        detachRoot()
        for _, connection in ipairs(connections) do
            connection:Disconnect()
        end
        table.clear(connections)
    end
end)()
;(function()
    local function sameColor(a, b)
        return math.abs(a.R - b.R) < 0.004
            and math.abs(a.G - b.G) < 0.004
            and math.abs(a.B - b.B) < 0.004
    end
    -- idempotentne: rzedy juz splaszczone maja BackgroundTransparency = 1 i sa pomijane
    function uiState.flattenGroupRows()
    for _, content in ipairs(gui:GetDescendants()) do
        if content.Name == "GroupContent" and content:IsA("Frame") then
            for _, child in ipairs(content:GetChildren()) do
                if child:IsA("GuiObject")
                    and child.BackgroundTransparency < 1
                    and sameColor(child.BackgroundColor3, COLORS.row)
                then
                    child.BackgroundTransparency = 1
                    child:SetAttribute("Flat", true)
                    local hasList = false
                    for _, extra in ipairs(child:GetChildren()) do
                        if extra:IsA("UIGradient") or extra:IsA("UIStroke") then
                            extra:Destroy()
                        elseif extra:IsA("UIListLayout") then
                            hasList = true                         end
                    end
                                                                                                    if not hasList then
                        local tint = Instance.new("Frame")
                        tint.Name = "RowTint"
                        tint.Size = UDim2.fromScale(1, 1)
                        tint.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                        tint.BackgroundTransparency = 0
                        tint.BorderSizePixel = 0
                        tint.Active = false
                        tint.ZIndex = child.ZIndex
                        tint:SetAttribute("NoTheme", true)
                        tint.Parent = child
                        local tintCorner = Instance.new("UICorner")
                        tintCorner.CornerRadius = UDim.new(0, math.floor(6 * uiState.cornerScale + 0.5))
                        tintCorner.Parent = tint
                        local tintFade = Instance.new("UIGradient")
                        tintFade.Rotation = 90
                        tintFade.Transparency = NumberSequence.new({
                            NumberSequenceKeypoint.new(0, 0.82),
                            NumberSequenceKeypoint.new(1, 0.7),
                        })
                        tintFade.Parent = tint
                    end
                end
            end
        end
    end
    end
    uiState.flattenGroupRows()
end)()
do
    local ProximityPromptService = game:GetService("ProximityPromptService")
    local TARGET_TEXT = "pick up"
    local RETRIGGER_DELAY = 0.25
    local shown = {}
    local lastFired = setmetatable({}, { __mode = "k" })
    local shownConn, hiddenConn, loopConn = nil, nil, nil

    local function matches(prompt)
        local text = prompt.ActionText
        if type(text) ~= "string" then
            return false
        end
        return text:lower():match("^%s*(.-)%s*$") == TARGET_TEXT
    end
    local function trigger(prompt)
        if fireproximityprompt then
            fireproximityprompt(prompt)
        else
            prompt:InputHoldBegin()
            task.wait(prompt.HoldDuration)
            prompt:InputHoldEnd()
        end
    end
    local function step()
        local now = os.clock()
        for prompt in pairs(shown) do
            if not prompt.Parent then
                shown[prompt] = nil
            elseif prompt.Enabled and matches(prompt)
                and now - (lastFired[prompt] or 0) >= RETRIGGER_DELAY then
                lastFired[prompt] = now
                task.spawn(pcall, trigger, prompt)
            end
        end
    end
    function uiState.autoPromptSet(state)
        state = state and true or false
        uiState.autoPrompt = state
        if state and not loopConn then
            shownConn = ProximityPromptService.PromptShown:Connect(function(prompt)
                shown[prompt] = true
            end)
            hiddenConn = ProximityPromptService.PromptHidden:Connect(function(prompt)
                shown[prompt] = nil
            end)
            loopConn = RunService.Heartbeat:Connect(step)
        elseif not state and loopConn then
            uiState.autoPromptUnload()
        end
        if uiState.autoPromptUpdate then
            uiState.autoPromptUpdate(state)
        end
        return state
    end
    function uiState.autoPromptUnload()
        if shownConn then shownConn:Disconnect() shownConn = nil end
        if hiddenConn then hiddenConn:Disconnect() hiddenConn = nil end
        if loopConn then loopConn:Disconnect() loopConn = nil end
        shown = {}
    end
    uiState.autoPromptButton.Activated:Connect(function()
        local on = uiState.autoPromptSet(not uiState.autoPrompt)
        saveBlacklist()
        notifyToggle("Auto Pick Ups on", "Auto Pick Ups off", on)
    end)
    uiState.autoPromptSet(uiState.autoPrompt)
end

do
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local COOLDOWN = 0.7
    local wheel = nil
    local inputConn = nil
    local charConn = nil
    local lastAt = -10
    local token = 0
    local function loadWheel()
        if wheel then
            return wheel
        end
        local folder = ReplicatedStorage:FindFirstChild("EmoteWheel")
        local module = folder and folder:FindFirstChild("Wheel")
        if not module then
            return nil
        end
        local ok, result = pcall(require, module)
        if ok and type(result) == "table" then
            wheel = result
        end
        return wheel
    end
    local remoteCache = {}
    local setIdentity = setthreadidentity or set_thread_identity or setidentity
        or setthreadcontext or (syn and syn.set_thread_identity)
    local function elevate()
        if setIdentity then
            pcall(setIdentity, 8)
        end
    end
    local function getRemote(name)
        local cached = remoteCache[name]
        if cached and cached.Parent then
            return cached
        end
        local folder = ReplicatedStorage:FindFirstChild("Customization")
        local remote = folder and folder:FindFirstChild(name)
        if not remote then
            remote = ReplicatedStorage:FindFirstChild(name, true)
        end
        remoteCache[name] = remote
        return remote
    end
    local function duelBlocked()
        return workspace:GetAttribute("ObbyDuelActive") == true
            and workspace:GetAttribute("ObbyDuelDone") ~= true
            and player:GetAttribute("Duelist") == true
    end
    local function stopEmote()
        token += 1
        local stop = getRemote("StopEmote")
        if stop then
            stop:FireServer()
        end
    end
    local function playEmote(emoteId)
        local play = getRemote("PlayEmote")
        if not play then
            pcall(uiState.notify, "Free Emote Wheel: PlayEmote remote not found", Color3.fromRGB(255, 90, 90))
            return
        end
        if player:GetAttribute("Emoting") == true then
            local stop = getRemote("StopEmote")
            if stop then
                stop:FireServer()
            end
        end
        token += 1
        local myToken = token
        local delay = math.max(0, COOLDOWN - (os.clock() - lastAt))
        task.delay(delay, function()
            if token ~= myToken or not uiState.emoteWheel then
                return
            end
            lastAt = os.clock()
            play:FireServer(emoteId)
        end)
    end
    local function onEmoteChosen(emoteId)
        elevate()
        if emoteId == nil then
            return
        elseif emoteId == "" then
            stopEmote()
        else
            playEmote(emoteId)
        end
    end
    local function onInput(input, gameProcessed)
        if uiState.capturing or os.clock() - (uiState.bindCaptureAt or -10) < 0.2 then
            return
        end
        if not uiState.matchesBind(input, uiState.emoteKey) then
            return
        end
        if input.UserInputType == Enum.UserInputType.Keyboard and gameProcessed then
            return
        end
        local w = loadWheel()
        if not w then
            pcall(uiState.notify, "Free Emote Wheel: game wheel module not found", Color3.fromRGB(255, 90, 90))
            return
        end
        if w.IsOpen() then
            w.Hide()
            return
        end
        if duelBlocked() or player:GetAttribute("IsEliminated") then
            return
        end
        w.Show(onEmoteChosen)
    end
    local function onCharacter()
        token += 1
        if wheel and wheel.IsOpen() then
            wheel.Hide()
        end
    end
    function uiState.emoteWheelSet(state)
        state = state and true or false
        uiState.emoteWheel = state
        if state then
            if not inputConn then
                inputConn = UserInputService.InputBegan:Connect(onInput)
            end
            if not charConn then
                charConn = player.CharacterAdded:Connect(onCharacter)
            end
        else
            if inputConn then
                inputConn:Disconnect()
                inputConn = nil
            end
            if charConn then
                charConn:Disconnect()
                charConn = nil
            end
            token += 1
        end
        if uiState.emoteWheelUpdate then
            local ok = pcall(uiState.emoteWheelUpdate, state)
            if not ok then
                pcall(uiState.emoteWheelUpdate, state, true)
            end
        end
        if not state and wheel then
            task.defer(function()
                pcall(function()
                    if wheel.IsOpen() then
                        wheel.Hide()
                    end
                end)
            end)
        end
        return state
    end
    function uiState.emoteWheelUnload()
        uiState.emoteWheelSet(false)
    end
    uiState.emoteWheelButton.Activated:Connect(function()
        local on = uiState.emoteWheelSet(not uiState.emoteWheel)
        saveBlacklist()
        notifyToggle("Free Emote Wheel on", "Free Emote Wheel off", on)
    end)
    uiState.emoteWheelSet(uiState.emoteWheel == true)
end


-- Warden Announce: tekst na ekranie (argument 3), gdy argument 2 == true
do
    if uiState.wardenText == nil then
        uiState.wardenText = wardenTextEnabled
    end

    local label = Instance.new("TextLabel")
    label.Name = "WardenAnnounceText"
    label.AnchorPoint = Vector2.new(0.5, 0.5)
    label.Position = UDim2.fromScale(0.5, 0.26)
    label.Size = UDim2.fromOffset(0, 0)
    label.AutomaticSize = Enum.AutomaticSize.XY
    label.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    label.BackgroundTransparency = 0.45
    label.BorderSizePixel = 0
    label.FontFace = FontKit.Bold
    label.TextSize = 54
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    label.TextStrokeTransparency = 0.4
    label.TextWrapped = true
    label.Text = ""
    label.Visible = false
    label.ZIndex = 50
    label.Parent = gui
    local labelPad = Instance.new("UIPadding")
    labelPad.PaddingTop = UDim.new(0, 10)
    labelPad.PaddingBottom = UDim.new(0, 10)
    labelPad.PaddingLeft = UDim.new(0, 22)
    labelPad.PaddingRight = UDim.new(0, 22)
    labelPad.Parent = label
    local labelCorner = Instance.new("UICorner")
    labelCorner.CornerRadius = UDim.new(0, 10)
    labelCorner.Parent = label
    local labelLimit = Instance.new("UISizeConstraint")
    labelLimit.MaxSize = Vector2.new(1000, 400)
    labelLimit.Parent = label

    local button, update = createToggle(
        "Simon Text", 24, uiState.wardenText, uiState.combatGroups.main,
        "Shows the Warden announcement text on screen, just above the center."
    )

    local DISPLAY_TIME = 6
    local token = 0
    local conn = nil
    local waiting = false

    local function show(text)
        token = token + 1
        local mine = token
        label.Text = string.upper(text)
        label.Visible = true
        task.delay(DISPLAY_TIME, function()
            if token == mine then
                label.Visible = false
            end
        end)
    end

    local function onAnnounce(arg1, arg2, arg3)
        if not uiState.wardenText then
            return
        end
        if arg2 == true and type(arg3) == "string" and arg3:match("%S") then
            show(arg3)
        end
    end

    local function connect()
        if conn or waiting then
            return
        end
        waiting = true
        task.spawn(function()
            local ok, remote = pcall(function()
                return game:GetService("ReplicatedStorage")
                    :WaitForChild("Remotes", 10)
                    :WaitForChild("Simon", 10)
                    :WaitForChild("WardenAnnounce", 10)
            end)
            waiting = false
            if ok and remote and not conn and uiState.wardenText then
                conn = remote.OnClientEvent:Connect(onAnnounce)
            elseif not ok or not remote then
            end
        end)
    end

    local function disconnect()
        if conn then
            conn:Disconnect()
            conn = nil
        end
        token = token + 1
        label.Visible = false
    end

    function uiState.wardenTextSet(state)
        state = state and true or false
        uiState.wardenText = state
        if state then
            connect()
        else
            disconnect()
        end
        update(state)
        return state
    end

    -- "Fake Announcement": powiadomienie TYLKO gdy arg2 == false (niezalezne od toggla Warden Text)
    local fakeConn = nil
    task.spawn(function()
        local ok, remote = pcall(function()
            return game:GetService("ReplicatedStorage")
                :WaitForChild("Remotes", 10)
                :WaitForChild("Simon", 10)
                :WaitForChild("WardenAnnounce", 10)
        end)
        if ok and remote then
            fakeConn = remote.OnClientEvent:Connect(function(arg1, arg2, arg3)
                if simonEnabled and arg2 == false then
                    notify("Fake Announcement", Color3.fromRGB(255, 85, 85))
                end
            end)
        end
    end)

    function uiState.wardenTextUnload()
        disconnect()
        if fakeConn then
            fakeConn:Disconnect()
            fakeConn = nil
        end
        label:Destroy()
    end

    button.Activated:Connect(function()
        local on = uiState.wardenTextSet(not uiState.wardenText)
        saveBlacklist()
        notifyToggle("Simon Text on", "Simon Text off", on)
    end)
    uiState.wardenTextSet(uiState.wardenText)
end

-- Push Cooldowns: licznik 30s nad glowa gracza po uzyciu Push
-- Czas ostatniego uzycia bierzemy z atrybutu Player._LastPushAt (czas Unix, tak samo jak BombFuseEnd).
-- (korzysta ze wspolnego stosu tagow uiState.tag, wiec nie nachodzi na Name / Health / Lives / Inventory)
do
    local COOLDOWN = 30
    local REFRESH_INTERVAL = 1
    local PUSH_COLOR = Color3.fromRGB(220, 80, 80)

    local on = false
    local perPlayer = {}
    local conns = {}
    local loopToken = 0

    local function removeSlot(data)
        if data.slot then
            pcall(function()
                data.slot:Destroy()
            end)
            data.slot = nil
            data.label = nil
        end
    end

    -- _LastPushAt to czas Unix; GetServerTimeNow jest z nim zgodny.
    -- Gdyby roznica wygladala nierealnie, probujemy os.time() (jak przy Bomb Timer).
    local function remainingFor(target)
        local lastPush = target:GetAttribute("_LastPushAt")
        if type(lastPush) ~= "number" then
            return nil
        end
        local maxRemaining = COOLDOWN + 5
        local r = lastPush + COOLDOWN - workspace:GetServerTimeNow()
        if r > maxRemaining or r < -5 then
            local alt = lastPush + COOLDOWN - os.time()
            if alt <= maxRemaining and alt >= -5 then
                r = alt
            end
        end
        return r
    end

    local function render(target)
        local data = perPlayer[target]
        if not data then
            return
        end
        local remaining = remainingFor(target)
        if not remaining or remaining <= 0 then
            removeSlot(data)
            return
        end
        local character = target.Character
        local head = character and character:FindFirstChild("Head")
        if not head then
            removeSlot(data)
            return
        end
        if not data.slot or not data.slot.frame.Parent then
            data.slot = uiState.tag.slot(target, "PushCd", 0)
            local label = Instance.new("TextLabel")
            label.Name = "PushCd"
            label.AutomaticSize = Enum.AutomaticSize.XY
            label.Size = UDim2.fromOffset(0, 0)
            label.FontFace = FontKit.SemiBold
            label.TextSize = 12
            label.TextColor3 = PUSH_COLOR
            label.TextStrokeColor3 = Color3.new(0, 0, 0)
            label.TextStrokeTransparency = 0.3
            label.TextXAlignment = Enum.TextXAlignment.Center
            label.Text = ""
            label.Parent = data.slot.frame
            uiState.tag.styleChip(label, 5, 1)
            data.label = label
        end
        data.slot.Adornee = head
        data.label.Text = "PUSH: " .. math.ceil(remaining) .. "s"
    end

    local function setupPlayer(target)
        if perPlayer[target] then
            return
        end
        local data = {}
        perPlayer[target] = data
        data.charConn = target.CharacterAdded:Connect(function()
            removeSlot(data)
        end)
    end

    local function dropPlayer(target)
        local data = perPlayer[target]
        if not data then
            return
        end
        if data.charConn then
            data.charConn:Disconnect()
        end
        removeSlot(data)
        perPlayer[target] = nil
    end

    local function enable()
        if on then
            return
        end
        on = true
        for _, target in ipairs(Players:GetPlayers()) do
            setupPlayer(target)
        end
        table.insert(conns, Players.PlayerAdded:Connect(setupPlayer))
        table.insert(conns, Players.PlayerRemoving:Connect(dropPlayer))
        loopToken = loopToken + 1
        local mine = loopToken
        task.spawn(function()
            while on and loopToken == mine do
                for target in pairs(perPlayer) do
                    render(target)
                end
                task.wait(REFRESH_INTERVAL)
            end
        end)
    end

    local function disable()
        on = false
        loopToken = loopToken + 1
        for _, conn in ipairs(conns) do
            conn:Disconnect()
        end
        conns = {}
        for target in pairs(perPlayer) do
            dropPlayer(target)
        end
    end

    local button, update = createToggle(
        "Push Cooldowns", 20, uiState.pushCd or false, uiState.visualsGroups.players,
        "Shows a 30s Push cooldown timer above players who just pushed (stacks with name / health labels)."
    )
    function uiState.pushCdSet(state)
        uiState.pushCd = state and true or false
        update(uiState.pushCd)
        if uiState.pushCd then
            enable()
        else
            disable()
        end
        return uiState.pushCd
    end
    function uiState.pushCdUnload()
        uiState.pushCd = false
        disable()
    end
    button.Activated:Connect(function()
        local state = uiState.pushCdSet(not uiState.pushCd)
        saveBlacklist()
        notifyToggle("Push Cooldowns on", "Push Cooldowns off", state)
    end)
    -- toggle powstaje po glownym przejsciu stylizujacym grupy: splaszcz go tak samo jak reszte
    if uiState.flattenGroupRows then
        uiState.flattenGroupRows()
    end
    uiState.pushCdSet(uiState.pushCd)
end
;(function()
    local saved = uiState.hlShowSaved or {}
    uiState.hlShow = {}
    for key, value in pairs(saved) do
        uiState.hlShow[key] = value
    end
    local pending = false
    local function scheduleSave()
        if pending then
            return
        end
        pending = true
        task.delay(0.3, function()
            pending = false
            saveBlacklist()
        end)
    end
    local setters = {
        hearts = uiState.heartsSet,
        lines = uiState.linesSet,
        rank = uiState.rankSet,
        wins = uiState.winsSet,
        device = uiState.deviceSet,
        age = uiState.ageSet,
        cell = uiState.cellSet,
    }
    for key, setter in pairs(setters) do
        local value = saved[key]
        if value ~= nil and type(setter) == "function" then
            pcall(setter, value)
        end
    end
    if saved.inventory ~= nil then
        inventoryEnabled = saved.inventory and true or false
        updateInventory(inventoryEnabled)
        if not inventoryEnabled then
            clearAllInventories()
        end
    end
    local function track(updateName, key)
        local original = uiState[updateName]
        if type(original) ~= "function" then
            return
        end
        uiState[updateName] = function(state, ...)
            original(state, ...)
            uiState.hlShow[key] = state and true or false
            scheduleSave()
        end
    end
    track("heartsUpdate", "hearts")
    track("linesUpdate", "lines")
    track("rankUpdate", "rank")
    track("winsUpdate", "wins")
    track("deviceUpdate", "device")
    track("ageUpdate", "age")
    track("cellUpdate", "cell")
    inventoryButton.Activated:Connect(function()
        task.defer(function()
            uiState.hlShow.inventory = inventoryEnabled and true or false
            scheduleSave()
        end)
    end)
end)()
player.CharacterAdded:Connect(function()
    stopLock()
end)

-- ============================================================
-- SEARCH: wyszukiwarka toggli / sliderow / buttonow
-- Otwarcie: ikona lupy w pasku tytulu albo Ctrl+F
-- Enter = skok do pierwszego wyniku, Esc = zamkniecie
-- ============================================================
;(function()
    local MAX_RESULTS = 60
    local FILTERS = {
        { "All", "All" },
        { "Toggles", "Toggle" },
        { "Sliders", "Slider" },
        { "Buttons", "Button" },
    }
    local filter = "All"
    local isOpen = false
    local currentMatches = {}

    local function tabPages()
        return {
            { "Main", uiState.homePage },
            { "Combat", mainPage },
            { "Visuals", uiState.visualsPage },
            { "Split", splitPage },
            { "Blacklist", uiState.blacklistPage },
            { "Settings", settingsPage },
        }
    end

    ----------------------------------------------------------------
    -- OVERLAY (wewnatrz Content, zakrywa strony, sidebar zostaje)
    ----------------------------------------------------------------
    local overlay = Instance.new("Frame")
    overlay.Name = "SearchOverlay"
    overlay.Size = UDim2.new(1, 0, 1, -8)
    overlay.BackgroundColor3 = COLORS.panel
    overlay.BorderSizePixel = 0
    overlay.Visible = false
    overlay.Active = true
    overlay.ZIndex = 30
    overlay.Parent = uiState.content
    addCorner(overlay, 8)

    local boxHolder = Instance.new("Frame")
    boxHolder.Name = "SearchBox"
    boxHolder.Position = UDim2.fromOffset(12, 8)
    boxHolder.Size = UDim2.new(1, -24, 0, 32)
    boxHolder.BackgroundColor3 = COLORS.row
    boxHolder.BorderSizePixel = 0
    boxHolder.ZIndex = 31
    boxHolder.Parent = overlay
    addCorner(boxHolder, 6)
    addStroke(boxHolder, 0.3)

    -- ikona lupy (ring + raczka)
    local ring = Instance.new("Frame")
    ring.Position = UDim2.fromOffset(10, 9)
    ring.Size = UDim2.fromOffset(11, 11)
    ring.BackgroundTransparency = 1
    ring.BorderSizePixel = 0
    ring.ZIndex = 32
    ring.Parent = boxHolder
    ring:SetAttribute("NoTheme", true)
    addCorner(ring, 6, true)
    local ringStroke = Instance.new("UIStroke")
    ringStroke.Thickness = 2
    ringStroke.Color = COLORS.muted
    ringStroke.Parent = ring
    local handle = Instance.new("Frame")
    handle.AnchorPoint = Vector2.new(0.5, 0.5)
    handle.Position = UDim2.fromOffset(25, 22)
    handle.Size = UDim2.fromOffset(6, 2)
    handle.Rotation = 45
    handle.BackgroundColor3 = COLORS.muted
    handle.BorderSizePixel = 0
    handle.ZIndex = 32
    handle.Parent = boxHolder
    handle:SetAttribute("NoTheme", true)
    addCorner(handle, 1, true)

    local box = Instance.new("TextBox")
    box.Name = "Input"
    box.Position = UDim2.fromOffset(36, 0)
    box.Size = UDim2.new(1, -68, 1, 0)
    box.BackgroundTransparency = 1
    box.Text = ""
    box.PlaceholderText = "Search toggles, sliders, buttons..."
    box.PlaceholderColor3 = COLORS.muted
    box.TextColor3 = COLORS.text
    box.FontFace = FontKit.Medium
    box.TextSize = 13
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.ClearTextOnFocus = false
    box.TextTruncate = Enum.TextTruncate.AtEnd
    box.ZIndex = 32
    box.Parent = boxHolder

    local clearBtn = Instance.new("TextButton")
    clearBtn.Name = "Clear"
    clearBtn.AnchorPoint = Vector2.new(1, 0.5)
    clearBtn.Position = UDim2.new(1, -6, 0.5, 0)
    clearBtn.Size = UDim2.fromOffset(22, 22)
    clearBtn.BackgroundTransparency = 1
    clearBtn.Text = ""
    clearBtn.AutoButtonColor = false
    clearBtn.Visible = false
    clearBtn.ZIndex = 33
    clearBtn.Parent = boxHolder
    local clearBars = {}
    for _, rot in ipairs({ 45, -45 }) do
        local bar = Instance.new("Frame")
        bar.AnchorPoint = Vector2.new(0.5, 0.5)
        bar.Position = UDim2.fromScale(0.5, 0.5)
        bar.Size = UDim2.fromOffset(10, 2)
        bar.Rotation = rot
        bar.BackgroundColor3 = COLORS.muted
        bar.BorderSizePixel = 0
        bar.Active = false
        bar.ZIndex = 34
        bar.Parent = clearBtn
        bar:SetAttribute("NoTheme", true)
        table.insert(clearBars, bar)
    end

    ----------------------------------------------------------------
    -- CHIPY FILTROW
    ----------------------------------------------------------------
    local chipRow = Instance.new("Frame")
    chipRow.Name = "Filters"
    chipRow.Position = UDim2.fromOffset(12, 46)
    chipRow.Size = UDim2.new(1, -24, 0, 24)
    chipRow.BackgroundTransparency = 1
    chipRow.ZIndex = 31
    chipRow.Parent = overlay
    local chipLayout = Instance.new("UIListLayout")
    chipLayout.FillDirection = Enum.FillDirection.Horizontal
    chipLayout.SortOrder = Enum.SortOrder.LayoutOrder
    chipLayout.Padding = UDim.new(0, 6)
    chipLayout.Parent = chipRow

    local chips = {}
    local function paintChips()
        for value, chip in pairs(chips) do
            local active = value == filter
            chip.BackgroundColor3 = active and COLORS.selected or COLORS.row
            chip.TextColor3 = active and COLORS.text or COLORS.muted
        end
    end
    for i, def in ipairs(FILTERS) do
        local chip = Instance.new("TextButton")
        chip.Name = "Chip_" .. def[2]
        chip.LayoutOrder = i
        local w = FontKit.measure(def[1], 12, FontKit.SemiBold, Vector2.new(200, 20)).X
        chip.Size = UDim2.fromOffset(math.ceil(w) + 20, 24)
        chip.BorderSizePixel = 0
        chip.AutoButtonColor = false
        chip.Text = def[1]
        chip.FontFace = FontKit.SemiBold
        chip.TextSize = 12
        chip.ZIndex = 32
        chip.Parent = chipRow
        addCorner(chip, 12)
        addPressEffect(chip)
        chips[def[2]] = chip
    end

    ----------------------------------------------------------------
    -- LISTA WYNIKOW
    ----------------------------------------------------------------
    local results = Instance.new("ScrollingFrame")
    results.Name = "Results"
    results.Position = UDim2.fromOffset(0, 78)
    results.Size = UDim2.new(1, 0, 1, -78)
    results.BackgroundTransparency = 1
    results.BorderSizePixel = 0
    results.ZIndex = 31
    results.ScrollingDirection = Enum.ScrollingDirection.Y
    results.CanvasSize = UDim2.new(0, 0, 0, 0)
    results.AutomaticCanvasSize = Enum.AutomaticSize.Y
    results.ScrollBarThickness = 3
    results.ScrollBarImageColor3 = COLORS.accent
    results.ScrollBarImageTransparency = 0.3
    results.Parent = overlay
    local resultsLayout = Instance.new("UIListLayout")
    resultsLayout.SortOrder = Enum.SortOrder.LayoutOrder
    resultsLayout.Padding = UDim.new(0, 4)
    resultsLayout.Parent = results
    local resultsPad = Instance.new("UIPadding")
    resultsPad.PaddingLeft = UDim.new(0, 12)
    resultsPad.PaddingRight = UDim.new(0, 12)
    resultsPad.PaddingBottom = UDim.new(0, 8)
    resultsPad.Parent = results

    local emptyLabel = Instance.new("TextLabel")
    emptyLabel.Name = "Empty"
    emptyLabel.Position = UDim2.fromOffset(12, 96)
    emptyLabel.Size = UDim2.new(1, -24, 0, 40)
    emptyLabel.BackgroundTransparency = 1
    emptyLabel.FontFace = FontKit.Medium
    emptyLabel.TextSize = 13
    emptyLabel.TextWrapped = true
    emptyLabel.ZIndex = 31
    emptyLabel.Parent = overlay

    onRepaint(function()
        overlay.BackgroundColor3 = COLORS.panel
        boxHolder.BackgroundColor3 = COLORS.row
        ringStroke.Color = COLORS.muted
        handle.BackgroundColor3 = COLORS.muted
        box.PlaceholderColor3 = COLORS.muted
        box.TextColor3 = COLORS.text
        for _, bar in ipairs(clearBars) do
            bar.BackgroundColor3 = COLORS.muted
        end
        results.ScrollBarImageColor3 = COLORS.accent
        emptyLabel.TextColor3 = COLORS.muted
        paintChips()
    end)
    paintChips()
    emptyLabel.TextColor3 = COLORS.muted

    ----------------------------------------------------------------
    -- INDEKSOWANIE ELEMENTOW UI
    ----------------------------------------------------------------
    local function firstLabelText(d)
        for _, c in ipairs(d:GetChildren()) do
            if c:IsA("TextLabel") and c.Name ~= "Value" and c.Text ~= "" then
                return (c.Text:gsub("<[^>]+>", ""))
            end
        end
        return nil
    end

    local function trim(s)
        return (s:gsub("^%s+", ""):gsub("%s+$", ""))
    end

    -- czy element jest czescia innej kontrolki (np. KeyBox w toggle)
    local function insideControl(d, page)
        local p = d.Parent
        while p and p ~= page do
            if p:IsA("TextButton") then
                return true
            end
            if p:IsA("Frame") and p:FindFirstChild("Track") then
                return true
            end
            p = p.Parent
        end
        return false
    end

    local function classify(d, page)
        if d:IsA("TextButton") then
            if d:GetAttribute("UiToggle") then
                local name = firstLabelText(d)
                if name and trim(name) ~= "" then
                    return "Toggle", trim(name)
                end
                return nil
            end
            if d.Name == "GroupHeader" or d.Name == "KeyBox"
                or d.Name == "Result" or d.Name:match("^Chip_")
            then
                return nil
            end
            if insideControl(d, page) then
                return nil
            end
            local text = d.Text ~= "" and d.Text or firstLabelText(d)
            if text then
                text = trim(text:gsub("<[^>]+>", ""))
                if #text >= 2 and text:find("%w") then
                    return "Button", text
                end
            end
            return nil
        elseif d:IsA("Frame") and d:FindFirstChild("Track") then
            local name = firstLabelText(d)
            if name and trim(name) ~= "" then
                return "Slider", trim(name)
            end
        end
        return nil
    end

    -- widocznosc: zwraca ok, lista zwinietych GroupContent do otwarcia, nazwa grupy
    local function reach(d, page)
        if not d.Visible then
            return false
        end
        local opens, group = {}, nil
        local p = d.Parent
        while p and p ~= page do
            if p:IsA("GuiObject") and not p.Visible then
                if p.Name == "GroupContent"
                    and uiState.groupOpeners and uiState.groupOpeners[p]
                then
                    table.insert(opens, p)
                else
                    return false
                end
            end
            if p.Name == "GroupContent" and not group and p.Parent then
                group = p.Parent.Name:gsub("Group$", "")
            end
            p = p.Parent
        end
        if p ~= page then
            return false
        end
        return true, opens, group
    end

    local function collect()
        local items = {}
        local seq = 0
        for tabIndex, def in ipairs(tabPages()) do
            local tabName, page = def[1], def[2]
            if page then
                for _, d in ipairs(page:GetDescendants()) do
                    if d:IsA("GuiObject") then
                        local kind, name = classify(d, page)
                        if kind then
                            local ok, opens, group = reach(d, page)
                            if ok then
                                seq += 1
                                table.insert(items, {
                                    kind = kind,
                                    name = name,
                                    lname = name:lower(),
                                    lextra = (tabName .. " " .. (group or "") .. " " .. kind):lower(),
                                    tab = tabName,
                                    group = group,
                                    page = page,
                                    element = d,
                                    opens = opens,
                                    order = tabIndex * 100000 + seq,
                                })
                            end
                        end
                    end
                end
            end
        end
        return items
    end

    local function score(item, tokens, q)
        local hay = item.lname .. " " .. item.lextra
        for _, t in ipairs(tokens) do
            if not hay:find(t, 1, true) then
                return nil
            end
        end
        local name = item.lname
        if name == q then
            return 100
        elseif name:sub(1, #q) == q then
            return 80
        elseif name:find(q, 1, true) then
            return 60
        end
        for _, t in ipairs(tokens) do
            if not name:find(t, 1, true) then
                return 10
            end
        end
        return 40
    end

    ----------------------------------------------------------------
    -- SKOK DO ELEMENTU
    ----------------------------------------------------------------
    local function pulse(el)
        local old = el:FindFirstChild("SearchPulse")
        if old then
            old:Destroy()
        end
        local stroke = Instance.new("UIStroke")
        stroke.Name = "SearchPulse"
        stroke.Color = COLORS.accent
        stroke.Thickness = 2
        stroke.Transparency = 1
        stroke.Parent = el
        task.spawn(function()
            for _ = 1, 3 do
                if not stroke.Parent then
                    return
                end
                TweenService:Create(stroke, TweenInfo.new(0.22, Enum.EasingStyle.Sine), { Transparency = 0 }):Play()
                task.wait(0.28)
                if not stroke.Parent then
                    return
                end
                TweenService:Create(stroke, TweenInfo.new(0.3, Enum.EasingStyle.Sine), { Transparency = 1 }):Play()
                task.wait(0.36)
            end
            stroke:Destroy()
        end)
    end

    local close

    local function jump(item)
        close()
        for _, content in ipairs(item.opens) do
            local fn = uiState.groupOpeners and uiState.groupOpeners[content]
            if fn then
                pcall(fn, true)
            end
        end
        setTab(item.tab)
        task.spawn(function()
            task.wait(uiState.tabAnimStyle == "fade" and 0.08 or 0.55)
            local el, page = item.element, item.page
            if not (el and el.Parent and page and page.Parent) then
                return
            end
            RunService.Heartbeat:Wait()
            RunService.Heartbeat:Wait()
            if page:IsA("ScrollingFrame") then
                local rel = el.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y
                page.CanvasPosition = Vector2.new(0, math.max(0, rel - 48))
            end
            pulse(el)
        end)
    end

    ----------------------------------------------------------------
    -- RENDER WYNIKOW
    ----------------------------------------------------------------
    local function esc(s)
        s = s:gsub("&", "&amp;")
        s = s:gsub("<", "&lt;")
        s = s:gsub(">", "&gt;")
        s = s:gsub('"', "&quot;")
        s = s:gsub("'", "&apos;")
        return s
    end

    local function highlight(name, tokens, q)
        local lname = name:lower()
        local s, e = lname:find(q, 1, true)
        if not s and tokens[1] then
            s, e = lname:find(tokens[1], 1, true)
        end
        if not s then
            return esc(name)
        end
        return esc(name:sub(1, s - 1))
            .. '<font color="#' .. COLORS.accent:ToHex() .. '"><b>'
            .. esc(name:sub(s, e)) .. "</b></font>"
            .. esc(name:sub(e + 1))
    end

    local function buildRow(item, index, tokens, q)
        local row = Instance.new("TextButton")
        row.Name = "Result"
        row.LayoutOrder = index
        row.Size = UDim2.new(1, 0, 0, 40)
        row.BackgroundColor3 = COLORS.row
        row.BorderSizePixel = 0
        row.AutoButtonColor = false
        row.Text = ""
        row.ZIndex = 31
        row.Parent = results
        addCorner(row, 6)
        addHover(row)
        addPressEffect(row)

        local tagText = string.upper(item.kind)
        local tagW = FontKit.measure(tagText, 10, FontKit.Bold, Vector2.new(120, 16)).X + 12
        local tag = Instance.new("Frame")
        tag.AnchorPoint = Vector2.new(1, 0.5)
        tag.Position = UDim2.new(1, -10, 0.5, 0)
        tag.Size = UDim2.fromOffset(math.ceil(tagW), 18)
        tag.BackgroundColor3 = COLORS.panel
        tag.BorderSizePixel = 0
        tag.ZIndex = 32
        tag.Parent = row
        addCorner(tag, 9)
        local tagLabel = Instance.new("TextLabel")
        tagLabel.Size = UDim2.fromScale(1, 1)
        tagLabel.BackgroundTransparency = 1
        tagLabel.FontFace = FontKit.Bold
        tagLabel.TextSize = 10
        tagLabel.Text = tagText
        tagLabel.TextColor3 = COLORS.accent
        tagLabel.ZIndex = 33
        tagLabel.Parent = tag

        local rightGap = math.ceil(tagW) + 22
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Position = UDim2.fromOffset(12, 4)
        nameLabel.Size = UDim2.new(1, -(rightGap + 12), 0, 18)
        nameLabel.BackgroundTransparency = 1
        nameLabel.FontFace = FontKit.Medium
        nameLabel.TextSize = 13
        nameLabel.RichText = true
        nameLabel.TextColor3 = COLORS.text
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
        nameLabel.Text = highlight(item.name, tokens, q)
        nameLabel.ZIndex = 32
        nameLabel.Parent = row

        local sub = Instance.new("TextLabel")
        sub.Position = UDim2.fromOffset(12, 22)
        sub.Size = UDim2.new(1, -(rightGap + 12), 0, 14)
        sub.BackgroundTransparency = 1
        sub.FontFace = FontKit.Medium
        sub.TextSize = 11
        sub.TextColor3 = COLORS.muted
        sub.TextXAlignment = Enum.TextXAlignment.Left
        sub.TextTruncate = Enum.TextTruncate.AtEnd
        sub.Text = item.group and (item.tab .. " / " .. item.group) or item.tab
        sub.ZIndex = 32
        sub.Parent = row

        row.Activated:Connect(function()
            jump(item)
        end)
    end

    local function refresh()
        local q = trim(box.Text:lower())
        clearBtn.Visible = box.Text ~= ""
        for _, c in ipairs(results:GetChildren()) do
            if c.Name == "Result" then
                c:Destroy()
            end
        end
        currentMatches = {}
        if q == "" and filter == "All" then
            emptyLabel.Text = "Type to search toggles, sliders and buttons across all tabs.\nShortcut: Ctrl+F"
            emptyLabel.Visible = true
            return
        end
        local tokens = {}
        for w in q:gmatch("%S+") do
            table.insert(tokens, w)
        end
        local matches = {}
        for _, item in ipairs(collect()) do
            if filter == "All" or item.kind == filter then
                local s = 0
                if q ~= "" then
                    s = score(item, tokens, q)
                end
                if s then
                    table.insert(matches, { item = item, s = s })
                end
            end
        end
        table.sort(matches, function(a, b)
            if a.s ~= b.s then
                return a.s > b.s
            end
            return a.item.order < b.item.order
        end)
        if #matches == 0 then
            emptyLabel.Text = "No results for '" .. box.Text .. "'"
            emptyLabel.Visible = true
            return
        end
        emptyLabel.Visible = false
        for i = 1, math.min(#matches, MAX_RESULTS) do
            currentMatches[i] = matches[i].item
            buildRow(matches[i].item, i, tokens, q)
        end
        results.CanvasPosition = Vector2.new(0, 0)
    end

    ----------------------------------------------------------------
    -- OTWIERANIE / ZAMYKANIE
    ----------------------------------------------------------------
    close = function()
        if not isOpen then
            return
        end
        isOpen = false
        overlay.Visible = false
        box:ReleaseFocus()
    end

    local function open()
        if isOpen then
            box:CaptureFocus()
            return
        end
        if uiState.closeDropdown then pcall(uiState.closeDropdown) end
        if uiState.closeHlWindow then pcall(uiState.closeHlWindow) end
        if uiState.closeAimWindow then pcall(uiState.closeAimWindow) end
        isOpen = true
        box.Text = ""
        overlay.Visible = true
        refresh()
        task.defer(function()
            RunService.RenderStepped:Wait()
            if isOpen then
                box:CaptureFocus()
            end
        end)
    end

    local function panelUsable()
        return frame.Visible and not uiState.uiHidden and not uiState.uiCompact
    end

    box:GetPropertyChangedSignal("Text"):Connect(refresh)
    box.FocusLost:Connect(function(enterPressed, input)
        if enterPressed then
            if currentMatches[1] then
                jump(currentMatches[1])
            end
        elseif input and input.KeyCode == Enum.KeyCode.Escape then
            close()
        end
    end)
    clearBtn.Activated:Connect(function()
        box.Text = ""
        box:CaptureFocus()
    end)
    for _, def in ipairs(FILTERS) do
        local value = def[2]
        chips[value].Activated:Connect(function()
            filter = value
            paintChips()
            refresh()
        end)
    end

    ----------------------------------------------------------------
    -- PRZYCISK LUPY W PASKU TYTULU
    ----------------------------------------------------------------
    local btn = Instance.new("TextButton")
    btn.Name = "SearchButton"
    btn.AnchorPoint = Vector2.new(0.5, 0.5)
    btn.Position = UDim2.new(1, -78, 0.5, 0)
    btn.Size = UDim2.fromOffset(24, 24)
    btn.BackgroundColor3 = COLORS.rowHover
    btn.BackgroundTransparency = 1
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Text = ""
    btn.ZIndex = 5
    btn.Parent = titleBar
    addCorner(btn, 12, true)
    addPressEffect(btn)

    local bRing = Instance.new("Frame")
    bRing.Position = UDim2.fromOffset(6, 6)
    bRing.Size = UDim2.fromOffset(9, 9)
    bRing.BackgroundTransparency = 1
    bRing.BorderSizePixel = 0
    bRing.Active = false
    bRing.ZIndex = 6
    bRing.Parent = btn
    bRing:SetAttribute("NoTheme", true)
    addCorner(bRing, 5, true)
    local bRingStroke = Instance.new("UIStroke")
    bRingStroke.Thickness = 2
    bRingStroke.Color = COLORS.muted
    bRingStroke.Parent = bRing
    local bHandle = Instance.new("Frame")
    bHandle.AnchorPoint = Vector2.new(0.5, 0.5)
    bHandle.Position = UDim2.fromOffset(18, 18)
    bHandle.Size = UDim2.fromOffset(6, 2)
    bHandle.Rotation = 45
    bHandle.BackgroundColor3 = COLORS.muted
    bHandle.BorderSizePixel = 0
    bHandle.Active = false
    bHandle.ZIndex = 6
    bHandle.Parent = btn
    bHandle:SetAttribute("NoTheme", true)
    addCorner(bHandle, 1, true)

    local function paintBtn(hover)
        local color = (hover or isOpen) and COLORS.text or COLORS.muted
        bRingStroke.Color = color
        bHandle.BackgroundColor3 = color
    end
    btn.MouseEnter:Connect(function()
        paintBtn(true)
        TweenService:Create(btn, TWEEN_FAST, { BackgroundTransparency = 0.6 }):Play()
    end)
    btn.MouseLeave:Connect(function()
        paintBtn(false)
        TweenService:Create(btn, TWEEN_FAST, { BackgroundTransparency = 1 }):Play()
    end)
    onRepaint(function()
        btn.BackgroundColor3 = COLORS.rowHover
        paintBtn(false)
    end)
    btn.Activated:Connect(function()
        if isOpen then
            close()
        else
            open()
        end
        paintBtn(false)
    end)

    ----------------------------------------------------------------
    -- INTEGRACJA Z RESZTA UI
    ----------------------------------------------------------------
    -- przelaczenie zakladki w sidebarze zamyka wyszukiwarke
    for _, tabButton in ipairs({
        uiState.homeTab, mainTab, uiState.visualsTab, gameTab,
        splitTab, uiState.blacklistTab, uiState.recTab, settingsTab,
    }) do
        tabButton.Activated:Connect(close)
    end
    -- zwiniecie panelu (compact) zamyka wyszukiwarke
    local origCompact = uiState.titleDotCompact
    uiState.titleDotCompact = function(state, ...)
        if state then
            close()
        end
        if origCompact then
            return origCompact(state, ...)
        end
    end
    frame:GetPropertyChangedSignal("Visible"):Connect(function()
        if not frame.Visible then
            close()
        end
    end)
    -- Ctrl+F
    local keyConn = UserInputService.InputBegan:Connect(function(input)
        if input.KeyCode ~= Enum.KeyCode.F then
            return
        end
        if not (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
            or UserInputService:IsKeyDown(Enum.KeyCode.RightControl))
        then
            return
        end
        local focused = UserInputService:GetFocusedTextBox()
        if focused and focused ~= box then
            return
        end
        if not panelUsable() then
            return
        end
        if isOpen then
            close()
        else
            open()
        end
    end)
    -- sprzatanie przy unload (unloadAll wywoluje uiState.statsUnload)
    local origUnload = uiState.statsUnload
    uiState.statsUnload = function(...)
        keyConn:Disconnect()
        if origUnload then
            return origUnload(...)
        end
    end
end)()

-- ============================================================
-- AUTO 1v1: PlayerGui.LivesHUD.StatusRow.<Frame @ 123,43>.TextLabel
-- gdy Text zmieni sie na "2" -> uiState.run1v1()
-- ============================================================
;(function()
    local TARGET_X, TARGET_Y = 123, 43
    local TOLERANCE = 1
    local alive = true
    uiState.auto1v1Enabled = true -- ustaw na false, zeby wylaczyc auto-trigger

    local function near(a, b)
        return math.abs(a - b) <= TOLERANCE
    end

    -- w StatusRow sa 3 Frame: wybieramy ten na pozycji 123,43
    -- (sprawdzamy zarowno Position.Offset jak i AbsolutePosition)
    local function isTargetFrame(f)
        if not f:IsA("Frame") then
            return false
        end
        local pos = f.Position
        if near(pos.X.Offset, TARGET_X) and near(pos.Y.Offset, TARGET_Y) then
            return true
        end
        local abs = f.AbsolutePosition
        return near(abs.X, TARGET_X) and near(abs.Y, TARGET_Y)
    end

    local function findLivesLabel()
        local playerGui = player:FindFirstChild("PlayerGui")
        local hud = playerGui and playerGui:FindFirstChild("LivesHUD")
        local row = hud and hud:FindFirstChild("StatusRow")
        if not row then
            return nil
        end
        for _, child in ipairs(row:GetChildren()) do
            if isTargetFrame(child) then
                local label = child:FindFirstChild("TextLabel")
                if label and label:IsA("TextLabel") then
                    return label
                end
            end
        end
        return nil
    end

    local function trigger()
        if not uiState.auto1v1Enabled or not uiState.run1v1 then
            return
        end
        -- humanoidy/postacie moga sie jeszcze aktualizowac -> probujemy do ~3 s
        task.spawn(function()
            for _ = 1, 15 do
                if not alive then
                    return
                end
                if uiState.run1v1(true) then
                    return
                end
                task.wait(0.2)
            end
            notify("No 1v1 opponent found")
        end)
    end

    task.spawn(function()
        while alive do
            local label = findLivesLabel()
            if label then
                local lastText = label.Text
                local conn = label:GetPropertyChangedSignal("Text"):Connect(function()
                    local text = label.Text:gsub("^%s+", ""):gsub("%s+$", "")
                    if text == "2" and text ~= lastText then
                        trigger()
                    end
                    lastText = text
                end)
                -- HUD moze zostac odtworzony (respawn / nowa runda) -> szukamy od nowa
                while alive and label.Parent and label:IsDescendantOf(game) do
                    task.wait(0.5)
                end
                conn:Disconnect()
            else
                task.wait(0.5)
            end
        end
    end)

    local origUnload = uiState.statsUnload
    uiState.statsUnload = function(...)
        alive = false
        if origUnload then
            return origUnload(...)
        end
    end
end)()

-- ============================================================
-- BOMB TIMER: odliczanie po prawej stronie ekranu dla kazdego, kto ma
-- HotPotatoBomb (atrybut BombFuseEnd = czas Unix konca lontu).
-- Kilka bomb naraz: najblizszy koniec = duzy licznik, reszta pod spodem.
-- ============================================================
;(function()
    local SCAN_INTERVAL = 0.25
    local DANGER_TIME = 10 -- ponizej tylu sekund tekst robi sie czerwony
    local MAX_EXTRA_ROWS = 6
    local WHITE = Color3.fromRGB(255, 255, 255)
    local RED = Color3.fromRGB(255, 70, 70)
    -- stan (domyslnie true) i kolor wczytywane z configu; przelacznik w Visuals > Game
    local bombInfoButton, updateBombInfo = createToggle(
        "Bomb Timer", 8, uiState.bombTimerEnabled, uiState.visualsGroups.game,
        "Shows the countdown and owner label for every player holding a HotPotatoBomb.")

    local colorRow = Instance.new("Frame")
    colorRow.Name = "BombTimerColorRow"
    colorRow.LayoutOrder = 9
    colorRow.Size = UDim2.new(1, 0, 0, 22)
    colorRow.BackgroundColor3 = COLORS.row
    colorRow.BorderSizePixel = 0
    colorRow.ZIndex = 3
    colorRow.Parent = uiState.visualsGroups.game
    addCorner(colorRow, 6)
    addHover(colorRow)
    local colorLabel = Instance.new("TextLabel")
    colorLabel.Size = UDim2.new(1, -60, 1, 0)
    colorLabel.Position = UDim2.fromOffset(10, 0)
    colorLabel.BackgroundTransparency = 1
    colorLabel.FontFace = FontKit.Medium
    colorLabel.TextSize = 13
    colorLabel.TextColor3 = COLORS.text
    colorLabel.TextXAlignment = Enum.TextXAlignment.Left
    colorLabel.Text = "Bomb Timer color"
    colorLabel.ZIndex = 4
    colorLabel.Parent = colorRow
    local colorSwatch = Instance.new("TextButton")
    colorSwatch.Name = "Swatch"
    colorSwatch.AnchorPoint = Vector2.new(1, 0.5)
    colorSwatch.Position = UDim2.new(1, -6, 0.5, 0)
    colorSwatch.Size = UDim2.fromOffset(40, 20)
    colorSwatch.BackgroundColor3 = uiState.bombTimerColor
    colorSwatch.BorderSizePixel = 0
    colorSwatch.Text = ""
    colorSwatch.AutoButtonColor = false
    colorSwatch.ZIndex = 4
    colorSwatch.Parent = colorRow
    addCorner(colorSwatch, 10, true)
    local colorStroke = Instance.new("UIStroke")
    colorStroke.Color = COLORS.border
    colorStroke.Thickness = 1
    colorStroke.Parent = colorSwatch
    uiState.attachTooltip(colorRow, "Color of the owner name shown by the Bomb Timer.")
    uiState.bombTimerSwatch = colorSwatch
    local timerSlot = {
        name = "Bomb Timer color",
        get = function() return uiState.bombTimerColor end,
        set = function(color) uiState.bombTimerColor = color end,
        swatch = colorSwatch,
    }
    local function refreshColorRow()
        local dim = not uiState.bombTimerEnabled
        colorLabel.TextTransparency = dim and 0.55 or 0
        colorSwatch.BackgroundTransparency = dim and 0.6 or 0
    end
    refreshColorRow()
    onRepaint(function()
        colorRow.BackgroundColor3 = COLORS.row
        colorLabel.TextColor3 = COLORS.text
        colorStroke.Color = COLORS.border
    end)
    colorSwatch.Activated:Connect(function()
        if paletteFrame.Visible and paletteSlot == timerSlot then
            hidePalette()
        else
            if uiState.closeRgbPicker then
                uiState.closeRgbPicker()
            end
            showPalette(timerSlot, colorSwatch)
        end
    end)
    -- te wiersze powstaja po glownym przebiegu "flatten", wiec splaszcz je teraz (ciemny panel jak reszta)
    if uiState.flattenGroupRows then
        uiState.flattenGroupRows()
    end
    bombInfoButton.Activated:Connect(function()
        uiState.bombTimerEnabled = not uiState.bombTimerEnabled
        updateBombInfo(uiState.bombTimerEnabled)
        refreshColorRow()
        saveBlacklist()
        notifyToggle("Bomb Timer on", "Bomb Timer off", uiState.bombTimerEnabled)
    end)

    local holder = Instance.new("Frame")
    holder.Name = "BombTimer"
    holder.AnchorPoint = Vector2.new(1, 0.5)
    holder.Position = UDim2.new(1, -24, 0.5, 0)
    holder.Size = UDim2.fromOffset(320, 0)
    holder.AutomaticSize = Enum.AutomaticSize.Y
    holder.BackgroundTransparency = 1
    holder.Active = false
    holder.Visible = false
    holder.ZIndex = 200
    holder.Parent = gui
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    layout.Padding = UDim.new(0, 2)
    layout.Parent = holder

    -- glowny licznik (najblizszy koniec)
    local main = Instance.new("Frame")
    main.LayoutOrder = 0
    main.Size = UDim2.new(1, 0, 0, 74)
    main.BackgroundTransparency = 1
    main.Active = false
    main.ZIndex = 200
    main.Parent = holder

    local timeLabel = Instance.new("TextLabel")
    timeLabel.Size = UDim2.new(1, 0, 0, 52)
    timeLabel.BackgroundTransparency = 1
    timeLabel.FontFace = FontKit.Bold
    timeLabel.TextSize = 46
    timeLabel.TextColor3 = WHITE
    timeLabel.TextXAlignment = Enum.TextXAlignment.Right
    timeLabel.TextStrokeTransparency = 0.35
    timeLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    timeLabel.ZIndex = 201
    timeLabel.Parent = main

    local infoLabel = Instance.new("TextLabel")
    infoLabel.Position = UDim2.fromOffset(0, 52)
    infoLabel.Size = UDim2.new(1, 0, 0, 22)
    infoLabel.BackgroundTransparency = 1
    infoLabel.FontFace = FontKit.SemiBold
    infoLabel.TextSize = 15
    infoLabel.TextXAlignment = Enum.TextXAlignment.Right
    infoLabel.TextStrokeTransparency = 0.5
    infoLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    infoLabel.ZIndex = 201
    infoLabel.Parent = main

    -- pozostale bomby (mniejsze wiersze)
    local extraRows = {}
    for i = 1, MAX_EXTRA_ROWS do
        local row = Instance.new("TextLabel")
        row.Name = "Extra" .. i
        row.LayoutOrder = i
        row.Size = UDim2.new(1, 0, 0, 26)
        row.BackgroundTransparency = 1
        row.FontFace = FontKit.Bold
        row.TextSize = 20
        row.RichText = true
        row.TextXAlignment = Enum.TextXAlignment.Right
        row.TextColor3 = WHITE
        row.TextStrokeTransparency = 0.4
        row.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        row.Visible = false
        row.ZIndex = 201
        row.Parent = holder
        extraRows[i] = row
    end

    local bombs = {} -- { tool = Tool, owner = Player }
    local lastScan = 0

    local function scanBombs()
        local found = {}
        for _, p in ipairs(Players:GetPlayers()) do
            for _, container in ipairs({ p.Character, p:FindFirstChildOfClass("Backpack") }) do
                if container then
                    for _, item in ipairs(container:GetDescendants()) do
                        if item.Name:lower() == "hotpotatobomb"
                            and item:GetAttribute("BombFuseEnd") ~= nil
                        then
                            table.insert(found, { tool = item, owner = p })
                        end
                    end
                end
            end
        end
        bombs = found
    end

    -- BombFuseEnd to czas Unix; GetServerTimeNow jest z nim zgodny.
    -- Gdyby roznica wygladala nierealnie, probujemy os.time().
    local function remainingFor(tool)
        local fuseEnd = tool:GetAttribute("BombFuseEnd")
        if type(fuseEnd) ~= "number" then
            return nil
        end
        local fuse = tool:GetAttribute("BombFuse")
        local maxRemaining = (type(fuse) == "number" and fuse or 300) + 5
        local r = fuseEnd - workspace:GetServerTimeNow()
        if r > maxRemaining or r < -5 then
            local alt = fuseEnd - os.time()
            if alt <= maxRemaining and alt >= -5 then
                r = alt
            end
        end
        return r
    end

    local function formatTime(t)
        if t >= 60 then
            return string.format("%d:%02d", math.floor(t / 60), math.floor(t % 60))
        elseif t >= DANGER_TIME then
            return string.format("%d", math.ceil(t))
        end
        return string.format("%.1f", t)
    end

    local function esc(str)
        str = str:gsub("&", "&amp;")
        str = str:gsub("<", "&lt;")
        str = str:gsub(">", "&gt;")
        return str
    end

    local function ownerName(p)
        return p == player and "YOU" or p.DisplayName
    end

    local conn = RunService.Heartbeat:Connect(function()
        if not uiState.bombTimerEnabled then
            holder.Visible = false
            return
        end
        local now = os.clock()
        if now - lastScan >= SCAN_INTERVAL then
            lastScan = now
            scanBombs()
        end

        -- jedna pozycja na gracza (najblizszy koniec), posortowane rosnaco
        local perOwner = {}
        for _, entry in ipairs(bombs) do
            if entry.tool.Parent then
                local r = remainingFor(entry.tool)
                if r and r > 0 then
                    local cur = perOwner[entry.owner]
                    if not cur or r < cur.remaining then
                        perOwner[entry.owner] = { owner = entry.owner, remaining = r }
                    end
                end
            end
        end
        local list = {}
        for _, v in pairs(perOwner) do
            table.insert(list, v)
        end
        table.sort(list, function(a, b)
            return a.remaining < b.remaining
        end)

        if #list == 0 then
            holder.Visible = false
            return
        end
        holder.Visible = true
        local bombColor = uiState.bombTimerColor

        local first = list[1]
        timeLabel.Text = formatTime(first.remaining)
        timeLabel.TextColor3 = first.remaining <= DANGER_TIME and RED or WHITE
        infoLabel.TextColor3 = bombColor
        infoLabel.Text = "Bomb: " .. ownerName(first.owner)

        local hex = bombColor:ToHex()
        for i = 1, MAX_EXTRA_ROWS do
            local row = extraRows[i]
            local item = list[i + 1]
            if item then
                row.Visible = true
                row.TextColor3 = item.remaining <= DANGER_TIME and RED or WHITE
                row.Text = '<font color="#' .. hex .. '">' .. esc(ownerName(item.owner))
                    .. "</font>  " .. formatTime(item.remaining)
            else
                row.Visible = false
            end
        end
    end)

    local origUnload = uiState.statsUnload
    uiState.statsUnload = function(...)
        conn:Disconnect()
        holder:Destroy()
        if origUnload then
            return origUnload(...)
        end
    end
end)()


--------------------------------------------------
-- RECORDER (zakladka "Recorder": nagrywanie + lista nagran + replay)
--------------------------------------------------
-- Nagrywa: pozycje postaci, kamere, klawisze, myszke (klikniecia, kolko,
-- pozycje kursora) i animacje postaci. Po Stop nagranie zapisuje sie do
-- pliku (folder DUELS_Records, jeden plik .json na nagranie) i trafia na
-- liste. Z listy: Play (replay przez VirtualInputManager), zmiana nazwy
-- (edycja pola z nazwa) i Del (kasowanie, potwierdzenie drugim klikiem).
-- Sterowanie tylko przyciskami w zakladce (bez keybindow).
-- Cala sekcja w osobnej funkcji = wlasny limit 200 lokalnych
-- (main chunk jest tuz przy limicie). ";" chroni przed sklejeniem z linia wyzej.
;(function()
    local SNAP_CHARACTER = true -- korekta pozycji/predkosci postaci co klatke (1:1)
    local INPUT_LEAD = 0        -- sekundy; gdy inputy dzialaja za pozno, sprobuj 0.016
    local MAX_START_DISTANCE = 60 -- studsy; dalej niz to Play nic nie robi
    local START_RADIUS = 1        -- studsy; postac musi dojsc na tyle blisko startu, zanim ruszy replay
    local APPROACH_TIMEOUT = 12   -- sekundy na dojscie do startu
    -- nagrywane i odtwarzane sa tylko te klawisze (bez kamery, myszy i klikniec)
    local REC_KEYS = {
        [Enum.KeyCode.W] = true, [Enum.KeyCode.A] = true, [Enum.KeyCode.S] = true,
        [Enum.KeyCode.D] = true, [Enum.KeyCode.Space] = true,
    }
    local AUTO_RADIUS = 5         -- studsy; w tym promieniu od startu "Auto" odpala replay
    local AUTO_REARM = 10         -- studsy; trzeba odejsc dalej niz to, zeby Auto zadzialalo ponownie

    local FOLDER = "DUELS_Records"
    local REC_NAME = "DUELS_RecCapture"
    local REPLAY_NAME = "DUELS_RecReplay"

    local HttpService = game:GetService("HttpService")

    local page = uiState.recPage

    local recEnabled = uiState.recEnabled == true -- master toggle: caly tab zablokowany, dopoki wylaczony
    local autoConn, setEnabled -- petla Auto + funkcja wlaczania (forward)

    local frames, events = {}, {} -- biezace nagrywanie
    -- Tail preserved while re-recording a selected A-B section.
    local replaceTailFrames, replaceTailEvents = nil, nil
    local replaceStart, replaceEnd = nil, nil
    local recording, replaying = false, false
    -- Current playback position/name, used by one-click live retake.
    local replayElapsed, activeReplayName = 0, nil
    local editName, editRecord, editTime = nil, nil, 0
    local clipName, clipRecord = nil, nil
    local viewingClip, clipTime = false, 0
    local rangeA, rangeB = nil, nil
    local rangeMode = nil -- "clip" or "main"
    local timelineRefresh -- forward
    local refreshList -- forward
    local connections = {}
    local uiAlive = true

    local function getHRP()
        local char = player.Character
        return char and char:FindFirstChild("HumanoidRootPart")
    end

    local function getAnimator()
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        return hum and hum:FindFirstChildOfClass("Animator")
    end

    --------------------------------------------------
    -- ZAPIS / ODCZYT (serializacja do JSON)
    --------------------------------------------------
    local function r5(x)
        if x ~= x or x == math.huge or x == -math.huge then
            return 0
        end
        return math.floor(x * 100000 + 0.5) / 100000
    end

    local function cfList(cf)
        local list = { cf:GetComponents() }
        for i = 1, #list do
            list[i] = r5(list[i])
        end
        return list
    end

    -- sama rotacja (9 liczb, bez pozycji)
    local function rotList(cf)
        local list = { select(4, cf:GetComponents()) }
        for i = 1, #list do
            list[i] = r5(list[i])
        end
        return list
    end

    local function v3List(v)
        return { r5(v.X), r5(v.Y), r5(v.Z) }
    end

    -- Format klatki: {t, {}, {}, 0, chr12, vel3, {}, anims}  (sloty kamery i myszy puste, zostawione dla zgodnosci)
    -- anims: {indeks_w_defs, timePosition, weight, speed}
    -- Format eventu: {t,"k",down,keyName,mx,my} / {t,"m",down,button,mx,my} / {t,"w",forward,mx,my}
    local function encodeRecord(rec, name)
        local animIndex, animDefs = {}, {}
        local outFrames = {}

        for i, f in ipairs(rec.frames) do
            local an = {}
            for j, a in ipairs(f.anims) do
                local idx = animIndex[a.id]
                if not idx then
                    animDefs[#animDefs + 1] = { a.id, a.name, a.loop and 1 or 0, a.pr.Name }
                    idx = #animDefs
                    animIndex[a.id] = idx
                end
                an[j] = { idx, r5(a.tp), r5(a.w), r5(a.sp) }
            end

            outFrames[i] = {
                r5(f.t), {}, {}, 0,
                cfList(f.chr), v3List(f.vel), {}, an,
            }
        end

        local outEvents = {}
        for i, e in ipairs(rec.events) do
            outEvents[i] = { r5(e.t), "k", e.down and 1 or 0, e.key.Name }
        end

        local last = rec.frames[#rec.frames]
        return HttpService:JSONEncode({
            v = 1,
            name = name,
            created = os.time(),
            dur = last and r5(last.t) or 0,
            defs = animDefs,
            frames = outFrames,
            events = outEvents,
        })
    end

    local function decodeRecord(json)
        local ok, data = pcall(function()
            return HttpService:JSONDecode(json)
        end)
        if not ok or type(data) ~= "table" or data.v ~= 1 then
            return nil
        end

        local built, rec = pcall(function()
            local defs = {}
            for i, d in ipairs(data.defs) do
                local pr = Enum.AnimationPriority.Core
                local okPr, found = pcall(function()
                    return Enum.AnimationPriority[d[4]]
                end)
                if okPr and found then
                    pr = found
                end
                defs[i] = { id = d[1], name = d[2], loop = d[3] == 1, pr = pr }
            end

            local outFrames = {}
            for i, f in ipairs(data.frames) do
                local anims = {}
                for j, a in ipairs(f[8]) do
                    local def = defs[a[1]]
                    anims[j] = {
                        id = def.id, name = def.name, loop = def.loop, pr = def.pr,
                        tp = a[2], w = a[3], sp = a[4],
                    }
                end
                outFrames[i] = {
                    t = f[1],
                    chr = CFrame.new(table.unpack(f[5])),
                    vel = Vector3.new(f[6][1], f[6][2], f[6][3]),
                    anims = anims,
                }
            end

            local outEvents = {}
            for _, e in ipairs(data.events) do
                local kind = e[2]
                if kind == "k" then
                    local okKey, key = pcall(function()
                        return Enum.KeyCode[e[4]]
                    end)
                    if okKey and key and REC_KEYS[key] then
                        outEvents[#outEvents + 1] = {
                            t = e[1], kind = "key", down = e[3] == 1, key = key,
                        }
                    end
                end
            end

            return { frames = outFrames, events = outEvents }
        end)

        if built and rec and #rec.frames >= 2 then
            return rec
        end
        return nil
    end

    --------------------------------------------------
    -- MAGAZYN NAGRAN (pliki; cache w pamieci)
    --------------------------------------------------
    local hasFS = type(writefile) == "function"
        and type(readfile) == "function"
        and type(isfile) == "function"
        and type(listfiles) == "function"
        and type(delfile) == "function"
        and type(isfolder) == "function"
        and type(makefolder) == "function"

    if hasFS then
        pcall(function()
            if not isfolder(FOLDER) then
                makefolder(FOLDER)
            end
        end)
    end

    local cache = {} -- nazwa -> nagranie (zdekodowane)

    local function pathFor(name)
        return FOLDER .. "/" .. name .. ".json"
    end

    local function fileExists(name)
        if not hasFS then
            return false
        end
        local ok, result = pcall(isfile, pathFor(name))
        return ok and result == true
    end

    local function nameExists(name)
        return cache[name] ~= nil or fileExists(name)
    end

    local function cleanName(text)
        local t = tostring(text or "")
        t = t:gsub("[^%w _%-%.]", "")
        t = t:match("^%s*(.-)%s*$") or ""
        return t:sub(1, 40)
    end

    local function uniqueName(base)
        if base == "" then
            local n = 1
            while nameExists("Rec " .. n) do
                n = n + 1
            end
            return "Rec " .. n
        end
        if not nameExists(base) then
            return base
        end
        local n = 2
        while nameExists(base .. " (" .. n .. ")") do
            n = n + 1
        end
        return base .. " (" .. n .. ")"
    end

    -- "Rec 2" przed "Rec 10"
    local function sortKey(name)
        return (name:lower():gsub("%d+", function(d)
            return string.rep("0", math.max(0, 8 - #d)) .. d
        end))
    end

    local function listNames()
        local set = {}
        for name in pairs(cache) do
            set[name] = true
        end
        if hasFS then
            local ok, files = pcall(listfiles, FOLDER)
            if ok and type(files) == "table" then
                for _, path in ipairs(files) do
                    local name = tostring(path):match("([^/\\]+)%.json$")
                    if name then
                        set[name] = true
                    end
                end
            end
        end
        local names = {}
        for name in pairs(set) do
            names[#names + 1] = name
        end
        table.sort(names, function(a, b)
            return sortKey(a) < sortKey(b)
        end)
        return names
    end

    local function saveRecord(name, rec)
        cache[name] = rec
        if not hasFS then
            return "memory"
        end
        local okEnc, json = pcall(encodeRecord, rec, name)
        if not okEnc then
            return "failed"
        end
        if not pcall(writefile, pathFor(name), json) then
            return "failed"
        end
        return "file"
    end

    local function loadRecord(name)
        if cache[name] then
            return cache[name]
        end
        if not hasFS then
            return nil
        end
        local ok, content = pcall(readfile, pathFor(name))
        if not ok or type(content) ~= "string" then
            return nil
        end
        local rec = decodeRecord(content)
        if rec then
            cache[name] = rec
        end
        return rec
    end

    local function deleteRecord(name)
        cache[name] = nil
        if hasFS and fileExists(name) then
            pcall(delfile, pathFor(name))
        end
    end

    -- zwraca true przy sukcesie
    local function renameRecord(old, new)
        if nameExists(new) then
            return false
        end
        if hasFS and fileExists(old) then
            local okRead, content = pcall(readfile, pathFor(old))
            if not okRead or type(content) ~= "string" then
                return false
            end
            if not pcall(writefile, pathFor(new), content) then
                return false
            end
            pcall(delfile, pathFor(old))
        end
        if cache[old] then
            cache[new] = cache[old]
            cache[old] = nil
        end
        return true
    end

    --------------------------------------------------
    -- UI (strona Recorder)
    --------------------------------------------------
    local statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "RecStatus"
    statusLabel.LayoutOrder = 0
    statusLabel.Size = UDim2.new(1, 0, 0, 22)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Font = Enum.Font.BuilderSans
    statusLabel.TextSize = 12
    statusLabel.TextColor3 = COLORS.muted
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
    statusLabel.Text = hasFS and "Idle" or "No file API - recordings kept in memory only"
    statusLabel.ZIndex = 3
    statusLabel.Parent = page

    onRepaint(function()
        statusLabel.TextColor3 = COLORS.muted
    end)

    local function setStatus(text)
        statusLabel.Text = text
    end

    -- master toggle na samej gorze zakladki
    local recToggleBtn, recToggleUpdate = createToggle("Recorder", -1, recEnabled, page,
        "Turns the Recorder on. While it is off the whole tab is locked and the Auto / hotkey checks do not run.")

    -- rzad z dwoma przyciskami obok siebie (Record | Stop)
    local buttonRow = Instance.new("Frame")
    buttonRow.Name = "RecButtons"
    buttonRow.LayoutOrder = 1
    buttonRow.Size = UDim2.new(1, 0, 0, 30)
    buttonRow.BackgroundTransparency = 1
    buttonRow.ZIndex = 3
    buttonRow.Parent = page

    local function makeAction(name, text, position, tooltipText)
        local button = Instance.new("TextButton")
        button.Name = name
        button.Position = position
        button.Size = UDim2.new(0.5, -2, 1, 0)
        button.BackgroundColor3 = COLORS.row
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Font = Enum.Font.BuilderSansMedium
        button.TextSize = 14
        button.Text = text
        button.TextColor3 = COLORS.text
        button.ZIndex = 3
        button.Parent = buttonRow
        addCorner(button, 6)
        addDepth(button)
        addHover(button)
        addPressEffect(button)

        onRepaint(function()
            button.BackgroundColor3 = COLORS.row
        end)

        if tooltipText then
            uiState.attachTooltip(button, tooltipText)
        end

        return button
    end

    local recBtn = makeAction("RecordButton", "Record", UDim2.new(0, 0, 0, 0),
        "Start recording movement (W A S D + Space) and animations. Camera and mouse are not recorded.")
    local stopBtn = makeAction("StopButton", "Stop", UDim2.new(0.5, 2, 0, 0),
        "Stop recording (it gets saved to the list) or stop a replay.")

    -- pole z nazwa dla kolejnego nagrania
    local nameBox = Instance.new("TextBox")
    nameBox.Name = "RecName"
    nameBox.LayoutOrder = 3
    nameBox.Size = UDim2.new(1, 0, 0, 28)
    nameBox.BackgroundColor3 = COLORS.row
    nameBox.BorderSizePixel = 0
    nameBox.Font = Enum.Font.BuilderSans
    nameBox.TextSize = 13
    nameBox.TextColor3 = COLORS.text
    nameBox.PlaceholderText = "Name for the next recording (optional)"
    nameBox.PlaceholderColor3 = COLORS.muted
    nameBox.TextXAlignment = Enum.TextXAlignment.Left
    nameBox.ClearTextOnFocus = false
    nameBox.Text = ""
    nameBox.ZIndex = 3
    nameBox.Parent = page
    addCorner(nameBox, 6)
    addStroke(nameBox, 0.4)

    do
        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 8)
        pad.PaddingRight = UDim.new(0, 8)
        pad.Parent = nameBox
    end

    onRepaint(function()
        nameBox.BackgroundColor3 = COLORS.row
        nameBox.TextColor3 = COLORS.text
        nameBox.PlaceholderColor3 = COLORS.muted
    end)

    uiState.attachTooltip(nameBox,
        "Name for the next recording. Leave empty for 'Rec 1', 'Rec 2'... Rename saved ones by editing their name in the list.")

    -- keybind Record / Stop (zmiana: 2x klik w pole i klawisz; Backspace / Del / PPM = brak)
    do
        local keyRow = Instance.new("Frame")
        keyRow.Name = "RecKeyRow"
        keyRow.LayoutOrder = 2
        keyRow.Size = UDim2.new(1, 0, 0, 26)
        keyRow.BackgroundColor3 = COLORS.row
        keyRow.BorderSizePixel = 0
        keyRow.ZIndex = 3
        keyRow.Parent = page
        addCorner(keyRow, 6)

        local keyLabel = Instance.new("TextLabel")
        keyLabel.Size = UDim2.new(0.7, 0, 1, 0)
        keyLabel.Position = UDim2.fromOffset(8, 0)
        keyLabel.BackgroundTransparency = 1
        keyLabel.FontFace = FontKit.Medium
        keyLabel.TextSize = 12
        keyLabel.TextColor3 = COLORS.text
        keyLabel.TextXAlignment = Enum.TextXAlignment.Left
        keyLabel.Text = "Record / Stop key"
        keyLabel.ZIndex = 4
        keyLabel.Parent = keyRow

        onRepaint(function()
            keyRow.BackgroundColor3 = COLORS.row
            keyLabel.TextColor3 = COLORS.text
        end)

        if uiState.attachKeyBox then
            local box = uiState.attachKeyBox(keyRow, "recKey", "Record / Stop")
            box.Position = UDim2.new(1, -6, 0.5, 0)
        end
    end

    -- lista nagran
    local listFrame = Instance.new("ScrollingFrame")
    listFrame.Name = "RecList"
    listFrame.LayoutOrder = 4
    listFrame.Size = UDim2.new(1, 0, 0, 200)
    listFrame.BackgroundColor3 = COLORS.option
    listFrame.BorderSizePixel = 0
    listFrame.ZIndex = 3
    listFrame.ScrollingDirection = Enum.ScrollingDirection.Y
    listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    listFrame.ScrollBarThickness = 3
    listFrame.ScrollBarImageColor3 = COLORS.accent
    listFrame.ScrollBarImageTransparency = 0.3
    listFrame.Parent = page
    addCorner(listFrame, 6)

    do
        local layout = Instance.new("UIListLayout")
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Padding = UDim.new(0, 3)
        layout.Parent = listFrame

        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 4)
        pad.PaddingBottom = UDim.new(0, 4)
        pad.PaddingLeft = UDim.new(0, 4)
        pad.PaddingRight = UDim.new(0, 8) -- miejsce na suwak
        pad.Parent = listFrame
    end

    onRepaint(function()
        listFrame.BackgroundColor3 = COLORS.option
        listFrame.ScrollBarImageColor3 = COLORS.accent
    end)

    -- Timeline editor: wybór punktu nagrania + Continue / Replace from here.
    local timelineFrame = Instance.new("Frame")
    timelineFrame.Name = "RecTimeline"
    timelineFrame.LayoutOrder = 5
    timelineFrame.Size = UDim2.new(1, 0, 0, 194)
    timelineFrame.BackgroundColor3 = COLORS.row
    timelineFrame.BorderSizePixel = 0
    timelineFrame.ZIndex = 3
    timelineFrame.Parent = page
    addCorner(timelineFrame, 6)

    local timelineTitle = Instance.new("TextLabel")
    timelineTitle.Size = UDim2.new(1, -12, 0, 22)
    timelineTitle.Position = UDim2.fromOffset(10, 5)
    timelineTitle.BackgroundTransparency = 1
    timelineTitle.Font = Enum.Font.BuilderSansMedium
    timelineTitle.TextSize = 14
    timelineTitle.TextXAlignment = Enum.TextXAlignment.Left
    timelineTitle.TextColor3 = COLORS.text
    timelineTitle.Text = "Timeline — select a recording"
    timelineTitle.ZIndex = 4
    timelineTitle.Parent = timelineFrame

    local timelineBar = Instance.new("TextButton")
    timelineBar.Name = "TimelineBar"
    timelineBar.Position = UDim2.fromOffset(10, 34)
    timelineBar.Size = UDim2.new(1, -20, 0, 16)
    timelineBar.BackgroundColor3 = COLORS.option
    timelineBar.BorderSizePixel = 0
    timelineBar.Text = ""
    timelineBar.AutoButtonColor = false
    timelineBar.ZIndex = 4
    timelineBar.Parent = timelineFrame
    addCorner(timelineBar, 6)

    local timelineFill = Instance.new("Frame")
    timelineFill.Size = UDim2.new(0, 0, 1, 0)
    timelineFill.BackgroundColor3 = COLORS.accent
    timelineFill.BorderSizePixel = 0
    timelineFill.ZIndex = 5
    timelineFill.Parent = timelineBar
    addCorner(timelineFill, 6)

    local timelineMarker = Instance.new("Frame")
    timelineMarker.AnchorPoint = Vector2.new(0.5, 0.5)
    timelineMarker.Position = UDim2.fromScale(0, 0.5)
    timelineMarker.Size = UDim2.fromOffset(5, 24)
    timelineMarker.BackgroundColor3 = COLORS.text
    timelineMarker.BorderSizePixel = 0
    timelineMarker.ZIndex = 6
    timelineMarker.Parent = timelineBar
    addCorner(timelineMarker, 2)

    local timelineTime = Instance.new("TextLabel")
    timelineTime.Position = UDim2.fromOffset(10, 55)
    timelineTime.Size = UDim2.new(1, -20, 0, 18)
    timelineTime.BackgroundTransparency = 1
    timelineTime.Font = Enum.Font.BuilderSans
    timelineTime.TextSize = 12
    timelineTime.TextXAlignment = Enum.TextXAlignment.Left
    timelineTime.TextColor3 = COLORS.text
    timelineTime.Text = "Selected: 00:00.0     Total: 00:00.0"
    timelineTime.ZIndex = 4
    timelineTime.Parent = timelineFrame

    local timelineHelp = Instance.new("TextLabel")
    timelineHelp.Position = UDim2.fromOffset(10, 76)
    timelineHelp.Size = UDim2.new(1, -20, 0, 18)
    timelineHelp.BackgroundTransparency = 1
    timelineHelp.Font = Enum.Font.BuilderSans
    timelineHelp.TextSize = 11
    timelineHelp.TextXAlignment = Enum.TextXAlignment.Left
    timelineHelp.TextColor3 = COLORS.muted
    timelineHelp.Text = "Click the bar to choose where the new route should begin."
    timelineHelp.ZIndex = 4
    timelineHelp.Parent = timelineFrame

    local continueBtn = Instance.new("TextButton")
    continueBtn.Size = UDim2.new(0.5, -6, 0, 26)
    continueBtn.Position = UDim2.new(0, 10, 1, -32)
    continueBtn.BackgroundColor3 = COLORS.option
    continueBtn.BorderSizePixel = 0
    continueBtn.Font = Enum.Font.BuilderSansMedium
    continueBtn.TextSize = 12
    continueBtn.TextColor3 = COLORS.text
    continueBtn.Text = "Continue from end"
    continueBtn.ZIndex = 4
    continueBtn.Parent = timelineFrame
    addCorner(continueBtn, 5)

    local replaceBtn = Instance.new("TextButton")
    replaceBtn.Size = UDim2.new(0.5, -6, 0, 26)
    replaceBtn.Position = UDim2.new(0.5, 0, 1, -32)
    replaceBtn.BackgroundColor3 = COLORS.option
    replaceBtn.BorderSizePixel = 0
    replaceBtn.Font = Enum.Font.BuilderSansMedium
    replaceBtn.TextSize = 12
    replaceBtn.TextColor3 = Color3.fromRGB(255, 205, 120)
    replaceBtn.Text = "Replace after point"
    replaceBtn.ZIndex = 4
    replaceBtn.Parent = timelineFrame
    addCorner(replaceBtn, 5)

    local rerecordBtn = Instance.new("TextButton")
    rerecordBtn.Name = "RerecordRangeButton"
    rerecordBtn.Size = UDim2.new(1, -20, 0, 24)
    rerecordBtn.Position = UDim2.new(0, 10, 1, -58)
    rerecordBtn.BackgroundColor3 = COLORS.option
    rerecordBtn.BorderSizePixel = 0
    rerecordBtn.Font = Enum.Font.BuilderSansMedium
    rerecordBtn.TextSize = 11
    rerecordBtn.TextColor3 = Color3.fromRGB(135, 210, 255)
    rerecordBtn.Text = "Re-record selected A — B"
    rerecordBtn.ZIndex = 4
    rerecordBtn.Parent = timelineFrame
    addCorner(rerecordBtn, 5)

    local function makeTimelineAction(text, x, y, width, color)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(width, -6, 0, 24)
        b.Position = UDim2.new(x, 0, 0, y)
        b.BackgroundColor3 = COLORS.option
        b.BorderSizePixel = 0
        b.AutoButtonColor = false
        b.Font = Enum.Font.BuilderSansMedium
        b.TextSize = 11
        b.Text = text
        b.TextColor3 = color or COLORS.text
        b.ZIndex = 4
        b.Parent = timelineFrame
        addCorner(b, 5)
        return b
    end

    local markABtn = makeTimelineAction("Set A (start)", 0, 98, 0.25, COLORS.text)
    local markBBtn = makeTimelineAction("Set B (end)", 0.25, 98, 0.25, COLORS.text)
    local cutBtn = makeTimelineAction("Cut A — B", 0.5, 98, 0.25, Color3.fromRGB(255, 145, 145))
    local insertBtn = makeTimelineAction("Insert clip", 0.75, 98, 0.25, Color3.fromRGB(135, 210, 255))

    onRepaint(function()
        timelineFrame.BackgroundColor3 = COLORS.row
        timelineTitle.TextColor3 = COLORS.text
        timelineBar.BackgroundColor3 = COLORS.option
        timelineFill.BackgroundColor3 = COLORS.accent
        timelineTime.TextColor3 = COLORS.muted
        continueBtn.BackgroundColor3 = COLORS.option
        replaceBtn.BackgroundColor3 = COLORS.option
        rerecordBtn.BackgroundColor3 = COLORS.option
    end)

    local function recDuration(rec)
        return rec and rec.frames[#rec.frames] and rec.frames[#rec.frames].t or 0
    end

    local function formatRecTime(seconds)
        seconds = math.max(0, seconds or 0)
        local minutes = math.floor(seconds / 60)
        local remain = seconds - minutes * 60
        return string.format("%02d:%04.1f", minutes, remain)
    end

    timelineRefresh = function()
        local displayRecord = viewingClip and clipRecord or editRecord
        local displayName = viewingClip and clipName or editName
        local displayTime = viewingClip and clipTime or editTime
        local total = recDuration(displayRecord)
        if not displayRecord or total <= 0 then
            timelineTitle.Text = "ROUTE EDITOR — select Edit on a recording"
            timelineTime.Text = "00:00.0 / 00:00.0"
            timelineFill.Size = UDim2.new(0, 0, 1, 0)
            timelineMarker.Position = UDim2.fromScale(0, 0.5)
            continueBtn.Active, replaceBtn.Active = false, false
            continueBtn.TextTransparency, replaceBtn.TextTransparency = 0.45, 0.45
            return
        end
        displayTime = math.clamp(displayTime, 0, total)
        if viewingClip then clipTime = displayTime else editTime = displayTime end
        local ratio = displayTime / total
        timelineTitle.Text = (viewingClip and "CLIP SOURCE — " or "MAIN ROUTE — ") .. tostring(displayName)
        timelineTime.Text = "Selected: " .. formatRecTime(displayTime) .. "     Total: " .. formatRecTime(total)
        timelineHelp.Text = (viewingClip and "CLIP: set A/B, then click Edit on main route. " or "MAIN: choose insert point; Cut A-B removes this section. ")
            .. "A: " .. (rangeA and formatRecTime(rangeA) or "--:--.-")
            .. "  B: " .. (rangeB and formatRecTime(rangeB) or "--:--.-")
        timelineFill.Size = UDim2.new(ratio, 0, 1, 0)
        timelineMarker.Position = UDim2.fromScale(ratio, 0.5)
        continueBtn.Active, replaceBtn.Active = true, true
        continueBtn.TextTransparency, replaceBtn.TextTransparency = 0, 0
    end

    local function selectRecording(name)
        local rec = loadRecord(name)
        if not rec then
            setStatus("Can't load '" .. tostring(name) .. "'")
            return
        end
        editName, editRecord = name, rec
        viewingClip = false
        editTime = 0
        timelineRefresh()
        setStatus("Timeline loaded: '" .. name .. "'")
    end

    timelineBar.Activated:Connect(function()
        local displayRecord = viewingClip and clipRecord or editRecord
        if not displayRecord then return end
        local total = recDuration(displayRecord)
        local x = math.clamp((UserInputService:GetMouseLocation().X - timelineBar.AbsolutePosition.X)
            / math.max(timelineBar.AbsoluteSize.X, 1), 0, 1)
        if viewingClip then clipTime = total * x else editTime = total * x end
        timelineRefresh()
    end)

    local function copyAtTime(item, newTime)
        local copy = table.clone(item)
        copy.t = newTime
        return copy
    end

    local function sortTimeline()
        table.sort(editRecord.frames, function(a, b) return a.t < b.t end)
        table.sort(editRecord.events, function(a, b) return a.t < b.t end)
    end

    local function saveEditedRoute(message)
        if not editName or not editRecord then return end
        local result = saveRecord(editName, editRecord)
        if result == "failed" then
            setStatus("Save failed; edit remains in memory")
        else
            setStatus(message .. " — saved '" .. editName .. "'")
        end
        editTime = math.clamp(editTime, 0, recDuration(editRecord))
        timelineRefresh()
        if refreshList then refreshList() end
    end

    markABtn.Activated:Connect(function()
        local selectedTime = viewingClip and clipTime or editTime
        if not (viewingClip and clipRecord) and not editRecord then
            setStatus("Select a recording first")
            return
        end
        rangeA = selectedTime
        rangeMode = viewingClip and "clip" or "main"
        if rangeB and rangeB < rangeA then rangeB = nil end
        timelineRefresh()
        setStatus("Clip start A set to " .. formatRecTime(rangeA))
    end)

    markBBtn.Activated:Connect(function()
        local selectedTime = viewingClip and clipTime or editTime
        if not (viewingClip and clipRecord) and not editRecord then
            setStatus("Select a recording first")
            return
        end
        rangeB = selectedTime
        rangeMode = viewingClip and "clip" or "main"
        if rangeA and rangeB < rangeA then
            rangeA, rangeB = rangeB, rangeA
        end
        timelineRefresh()
        setStatus("Clip end B set to " .. formatRecTime(rangeB))
    end)

    cutBtn.Activated:Connect(function()
        if viewingClip then
            setStatus("Click Edit on the main route before using Cut A-B")
            return
        end
        if not editRecord or rangeMode ~= "main" or not rangeA or not rangeB or rangeB <= rangeA then
            setStatus("Switch to the main route and set A and B there first")
            return
        end
        local a, b = rangeA, rangeB
        local duration = b - a
        local newFrames, newEvents = {}, {}
        for _, f in ipairs(editRecord.frames) do
            if f.t < a then
                newFrames[#newFrames + 1] = f
            elseif f.t > b then
                newFrames[#newFrames + 1] = copyAtTime(f, f.t - duration)
            end
        end
        for _, e in ipairs(editRecord.events) do
            if e.t < a then
                newEvents[#newEvents + 1] = e
            elseif e.t > b then
                newEvents[#newEvents + 1] = copyAtTime(e, e.t - duration)
            end
        end
        editRecord.frames, editRecord.events = newFrames, newEvents
        editTime = a
        rangeA, rangeB, rangeMode = nil, nil, nil
        saveEditedRoute("Removed selected section")
    end)

    insertBtn.Activated:Connect(function()
        if not editRecord then
            setStatus("First click Edit on the main recording")
            return
        end
        if not clipRecord or not clipName then
            setStatus("Click Clip beside another recording first")
            return
        end
        if rangeMode ~= "clip" or not rangeA or not rangeB or rangeB <= rangeA then
            setStatus("Select Clip, then set A and B on its timeline")
            return
        end
        local a, b = rangeA, rangeB
        local duration = b - a
        local insertAt = editTime
        local sourceFrames, sourceEvents = {}, {}
        for _, f in ipairs(clipRecord.frames) do
            if f.t >= a and f.t <= b then
                sourceFrames[#sourceFrames + 1] = copyAtTime(f, insertAt + (f.t - a))
            end
        end
        for _, e in ipairs(clipRecord.events) do
            if e.t >= a and e.t <= b then
                sourceEvents[#sourceEvents + 1] = copyAtTime(e, insertAt + (e.t - a))
            end
        end
        if #sourceFrames < 2 then
            setStatus("Selected clip is too short")
            return
        end

        local newFrames, newEvents = {}, {}
        for _, f in ipairs(editRecord.frames) do
            if f.t < insertAt then
                newFrames[#newFrames + 1] = f
            else
                newFrames[#newFrames + 1] = copyAtTime(f, f.t + duration)
            end
        end
        for _, f in ipairs(sourceFrames) do
            newFrames[#newFrames + 1] = f
        end
        for _, e in ipairs(editRecord.events) do
            if e.t < insertAt then
                newEvents[#newEvents + 1] = e
            else
                newEvents[#newEvents + 1] = copyAtTime(e, e.t + duration)
            end
        end
        for _, e in ipairs(sourceEvents) do
            newEvents[#newEvents + 1] = e
        end
        editRecord.frames, editRecord.events = newFrames, newEvents
        sortTimeline()
        editTime = insertAt + duration
        rangeA, rangeB, rangeMode = nil, nil, nil
        saveEditedRoute("Inserted clip '" .. clipName .. "'")
    end)

    -- Auto: nagrania, ktore same odpalaja sie w poblizu swojego startu
    local autoStart, autoArmed = {}, {} -- nazwa -> pozycja startu ; nazwa -> czy gotowe do odpalenia

    local function setAuto(name, on)
        if not on then
            autoStart[name], autoArmed[name] = nil, nil
            setStatus("Auto off: '" .. name .. "'")
            return false
        end
        local rec = loadRecord(name)
        if not rec or #rec.frames < 2 then
            setStatus("Can't load '" .. name .. "'")
            return false
        end
        local pos = rec.frames[1].chr.Position
        autoStart[name] = pos
        -- jesli juz stoisz przy starcie, Auto zadziala dopiero po odejsciu i powrocie
        local hrp = getHRP()
        autoArmed[name] = not hrp or (hrp.Position - pos).Magnitude > AUTO_RADIUS
        setStatus("Auto on: '" .. name .. "'")
        return true
    end

    local startReplay -- forward (uzywane przez wiersze listy)
    local exportRecords, importRecords -- forward (eksport / import, wiersze listy + przyciski)

    local function makeRow(name, order)
        local row = Instance.new("Frame")
        row.Name = "RecRow"
        row.LayoutOrder = order
        row.Size = UDim2.new(1, 0, 0, 28)
        row.BackgroundColor3 = COLORS.row
        row.BorderSizePixel = 0
        row.ZIndex = 4
        row.Parent = listFrame
        addCorner(row, 6)

        -- nazwa = pole edytowalne (zmiana nazwy po wyjsciu z pola)
        local rowName = Instance.new("TextBox")
        rowName.Name = "Name"
        rowName.Size = UDim2.new(1, -158, 1, 0)
        rowName.BackgroundTransparency = 1
        rowName.Font = Enum.Font.BuilderSansMedium
        rowName.TextSize = 13
        rowName.TextColor3 = COLORS.text
        rowName.TextXAlignment = Enum.TextXAlignment.Left
        rowName.TextTruncate = Enum.TextTruncate.AtEnd
        rowName.ClearTextOnFocus = false
        rowName.Text = name
        rowName.ZIndex = 5
        rowName.Parent = row

        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 8)
        pad.Parent = rowName

        local function makeSmall(text, xOffset, color)
            local b = Instance.new("TextButton")
            b.Size = UDim2.fromOffset(34, 22)
            b.AnchorPoint = Vector2.new(1, 0.5)
            b.Position = UDim2.new(1, xOffset, 0.5, 0)
            b.BackgroundColor3 = COLORS.option
            b.BorderSizePixel = 0
            b.AutoButtonColor = false
            b.Font = Enum.Font.BuilderSansBold
            b.TextSize = 12
            b.Text = text
            b.TextColor3 = color
            b.ZIndex = 5
            b.Parent = row
            addCorner(b, 5)
            addPressEffect(b)
            return b
        end

        local autoBtn = makeSmall("Auto", -80, COLORS.muted)
        local playBtn = makeSmall("Play", -4, COLORS.text)
        local delColor = Color3.fromRGB(255, 125, 135)
        local delBtn = makeSmall("Del", -4, delColor)
        local expBtn = makeSmall("Exp", -118, COLORS.muted)
        local editBtn = makeSmall("Edit", -156, COLORS.accent)
        local clipBtn = makeSmall("Clip", -194, Color3.fromRGB(135, 210, 255))

        -- Minimal recorder UI: keep only the recording name and Play action.
        rowName.TextEditable = false
        rowName.Active = false
        rowName.Size = UDim2.new(1, -58, 1, 0)
        playBtn.Visible = true
        playBtn.Size = UDim2.fromOffset(48, 22)
        playBtn.Position = UDim2.new(1, -4, 0.5, 0)
        autoBtn.Visible = false
        delBtn.Visible = false
        expBtn.Visible = false
        editBtn.Visible = false
        clipBtn.Visible = false
        uiState.attachTooltip(expBtn,
            "Export this recording as a shareable string (clipboard + file in " .. uiState.EXPORT_DIR .. ").")
        expBtn.Activated:Connect(function()
            exportRecords({ name })
        end)
        editBtn.Activated:Connect(function()
            selectRecording(name)
        end)
        clipBtn.Activated:Connect(function()
            local rec = loadRecord(name)
            if rec and #rec.frames >= 2 then
                clipName, clipRecord = name, rec
                viewingClip = true
                clipTime = 0
                rangeA, rangeB, rangeMode = nil, nil, nil
                if timelineRefresh then timelineRefresh() end
                setStatus("Clip source selected: '" .. name .. "'")
            else
                setStatus("Can't use this recording as a clip")
            end
        end)

        local autoOnColor = Color3.fromRGB(120, 255, 150)
        local function updateAuto()
            autoBtn.TextColor3 = autoStart[name] and autoOnColor or COLORS.muted
        end
        updateAuto()

        autoBtn.Activated:Connect(function()
            setAuto(name, not autoStart[name])
            updateAuto()
        end)

        rowName.FocusLost:Connect(function()
            local new = cleanName(rowName.Text)
            if new == "" or new == name then
                rowName.Text = name
                return
            end
            if renameRecord(name, new) then
                if autoStart[name] then
                    autoStart[new], autoArmed[new] = autoStart[name], autoArmed[name]
                    autoStart[name], autoArmed[name] = nil, nil
                end
                setStatus("Renamed to '" .. new .. "'")
            else
                setStatus("Can't rename: name taken or file error")
            end
            task.defer(refreshList)
        end)

        playBtn.Activated:Connect(function()
            startReplay(name)
        end)

        -- kasowanie: pierwszy klik uzbraja ("Sure?"), drugi kasuje
        local armToken = 0
        delBtn.Activated:Connect(function()
            if armToken ~= 0 then
                armToken = 0
                deleteRecord(name)
                autoStart[name], autoArmed[name] = nil, nil
                setStatus("Deleted '" .. name .. "'")
                task.defer(refreshList)
                return
            end
            armToken = os.clock()
            local mine = armToken
            delBtn.Text = "Sure?"
            delBtn.TextColor3 = Color3.fromRGB(255, 70, 80)
            task.delay(2.5, function()
                if armToken == mine and delBtn.Parent then
                    armToken = 0
                    delBtn.Text = "Del"
                    delBtn.TextColor3 = delColor
                end
            end)
        end)

        onRepaint(function()
            row.BackgroundColor3 = COLORS.row
            rowName.TextColor3 = COLORS.text
            playBtn.BackgroundColor3 = COLORS.option
            autoBtn.BackgroundColor3 = COLORS.option
            delBtn.BackgroundColor3 = COLORS.option
            expBtn.BackgroundColor3 = COLORS.option
            playBtn.TextColor3 = COLORS.text
            updateAuto()
        end)
    end

    refreshList = function()
        if not uiAlive then
            return
        end

        for _, child in ipairs(listFrame:GetChildren()) do
            if child:IsA("GuiObject") then
                child:Destroy()
            end
        end

        local names = listNames()
        if #names == 0 then
            local empty = Instance.new("TextLabel")
            empty.Name = "Empty"
            empty.LayoutOrder = 1
            empty.Size = UDim2.new(1, 0, 0, 28)
            empty.BackgroundTransparency = 1
            empty.Font = Enum.Font.BuilderSans
            empty.TextSize = 12
            empty.TextColor3 = COLORS.muted
            empty.Text = "No recordings yet"
            empty.ZIndex = 4
            empty.Parent = listFrame
            return
        end

        for i, name in ipairs(names) do
            makeRow(name, i)
        end
    end

    --------------------------------------------------
    -- EXPORT / IMPORT (string przez schowek + pliki w SJN7_Exports / SJN7_Import)
    --------------------------------------------------
    local REC_PREFIX, RECS_PREFIX = "SJN7REC1:", "SJN7RECS1:"

    local function recordJson(name)
        if hasFS and fileExists(name) then
            local ok, content = pcall(readfile, pathFor(name))
            if ok and type(content) == "string" then
                return content
            end
        end
        if cache[name] then
            local ok, json = pcall(encodeRecord, cache[name], name)
            if ok then
                return json
            end
        end
        return nil
    end

    local function exportString(names)
        if #names == 1 then
            local json = recordJson(names[1])
            return json and (REC_PREFIX .. uiState.b64enc(names[1] .. "\n" .. json)) or nil
        end
        local list = {}
        for _, name in ipairs(names) do
            local json = recordJson(name)
            if json then
                list[#list + 1] = { name = name, json = json }
            end
        end
        if #list == 0 then
            return nil
        end
        return RECS_PREFIX .. uiState.b64enc(HttpService:JSONEncode(list))
    end

    local function importRecordJson(name, json)
        local rec = decodeRecord(json)
        if not rec then
            return nil
        end
        local final = uniqueName(cleanName(name))
        if saveRecord(final, rec) == "failed" then
            return nil
        end
        return final
    end

    -- zwraca liczbe zaimportowanych nagran (pojedyncze nagranie lub paczka)
    local function importString(str)
        local count = 0
        if str:sub(1, #REC_PREFIX) == REC_PREFIX then
            local raw = uiState.b64dec(str:sub(#REC_PREFIX + 1))
            local name, json = raw:match("^([^\n]*)\n(.*)$")
            if name and json and importRecordJson(name, json) then
                count = 1
            end
        elseif str:sub(1, #RECS_PREFIX) == RECS_PREFIX then
            local okDec, list = pcall(function()
                return HttpService:JSONDecode(uiState.b64dec(str:sub(#RECS_PREFIX + 1)))
            end)
            if okDec and type(list) == "table" then
                for _, item in ipairs(list) do
                    if type(item) == "table" and type(item.name) == "string"
                        and type(item.json) == "string"
                        and importRecordJson(item.name, item.json)
                    then
                        count += 1
                    end
                end
            end
        end
        return count
    end

    exportRecords = function(names)
        if #names == 0 then
            setStatus("Nothing to export")
            return
        end
        local str = exportString(names)
        if not str then
            setStatus("Export failed: can't read the recording")
            return
        end
        local fileName = (#names == 1 and names[1] or "recordings_all") .. ".txt"
        local savedFile = false
        if hasFS then
            uiState.ensureDir(uiState.EXPORT_DIR)
            savedFile = (pcall(writefile, uiState.EXPORT_DIR .. "/" .. fileName, str))
        end
        local copied = uiState.clipSet(str)
        local label = #names == 1 and ("'" .. names[1] .. "'") or (#names .. " recordings")
        if copied and savedFile then
            setStatus("Exported " .. label .. ": copied + " .. uiState.EXPORT_DIR .. "/" .. fileName)
        elseif copied then
            setStatus("Exported " .. label .. ": copied to clipboard")
        elseif savedFile then
            setStatus("Exported " .. label .. " to " .. uiState.EXPORT_DIR .. "/" .. fileName)
        else
            setStatus("Export failed: no clipboard or file API")
        end
    end

    importRecords = function()
        local sources = {}
        local clip = uiState.clipGet()
        if clip then
            clip = clip:match("^%s*(.-)%s*$")
            if clip:sub(1, #REC_PREFIX) == REC_PREFIX or clip:sub(1, #RECS_PREFIX) == RECS_PREFIX then
                sources[#sources + 1] = { text = clip }
            end
        end
        for _, file in ipairs(uiState.readImportFiles({ REC_PREFIX, RECS_PREFIX })) do
            sources[#sources + 1] = file
        end
        if #sources == 0 then
            setStatus("Nothing to import: copy an export string or put .txt files in " .. uiState.IMPORT_DIR)
            return
        end
        local total = 0
        for _, source in ipairs(sources) do
            local count = importString(source.text)
            total += count
            if count > 0 and source.path then
                pcall(delfile, source.path)
            end
        end
        setStatus(total > 0 and ("Imported " .. total .. " recording(s)") or "Import failed: invalid data")
        refreshList()
    end

    local ioRow = Instance.new("Frame")
    ioRow.Name = "RecTransfer"
    ioRow.LayoutOrder = 5
    ioRow.Size = UDim2.new(1, 0, 0, 30)
    ioRow.BackgroundTransparency = 1
    ioRow.ZIndex = 3
    ioRow.Parent = page

    local exportAllBtn = makeAction("ExportAllButton", "Export all", UDim2.new(0, 0, 0, 0),
        "Copy every recording as one string (also saved to " .. uiState.EXPORT_DIR .. ").")
    exportAllBtn.Parent = ioRow
    exportAllBtn.Activated:Connect(function()
        exportRecords(listNames())
    end)

    local importBtn = makeAction("ImportButton", "Import", UDim2.new(0.5, 2, 0, 0),
        "Import recordings from the clipboard or from .txt files in " .. uiState.IMPORT_DIR .. ".")
    importBtn.Parent = ioRow
    importBtn.Activated:Connect(function()
        importRecords()
    end)

    local function refreshButtons()
        -- ManuL is the only recording control: press once to start retake,
        -- press again to save the replacement over the same recording.
        recBtn.Text = "ManuL"
        recBtn.TextColor3 = recording and Color3.fromRGB(255, 110, 120) or COLORS.text
    end

    onRepaint(refreshButtons)

    local function clearConnections()
        for _, c in ipairs(connections) do
            c:Disconnect()
        end
        connections = {}
    end

    -- klik w panel debugowy nie trafia do nagrania
    local function overPanel(pos)
        if not frame.Visible then
            return false
        end
        local p, s = frame.AbsolutePosition, frame.AbsoluteSize
        return pos.X >= p.X and pos.X <= p.X + s.X and pos.Y >= p.Y and pos.Y <= p.Y + s.Y
    end

    --------------------------------------------------
    -- NAGRYWANIE
    --------------------------------------------------
    local mouseIndex = {
        [Enum.UserInputType.MouseButton1] = 0,
        [Enum.UserInputType.MouseButton2] = 1,
        [Enum.UserInputType.MouseButton3] = 2,
    }

    -- migawka wszystkich aktualnie odtwarzanych animacji postaci
    local function snapshotAnimations()
        local list = {}
        local animator = getAnimator()
        if not animator then
            return list
        end

        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
            local anim = track.Animation
            if anim and anim.AnimationId ~= "" and track.WeightCurrent > 0.001 then
                table.insert(list, {
                    id = anim.AnimationId,
                    name = track.Name,
                    tp = track.TimePosition,
                    w = track.WeightCurrent,
                    sp = track.Speed,
                    loop = track.Looped,
                    pr = track.Priority,
                })
            end
        end
        return list
    end

    local function startRecording(editMode)
        if not recEnabled or recording or replaying or uiState.recApproaching then
            return
        end
        if not getHRP() then
            return
        end

        local offset = 0
        local saveName = nil
        replaceTailFrames, replaceTailEvents = nil, nil
        replaceStart, replaceEnd = nil, nil
        if editMode == "rangeReplace" and editRecord and editName then
            if viewingClip or rangeMode ~= "main" or not rangeA or not rangeB or rangeB <= rangeA then
                setStatus("Set A and B on the main recording first")
                return
            end
            saveName = editName
            local source = editRecord
            offset = rangeA
            replaceStart, replaceEnd = rangeA, rangeB
            replaceTailFrames, replaceTailEvents = {}, {}
            frames, events = {}, {}
            for _, f in ipairs(source.frames) do
                if f.t <= rangeA then
                    frames[#frames + 1] = f
                elseif f.t > rangeB then
                    replaceTailFrames[#replaceTailFrames + 1] = f
                end
            end
            for _, e in ipairs(source.events) do
                if e.t <= rangeA then
                    events[#events + 1] = e
                elseif e.t > rangeB then
                    replaceTailEvents[#replaceTailEvents + 1] = e
                end
            end
        elseif editMode == "spliceNow" and editRecord and editName then
            -- Keep the original route only up to the exact replay position.
            -- Everything after this point is replaced by the new live capture.
            saveName = editName
            local source = editRecord
            offset = math.clamp(replayElapsed, 0, recDuration(source))
            frames, events = {}, {}
            for _, f in ipairs(source.frames) do
                if f.t <= offset then
                    frames[#frames + 1] = f
                end
            end
            for _, e in ipairs(source.events) do
                if e.t <= offset then
                    events[#events + 1] = e
                end
            end
            replaceTailFrames, replaceTailEvents = nil, nil
            replaceStart, replaceEnd = nil, nil
        elseif editMode and editRecord and editName then
            saveName = editName
            local source = editRecord
            offset = editMode == "continue" and recDuration(source) or editTime
            frames, events = {}, {}
            for _, f in ipairs(source.frames) do
                if f.t <= offset then
                    frames[#frames + 1] = f
                end
            end
            for _, e in ipairs(source.events) do
                if e.t <= offset then
                    events[#events + 1] = e
                end
            end
        else
            -- zwykle Record tworzy nowe nagranie, nie nadpisuje zaznaczonego.
            editName, editRecord, editTime = nil, nil, 0
            if timelineRefresh then timelineRefresh() end
            frames, events = {}, {}
        end
        recording = true
        refreshButtons()

        local t0 = os.clock()
        local lastStatus = 0

        -- na samym koncu klatki, gdy kamera ma juz finalna pozycje
        RunService:BindToRenderStep(REC_NAME, Enum.RenderPriority.Last.Value, function()
            local hrp = getHRP()
            if not hrp then
                return
            end

            local now = os.clock()
            table.insert(frames, {
                t = offset + (now - t0),
                chr = hrp.CFrame,
                vel = hrp.AssemblyLinearVelocity,
                anims = snapshotAnimations(),
            })

            if now - lastStatus > 0.2 then
                lastStatus = now
                setStatus(string.format("Recording... %.1fs", now - t0))
            end
        end)

        local function logInput(input, isDown)
            if input.UserInputType ~= Enum.UserInputType.Keyboard then
                return
            end
            if UserInputService:GetFocusedTextBox() then
                return -- nie nagrywa pisania na czacie / w polach UI
            end
            local key = input.KeyCode
            -- tylko W A S D i spacja; klawisz sterujacy Recorderem nigdy nie trafia do nagrania
            if not REC_KEYS[key] or key == uiState.recKey or key == uiState.uiKey then
                return
            end
            table.insert(events, {
                t = offset + (os.clock() - t0), kind = "key",
                down = isDown, key = key,
            })
        end

        -- gameProcessed celowo ignorowane, zeby nie gubic inputow obsluzonych przez Roblox
        table.insert(connections, UserInputService.InputBegan:Connect(function(i)
            logInput(i, true)
        end))
        table.insert(connections, UserInputService.InputEnded:Connect(function(i)
            logInput(i, false)
        end))
    end

    local function stopRecording()
        if not recording then
            return
        end
        recording = false
        RunService:UnbindFromRenderStep(REC_NAME)
        clearConnections()
        refreshButtons()

        if #frames < 2 then
            setStatus("Nothing recorded")
            return
        end

        -- nazwa z pola (lub "Rec N"), zawsze unikalna
        local name = editName and editRecord and editName or uniqueName(cleanName(nameBox.Text))
        if uiAlive and not editRecord then
            nameBox.Text = ""
        end

        if replaceTailFrames and replaceTailEvents and replaceStart and replaceEnd then
            local newDuration = math.max(0, recDuration({ frames = frames }) - replaceStart)
            local tailBase = replaceStart + newDuration
            for _, f in ipairs(replaceTailFrames) do
                frames[#frames + 1] = copyAtTime(f, tailBase + (f.t - replaceEnd))
            end
            for _, e in ipairs(replaceTailEvents) do
                events[#events + 1] = copyAtTime(e, tailBase + (e.t - replaceEnd))
            end
            table.sort(frames, function(a, b) return a.t < b.t end)
            table.sort(events, function(a, b) return a.t < b.t end)
        end
        replaceTailFrames, replaceTailEvents = nil, nil
        replaceStart, replaceEnd = nil, nil

        local result = saveRecord(name, { frames = frames, events = events })
        frames, events = {}, {}
        editRecord = loadRecord(name)
        editName = name
        editTime = recDuration(editRecord)
        if timelineRefresh then timelineRefresh() end

        if result == "failed" then
            setStatus("Save failed (kept in memory only): " .. name)
        elseif result == "memory" then
            setStatus("Saved in memory (no file API): " .. name)
        else
            setStatus("Saved '" .. name .. "' to " .. FOLDER)
        end
        refreshList()
    end

    --------------------------------------------------
    -- REPLAY (VirtualInputManager + animacje)
    --------------------------------------------------
    local heldKeys, heldMouse = {}, {}
    local virtualPending = {} -- key -> lista czasow wyslanych przez replay eventow (zeby blokada ich nie wycinala)

    local function sendEvent(e)
        if e.kind == "key" then
            if e.key == uiState.recKey then
                return -- klawisz sterujacy Recorderem nie jest odtwarzany
            end
            heldKeys[e.key] = e.down or nil
            local list = virtualPending[e.key]
            if not list then
                list = {}
                virtualPending[e.key] = list
            end
            table.insert(list, os.clock())
            pcall(function()
                VirtualInputManager:SendKeyEvent(e.down, e.key, false, game)
            end)
        elseif e.kind == "mouse" then
            heldMouse[e.button] = e.down and e.mouse or nil
            pcall(function()
                VirtualInputManager:SendMouseMoveEvent(e.mouse.X, e.mouse.Y, game)
                VirtualInputManager:SendMouseButtonEvent(e.mouse.X, e.mouse.Y, e.button, e.down, game, 0)
            end)
        elseif e.kind == "wheel" then
            pcall(function()
                VirtualInputManager:SendMouseWheelEvent(e.mouse.X, e.mouse.Y, e.forward, game)
            end)
        end
    end

    --------------------------------------------------
    -- BLOKADA MANUALNEGO INPUTU (dochodzenie do startu + replay)
    --------------------------------------------------
    local BLOCK_ACTION = "DUELS_RecInputBlock"
    local blockKeys = {
        Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.Space,
        Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.Left, Enum.KeyCode.Right,
        Enum.KeyCode.Thumbstick1, Enum.KeyCode.ButtonA,
    }
    local inputBlocked = false

    -- eventy z VirtualInputManager (replay) przepuszczamy, prawdziwe klawisze wycinamy
    local function blockHandler(_, state, input)
        if not inputBlocked then
            return Enum.ContextActionResult.Pass
        end
        local key = input.KeyCode
        local list = virtualPending[key]
        if list then
            local now = os.clock()
            while list[1] and now - list[1] > 0.3 do
                table.remove(list, 1)
            end
            if list[1] then
                table.remove(list, 1)
                return Enum.ContextActionResult.Pass -- to nasz event z replaya
            end
        end
        -- puszczenie klawisza wcisnietego jeszcze przed blokada: przepusc (zeby nie zostal "zawieszony"),
        -- chyba ze to klawisz, ktory replay akurat trzyma
        if state == Enum.UserInputState.End and not heldKeys[key] then
            return Enum.ContextActionResult.Pass
        end
        return Enum.ContextActionResult.Sink
    end

    local function setInputBlock(on)
        on = on and true or false
        if on == inputBlocked then
            return
        end
        inputBlocked = on
        if on then
            pcall(function()
                ContextActionService:BindActionAtPriority(
                    BLOCK_ACTION, blockHandler, false,
                    Enum.ContextActionPriority.High.Value + 100,
                    table.unpack(blockKeys)
                )
            end)
        else
            pcall(function()
                ContextActionService:UnbindAction(BLOCK_ACTION)
            end)
            table.clear(virtualPending)
        end
    end

    local function unlockInput()
        setInputBlock(false)
    end

    -- puszcza wszystko, co zostalo wcisniete (przy Stop / koncu replaya)
    local function releaseAll()
        for key in pairs(heldKeys) do
            pcall(function()
                VirtualInputManager:SendKeyEvent(false, key, false, game)
            end)
        end
        for button, pos in pairs(heldMouse) do
            pcall(function()
                VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, button, false, game, 0)
            end)
        end
        heldKeys, heldMouse = {}, {}
    end

    local oldCamType
    local replayTracks, ownedTracks = {}, {} -- id -> track | false ; track -> true
    local animateScript

    local function stopReplay(finished)
        if not replaying then
            return
        end
        replaying = false
        RunService:UnbindFromRenderStep(REPLAY_NAME)
        releaseAll()
        unlockInput()

        for _, track in pairs(replayTracks) do
            if track then
                track:Stop(0)
            end
        end
        replayTracks, ownedTracks = {}, {}

        if animateScript and animateScript.Parent then
            animateScript.Disabled = false -- domyslne animacje wracaja
        end
        animateScript = nil

        refreshButtons()
        setStatus(finished and "Replay finished" or "Replay stopped")
    end

    -- odtwarza nagrane animacje dokladnie tak, jak byly w danej klatce
    local function applyAnimations(a, t)
        local animator = getAnimator()
        if not animator then
            return
        end

        local want = {}
        for _, rec in ipairs(a.anims) do
            want[rec.id] = true

            local track = replayTracks[rec.id]
            if track == nil then
                local anim = Instance.new("Animation")
                anim.Name = "Replay_" .. rec.name
                anim.AnimationId = rec.id
                local ok, tr = pcall(function()
                    return animator:LoadAnimation(anim)
                end)
                track = ok and tr or false
                replayTracks[rec.id] = track
                if track then
                    ownedTracks[track] = true
                end
            end

            if track then
                local w = math.max(rec.w, 0.001)
                if not track.IsPlaying then
                    track.Priority = rec.pr
                    track.Looped = rec.loop
                    track:Play(0, w, 0) -- predkosc 0: moment trwania ustawiamy recznie
                end
                track:AdjustWeight(w, 0)

                local tp = rec.tp + (t - a.t) * rec.sp
                local len = track.Length
                if len > 0 then
                    if rec.loop then
                        tp = tp % len
                    else
                        tp = math.clamp(tp, 0, len)
                    end
                end
                track.TimePosition = tp
            end
        end

        -- zatrzymaj nagrane animacje, ktorych nie ma w tej klatce
        for id, track in pairs(replayTracks) do
            if track and not want[id] and track.IsPlaying then
                track:Stop(0)
            end
        end

        -- zatrzymaj wszystko obce (domyslne animacje, animacje z gry)
        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
            if not ownedTracks[track] then
                track:Stop(0)
            end
        end
    end

    local beginReplay -- forward (wlasciwy replay, wolany po dojsciu do startu)
    local approachToken = 0

    local function getHumanoid()
        local char = player.Character
        return char and char:FindFirstChildOfClass("Humanoid")
    end

    -- przerywa dochodzenie do startu (stoi w miejscu)
    local function cancelApproach(message)
        if not uiState.recApproaching then
            return
        end
        uiState.recApproaching = false
        approachToken += 1
        unlockInput()
        local hrp, hum = getHRP(), getHumanoid()
        if hrp and hum then
            hum:MoveTo(hrp.Position)
        end
        if message then
            setStatus(message)
        end
    end

    startReplay = function(recName)
        if not recEnabled or recording or replaying or uiState.recApproaching then
            return
        end

        local rec = loadRecord(recName)
        if not rec or #rec.frames < 2 then
            setStatus("Can't load '" .. tostring(recName) .. "'")
            return
        end

        local hrp, hum = getHRP(), getHumanoid()
        if not hrp or not hum then
            return
        end

        local target = rec.frames[1].chr.Position
        local dist = (hrp.Position - target).Magnitude

        -- za daleko od poczatku nagrania: nic sie nie dzieje
        if dist > MAX_START_DISTANCE then
            setStatus(string.format("Too far from the start (%.0f studs, max %d)", dist, MAX_START_DISTANCE))
            return
        end

        -- juz na miejscu: od razu start
        if dist <= START_RADIUS then
            beginReplay(recName, rec)
            return
        end

        -- dosc blisko: dojdz do startu, dopiero wtedy odtwarzaj
        uiState.recApproaching = true
        approachToken += 1
        local token = approachToken
        local startedAt = os.clock()
        setInputBlock(true)

        task.spawn(function()
            while uiState.recApproaching and token == approachToken and uiAlive do
                local h, hm = getHRP(), getHumanoid()
                if not h or not hm then
                    cancelApproach("Approach cancelled (no character)")
                    return
                end

                local d = (h.Position - target).Magnitude
                if d <= START_RADIUS then
                    uiState.recApproaching = false
                    hm:MoveTo(h.Position)
                    beginReplay(recName, rec)
                    return
                end

                if os.clock() - startedAt > APPROACH_TIMEOUT then
                    cancelApproach("Couldn't reach the start of '" .. recName .. "'")
                    return
                end

                hm:MoveTo(target)
                setStatus(string.format("Walking to start of '%s' (%.0f studs)", recName, d))
                RunService.Heartbeat:Wait()
            end
        end)
    end

    beginReplay = function(recName, rec)
        if recording or replaying then
            return
        end

        local hrp = getHRP()
        if not hrp then
            unlockInput()
            return
        end

        local fr, ev = rec.frames, rec.events

        replaying = true
        replayElapsed, activeReplayName = 0, recName
        setInputBlock(true) -- od teraz manualny input (WASD / spacja / drazek) jest blokowany
        replayTracks, ownedTracks = {}, {}
        refreshButtons()

        -- wylacz domyslny skrypt animacji na czas replaya
        animateScript = player.Character and player.Character:FindFirstChild("Animate")
        if animateScript then
            animateScript.Disabled = true
        end

        -- bez teleportu na starcie: postac juz podeszla do miejsca startu pieszo

        local fi, ei = 1, 1
        local t0 = os.clock()
        local lastStatus = 0
        local total = fr[#fr].t

        -- tuz PRZED przetwarzaniem inputow, zeby ruch liczyl sie wzgledem wlasciwej kamery
        RunService:BindToRenderStep(REPLAY_NAME, Enum.RenderPriority.Input.Value - 1, function()
            local hrp = getHRP()
            if not hrp then
                stopReplay(false)
                return
            end
            local t = os.clock() - t0
            replayElapsed = math.clamp(t, 0, total)

            while fi < #fr - 1 and fr[fi + 1].t <= t do
                fi = fi + 1
            end
            local a, b = fr[fi], fr[fi + 1]
            local alpha = math.clamp((t - a.t) / math.max(b.t - a.t, 1e-4), 0, 1)

            -- postac: korekta do nagranej trasy (inputy i tak leca naprawde)
            if SNAP_CHARACTER then
                hrp.CFrame = a.chr:Lerp(b.chr, alpha)
                hrp.AssemblyLinearVelocity = a.vel:Lerp(b.vel, alpha)
            end

            -- animacje 1:1 z nagrania
            applyAnimations(a, t)

            -- klawisze (W A S D, spacja)
            while ei <= #ev and ev[ei].t <= t + INPUT_LEAD do
                sendEvent(ev[ei])
                ei = ei + 1
            end

            local now = os.clock()
            if now - lastStatus > 0.2 then
                lastStatus = now
                setStatus(string.format("Replaying '%s' %.1fs / %.1fs", recName, math.min(t, total), total))
            end

            if t >= total and ei > #ev then
                stopReplay(true)
            end
        end)
    end

    --------------------------------------------------
    -- STEROWANIE
    --------------------------------------------------
    local function stopAll()
        if uiState.recApproaching then
            cancelApproach("Approach cancelled")
        end
        if recording then
            stopRecording()
        end
        if replaying then
            stopReplay(false)
        end
    end

    local wasCapturing = false -- czy w poprzedniej klatce trwalo przypisywanie klawisza

    local function autoTick()
        wasCapturing = uiState.capturing ~= nil
        if recording or replaying or uiState.recApproaching or next(autoStart) == nil then
            return
        end
        local hrp = getHRP()
        if not hrp then
            return
        end

        local best, bestDist
        for name, pos in pairs(autoStart) do
            local d = (hrp.Position - pos).Magnitude
            if d > AUTO_REARM then
                autoArmed[name] = true
            end
            if autoArmed[name] and d <= AUTO_RADIUS and (not bestDist or d < bestDist) then
                best, bestDist = name, d
            end
        end

        if best then
            autoArmed[best] = false
            setStatus("Auto: starting '" .. best .. "'")
            startReplay(best)
        end
    end

    local function toggleByKey()
        local message
        if uiState.recApproaching then
            cancelApproach("Approach cancelled")
            message = "Approach cancelled"
        elseif replaying then
            stopReplay(false)
            message = "Replay stopped"
        elseif recording then
            stopRecording()
            message = "Recording stopped"
        else
            startRecording()
            if recording then
                message = "Recording started"
            end
        end
        if message and uiState.notify then
            pcall(uiState.notify, message)
        end
    end

    local keyConn = UserInputService.InputBegan:Connect(function(input)
        if not recEnabled then
            return
        end
        -- przypisywanie klawisza (takze to, ktore wlasnie sie skonczylo) nie odpala nagrywania
        if wasCapturing or uiState.capturing then
            return
        end
        if UserInputService:GetFocusedTextBox() then
            return
        end
        if uiState.matchesBind(input, uiState.recKey) then
            toggleByKey()
        end
    end)

    -- blokada: polprzezroczysta nakladka na wszystko pod togglem (pochlania klikniecia)
    local lockOverlay = Instance.new("Frame")
    lockOverlay.Name = "RecLock"
    lockOverlay.Position = UDim2.fromOffset(12, 42) -- padding strony (8 + 12) + toggle 30 + odstep 4
    lockOverlay.Size = UDim2.new(1, -24, 1, -50)
    lockOverlay.BackgroundColor3 = COLORS.panel
    lockOverlay.BackgroundTransparency = 0.35
    lockOverlay.BorderSizePixel = 0
    lockOverlay.Active = true
    lockOverlay.ZIndex = 50
    lockOverlay.Visible = false
    lockOverlay.Parent = uiState.content
    addCorner(lockOverlay, 6)

    local lockLabel = Instance.new("TextLabel")
    lockLabel.Size = UDim2.new(1, -16, 0, 40)
    lockLabel.AnchorPoint = Vector2.new(0.5, 0.5)
    lockLabel.Position = UDim2.fromScale(0.5, 0.5)
    lockLabel.BackgroundTransparency = 1
    lockLabel.FontFace = FontKit.Medium
    lockLabel.TextSize = 13
    lockLabel.TextWrapped = true
    lockLabel.TextColor3 = COLORS.muted
    lockLabel.Text = "Locked - turn on the Recorder toggle above to unlock this tab"
    lockLabel.ZIndex = 51
    lockLabel.Parent = lockOverlay

    onRepaint(function()
        lockOverlay.BackgroundColor3 = COLORS.panel
        lockLabel.TextColor3 = COLORS.muted
    end)

    local lockToken = 0
    local function syncLock(animate)
        lockToken += 1
        local mine = lockToken
        local show = page.Visible and not recEnabled
        if show then
            lockOverlay.BackgroundTransparency = 0.35
            lockLabel.TextTransparency = 0
            lockOverlay.Visible = true
        elseif animate and lockOverlay.Visible then
            TweenService:Create(lockOverlay, TWEEN_FAST, { BackgroundTransparency = 1 }):Play()
            TweenService:Create(lockLabel, TWEEN_FAST, { TextTransparency = 1 }):Play()
            task.delay(0.2, function()
                if lockToken == mine then
                    lockOverlay.Visible = false
                end
            end)
        else
            lockOverlay.Visible = false
        end
    end
    page:GetPropertyChangedSignal("Visible"):Connect(function()
        syncLock(false)
    end)

    setEnabled = function(state, silent)
        state = state and true or false
        if state == recEnabled then
            return
        end
        recEnabled = state
        uiState.recEnabled = state
        recToggleUpdate(state)

        if state then
            if not autoConn then
                autoConn = RunService.Heartbeat:Connect(autoTick)
            end
            setStatus(hasFS and "Idle" or "No file API - recordings kept in memory only")
        else
            if autoConn then
                autoConn:Disconnect()
                autoConn = nil
            end
            stopAll()
            for name in pairs(autoStart) do
                autoStart[name], autoArmed[name] = nil, nil
            end
            refreshList()
            setStatus("Recorder disabled - turn it on above")
        end

        syncLock(true)
        if not silent then
            saveBlacklist()
        end
    end
    uiState.recSetEnabled = setEnabled

    recToggleBtn.Activated:Connect(function()
        setEnabled(not recEnabled)
        notifyToggle("Recorder enabled", "Recorder disabled", recEnabled)
    end)

    recBtn.Activated:Connect(function()
        -- Two-press ManuL workflow:
        -- first press during playback keeps the original prefix and starts a new tail;
        -- second press ends capture and saves it over the same recording name.
        if recording then
            stopRecording()
            return
        end

        if replaying then
            local targetName = activeReplayName
            local targetRecord = targetName and loadRecord(targetName)
            if not targetRecord then
                setStatus("Can't load the replayed recording for retake")
                return
            end

            local retakeTime = replayElapsed
            editName, editRecord, editTime = targetName, targetRecord, retakeTime
            stopReplay(false)
            startRecording("spliceNow")
            if recording then
                setStatus("ManuL: replacing the end of '" .. targetName .. "' from " ..
                    formatRecTime(retakeTime) .. ". Press ManuL again to save.")
            end
            return
        end

        -- Outside replay, the same button starts a new recording;
        -- the next press saves it.
        startRecording()
        if recording then
            setStatus("Recording new route. Press ManuL again to save.")
        end
    end)
    continueBtn.Activated:Connect(function()
        if editRecord and not recording then
            startRecording("continue")
        end
    end)
    replaceBtn.Activated:Connect(function()
        if editRecord and not recording then
            startRecording("replace")
        end
    end)
    rerecordBtn.Activated:Connect(function()
        if recording then
            setStatus("Stop the current recording first")
            return
        end
        if not editRecord or viewingClip then
            setStatus("Click Edit on the main recording first")
            return
        end
        if rangeMode ~= "main" or not rangeA or not rangeB or rangeB <= rangeA then
            setStatus("Set A and B on the timeline first")
            return
        end
        editTime = rangeA
        startRecording("rangeReplace")
        if recording then
            setStatus("Re-recording A-B from " .. formatRecTime(rangeA) .. ". Press Stop when finished.")
        end
    end)
    stopBtn.Activated:Connect(stopAll)

    -- Unload niszczy gui -> posprzataj (puszcza klawisze, przywraca kamere i animacje)
    gui.Destroying:Connect(function()
        if autoConn then
            autoConn:Disconnect()
            autoConn = nil
        end
        keyConn:Disconnect()
        stopAll()
        uiAlive = false
    end)

    if recEnabled then
        autoConn = RunService.Heartbeat:Connect(autoTick)
    else
        setStatus("Recorder disabled - turn it on above")
    end
    syncLock(false)

    refreshList()
    if timelineRefresh then timelineRefresh() end
end)()

--------------------------------------------------
-- CONFIG MANAGER (Settings tab: save / load / delete / export / import / load on startup)
--------------------------------------------------
-- A config is the same data the script already persists (colors, UI, keybinds,
-- blacklist) plus a snapshot of the feature toggles. Files: SJN7_Configs/<name>.cfg
-- Export string: "SJN7CFG1:" .. base64(name .. "\n" .. config text)
;(function()
    local FOLDER = "SJN7_Configs"
    local AUTOLOAD_FILE = FOLDER .. "/_autoload.txt"
    local CFG_PREFIX = "SJN7CFG1:"

    local group = uiState.createGroup("Config Manager", -1, true)

    local hasFS = type(writefile) == "function" and type(readfile) == "function"
        and type(isfile) == "function" and type(listfiles) == "function"
        and type(delfile) == "function" and type(isfolder) == "function"
        and type(makefolder) == "function"

    local function makeLabel(order, text)
        local label = Instance.new("TextLabel")
        label.LayoutOrder = order
        label.Size = UDim2.new(1, 0, 0, 22)
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.BuilderSans
        label.TextSize = 12
        label.TextColor3 = COLORS.muted
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.Text = text
        label.ZIndex = 4
        label.Parent = group
        onRepaint(function()
            label.TextColor3 = COLORS.muted
        end)
        return label
    end

    if not hasFS then
        makeLabel(1, "Needs writefile / readfile / listfiles - not available in this executor.")
        return
    end

    uiState.ensureDir(FOLDER)
    uiState.ensureDir(uiState.EXPORT_DIR)
    uiState.ensureDir(uiState.IMPORT_DIR)

    --------------------------------------------------
    -- storage
    --------------------------------------------------
    local function cleanName(text)
        local t = tostring(text or "")
        t = t:gsub("[^%w _%-%.]", "")
        t = t:match("^%s*(.-)%s*$") or ""
        return t:sub(1, 40)
    end

    local function pathFor(name)
        return FOLDER .. "/" .. name .. ".cfg"
    end

    local function fileExists(path)
        local ok, result = pcall(isfile, path)
        return ok and result == true
    end

    local function sortKey(name)
        return (name:lower():gsub("%d+", function(d)
            return string.rep("0", math.max(0, 8 - #d)) .. d
        end))
    end

    local function listConfigs()
        local names = {}
        local ok, files = pcall(listfiles, FOLDER)
        if ok and type(files) == "table" then
            for _, path in ipairs(files) do
                local name = tostring(path):match("([^/\\]+)%.cfg$")
                if name then
                    names[#names + 1] = name
                end
            end
        end
        table.sort(names, function(a, b)
            return sortKey(a) < sortKey(b)
        end)
        return names
    end

    local function readAutoload()
        if not fileExists(AUTOLOAD_FILE) then
            return nil
        end
        local ok, text = pcall(readfile, AUTOLOAD_FILE)
        if not ok or type(text) ~= "string" then
            return nil
        end
        local name = cleanName(text)
        if name ~= "" and fileExists(pathFor(name)) then
            return name
        end
        return nil
    end

    local function writeAutoload(name)
        if name then
            pcall(writefile, AUTOLOAD_FILE, name)
        elseif fileExists(AUTOLOAD_FILE) then
            pcall(delfile, AUTOLOAD_FILE)
        end
    end

    local function saveConfig(name)
        return (pcall(writefile, pathFor(name), uiState.buildConfigText(true)))
    end

    local function loadConfig(name)
        if not fileExists(pathFor(name)) then
            return false
        end
        local ok, text = pcall(readfile, pathFor(name))
        if not ok or type(text) ~= "string" or not uiState.applyConfigText then
            return false
        end
        return (pcall(uiState.applyConfigText, text))
    end

    local function deleteConfig(name)
        if fileExists(pathFor(name)) then
            pcall(delfile, pathFor(name))
        end
        if readAutoload() == nil and fileExists(AUTOLOAD_FILE) then
            writeAutoload(nil)
        end
    end

    local function exportString(name)
        if not fileExists(pathFor(name)) then
            return nil
        end
        local ok, text = pcall(readfile, pathFor(name))
        if not ok or type(text) ~= "string" then
            return nil
        end
        return CFG_PREFIX .. uiState.b64enc(name .. "\n" .. text)
    end

    -- returns the stored name, or nil when the string is not a valid config
    local function importConfigString(str)
        local raw = uiState.b64dec(str:sub(#CFG_PREFIX + 1))
        local name, text = raw:match("^([^\n]*)\n(.*)$")
        if not name or not text or #text > 400000 then
            return nil
        end
        if not (text:find("[color]", 1, true) or text:find("[ui]", 1, true)) then
            return nil
        end
        name = cleanName(name)
        if name == "" then
            name = "Imported"
        end
        local final, n = name, 2
        while fileExists(pathFor(final)) do
            final = name .. " (" .. n .. ")"
            n += 1
        end
        if not pcall(writefile, pathFor(final), text) then
            return nil
        end
        return final
    end

    --------------------------------------------------
    -- UI
    --------------------------------------------------
    local nameBox = Instance.new("TextBox")
    nameBox.Name = "ConfigName"
    nameBox.LayoutOrder = 1
    nameBox.Size = UDim2.new(1, 0, 0, 28)
    nameBox.BackgroundColor3 = COLORS.option
    nameBox.BorderSizePixel = 0
    nameBox.Font = Enum.Font.BuilderSans
    nameBox.TextSize = 13
    nameBox.TextColor3 = COLORS.text
    nameBox.PlaceholderText = "Config name"
    nameBox.PlaceholderColor3 = COLORS.muted
    nameBox.TextXAlignment = Enum.TextXAlignment.Left
    nameBox.ClearTextOnFocus = false
    nameBox.Text = ""
    nameBox.ZIndex = 4
    nameBox.Parent = group
    addCorner(nameBox, 6)
    addStroke(nameBox, 0.4)
    do
        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 8)
        pad.PaddingRight = UDim.new(0, 8)
        pad.Parent = nameBox
    end
    onRepaint(function()
        nameBox.BackgroundColor3 = COLORS.option
        nameBox.TextColor3 = COLORS.text
        nameBox.PlaceholderColor3 = COLORS.muted
    end)

    local function makeButtonRow(order, labels, tooltips)
        local row = Instance.new("Frame")
        row.LayoutOrder = order
        row.Size = UDim2.new(1, 0, 0, 28)
        row.BackgroundTransparency = 1
        row.ZIndex = 3
        row.Parent = group
        local count = #labels
        local buttons = {}
        for i, text in ipairs(labels) do
            local button = Instance.new("TextButton")
            button.Position = UDim2.new((i - 1) / count, i == 1 and 0 or 2, 0, 0)
            button.Size = UDim2.new(1 / count, -2, 1, 0)
            button.BackgroundColor3 = COLORS.option
            button.BorderSizePixel = 0
            button.AutoButtonColor = false
            button.FontFace = FontKit.SemiBold
            button.TextSize = 13
            button.TextColor3 = COLORS.text
            button.Text = text
            button.ZIndex = 4
            button.Parent = row
            addCorner(button, 6)
            addStroke(button, 0.4)
            addPressEffect(button)
            if tooltips and tooltips[i] then
                uiState.attachTooltip(button, tooltips[i])
            end
            buttons[i] = button
        end
        onRepaint(function()
            for _, button in ipairs(buttons) do
                button.BackgroundColor3 = COLORS.option
            end
        end)
        return buttons
    end

    local mainButtons = makeButtonRow(2, { "Save", "Load", "Delete" }, {
        "Save the current settings, colors, keybinds and toggles under this name (overwrites).",
        "Load this config and apply it right away.",
        "Delete this config. Click twice to confirm.",
    })
    local saveBtn, loadBtn, deleteBtn = mainButtons[1], mainButtons[2], mainButtons[3]
    local deleteColor = Color3.fromRGB(255, 125, 135)
    deleteBtn.TextColor3 = deleteColor

    local listFrame = Instance.new("ScrollingFrame")
    listFrame.Name = "ConfigList"
    listFrame.LayoutOrder = 3
    listFrame.Size = UDim2.new(1, 0, 0, 104)
    listFrame.BackgroundColor3 = COLORS.option
    listFrame.BorderSizePixel = 0
    listFrame.ZIndex = 4
    listFrame.ScrollingDirection = Enum.ScrollingDirection.Y
    listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    listFrame.ScrollBarThickness = 3
    listFrame.ScrollBarImageColor3 = COLORS.accent
    listFrame.ScrollBarImageTransparency = 0.3
    listFrame.Parent = group
    addCorner(listFrame, 6)
    do
        local layout = Instance.new("UIListLayout")
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Padding = UDim.new(0, 3)
        layout.Parent = listFrame
        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 4)
        pad.PaddingBottom = UDim.new(0, 4)
        pad.PaddingLeft = UDim.new(0, 4)
        pad.PaddingRight = UDim.new(0, 8)
        pad.Parent = listFrame
    end
    onRepaint(function()
        listFrame.BackgroundColor3 = COLORS.option
        listFrame.ScrollBarImageColor3 = COLORS.accent
    end)

    local transferButtons = makeButtonRow(4, { "Export", "Import", "Startup: Off" }, {
        "Copy this config as a shareable string (also saved to " .. uiState.EXPORT_DIR .. ").",
        "Import from the box below, the clipboard, or .txt files in " .. uiState.IMPORT_DIR .. ".",
        "Load the selected config automatically every time the script starts.",
    })
    local exportBtn, importBtn, startupBtn = transferButtons[1], transferButtons[2], transferButtons[3]

    local importBox = Instance.new("TextBox")
    importBox.Name = "ConfigImportBox"
    importBox.LayoutOrder = 5
    importBox.Size = UDim2.new(1, 0, 0, 28)
    importBox.BackgroundColor3 = COLORS.option
    importBox.BorderSizePixel = 0
    importBox.Font = Enum.Font.BuilderSans
    importBox.TextSize = 12
    importBox.TextColor3 = COLORS.text
    importBox.PlaceholderText = "Paste an exported config string (or leave empty to use the clipboard)"
    importBox.PlaceholderColor3 = COLORS.muted
    importBox.TextXAlignment = Enum.TextXAlignment.Left
    importBox.TextTruncate = Enum.TextTruncate.AtEnd
    importBox.ClearTextOnFocus = false
    importBox.Text = ""
    importBox.ZIndex = 4
    importBox.Parent = group
    addCorner(importBox, 6)
    addStroke(importBox, 0.4)
    do
        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 8)
        pad.PaddingRight = UDim.new(0, 8)
        pad.Parent = importBox
    end
    onRepaint(function()
        importBox.BackgroundColor3 = COLORS.option
        importBox.TextColor3 = COLORS.text
        importBox.PlaceholderColor3 = COLORS.muted
    end)

    local statusLabel = makeLabel(6, "Idle")
    local function setStatus(text)
        statusLabel.Text = text
    end

    --------------------------------------------------
    -- list + state
    --------------------------------------------------
    local autoloadName = readAutoload()
    local refreshList

    local function currentName()
        return cleanName(nameBox.Text)
    end

    local function refreshStartup()
        local name = currentName()
        local on = name ~= "" and autoloadName == name
        startupBtn.Text = on and "Startup: On" or "Startup: Off"
        startupBtn.TextColor3 = on and Color3.fromRGB(120, 255, 150) or COLORS.text
    end
    onRepaint(refreshStartup)

    refreshList = function()
        for _, child in ipairs(listFrame:GetChildren()) do
            if child:IsA("GuiObject") then
                child:Destroy()
            end
        end
        local names = listConfigs()
        if #names == 0 then
            local empty = Instance.new("TextLabel")
            empty.LayoutOrder = 1
            empty.Size = UDim2.new(1, 0, 0, 26)
            empty.BackgroundTransparency = 1
            empty.Font = Enum.Font.BuilderSans
            empty.TextSize = 12
            empty.TextColor3 = COLORS.muted
            empty.Text = "No configs yet - type a name and press Save"
            empty.ZIndex = 5
            empty.Parent = listFrame
            return
        end
        local selected = currentName()
        for i, name in ipairs(names) do
            local row = Instance.new("TextButton")
            row.LayoutOrder = i
            row.Size = UDim2.new(1, 0, 0, 26)
            row.BackgroundColor3 = name == selected and COLORS.rowHover or COLORS.row
            row.BorderSizePixel = 0
            row.AutoButtonColor = false
            row.FontFace = FontKit.Medium
            row.TextSize = 13
            row.TextColor3 = COLORS.text
            row.TextXAlignment = Enum.TextXAlignment.Left
            row.TextTruncate = Enum.TextTruncate.AtEnd
            row.Text = (name == autoloadName and "★  " or "") .. name
            row.ZIndex = 5
            row.Parent = listFrame
            addCorner(row, 5)
            addPressEffect(row)
            local pad = Instance.new("UIPadding")
            pad.PaddingLeft = UDim.new(0, 8)
            pad.Parent = row
            row.Activated:Connect(function()
                nameBox.Text = name
            end)
        end
    end

    nameBox:GetPropertyChangedSignal("Text"):Connect(function()
        refreshStartup()
        refreshList()
    end)

    --------------------------------------------------
    -- actions
    --------------------------------------------------
    saveBtn.Activated:Connect(function()
        local name = currentName()
        if name == "" then
            setStatus("Type a name first")
            return
        end
        local existed = fileExists(pathFor(name))
        if saveConfig(name) then
            setStatus((existed and "Updated '" or "Saved '") .. name .. "'")
            if notify then
                pcall(notify, "Config saved: " .. name)
            end
        else
            setStatus("Save failed")
        end
        refreshList()
    end)

    loadBtn.Activated:Connect(function()
        local name = currentName()
        if name == "" or not fileExists(pathFor(name)) then
            setStatus("Pick a saved config to load")
            return
        end
        if loadConfig(name) then
            setStatus("Loaded '" .. name .. "'")
            if notify then
                pcall(notify, "Config loaded: " .. name)
            end
        else
            setStatus("Load failed: '" .. name .. "'")
        end
    end)

    local deleteArmed = 0
    deleteBtn.Activated:Connect(function()
        local name = currentName()
        if name == "" or not fileExists(pathFor(name)) then
            setStatus("Pick a saved config to delete")
            return
        end
        if deleteArmed ~= 0 then
            deleteArmed = 0
            deleteConfig(name)
            if autoloadName == name then
                autoloadName = nil
                writeAutoload(nil)
            end
            deleteBtn.Text = "Delete"
            deleteBtn.TextColor3 = deleteColor
            setStatus("Deleted '" .. name .. "'")
            refreshStartup()
            refreshList()
            return
        end
        deleteArmed = os.clock()
        local mine = deleteArmed
        deleteBtn.Text = "Sure?"
        deleteBtn.TextColor3 = Color3.fromRGB(255, 70, 80)
        task.delay(2.5, function()
            if deleteArmed == mine and deleteBtn.Parent then
                deleteArmed = 0
                deleteBtn.Text = "Delete"
                deleteBtn.TextColor3 = deleteColor
            end
        end)
    end)

    startupBtn.Activated:Connect(function()
        local name = currentName()
        if name == "" or not fileExists(pathFor(name)) then
            setStatus("Pick a saved config first")
            return
        end
        if autoloadName == name then
            autoloadName = nil
            writeAutoload(nil)
            setStatus("Startup load off")
        else
            autoloadName = name
            writeAutoload(name)
            setStatus("'" .. name .. "' loads on startup")
        end
        refreshStartup()
        refreshList()
    end)

    exportBtn.Activated:Connect(function()
        local name = currentName()
        local str = name ~= "" and exportString(name) or nil
        if not str then
            setStatus("Pick a saved config to export")
            return
        end
        local fileName = name .. ".txt"
        uiState.ensureDir(uiState.EXPORT_DIR)
        local savedFile = (pcall(writefile, uiState.EXPORT_DIR .. "/" .. fileName, str))
        local copied = uiState.clipSet(str)
        if copied and savedFile then
            setStatus("Exported '" .. name .. "': copied + " .. uiState.EXPORT_DIR .. "/" .. fileName)
        elseif copied then
            setStatus("Exported '" .. name .. "': copied to clipboard")
        elseif savedFile then
            importBox.Text = str
            setStatus("Exported '" .. name .. "' to " .. uiState.EXPORT_DIR .. "/" .. fileName)
        else
            setStatus("Export failed")
        end
    end)

    importBtn.Activated:Connect(function()
        local sources = {}
        local boxText = importBox.Text:match("^%s*(.-)%s*$")
        if boxText ~= "" then
            sources[1] = { text = boxText }
        else
            local clip = uiState.clipGet()
            if clip then
                clip = clip:match("^%s*(.-)%s*$")
                if clip:sub(1, #CFG_PREFIX) == CFG_PREFIX then
                    sources[#sources + 1] = { text = clip }
                end
            end
            for _, file in ipairs(uiState.readImportFiles({ CFG_PREFIX })) do
                sources[#sources + 1] = file
            end
        end
        if #sources == 0 then
            setStatus("Nothing to import: paste a string, copy one, or use " .. uiState.IMPORT_DIR)
            return
        end
        local imported, failed = {}, 0
        for _, source in ipairs(sources) do
            local name = source.text:sub(1, #CFG_PREFIX) == CFG_PREFIX
                and importConfigString(source.text) or nil
            if name then
                imported[#imported + 1] = name
                if source.path then
                    pcall(delfile, source.path)
                end
            else
                failed += 1
            end
        end
        if #imported > 0 then
            importBox.Text = ""
            nameBox.Text = imported[#imported]
            setStatus("Imported " .. table.concat(imported, ", ") .. (failed > 0 and (" (" .. failed .. " invalid)") or ""))
        else
            setStatus("Import failed: invalid config string")
        end
        refreshList()
    end)

    -- Minimal interface: status, one ManuL button, and saved recordings.
    -- ManuL press 1 starts the retake at the current replay position;
    -- ManuL press 2 saves the new tail over the original recording.
    for _, child in ipairs(page:GetChildren()) do
        if child:IsA("GuiObject") then
            child.Visible = child == statusLabel or child == buttonRow or child == listFrame
        end
    end
    statusLabel.LayoutOrder = 1
    buttonRow.LayoutOrder = 2
    buttonRow.Size = UDim2.new(1, 0, 0, 34)
    listFrame.LayoutOrder = 3
    listFrame.Size = UDim2.new(1, 0, 0, 220)
    recBtn.Size = UDim2.new(1, 0, 1, 0)
    recBtn.Position = UDim2.new(0, 0, 0, 0)
    recBtn.Text = "ManuL"
    stopBtn.Visible = false

    refreshStartup()
    refreshList()

    -- load on startup: runs once the whole UI above exists
    if autoloadName then
        task.defer(function()
            task.wait(0.3)
            if uiState.applyConfigText and loadConfig(autoloadName) then
                setStatus("Loaded '" .. autoloadName .. "' on startup")
                nameBox.Text = autoloadName
            end
        end)
    end
end)()
