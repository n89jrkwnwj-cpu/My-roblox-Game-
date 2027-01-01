-- Bausteine für alle Anzeigen. Einheitliche Schrift, Farben und Größen.
local TweenService = game:GetService("TweenService")
local Ctx = require(script.Parent.Ctx)
local Sound = require(script.Parent.Sound)
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local C = Config.Colors
local UI = { scales = {}, C = C, k = 1 }
local OSW = "rbxasset://fonts/families/Oswald.json"
local BS = "rbxasset://fonts/families/BuilderSans.json"
UI.Head = Font.new(OSW, Enum.FontWeight.Bold)
UI.Body = Font.new(BS, Enum.FontWeight.Medium)
UI.Bold = Font.new(BS, Enum.FontWeight.Bold)

function UI.new(class, props, kids)
	local o = Instance.new(class)
	if o:IsA("GuiObject") then
		o.BorderSizePixel = 0
		if class == "Frame" or class == "CanvasGroup" then
			o.BackgroundColor3 = C.dark
		end
	end
	local parent
	for k, v in props or {} do
		if k == "Parent" then
			parent = v
		else
			o[k] = v
		end
	end
	for _, k in kids or {} do
		k.Parent = o
	end
	o.Parent = parent
	return o
end
local new = UI.new
function UI.corner(r)
	return new("UICorner", { CornerRadius = type(r) == "number" and UDim.new(0, r) or r or UDim.new(0, 8) })
end
function UI.stroke(col, t, tr)
	return new("UIStroke", { Color = col, Thickness = t or 1.5, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
function UI.text(props)
	local head = props.Head
	props.Head = nil
	local p = { BackgroundTransparency = 1, FontFace = head and UI.Head or UI.Body, TextColor3 = C.text, TextSize = 18, Text = "", TextXAlignment = Enum.TextXAlignment.Left }
	for k, v in props do
		p[k] = v
	end
	return new("TextLabel", p)
end
function UI.shadow(l, t)
	-- folgt der Durchsichtigkeit der Schrift, sonst bleibt der Rand stehen
	local s = new("UIStroke", { Color = Color3.fromRGB(6, 9, 15), Thickness = t or 1.6, Transparency = 0.35 + 0.65 * l.TextTransparency, Parent = l })
	l:GetPropertyChangedSignal("TextTransparency"):Connect(function()
		s.Transparency = 0.35 + 0.65 * l.TextTransparency
	end)
	return l
end
function UI.tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
function UI.gui(name, order, insets)
	return new("ScreenGui", { Name = name, ResetOnSpawn = false, DisplayOrder = order, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ScreenInsets = insets or Enum.ScreenInsets.DeviceSafeInsets, Parent = Ctx.player:WaitForChild("PlayerGui") })
end
-- Gruppe, die mit der Bildschirmgröße wächst
function UI.group(props)
	props.BackgroundTransparency = props.BackgroundTransparency or 1
	local f = new("Frame", props)
	local s = new("UIScale", { Parent = f })
	table.insert(UI.scales, s)
	return f
end
function UI.rescale()
	local v = Ctx.cam.ViewportSize
	local k
	if Ctx.device() == "touch" then
		k = math.clamp(math.min(v.Y / 400, v.X / 800), 0.72, 1.7)
	else
		k = math.clamp(math.min(v.Y / 900, v.X / 1500), 0.62, 1.8)
	end
	UI.k = k
	for _, s in UI.scales do
		s.Scale = k * (Ctx.device() == "touch" and s.Parent and s.Parent:GetAttribute("TouchK") or 1)
	end
end
function UI.button(props, click)
	local col = props.Color or C.panel
	props.Color = nil
	local p = { AutoButtonColor = false, BackgroundColor3 = col, FontFace = UI.Head, TextSize = 24, TextColor3 = C.text, Text = "" }
	for k, v in props do
		p[k] = v
	end
	local b = new("TextButton", p, { UI.corner(8) })
	b:SetAttribute("Col", col)
	b.MouseEnter:Connect(function()
		UI.tween(b, 0.15, { BackgroundColor3 = b:GetAttribute("Col"):Lerp(Color3.new(1, 1, 1), 0.12) })
	end)
	b.MouseLeave:Connect(function()
		UI.tween(b, 0.2, { BackgroundColor3 = b:GetAttribute("Col") })
	end)
	b.Activated:Connect(function()
		Sound.play("click")
		click(b)
	end)
	return b
end
function UI.paint(b, col)
	b:SetAttribute("Col", col)
	b.BackgroundColor3 = col
end
return UI
