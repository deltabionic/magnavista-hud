MV = MV or {}

if not ConVarExists("MV_ShowBoot") then CreateClientConVar("MV_ShowBoot", "1", true, false) end
if not ConVarExists("MV_ShowDeath") then CreateClientConVar("MV_ShowDeath", "1", true, false) end

local debugDeathOverride = false
local debugDeathEndTime = 0

local duration = 7.0 
local bootEndTime = 0
local soundPlayed = false

local deathSoundPlayed = false

local function TriggerBootSequence()
    bootEndTime = RealTime() + duration
    soundPlayed = false
    
    -- RunConsoleCommand("stopsound")
end

hook.Add("InitPostEntity", "MV_StartBootSequence", function()
    TriggerBootSequence()
end)

hook.Add("PostPlayerSpawn", "MV_RespawnBootTrigger", function(ply)
    if ply == LocalPlayer() then
        deathSoundPlayed = false
        
        if GetConVar("MV_BootOnRespawn") and GetConVar("MV_BootOnRespawn"):GetBool() then
            TriggerBootSequence()
        end
    end
end)

hook.Add("HUDPaintBackground", "MV_BootScreenBackground", function()
    if GetConVar("MV_Enabled") and not GetConVar("MV_Enabled"):GetBool() then return end
    if not GetConVar("MV_ShowBoot") or not GetConVar("MV_ShowBoot"):GetBool() then return end

    if RealTime() < bootEndTime then
        surface.SetDrawColor(50, 0, 229, 255)
        surface.DrawRect(0, 0, ScrW(), ScrH())
		-- if GetConVar("vhs_filter") and GetConVar("vhs_filter"):GetBool() then
			-- surface.SetDrawColor(255, 255, 255, 50)
			-- surface.DrawRect(0, 0, ScrW(), ScrH())
		-- end
    end
end)

local function DrawBoot()
    if GetConVar("MV_Enabled") and not GetConVar("MV_Enabled"):GetBool() then return end
    if not GetConVar("MV_ShowBoot") or not GetConVar("MV_ShowBoot"):GetBool() then return end

    if RealTime() >= bootEndTime then return end

    if not soundPlayed then
        local playSoundCvar = GetConVar("MV_BootSound")
        if not playSoundCvar or playSoundCvar:GetBool() then
            timer.Simple(0.05, function()
                surface.PlaySound("magna/init.mp3")
            end)
        end
        soundPlayed = true
    end
    
    local remainingTime = bootEndTime - RealTime()
    local elapsedTime = duration - remainingTime 
    if elapsedTime < 2.0 then return end

    local currentMapName = string.upper(game.GetMap())

    local alphaFade = 255
    if remainingTime < 1.0 then
        alphaFade = math.Clamp(remainingTime * 255, 0, 255)
    end
	
	-- if GetConVar("vhs_filter") and GetConVar("vhs_filter"):GetBool() then
		-- surface.SetDrawColor(255, 255, 255, 50)
		-- surface.DrawRect(0, 0, ScrW(), ScrH())
	-- end

    draw.SimpleText(currentMapName, "MV_Default", (ScrW() / 2) + 2, (ScrH() / 2) + 2, Color(0, 0, 0, alphaFade * 0.75), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(currentMapName, "MV_Default", ScrW() / 2, ScrH() / 2, Color(255, 255, 255, alphaFade), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function RenderBoot(isVHSCall)
    if GetConVar("vhs_filter") and GetConVar("vhs_filter"):GetBool() == isVHSCall then
        DrawBoot()
    end
end

hook.Add("HUDPaint", "MV_BootScreenOverlay", function()
    RenderBoot(false)
end)

hook.Add("HUDPaint_VHS", "MV_BootScreenOverlay", function()
    RenderBoot(true)
end)

hook.Add("PlayerDeathSound", ".", function() return true end)

hook.Add("HUDPaintBackground", "MV_DeathScreenBackground", function()
    if GetConVar("MV_Enabled") and not GetConVar("MV_Enabled"):GetBool() then return end
    if not GetConVar("MV_ShowBoot") or not GetConVar("MV_ShowBoot"):GetBool() then return end

	local ply = LocalPlayer()
    if not IsValid(ply) then return end
	
    if not ply:Alive() then
        surface.SetDrawColor(50, 0, 229, 255)
        surface.DrawRect(0, 0, ScrW(), ScrH())
    end
end)

local function DrawDeath()
    if GetConVar("MV_Enabled") and not GetConVar("MV_Enabled"):GetBool() then return end
    if GetConVar("MV_ShowDeath") and not GetConVar("MV_ShowDeath"):GetBool() then return end
    if not GetConVar("cl_drawhud"):GetBool() then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local isDead = not ply:Alive()
    local deathdebug = debugDeathOverride and (RealTime() < debugDeathEndTime)

    if not isDead and not deathdebug then 
        deathSoundPlayed = false 
        debugDeathOverride = false
        return 
    end

    if not deathSoundPlayed then
        deathSoundPlayed = true
        
        -- RunConsoleCommand("stopsound")
        
        timer.Simple(0.05, function()
            surface.PlaySound("magna/eject.mp3")
        end)
    end

    -- surface.SetDrawColor(50, 0, 229, 255)
    -- surface.DrawRect(0, 0, ScrW(), ScrH())
	
	-- if GetConVar("vhs_filter") and GetConVar("vhs_filter"):GetBool() then
		-- surface.SetDrawColor(255, 255, 255, 50)
		-- surface.DrawRect(0, 0, ScrW(), ScrH())
	-- end

    draw.SimpleText("TAPE ERROR", "MV_Default", (ScrW() / 2) + 2, (ScrH() / 2) + 2, Color(0, 0, 0, 190), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("TAPE ERROR", "MV_Default", ScrW() / 2, ScrH() / 2, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function RenderDeath(isVHSCall)
    if GetConVar("vhs_filter") and GetConVar("vhs_filter"):GetBool() == isVHSCall then
        DrawDeath()
    end
end

hook.Add("HUDPaint", "MV_DeathScreen", function()
    RenderDeath(false)
end)

hook.Add("HUDPaint_VHS", "MV_DeathScreen", function()
    RenderDeath(true)
end)

concommand.Add("mv_test_boot", function()
    TriggerBootSequence()
end)

concommand.Add("mv_test_death", function()
    deathSoundPlayed = false
    debugDeathOverride = true
    debugDeathEndTime = RealTime() + 5.0
end)