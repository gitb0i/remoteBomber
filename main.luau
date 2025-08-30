local evList = {}
local fired = {}

local funcs = {}
local scriptList = {}

local onlyFired = false
local unrel = false
local oun = false

local RPAmt = 10
local RPST = false

local chunkCloning = true
local ChunkSize = 6

local ignoreParent = false

local luminosity = require(script.Parent.Luminosity)

local process = function(v)

	if v:IsA("RemoteEvent")  or v:IsA("UnreliableRemoteEvent") then

		table.insert(evList,v)
		v.OnClientEvent:Once(function(...)
			if not fired[v] then
				fired[v] = ...
			end
		end)

	elseif v:IsA("BindableEvent") then

		table.insert(evList,v)
		v.Event:Once(function(...)
			if not fired[v] then
				fired[v] = ...
			end
		end)

	end

	if v:IsA("RemoteFunction") or v:IsA("BindableFunction") then

		table.insert(funcs,v)

	end

end

for i,v in pairs(game:GetDescendants()) do

	process(v)

end

game.DescendantAdded:Connect(process)

local Window = luminosity.new("Remote Bomber", "v2.0.0", 4370345701)

local Tab1 = Window.Tab("Settings", 6026568198)

local Tab2 = Window.Tab("Firing", 6022668945)

local cheat1 = Tab2.Folder("Disablers","Disable certain types of interactions")

local replaceDestroysModule = false


cheat1.Button("Disable Recieving Bindables","X Client Functions",function()

	-- go back through the game anyway in case new ones were added
	for i,v in pairs(game:GetDescendants()) do

		if v:IsA("BindableFunction") then
			v.OnInvoke = print
		end

	end

end)




cheat1.Button("Disable Recieve Functions","X Client Returning",function()

	-- go back through the game anyway in case new ones were added
	for i,v in pairs(funcs) do

		if v:IsA("RemoteFunction") then
			v.OnClientInvoke = function()
				task.wait(999999)
			end
		end

	end

end)

cheat1.Button("Disable Send Functions","X Client Calling",function()

	-- go back through the game anyway in case new ones were added
	for i,v in pairs(funcs) do

		if v:IsA("RemoteFunction") then
			v:Destroy()
		end

	end

end)

cheat1.Button("Delete Events","Delete",function()
	for i,v in pairs(evList) do

		if v:IsA("BindableEvent") then
			v:Destroy()
		end

	end
end)

cheat1.Button("Delete Remote Events","Delete",function()
	for i,v in pairs(evList) do

		if v:IsA("RemoteEvent") then
			v:Destroy()
		end

	end
end)

cheat1.Button("Delete Unreliables","Delete",function()
	for i,v in pairs(evList) do

		if v:IsA("UnreliableRemoteEvent") then
			v:Destroy()
		end

	end
end)

local d1 = false
local cheat2 = Tab2.Cheat("Remote Spammer","Spam Remote Events",function(status)
	if status then 

		d1 = true

		local filtered = {}




		for i,v in pairs(evList) do
			if v:IsA("RemoteEvent") and not oun then
				table.insert(filtered,v)
			elseif v:IsA("UnreliableRemoteEvent") and unrel then
				table.insert(filtered,v)
			end
		end

		if onlyFired then
			local t = {}
			for i,v in pairs(filtered) do
				if fired[v] then table.insert(t,v) end
			end
			filtered = t
		end


		repeat 

			task.wait(.03)
			local nt = {}

			if not RPST then
				for i = 1,RPAmt do
					nt[i] = math.random(99999)
				end
			else
				for i = 1,RPAmt do

					nt[i] = game:GetService("HttpService"):GenerateGUID()

				end
			end

			for i,v in pairs(filtered) do
				v:FireServer( table.unpack(nt) )
			end

		until not d1

	else
		d1 = false
	end
end)

local cheat3 = Tab1.Folder("Universal","Applies to several categories")

cheat3.Slider("Payload Size", {Precise = true, Default = 1, Min = 0, Max = 256}, function(Status)
	RPAmt = Status
end)
cheat3.Toggle("Payload Stringify",function(Status)
	RPST = Status
end)

cheat3.Toggle("Only Fired", function(Status)
	onlyFired = Status
end)
cheat2.Toggle("Do Unreliables", function(Status)
	unrel = Status
end)
cheat2.Toggle("Only Unreliables", function(Status)
	oun = Status
end)

cheat3.Toggle("Replace Modules or locals deletes Old Ones",function(Status)
	replaceDestroysModule = Status
end)

cheat3.Toggle("Don't Chunk Clones",function(Status)
	chunkCloning = not Status
end)
cheat3.Slider("Chunking Size", {Precise = true, Default = 6, Min = 1, Max = 256}, function(Status)
	ChunkSize = Status
end)

cheat3.Toggle("Ignore Self",function(St)
	ignoreParent = St
end)

cheat3.Button("Update Script list", "Update", function()
	local sc = {}
	for i,v in pairs(game:GetDescendants()) do
		if v:IsA("Script") or v:IsA("ModuleScript") or v:IsA("LocalScript") --[[just to be sure]] then
			table.insert(sc,v)
		end
	end
	scriptList = sc
	print(sc)
end)

local d2 = false

local cheat4 = Tab2.Cheat("Repeater","Repeats EventCalls",function(State)

	for i,v in pairs(evList) do
		d2 = false
		if v:IsA("BindableEvent")  then
			v.Event:Connect(function(...)
				local tabbed = {table.pack(...)}
				if tabbed[#tabbed] ~= "__IGNORE" then
					v:Fire(...,"__IGNORE")
				end 
			end)
		end
	end		


end)

local Tab3 = Window.Tab("Scripts",7360649366)

local sc = {}
for i,v in pairs(game:GetDescendants()) do
	if v:IsA("Script") or v:IsA("ModuleScript") or v:IsA("LocalScript") --[[just to be sure]] then
		table.insert(sc,v)
	end
end
scriptList = sc

do 
	local doModules = false
	local doLocals = true
	local disableOld = false

	local t3c1 = Tab3.Cheat("Clone Scripts","Clones scripts to cause new issues",function(Condition)
		if Condition then
			local AT = 0
			for i,v in pairs(scriptList) do 					pcall(function()
					
					

					if v:FindFirstAncestorOfClass("Player") or v.Name == "output" then
						print(v)
					end
					if doLocals and v:IsA("LocalScript") then
						if chunkCloning and AT%ChunkSize == 0 then
							task.wait()
							AT+=1
						end
						--v.Archivable = true
						local cl = v:Clone()
						cl.Parent = v.Parent
						--print(cl:GetFullName())
						if disableOld then
							v.Disabled = true
						end
					end
					if v:IsA("ModuleScript") and doModules then
						v:Clone().Parent = v.Parent
						if chunkCloning and AT%ChunkSize == 0 then
							task.wait()
							AT+=1
						end
						if disableOld then
							v.Name = game:GetService("HttpService"):GenerateGUID()
						end
					end
				end)
			end
		end
	end)

	t3c1.Toggle("Do Modules", function(Status)
		doModules = Status
	end)
	t3c1.Toggle("Ignore Locals",function(Status)
		doLocals = not Status
	end)
	t3c1.Toggle("Disable Old",function(Status)
		disableOld = Status
	end)

end

local tf1 = Tab3.Folder("Utilities","Various Script-related Utilities")

tf1.Button("Replace Modules with new clones of the modules","Replace",function()
	local AT = 0
	for i,v in pairs(scriptList) do 					pcall(function()

			
			if v:IsA("ModuleScript") then
				if chunkCloning and AT%ChunkSize == 0 then
					task.wait()
					AT+=1
				end
				v:Clone().Parent = v.Parent
				if replaceDestroysModule then
					v:Destroy()
				else
					v.Name = game:GetService("HttpService"):GenerateGUID()
				end
			end
		end)
	end
end)



tf1.Button("Replace Local Scripts with new clones of the scripts","Replace",function()
	local AT = 0 
	for i,v in pairs(scriptList) do 
		pcall(function()


			if v:IsA("LocalScript") then
				if chunkCloning and AT%ChunkSize == 0 then
					task.wait()
					AT+=1
				end
				v:Clone().Parent = v.Parent
				if replaceDestroysModule then
					v:Destroy()
				else
					v.Name = game:GetService("HttpService"):GenerateGUID()
				end
			end
		end)
	end
end)


do 
	local doModules = false
	local doLocals = true
	local waitTime = 0 
	local amount = 0

	local t3c1 = Tab3.Cheat("Spam Clone Scripts","Clones scripts many times to duplicate behavior",function(Condition)
		local clns = 0
		if amount == 0 then
			amount = 99999999
		end
		if Condition then
			local AT = 0
			for cycle = 1,amount do 

				local itim = time()

				if time() < itim + waitTime*cycle/100 then
					repeat
						task.wait()
					until time() > itim + waitTime*cycle/100
				end

				for i,v in pairs(scriptList) do 
					pcall(function()
						if doLocals and v:IsA("LocalScript") then
							v:Clone().Parent = v.Parent
							if chunkCloning and AT%ChunkSize == 0 then
								task.wait()
								AT+=1
							end
						end
						if v:IsA("ModuleScript") and doModules then
							v:Clone().Parent = v.Parent
							if chunkCloning and AT%ChunkSize == 0 then
								task.wait()
								AT+=1
							end
						end
					end)
				end

				cycle+=1


			end



		end
	end)

	t3c1.Toggle("Do Modules", function(Status)
		doModules = Status
	end)
	t3c1.Toggle("Ignore Locals",function(Status)
		doLocals = not Status
	end)

	t3c1.Slider("waitTime (ms*10)",{Precise = true, Default = 0, Min = 0, Max = 256}, function(Status)
		waitTime = Status
	end)

	t3c1.Slider("Clone Cycle Limit",{Precise = true, Default = 1, Min = 0, Max = 400}, function(Status)
		amount = Status
	end)

end
