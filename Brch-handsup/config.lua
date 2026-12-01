Config = {}

Config.Identifier = 'license'
Config.DeathCooldown = 5000

Config.Appearance = { 'illenium-appearance', 'fivem-appearance' }

Config.Podium = {
    model = 'podium',
    coords = vector4(-3799.9502, 2223.5022, 29.970, 270.000),
    spawnDistance = 30.0,
    textDistance = 10.0,
    pedModel = 'mp_m_freemode_01',
    pedHeading = 270.0,
    pedGroundFix = 0.0,
    peds = {
        vector3(0.0, 0.0, 0.30),
        vector3(0.0, 1.15, 0.08),
        vector3(0.0, -1.15, -0.13)
    }
}

Config.Animation = {
    dict = 'amb@world_human_clapping@male@base',
    name = 'base'
}

Config.Text = {
    font = 4,
    scale = 0.35,
    height = 1.1,
    empty = 'Empty',
    format = 'Rank #%d\n%s\nTotal Kills: %d\nDeaths: %d\nNorth: %d | South: %d'
}

Config.Notify = {
    enter = 'Entered %s'
}

Config.Zones = {
    south = {
        label = 'South Warzone',
        coords = vector3(105.12889, -1387.414, 29.291435),
        radius = 150.0,
        color = 4,
        alpha = 128
    },
    north = {
        label = 'North Warzone',
        coords = vector3(134.48779, -186.1178, 54.573318),
        radius = 150.0,
        color = 4,
        alpha = 128
    }
}
