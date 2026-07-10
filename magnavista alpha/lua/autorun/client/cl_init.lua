resource.AddFile("resource/fonts/HomeVideo-Regular.ttf")
resource.AddFile("resource/fonts/HomeVideo-Bold.ttf")

-- function MV:UpdateFonts()
    -- local scale = self.Scale or 1.0
	
local hiddenHUD = {
    ["CHudHealth"] = true,
    ["CHudBattery"] = true,
    ["CHudAmmo"] = true,
    ["CHudSecondaryAmmo"] = true
}

if not ConVarExists("MV_Enabled") then
    CreateClientConVar("MV_Enabled", "1", true, false)
end

hook.Add("HUDShouldDraw", "MV_HideDefaultHUD", function(name)
    if GetConVar("MV_Enabled") and GetConVar("MV_Enabled"):GetBool() then
        if hiddenHUD[name] then
            return false
        end
    end
end)

surface.CreateFont("MV_Large", {
    font = "Home Video",
	extended = true,
    -- size = math.Round(35 * scale),
	size = 45,
    weight = 400,
    antialias = true,
    additive = false,
})

surface.CreateFont("MV_LargeBold", {
    font = "Home Video Bold",
	extended = true,
    -- size = math.Round(35 * scale),
	size = 45,
    weight = 400,
    antialias = true,
    additive = false,
})

surface.CreateFont("MV_Medium", {
    font = "Home Video",
	extended = true,
	size = 20,
    weight = 400,
    additive = false,
})

surface.CreateFont("MV_MediumBold", {
    font = "Home Video Bold",
	extended = true,
	size = 20,
    weight = 400,
    additive = false,
})

surface.CreateFont("MV_Default", {
    font = "Home Video",
	extended = true,
	size = 60,
    weight = 400,
    additive = false,
})

surface.CreateFont("MV_DefaultBold", {
    font = "Home Video Bold",
	extended = true,
	size = 60,
    weight = 400,
    additive = false,
})

