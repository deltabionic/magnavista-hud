MV = MV or {}

if not ConVarExists("MV_Ammo") then
    CreateClientConVar("MV_Ammo", "1", true, false)
end

local RESERVE_ONLY_CLASSES = {
    ["weapon_frag"] = true,
    ["weapon_slam"] = true,
    ["weapon_rpg"] = true 
}

local function GetAmmoDisplayData(ply)
    local data = {
        hasAmmo = false,
        clip = 0,
        reserve = 0,
        special = 0,
        timeString = os.date("%H:%M:%S")
    }

    if not IsValid(ply) or not ply:Alive() then 
        return data 
    end

    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) then 
        return data 
    end

    if wep:GetPrimaryAmmoType() == -1 and wep:GetSecondaryAmmoType() == -1 then
        return data
    end

    local clip = wep:Clip1()
    local reserve = (wep:GetPrimaryAmmoType() != -1) and ply:GetAmmoCount(wep:GetPrimaryAmmoType()) or 0
    local special = (wep:GetSecondaryAmmoType() != -1) and ply:GetAmmoCount(wep:GetSecondaryAmmoType()) or 0

    if clip <= 0 and reserve <= 0 and special <= 0 and wep:GetClass() == "weapon_physcannon" then
        return data
    end

    data.hasAmmo = true
    data.clip = math.max(clip, 0)
    data.reserve = math.max(reserve, 0)
    data.special = math.max(special, 0)

    return data
end

local function DrawAmmo()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if not GetConVar("MV_Enabled") or not GetConVar("MV_Enabled"):GetBool() then return end
    if not GetConVar("MV_Ammo") or not GetConVar("MV_Ammo"):GetBool() then return end
    if not GetConVar("cl_drawhud") or not GetConVar("cl_drawhud"):GetBool() then return end

    local data = GetAmmoDisplayData(ply)

    local x = ScrW() - 50
    local y = ScrH() - 60

    if data.hasAmmo then
        local ammoMainStr = string.format("%d‧%d⏽", data.clip, data.reserve)
		
		local wep = ply:GetActiveWeapon()
		local class = string.lower(wep:GetClass())
		
		-- if RESERVE_ONLY_CLASSES[class] then
		if wep:GetMaxClip1() <= 0 then
		-- if data.clip == 0 then
            ammoMainStr = string.format("%d⏽", data.reserve)
        end
        
        draw.SimpleText(ammoMainStr, "MV_Default", x + 2, y + 2, color_black, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(ammoMainStr, "MV_Default", x, y, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)

        if data.special > 0 then
            local specialStr = string.format("SP:%d•", data.special)
            local specialY = y - 60
            
            draw.SimpleText(specialStr, "MV_Default", x + 2, specialY + 2, color_black, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
            draw.SimpleText(specialStr, "MV_Default", x, specialY, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        end
    else
        draw.SimpleText(data.timeString, "MV_Default", x + 2, y + 2, color_black, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(data.timeString, "MV_Default", x, y, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    end
end

local function RenderAmmo(isVHSCall)
    if GetConVar("vhs_filter") and GetConVar("vhs_filter"):GetBool() == isVHSCall then
        DrawAmmo()
    end
end

hook.Add("HUDPaint", "MV_Ammo", function()
    RenderAmmo(false)
end)

hook.Add("HUDPaint_VHS", "MV_Ammo", function()
    RenderAmmo(true)
end)

hook.Add("HUDShouldDraw", "MV_HideDefaultAmmo", function(name)
    if name == "CHudAmmo" or name == "CHudSecondaryAmmo" or name == "CHudCrosshair" then
        if (GetConVar("MV_Enabled") and GetConVar("MV_Enabled"):GetBool()) and (GetConVar("MV_Ammo") and GetConVar("MV_Ammo"):GetBool()) then
            return false
        end
    end
end)