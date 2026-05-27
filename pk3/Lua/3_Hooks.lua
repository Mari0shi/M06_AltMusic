local loaddisk_attempt = false
local loaddisk_success = false

addHook("NetVars", function(network)
    M06_AltMusicNet = network($)
    loaddisk_attempt = network($)
    loaddisk_success = network($)
end)

-- Tried to account for rejointimeout
COM_AddCommand("_altmusic_rejoincheck", function(player)
    player.rejointimeout_checking = nil
end)

addHook("PlayerThink", function(player)
    if gamestate == GS_LEVEL and netgame then
        if (player.quittime > 0) then
            player.rejointimeout_checking = true
        end
    end
end)

addHook("PlayerCmd", function(player)
    if player.rejointimeout_checking then
        COM_BufInsertText(player, "_altmusic_rejoincheck;tunes -default")
    end
end)
----------------------------------------



--Shuffle AltMusic on map change
addHook("MapChange", function(mapnum)
    if titlemapinaction then return end
    if not(loaddisk_attempt) then return end
    M06_AltMusic.Set_AltMusic(mapnum)
end)

--Precaution, in case mapmusname gets out of sync or something
addHook("MapLoad", function(mapnum)
    if titlemapinaction then return end
    M06_AltMusicNet.initialized = true
    if M06_AltMusicNet.mapmus ~= "default" then
        mapmusname = M06_AltMusicNet.mapmus
    end
end)

addHook("MusicChange", function(oldname, newname, mflags, looping)
    -- We can't grab the AltMusic Song the split second we join, so often times the default music plays for a second
    -- If we're in a netgame but somehow AltMusic isn't initialized, and consoleplayer doesn't exist...

    local the_stupid_case = (gamestate == GS_LEVEL) and (netgame) and not(isserver) and (
        (not(M06_AltMusicNet.initialized)) or
        (consoleplayer and consoleplayer.rejointimeout_checking)
    )

    if the_stupid_case then
        return true
    end

    if M06_AltMusicNet.mapmus ~= "default" then
        if M06_AltMusicNet.mapmus == "silence" then
            mapmusname = ""
            return "", 0, false
        else
            if newname:lower() == (mapheaderinfo[M06_AltMusicNet.mapnum].musname):lower() then
                mapmusname = M06_AltMusicNet.mapmus
                return M06_AltMusicNet.mapmus, 0, true --I'm not accounting for Music Flags and looping right now
            end
        end
    end

    for playlist_name, info in pairs(M06_AltMusicNet.playlist) do

        if not(info) then continue end

        if M06_AltMusicNet[playlist_name] ~= "default" then
            if newname:lower() == info.newname:lower()
                if M06_AltMusicNet[playlist_name] == "silence" then
                    mapmusname = ""
                    return "", 0, false
                else
                    mapmusname = M06_AltMusicNet[playlist_name]
                    return M06_AltMusicNet[playlist_name], 0, true --I'm not accounting for Music Flags and looping right now
                end
            end
        end
    end
end)

--I/O
local folder = "M06_AltMusicNet"

--I/O Loading
local loaddisk = function()
    if titlemapinaction then return end
    if not(server) then return end
    if loaddisk_attempt then return end
    for k, v in pairs(M06_AltMusicNet.playlist) do
        io.open(folder.."/"..k..".txt", "r", function(file, filename)
            if not(file) then return end
            local line_num = 1
            local playlist_name = k
            print("Found playlist '"..playlist_name.."'")

            local playlist = {}

            for line in file:lines() do
                playlist[line_num] = line:lower()
                line_num = $+1
            end
            if playlist and #playlist >= 1 then
                M06_AltMusicNet.playlist[playlist_name].songs = playlist
                M06_AltMusicNet.playlist[playlist_name].disk = true
                print("Added "..#playlist.." songs to playlist '"..playlist_name.."'")
            end

            M06_AltMusic.Set_AltMusic(gamemap)
        end)
    end
    loaddisk_attempt = true
    M06_AltMusic.Set_AltMusic(gamemap)
end

addHook("ThinkFrame", loaddisk)
addHook("IntermissionThinker", loaddisk)

addHook("GameQuit", do
    M06_AltMusicNet.initialized = false
    M06_AltMusicNet.mapnum = 1
    M06_AltMusicNet.mapmus = "default"

    loaddisk_attempt = false
    loaddisk_success = false
end)