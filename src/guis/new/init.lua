addMaid(larp)
gui = Instance.new('ScreenGui')
gui.Name = randomString()
gui.DisplayOrder = 9999999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.IgnoreGuiInset = true

if larp.ThreadFix then
	local holder = Instance.new('Folder')
	holder.Parent = cloneref(game:GetService('CoreGui'))
	gui.OnTopOfCoreBlur = true
	gui.Parent = (gethui and gethui()) or cloneref(game:GetService('CoreGui'))
	larp.holder = holder
else
	gui.Parent = cloneref(game:GetService('Players')).LocalPlayer.PlayerGui
	gui.ResetOnSpawn = false
	larp.holder = gui
end
larp.gui = gui

scaledgui = Instance.new('Frame')
scaledgui.BackgroundTransparency = 1
scaledgui.Name = 'ScaledGui'
scaledgui.Size = UDim2.fromScale(1, 1)
scaledgui.Parent = gui
clickgui = Instance.new('Frame')
clickgui.BackgroundTransparency = 1
clickgui.Name = 'ClickGui'
clickgui.Size = UDim2.fromScale(1, 1)
clickgui.Visible = false
clickgui.Parent = scaledgui
local scarcitybanner = Instance.new('TextLabel')
scarcitybanner.BackgroundTransparency = 1
scarcitybanner.FontFace = uipallet.Font
scarcitybanner.Position = UDim2.fromScale(0, 0.97)
scarcitybanner.Size = UDim2.fromScale(1, 0.018)
scarcitybanner.Text = 'Join Larp V4 Discord server at https://discord.gg/MwEu9HNK84'
scarcitybanner.TextColor3 = Color3.new(1, 1, 1)
scarcitybanner.TextScaled = true
scarcitybanner.TextStrokeTransparency = 0.5
scarcitybanner.Parent = clickgui
local modal = Instance.new('TextButton')
modal.BackgroundTransparency = 1
modal.Modal = true
modal.Text = ''
modal.Parent = clickgui
local cursor = Instance.new('ImageLabel')
cursor.BackgroundTransparency = 1
cursor.Image = 'rbxasset://textures/Cursors/KeyboardMouse/ArrowFarCursor.png'
cursor.Size = UDim2.fromOffset(64, 64)
cursor.Visible = false
cursor.Parent = gui
notifications = Instance.new('Folder')
notifications.Name = 'Notifications'
notifications.Parent = scaledgui
tooltip = Instance.new('TextLabel')
tooltip.BackgroundColor3 = color.Dark(uipallet.Main, 0.02)
tooltip.FontFace = uipallet.Font
tooltip.Position = UDim2.fromScale(-1, -1)
tooltip.RichText = true
tooltip.Text = ''
tooltip.TextColor3 = color.Dark(uipallet.Text, 0.16)
tooltip.TextSize = 12
tooltip.Visible = false
tooltip.ZIndex = 5
tooltip.Parent = scaledgui
toolblur = addBlur(tooltip)
addCorner(tooltip)
scale = Instance.new('UIScale')
scale.Scale = math.max(gui.AbsoluteSize.X / 1920, 0.6)
scale.Parent = scaledgui
scaledgui.Size = UDim2.fromScale(1 / scale.Scale, 1 / scale.Scale)
components.GUI({})

larp:CreateCategory({
	Name = 'Combat',
	Icon = getlarpasset('LarpV4/assets/new/combat.png'),
	Size = UDim2.fromOffset(13, 14)
})
larp:CreateCategory({
	Name = 'Blatant',
	Icon = getlarpasset('LarpV4/assets/new/blatant.png'),
	Size = UDim2.fromOffset(14, 14)
})
larp:CreateCategory({
	Name = 'Render',
	Icon = getlarpasset('LarpV4/assets/new/render.png'),
	Size = UDim2.fromOffset(15, 14)
})
larp:CreateCategory({
	Name = 'Utility',
	Icon = getlarpasset('LarpV4/assets/new/utility.png'),
	Size = UDim2.fromOffset(15, 14)
})
larp:CreateCategory({
	Name = 'World',
	Icon = getlarpasset('LarpV4/assets/new/world.png'),
	Size = UDim2.fromOffset(14, 14)
})
larp:CreateCategory({
	Name = 'Inventory',
	Icon = getlarpasset('LarpV4/assets/new/inventory.png'),
	Size = UDim2.fromOffset(15, 14)
})
larp.Categories.Main:CreateDivider({
	Text = 'misc'
})

--[[
	Friends
]]
do
	local friends
	local friendscolor = {
		Hue = 1,
		Sat = 1,
		Value = 1
	}

	friends = larp:CreateCategoryList({
		Name = 'Friends',
		Icon = getlarpasset('LarpV4/assets/new/friends.png'),
		Size = UDim2.fromOffset(17, 16),
		Placeholder = 'Roblox username',
		Color = Color3.fromRGB(5, 134, 105),
		Player = true,
		Function = function()
			friends.Update:Fire()
			friends.ColorUpdate:Fire(friendscolor.Hue, friendscolor.Sat, friendscolor.Value)
		end
	})
	friends.Update = Instance.new('BindableEvent')
	friends.ColorUpdate = Instance.new('BindableEvent')
	friends:CreateToggle({
		Name = 'Recolor visuals',
		Darker = true,
		Default = true,
		Function = function()
			friends.Update:Fire()
			friends.ColorUpdate:Fire(friendscolor.Hue, friendscolor.Sat, friendscolor.Value)
		end
	})
	friendscolor = friends:CreateColorSlider({
		Name = 'Friends color',
		Darker = true,
		Function = function(hue, sat, val)
			for _, v in friends.Object.Children:GetChildren() do
				local dot = v:FindFirstChild('Dot')
				if dot and dot.BackgroundColor3 ~= color.Light(uipallet.Main, 0.37) then
					dot.BackgroundColor3 = Color3.fromHSV(hue, sat, val)
					dot.Dot.BackgroundColor3 = dot.BackgroundColor3
				end
			end

			friends.ColorUpdate:Fire(hue, sat, val)
		end
	})
	friends:CreateToggle({
		Name = 'Use friends',
		Darker = true,
		Default = true,
		Function = function()
			friends.Update:Fire()
			friends.ColorUpdate:Fire(friendscolor.Hue, friendscolor.Sat, friendscolor.Value)
		end
	})
	larp:Clean(friends.Update)
	larp:Clean(friends.ColorUpdate)
end

--[[
	Profiles
]]
larp:CreateCategoryList({
	Name = 'Profiles',
	Icon = getlarpasset('LarpV4/assets/new/profiles.png'),
	Size = UDim2.fromOffset(17, 10),
	Position = UDim2.fromOffset(12, 16),
	Placeholder = 'Type name',
	Profiles = true
})

--[[
	Targets
]]
local targets
targets = larp:CreateCategoryList({
	Name = 'Targets',
	Icon = getlarpasset('LarpV4/assets/new/friends.png'),
	Size = UDim2.fromOffset(17, 16),
	Placeholder = 'Roblox username',
	Player = true,
	Function = function()
		targets.Update:Fire()
	end
})
targets.Update = Instance.new('BindableEvent')
larp:Clean(targets.Update)

components.LegitWindow()

--[[
	Combat
]]
larp.Categories.Combat:CreateModule({
	Name = 'Aim Assist'
})

larp.SearchBar = components.SearchBar()
larp.Categories.Main:CreateOverlayBar()

--[[
	General Settings
]]

local general = larp.Categories.Main.Settings:CreateSettingsPane({Name = 'General'})
local settingConnections = {}
larp.MultiKeybind = general:CreateToggle({
	Name = 'Enable Multi-Keybinding',
	Tooltip = 'Allows multiple keys to be bound to a module (eg. G + H)'
})
general:CreateToggle({
	Name = 'Allow setting keybinds',
	Function = function(callback)
		if callback then
			for _, container in {larp.Modules, larp.Legit.Modules} do
				for _, module in container do
					for _, component in module.Options do
						if component.Type == 'Toggle' then
							local bind = components.Bind({
								Module = true
							}, nil, component)
							bind.Object.Position = UDim2.new(1, -40, 0, 5)

							table.insert(settingConnections, bind.Triggered:Connect(function(isDown)
								if bind.Hold then
									if component.Enabled ~= isDown then
										if larp.SettingToggleNotifications.Enabled then
											larp:CreateNotification(module.Name, component.Name..' '..(not component.Enabled and "<font color='#00AA00'>ON</font>" or "<font color='#FF5A5A'>OFF</font>"), 1.5)
										end

										component:Toggle()
									end
								else
									if larp.SettingToggleNotifications.Enabled then
										larp:CreateNotification(module.Name, component.Name..' '..(not component.Enabled and "<font color='#00AA00'>ON</font>" or "<font color='#FF5A5A'>OFF</font>"), 1.5)
									end

									component:Toggle()
								end
							end))

							table.insert(settingConnections, component.Object.MouseEnter:Connect(function()
								bind:SetVisible(true)
							end))

							table.insert(settingConnections, component.Object.MouseLeave:Connect(function()
								bind:SetVisible(false)
							end))
						end
					end
				end
			end
		else
			for _, container in {larp.Modules, larp.Legit.Modules} do
				for _, module in container do
					for _, component in module.Options do
						if component.Bind then
							component.Bind:Destroy()
						end
					end
				end
			end

			for _, connection in settingConnections do
				connection:Disconnect()
			end
			table.clear(settingConnections)
		end
	end,
	Tooltip = 'Hover a toggle setting to bind it to a key'
})

general:CreateButton({
	Name = 'Reset current profile',
	Function = function()
	larp.Save = function() end
		if isfile('LarpV4/profiles/'..larp.Profile..larp.Place..'.txt') and delfile then
			delfile('LarpV4/profiles/'..larp.Profile..larp.Place..'.txt')
		end

		shared.larpreload = true
		if shared.LarpDeveloper then
			loadstring(readfile('LarpV4/init.lua'), 'init')()
		else
			loadstring(game:HttpGet((getgenv().LarpReadRoot or 'https://raw.githubusercontent.com/exuric/VPrivate/')..'main/init.lua?v='..tick(), true))()
		end
	end,
	Tooltip = 'This will set your profile to the default settings of Larp'
})

general:CreateButton({
	Name = 'Self destruct',
	Function = function()
		larp:Uninject()
	end,
	Tooltip = 'Removes larp from the current game'
})

general:CreateButton({
	Name = 'Reinject',
	Function = function()
		shared.larpreload = true
		if shared.LarpDeveloper then
			loadstring(readfile('LarpV4/init.lua'), 'init')()
		else
			loadstring(game:HttpGet((getgenv().LarpReadRoot or 'https://raw.githubusercontent.com/exuric/VPrivate/')..'main/init.lua?v='..tick(), true))()
		end
	end,
	Tooltip = 'Reloads larp for debugging purposes'
})

--[[
	Module Settings
]]

local modules = larp.Categories.Main.Settings:CreateSettingsPane({Name = 'Modules'})
modules:CreateToggle({
	Name = 'Teams by server',
	Tooltip = 'Ignore players on your team designated by the server',
	Default = true,
	Function = function()
		if larp.Libraries.entity and larp.Libraries.entity.Running then
			larp.Libraries.entity.refresh()
		end
	end
})

modules:CreateToggle({
	Name = 'Use team color',
	Tooltip = 'Uses the TeamColor property on players for render modules',
	Default = true,
	Function = function()
		if larp.Libraries.entity and larp.Libraries.entity.Running then
			larp.Libraries.entity.refresh()
		end
	end
})

--[[
	GUI Settings
]]

local guipane = larp.Categories.Main.Settings:CreateSettingsPane({Name = 'GUI'})
larp.Blur = guipane:CreateToggle({
	Name = 'Blur background',
	Function = function()
		larp:BlurCheck()
	end,
	Default = true,
	Tooltip = 'Blur the background of the GUI'
})

guipane:CreateToggle({
	Name = 'GUI bind indicator',
	Default = true,
	Tooltip = "Displays a message indicating your GUI upon injecting.\nI.E. 'Press RSHIFT to open GUI'"
})

guipane:CreateToggle({
	Name = 'Show tooltips',
	Function = function(enabled)
		tooltip.Visible = false
		toolblur.Enabled = enabled
	end,
	Default = true,
	Tooltip = 'Toggles visibility of these'
})

guipane:CreateToggle({
	Name = 'Show legit mode',
	Function = function(enabled)
		clickgui.Search.Legit.Visible = enabled
		clickgui.Search.LegitDivider.Visible = enabled
		clickgui.Search.TextBox.Size = UDim2.new(1, enabled and -50 or -10, 0, 37)
		clickgui.Search.TextBox.Position = UDim2.fromOffset(enabled and 50 or 10, 0)
	end,
	Default = true,
	Tooltip = 'Shows the button to switch to the legit mod menu'
})

local ScaleSlider = {Object = {}, Value = 1}
larp.Scale = guipane:CreateToggle({
	Name = 'Auto rescale',
	Default = true,
	Function = function(callback)
		ScaleSlider.Object.Visible = not callback
		if callback then
			--scale.Scale = math.max(gui.AbsoluteSize.X / 1920, 0.6)
		else
			scale.Scale = ScaleSlider.Value
		end
	end,
	Tooltip = 'Automatically rescales the gui using the screens resolution'
})

ScaleSlider = guipane:CreateSlider({
	Name = 'Scale',
	Min = 0.1,
	Max = 2,
	Decimal = 10,
	Function = function(val, final)
		if final and not larp.Scale.Enabled then
			scale.Scale = val
		end
	end,
	Default = 1,
	Darker = true,
	Visible = false
})

larp.RainbowSpeed = guipane:CreateSlider({
	Name = 'Rainbow speed',
	Min = 0.1,
	Max = 10,
	Decimal = 10,
	Default = 1,
	Tooltip = 'Adjusts the speed of rainbow values'
})

larp.RainbowUpdateSpeed = guipane:CreateSlider({
	Name = 'Rainbow update rate',
	Min = 1,
	Max = 144,
	Default = 60,
	Tooltip = 'Adjusts the update rate of rainbow values',
	Suffix = 'hz'
})

--[[guipane:CreateDropdown({
	Name = 'GUI Theme',
	List = inputService.TouchEnabled and {'new', 'old'} or {'new', 'old', 'rise'},
	Function = function(val, mouse)
		if mouse then
			writefile('LarpV4/profiles/gui.txt', val)
			shared.larpreload = true
			if shared.LarpDeveloper then
				loadstring(readfile('LarpV4/init.lua'), 'init')()
			else
				loadstring(game:HttpGet((getgenv().LarpReadRoot or 'https://raw.githubusercontent.com/exuric/VPrivate/')..'main/init.lua?v='..tick(), true))()
			end
		end
	end,
	Tooltip = 'new - The newest larp theme to since v4.05\nold - The larp theme pre v4.05\nrise - Rise 6.0'
})]]

guipane:CreateDropdown({
	Name = 'Search bar style',
	List = {'Floating', 'None'},
	Default = 'Floating',
	Function = function(value)
		larp.SearchBar.Object.Visible = value == 'Floating'
	end,
	Tooltip = 'Switch between search bar styles'
})

larp.RainbowMode = guipane:CreateDropdown({
	Name = 'Rainbow Mode',
	List = {'Normal', 'Gradient', 'Retro'},
	Tooltip = 'Normal - Smooth color fade\nGradient - Gradient color fade\nRetro - Static color'
})

guipane:CreateButton({
	Name = 'Reset GUI positions',
	Function = function()
		for _, category in larp.Categories do
			category.Object.Position = UDim2.fromOffset(6, 42)
		end
	end,
	Tooltip = 'This will reset your GUI back to the default'
})

guipane:CreateButton({
	Name = 'Sort GUI',
	Function = function()
		local priority = {
			GUICategory = 1,
			CombatCategory = 2,
			BlatantCategory = 3,
			RenderCategory = 4,
			UtilityCategory = 5,
			WorldCategory = 6,
			InventoryCategory = 7,
			FriendsCategory = 8,
			ProfilesCategory = 9
		}

		local categories = {}
		for _, category in larp.Categories do
			if category.Type ~= 'Overlay' then
				table.insert(categories, category)
			end
		end

		table.sort(categories, function(a, b)
			return (priority[a.Object.Name] or 99) < (priority[b.Object.Name] or 99)
		end)

		local index = 0
		for _, category in categories do
			if category.Object.Visible then
				category.Object.Position = UDim2.fromOffset(6 + (index % 8 * 230), 60 + (index > 7 and 360 or 0))
				index += 1
			end
		end
	end,
	Tooltip = 'Sorts GUI by category order'
})

--[[
	Notification Settings
]]

local notifpane = larp.Categories.Main.Settings:CreateSettingsPane({Name = 'Notifications'})
larp.Notifications = notifpane:CreateToggle({
	Name = 'Notifications',
	Function = function(enabled)
		if larp.ToggleNotifications.Object then
			larp.ToggleNotifications.Object.Visible = enabled
		end

		if larp.SettingToggleNotifications.Object then
			larp.SettingToggleNotifications.Object.Visible = enabled
		end
	end,
	Tooltip = 'Shows notifications',
	Default = true
})

larp.ToggleNotifications = notifpane:CreateToggle({
	Name = 'Toggle alert',
	Tooltip = 'Notifies you if a module is enabled/disabled.',
	Default = true,
	Darker = true
})
larp.SettingToggleNotifications = notifpane:CreateToggle({
	Name = 'Setting toggle alert',
	Tooltip = 'Notifies you when a bound setting is toggled.',
	Default = true,
	Darker = true
})

larp.GUIColor = larp.Categories.Main.Settings:CreateGUISlider({
	Name = 'GUI Theme',
	Function = function(h, s, v)
		larp:UpdateGUI()
	end
})

larp.GUIBind = larp.Categories.Main.Settings:CreateBind({
	Name = 'Rebind GUI',
	Default = {'RightShift'},
	NoRemove = true,
	Tooltip = 'Change the bind of the GUI'
})

--Overlays

larp:Clean(task.spawn(function()
	local hue = 0
	repeat
		for _, component in larp.RainbowSliders do
			if component.Type == 'GUISlider' then
				component:SetValue(larp:Color(hue))
			else
				component:SetValue(hue)
			end
		end

		local delta = task.wait(1 / larp.RainbowUpdateSpeed.Value)
		hue = (hue + (delta * (0.2 * larp.RainbowSpeed.Value))) % 1
	until false
end))

local cursorConnection
larp:Clean(clickgui:GetPropertyChangedSignal('Visible'):Connect(function()
	larp:UpdateGUI()

	if clickgui.Visible and inputService.MouseEnabled then
		if cursorConnection then
			cursorConnection:Disconnect()
		end

		cursorConnection = runService.RenderStepped:Connect(function()
			local isVisible = clickgui.Visible
			for _, window in larp.Windows do
				isVisible = isVisible or window.Visible
			end

			if not isVisible then
				cursor.Visible = false
				cursorConnection:Disconnect()
				cursorConnection = nil
				return
			end

			cursor.Visible = not inputService.MouseIconEnabled
			if cursor.Visible then
				local mouseLocation = inputService:GetMouseLocation()
				cursor.Position = UDim2.fromOffset(mouseLocation.X - 31, mouseLocation.Y - 32)
			end
		end)
	end
end))

larp:Clean(function()
	if cursorConnection then
		cursorConnection:Disconnect()
	end
end)

larp:Clean(gui:GetPropertyChangedSignal('AbsoluteSize'):Connect(function()
	if larp.Scale.Enabled then
		scale.Scale = math.max(gui.AbsoluteSize.X / 1920, 0.6)
	end
end))

larp:Clean(notifications.ChildRemoved:Connect(function()
	for index, notif in notifications:GetChildren() do
		if tween.Tween then
			tween:Tween(notif, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {
				Position = UDim2.new(1, 0, 1, -(29 + (78 * index)))
			})
		end
	end
end))

larp:Clean(scale:GetPropertyChangedSignal('Scale'):Connect(function()
	scaledgui.Size = UDim2.fromScale(1 / scale.Scale, 1 / scale.Scale)

	for _, obj in scaledgui:QueryDescendants('GuiObject >> [Visible = true]') do
		obj.Visible = false
		obj.Visible = true
	end
end))

larp:Clean(larp.GUIBind.Triggered:Connect(function()
	if larp.ThreadFix then
		setthreadidentity(8)
	end

	for _, window in self.Windows do
		window.Visible = false
	end

	for _, module in self.Modules do
		if module.Bind.Mobile then
			module.Bind.Mobile.Visible = clickgui.Visible
		end
	end

	clickgui.Visible = not clickgui.Visible
	larp:BlurCheck()
end))

larp:Clean(inputService.InputBegan:Connect(function(input)
	if larp.CurrentTooltip and input.KeyCode == Enum.KeyCode.LeftShift then
		larp.CurrentTooltip()
	end

	if larp.Autocomplete and input.KeyCode == Enum.KeyCode.Tab then
		larp.Autocomplete()
	end

	if not inputService:GetFocusedTextBox() and input.KeyCode ~= Enum.KeyCode.Unknown then
		table.insert(larp.HeldKeybinds, input.KeyCode.Name)
		if larp.Binding then return end

		for _, bind in larp.ActiveBinds do
			if checkKeybinds(larp.HeldKeybinds, bind.Keys, input.KeyCode.Name) then
				bind.Triggered:Fire(true)
			end
		end
	end
end))

larp:Clean(inputService.InputEnded:Connect(function(input)
	if larp.CurrentTooltip and input.KeyCode == Enum.KeyCode.LeftShift then
		larp.CurrentTooltip()
	end

	if not inputService:GetFocusedTextBox() and input.KeyCode ~= Enum.KeyCode.Unknown then
		if larp.Binding then
			if not larp.MultiKeybind.Enabled then
				larp.HeldKeybinds = {input.KeyCode.Name}
			end

			larp.Binding:SetBind(larp.HeldKeybinds, true)
			larp.Binding = nil
		else
			for _, bind in larp.ActiveBinds do
				if bind.Hold and checkKeybinds(larp.HeldKeybinds, bind.Keys, input.KeyCode.Name) then
					bind.Triggered:Fire(false)
				end
			end
		end
	end

	local index = table.find(larp.HeldKeybinds, input.KeyCode.Name)
	if index then
		table.remove(larp.HeldKeybinds, index)
	end
end))

if shared.LarpPresetInstall then
	local prompted = false
	larp:Clean(clickgui:GetPropertyChangedSignal('Visible'):Connect(function()
		if prompted or not clickgui.Visible then return end
		prompted = true
		local shadow = Instance.new('TextButton')
		shadow.Name = 'LarpPrompt'
		shadow.Size = UDim2.fromScale(1, 1)
		shadow.BackgroundColor3 = Color3.new()
		shadow.BackgroundTransparency = 0.4
		shadow.AutoButtonColor = false
		shadow.Modal = true
		shadow.Text = ''
		shadow.ZIndex = 20
		shadow.Parent = larp.gui
		local window = Instance.new('Frame')
		window.AnchorPoint = Vector2.new(0.5, 0.5)
		window.Position = UDim2.fromScale(0.5, 0.5)
		window.Size = UDim2.fromOffset(340, 148)
		window.BackgroundColor3 = uipallet.Main
		window.BorderSizePixel = 0
		window.ZIndex = 21
		window.Parent = shadow
		addCorner(window)
		addBlur(window)
		local title = Instance.new('TextLabel')
		title.BackgroundTransparency = 1
		title.FontFace = uipallet.FontSemiBold
		title.Position = UDim2.fromOffset(16, 12)
		title.Size = UDim2.new(1, -32, 0, 18)
		title.Text = 'Discord'
		title.TextColor3 = Color3.new(1, 1, 1)
		title.TextSize = 15
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.ZIndex = 22
		title.Parent = window
		local divider = Instance.new('Frame')
		divider.BackgroundColor3 = color.Light(uipallet.Main, 0.02)
		divider.BorderSizePixel = 0
		divider.Position = UDim2.fromOffset(16, 38)
		divider.Size = UDim2.new(1, -32, 0, 1)
		divider.ZIndex = 22
		divider.Parent = window
		local body = Instance.new('TextLabel')
		body.BackgroundTransparency = 1
		body.FontFace = uipallet.Font
		body.Position = UDim2.fromOffset(16, 50)
		body.Size = UDim2.new(1, -32, 0, 44)
		body.Text = 'It looks like this is your first time using Larp. Join our discord for updates.'
		body.TextColor3 = uipallet.Text
		body.TextSize = 13
		body.TextWrapped = true
		body.TextXAlignment = Enum.TextXAlignment.Left
		body.TextYAlignment = Enum.TextYAlignment.Top
		body.ZIndex = 22
		body.Parent = window
		local function closePrompt()
			shadow:ClearAllChildren()
			shadow:Destroy()
		end
		local function makeButton(text, x, accent)
			local button = Instance.new('TextButton')
			button.AutoButtonColor = false
			button.BackgroundColor3 = accent and Color3.fromHSV(larp.GUIColor.Hue, larp.GUIColor.Sat, larp.GUIColor.Value) or color.Light(uipallet.Main, 0.06)
			button.BorderSizePixel = 0
			button.FontFace = uipallet.Font
			button.AnchorPoint = Vector2.new(1, 0)
			button.Position = UDim2.new(1, x, 1, -40)
			button.Size = UDim2.fromOffset(88, 26)
			button.Text = text
			button.TextColor3 = accent and larp:TextColor(larp.GUIColor.Hue, larp.GUIColor.Sat, larp.GUIColor.Value) or Color3.new(1, 1, 1)
			button.TextSize = 13
			button.ZIndex = 22
			button.Parent = window
			addCorner(button)
			return button
		end
		local cancel = makeButton('No thanks', -112, false)
		cancel.MouseButton1Click:Connect(function()
			shared.LarpPresetInstall = nil
			closePrompt()
		end)
		local confirm = makeButton('Discord', -16, true)
		confirm.MouseButton1Click:Connect(function()
			local install = shared.LarpPresetInstall
			shared.LarpPresetInstall = nil
			closePrompt()
			task.spawn(function()
				pcall(setclipboard, 'https://discord.gg/MwEu9HNK84')
				larp:CreateNotification('Discord', 'Discord Link Copied', 2)
				if install then
					pcall(install)
				end
			end)
		end)
	end))
end