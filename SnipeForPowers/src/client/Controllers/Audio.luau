--!nonstrict
--[[ Sound without uploads: every effect re-pitches a sound file that ships inside the Roblox client, and the music is
	composed live (a slow pentatonic generator per dimension). Replace ids here if you upload your own recordings. ]]
local SoundService = game:GetService("SoundService")
local A = {}
local C: any
local BASE = "rbxasset://sounds/"
local PING, CLICK, SNAP, SWITCH, BASS, WHOOSH, SPLASH, WIN =
	"electronicpingshort.wav", "clickfast.wav", "snap.mp3", "switch.wav", "bass.wav", "swoosh.wav", "impact_water.mp3", "victory.wav"
-- name = { file, volume, { pitches played in sequence }, gap }
local FX: { [string]: any } = {
	tap = { CLICK, 0.35, { 1.1 } },
	open = { SWITCH, 0.25, { 1.2 } },
	close = { SWITCH, 0.2, { 0.9 } },
	deny = { PING, 0.22, { 0.5, 0.42 }, 0.09 },
	talk = { PING, 0.16, { 1.3, 1.5, 1.2 }, 0.07 },
	shot = { SNAP, 0.4, { 1.35 } },
	charge = { PING, 0.12, { 0.6 } },
	empty = { CLICK, 0.4, { 0.6 } },
	scope = { SWITCH, 0.3, { 1.5 } },
	unscope = { SWITCH, 0.2, { 1.2 } },
	tune = { PING, 0.25, { 1.6 } },
	hit = { PING, 0.3, { 1.9 } },
	crit = { PING, 0.42, { 1.9, 2.5 }, 0.06 },
	block = { SNAP, 0.3, { 0.7 } },
	decoy = { PING, 0.25, { 0.8, 0.7 }, 0.08 },
	capture = { PING, 0.45, { 1, 1.25, 1.5, 2 }, 0.08 },
	discover = { PING, 0.5, { 1, 1.25, 1.5, 2, 2.5, 3 }, 0.09 },
	reward = { PING, 0.35, { 1.5, 2 }, 0.1 },
	victory = { WIN, 0.4, { 1 } },
	ability = { WHOOSH, 0.35, { 1.1 } },
	node = { PING, 0.3, { 0.75, 1.5 }, 0.05 },
	bell = { BASS, 0.3, { 2.2 } },
	travel = { WHOOSH, 0.4, { 0.7, 1 }, 0.16 },
	place = { SNAP, 0.35, { 0.9, 1.4 }, 0.09 },
	strike = { SNAP, 0.32, { 1.7 } },
	hurt = { SNAP, 0.4, { 0.55 } },
	fade = { PING, 0.35, { 1.5, 1, 0.75 }, 0.09 },
	ultimate = { BASS, 0.4, { 1.6, 2.4 }, 0.1 },
	collect = { PING, 0.35, { 2, 2.25, 2.5 }, 0.05 },
	splash = { SPLASH, 0.3, { 1.2 } },
}
A.names = FX
local pool: { [string]: { any } } = {}
local fxGroup: any, musicGroup: any
local function voice(file: string, group: any): any
	local list = pool[file .. group.Name]
	if not list then
		list = {}
		pool[file .. group.Name] = list
	end
	for _, s in list do
		if not s.IsPlaying then return s end
	end
	if #list >= 5 then return list[math.random(1, #list)] end
	local s = Instance.new("Sound")
	s.SoundId, s.SoundGroup, s.Parent = BASE .. file, group, group
	table.insert(list, s)
	return s
end
local function note(file: string, vol: number, pitch: number, group: any)
	local s = voice(file, group)
	s.Volume, s.PlaybackSpeed = vol, pitch
	s:Play()
end
function A.play(name: string, pitch: number?)
	local f = FX[name]
	if not f or not fxGroup or fxGroup.Volume <= 0 then return end
	for i, p in f[3] do
		if i == 1 then
			note(f[1], f[2], p * (pitch or 1), fxGroup)
		else
			task.delay((i - 1) * (f[4] or 0.08), note, f[1], f[2], p * (pitch or 1), fxGroup)
		end
	end
end
-- semitone steps of each dimension's scale, tempo in seconds per step, root pitch
local MUSIC: { [string]: any } = {
	Nexus = { { 0, 2, 4, 7, 9 }, 0.62, 0.8 },
	Meadows = { { 0, 2, 4, 7, 9 }, 0.5, 1 },
	Forest = { { 0, 3, 5, 7, 10 }, 0.7, 0.75 },
	Coast = { { 0, 2, 5, 7, 9 }, 0.66, 0.9 },
	Canyon = { { 0, 2, 3, 7, 8 }, 0.4, 0.8 },
	Ocean = { { 0, 3, 5, 7, 10 }, 0.85, 0.6 },
	City = { { 0, 1, 5, 7, 8 }, 0.45, 0.7 },
	Vault = { { 0, 4, 6, 7, 11 }, 0.75, 0.55 },
	Arena = { { 0, 3, 5, 6, 7 }, 0.24, 0.7 },
}
function A.volumes()
	fxGroup.Volume = C.State.setting("SfxVolume", 8) / 10
	musicGroup.Volume = C.State.setting("MusicVolume", 5) / 10
end
function A.init(c: any)
	C = c
	fxGroup, musicGroup = Instance.new("SoundGroup"), Instance.new("SoundGroup")
	fxGroup.Name, musicGroup.Name, fxGroup.Volume, musicGroup.Volume = "Effects", "Music", 0.8, 0.5
	local echo, reverb = Instance.new("EchoSoundEffect"), Instance.new("ReverbSoundEffect")
	echo.Delay, echo.Feedback, echo.WetLevel, echo.Parent = 0.38, 0.35, -8, musicGroup
	reverb.DecayTime, reverb.Parent = 4, musicGroup
	fxGroup.Parent, musicGroup.Parent = SoundService, SoundService
	task.spawn(function()
		local step, walk = 0, 2
		while true do
			local m = MUSIC[c.State.dim()] or MUSIC.Nexus
			task.wait(m[2])
			step += 1
			if musicGroup.Volume > 0.01 then
				local scale = m[1]
				if math.random() < 0.62 then
					walk = math.clamp(walk + math.random(-2, 2), 0, 9)
					local semi = scale[walk % 5 + 1] + 12 * (walk // 5)
					note(PING, 0.1 + 0.05 * math.random(), m[3] * 2 ^ (semi / 12), musicGroup)
				end
				if step % 8 == 1 then note(PING, 0.14, m[3] * 0.5 * 2 ^ (scale[(step // 8) % 3 + 1] / 12), musicGroup) end
			end
		end
	end)
end
return A
