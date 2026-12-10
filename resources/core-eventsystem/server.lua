local eventActive = false
local eventPlayers = {}
local playerPositions = {}
local joinOpen = false
local currentEvent = nil
local eventToken = 0

local function findEventMode(modeId)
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

local function findEventMap(mapId)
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

RegisterNetEvent("core-eventsystem:savePlayerPosition")
AddEventHandler("core-eventsystem:savePlayerPosition", function(position)
    local source = source
    if not position then
        return
    end

    playerPositions[source] = position
end)

RegisterNetEvent("core-eventsystem:createEvent")
AddEventHandler("core-eventsystem:createEvent", function(eventName, announcement, joinTime, modeId, mapId)
    local source = source

    if eventActive then
        TriggerClientEvent("core-eventsystem:showNotification", source, "Es läuft bereits ein Event.")
        return
    end

    eventName = tostring(eventName or "")
    announcement = tostring(announcement or "")
    joinTime = tonumber(joinTime) or 5
    modeId = tostring(modeId or Config.DefaultEventMode)
    mapId = tostring(mapId or Config.DefaultEventMap)

    if eventName == "" then
        eventName = Config.EventName
    end

    if announcement == "" then
        announcement = "Ein Event wurde gestartet! Nutze /joinevent, um beizutreten."
    end

    if joinTime < 1 then
        joinTime = 5
    end

    local selectedMode = findEventMode(modeId) or findEventMode(Config.DefaultEventMode)
    local selectedMap = findEventMap(mapId) or findEventMap(Config.DefaultEventMap)
    modeId = selectedMode.id
    mapId = selectedMap.id

    eventActive = true
    eventPlayers = {}

    currentEvent = {
        name = eventName,
        announcement = announcement,
        joinTime = joinTime,
        modeId = modeId,
        modeLabel = selectedMode.label,
        mapId = mapId,
        mapLabel = selectedMap.label,
        spawn = selectedMap.spawn,
        owner = source
    }

    joinOpen = true
    playerPositions = {}
    eventToken = eventToken + 1
    local thisEventToken = eventToken

    -- Global Announcement für Custom Announcement
    TriggerClientEvent("core-eventsystem:showGlobalAnnouncement", -1, "CORE CRIMELIFE EVENT", announcement)

    CreateThread(function()
        Wait(4500) -- Verzögerung für Joinzeit-Hinweis
        if eventActive and thisEventToken == eventToken then
            TriggerClientEvent("core-eventsystem:showGlobalAnnouncement", -1, "CORE CRIMELIFE EVENT", "Ihr habt " .. joinTime .. " Minuten Zeit, um mit /joinevent beizutreten.")
        end
    end)

    CreateThread(function()
        Wait(joinTime * 60 * 1000)
        if eventActive and joinOpen and thisEventToken == eventToken then
            joinOpen = false
            TriggerClientEvent("core-eventsystem:showGlobalAnnouncement", -1, "CORE CRIMELIFE EVENT", "Der Zugang zum Event wurde geschlossen.")
            print("Event Zugang wurde geschlossen.")
        end
    end)

    print("Event wurde erstellt: " .. eventName)
end)

RegisterCommand("joinevent", function(source)
    if source == 0 then return end

    if not eventActive then
        TriggerClientEvent("core-eventsystem:showNotification", source, "Aktuell ist kein Event aktiv.")
        return
    end

    if not joinOpen then
        TriggerClientEvent("core-eventsystem:showNotification", source, "Der Zugang zum Event ist bereits geschlossen.")
        return
    end

    if eventPlayers[source] then
        TriggerClientEvent("core-eventsystem:showNotification", source, "Du bist bereits im Event.")
        return
    end

    eventPlayers[source] = true

    SetPlayerRoutingBucket(source, Config.EventBucket)

    TriggerClientEvent("core-eventsystem:joinEvent", source, currentEvent.spawn)

    TriggerClientEvent("core-eventsystem:showNotification", -1, GetPlayerName(source) .. " ist dem Event beigetreten.")

    print(GetPlayerName(source) .. " ist dem Event beigetreten.")
end, false)

RegisterCommand("leaveevent", function(source)
    if source == 0 then return end

    if not eventPlayers[source] then
        TriggerClientEvent("core-eventsystem:showNotification", source, "Du bist in keinem Event.")
        return
    end

    eventPlayers[source] = nil

    local playerOldPos = playerPositions[source]
    playerPositions[source] = nil

    SetPlayerRoutingBucket(source, 0)

    TriggerClientEvent("core-eventsystem:leaveEvent", source, playerOldPos)

    TriggerClientEvent("core-eventsystem:showNotification", source, "Du hast das Event verlassen.")

    print(GetPlayerName(source) .. " hat das Event verlassen.")
end, false)

RegisterCommand("closeevent", function(source)
    if not eventActive then
        if source ~= 0 then
            TriggerClientEvent("core-eventsystem:showNotification", source, "Es läuft aktuell kein Event.")
        end
        return
    end

    for playerId, _ in pairs(eventPlayers) do
        local playerOldPos = playerPositions[playerId]
        playerPositions[playerId] = nil

        SetPlayerRoutingBucket(playerId, 0)
        TriggerClientEvent("core-eventsystem:leaveEvent", playerId, playerOldPos)
    end

    eventActive = false
    joinOpen = false
    eventToken = eventToken + 1
    eventPlayers = {}
    playerPositions = {}
    currentEvent = nil

    TriggerClientEvent("core-eventsystem:showGlobalAnnouncement", -1, "CORE CRIMELIFE EVENT", "Das Event wurde beendet.")

    print("Event wurde beendet.")
end, false)

RegisterNetEvent("core-eventsystem:getEventData")
AddEventHandler("core-eventsystem:getEventData", function()
    local source = source
    local eventData = {
        eventActive = eventActive,
        joinOpen = joinOpen,
        eventName = currentEvent and currentEvent.name or "Kein Event aktiv",
        modeLabel = currentEvent and currentEvent.modeLabel or "-",
        mapLabel = currentEvent and currentEvent.mapLabel or "-",
        eventStatus = eventActive and (joinOpen and "Joinphase offen" or "Event läuft") or "Kein Event aktiv",
        participants = {}
    }

    for playerId, _ in pairs(eventPlayers) do
        table.insert(eventData.participants, {
            id = playerId,
            name = GetPlayerName(playerId)
        })
    end

    TriggerClientEvent("core-eventsystem:receiveEventData", source, eventData)
end)

local function closeCurrentEvent(reason)
    for playerId, _ in pairs(eventPlayers) do
        local playerOldPos = playerPositions[playerId]
        playerPositions[playerId] = nil

        SetPlayerRoutingBucket(playerId, 0)
        TriggerClientEvent("core-eventsystem:leaveEvent", playerId, playerOldPos)
    end

    eventActive = false
    joinOpen = false
    eventToken = eventToken + 1
    eventPlayers = {}
    playerPositions = {}
    currentEvent = nil

    TriggerClientEvent("core-eventsystem:showGlobalAnnouncement", -1, "CORE CRIMELIFE EVENT", reason)
end

RegisterNetEvent("core-eventsystem:closeEventFromMenu")
AddEventHandler("core-eventsystem:closeEventFromMenu", function()
    local source = source

    if not eventActive then
        TriggerClientEvent("core-eventsystem:showNotification", source, "Es läuft aktuell kein Event.")
        return
    end

    closeCurrentEvent("Das Event wurde beendet.")
    print("Event wurde beendet (via Admin-Menü).")
end)

RegisterNetEvent("core-eventsystem:closeJoinPhase")
AddEventHandler("core-eventsystem:closeJoinPhase", function()
    local source = source

    if not eventActive then
        TriggerClientEvent("core-eventsystem:showNotification", source, "Es läuft aktuell kein Event.")
        return
    end

    if not joinOpen then
        TriggerClientEvent("core-eventsystem:showNotification", source, "Die Joinphase ist bereits geschlossen.")
        return
    end

    joinOpen = false
    TriggerClientEvent("core-eventsystem:showGlobalAnnouncement", -1, "CORE CRIMELIFE EVENT", "Der Zugang zum Event wurde geschlossen.")
    print("Joinphase wurde manuell geschlossen.")
end)

RegisterNetEvent("core-eventsystem:eventPlayerDied")
AddEventHandler("core-eventsystem:eventPlayerDied", function()
    local src = source

    if not eventPlayers[src] then
        print("[Eventsystem] Death Event erhalten, Spieler war aber nicht im Event: " .. src)
        return
    end

    eventPlayers[src] = nil
    local playerOldPos = playerPositions[src]
    playerPositions[src] = nil

    SetPlayerRoutingBucket(src, 0)
    TriggerClientEvent("core-eventsystem:forceLeaveAfterDeath", src, playerOldPos)
    TriggerClientEvent("core-eventsystem:showNotification", src, "Du bist im Event gestorben und ausgeschieden.")
    print("[Eventsystem] Spieler " .. src .. " ist im Event gestorben und wurde entfernt.")
end)

AddEventHandler("playerDropped", function()
    local source = source

    if eventPlayers[source] then
        eventPlayers[source] = nil
    end

    if playerPositions[source] then
        playerPositions[source] = nil
    end
end)