local oldPosition = nil
local inEvent = false
local menuOpen = false

local function ShowNotification(message)
    TriggerEvent('core-notify:show', message, 'info', 5000, 'Event')
end

local function ShowGlobalAnnouncement(title, message)
    SendNUIMessage({
        action = "showGlobalAnnouncement",
        title = title,
        message = message
    })
end

RegisterNUICallback("playGlobalAnnouncementSound", function(data, cb)
    PlaySoundFrontend(-1, "EVENT_START_TEXT", "GTAO_FM_EVENTS_SOUNDSET", true)
    cb("ok")
end)

local function OpenEventMenu()
    if menuOpen then return end

    menuOpen = true
    SetNuiFocus(true, true)

    SendNUIMessage({
        action = "open"
    })
end

local function CloseEventMenu()
    menuOpen = false
    SetNuiFocus(false, false)

    SendNUIMessage({
        action = "close"
    })
end

local function CloseAllMenus()
    menuOpen = false
    SetNuiFocus(false, false)

    SendNUIMessage({
        action = "close"
    })
end

RegisterCommand("eventmenu", function()
    TriggerServerEvent("core-eventsystem:getEventData")
end, false)

RegisterCommand("createevent", function()
    OpenEventMenu()
end, false)

RegisterNUICallback("closeMenu", function(data, cb)
    CloseAllMenus()
    cb("ok")
end)

RegisterNUICallback("createEvent", function(data, cb)
    local eventName = data.eventName
    local announcement = data.announcement
    local joinTime = tonumber(data.joinTime)
    local modeId = tostring(data.modeId or "ffa")
    local mapId = tostring(data.mapId or "br_hafen")

    TriggerServerEvent("core-eventsystem:createEvent", eventName, announcement, joinTime, modeId, mapId)

    CloseEventMenu()

    cb("ok")
end)

RegisterNUICallback("closeEventFromMenu", function(data, cb)
    TriggerServerEvent("core-eventsystem:closeEventFromMenu")
    cb("ok")
end)

RegisterNUICallback("closeJoinPhase", function(data, cb)
    TriggerServerEvent("core-eventsystem:closeJoinPhase")
    cb("ok")
end)

RegisterNetEvent("core-eventsystem:joinEvent")
AddEventHandler("core-eventsystem:joinEvent", function(spawnCoords)
    local ped = PlayerPedId()

    oldPosition = GetEntityCoords(ped)
    inEvent = true
    print("[Eventsystem] inEvent=true (joinEvent)")

    TriggerServerEvent("core-eventsystem:savePlayerPosition", oldPosition)

    DoScreenFadeOut(500)
    Wait(700)

    SetEntityCoords(ped, spawnCoords.x, spawnCoords.y, spawnCoords.z, false, false, false, true)
    SetEntityHeading(ped, spawnCoords.w)

    Wait(500)
    DoScreenFadeIn(500)

    ShowNotification("Du bist dem Event beigetreten.")
end)

RegisterNetEvent("core-eventsystem:leaveEvent")
AddEventHandler("core-eventsystem:leaveEvent", function(playerCoords)
    local ped = PlayerPedId()

    DoScreenFadeOut(500)
    Wait(700)

    if playerCoords then
        SetEntityCoords(ped, playerCoords.x, playerCoords.y, playerCoords.z, false, false, false, true)
    else
        SetEntityCoords(ped, 195.17, -933.77, 30.69, false, false, false, true)
    end

    inEvent = false
    oldPosition = nil
    print("[Eventsystem] inEvent=false (leaveEvent)")

    Wait(500)
    DoScreenFadeIn(500)

    ShowNotification("Du hast das Event verlassen.")
end)

RegisterNetEvent("core-eventsystem:receiveEventData")
AddEventHandler("core-eventsystem:receiveEventData", function(eventData)
    SendNUIMessage({
        action = "openEventMenu",
        data = eventData
    })

    menuOpen = true
    SetNuiFocus(true, true)
end)

RegisterNetEvent("core-eventsystem:showNotification")
AddEventHandler("core-eventsystem:showNotification", function(message)
    ShowNotification(message)
end)

RegisterNetEvent("core-eventsystem:showGlobalAnnouncement")
AddEventHandler("core-eventsystem:showGlobalAnnouncement", function(title, message)
    ShowGlobalAnnouncement(title, message)
end)

AddEventHandler("baseevents:onPlayerDied", function()
    if inEvent then
        print("[Eventsystem] baseevents:onPlayerDied erkannt.")
        TriggerServerEvent("core-eventsystem:eventPlayerDied")
    end
end)

AddEventHandler("baseevents:onPlayerKilled", function()
    if inEvent then
        print("[Eventsystem] baseevents:onPlayerKilled erkannt.")
        TriggerServerEvent("core-eventsystem:eventPlayerDied")
    end
end)

RegisterNetEvent("core-eventsystem:forceLeaveAfterDeath")
AddEventHandler("core-eventsystem:forceLeaveAfterDeath", function(playerCoords)
    local ped = PlayerPedId()

    DoScreenFadeOut(500)
    Wait(700)

    local returnCoords = playerCoords or oldPosition
    if not returnCoords then
        returnCoords = vector3(195.17, -933.77, 30.69)
    end

    NetworkResurrectLocalPlayer(
        returnCoords.x,
        returnCoords.y,
        returnCoords.z,
        GetEntityHeading(ped),
        true,
        false
    )

    Wait(200)

    ped = PlayerPedId()
    SetEntityCoords(ped, returnCoords.x, returnCoords.y, returnCoords.z, false, false, false, true)
    SetEntityHealth(ped, 200)
    ClearPedBloodDamage(ped)
    ClearPedTasksImmediately(ped)
    SetEntityInvincible(ped, false)
    SetPedCanRagdoll(ped, true)

    inEvent = false
    oldPosition = nil

    Wait(500)
    DoScreenFadeIn(500)

    print("[Eventsystem] Spieler wurde nach Eventtod revived und zurückgesetzt.")
end)

-- Death Check Thread
CreateThread(function()
    local deathTriggered = false

    while true do
        Wait(250)

        if inEvent then
            local ped = PlayerPedId()

            if DoesEntityExist(ped) then
                local isDead = IsEntityDead(ped) or IsPedDeadOrDying(ped, true) or GetEntityHealth(ped) <= 0

                if isDead and not deathTriggered then
                    deathTriggered = true
                    print("[Eventsystem] Tod im Event erkannt, sende Serverevent.")
                    TriggerServerEvent("core-eventsystem:eventPlayerDied")
                end

                if not isDead then
                    deathTriggered = false
                end
            end
        else
            deathTriggered = false
            Wait(1000)
        end
    end
end)