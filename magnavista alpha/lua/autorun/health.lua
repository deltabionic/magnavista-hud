MV = MV or {}

if not ConVarExists("MV_Health") then
    CreateClientConVar("MV_Health", "1", true, false)
end

local function GetVitalsData(ply)
    local hp = math.max(ply:Health(), 0)
    local maxhp = ply:GetMaxHealth()
    local ar = math.max(ply:Armor(), 0)
    local maxar = math.max(ply:GetMaxArmor(), 100)

    local shieldhp, maxshield, ovs, numb, fract, invuln = 0, 0, 0, 0, 0, nil
    local hasShield = false
    local drccols = { ["Energy"] = Color(0, 175, 200, 255) } 

    return {
        hp = hp, maxhp = maxhp, hpPct = hp / maxhp,
        ar = ar, maxar = maxar, arPct = ar / maxar,
        shieldhp = shieldhp, maxshield = maxshield, 
        shieldPct = maxshield > 0 and (shieldhp / maxshield) or 0,
        overshieldFract = fract, overshieldNumb = numb,
        invuln = invuln, hasShield = hasShield,
        shieldColor = Color(drccols.Energy.r, drccols.Energy.g, drccols.Energy.b, 255)
    }
end

local function DrawVitals()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    
    if not GetConVar("MV_Enabled") or not GetConVar("MV_Enabled"):GetBool() then return end
    if not GetConVar("MV_Health") or not GetConVar("MV_Health"):GetBool() then return end
    if not GetConVar("cl_drawhud") or not GetConVar("cl_drawhud"):GetBool() then return end

    local data = GetVitalsData(ply)

    local x = 50
    local y = ScrH() - 120
    
    draw.SimpleText(data.hp .. "+", "MV_Default", x + 2, y + 2, color_black)
    draw.SimpleText(data.hp .. "+", "MV_Default", x, y, color_white)
    
    if data.ar > 1 then
        draw.SimpleText(data.ar .. "◆", "MV_Default", x + 2, y - 58, color_black)
        draw.SimpleText(data.ar .. "◆", "MV_Default", x, y - 60, color_white)
    end
end

local function RenderVitals(isVHSCall)
    if GetConVar("vhs_filter") and GetConVar("vhs_filter"):GetBool() == isVHSCall then
        DrawVitals()
    end
end

hook.Add("HUDPaint", "MV_DrawVitals", function()
    RenderVitals(false)
end)

hook.Add("HUDPaint_VHS", "MV_DrawVitals", function()
    RenderVitals(true)
end)

hook.Add("HUDShouldDraw", "MV_HideDefaultVitals", function(name)
    if name == "CHudHealth" or name == "CHudBattery" then
        if GetConVar("MV_Enabled") and GetConVar("MV_Enabled"):GetBool() and GetConVar("MV_Health") and GetConVar("MV_Health"):GetBool() then
            return false
        end
    end
end)