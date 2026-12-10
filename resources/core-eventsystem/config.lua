Config = {}

Config.EventBucket = 500
Config.ReturnToOldPosition = true
Config.EventName = "Core Crimelife Event"
Config.DefaultEventMode = "1vs1"
Config.DefaultEventMap = "br_hafen"

Config.EventModes = {
    { id = "1vs1", label = "1vs1" },
    { id = "br_solo", label = "Battle Royale Solo" },
    { id = "br_duo", label = "Battle Royale Duo" },
    { id = "br_trio", label = "Battle Royale Trio" },
}

Config.EventMaps = {
    { id = "1vs1_dach_1", label = "1vs1 Dach 1", spawn = vector4(121.490112, -879.006592, 134.759766, 65.196854) },
    { id = "1vs1_dach_2", label = "1vs1 Dach 2", spawn = vector4(-771.560425, -745.608765, 84.884277, 175.748032) },
    { id = "br_hafen", label = "Hafen", spawn = vector4(989.090088, -3231.758301, 5.892334, 0.0) },
    { id = "br_paleto_bay", label = "Paleto Bay", spawn = vector4(-342.237366, 6137.406738, 31.453491, 323.149597) },
    { id = "br_mirror_park", label = "Mirror Park", spawn = vector4(1300.971436, -716.281311, 64.799316, 51.023624) },
}

function Config.GetEventMode(modeId)
    if not modeId then
        return nil
    end

    for _, mode in ipairs(Config.EventModes) do
        if tostring(mode.id) == tostring(modeId) then
            return mode
        end
    end

    return nil
end

function Config.GetEventMap(mapId)
    if not mapId then
        return nil
    end

    for _, map in ipairs(Config.EventMaps) do
        if tostring(map.id) == tostring(mapId) then
            return map
        end
    end

    return nil
end