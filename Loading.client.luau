-- Startbild: ruhig, kurz, verschwindet erst, wenn wirklich alles da ist.
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")
local player = game:GetService("Players").LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name, gui.DisplayOrder, gui.ScreenInsets, gui.ResetOnSpawn = "Loading", 100, Enum.ScreenInsets.None, false
local bg = Instance.new("Frame")
bg.Size, bg.BackgroundColor3, bg.BorderSizePixel = UDim2.fromScale(1, 1), Color3.fromRGB(11, 16, 26), 0
bg.Parent = gui
local g = Instance.new("UIGradient")
g.Rotation = 90
g.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(120, 170, 210))
g.Parent = bg
local font = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
local function label(t, y, s, c)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency, l.AnchorPoint, l.Position, l.Size = 1, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, y), UDim2.fromScale(0.9, s)
	l.FontFace, l.Text, l.TextColor3, l.TextScaled = font, t, c, true
	l.Parent = bg
	return l
end
label("DROPFALL", 0.44, 0.19, Color3.fromRGB(236, 243, 250))
local tip = label("Boarding the transport", 0.6, 0.045, Color3.fromRGB(150, 166, 186))
local bar = Instance.new("Frame")
bar.AnchorPoint, bar.Position, bar.Size, bar.BackgroundColor3, bar.BorderSizePixel = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.67), UDim2.new(0.3, 0, 0, 6), Color3.fromRGB(34, 44, 62), 0
bar.Parent = bg
local fill = Instance.new("Frame")
fill.Size, fill.BackgroundColor3, fill.BorderSizePixel = UDim2.fromScale(0.05, 1), Color3.fromRGB(255, 196, 70), 0
fill.Parent = bar
gui.Parent = player:WaitForChild("PlayerGui")
ReplicatedFirst:RemoveDefaultLoadingScreen()
local function to(k)
	TweenService:Create(fill, TweenInfo.new(0.4), { Size = UDim2.fromScale(k, 1) }):Play()
end
local t0 = os.clock()
if not game:IsLoaded() then
	game.Loaded:Wait()
end
to(0.35)
local models = ReplicatedStorage:WaitForChild("Models")
local list = models:GetChildren()
-- höchstens 10 Sekunden auf Bilder warten, dann trotzdem los
local ready = false
task.spawn(function()
	for i, m in list do
		pcall(ContentProvider.PreloadAsync, ContentProvider, { m })
		to(0.35 + 0.5 * i / #list)
	end
	ready = true
end)
while not ready and os.clock() - t0 < 10 do
	task.wait(0.1)
end
tip.Text = "Checking your gear"
while not (player:GetAttribute("Loaded") and player:GetAttribute("ClientReady")) and os.clock() - t0 < 40 do
	task.wait(0.1)
end
to(1)
player:SetAttribute("Booted", true)
task.wait(0.7)
for _, d in gui:GetDescendants() do
	if d:IsA("TextLabel") then
		TweenService:Create(d, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
	elseif d:IsA("Frame") then
		TweenService:Create(d, TweenInfo.new(0.7), { BackgroundTransparency = 1 }):Play()
	end
end
task.wait(0.8)
gui:Destroy()
