local fs = require("@lune/fs")
local luau = require("@lune/luau")

local playerProfilesSource =
	fs.readFile("src/shared/ServerScriptService/Shared/PlayerProfiles.luau")

local function createHarness(options: any)
	options = options or {}
	local scheduler = { time = 0, tasks = {}, errors = {}, logs = {} }

	local function recordLog(level: string, ...)
		local parts = {}
		for index = 1, select("#", ...) do
			parts[#parts + 1] = tostring(select(index, ...))
		end
		table.insert(scheduler.logs, { level = level, text = table.concat(parts, " ") })
	end

	local function resumeTask(task: any, ...)
		local results = table.pack(pcall(coroutine.resume, task.co, ...))
		if not results[1] or not results[2] then
			task.dead = true
			task.wakeAt = math.huge
			local err = if results[1] then results[3] else results[2]
			table.insert(scheduler.errors, tostring(err))
			return
		end
		if coroutine.status(task.co) == "dead" then
			task.dead = true
			task.wakeAt = math.huge
			task.result = table.pack(table.unpack(results, 3, results.n))
			return
		end
		local duration = results[3]
		if type(duration) ~= "number" or duration ~= duration or duration == math.huge then
			duration = 0
		elseif duration < 0 then
			duration = 0
		end
		task.waitStarted = scheduler.time
		task.wakeAt = scheduler.time + duration
	end

	local function spawn(fn: () -> (), ...)
		local task = {
			co = coroutine.create(fn),
			dead = false,
			wakeAt = math.huge,
		}
		table.insert(scheduler.tasks, task)
		resumeTask(task, ...)
		return task
	end
	scheduler.spawn = spawn

	function scheduler.wait(seconds: number?)
		return coroutine.yield(if seconds == nil then 0.1 else seconds)
	end

	function scheduler.advance(seconds: number?)
		local target = scheduler.time + (seconds or 0)
		local guard = 0
		while true do
			local nextTime = math.huge
			for _, task in scheduler.tasks do
				if not task.dead and task.wakeAt <= target and task.wakeAt < nextTime then
					nextTime = task.wakeAt
				end
			end
			if nextTime == math.huge then
				break
			end
			if nextTime > scheduler.time then
				scheduler.time = nextTime
			end
			local due = {}
			for _, task in scheduler.tasks do
				if not task.dead and task.wakeAt <= scheduler.time then
					table.insert(due, task)
				end
			end
			for _, task in due do
				if not task.dead then
					task.wakeAt = math.huge
					local elapsed = scheduler.time - (task.waitStarted or scheduler.time)
					resumeTask(task, elapsed)
				end
			end
			guard += 1
			if guard > 200000 then
				error("scheduler did not settle")
			end
		end
		scheduler.time = target
	end

	function scheduler.runNow(fn: () -> any, ...)
		local errorsBefore = #scheduler.errors
		local task = spawn(fn, ...)
		if #scheduler.errors > errorsBefore then
			error("unexpected error: " .. tostring(scheduler.errors[#scheduler.errors]))
		end
		assert(task.dead, "expected call to complete without yielding")
		return table.unpack(task.result, 1, task.result.n)
	end

	local function newSignal()
		local listeners = {}
		local signal = { listeners = listeners }
		function signal:Connect(fn: (any) -> ())
			table.insert(listeners, fn)
			local connected = true
			return {
				Disconnect = function()
					if not connected then
						return
					end
					connected = false
					local index = table.find(listeners, fn)
					if index then
						table.remove(listeners, index)
					end
				end,
			}
		end
		function signal:fire(...)
			for _, listener in table.clone(listeners) do
				spawn(listener, ...)
			end
		end
		return signal
	end

	local dataStoreCalls = {
		service = 0,
		getDataStore = 0,
		getAsync = {},
		setAsync = 0,
		updateAsync = 0,
		removeAsync = 0,
	}
	local dataStoreService = {}
	local oldStore = {}
	function dataStoreService:GetDataStore(name: string)
		dataStoreCalls.getDataStore += 1
		dataStoreCalls.storeName = name
		return oldStore
	end
	function oldStore:GetAsync(key: string)
		table.insert(dataStoreCalls.getAsync, key)
		local attempt = #dataStoreCalls.getAsync
		if options.getAsync then
			return options.getAsync(key, attempt)
		end
		return nil
	end
	function oldStore:SetAsync()
		dataStoreCalls.setAsync += 1
		error("legacy SetAsync must never be called")
	end
	function oldStore:UpdateAsync()
		dataStoreCalls.updateAsync += 1
		error("legacy UpdateAsync must never be called")
	end
	function oldStore:RemoveAsync()
		dataStoreCalls.removeAsync += 1
		error("legacy RemoveAsync must never be called")
	end

	local added, removing = newSignal(), newSignal()
	local players = {
		PlayerAdded = added,
		PlayerRemoving = removing,
		_members = {},
	}
	function players:GetPlayers()
		return table.clone(players._members)
	end

	local runService = {
		IsStudio = function()
			return options.isStudio ~= false
		end,
	}

	local bindCallbacks = {}
	local game = {
		GetService = function(_, name: string)
			if name == "Players" then
				return players
			elseif name == "RunService" then
				return runService
			elseif name == "DataStoreService" then
				dataStoreCalls.service += 1
				return dataStoreService
			end
			error("unexpected service " .. tostring(name))
		end,
	}
	if options.bindToClose ~= false then
		function game:BindToClose(callback: () -> ())
			table.insert(bindCallbacks, callback)
		end
	end

	local fakeOs = table.clone(os)
	fakeOs.clock = function()
		return scheduler.time
	end
	fakeOs.time = function()
		return 1767225600 + scheduler.time
	end

	local nextProfile = nil
	local mockCalls, liveCalls = 0, 0
	local function takeProfile()
		local profile = nextProfile
		if options.loadDelay and options.loadDelay > 0 then
			scheduler.wait(options.loadDelay)
		end
		return profile
	end

	local mockStore = {}
	function mockStore:StartSessionAsync()
		mockCalls += 1
		return takeProfile()
	end

	local liveStore = { Mock = mockStore }
	function liveStore:StartSessionAsync()
		liveCalls += 1
		return takeProfile()
	end

	local storeModule = {
		New = function()
			return liveStore
		end,
	}

	local config = {
		storeName = "Test",
		useLiveDataInStudio = options.useLiveDataInStudio == true,
		template = options.template or {},
	}

	local shared = {
		ProfileConfig = "config",
		Parent = { ServerPackages = { ProfileStore = "store" } },
	}

	local taskLib = {
		spawn = function(fn: () -> (), ...)
			return spawn(fn, ...)
		end,
		defer = function(fn: () -> (), ...)
			return spawn(fn, ...)
		end,
		wait = function(seconds: number?)
			return scheduler.wait(seconds)
		end,
	}

	local environment = {
		script = { Parent = shared },
		game = game,
		require = function(name: string)
			if name == "store" then
				return storeModule
			elseif name == "config" then
				return config
			end
			error("unexpected require: " .. tostring(name))
		end,
		task = taskLib,
		os = fakeOs,
		tick = function()
			return scheduler.time
		end,
		time = function()
			return scheduler.time
		end,
		warn = function(...)
			recordLog("warn", ...)
		end,
		print = function(...)
			recordLog("print", ...)
		end,
	}

	local manager = luau.load(playerProfilesSource, { environment = environment })()

	local function newProfile(data: any?)
		local profile = {
			Data = data or {},
			OnSessionEnd = newSignal(),
			OnLastSave = newSignal(),
			active = true,
			endCalls = 0,
		}
		function profile:IsActive()
			return self.active
		end
		function profile:AddUserId(userId: number)
			self.userId = userId
		end
		function profile:Reconcile()
			self.reconciled = true
		end
		function profile:EndSession()
			self.endCalls += 1
			if self.active then
				self.active = false
				self.OnSessionEnd:fire()
			end
		end
		return profile
	end

	local function createPlayer(userId: number)
		return {
			UserId = userId,
			Name = "Player" .. tostring(userId),
			Parent = players,
			Kick = function(self, message: string?)
				self.kicked = true
				self.kickMessage = message
			end,
		}
	end

	local function joinPlayer(userId: number)
		local player = createPlayer(userId)
		table.insert(players._members, player)
		added:fire(player)
		return player
	end

	local function leavePlayer(player: any)
		player.Parent = nil
		local index = table.find(players._members, player)
		if index then
			table.remove(players._members, index)
		end
		removing:fire(player)
	end

	local harness: any = {
		manager = manager,
		scheduler = scheduler,
		players = players,
		added = added,
		removing = removing,
		config = config,
		dataStoreCalls = dataStoreCalls,
		bindCallbacks = bindCallbacks,
		newProfile = newProfile,
		createPlayer = createPlayer,
		joinPlayer = joinPlayer,
		leavePlayer = leavePlayer,
		setNextProfile = function(profile: any)
			nextProfile = profile
		end,
		counts = function()
			return { mock = mockCalls, live = liveCalls }
		end,
		fireBindToClose = function()
			for _, callback in bindCallbacks do
				spawn(callback)
			end
		end,
		logs = function()
			return scheduler.logs
		end,
		logged = function(text: string)
			for _, entry in scheduler.logs do
				if string.find(entry.text, text, 1, true) then
					return true
				end
			end
			return false
		end,
		errors = function()
			return scheduler.errors
		end,
	}
	return harness
end

local function assertNoErrors(harness: any, message: string)
	local errors = harness.errors()
	assert(#errors == 0, message .. ": " .. tostring(errors[1]))
end

-- Basic load, mock storage, listener registration and unsubscribe.

do
	local harness = createHarness()
	local profile = harness.newProfile({})
	harness.setNextProfile(profile)

	local loadedCalls = {}
	local off = harness.manager.onLoaded(function(player, data)
		table.insert(loadedCalls, {
			player = player,
			data = data,
			active = harness.manager.get(player),
		})
	end)

	local player = harness.joinPlayer(101)
	local counts = harness.counts()
	assert(
		counts.mock == 1 and counts.live == 0,
		"Studio without useLiveDataInStudio must use mock ProfileStore"
	)
	assert(
		harness.dataStoreCalls.service == 0
			and harness.dataStoreCalls.getDataStore == 0
			and #harness.dataStoreCalls.getAsync == 0,
		"mock storage must never touch DataStoreService"
	)
	assert(
		profile.userId == 101 and profile.reconciled,
		"AddUserId and Reconcile must run before loading"
	)
	assert(harness.manager.get(player) == profile.Data, "get returns active profile data")
	assert(#loadedCalls == 1, "onLoaded runs once for a new load")
	assert(
		loadedCalls[1].player == player
			and loadedCalls[1].data == profile.Data
			and loadedCalls[1].active == profile.Data,
		"onLoaded listener must see the active data"
	)
	local waited = harness.scheduler.runNow(function()
		return harness.manager.wait(player)
	end)
	assert(waited == profile.Data, "wait returns loaded data immediately")
	assert(harness.scheduler.time == 0, "wait on a loaded profile must not yield")

	off()
	off()
	local secondProfile = harness.newProfile({})
	harness.setNextProfile(secondProfile)
	local secondPlayer = harness.joinPlayer(102)
	assert(#loadedCalls == 1, "unsubscribed onLoaded listener must not run")
	assert(harness.manager.get(secondPlayer) == secondProfile.Data)

	-- Keep an existing listener active so a late registration cannot re-notify it.
	local offEarlier = harness.manager.onLoaded(function(p, data)
		table.insert(loadedCalls, {
			player = p,
			data = data,
			active = harness.manager.get(p),
		})
	end)
	assert(
		#loadedCalls == 3,
		"a newly registered listener runs once for each already loaded profile"
	)
	local loadedBeforeLate = #loadedCalls

	local lateSeen = {}
	local offLate = harness.manager.onLoaded(function(p, data)
		table.insert(lateSeen, p)
		assert(harness.manager.get(p) == data, "late onLoaded listener sees active data")
		assert(
			#loadedCalls == loadedBeforeLate,
			"late onLoaded registration must not re-notify earlier listeners"
		)
	end)
	assert(
		#loadedCalls == loadedBeforeLate,
		"earlier onLoaded listeners must not run again for already-loaded profiles"
	)
	assert(#lateSeen == 2, "late onLoaded listener runs for every already loaded profile")
	assert(lateSeen[1] == player and lateSeen[2] == secondPlayer)
	offEarlier()
	offLate()
	offLate()
	local thirdProfile = harness.newProfile({})
	harness.setNextProfile(thirdProfile)
	local thirdPlayer = harness.joinPlayer(103)
	assert(#lateSeen == 2, "unsubscribed late listener must not run for future loads")
	assert(harness.manager.get(thirdPlayer) == thirdProfile.Data)

	assert(not pcall(function()
		harness.manager.onLoaded(nil)
	end), "onLoaded must reject nil")
	assert(not pcall(function()
		harness.manager.onLoaded(5)
	end), "onLoaded must reject a number")
	assert(not pcall(function()
		harness.manager.onLoaded("listener")
	end), "onLoaded must reject a string")
	assert(not pcall(function()
		harness.manager.onLoaded({})
	end), "onLoaded must reject a table")

	assertNoErrors(harness, "basic load scenario")
end

-- onLoaded listeners run through task.spawn in order; a yielding listener does not block loading.

do
	local harness = createHarness()
	local profile = harness.newProfile({ tag = "yield" })
	harness.setNextProfile(profile)
	local order = {}

	harness.manager.onLoaded(function(player, data)
		table.insert(order, "first:start")
		assert(harness.manager.get(player) == data)
		harness.scheduler.wait(10)
		table.insert(order, "first:end")
	end)
	harness.manager.onLoaded(function(player, data)
		table.insert(order, "second")
		assert(harness.manager.get(player) == data)
	end)

	local player = harness.joinPlayer(201)
	assert(
		harness.manager.get(player) == profile.Data,
		"yielding onLoaded listener must not delay loading"
	)
	local waited = harness.scheduler.runNow(function()
		return harness.manager.wait(player)
	end)
	assert(waited == profile.Data, "yielding onLoaded listener must not delay wait")
	assert(
		table.concat(order, ",") == "first:start,second",
		"listeners must start in registration order while the first is yielding"
	)
	assert(harness.scheduler.time == 0, "loading must not wait for a yielding listener")

	harness.scheduler.advance(10)
	assert(
		table.concat(order, ",") == "first:start,second,first:end",
		"yielding listener should resume later"
	)
	assertNoErrors(harness, "yielding onLoaded listener scenario")
end

-- A throwing onLoaded listener is caught and logged without stopping others or loading.

do
	local harness = createHarness()
	local profile = harness.newProfile({ tag = "error" })
	harness.setNextProfile(profile)
	local calls = {}

	harness.manager.onLoaded(function()
		table.insert(calls, "throw")
		error("onLoaded boom")
	end)
	harness.manager.onLoaded(function(player, data)
		table.insert(calls, "after")
		assert(harness.manager.get(player) == data)
	end)

	local player = harness.joinPlayer(202)
	assert(
		table.concat(calls, ",") == "throw,after",
		"throwing onLoaded listener must not stop later listeners"
	)
	assert(
		harness.manager.get(player) == profile.Data,
		"throwing onLoaded listener must not break loading"
	)
	assert(
		#harness.errors() == 0,
		"onLoaded listener errors must be caught inside the protected call"
	)
	assert(harness.logged("onLoaded listener failed"), "onLoaded listener errors must be logged")

	local lateOk = pcall(function()
		harness.manager.onLoaded(function()
			error("late onLoaded boom")
		end)
	end)
	assert(lateOk, "errors from a late onLoaded listener must be caught")
	assert(
		harness.logged("onLoaded listener failed"),
		"late onLoaded listener errors must be logged"
	)
	assert(
		harness.manager.get(player) == profile.Data,
		"late listener error must not unload the profile"
	)
	assertNoErrors(harness, "throwing onLoaded listener scenario")
end

-- Failed load kicks, does not notify listeners, and does not publish data.

do
	local harness = createHarness()
	local loaded, released = 0, 0
	harness.manager.onLoaded(function()
		loaded += 1
	end)
	harness.manager.onReleasing(function()
		released += 1
	end)
	harness.setNextProfile(nil)
	local player = harness.joinPlayer(401)
	assert(player.kicked, "failed load must kick the player")
	assert(harness.manager.get(player) == nil, "failed load must not publish data")
	assert(loaded == 0, "failed load must not call onLoaded")
	assert(released == 0, "failed load must not call onReleasing")
	assertNoErrors(harness, "failed load scenario")
end

-- Duplicate PlayerAdded while loaded is ignored.

do
	local harness = createHarness()
	local profile = harness.newProfile({})
	harness.setNextProfile(profile)
	local loaded = 0
	harness.manager.onLoaded(function()
		loaded += 1
	end)
	local player = harness.joinPlayer(501)
	harness.added:fire(player)
	assert(harness.counts().mock == 1, "duplicate join must not start a second session")
	assert(loaded == 1, "duplicate join must not call onLoaded again")
	assert(harness.manager.get(player) == profile.Data)
	assertNoErrors(harness, "duplicate join scenario")
end

-- wait: timeout <= 0 returns immediately.

do
	local harness = createHarness()
	local waitingPlayer = harness.createPlayer(601)
	waitingPlayer.Parent = harness.players
	local result = harness.scheduler.runNow(function()
		return harness.manager.wait(waitingPlayer, 0)
	end)
	assert(result == nil, "timeout 0 on an unloaded player returns nil immediately")
	result = harness.scheduler.runNow(function()
		return harness.manager.wait(waitingPlayer, -5)
	end)
	assert(result == nil, "negative timeout on an unloaded player returns nil immediately")

	local profile = harness.newProfile({ value = "ready" })
	harness.setNextProfile(profile)
	local loadedPlayer = harness.joinPlayer(602)
	local loadedData = harness.scheduler.runNow(function()
		return harness.manager.wait(loadedPlayer, 0)
	end)
	assert(loadedData == profile.Data, "timeout 0 still returns already loaded data")
	loadedData = harness.scheduler.runNow(function()
		return harness.manager.wait(loadedPlayer, -2)
	end)
	assert(loadedData == profile.Data, "negative timeout still returns already loaded data")
	assertNoErrors(harness, "immediate wait scenario")
end

-- wait: polls until loaded, timeout and leave.

do
	local harness = createHarness({ loadDelay = 0.35 })
	local profile = harness.newProfile({ value = "delayed" })
	harness.setNextProfile(profile)
	local loaded = false
	harness.manager.onLoaded(function()
		loaded = true
	end)
	local player = harness.joinPlayer(603)
	assert(
		harness.manager.get(player) == nil,
		"profile must not be active during the session delay"
	)

	local waitTask = harness.scheduler.spawn(function()
		return harness.manager.wait(player, 5)
	end)
	assert(not waitTask.dead, "wait must yield while the profile is loading")
	harness.scheduler.advance(0.5)
	assert(waitTask.dead, "wait must return after the profile loads")
	assert(waitTask.result[1] == profile.Data, "wait returns the loaded data")
	assert(loaded, "profile should be loaded after the delay")
	assertNoErrors(harness, "wait until loaded scenario")
end

do
	local harness = createHarness()
	local player = harness.createPlayer(604)
	player.Parent = harness.players
	local waitTask = harness.scheduler.spawn(function()
		return harness.manager.wait(player, 0.25)
	end)
	assert(not waitTask.dead, "wait must yield until its timeout")
	harness.scheduler.advance(0.2)
	assert(not waitTask.dead, "wait must not expire before the timeout")
	harness.scheduler.advance(0.1)
	assert(waitTask.dead, "wait must finish at the timeout")
	assert(waitTask.result[1] == nil, "wait returns nil on timeout")
	assertNoErrors(harness, "wait timeout scenario")
end

do
	local harness = createHarness()
	local player = harness.createPlayer(605)
	player.Parent = harness.players
	local waitTask = harness.scheduler.spawn(function()
		return harness.manager.wait(player)
	end)
	harness.scheduler.advance(29.5)
	assert(not waitTask.dead, "default wait timeout must not expire before 30 seconds")
	harness.scheduler.advance(1)
	assert(waitTask.dead, "default wait timeout should expire around 30 seconds")
	assert(waitTask.result[1] == nil, "default wait timeout returns nil")
	assertNoErrors(harness, "default wait timeout scenario")
end

do
	local harness = createHarness()
	local player = harness.createPlayer(606)
	player.Parent = harness.players
	local waitTask = harness.scheduler.spawn(function()
		return harness.manager.wait(player, 10)
	end)
	harness.scheduler.advance(0.15)
	assert(not waitTask.dead, "wait should still be polling before the player leaves")
	player.Parent = nil
	harness.scheduler.advance(0.2)
	assert(waitTask.dead, "wait must stop when the player leaves")
	assert(waitTask.result[1] == nil, "wait returns nil when the player leaves")
	assert(harness.scheduler.time < 1, "wait on leave must not run to its timeout")
	assertNoErrors(harness, "wait leave scenario")
end

-- onReleasing: validation, unsubscribe, registration order, get during release.

do
	local harness = createHarness()
	assert(not pcall(function()
		harness.manager.onReleasing(nil)
	end), "onReleasing must reject nil")
	assert(not pcall(function()
		harness.manager.onReleasing(5)
	end), "onReleasing must reject a number")
	assert(not pcall(function()
		harness.manager.onReleasing("listener")
	end), "onReleasing must reject a string")

	local profile = harness.newProfile({ id = "release-order" })
	harness.setNextProfile(profile)
	local player = harness.joinPlayer(701)
	local order = {}
	local off1 = harness.manager.onReleasing(function(p, data)
		table.insert(order, "first")
		assert(p == player and data == profile.Data)
		assert(harness.manager.get(player) == data, "get must return data during onReleasing")
		assert(profile:IsActive(), "PlayerRemoving release listeners run before EndSession")
	end)
	local off2 = harness.manager.onReleasing(function(p, data)
		table.insert(order, "second")
		assert(harness.manager.get(p) == data)
	end)
	assert(#order == 0, "onReleasing must not run on registration")
	off1()
	off1()
	harness.leavePlayer(player)
	assert(table.concat(order, ",") == "second", "unsubscribed release listener must not run")
	assert(
		profile.endCalls == 1 and not profile.active,
		"leaving must call EndSession exactly once"
	)
	assert(harness.manager.get(player) == nil, "get returns nil after release")
	assert(not player.kicked, "a leaving player must not be kicked")
	off2()
	off2()
	harness.removing:fire(player)
	assert(#order == 1, "release must notify once per session")

	local profile2 = harness.newProfile({})
	harness.setNextProfile(profile2)
	local player2 = harness.joinPlayer(702)
	harness.manager.onReleasing(function()
		table.insert(order, "a")
	end)
	harness.manager.onReleasing(function()
		table.insert(order, "b")
	end)
	harness.manager.onReleasing(function()
		table.insert(order, "c")
	end)
	harness.leavePlayer(player2)
	assert(
		table.concat(order, ",") == "second,a,b,c",
		"release listeners must run in registration order"
	)
	assertNoErrors(harness, "release order scenario")
end

-- A throwing release listener does not stop other listeners or the release.

do
	local harness = createHarness()
	local profile = harness.newProfile({})
	harness.setNextProfile(profile)
	local player = harness.joinPlayer(703)
	local calls = {}
	harness.manager.onReleasing(function()
		table.insert(calls, "throw")
		error("release boom")
	end)
	harness.manager.onReleasing(function(p, data)
		table.insert(calls, "after")
		assert(harness.manager.get(p) == data)
	end)
	harness.leavePlayer(player)
	assert(
		table.concat(calls, ",") == "throw,after",
		"throwing release listener must not stop later listeners"
	)
	assert(
		harness.manager.get(player) == nil,
		"release must still clear the profile after a listener error"
	)
	assert(
		profile.endCalls == 1 and not profile.active,
		"release must still end the session after a listener error"
	)
	assert(not player.kicked, "leaving with a throwing listener must not kick")
	assert(#harness.errors() == 0, "release listener errors must be caught")
	assert(#harness.logs() > 0, "release listener errors must be logged")
	assertNoErrors(harness, "throwing release listener scenario")
end

-- OnLastSave notifies once before the session ends; OnSessionEnd after it must not notify twice.

do
	local harness = createHarness()
	local profile = harness.newProfile({ id = "steal" })
	harness.setNextProfile(profile)
	local player = harness.joinPlayer(704)
	local releaseCount = 0
	harness.manager.onReleasing(function(p, data)
		releaseCount += 1
		assert(p == player and data == profile.Data)
		assert(harness.manager.get(player) == data, "get returns data during OnLastSave release")
		assert(profile:IsActive(), "OnLastSave release runs while the session is still active")
	end)

	profile.OnLastSave:fire()
	assert(releaseCount == 1, "OnLastSave must notify release listeners once")
	assert(profile:IsActive(), "OnLastSave notification must not end the session")
	assert(profile.endCalls == 0, "PlayerProfiles must not call EndSession from OnLastSave")
	assert(not player.kicked, "OnLastSave alone should not kick the player")

	profile.active = false
	profile.OnSessionEnd:fire()
	assert(releaseCount == 1, "OnSessionEnd after OnLastSave must not notify twice")
	assert(player.kicked, "session end must kick the player")
	assert(harness.manager.get(player) == nil, "session end must clear the profile")
	assertNoErrors(harness, "session steal scenario")
end

-- OnSessionEnd alone is the fallback release trigger.

do
	local harness = createHarness()
	local profile = harness.newProfile({})
	harness.setNextProfile(profile)
	local player = harness.joinPlayer(705)
	local releaseCount = 0
	harness.manager.onReleasing(function(p, data)
		releaseCount += 1
		assert(p == player and data == profile.Data)
		assert(harness.manager.get(player) == data, "get returns data during OnSessionEnd release")
	end)

	profile.active = false
	profile.OnSessionEnd:fire()
	assert(releaseCount == 1, "OnSessionEnd must notify release listeners once")
	assert(player.kicked, "ended session must kick the player")
	assert(harness.manager.get(player) == nil, "ended session must clear the profile")

	profile.OnLastSave:fire()
	assert(releaseCount == 1, "a late trigger must not notify an already released session twice")
	assertNoErrors(harness, "OnSessionEnd fallback scenario")
end

-- BindToClose notifies every active profile once, does not end sessions, and guards later triggers.

do
	local harness = createHarness()
	local profile1 = harness.newProfile({ id = 1 })
	harness.setNextProfile(profile1)
	local player1 = harness.joinPlayer(801)
	local profile2 = harness.newProfile({ id = 2 })
	harness.setNextProfile(profile2)
	local player2 = harness.joinPlayer(802)
	assert(#harness.bindCallbacks > 0, "PlayerProfiles must register game:BindToClose when present")

	local releases = { [801] = 0, [802] = 0 }
	harness.manager.onReleasing(function(player, data)
		releases[player.UserId] += 1
		assert(harness.manager.get(player) == data, "get returns data during BindToClose release")
		if player == player1 then
			assert(data == profile1.Data)
		else
			assert(player == player2 and data == profile2.Data)
		end
	end)

	harness.fireBindToClose()
	assert(
		releases[801] == 1 and releases[802] == 1,
		"BindToClose must notify every active profile once"
	)
	assert(profile1.active and profile2.active, "BindToClose must not call EndSession")
	assert(
		profile1.endCalls == 0 and profile2.endCalls == 0,
		"BindToClose must leave sessions running"
	)
	assert(not player1.kicked and not player2.kicked, "BindToClose must not kick players")

	harness.fireBindToClose()
	assert(
		releases[801] == 1 and releases[802] == 1,
		"BindToClose must not re-notify an already notified session"
	)

	harness.leavePlayer(player1)
	assert(releases[801] == 1, "PlayerRemoving after BindToClose must not notify again")
	assert(
		profile1.endCalls == 1 and not profile1.active,
		"PlayerRemoving after BindToClose still ends the session"
	)
	assert(harness.manager.get(player1) == nil)

	profile2.OnLastSave:fire()
	assert(releases[802] == 1, "OnLastSave after BindToClose must not notify again")
	harness.leavePlayer(player2)
	assert(releases[802] == 1 and profile2.endCalls == 1 and harness.manager.get(player2) == nil)
	assertNoErrors(harness, "BindToClose scenario")
end

-- Missing BindToClose in mocks is guarded safely.

do
	local harness = createHarness({ bindToClose = false })
	local profile = harness.newProfile({})
	harness.setNextProfile(profile)
	local player = harness.joinPlayer(901)
	assert(harness.manager.get(player) == profile.Data)
	harness.leavePlayer(player)
	assert(harness.manager.get(player) == nil and profile.endCalls == 1)
	assertNoErrors(harness, "missing BindToClose scenario")
end

print("profile_lifecycle checks passed")
