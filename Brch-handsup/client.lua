local pod = Config.Podium
local currentZone
local podium
local showText = false
local deathReported = false
local peds = {}
local board = {}

local function LoadModel(model)
    local hash = GetHashKey(model)
    if not IsModelInCdimage(hash) then return end
    RequestModel(hash)
    local timeout = GetGameTimer() + 10000
    while not HasModelLoaded(hash) and GetGameTimer() < timeout do Wait(0) end
    return hash
end

local function LoadAnim(dict)
    RequestAnimDict(dict)
    local timeout = GetGameTimer() + 5000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < timeout do Wait(0) end
end

local function Notify(text)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandThefeedPostTicker(false, true)
end

local function DrawText3D(coords, text)
    local onScreen, x, y = World3dToScreen2d(coords.x, coords.y, coords.z)
    if not onScreen then return end
    SetTextScale(Config.Text.scale, Config.Text.scale)
    SetTextFont(Config.Text.font)
    SetTextProportional(true)
    SetTextColour(255, 255, 255, 255)
    SetTextCentre(true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end

local function GetAppearanceResource()
    for _, name in ipairs(Config.Appearance) do
        if GetResourceState(name) == 'started' then
            return name
        end
    end
end

local function SpawnPed(model, coords, heading)
    local hash = LoadModel(model) or GetHashKey('mp_m_freemode_01')
    local ped = CreatePed(4, hash, coords.x, coords.y, coords.z, heading, false, false)
    SetEntityHeading(ped, heading)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    FreezeEntityPosition(ped, true)
    return ped
end

local function ApplySkin(index, skin)
    if not peds[index] or type(skin) ~= 'table' then return end

    CreateThread(function()
        local model = skin.model or pod.pedModel
        if GetEntityModel(peds[index]) ~= GetHashKey(model) then
            local coords = GetEntityCoords(peds[index])
            local heading = GetEntityHeading(peds[index])
            DeleteEntity(peds[index])
            peds[index] = SpawnPed(model, coords, heading)
        end

        Wait(200)
        if not peds[index] then return end

        local appearance = GetAppearanceResource()
        if appearance then
            exports[appearance]:setPedAppearance(peds[index], skin)
        end

        LoadAnim(Config.Animation.dict)
        if peds[index] then
            TaskPlayAnim(peds[index], Config.Animation.dict, Config.Animation.name, 8.0, -8.0, -1, 1, 0, false, false, false)
        end
    end)
end

local function Refresh()
    TriggerServerEvent('brch-handsup:server:top')
end

local warned = false

local function SpawnPodium()
    local hash = LoadModel(pod.model)
    if not hash then
        if not warned then
            warned = true
            print(('[brch-handsup] model "%s" not found. Check the stream files and the ytyp line in fxmanifest.lua'):format(pod.model))
        end
        return
    end
    podium = CreateObject(hash, pod.coords.x, pod.coords.y, pod.coords.z, false, false, false)
    SetEntityHeading(podium, pod.coords.w)
    FreezeEntityPosition(podium, true)

    for i, offset in ipairs(pod.peds) do
        local pos = GetOffsetFromEntityInWorldCoords(podium, offset.x, offset.y, offset.z + pod.pedGroundFix)
        peds[i] = SpawnPed(pod.pedModel, pos, pod.coords.w + pod.pedHeading)
    end

    Refresh()
end

local function DespawnPodium()
    if podium then
        DeleteEntity(podium)
        podium = nil
    end
    for i, ped in pairs(peds) do
        DeleteEntity(ped)
        peds[i] = nil
    end
end

local function SetZone(id)
    currentZone = id
    local state = Entity(PlayerPedId()).state
    state:set('inWarzone', id ~= nil, true)
    state:set('warzoneId', id, true)
end

RegisterNetEvent('brch-handsup:client:top', function(rows)
    board = rows or {}
    for i = 1, #pod.peds do
        if board[i] and board[i].skin then
            ApplySkin(i, board[i].skin)
        end
    end
end)

RegisterNetEvent('brch-handsup:client:refresh', Refresh)

RegisterNetEvent('brch-handsup:client:skin', function()
    local appearance = GetAppearanceResource()
    if appearance then
        TriggerServerEvent('brch-handsup:server:skin', exports[appearance]:getPedAppearance(PlayerPedId()))
    end
end)

CreateThread(function()
    for _, zone in pairs(Config.Zones) do
        local blip = AddBlipForRadius(zone.coords.x, zone.coords.y, zone.coords.z, zone.radius)
        SetBlipColour(blip, zone.color)
        SetBlipAlpha(blip, zone.alpha)
    end

    while true do
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)

        local dist = #(pos - pod.coords.xyz)
        if dist < pod.spawnDistance and not podium then
            SpawnPodium()
        elseif dist >= pod.spawnDistance and podium then
            DespawnPodium()
        end
        showText = podium ~= nil and dist < pod.textDistance

        local zoneId
        for id, zone in pairs(Config.Zones) do
            if #(pos - zone.coords) < zone.radius then
                zoneId = id
                break
            end
        end
        if zoneId ~= currentZone then
            SetZone(zoneId)
            if zoneId then
                Notify(Config.Notify.enter:format(Config.Zones[zoneId].label))
            end
        end

        if deathReported and GetEntityHealth(ped) > 0 then
            deathReported = false
        end

        Wait(500)
    end
end)

CreateThread(function()
    while true do
        if showText then
            for i, ped in pairs(peds) do
                local coords = GetEntityCoords(ped)
                local d = board[i] or {}
                local text = Config.Text.format:format(
                    i, d.name or Config.Text.empty, d.kills or 0, d.deaths or 0, d.north or 0, d.south or 0
                )
                DrawText3D(vector3(coords.x, coords.y, coords.z + Config.Text.height), text)
            end
            Wait(0)
        else
            Wait(500)
        end
    end
end)

local function GetKillerId(attacker)
    if not attacker or attacker <= 0 then return -1 end
    if IsEntityAVehicle(attacker) then
        attacker = GetPedInVehicleSeat(attacker, -1)
    end
    if IsEntityAPed(attacker) and IsPedAPlayer(attacker) then
        return GetPlayerServerId(NetworkGetPlayerIndexFromPed(attacker))
    end
    return -1
end

AddEventHandler('gameEventTriggered', function(event, data)
    if event ~= 'CEventNetworkEntityDamage' then return end

    local ped = PlayerPedId()
    if data[1] ~= ped or deathReported or not currentZone then return end

    if IsEntityDead(ped) or GetEntityHealth(ped) <= 0 then
        deathReported = true
        TriggerServerEvent('brch-handsup:server:death', GetKillerId(data[2]), currentZone)
    end
end)

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() then
        DespawnPodium()
    end
end)
