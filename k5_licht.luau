-- Licht einer Karte im Bauansicht-Fenster, gleiche Werte wie im Spiel
local t = Maps.use(KARTE).theme
local L = game.Lighting
L.ClockTime, L.Brightness, L.ExposureCompensation, L.Ambient, L.OutdoorAmbient, L.ColorShift_Top = t.time, t.bright, t.expo, t.amb, t.out, t.shift
L.GlobalShadows, L.EnvironmentDiffuseScale, L.EnvironmentSpecularScale, L.ShadowSoftness = true, t.diff, 1, 0.15
L.GeographicLatitude = 38
local function get(c, p) local x = p:FindFirstChildOfClass(c) or Instance.new(c, p) return x end
local a = get("Atmosphere", L) a.Density, a.Haze, a.Glare, a.Color, a.Decay, a.Offset = t.dens, t.haze, t.glare, t.air, t.decay, 0.1
local c = get("ColorCorrectionEffect", L) c.Saturation, c.Contrast, c.TintColor, c.Brightness = t.sat, t.contrast, t.tint, 0
local b = get("BloomEffect", L) b.Intensity, b.Size, b.Threshold = 0.35, 24, 1.6
local s = get("SunRaysEffect", L) s.Intensity, s.Spread = 0.06, 0.7
local T = workspace.Terrain
local cl = get("Clouds", T) cl.Cover, cl.Density, cl.Color = t.cover, 0.6, t.cloud
for n, v in t.col do T:SetMaterialColor(Enum.Material[n], v) end
T.WaterColor, T.WaterTransparency, T.WaterWaveSize, T.WaterWaveSpeed, T.WaterReflectance = t.wcol, t.wtr, 0.22, 9, 0.7
return "Licht " .. t.time
