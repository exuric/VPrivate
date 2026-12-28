--[[
	Target Info
]]

local targetinfo = {
	Targets = {},
	Health = 0,
	MaxHealth = 0,
	Percent = nil
}
local TargetInfoOverlay
local BackgroundTransparency = {
	Value = 0.5,
	Object = {Visible = {}}
}
local BorderColor
local BKGColor
local CustomColor
local DisplayName

TargetInfoOverlay = larp:CreateOverlay({
	Name = 'Target Info',
	Icon = getlarpasset('LarpV4/assets/new/targetinfo.png'),
	Size = UDim2.fromOffset(14, 14),
	Position = UDim2.fromOffset(12, 14),
	CategorySize = 240,
	Function = function(callback)
		if callback then
			TargetInfoOverlay:Clean(runService.RenderStepped:Connect(function()
				targetinfo:Update()
			end))
		end
	end
})

local Holder = Instance.new('Frame')
targetinfo.Object = Holder
Holder.Name = 'TargetInfo'
Holder.Size = UDim2.fromOffset(256, 72)
Holder.BackgroundColor3 = color.Dark(uipallet.Main, 0.1)
Holder.BackgroundTransparency = 0.5
Holder.Parent = TargetInfoOverlay.Children
local BlurHolder = addBlur(Holder, nil, true)
BlurHolder.Visible = false
addCorner(Holder, UDim.new(0, 12))

local Headshot = Instance.new('ImageLabel')
Headshot.Name = 'Headshot'
Headshot.Size = UDim2.fromOffset(48, 48)
Headshot.Position = UDim2.fromOffset(12, 12)
Headshot.BackgroundColor3 = uipallet.Main
Headshot.BackgroundTransparency = 0
Headshot.BorderSizePixel = 0
Headshot.Image = 'rbxthumb://type=AvatarHeadShot&id=1&w=420&h=420'
Headshot.ScaleType = Enum.ScaleType.Crop
Headshot.Parent = Holder
addCorner(Headshot, UDim.new(0, 12))

local AvatarStroke = Instance.new('UIStroke')
AvatarStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
AvatarStroke.Color = color.Light(uipallet.Main, 0.22)
AvatarStroke.Thickness = 1
AvatarStroke.Transparency = 0.25
AvatarStroke.Parent = Headshot

local HurtFlash = Instance.new('Frame')
HurtFlash.Size = UDim2.fromScale(1, 1)
HurtFlash.BackgroundTransparency = 1
HurtFlash.BackgroundColor3 = Color3.new(1, 0, 0)
HurtFlash.BorderSizePixel = 0
HurtFlash.Parent = Headshot
addCorner(HurtFlash, UDim.new(0, 12))

local HeadshotBlur = addBlur(Headshot)
HeadshotBlur.Enabled = false

local Name = Instance.new('TextLabel')
Name.Size = UDim2.fromOffset(114, 20)
Name.Position = UDim2.fromOffset(72, 12)
Name.BackgroundTransparency = 1
Name.Text = 'Target name'
Name.TextXAlignment = Enum.TextXAlignment.Left
Name.TextYAlignment = Enum.TextYAlignment.Center
Name.TextSize = 15
Name.TextTruncate = Enum.TextTruncate.AtEnd
Name.TextColor3 = Color3.fromRGB(242, 242, 245)
Name.TextStrokeTransparency = 1
Name.FontFace = uipallet.Font

local NameShadow = Name:Clone()
NameShadow.Position = UDim2.fromOffset(73, 13)
NameShadow.TextColor3 = Color3.new()
NameShadow.TextTransparency = 0.65
NameShadow.Visible = false
NameShadow.Parent = Holder
for _, prop in {'Size', 'Text', 'FontFace'} do
	Name:GetPropertyChangedSignal(prop):Connect(function()
		NameShadow[prop] = Name[prop]
	end)
end
Name.Parent = Holder

local HealthValue = Instance.new('TextLabel')
HealthValue.Name = 'HealthValue'
HealthValue.AnchorPoint = Vector2.new(1, 0)
HealthValue.Position = UDim2.new(1, -12, 0, 13)
HealthValue.Size = UDim2.fromOffset(50, 18)
HealthValue.BackgroundTransparency = 1
HealthValue.Text = '100%'
HealthValue.TextXAlignment = Enum.TextXAlignment.Right
HealthValue.TextYAlignment = Enum.TextYAlignment.Center
HealthValue.TextSize = 13
HealthValue.TextColor3 = Color3.fromRGB(170, 170, 176)
HealthValue.FontFace = uipallet.Font
HealthValue.Parent = Holder

local HealthBKG = Instance.new('Frame')
HealthBKG.Name = 'HealthBKG'
HealthBKG.Size = UDim2.fromOffset(172, 9)
HealthBKG.Position = UDim2.fromOffset(72, 42)
HealthBKG.BackgroundColor3 = uipallet.Main
HealthBKG.BorderSizePixel = 0
HealthBKG.ClipsDescendants = true
HealthBKG.Parent = Holder
addCorner(HealthBKG, UDim.new(1, 0))

local HealthTrackStroke = Instance.new('UIStroke')
HealthTrackStroke.Color = Color3.new(1, 1, 1)
HealthTrackStroke.Thickness = 1
HealthTrackStroke.Transparency = 0.92
HealthTrackStroke.Parent = HealthBKG

local HealthLag = Instance.new('Frame')
HealthLag.Name = 'HealthLag'
HealthLag.Size = UDim2.fromScale(1, 1)
HealthLag.BackgroundColor3 = Color3.fromRGB(255, 82, 82)
HealthLag.BackgroundTransparency = 0.35
HealthLag.BorderSizePixel = 0
HealthLag.Parent = HealthBKG
addCorner(HealthLag, UDim.new(1, 0))

local Health = Instance.new('Frame')
Health.Name = 'Health'
Health.Size = UDim2.fromScale(1, 1)
Health.Position = UDim2.fromOffset(0, 0)
Health.BackgroundColor3 = Color3.fromHSV(1 / 3, 0.72, 0.92)
Health.BorderSizePixel = 0
Health.Parent = HealthBKG
addCorner(Health, UDim.new(1, 0))

local HealthGradient = Instance.new('UIGradient')
HealthGradient.Rotation = 90
HealthGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHSV(1 / 3, 0.55, 1)),
	ColorSequenceKeypoint.new(1, Color3.fromHSV(1 / 3, 0.8, 0.78))
})
HealthGradient.Parent = Health

Health:GetPropertyChangedSignal('Size'):Connect(function()
	Health.Visible = Health.Size.X.Scale > 0.01
end)

local Armor = Instance.new('Frame')
Armor.Name = 'Armor'
Armor.Size = UDim2.fromScale(0, 1)
Armor.AnchorPoint = Vector2.new(1, 0)
Armor.Position = UDim2.fromScale(1, 0)
Armor.BackgroundColor3 = Color3.fromRGB(255, 196, 70)
Armor.BorderSizePixel = 0
Armor.Visible = false
Armor.Parent = HealthBKG
addCorner(Armor, UDim.new(1, 0))

Armor:GetPropertyChangedSignal('Size'):Connect(function()
	Armor.Visible = Armor.Size.X.Scale > 0.01
end)

local HealthBlur = addBlur(HealthBKG)
HealthBlur.Enabled = false

local Stroke = Instance.new('UIStroke')
Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
Stroke.Enabled = false
Stroke.Thickness = 1
Stroke.Color = Color3.fromHSV(0.44, 1, 1)
Stroke.Parent = Holder

local function UpdateCustomColors(hue, sat, val)
	Holder.BackgroundColor3 = Color3.fromHSV(hue, sat, val)
	local darkVal = math.max(val - 0.1, 0.075)
	Headshot.BackgroundColor3 = Color3.fromHSV(hue, sat, darkVal)
	HealthBKG.BackgroundColor3 = Headshot.BackgroundColor3
	AvatarStroke.Color = Color3.fromHSV(hue, sat * 0.65, math.min(val + 0.22, 1))
end

local function ResetColors()
	Holder.BackgroundColor3 = color.Dark(uipallet.Main, 0.1)
	Headshot.BackgroundColor3 = uipallet.Main
	HealthBKG.BackgroundColor3 = uipallet.Main
	AvatarStroke.Color = color.Light(uipallet.Main, 0.22)
end

TargetInfoOverlay:CreateFont({
	Name = 'Font',
	Default = 'Arimo',
	Function = function(val)
		Name.FontFace = val
		HealthValue.FontFace = val
	end
})
DisplayName = TargetInfoOverlay:CreateToggle({
	Name = 'Use Displayname',
	Default = true
})
TargetInfoOverlay:CreateToggle({
	Name = 'Render Background',
	Function = function(callback)
		Holder.BackgroundTransparency = callback and BackgroundTransparency.Value or 1
		NameShadow.Visible = not callback
		BlurHolder.Visible = callback
		HealthBlur.Enabled = not callback
		HeadshotBlur.Enabled = not callback
		BackgroundTransparency.Object.Visible = callback
	end,
	Default = true
})
BackgroundTransparency = TargetInfoOverlay:CreateSlider({
	Name = 'Transparency',
	Min = 0,
	Max = 1,
	Default = 0.5,
	Decimal = 10,
	Function = function(val)
		Holder.BackgroundTransparency = val
	end,
	Darker = true
})
CustomColor = TargetInfoOverlay:CreateToggle({
	Name = 'Custom Color',
	Function = function(callback)
		BKGColor.Object.Visible = callback
		if callback then
			UpdateCustomColors(BKGColor.Hue, BKGColor.Sat, BKGColor.Value)
		else
			ResetColors()
		end
	end
})
BKGColor = TargetInfoOverlay:CreateColorSlider({
	Name = 'Color',
	Function = function(hue, sat, val)
		if CustomColor.Enabled then
			UpdateCustomColors(hue, sat, val)
		end
	end,
	Darker = true,
	Visible = false
})
TargetInfoOverlay:CreateToggle({
	Name = 'Border',
	Function = function(callback)
		Stroke.Enabled = callback
		BorderColor.Object.Visible = callback
	end
})
BorderColor = TargetInfoOverlay:CreateColorSlider({
	Name = 'Border Color',
	Function = function(hue, sat, val, opacity)
		Stroke.Color = Color3.fromHSV(hue, sat, val)
		Stroke.Transparency = 1 - opacity
	end,
	Darker = true,
	Visible = false
})

function targetinfo:Update()
	local entitylib = larp.Libraries
	if not entitylib then return end

	local cloned = table.clone(self.Targets)
	for index, expire in cloned do
		if expire < os.clock() then
			self.Targets[index] = nil
		end
	end
	table.clear(cloned)

	local entity, highest = nil, os.clock()
	for index, level in self.Targets do
		if level > highest then
			entity = index
			highest = level
		end
	end

	Holder.Visible = entity ~= nil or clickgui.Visible
	if entity then
		Name.Text = entity.Player and (DisplayName.Enabled and entity.Player.DisplayName or entity.Player.Name) or entity.Character and entity.Character.Name or Name.Text
		Headshot.Image = 'rbxthumb://type=AvatarHeadShot&id='..(entity.Player and entity.Player.UserId or 1)..'&w=420&h=420'

		if not entity.Character then
			entity.Health = entity.Health or 0
			entity.MaxHealth = entity.MaxHealth or 100
		end

		if entity.Health ~= self.Health or entity.MaxHealth ~= self.MaxHealth then
			local percent = math.max(entity.Health / entity.MaxHealth, 0)
			local clamped = math.min(percent, 1)
			local hue = math.clamp(clamped * 0.33, 0, 0.33)
			local fillColor = Color3.fromHSV(hue, 0.74, 0.92)
			local previous = self.Percent or clamped

			if percent < previous then
				tween:Tween(HealthLag, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Size = UDim2.fromScale(clamped, 1)
				}, 'targetlag')
			else
				tween:Cancel(HealthLag, 'targetlag')
				HealthLag.Size = UDim2.fromScale(clamped, 1)
			end

			HealthGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHSV(hue, 0.55, 1)),
				ColorSequenceKeypoint.new(1, Color3.fromHSV(hue, 0.8, 0.78))
			})

			tween:Tween(Health, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = UDim2.fromScale(clamped, 1),
				BackgroundColor3 = fillColor
			})

			tween:Tween(Armor, TweenInfo.new(0.3), {
				Size = UDim2.fromScale(math.clamp(percent - 1, 0, 0.8), 1)
			})

			HealthValue.Text = tostring(math.floor(clamped * 100 + 0.5))..'%'
			HealthValue.TextColor3 = Color3.fromHSV(hue, 0.35, 1)

			if self.Health > entity.Health and self.LastTarget == entity then
				tween:Cancel(HurtFlash)
				HurtFlash.BackgroundTransparency = 0.3
				tween:Tween(HurtFlash, TweenInfo.new(0.5), {
					BackgroundTransparency = 1
				})
			end

			self.Percent = clamped
			self.Health = entity.Health
			self.MaxHealth = entity.MaxHealth
		end

		if not entity.Character then
			table.clear(entity)
		end

		self.LastTarget = entity
	end
end

larp.Libraries.targetinfo = targetinfo
