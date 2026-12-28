--This watermark is used to delete the file if its cached, remove it to make the file persist after larp updates.
local license = ... or {}
repeat task.wait() until game:IsLoaded()
if shared.larp then shared.larp:Uninject() end
license.Key = license.Key or '_key'

local larp
local loadstring = function(...)
	local res, err = loadstring(...)
	if err then
		error('LarpV4: '..tostring(err))
	end
	return res
end
local queue_on_teleport = queue_on_teleport or function() end
local isfile = isfile or function(file)
	local suc, res = pcall(function()
		return readfile(file)
	end)
	return suc and res ~= nil and res ~= ''
end
local cloneref = cloneref or function(obj)
	return obj
end
local playersService = cloneref(game:GetService('Players'))
local httpService = cloneref(game:GetService("HttpService"))

shared.LarpOwner = false
shared.LarpPureOwner = false

local RTOK = ''
local ROOT = (RTOK ~= '' and 'https://'..RTOK..'@' or 'https://')..'raw.githubusercontent.com/exuric/VPrivate/'
getgenv().LarpReadRoot = ROOT

local LARPCOMMIT = (pcall(readfile, 'LarpV4/profiles/commit.txt') and readfile('LarpV4/profiles/commit.txt') or 'main')
local LARPWATER = '--LARP:'..LARPCOMMIT..'\n'
local _pending = {}
local _dstats = {hits = 0, misses = 0, retries = 0}

local function downloadFile(path, func)
	local content
	if isfile(path) then
		content = readfile(path)
	end
	if content and #content >= 100 and path:find('%.lua$') then
		local ok, fn = pcall(loadstring, content)
		if not ok or type(fn) ~= 'function' then content = nil end
	end
	if not content or #content < 100 or (not (shared.LarpDeveloper and shared.LarpOwner) and content:sub(1, #LARPWATER) ~= LARPWATER) then
		_dstats.misses += 1
		if _pending[path] then
			repeat task.wait(0.1) until not _pending[path]
			content = isfile(path) and readfile(path) or nil
		else
			_pending[path] = true
			local relative = select(1, path:gsub('LarpV4/', ''))
			local suc, res
			local urls = {
				ROOT..LARPCOMMIT..'/'..relative,
				ROOT..'main/'..relative,
				'https://cdn.jsdelivr.net/gh/exuric/VPrivate@'..LARPCOMMIT..'/'..relative,
				'https://cdn.jsdelivr.net/gh/exuric/VPrivate@main/'..relative,
			}
			for i = 1, 10 do
				local base = urls[((i - 1) % #urls) + 1]
				local url = base..'?v='..LARPCOMMIT..'_'..i
				suc, res = pcall(function() return game:HttpGet(url, true) end)
				if suc and res and res ~= '404: Not Found' and not (#res < 100 and path:find('.lua')) then break end
				_dstats.retries += 1
				task.wait(math.min(0.3 * i, 1.5))
			end
			_pending[path] = nil
			if not suc or res == '404: Not Found' or (#res < 100 and path:find('.lua')) then
				error(res or 'Download failed')
			end
			if path:find('.lua') then
				res = LARPWATER..res
			end
		content = res
		writefile(path, content)
		getgenv().LarpDownloaded = (getgenv().LarpDownloaded or 0) + 1
		end
	else
		_dstats.hits += 1
	end
	if func then
		return func(path)
	end
	return content
end

local function downloadConcurrent(paths)
	local done = 0
	for _, path in paths do
		task.spawn(function()
			pcall(downloadFile, path)
			done += 1
		end)
	end
	while done < #paths do task.wait(0.05) end
end

local function showNotify(text)
	task.spawn(function()
		local gui = Instance.new('ScreenGui')
		gui.Name = 'LarpNotify'
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.Parent = playersService.LocalPlayer and playersService.LocalPlayer.PlayerGui or cloneref(game:GetService('CoreGui'))
		local label = Instance.new('TextLabel')
		label.Size = UDim2.new(1, 0, 0, 30)
		label.Position = UDim2.new(0, 0, 1, -40)
		label.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		label.BackgroundTransparency = 0.4
		label.BorderSizePixel = 0
		label.Text = text
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextSize = 16
		label.Font = Enum.Font.Gotham
		label.Parent = gui
		task.wait(5)
		gui:Destroy()
	end)
end
	local function downloadSplit(base)
	if isfile(base) then return readfile(base) end
	local data = {}
	for i = 0, 1 do
		local ok, res
		for attempt = 1, 3 do
			ok, res = pcall(function()
				return game:HttpGet(ROOT..'main/'..select(1, base:gsub('^LarpV4/', ''))..'.'..i, true)
			end)
			if ok and typeof(res) == 'string' and res ~= '404: Not Found' then break end
			_dstats.retries += 1
			if attempt < 3 then task.wait(0.5 * attempt) end
		end
		if not ok or typeof(res) ~= 'string' or res == '404: Not Found' then
			error('Failed to download '..base..'.'..i..(ok and '' or ': '..tostring(res)))
		end
		table.insert(data, res)
	end
	local content = table.concat(data)
	content = '--This watermark is used to delete the file if its cached, remove it to make the file persist after larp updates.\n'..content
	writefile(base, content)
	return content
end

local BEDWARS_UNIVERSE_ID = 2619619496
local BEDWARS_GAME_PATH = 'LarpV4/games/6872274481.lua'
local function resolveGameScript()
	local placeId = tonumber(game.PlaceId) or 0
	if placeId == 6872265039 then
		return 'LarpV4/games/6872265039.lua', '6872265039', 6872265039
	end
	if placeId == 6872274481 or placeId == 8560631822 or placeId == 8444591321 or tonumber(game.GameId) == BEDWARS_UNIVERSE_ID then
		return BEDWARS_GAME_PATH, 'bedwars', 6872274481
	end
	return 'LarpV4/games/'..placeId..'.lua', tostring(placeId), placeId
end

local function finishLoading()
	larp.Init = nil
	larp:Load()
	task.spawn(function()
		repeat
			larp:Save()
			task.wait(10)
		until not larp.Loaded
	end)
	showNotify('LarpV4/ ready: guis, games, libraries, assets, profiles ('..(getgenv().LarpDownloaded or 0)..' new files)')

	local function luaQuote(value)
		return '"'..tostring(value):gsub('[%c"\\]', function(char)
			return ({['"'] = '\\"', ['\\'] = '\\\\', ['\n'] = '\\n', ['\r'] = '\\r', ['\t'] = '\\t'})[char] or string.format('\\%03d', char:byte())
		end)..'"'
	end

	local function luaSerialize(value, seen)
		local valueType = type(value)
		if valueType == 'string' then
			return luaQuote(value)
		elseif valueType == 'number' then
			if value ~= value or value == math.huge or value == -math.huge then
				return '0'
			end
			return tostring(value)
		elseif valueType == 'boolean' then
			return value and 'true' or 'false'
		elseif valueType ~= 'table' then
			return 'nil'
		end

		seen = seen or {}
		if seen[value] then
			return 'nil'
		end
		seen[value] = true
		local parts = {}
		for key, item in pairs(value) do
			local keyType = type(key)
			local encodedKey
			if keyType == 'string' then
				encodedKey = '['..luaQuote(key)..']'
			elseif keyType == 'number' and key == key and key ~= math.huge and key ~= -math.huge then
				encodedKey = '['..tostring(key)..']'
			end
			if encodedKey then
				local encodedValue = luaSerialize(item, seen)
				if encodedValue ~= 'nil' then
					parts[#parts + 1] = encodedKey..'='..encodedValue
				end
			end
		end
		seen[value] = nil
		return '{'..table.concat(parts, ',')..'}'
	end

	local teleportedServers
	larp:Clean(playersService.LocalPlayer.OnTeleport:Connect(function()
		if (not teleportedServers) and (not shared.LarpIndependent) and (larp.AutoExecute == nil or larp.AutoExecute.Enabled) then
			teleportedServers = true
			local configLiteral = luaSerialize(license or {})
			local initUrl = ROOT..'main/init.lua?v='
			local teleportScript = table.concat({
				'shared.larpreload = true',
				'if shared.LarpDeveloper and shared.LarpOwner then',
				"\tloadstring(readfile('LarpV4/main.lua'), 'main')("..configLiteral..')',
				'else',
				'\tloadstring(game:HttpGet('..luaQuote(initUrl)..'..tick(), true), \'init\')('..configLiteral..')',
				'end',
			}, '\n')
			if shared.LarpDeveloper and shared.LarpOwner then
				teleportScript = 'shared.LarpDeveloper = true\n'..teleportScript
			end
			if shared.LarpCustomProfile then
				teleportScript = 'shared.LarpCustomProfile = '..luaQuote(shared.LarpCustomProfile)..'\n'..teleportScript
			end
			larp:Save()
			queue_on_teleport(teleportScript)
		end
	end))

	if not shared.larpreload then
		if not shared.larpreload then
			if larp.Settings.GUI and larp.Settings.GUI.Options['GUI bind indicator'].Enabled then
				larp:CreateNotification('Finished Loading', 'Press '..table.concat(larp.GUIBind.Keys, ' + '):upper()..' to open GUI', 5)
			end
			task.delay(1, function()
				larp:CreateNotification('Larp V4', 'Larp V4 Loaded', 5, 'info')
			end)
			task.delay(0.05 + cloneref(game:GetService('RunService')).PostSimulation:Wait(), function()
				if shared.updated then
					local commit = isfile('LarpV4/profiles/commit.txt') and readfile('LarpV4/profiles/commit.txt') or 'unknown'
					larp:CreateNotification('Larp V4', 'Script has updated from '..tostring(shared.updated)..' to '..commit, 10, 'info')
				end
			end)
		task.delay(3, function()
			larp:CreateNotification('Larp V4', 'Security & performance update applied - some features may behave differently', 8, 'warning')
		end)
		end
	end
end

if not isfile('LarpV4/profiles/gui.txt') then
	writefile('LarpV4/profiles/gui.txt', 'new')
end
local gui = 'larp'--readfile('LarpV4/profiles/gui.txt')

task.spawn(function()
	task.wait()
	if not isfolder('LarpV4/assets/'..gui) then
		makefolder('LarpV4/assets/'..gui)
	end
	if not isfolder('LarpV4/assets/new') then
		makefolder('LarpV4/assets/new')
	end
	-- Warm the cache for universal + the game script in parallel with GUI
	-- load. downloadFile coordinates concurrent fetches through _pending, so
	-- the later calls that need these files will read the finished writefile.
	do
		local gamePath = resolveGameScript()
		task.spawn(function() pcall(downloadFile, 'LarpV4/games/universal.lua') end)
		task.spawn(function() pcall(downloadFile, gamePath) end)
	end
	larp = loadstring(downloadFile('LarpV4/guis/larp2.lua'), 'gui')(license)
	if type(larp) ~= 'table' or type(larp.Load) ~= 'function' then
		pcall(writefile, 'LarpV4/guis/larp2.lua', '')
		larp = loadstring(downloadFile('LarpV4/guis/larp2.lua'), 'gui')(license)
	end
	if type(larp) ~= 'table' or type(larp.Load) ~= 'function' then
		error('larp.lua did not return a valid api table' .. (type(larp) == 'table' and ' (missing Load)' or (larp and ': '..tostring(larp) or '')))
	end
	shared.larp = larp
	_G.larp = larp
	getgenv().larp = larp
	getgenv().used_init = true

	task.spawn(function()
		task.wait()
		if not shared.LarpIndependent then
			loadstring(downloadFile('LarpV4/games/universal.lua'), 'universal')(license)
			task.wait()
			do
				local gamePath, chunkName, profilePlace = resolveGameScript()
				larp.Place = profilePlace
				if isfile(gamePath) then
					local cached = readfile(gamePath)
					if #cached < 100 or cached:sub(1, #LARPWATER) ~= LARPWATER then
						pcall(delfile, gamePath)
					end
				end
				pcall(function()
					loadstring(downloadFile(gamePath), chunkName)(license)
				end)
			end
			task.wait()
			finishLoading()
		else
			larp.Init = finishLoading
		end
	end)
end)

if shared.LarpIndependent then
	return larp
end