--!nonstrict
-- ============================================================================
-- UNIFIED LOADER - CONSOLIDACAO ESTRUTURAL DOS 5 ARQUIVOS ENVIADOS
-- ============================================================================
-- Fontes analisadas:
--   kiendz1.txt: implementacao apresentada como Unified Full Source
--   kiendz2.txt: Stage 1 - Ingress / Bootstrapper
--   kiendz3.txt: Stage 2 - Bootstrapper / Gate / Init
--   kiendz4.txt: Stage 3 - Chunk Loader
--   kiendz5.txt: Stage 4 - Core Auth / WSS
--
-- Esta consolidacao preserva a separacao e a sequencia das etapas, mas nao
-- incorpora segredos, chaves extraidas, endpoints privados, protocolo Luaw,
-- anti-tamper de terceiros nem rotinas para obter/descriptografar payloads
-- protegidos. Os pontos abaixo devem ser ligados somente a um backend seu,
-- documentado e autorizado.
-- ============================================================================

local UnifiedLoader = {}

UnifiedLoader.Config = {
    Name = "Unified Loader",
    Version = "1.0.0",

    -- Configure a URL do script que voce controla.
    ScriptUrl = "https://api.luaw.dev/files/v2/loaders/2fjgshkp97ydh9x546qfax2ytxywuvqx.lua",

    -- Ative apenas se implementar Authenticate() para seu proprio backend.
    RequireAuthentication = false,
}

UnifiedLoader.State = {
    Started = false,
    Stage = 0,
    Authenticated = false,
    Loaded = false,
    LastError = nil,
}

local function log(message)
    print("[UnifiedLoader] " .. tostring(message))
end

local function fail(message)
    UnifiedLoader.State.LastError = tostring(message)
    warn("[UnifiedLoader] " .. UnifiedLoader.State.LastError)
    return false, UnifiedLoader.State.LastError
end

local function isNonEmptyString(value)
    return type(value) == "string" and value ~= ""
end

-- ============================================================================
-- STAGE 1 - INGRESS / CONFIGURACAO
-- Origem estrutural: kiendz2.txt
-- ============================================================================
UnifiedLoader.Stage1 = {}

function UnifiedLoader.Stage1.Validate()
    if not isNonEmptyString(UnifiedLoader.Config.ScriptUrl) then
        return fail("Defina Config.ScriptUrl com a URL do seu proprio script.")
    end

    if game == nil then
        return fail("O ambiente Roblox nao esta disponivel.")
    end

    UnifiedLoader.State.Stage = 1
    return true
end

-- ============================================================================
-- STAGE 2 - GATE / AUTORIZACAO
-- Origem estrutural: kiendz3.txt
-- A verificacao real deve pertencer ao backend do proprietario do projeto.
-- ============================================================================
UnifiedLoader.Stage2 = {}

-- Implemente esta funcao para o seu proprio sistema, se necessario.
function UnifiedLoader.Stage2.Authenticate()
    if not UnifiedLoader.Config.RequireAuthentication then
        UnifiedLoader.State.Authenticated = true
        UnifiedLoader.State.Stage = 2
        return true
    end

    if type(UnifiedLoader.Authenticate) ~= "function" then
        return fail("Autenticacao ativada, mas Authenticate() nao foi configurada.")
    end

    local ok, authorized = pcall(UnifiedLoader.Authenticate)
    if not ok then
        return fail("Falha na autenticacao: " .. tostring(authorized))
    end

    if authorized ~= true then
        return fail("O backend nao autorizou esta sessao.")
    end

    UnifiedLoader.State.Authenticated = true
    UnifiedLoader.State.Stage = 2
    return true
end

-- ============================================================================
-- STAGE 3 - DOWNLOAD DO PAYLOAD PROPRIO
-- Origem estrutural: kiendz4.txt
-- Nao implementa o endpoint /chunk, criptografia ou formato privado Luaw.
-- ============================================================================
UnifiedLoader.Stage3 = {}

function UnifiedLoader.Stage3.Fetch()
    local ok, result = pcall(function()
        return game:HttpGet(UnifiedLoader.Config.ScriptUrl)
    end)

    if not ok then
        return nil, "Falha ao baixar o script: " .. tostring(result)
    end

    if not isNonEmptyString(result) then
        return nil, "O servidor retornou um script vazio."
    end

    UnifiedLoader.State.Stage = 3
    return result
end

-- ============================================================================
-- STAGE 4 - VALIDACAO E EXECUCAO
-- Origem estrutural: kiendz5.txt
-- Nao replica anti-hook, fingerprinting, HWID ou verificacao WSS de terceiros.
-- ============================================================================
UnifiedLoader.Stage4 = {}

function UnifiedLoader.Stage4.Execute(source)
    if not isNonEmptyString(source) then
        return fail("O conteudo recebido e invalido.")
    end

    if type(loadstring) ~= "function" then
        return fail("loadstring nao esta disponivel neste ambiente.")
    end

    local compileOk, compiled, compileError = pcall(loadstring, source)
    if not compileOk then
        return fail("Erro ao compilar: " .. tostring(compiled))
    end

    if type(compiled) ~= "function" then
        return fail("Nao foi possivel compilar o script: " .. tostring(compileError))
    end

    local runOk, result = pcall(compiled)
    if not runOk then
        return fail("Erro durante a execucao: " .. tostring(result))
    end

    UnifiedLoader.State.Stage = 4
    UnifiedLoader.State.Loaded = true
    log("Script carregado com sucesso.")
    return true, result
end

-- ============================================================================
-- INTEGRACAO DE AUTENTICACAO DO PROPRIETARIO
-- ============================================================================
-- Exemplo de formato. Substitua pelo cliente documentado do seu backend.
--
-- UnifiedLoader.Authenticate = function()
--     local authorized = false
--     -- Consulte seu proprio servidor e valide a sessao/licenca.
--     -- Nao coloque senhas, tokens mestres ou segredos permanentes no cliente.
--     return authorized
-- end

-- ============================================================================
-- CONTROLADOR UNIFICADO
-- kiendz1.txt descreve o fluxo geral Stage 1 -> Stage 4; este controlador
-- organiza os modulos acima em uma unica entrada.
-- ============================================================================
function UnifiedLoader.Start()
    if UnifiedLoader.State.Started then
        return fail("O loader ja foi iniciado.")
    end

    UnifiedLoader.State.Started = true
    UnifiedLoader.State.Stage = 0
    UnifiedLoader.State.Authenticated = false
    UnifiedLoader.State.LastError = nil
    log(UnifiedLoader.Config.Name .. " v" .. UnifiedLoader.Config.Version)

    -- Libera uma nova tentativa quando alguma etapa falha.
    local function abort(message)
        UnifiedLoader.State.Started = false
        return false, message
    end

    local valid, validError = UnifiedLoader.Stage1.Validate()
    if not valid then
        return abort(validError)
    end

    local authorized, authError = UnifiedLoader.Stage2.Authenticate()
    if not authorized then
        return abort(authError)
    end

    local payload, fetchError = UnifiedLoader.Stage3.Fetch()
    if not payload then
        local _, message = fail(fetchError)
        return abort(message)
    end

    local executed, result = UnifiedLoader.Stage4.Execute(payload)
    if not executed then
        return abort(result)
    end

    return true, result
end

-- Entrada automatica. Remova esta linha se quiser chamar Start() manualmente.
UnifiedLoader.Start()

return UnifiedLoader
