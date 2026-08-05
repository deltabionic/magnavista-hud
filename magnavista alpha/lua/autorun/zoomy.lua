MV = MV or {}

if not ConVarExists("MV_Zoom") then
    CreateClientConVar("MV_Zoom", "1", true, false)
end

	hook.Add("HUDShouldDraw", "ILLUM_HideDefaultZoom", function(name)
	if not GetConVar("MV_Enabled") or not GetConVar("MV_Zoom"):GetBool() then return end
        if name == "CHudZoom" then
            return false
        end
    end)
	
MV.ZoomAlpha = 0
local wasZooming = false

local function DrawZoom()
	if not GetConVar("MV_Enabled") or not GetConVar("MV_Zoom"):GetBool() or not GetConVar("cl_drawhud"):GetBool() then return end
	local ply = LocalPlayer()
	local wep = ply:GetActiveWeapon()
	if wep.TacRP or wep.Base == "tacrp_base" then MV.ZoomAlpha = 0 return end
	if wep.IsTFAWeapon or wep.Base == "tfa_gun_base" then MV.ZoomAlpha = 0 return end
    if not IsValid(ply) then return end
		
	if IsValid(wep) and (wep.ARC9 or wep:GetClass():StartWith("arc9_")) then MV.ZoomAlpha = 0 return end
		
    local currentFOV = ply:GetFOV()
    local defaultFOV = GetConVar("fov_desired"):GetInt()
	local isZooming = ply:KeyDown( IN_ZOOM )
	
	if isZooming ~= wasZooming then
        if isZooming then
            -- surface.PlaySound("magna/zoomin.mp3") 
			ply:EmitSound("magna/zoomin.mp3", 75, 100, 0.9, CHAN_ITEM)
        else
            -- surface.PlaySound("magna/zoomout.mp3") 
			ply:EmitSound("magna/zoomout.mp3", 75, 100, 0.9, CHAN_ITEM)
        end
        wasZooming = isZooming
    end
	
    MV.ZoomAlpha = math.Approach(MV.ZoomAlpha, isZooming and 255 or 0, FrameTime() * 1000)
    if MV.ZoomAlpha > 0 then
	
    local zW, zH = 920, 690
	surface.SetMaterial(Material("materials/bitchhud/zoom.png", "mips smooth"))
	surface.SetDrawColor(255, 255, 255, MV.ZoomAlpha * 0.4) 
	surface.DrawTexturedRect(ScrW()/2 - zW/2, ScrH()/2 - zH/2, zW, zH)
	end
end

local function RenderZoom(isVHSCall)
	if not GetConVar("MV_Enabled") or not GetConVar("MV_Enabled"):GetBool() then return end
    if GetConVar("vhs_filter") and GetConVar("vhs_filter"):GetBool() == isVHSCall then
        DrawZoom()
    end
end

hook.Add("HUDPaint", "MV_Zoom", function()
    RenderZoom(false)
end)

hook.Add("HUDPaint_VHS", "MV_Zoom", function()
    RenderZoom(true)
end)
