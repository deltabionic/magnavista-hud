MV = MV or {}

hook.Add("HUDPaint_VHS", "MV_DrawMicro", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
	
    if not GetConVar("MV_Enabled") or not GetConVar("MV_Enabled"):GetBool() then return end
    if not GetConVar("cl_drawhud") or not GetConVar("cl_drawhud"):GetBool() then return end

    local x = 50
    local y = 40
	
	if not ply:Alive() or deathdebug then 
		draw.SimpleText("STOP■", "MV_Default", x+2, y+2, color_black)
		draw.SimpleText("STOP■", "MV_Default", x, y, color_white)
	else 
		draw.SimpleText("PLAY▶", "MV_Default", x+2, y+2, color_black)
		draw.SimpleText("PLAY▶", "MV_Default", x, y, color_white)
	end
	
	local width = surface.GetTextSize("PR 1")
	draw.SimpleText("PR 1", "MV_Default", ScrW() - x+2 - width, y+2, color_black, TEXT_ALLIGN_RIGHT, TEXT_ALLIGN_TOP)
	draw.SimpleText("PR 1", "MV_Default", ScrW() - x - width, y, color_white, TEXT_ALLIGN_RIGHT, TEXT_ALLIGN_TOP)
	
	local height = surface.GetTextSize("PAL")
	draw.SimpleText("PAL", "MV_Default", ScrW()/2 + 2, y+2, color_black, TEXT_ALLIGN_RIGHT, TEXT_ALLIGN_TOP)
	draw.SimpleText("PAL", "MV_Default", ScrW()/2, y, color_white, TEXT_ALLIGN_RIGHT, TEXT_ALLIGN_TOP)
	
	draw.SimpleText("AUTO", "MV_Default", ScrW()/2 + 2, y+2 + height/2, color_black, TEXT_ALLIGN_RIGHT, TEXT_ALLIGN_TOP)
	draw.SimpleText("AUTO", "MV_Default", ScrW()/2, y + height/2, color_white, TEXT_ALLIGN_RIGHT, TEXT_ALLIGN_TOP)
end)