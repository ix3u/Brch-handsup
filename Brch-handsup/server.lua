local resource = GetCurrentResourceName()
local stats = json.decode(LoadResourceFile(resource, 'data.json') or '{}') or {}
local lastDeath = {}
local pendingSkin = {}

local function Save()
    SaveResourceFile(resource, 'data.json', json.encode(stats), -1)
end

local function GetEntry(src)
    local id = GetPlayerIdentifierByType(src, Config.Identifier)
    if not id then return end
    local entry = stats[id]
    if not entry then
        entry = { kills = 0, deaths = 0, zones = {} }
        stats[id] = entry
    end
    entry.zones = entry.zones or {}
    entry.name = GetPlayerName(src)
    return entry
end

RegisterNetEvent('brch-handsup:server:death', function(attacker, zoneId)
    local src = source
    if not Config.Zones[zoneId] then return end

    local now = GetGameTimer()
    if lastDeath[src] and now - lastDeath[src] < Config.DeathCooldown then return end
    lastDeath[src] = now

    local victim = GetEntry(src)
    if not victim then return end
    victim.deaths = victim.deaths + 1

    if type(attacker) == 'number' and attacker > 0 and attacker ~= src and GetPlayerName(attacker) then
        local killer = GetEntry(attacker)
        if killer then
            killer.kills = killer.kills + 1
            killer.zones[zoneId] = (killer.zones[zoneId] or 0) + 1
            pendingSkin[attacker] = true
            TriggerClientEvent('brch-handsup:client:skin', attacker)
        end
    end

    Save()
    TriggerClientEvent('brch-handsup:client:refresh', -1)
end)

RegisterNetEvent('brch-handsup:server:skin', function(skin)
    local src = source
    if not pendingSkin[src] then return end
    pendingSkin[src] = nil

    local entry = type(skin) == 'table' and GetEntry(src)
    if entry then
        entry.skin = skin
        Save()
        TriggerClientEvent('brch-handsup:client:refresh', -1)
    end
end)

RegisterNetEvent('brch-handsup:server:top', function()
    local list = {}
    for _, entry in pairs(stats) do
        if entry.kills > 0 then
            list[#list + 1] = entry
        end
    end
    table.sort(list, function(a, b) return a.kills > b.kills end)

    local rows = {}
    for i = 1, math.min(#list, #Config.Podium.peds) do
        local e = list[i]
        rows[i] = {
            name = e.name,
            kills = e.kills,
            deaths = e.deaths,
            north = e.zones and e.zones.north or 0,
            south = e.zones and e.zones.south or 0,
            skin = e.skin
        }
    end
    TriggerClientEvent('brch-handsup:client:top', source, rows)
end)

AddEventHandler('playerDropped', function()
    lastDeath[source] = nil
    pendingSkin[source] = nil
end)
