--https://gist.github.com/akornatskyy/63100a3e6a971fd13456b6db104fb65b
local function split_with_comma(str)
  local fields = {}
  for field in str:gmatch('([^,]+)') do
    fields[#fields+1] = field
  end
  return fields
end

local randomPick = function(table)
    return table[P_RandomRange(1, #table)]
end

local getMapMusic = function(mapnum)
    return split_with_comma((mapheaderinfo[mapnum].musname):lower() + "," + (mapheaderinfo[mapnum].altmusic):lower())
end

local function get(mapnum, key)
    local value = M06_AltMusic.header[mapnum] and M06_AltMusic.header[mapnum][key] --might be nil which is fine

    if type(value) == "function" then
        return value(mapnum)
    end

    return value
end

local function get_intermission(mapnum, skin)
    local value = M06_AltMusic.intermission_header[skin] --might be nil which is fine

    if type(value) == "function" then
        return value(mapnum)
    end

    return value
end

M06_AltMusic.Set_AltMusic = function(mapnum)

    if MapVote and MapVote.ShuffleSkin then
        MapVote.ShuffleSkin(mapnum)
    end

    M06_AltMusicNet.initialzed = true
    M06_AltMusicNet.mapnum = mapnum

    local header = mapheaderinfo[mapnum]
    local custom_header = M06_AltMusic.header[mapnum]
    local defaultsong = header.musname:lower()

    local lua_altmusic = get(mapnum, "altmusic")

    if lua_altmusic then --Custom Lua Header?
        if lua_altmusic == defaultsong then
            M06_AltMusicNet.mapmus = "default"
        else
            M06_AltMusicNet.mapmus = lua_altmusic
        end

    elseif header.altmusic then --Map Header Variable?
        local songlist = getMapMusic(mapnum)


        if M06_AltMusicNet.mapmus == defaultsong then
            M06_AltMusicNet.mapmus = "default"
        else
            M06_AltMusicNet.mapmus = randomPick(songlist)
        end

    else --Neither?
        M06_AltMusicNet.mapmus = "default"
    end

    --For everything else
    for playlist, info in pairs(M06_AltMusicNet.playlist) do


        local mapvote = (MapVote and MapVoteNet and MapVote.CE)
        local mapvoteskin = mapvote and MapVoteNet.skin and MapVote.skins[MapVoteNet.skin]
        local mapvoteskin_name = mapvoteskin and MapVoteNet.skin

        local alt_name = playlist.names

        local lua_altmusic = get(mapnum, playlist)

        local name = "altmusic_"..playlist

        if not(header[name]) then
            if alt_name then
                if type(alt_name) == "table" then
                    for i = 1, #alt_name
                        if header[alt_name[i]] then
                            name = alt_name[i]:lower()
                        end
                    end
                else
                    if header[tostring(alt_name):lower()] then
                        name = tostring(alt_name):lower()
                    end
                end
            end
        end

        local header_altmusic = (header and (header[name]) and (header[name]):lower())
        local playlist_altmusic = (info and info.songs and randomPick(info.songs))

        if (playlist == "intermission") then --Special Case

            if mapvote and mapvoteskin then
                local mapvoteskin_altmusic = get_intermission(mapnum, mapvoteskin_name)
                local mapvoteskin_music = mapvoteskin.music

                M06_AltMusicNet[playlist] = lua_altmusic or header_altmusic or mapvoteskin_altmusic or mapvoteskin_music or playlist_altmusic or "default"
                continue
            end
            M06_AltMusicNet[playlist] = lua_altmusic or header_altmusic or playlist_altmusic or "default"
        end
        M06_AltMusicNet[playlist] = lua_altmusic or header_altmusic or playlist_altmusic or "default"
    end
end

local hasPermission = function(player)
    if player == -1 then
        return true
    else
        return IsPlayerAdmin(player) or (server and (player == server)) or not(netgame)
    end
end

local printf = function(player, ...)
    if player == -1 then
        print(...)
    else
        CONS_Printf(player, ...)
    end
end

local playlist_commands = {
    ["add"] = function(player, playlist, ...)

        if not(playlist) then
            printf(player, "'add': Adds songs to a specified playlist.")
            return true
        end

        if not(hasPermission(player)) then
            printf(player, "You don't have permission to add songs to playlists.")
            return true
        end

        if M06_AltMusicNet.playlist[playlist].disk then
            printf(player, "This playlist is loaded from a file on the server and can't be modified!")
            return true
        end

        if M06_AltMusicNet.playlist[playlist].songs then
            local args = {...}
            for i = 1, #args do
                local song = tostring(args[i]):lower()

                table.insert(M06_AltMusicNet.playlist[playlist].songs, song)
                printf(player, "Added song '"..song.."' to playlist '"..playlist.."'")
            end
        else
            printf(player, "Not a valid playlist!")
            return true
        end
    end,

    ["remove"] = function(player, playlist, ...)

        if not(playlist) then
            printf(player, "'remove': Removes songs from a specified playlist.")
            return true
        end

        if not(hasPermission(player)) then
            printf(player, "You don't have permission to remove songs from playlists.")
            return true
        end

        if M06_AltMusicNet.playlist[playlist].disk then
            printf(player, "This playlist is loaded from a file on the server and can't be modified!")
            return true
        end

        if M06_AltMusicNet.playlist[playlist].songs and #M06_AltMusicNet.playlist[playlist].songs >= 1 then
            local songs = {...}
            for i = 1, #songs do
                local song = tostring(songs[i]):lower()

                for k, v in ipairs(M06_AltMusicNet.playlist[playlist].songs) do
                    if v == song then

                        if #M06_AltMusicNet.playlist[playlist].songs == 1 then
                            printf(player, "Playlist '"..playlist.."' must have at least one song. Please add another before removing this one.")
                        end

                        table.remove(M06_AltMusicNet.playlist[playlist].songs, k)
                        printf(player, "Removed song '"..song.."' from playlist '"..playlist.."'")
                    end
                end
            end
        else
           printf(player, "Not a valid playlist!")
            return true
        end
    end,

    ["clear"] = function(player, playlist)
        if not(playlist) then
            printf(player, "'clear': Removes every song from a playlist")
            return true
        end

        if not(hasPermission(player)) then
            printf(player, "You don't have permission to clear playlists.")
            return true
        end

        if M06_AltMusicNet.playlist[playlist].disk then
            printf(player, "This playlist is loaded from a file on the server and can't be modified!")
            return true
        end

        M06_AltMusicNet.playlist[playlist].songs = {}
        printf(player, "Playlist '"..playlist.."' was cleared.")
    end,

    ["list"] = function(player, playlist)

        if playlist and M06_AltMusicNet.playlist[playlist] then
            if #M06_AltMusicNet.playlist[playlist].songs > 0 then
                print("List of songs in playlist '"..playlist.."'")
                for i = 1, #M06_AltMusicNet.playlist[playlist].songs do
                    print("'"..M06_AltMusicNet.playlist[playlist].songs[i].."'")
                end
            else
                print("Playlist '"..playlist.."' is empty!")
                return true
            end
        else
            print("List of playlists")
            for k, v in pairs(M06_AltMusicNet.playlist) do
                print(k)
            end
        end
    end
        
}

rawset(_G, "M06_AltMusic_Playlist", function(command, playlist, ...)
    if playlist_commands[command] then
        local command = playlist_commands[command](-1, playlist, ...)
    end
end)

COM_AddCommand("altmusic", function(player, command, playlist, ...)

    command = tostring($):lower()
    playlist = tostring($):lower()

    if playlist_commands[command] then
        local command = playlist_commands[command](player, playlist, ...)
    else
        CONS_Printf(player, "Valid Arguments:")
        for k, v in pairs(playlist_commands) do
            CONS_Printf(player, k)
        end
    end
end)