if not LPH_OBFUSCATED then
    LPH_ENCSTR = function(value) return value end
    LPH_ATTRIBUTES = function() end
    VM = function() end
    PRESET = function() end
    ONYX = "ONYX"
    FAST = "FAST"
    BALANCED = "BALANCED"
    NONE = "NONE"
end

local function runLoader()
LPH_ATTRIBUTES(VM(NONE))
-- Mexus: trava por Key em vez de ID. Key errada ou ausente = imagem fica na tela e nada carrega.
local FIXED_KEY = "MEXUS2026"
local inputKey = tostring(getgenv().script_key or getgenv().Key or "")
local hold = inputKey ~= FIXED_KEY
-- MARU_SPLASH_BEGIN: centre-screen image on run, removed 10 s after run (owner 2026-12-14)
task.spawn(function()
    local startedAt = tick()
    pcall(function()
        if type(getcustomasset) ~= "function" or type(writefile) ~= "function" then return end
        local path = "MaruHub/splash_mexus_S455ZFmn.png"
        if not (type(isfile) == "function" and isfile(path)) then
            local req = (type(request) == "function" and request)
                or (type(http_request) == "function" and http_request)
                or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
                or (type(http) == "table" and type(http.request) == "function" and http.request)
                or (type(fluxus) == "table" and type(fluxus.request) == "function" and fluxus.request)
            if type(req) ~= "function" then return end
            local res = req({ Url = "https://i.ibb.co/S455ZFmn/file-0000000010c8920e8e4248ed78b81b26-converted.png", Method = "GET" })
            if type(res) ~= "table" or res.StatusCode ~= 200 or type(res.Body) ~= "string" or #res.Body < 100 then return end
            if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder("MaruHub") then makefolder("MaruHub") end
            writefile(path, res.Body)
        end
        local left = 10 - (tick() - startedAt)
        if left <= 0 and not hold then return end
        local gui = Instance.new("ScreenGui")
        gui.Name = "MaruSplash"
        gui.IgnoreGuiInset = true
        gui.ResetOnSpawn = false
        gui.DisplayOrder = 999999
        local img = Instance.new("ImageLabel")
        img.AnchorPoint = Vector2.new(0.5, 0.5)
        img.Position = UDim2.fromScale(0.5, 0.5)
        img.Size = UDim2.fromScale(0.5, 0.5)
        img.BackgroundTransparency = 1
        img.ScaleType = Enum.ScaleType.Fit
        img.Image = getcustomasset(path)
        img.Parent = gui
        gui.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
        if not hold then task.delay(left, function() pcall(function() gui:Destroy() end) end) end
    end)
end)
-- MARU_SPLASH_END
if hold then return end

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function halt(message)
    LPH_ATTRIBUTES(VM(NONE))
    message = tostring(message or "")

    if message == "" or message == "nil" then
        message = "Access denied"
    end

    pcall(function()
        LPH_ATTRIBUTES(VM(NONE))
        LocalPlayer:Kick(message)
    end)

    while true do
        pcall(function()
            LPH_ATTRIBUTES(VM(NONE))
            local CoreGui = game:GetService("CoreGui")
            local pg = CoreGui:FindFirstChild("RobloxPromptGui")
            local overlay = pg and pg:FindFirstChild("promptOverlay")
            local ep = overlay and overlay:FindFirstChild("ErrorPrompt")

            if ep then
                local titleFrame = ep:FindFirstChild("TitleFrame")
                local messageArea = ep:FindFirstChild("MessageArea")

                local et = titleFrame and titleFrame:FindFirstChild("ErrorTitle")

                local errorFrame = messageArea and messageArea:FindFirstChild("ErrorFrame")
                local em = errorFrame and errorFrame:FindFirstChild("ErrorMessage")

                if et then
                    et.Text = "Whitelist Alert"
                end

                if em then
                    em.Text = message
                end
            end
        end)

        task.wait(0.2)
    end
end

do
    local UIS = game:GetService("UserInputService")
    local plat; pcall(function() plat = UIS:GetPlatform() end)
    local wrongPlatform = (plat == Enum.Platform.Windows or plat == Enum.Platform.OSX)
        or (UIS.KeyboardEnabled and UIS.MouseEnabled and not UIS.TouchEnabled)
    if wrongPlatform then halt("This is the Mobile version � run the PC script on desktop") end
end

local function loadUrl(url)
    LPH_ATTRIBUTES(VM(NONE))
    local compile = loadstring
    local inspect = type(debug) == "table" and debug.info
    local hookCheck = isfunctionhooked
    local guardIdentifyExecutor = identifyexecutor
    local guardType, guardCall = type, pcall
    local guardSetMeta = setmetatable
    local guardCoroutine = coroutine
    local guardCreate = guardType(guardCoroutine) == "table" and guardCoroutine.create
    local guardResume = guardType(guardCoroutine) == "table" and guardCoroutine.resume
    local guardStatus = guardType(guardCoroutine) == "table" and guardCoroutine.status
    local guardClose = guardType(guardCoroutine) == "table" and guardCoroutine.close
    local probeUnavailable = false

    local function compilerProbe()
        LPH_ATTRIBUTES(VM(NONE))
        if probeUnavailable then return "unavailable" end
        if guardType(guardSetMeta) ~= "function" or guardType(guardCreate) ~= "function"
            or guardType(guardResume) ~= "function" or guardType(guardStatus) ~= "function"
            or guardType(guardClose) ~= "function" then
            probeUnavailable = true
            return "unavailable"
        end

        local worker = guardCreate(function()
            LPH_ATTRIBUTES(VM(NONE))
            local control = compile("return nil", "MaruLoaderProbe")
            if guardType(control) ~= "function" then return "unavailable" end
            for _ = 1, 2 do
                local touched = false
                local bait = guardSetMeta({}, {
                    __tostring = function()
                        LPH_ATTRIBUTES(VM(NONE))
                        touched = true
                        return "MaruLoaderProbe"
                    end
                })
                local candidate = compile("return nil", "MaruLoaderProbe", bait)
                if guardType(candidate) ~= "function" then return "unavailable" end
                if not touched then return "clear" end
            end
            return "observed"
        end)
        local resumed, result = guardResume(worker)
        local statusOk, status = guardCall(guardStatus, worker)
        if not statusOk or status ~= "dead" then
            guardCall(guardClose, worker)
            probeUnavailable = true
            return "unavailable"
        end
        if not resumed or result ~= "clear" and result ~= "observed" then
            probeUnavailable = true
            return "unavailable"
        end
        return result
    end


    local function compilerReady(runProbe, probeVerified)
        LPH_ATTRIBUTES(VM(NONE))
        if type ~= guardType or pcall ~= guardCall then return false end
        if guardType(hookCheck) == "function" and isfunctionhooked ~= hookCheck then return false end
        if type(compile) ~= "function" or loadstring ~= compile then
            return false
        end
        local unnamedCompiler = false
        if type(inspect) == "function" then
            if type(debug) ~= "table" or debug.info ~= inspect then
                return false
            end
            local ok, source, name = pcall(inspect, compile, "sn")
            if not ok or source ~= "[C]" or (name ~= "loadstring" and name ~= "") then
                return false
            end
            unnamedCompiler = name == ""
        end
        if unnamedCompiler then
            if guardType(guardIdentifyExecutor) ~= "function" or identifyexecutor ~= guardIdentifyExecutor
                or guardType(hookCheck) ~= "function" then return false end
            local identified, executorName = guardCall(guardIdentifyExecutor)
            if not identified or (executorName ~= "Arceus X" and executorName ~= "Delta") then return false end
        end
        if type(hookCheck) == "function" then
            local checked, hooked = pcall(hookCheck, compile)
            if not checked or hooked ~= false then
                return false
            end
        end
        if runProbe ~= false or (unnamedCompiler and not probeVerified) then
            local checked, result = guardCall(compilerProbe)
            if unnamedCompiler and (not checked or result ~= "clear") then return false end
            if checked and result == "observed" then return false end
            if not checked then probeUnavailable = true end
            return compilerReady(false, unnamedCompiler)
        end
        if unnamedCompiler and (type ~= guardType or pcall ~= guardCall or loadstring ~= compile
            or guardType(debug) ~= "table" or debug.info ~= inspect or isfunctionhooked ~= hookCheck
            or identifyexecutor ~= guardIdentifyExecutor) then return false end
        return true
    end

    if not compilerReady() then
        error("Maru loader: compiler integrity could not be verified. No script was downloaded.", 0)
    end

    local function validSource(body)
        LPH_ATTRIBUTES(VM(NONE))
        return type(body) == "string"
            and body:find("%S") ~= nil
            and body:match("^%s*<") == nil
    end

    local fetched, source = pcall(function()
        LPH_ATTRIBUTES(VM(NONE))
        return game:HttpGet(url)
    end)
    local reason = fetched and "HttpGet returned an empty or invalid body"
        or "HttpGet failed"

    if not compilerReady() then
        error("Maru loader: compiler integrity changed. Loading stopped.", 0)
    end

    if not fetched or not validSource(source) then
        source = nil
        local httpRequest
        if type(request) == "function" then
            httpRequest = request
        elseif type(http_request) == "function" then
            httpRequest = http_request
        elseif type(http) == "table" and type(http.request) == "function" then
            httpRequest = http.request
        elseif type(syn) == "table" and type(syn.request) == "function" then
            httpRequest = syn.request
        elseif type(fluxus) == "table" and type(fluxus.request) == "function" then
            httpRequest = fluxus.request
        end

        if type(httpRequest) == "function" then
            local requested, response = pcall(httpRequest, {
                Url = url,
                Method = "GET"
            })
            if requested and type(response) == "table" then
                if response.StatusCode == 200 and validSource(response.Body) then
                    source = response.Body
                elseif type(response.StatusCode) == "number" then
                    reason = reason .. "; request status " .. tostring(response.StatusCode)
                        .. ", body type " .. type(response.Body)
                        .. ", bytes " .. tostring(type(response.Body) == "string" and #response.Body or 0)
                else
                    reason = reason .. "; request returned no valid numeric status"
                end
            else
                reason = reason .. "; request failed or returned an invalid response"
            end
        else
            reason = reason .. "; request API unavailable"
        end
    end

    if not compilerReady() then
        error("Maru loader: compiler integrity changed. Loading stopped.", 0)
    end
    if not validSource(source) then
        error("Maru loader: empty or invalid script response. " .. reason, 0)
    end

    local run = compile(source)
    source = nil
    if not compilerReady(false) then
        error("Maru loader: compiler integrity changed during compilation. Loading stopped.", 0)
    end
    if type(run) ~= "function" then
        error("Maru loader: script compilation failed.", 0)
    end
    return run()
end

-- Troca "Maru Hub" por "Mexus Hub" nos textos da interface
task.spawn(function()
    local roots = { game:GetService("CoreGui"), LocalPlayer:WaitForChild("PlayerGui") }
    if type(gethui) == "function" then table.insert(roots, gethui()) end
    while true do
        for _, root in ipairs(roots) do
            pcall(function()
                for _, obj in ipairs(root:GetDescendants()) do
                    pcall(function()
                        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                            local new, n = obj.Text:gsub("[Mm][Aa][Rr][Uu]%s*[Hh][Uu][Bb]", "Mexus Hub")
                            if n > 0 then obj.Text = new end
                        end
                    end)
                end
            end)
        end
        task.wait(1)
    end
end)

local g = game

local rules = {
    -- Blox Fruits
    {
        g.GameId == 994732206,

        function()
            LPH_ATTRIBUTES(VM(NONE))
            if getgenv().Script_Mode == "PvP_Script" then
                loadUrl(
                    LPH_ENCSTR("https://api.luarmor.net/files/v4/loaders/e34a141c03a4324014667379791b7332.lua")
                )
            elseif getgenv().Script_Mode == "Kaitun_Bounty" then
                loadUrl(
                    LPH_ENCSTR("https://api.luarmor.net/files/v4/loaders/8c59eb83d27a006701a06fe7d42dbac0.lua")
                )
            elseif getgenv().Script_Mode == "Kaitun_Script" then
                local gui = Instance.new("ScreenGui")
                gui.Name = "MaruGui"
                gui.ResetOnSpawn = false
                gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

                loadUrl(
                    LPH_ENCSTR("https://api.luarmor.net/files/v4/loaders/5becbd59634533cb070f83dfab453e20.lua")
                )
            else
                loadUrl(
                    LPH_ENCSTR("https://api.luarmor.net/files/v4/loaders/20945575be4731da312d7961cd2834a7.lua")
                )
            end
        end
    },

    -- KL
    {
        g.GameId == 1451439645,

        function()
            LPH_ATTRIBUTES(VM(NONE))
            loadUrl(
                LPH_ENCSTR("https://api.luarmor.net/files/v4/loaders/94a745c8a58c5860ffa8789c96f4d6d4.lua")
            )
        end
    },

    -- Other Games
    {
        g.GameId ~= 994732206 and g.GameId ~= 1451439645,

        function()
            LPH_ATTRIBUTES(VM(NONE))
            loadUrl(
                LPH_ENCSTR("https://api.luarmor.net/files/v4/loaders/fb70010ad187627ea821c7510eb4ac7a.lua")
            )
        end
    }
}

for _, rule in ipairs(rules) do
    local matched = rule[1]
    local action = rule[2]

    if matched then
        action()
        return
    end
end

halt("Unsupported game")
end

return runLoader()
