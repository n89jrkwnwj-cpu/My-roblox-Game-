local s=Instance.new("Script") s.Name="DF_Mehrspieler" s.Source=[==[-- Prüflauf mit mehreren Spielern, nur in Studio
local STS = game:GetService("StudioTestService")
local ok, args = pcall(function() return STS:GetTestArgs() end)
if not ok or type(args) ~= "string" or args:sub(1, 3) ~= "DF:" then return end
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local State = RS:WaitForChild("State")
local r = Instance.new("RemoteEvent") r.Name = "DF_Log" r.Parent = RS
workspace:SetAttribute("DF_Auto", true)
local fertig = false
local out, t0 = {}, os.clock()
local function add(x) table.insert(out, string.format("%5.1f %s", os.clock() - t0, x)) end
r.OnServerEvent:Connect(function(p, m) if tostring(m):find("Roblox]", 1, true) or tostring(m):find("Modus") then return end add("CLIENT " .. p.Name .. ": " .. tostring(m):sub(1, 220)) end)
game:GetService("LogService").MessageOut:Connect(function(m, ty)
	if ty == Enum.MessageType.MessageError then add("SERVERFEHLER " .. m:sub(1, 300)) end
end)
Players.PlayerAdded:Connect(function(p) add("kommt " .. p.Name) end)
Players.PlayerRemoving:Connect(function(p) add("geht " .. p.Name) end)
local function line()
	local s = { State:GetAttribute("Phase") or "?", tostring(State:GetAttribute("Blue")) .. ":" .. tostring(State:GetAttribute("Red")) }
	for _, p in Players:GetPlayers() do
		local c = p.Character local h = c and c:FindFirstChild("HumanoidRootPart")
		table.insert(s, p.Name .. ":" .. tostring(p:GetAttribute("Where")) .. " hp" .. tostring(p:GetAttribute("HP")) .. " y" .. (h and math.floor(h.Position.Y) or "?") .. " " .. tostring(p:GetAttribute("Team")) .. " Sitz " .. tostring(p:GetAttribute("Seat")) .. " von " .. tostring(p:GetAttribute("KilledBy")))
	end
	add(table.concat(s, " | "))
end
local function at(t, f) task.delay(t, function() local ok, e = pcall(f) if not ok then add("TEST " .. tostring(e)) end end) end
task.spawn(function() local ok, e = pcall(function()
	while #Players:GetPlayers() < 2 or Players:GetPlayers()[1]:GetAttribute("Where") ~= "ground" or Players:GetPlayers()[2]:GetAttribute("Where") ~= "ground" do task.wait(0.2) end
	task.wait(1)
	local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
	line()
	local alt = b:GetAttribute("Team") b:SetAttribute("Team", a:GetAttribute("Team"))
	for _, p in { a, b } do r:FireClient(p, "bot", false) end
	local w = workspace.Cars.Car1.PrimaryPart
	a.Character:PivotTo(w.CFrame * CFrame.new(-6.5, 2, 0)) b.Character:PivotTo(w.CFrame * CFrame.new(6.5, 2, 0))
	task.wait(1) r:FireClient(a, "car") task.wait(1) r:FireClient(b, "car") task.wait(1.2) line()
	r:FireClient(a, "gas", Vector2.new(0, 1)) task.wait(3) r:FireClient(a, "gas", Vector2.new(0, 0)) task.wait(1)
	add("Wagen " .. tostring(w.Position) .. " Mitfahrer " .. tostring(b.Character.HumanoidRootPart.Position))
	r:FireClient(a, "gas", nil) r:FireClient(a, "car") r:FireClient(b, "car") task.wait(1.5) line()
	add("Abstand " .. (a.Character.HumanoidRootPart.Position - w.Position).Magnitude .. " " .. (b.Character.HumanoidRootPart.Position - w.Position).Magnitude)
	b:SetAttribute("Team", alt)
	a.Character:PivotTo(CFrame.new(-470, 14, -30)) b.Character:PivotTo(CFrame.new(-440, 14, -30))
	for _, p in { a, b } do r:FireClient(p, "bot", true) end
	for i = 1, 2 do task.wait(1) if i % 2 == 0 then add("Duell " .. a:GetAttribute("HP") .. "+" .. a:GetAttribute("SH") .. " gegen " .. b:GetAttribute("HP") .. "+" .. b:GetAttribute("SH") .. " tot von " .. tostring(a:GetAttribute("KilledBy")) .. "/" .. tostring(b:GetAttribute("KilledBy"))) end end
	for _, p in { a, b } do r:FireClient(p, "bot", false) end task.wait(0.5)
	a.Character:PivotTo(CFrame.new(-470, 14, -30)) b.Character:PivotTo(CFrame.new(-440, 14, -30)) task.wait(1) r:FireClient(a, "duell")
	for i = 1, 6 do task.wait(1) add("Schuss " .. a:GetAttribute("HP") .. " gegen " .. b:GetAttribute("HP") .. "+" .. b:GetAttribute("SH") .. " " .. tostring(b:GetAttribute("Where")) .. " von " .. tostring(b:GetAttribute("KilledBy"))) end
	add("schickt weg " .. b.Name) r:FireClient(b, "leave") task.wait(3) line() add("ENDE") fertig = true
end) if not ok then add("TEST " .. tostring(e)) fertig = true end end)
task.spawn(function() while true do task.wait(15) line() end end)
while not fertig and os.clock() - t0 < 100 do task.wait(0.5) end
line()
STS:EndTest(table.concat(out, "\n"))
]==] s.Parent=game.ServerScriptService local STS=game:GetService("StudioTestService") game.ServerStorage:SetAttribute("Test","laeuft") task.spawn(function() local ok,r=pcall(function() return STS:ExecuteMultiplayerTestAsync(2,"DF:72") end) game.ServerStorage:SetAttribute("Test",tostring(ok).."\n"..tostring(r)) end) return "ok"