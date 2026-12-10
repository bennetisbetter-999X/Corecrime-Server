RegisterCommand("id", function()
    local serverId = GetPlayerServerId(PlayerId())

    -- Zeige NUI-Notification mit Spieler-ID
    SendNUIMessage({
        action = "showId",
        id = serverId
    })

    -- Kurzer Benachrichtigungston beim Anzeigen
    PlaySoundFrontend(-1, "DELETE", "HUD_DEATHMATCH_SOUNDSET", true)
    -- Ausgabe in F8-Konsole
    print("Deine ID lautet: " .. serverId)
end, false)