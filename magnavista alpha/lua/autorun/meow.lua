if SERVER then return end

CreateClientConVar("vhs_filter", "0", true, false, nil, 0, 1)

local mat_vhs1 = Material( "bitchhud/testvhs" )
local mat_pixel_lense = Material( "bitchhud/pixelation_shader" )

local scrw, scrh = ScrW(), ScrH()

function render.DrawVHSMeow(time, intensity)
    render.UpdateScreenEffectTexture()
    mat_vhs1:SetFloat("$c0_x", time or CurTime())
    mat_vhs1:SetFloat("$c0_y", intensity or 0.5)
    render.SetMaterial(mat_vhs1)
    render.DrawScreenQuad()
end

function render.DrawPixeling(gridSize, gridAlpha)
    render.UpdateScreenEffectTexture()
    mat_pixel_lense:SetFloat("$c0_x", gridSize or 240)
    mat_pixel_lense:SetFloat("$c0_y", gridAlpha or 1)
    mat_pixel_lense:SetFloat("$c0_z", scrw/scrh)
    render.SetMaterial(mat_pixel_lense)
    render.DrawScreenQuad()
end


local rt_vhs = GetRenderTargetEx("vhs_rt",  scrw, scrh, 
    RT_SIZE_FULL_FRAME_BUFFER, 
    MATERIAL_RT_DEPTH_NONE, 
    bit.bor(4,8,256,512), 
    0, 
    IMAGE_FORMAT_RGBA8888
)

local mat_rt_vhs = CreateMaterial( "vhs_mat", "UnlitGeneric", {
    ["$basetexture"] = rt_vhs:GetName(),
    ["$translucent"] = 1,
    ["$vertexcolor"] = 1,
    ["$vertexalpha"] = 1
} )


local speed, intensity, pixelsize, pixelalpha = 1, 0.5, 500, 0.65

hook.Add("PostDrawHUD", "vhsthingmeow", function()
    if not GetConVar("MV_Enabled") or not GetConVar("MV_Enabled"):GetBool() then return end
	if not GetConVar("vhs_filter") or not GetConVar("vhs_filter"):GetBool() then return end
	render.PushRenderTarget( rt_vhs )
	cam.Start2D()
		render.Clear( 0, 0, 0, 0 )
        hook.Run("HUDPaint_VHS")
        
        render.DrawVHSMeow(CurTime() * speed, intensity)
        render.DrawPixeling(pixelsize, pixelalpha)

	cam.End2D()
	render.PopRenderTarget()

    surface.SetDrawColor( color_white )
    surface.SetMaterial( mat_rt_vhs )
    surface.DrawTexturedRect( 0, 0, scrw, scrh )
end)

hook.Add("HUDPaint_VHS", "example", function()
    if not GetConVar("MV_Enabled") or not GetConVar("MV_Enabled"):GetBool() then return end
	if not GetConVar("vhs_filter") or not GetConVar("vhs_filter"):GetBool() then return end
    surface.SetDrawColor(255,255,255, 50)
    surface.DrawRect( 0, 0, ScrW(), ScrH())
end)

local mat_vhslines = Material( "bitchhud/alexfack" )

function render.DrawVHSLines(time, size)
    render.UpdateScreenEffectTexture()
    mat_vhslines:SetFloat("$c0_x", 1 - (time or CurTime()))
    mat_vhslines:SetFloat("$c0_y", size)
    mat_vhslines:SetFloat("$c1_x", 1/scrw)
    mat_vhslines:SetFloat("$c1_y", 1/scrh)
    render.SetMaterial(mat_vhslines)
    render.DrawScreenQuad()
end


hook.Add("HUDPaint", "example", function()
    if not GetConVar("MV_Enabled") or not GetConVar("MV_Enabled"):GetBool() then return end
	if not GetConVar("vhs_filter") or not GetConVar("vhs_filter"):GetBool() then return end
	DrawSharpen(1, 2)
    render.DrawVHSLines(CurTime() * 2, scrh/3)
end)

CreateClientConVar("vhs_audio_filter", "0", true, false, nil, 0, 1)

hook.Add("RenderScreenspaceEffects", "VHSFilter", function()
    local player = LocalPlayer()
	
	if not GetConVar("MV_Enabled") or not GetConVar("MV_Enabled"):GetBool() then return end

    if GetConVar("vhs_audio_filter"):GetBool() then
        player:SetDSP(55, true)
	else
		player:SetDSP(1, true)
	end
end)