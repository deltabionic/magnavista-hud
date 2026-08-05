MV = MV or {}

if not ConVarExists("MV_Weapon") then CreateClientConVar("MV_Weapon", "1", true, false) end

local MAX_SLOTS = 6 
local OPEN_TIME = 3 
local FADE_SPEED = 10

local menuAlpha = 0   
local selectorOpenUntil = 0
local weaponFlatIndex = 1

local weaponList = {}
local slotTable = {}
local lastRefreshTime = 0
local refreshInterval = 0.2

local currentWeapon = nil
local lastWeapon = nil

local RESERVE_ONLY_CLASSES = {
    ["weapon_frag"] = true,
    ["weapon_slam"] = true,
    ["weapon_rpg"] = true 
}

hook.Add("Think", "MV_TrackLastWeapon", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local active = ply:GetActiveWeapon()
    if not IsValid(active) then return end

    if active ~= currentWeapon then
        lastWeapon = currentWeapon
        currentWeapon = active
    end
end)

local function PlayMenuSound(soundPath)
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
	if not GetConVar("MV_Enabled") or not GetConVar("MV_Enabled"):GetBool() then return end
    if not GetConVar("MV_Weapon") or not GetConVar("MV_Weapon"):GetBool() then return end
    if not GetConVar("cl_drawhud"):GetBool() then return end

    ply:EmitSound(soundPath, 75, 100, 0.9, CHAN_ITEM)
end


local function PlayMove()
	PlayMenuSound("buttons/lightswitch2.wav")
end

local function PlaySelect() 
	PlayMenuSound("buttons/blip1.wav")
end

local function PlayCancel() 
	PlayMenuSound("buttons/button24.wav")
end

local function RebuildSlotTable()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end

    slotTable = {}
    weaponList = {}

    for i = 1, MAX_SLOTS do
        slotTable[i] = {}
    end

    local weps = ply:GetWeapons()
    if not weps then return end

    for _, w in ipairs(weps) do
        if not IsValid(w) then continue end
        local slot = (w.GetSlot and w:GetSlot() or 0) + 1
        if slot >= 1 and slot <= MAX_SLOTS then
            table.insert(slotTable[slot], w)
        end
    end

    for s = 1, MAX_SLOTS do
        table.sort(slotTable[s], function(a,b)
            return (a.GetSlotPos and a:GetSlotPos() or 0) < (b.GetSlotPos and b:GetSlotPos() or 0)
        end)
    end

    for s = 1, MAX_SLOTS do
        for _, w in ipairs(slotTable[s]) do
            table.insert(weaponList, { slot = s, wep = w })
        end
    end

    if weaponFlatIndex < 1 then weaponFlatIndex = 1 end
    if weaponFlatIndex > #weaponList then weaponFlatIndex = #weaponList end
end

local function EnsureFreshList()
    if RealTime() - lastRefreshTime > refreshInterval then
        RebuildSlotTable()
        lastRefreshTime = RealTime()
    end
end

local function OpenSelector()
    selectorOpenUntil = RealTime() + OPEN_TIME
    EnsureFreshList()
end

local function CloseSelector()
    selectorOpenUntil = 0
end

local function MoveCursor(forward)
    EnsureFreshList()
    if #weaponList == 0 then return end
    if forward then
        weaponFlatIndex = weaponFlatIndex + 1
        if weaponFlatIndex > #weaponList then weaponFlatIndex = 1 end
    else
        weaponFlatIndex = weaponFlatIndex - 1
        if weaponFlatIndex < 1 then weaponFlatIndex = #weaponList end
    end
    selectorOpenUntil = RealTime() + OPEN_TIME
    PlayMove()
end

local function SelectSlotCycle(slot)
    EnsureFreshList()
    local slotWeapons = slotTable[slot] or {}
    if #slotWeapons == 0 then return end

    local currentIndex = 1
    for i, w in ipairs(slotWeapons) do
        local flatIdx
        for fi, entry in ipairs(weaponList) do
            if entry.slot == slot and entry.wep == w then
                flatIdx = fi
                break
            end
        end
        if flatIdx == weaponFlatIndex then
            currentIndex = i
            break
        end
    end

    local nextIndex = currentIndex + 1
    if nextIndex > #slotWeapons then nextIndex = 1 end
    local nextWeapon = slotWeapons[nextIndex]

    for fi, entry in ipairs(weaponList) do
        if entry.slot == slot and entry.wep == nextWeapon then
            weaponFlatIndex = fi
            break
        end
    end

    selectorOpenUntil = RealTime() + OPEN_TIME
end

local function EquipSelected()
    EnsureFreshList()
    if #weaponList == 0 then return end
    
    local entry = weaponList[weaponFlatIndex]
    if not entry or not IsValid(entry.wep) then return end
    
    input.SelectWeapon(entry.wep)
    PlaySelect() 
    CloseSelector()
end

hook.Add("PlayerBindPress", "MV_WeaponSelectorBind", function(ply, bind, pressed)
    if not pressed then return end
    if ply:InVehicle() then return end
    if GetConVar("MV_Enabled") and GetConVar("MV_Enabled"):GetBool() == false then return end
    
    local b = string.lower(bind)
    
    if b == "lastinv" then
        if IsValid(lastWeapon) and ply:HasWeapon(lastWeapon:GetClass()) then
            input.SelectWeapon(lastWeapon)
            return true
        end
    end
    
    local wep = ply:GetActiveWeapon()
    if IsValid(wep) then
        if ply:KeyDown(IN_ATTACK) or ply:KeyDown(IN_USE) or ply:KeyDown(IN_ATTACK2) then return end
        if ply:GetInternalVariable("m_bIsHoldingObject") then return end
    end
	
    if b == "invnext" or b == "invprev" then
        OpenSelector()
        MoveCursor(b == "invnext")
        return true
    end

    if string.sub(b, 1, 4) == "slot" then
        local n = tonumber(string.sub(b, 5))
        if not n or n > MAX_SLOTS then return end

        EnsureFreshList()
        local firstIdx = nil
        for i, entry in ipairs(weaponList) do
            if entry.slot == n then firstIdx = i; break end
        end
        if not firstIdx then return true end 

        local isClosed = selectorOpenUntil < RealTime()
        local currentEntry = weaponList[weaponFlatIndex]
        
        if isClosed or (currentEntry and currentEntry.slot ~= n) then
            weaponFlatIndex = firstIdx
        else
            SelectSlotCycle(n) 
        end

        OpenSelector()
        PlayMove() 
        return true
    end

    if selectorOpenUntil > RealTime() then
        if b == "+attack" then
            EquipSelected()
            return true
        elseif b == "+attack2" then
            CloseSelector()
            PlayCancel()
            return true
        end
    end
end)

local function DrawMVWeaponMenu()
    if gui.IsGameUIVisible() or vgui.CursorVisible() then return end
    if not GetConVar("MV_Enabled") or not GetConVar("MV_Enabled"):GetBool() then return end
    if not GetConVar("MV_Weapon") or not GetConVar("MV_Weapon"):GetBool() then return end
    if not GetConVar("cl_drawhud"):GetBool() then return end
	
    local open = (selectorOpenUntil > RealTime())
    local targetAlpha = open and 1 or 0
    menuAlpha = Lerp(FrameTime() * FADE_SPEED, menuAlpha, targetAlpha)

    if not open and menuAlpha < 0.05 then menuAlpha = 0 end
    if menuAlpha <= 0 then return end

    EnsureFreshList()
    if #weaponList == 0 then return end

    local lineSpacing = 47 

    local leftColX = ScrW() * 0.25  
    local rightColX = ScrW() * 0.45 
    local startY = ScrH() * 0.2     

    local currentSelectedEntry = weaponList[weaponFlatIndex]
    local activeSlotIndex = currentSelectedEntry and currentSelectedEntry.slot or 1

    for channelNum = 1, MAX_SLOTS do
        local channelY = startY + ((channelNum - 1) * lineSpacing)
        local isChannelSelected = (channelNum == activeSlotIndex)

        local channelText = string.format("CHANNEL‧%d", channelNum)
        local textColor = isChannelSelected and Color(255, 255, 255, 255 * menuAlpha) or Color(50, 0, 229, 255 * menuAlpha)

        draw.SimpleText(channelText, "MV_LargeBold", leftColX + 2, channelY + 2, Color(0, 0, 0, 255 * menuAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(channelText, "MV_LargeBold", leftColX, channelY, textColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		if isChannelSelected then
			draw.SimpleText(channelText, "MV_Large", leftColX, channelY, Color(0, 0, 0, 255 * menuAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
    end

    local weaponsInActiveChannel = slotTable[activeSlotIndex] or {}

    for i, wep in ipairs(weaponsInActiveChannel) do
        if not IsValid(wep) then continue end
        local weaponY = startY + ((i - 1) * lineSpacing)

        local isWeaponSelected = (currentSelectedEntry and currentSelectedEntry.wep == wep)
        local textColor = isWeaponSelected and Color(255, 255, 255, 255 * menuAlpha) or Color(50, 0, 229, 255 * menuAlpha)

        local rawName = wep:GetPrintName() or wep:GetClass() or "UNKNOWN"
        
        local localizedName = language.GetPhrase(rawName)
        
        local name = string.upper(localizedName)
        if #name > 26 then name = string.sub(name, 1, 23) .. "..." end

        local ammoString = ""
        local class = string.lower(wep:GetClass())

        if RESERVE_ONLY_CLASSES[class] then
            local spare = LocalPlayer():GetAmmoCount(wep:GetPrimaryAmmoType())
            ammoString = string.format("[%d]", spare)
        elseif wep:Clip1() != -1 and wep:GetPrimaryAmmoType() != -1 then
            local clip = wep:Clip1()
            local spare = LocalPlayer():GetAmmoCount(wep:GetPrimaryAmmoType())
            ammoString = string.format("[%d/%d]", clip, spare)
        end

        local totalDisplayString = name .. ammoString
        totalDisplayString = string.gsub(totalDisplayString, " ", "‧")

        draw.SimpleText(totalDisplayString, "MV_LargeBold", rightColX + 2, weaponY + 2, Color(0, 0, 0, 255 * menuAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(totalDisplayString, "MV_LargeBold", rightColX, weaponY, textColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		if isWeaponSelected then
		draw.SimpleText(totalDisplayString, "MV_Large", rightColX, weaponY, Color(0, 0, 0, 255 * menuAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
    end
end

local function RenderWep(isVHSCall)
    if GetConVar("vhs_filter") and GetConVar("vhs_filter"):GetBool() == isVHSCall then
        DrawMVWeaponMenu()
    end
end

hook.Add("HUDPaint", "MV_Weapon", function()
    RenderWep(false)
end)

hook.Add("HUDPaint_VHS", "MV_Weapon", function()
    RenderWep(true)
end)

hook.Add("HUDShouldDraw", "MV_HideDefaultWeaponMenuOverride", function(name)
    if name == "CHudWeaponSelection" then
        if (GetConVar("MV_Enabled") and GetConVar("MV_Enabled"):GetBool()) and (GetConVar("MV_Weapon") and GetConVar("MV_Weapon"):GetBool()) then
            return false 
        end
    end
end)

-- hook.Add("DrawOverlay", "MV_Weapon", DrawMVWeaponMenu)
