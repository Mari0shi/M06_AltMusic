local PINCH_SONG = "_pinch"
local OVERTIME_SONG = "_ovrtm"
local INTERMISSION_SONG = "_inter"
local MATCHPOINT_SONG = "bmapnt"
local SHOWDOWN_SONG = "bshdwn"

local WIN_SONG = "chpass"
local LOSE_SONG = "chfail"


M06_AltMusic.NewPlaylist("pinch", PINCH_SONG)
M06_AltMusic.NewPlaylist("overtime", OVERTIME_SONG)
M06_AltMusic.NewPlaylist("intermission", INTERMISSION_SONG)
M06_AltMusic.NewPlaylist("matchpoint", MATCHPOINT_SONG)
M06_AltMusic.NewPlaylist("showdown", SHOWDOWN_SONG)

M06_AltMusic.NewPlaylist("win", WIN_SONG, {looping=false, names={"bwin", "altmusic_bwin"}})
M06_AltMusic.NewPlaylist("loss", LOSE_SONG, {looping=false, names={"bloss", "altmusic_lose", "blose", "altmusic_blose"}})