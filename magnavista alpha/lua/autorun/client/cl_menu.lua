local categories = {
    {
        name = "GEN",
        desc = "GENERAL SETTINGS",
        options = {
            { label = "Enable HUD", cvar = "MV_Enabled" },
            { label = "Enable Boot Screen", cvar = "MV_ShowBoot" },
			{ label = "Enable Death Screen", cvar = "MV_ShowDeath" },
        }
    },
    {
        name = "SHD",
        desc = "AUDIO & VIDEO EFFECTS",
        options = {
            { label = "Enable Shaders", cvar = "vhs_filter" },
            { label = "Enable Sound Filter", cvar = "vhs_audio_filter" },
        }
    },
    {
        name = "VIT",
        desc = "VITALS",
        options = {
            { label = "Enable Vitals", cvar = "MV_Health" },
        }
    },
    {
        name = "WEP",
        desc = "WEAPON DISPLAY",
        options = {
			{ label = "Enable Weapon Menu", cvar = "MV_Weapon" },
            { label = "Enable Ammo", cvar = "MV_Ammo" },
        }
    },
	{
        name = "EXT",
        desc = "EXTRAS",
        options = {
            { label = "Enable VCR Text", cvar = "MV_DrawMicro" },
			{ label = "Enable Zoom", cvar = "MV_Zoom" },
        }
    },
    {
        name = "CRD",
        desc = "CREDITS",
        isCredits = true,
        credits = {
            "MagnaVista Video Cassette Recorder",
            "Created by delta_bionic and shortnamesalex",
            "Copyright ® MagnaVista Corporation MMXXVI"
        }
    }
}

local function OpenVCRMenu()

    local frame = vgui.Create("DFrame")
    frame:SetSize(ScrW(), ScrH())
    frame:SetPos(0, 0)
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()

    local activeCategory = nil
    local hoveredDesc = "SELECT A CATEGORY"

    frame.Paint = function(s, w, h)
        surface.SetDrawColor(50, 0, 229, 150)
        surface.DrawRect(0, 0, w, h)

        draw.SimpleText("--MAGNAVISTA MENU--", "MV_Large", ScrW()/2, 50, Color(255, 255, 255), TEXT_ALIGN_CENTER)

        local descText = activeCategory and activeCategory.desc or hoveredDesc
        draw.SimpleText(descText, "MV_Large", w / 2, h - 180, Color(255, 255, 255), TEXT_ALIGN_CENTER)

        surface.SetDrawColor(255, 255, 255, 180)
        surface.DrawRect(60, h - 110, w - 120, 4)

        draw.SimpleText("▲▼ ◀▶ OK", "MV_Large", 80, h - 85, Color(255, 255, 255), TEXT_ALIGN_LEFT)
    end

    local gridPanel = vgui.Create("DPanel", frame)
    gridPanel:SetSize(ScrW()/2, ScrH()/2)
    gridPanel:SetPos((ScrW() - 700) / 2, (ScrH() - 470) / 2)
    gridPanel.Paint = function() end

    local subMenuPanel = vgui.Create("DPanel", frame)
    subMenuPanel:SetSize(800, 600)
    subMenuPanel:SetPos((ScrW() - 800) / 2, (ScrH() - 600) / 2 - 40)
    subMenuPanel:SetVisible(false)
    subMenuPanel.Paint = function() end

    local function ShowSubMenu(cat)
        activeCategory = cat
        gridPanel:SetVisible(false)
        subMenuPanel:Clear()
        subMenuPanel:SetVisible(true)
		
		if cat.isCredits then
            for _, textLine in ipairs(cat.credits) do
                local label = subMenuPanel:Add("DLabel")
                label:SetFont("MV_Large")
                label:SetText(textLine)
                label:SetTextColor(color_white)
                label:SetContentAlignment(5) 
				label:SetWrap(true)
				label:SetAutoStretchVertical(true)
                label:Dock(TOP)
                label:DockMargin(0, 10, 0, 10)
                label:SetHeight(40)
            end
        else

			for _, opt in ipairs(cat.options) do
				local btn = subMenuPanel:Add("DButton")
				btn:SetText("")
				btn:Dock(TOP)
				btn:DockMargin(0, 0, 0, 12)
				btn:SetHeight(48)

				btn.Paint = function(s, w, h)
					local val = GetConVar(opt.cvar) and GetConVar(opt.cvar):GetBool() or false
					local hover = s:IsHovered()

					local statusText = val and "[ON]" or "[OFF]"
					if hover then
						surface.SetDrawColor(Color(255, 0, 0))
						surface.DrawRect(0, h / 15, w, h)
						draw.SimpleText("■", "MV_Large", 0, h / 2, color_white , TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					end
					
					draw.SimpleText(opt.label, "MV_Large", 30, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					
					draw.SimpleText(statusText, "MV_Large", w, h / 2, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				end

				btn.DoClick = function()
					local cv = GetConVar(opt.cvar)
					if cv then
						local nextState = cv:GetBool() and "0" or "1"
						RunConsoleCommand(opt.cvar, nextState)
						-- surface.PlaySound("")
					end
				end
			end
		end

        local backBtn = subMenuPanel:Add("DButton")
        backBtn:SetText("")
        backBtn:Dock(BOTTOM)
        backBtn:SetHeight(40)

        backBtn.Paint = function(s, w, h)
            local hover = s:IsHovered()
			local textColor = color_white
            if s:IsHovered() then textColor = color_black end
            
			if s:IsHovered() then 
				local twidth, theight = surface.GetTextSize("BACK TO MAIN MENU")
				surface.SetDrawColor(Color(255, 0, 0))
				surface.DrawRect(w / 5.5, h / 14, twidth, theight)
			end
			draw.SimpleText("BACK TO MAIN MENU", "MV_Large", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        backBtn.DoClick = function()
            -- surface.PlaySound("")
            subMenuPanel:SetVisible(false)
            gridPanel:SetVisible(true)
            activeCategory = nil
        end
    end

    for i, cat in ipairs(categories) do
        local col = (i - 1) % 3
        local row = math.floor((i - 1) / 3)

        local btn = vgui.Create("DButton", gridPanel)
        btn:SetSize(180, 180)
        btn:SetPos(col * 240 + 20, row * 240 + 20)
        btn:SetText("")

        btn.Paint = function(s, w, h)
            local hover = s:IsHovered()
            if hover then hoveredDesc = cat.desc end

            if hover then
				surface.SetDrawColor(color_black)
                surface.DrawRect(0, 0, w, h)
            end
            
            draw.SimpleText(cat.name, "MV_Large", w / 2, h / 2 - 25, color_white, TEXT_ALIGN_CENTER)
        end

        btn.DoClick = function()
            -- surface.PlaySound("")
            ShowSubMenu(cat)
        end
    end

    local closeBtn = vgui.Create("DButton", frame)
    closeBtn:SetSize(160, 40)
    closeBtn:SetPos(ScrW() - 240, ScrH() - 85)
    closeBtn:SetText("")

    closeBtn.Paint = function(s, w, h)
		if s:IsHovered() then 
			draw.SimpleText("EXIT", "MV_LargeBold", w / 2, h / 2, Color(255, 0, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
        draw.SimpleText("EXIT", "MV_Large", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    closeBtn.DoClick = function()
        -- surface.PlaySound("buttons/")
        frame:Close()
    end
end

concommand.Add("open_vcr_menu", OpenVCRMenu)

hook.Add("PopulateToolMenu", "MV_CreateMenu", function()
    spawnmenu.AddToolMenuOption("Options", "MagnaVista", "MV_Config", "MagnaVista Config", nil, nil, function(panel)
        panel:ClearControls()
        
        -- panel:CheckBox("Enable HUD", "MV_Enabled")
        -- panel:CheckBox("Enable Vitals", "MV_Health")
        -- panel:CheckBox("Enable Ammo", "MV_Ammo")
        -- panel:CheckBox("Enable Boot Screen", "MV_ShowBoot")
        -- panel:CheckBox("Enable Weapon Menu", "MV_Weapon")
        -- panel:CheckBox("Enable VCR Text", "MV_DrawMicro")
		-- panel:CheckBox("Enable Zoom", "MV_Zoom")
        -- panel:CheckBox("Enable Shaders", "vhs_filter")
        -- panel:CheckBox("Enable Sound Filter", "vhs_audio_filter")

        -- panel:Help("MagnaVista Video Cassette Recorder")
        -- panel:Help("Created by delta_bionic and shortnamesalex")
        -- panel:Help("Copyright ® MagnaVista Corporation MMXXVI")
        
        local Button = panel:Button("Open MagnaVista Config Menu")
		Button:SetSize( 200, 80 )
        Button.DoClick = function()
            RunConsoleCommand("open_vcr_menu")
        end
    end)
end)