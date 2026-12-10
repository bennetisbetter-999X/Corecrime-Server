local menuOpen = false
local playerLoaded = false
local spawnCam = nil
local spawnCamAngle = 0.0
local spawnCamCenter = vector3(-1085.841797, 340.654938, 379.823486)
local spawnCamRadius = 18.0
local spawnCamHeight = 395.823486

local function CreateSpawnCamera()
    local ped = PlayerPedId()

    FreezeEntityPosition(ped, true)
    SetEntityVisible(ped, false, false)

    spawnCamAngle = 0.0
    spawnCam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)

    -- Kamera-Position über dem Zielpunkt
    local camX = spawnCamCenter.x + spawnCamRadius
    local camY = spawnCamCenter.y
    SetCamCoord(spawnCam, camX, camY, spawnCamHeight)

    -- Punkt, auf den die Kamera schaut
    PointCamAtCoord(spawnCam, spawnCamCenter.x, spawnCamCenter.y, spawnCamCenter.z)

    SetCamActive(spawnCam, true)
    RenderScriptCams(true, true, 1000, true, true)

    CreateThread(function()
        while menuOpen and DoesCamExist(spawnCam) do
            spawnCamAngle = spawnCamAngle + 0.2
            if spawnCamAngle >= 360.0 then
                spawnCamAngle = spawnCamAngle - 360.0
            end

            local rad = math.rad(spawnCamAngle)
            local camX = spawnCamCenter.x + math.cos(rad) * spawnCamRadius
            local camY = spawnCamCenter.y + math.sin(rad) * spawnCamRadius

            SetCamCoord(spawnCam, camX, camY, spawnCamHeight)
            PointCamAtCoord(spawnCam, spawnCamCenter.x, spawnCamCenter.y, spawnCamCenter.z)

            Wait(15)
        end
    end)
end

local function DestroySpawnCamera()
    if spawnCam then
        RenderScriptCams(false, true, 1000, true, true)
        DestroyCam(spawnCam, false)
        spawnCam = nil
    end

    local ped = PlayerPedId()

    SetEntityVisible(ped, true, false)
    FreezeEntityPosition(ped, false)
end

local function OpenSpawnMenu()
    if menuOpen then return end

    menuOpen = true

    CreateSpawnCamera()

    SetNuiFocus(true, true)

    SendNUIMessage({
        action = "open",
        spawns = Config.Spawns
    })
end

local function CloseSpawnMenu()
    menuOpen = false

    SetNuiFocus(false, false)

    DestroySpawnCamera()

    SendNUIMessage({
        action = "close"
    })
end

RegisterCommand("spawn", function()
    OpenSpawnMenu()
end, false)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function()
    if playerLoaded then return end

    playerLoaded = true

    Wait(1500)

    OpenSpawnMenu()
end)

RegisterNUICallback("recordAccepted", function(_, cb)
    TriggerEvent('core-notify:show', 'Aufnahmepflicht bestätigt. Wähle jetzt deinen Spawnpunkt.', 'success', 4500, 'CORE')
    cb("ok")
end)

RegisterNUICallback("selectSpawn", function(data, cb)
    local spawnIndex = tonumber(data.index)
    local selectedSpawn = Config.Spawns[spawnIndex]

    if not selectedSpawn then
        cb("error")
        return
    end

    local ped = PlayerPedId()
    local coords = selectedSpawn.coords

    DoScreenFadeOut(500)
    Wait(600)

    SetEntityCoords(ped, coords.x, coords.y, coords.z, false, false, false, true)
    SetEntityHeading(ped, coords.w)

    Wait(500)

    DestroySpawnCamera()

    DoScreenFadeIn(500)

    CloseSpawnMenu()

    print("Spawn ausgewählt: " .. selectedSpawn.label)

    cb("ok")
end)

RegisterNUICallback("close", function(data, cb)
    DestroySpawnCamera()
    CloseSpawnMenu()

    cb("ok")
end)