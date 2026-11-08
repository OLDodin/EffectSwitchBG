local g_flagEnabled = nil
local m_tickCnt = 0
local m_mainForm = nil

local IsAOPanelEnabled = true

function onAOPanelStart( params )
	if IsAOPanelEnabled then
	
		local SetVal = { val = userMods.ToWString( "Eo") }
		local params = { header = SetVal, ptype = "button", size = 30 }
		common.SendEvent( "AOPANEL_SEND_ADDON",
			{ name = common.GetAddonName(), sysName = common.GetAddonName(), param = params } )

		DnD.HideWdg(getChild(mainForm, "EFButton"))
	end
end

function onAOPanelLeftClick( params )
	if params.sender == common.GetAddonName() then
		SwapMainSettingsForm()
	end
end

function onAOPanelChange( params )
	if params.state == ADDON_STATE_NOT_LOADED and string.find(params.name, "AOPanel") then
		DnD.ShowWdg(getChild(mainForm, "EFButton"))
	end
end

function SwapMainSettingsForm()
	if not m_mainForm then
		m_mainForm = CreateMainSettingsForm()
		LoadMainFormSettings(m_mainForm)
	end
	DnD.SwapWdg(m_mainForm)
end

function OnBattleChanged(anEnabled)
	if anEnabled == g_flagEnabled then
		g_flagEnabled = anEnabled
		return
	end
	local settings = GetCurrentSettings()
	local normalTransparency = math.ceil(tonumber(settings.groupNormal.effectTransTxt)/10)-1
	local bgTransparency = math.ceil(tonumber(settings.groupBG.effectTransTxt)/10)-1

	options.Update()

	for pageIndex, pageId in ipairs(options.GetPageIds()) do
		if pageIndex == 2 or pageIndex == 4 then
			for _, groupId in ipairs(options.GetGroupIds(pageId)) do
				for _, blockId in ipairs(options.GetBlockIds(groupId)) do
					for _, optionId in ipairs(options.GetOptionIds(blockId)) do
						local optionInfo = options.GetOptionInfo(optionId)
						
						--LogTable(optionInfo)
						--LogInfo("================")
						
						if pageIndex == 2 then
							if optionInfo.sysCustomType == "adv_video_option_procedural" then
								if anEnabled then
									options.SetOptionEnabled(optionId, settings.groupBG.useProcTextures, true)
								else
									options.SetOptionEnabled(optionId, settings.groupNormal.useProcTextures, true)
								end
							elseif optionInfo.sysCustomType == "adv_video_option_shadow_quality" then
								if anEnabled then
									options.SetOptionIndex(optionId, settings.groupBG.shadowQuality, true)
								else
									options.SetOptionIndex(optionId, settings.groupNormal.shadowQuality, true)
								end
							elseif optionInfo.sysCustomType == "adv_video_option_area" then
								if anEnabled then
									options.SetOptionEnabled(optionId, settings.groupBG.useAtmoEffects, true)
								else
									options.SetOptionEnabled(optionId, settings.groupNormal.useAtmoEffects, true)
								end
							elseif optionInfo.sysCustomType == "adv_video_option_post" then
								if anEnabled then
									options.SetOptionEnabled(optionId, settings.groupBG.usePostEffects, true)
								else
									options.SetOptionEnabled(optionId, settings.groupNormal.usePostEffects, true)
								end
							elseif optionInfo.sysCustomType == "draw_glow" then
								if anEnabled then
									options.SetOptionEnabled(optionId, settings.groupBG.useLightEffects, true)
								else
									options.SetOptionEnabled(optionId, settings.groupNormal.useLightEffects, true)
								end
							elseif optionInfo.sysCustomType == "adv_video_option_grass" then
								if anEnabled then
									options.SetOptionEnabled(optionId, settings.groupBG.useGrass, true)
								else
									options.SetOptionEnabled(optionId, settings.groupNormal.useGrass, true)
								end
							end
						elseif pageIndex == 4 then
							if optionInfo.sysCustomType == "hide_mage_entropy_effect" then
								if anEnabled then
									options.SetOptionEnabled(optionId, not settings.groupBG.useMageEffects, true)
								else
									options.SetOptionEnabled(optionId, not settings.groupNormal.useMageEffects, true)
								end
							elseif optionInfo.sysCustomType == "enemy_fx_transparency" then
								if anEnabled then
									options.SetOptionIndex(optionId, bgTransparency, true)
								else
									options.SetOptionIndex(optionId, normalTransparency, true)
								end
							end
						end
					end
				end
			end		
		end
	end
	g_flagEnabled = anEnabled
end

local function OnEventSecondTimer()
	m_tickCnt = m_tickCnt + 1
	if m_tickCnt < 5 then 
		return
	else
		m_tickCnt = 0
	end
	local switchActive = false
	if matchMaking.CanUseMatchMaking() and matchMaking.IsEventProgressExist() then
		local battleInfo = matchMaking.GetCurrentBattleInfo()
		if battleInfo and not battleInfo.isPvE then
			local settings = GetCurrentSettings()
			--LogInfo("battleInfo.mechanicsType = ", battleInfo.mechanicsType)
			if (settings.useInRatingPVP or settings.useInAnyBG) and battleInfo.mechanicsType == "ENUM_RATING_ARENA" then
				OnBattleChanged(true)
				switchActive = true
			elseif settings.useInAnyBG then
				OnBattleChanged(true)
				switchActive = true
			end
		end
	end
	if not switchActive then
		OnBattleChanged(false)
	end
end

function Init()
	setTemplateWidget("common")
		
	local button=createWidget(mainForm, "EFButton", "Button", WIDGET_ALIGN_LOW, WIDGET_ALIGN_LOW, 32, 32, 300, 120)
	setText(button, "Eo")
	DnD.Init(button, button, true)
	
	InitSettings()
	
	common.RegisterReactionHandler(ButtonPressed, "execute")
	common.RegisterReactionHandler(DropDownBtnPressed, "DropDownBtnPressed")
	common.RegisterReactionHandler(DropDownBtnRightClick, "DropDownBtnRightClick")
	common.RegisterReactionHandler(SelectDropDownBtnPressed, "SelectDropDownBtnPressed")
	common.RegisterReactionHandler(CheckBoxChangedOn, "CheckBoxChangedOn")
	common.RegisterReactionHandler(CheckBoxChangedOff, "CheckBoxChangedOff")

	common.RegisterEventHandler(OnEventSecondTimer, "EVENT_SECOND_TIMER")
	
	
	AddReaction("EFButton", SwapMainSettingsForm)
	AddReaction("closeButton", SwapMainSettingsForm)
	AddReaction("okButton", function (aWdg) SaveMainFormSettings(m_mainForm) g_flagEnabled=nil SwapMainSettingsForm() end)
	
	
	common.RegisterEventHandler( onAOPanelStart, "AOPANEL_START" )
	common.RegisterEventHandler( onAOPanelLeftClick, "AOPANEL_BUTTON_LEFT_CLICK" )
	common.RegisterEventHandler( onAOPanelChange, "EVENT_ADDON_LOAD_STATE_CHANGED" )
end

if avatar.IsExist() then
	Init()
else
	common.RegisterEventHandler(Init, "EVENT_AVATAR_CREATED")
end