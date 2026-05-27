local M = M06_AltMusic

local loaddisk_attempt = false
local loaddisk_success = false

addHook("NetVars", function(network)
    M.initialized = network($)
    M.mapnum      = network($)
    M.mapmus      = network($)
    M.playlist    = network($)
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
    M.Set_AltMusic(mapnum)
end)

--Precaution, in case mapmusname gets out of sync or something
addHook("MapLoad", function(mapnum)
    if titlemapinaction then return end
    M06_AltMusic.initialized = true
    if M06_AltMusic.mapmus ~= "default" then
        mapmusname = M06_AltMusic.mapmus
    end
end)

addHook("MusicChange", function(oldname, newname, mflags, looping)
    -- We can't grab the AltMusic Song the split second we join, so often times the default music plays for a second
    -- If we're in a netgame but somehow AltMusic isn't initialized, and consoleplayer doesn't exist...

    local the_stupid_case = (gamestate == GS_LEVEL) and (netgame) and not(isserver) and (
        (not(M06_AltMusic.initialized)) or
        (consoleplayer and consoleplayer.rejointimeout_checking)
    )

    if the_stupid_case then
        return true
    end

    if M06_AltMusic.mapmus ~= "default" then
        if M06_AltMusic.mapmus == "silence" then
            mapmusname = ""
            return "", 0, false
        else
            if newname:lower() == (mapheaderinfo[M06_AltMusic.mapnum].musname):lower() then
                mapmusname = M06_AltMusic.mapmus
                return M06_AltMusic.mapmus, 0, true --I'm not accounting for Music Flags and looping right now
            end
        end
    end

    for playlist_name, info in pairs(M06_AltMusic.playlist) do

        if not(info) then continue end

        if M06_AltMusic[playlist_name] ~= "default" then
            if newname:lower() == info.newname:lower()
                if M06_AltMusic[playlist_name] == "silence" then
                    mapmusname = ""
                    return "", 0, false
                else
                    mapmusname = M06_AltMusic[playlist_name]
                    return M06_AltMusic[playlist_name], 0, true --I'm not accounting for Music Flags and looping right now
                end
            end
        end
    end
end)

--I/O
local folder = "M06_AltMusic"

--I/O Loading
local loaddisk = function()
    if titlemapinaction then return end
    if not(server) then return end
    if loaddisk_attempt then return end
    for k, v in pairs(M06_AltMusic.playlist) do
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
                M06_AltMusic.playlist[playlist_name].songs = playlist
                M06_AltMusic.playlist[playlist_name].disk = true
                print("Added "..#playlist.." songs to playlist '"..playlist_name.."'")
            end

            M.Set_AltMusic(gamemap)
        end)
    end
    loaddisk_attempt = true
    M.Set_AltMusic(gamemap)
end

addHook("ThinkFrame", loaddisk)
addHook("IntermissionThinker", loaddisk)

addHook("GameQuit", do
    M06_AltMusic.initialized = false
    M06_AltMusic.mapnum = 1
    M06_AltMusic.mapmus = "default"

    loaddisk_attempt = false
    loaddisk_success = false
end)