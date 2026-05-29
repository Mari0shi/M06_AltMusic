rawset(_G, "M06_AltMusic", {
    intermission_header = {}, --Not Netgame Synchronized
    header      = {}, -- Not Netgame Synchronized
})

rawset(_G, "M06_AltMusicNet", {
    initialized = false,
    mapnum      = 1,
    mapmus      = "default",
    playlist    = {},
    playlist_enum = {}
})

for i = 1, 1035 do
    M06_AltMusic.header[i] = {}
end


--Use this function to create a playlist.
--Using this function in an AddonLoaded hook with a check is reccomended.
--If you want your playlist to be loaded from disk, run this function before the game starts
M06_AltMusic.NewPlaylist = function(name, newname, extra)
    if name and (type(name) == "string") and newname and (type(newname) == "string") then
        M06_AltMusicNet.playlist[name:lower()] = {
            songs = {},
            newname = newname:lower(),
            disk = false
        }

        table.insert(M06_AltMusicNet.playlist_enum, name:lower())

        if extra then
            for k, v in pairs(extra) do
                
                if (k == "name") or (k == "names") then
                    if type(v) == "table" then
                        M06_AltMusicNet.playlist[name:lower()]["names"] = v
                    else
                        M06_AltMusicNet.playlist[name:lower()]["names"] = tostring(v):lower()
                    end
                    continue
                end

                M06_AltMusicNet.playlist[name:lower()][k] = v
            end
        end
        print("Created playlist '"..name:lower().."'")
    else
        error("Arguments must both be strings!")
    end
end


