CreateClientConVar("vhs_filter", "0", true, false, nil, 0, 1)

hook.Add("RenderScreenspaceEffects", "VHSFilter", function()
    local player = LocalPlayer()

    if GetConVar("vhs_filter"):GetBool() then
        player:SetDSP(55, true)
	else
		player:SetDSP(1, true)
	end
end)

hook.Add( "PopulateToolMenu", "CustomMenuSettings", function()
	spawnmenu.AddToolMenuOption( "Options", "Sounds", "Custom_Menu", "#VHSFilter", "", "", function( panel )
		panel:ClearControls()
		panel:CheckBox("Enabled", "vhs_filter")
	end)
end)