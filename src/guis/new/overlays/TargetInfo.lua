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
	Value = 0.2,
	Object = {Visible = {}}
}
local BorderColor
local BKGColor
local CustomColor
local DisplayName

local ACCENT = Color3.fromRGB(255, 52, 68)
local CARD_COLOR = Color3.fromRGB(12, 11, 14)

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
Holder.Size = UDim2.fromOffset(336, 100)
Holder.BackgroundColor3 = CARD_COLOR
Holder.BackgroundTransparency = BackgroundTransparency.Value
Holder.BorderSizePixel = 0
Holder.Parent = TargetInfoOverlay.Children
local BlurHolder = addBlur(Holder)
BlurHolder.Transparency = 0.4
addCorner(Holder, UDim.new(0, 14))

local EdgeStroke = Instance.new('UIStroke')
EdgeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
EdgeStroke.Color = Color3.fromRGB(118, 24, 36)
EdgeStroke.Thickness = 1
EdgeStroke.Transparency = 0.28
EdgeStroke.Parent = Holder

local HeaderIcon = Instance.new('ImageLabel')
HeaderIcon.Name = 'HeaderIcon'
HeaderIcon.Size = UDim2.fromOffset(14, 14)
HeaderIcon.Position = UDim2.fromOffset(14, 9)
HeaderIcon.BackgroundTransparency = 1
HeaderIcon.Image = getlarpasset('LarpV4/assets/new/targetinfo.png')
HeaderIcon.ImageColor3 = ACCENT
HeaderIcon.Parent = Holder

local HeaderTitle = Instance.new('TextLabel')
HeaderTitle.Name = 'HeaderTitle'
HeaderTitle.Size = UDim2.fromOffset(180, 18)
HeaderTitle.Position = UDim2.fromOffset(33, 6)
HeaderTitle.BackgroundTransparency = 1
HeaderTitle.RichText = true
HeaderTitle.Text = '<b>Target <font color="#FF3A48">Info</font></b>'
HeaderTitle.TextColor3 = Color3.fromRGB(245, 245, 248)
HeaderTitle.TextSize = 14
HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
HeaderTitle.TextYAlignment = Enum.TextYAlignment.Center
HeaderTitle.FontFace = uipallet.FontSemiBold
HeaderTitle.Parent = Holder

local HeaderLine = Instance.new('Frame')
HeaderLine.Name = 'HeaderLine'
HeaderLine.Size = UDim2.new(1, -28, 0, 1)
HeaderLine.Position = UDim2.fromOffset(14, 27)
HeaderLine.BackgroundColor3 = ACCENT
HeaderLine.BackgroundTransparency = 0.7
HeaderLine.BorderSizePixel = 0
HeaderLine.Parent = Holder

local HeaderLineGradient = Instance.new('UIGradient')
HeaderLineGradient.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.1),
	NumberSequenceKeypoint.new(0.55, 0.45),
	NumberSequenceKeypoint.new(1, 1)
})
HeaderLineGradient.Parent = HeaderLine

local AvatarGlow = Instance.new('Frame')
AvatarGlow.Name = 'AvatarGlow'
AvatarGlow.Size = UDim2.fromOffset(64, 64)
AvatarGlow.Position = UDim2.fromOffset(9, 27)
AvatarGlow.BackgroundColor3 = ACCENT
AvatarGlow.BackgroundTransparency = 0.88
AvatarGlow.BorderSizePixel = 0
AvatarGlow.Parent = Holder
addCorner(AvatarGlow, UDim.new(0, 18))

local Headshot = Instance.new('ImageLabel')
Headshot.Name = 'Headshot'
Headshot.Size = UDim2.fromOffset(54, 54)
Headshot.Position = UDim2.fromOffset(14, 32)
Headshot.BackgroundColor3 = Color3.fromRGB(20, 18, 22)
Headshot.BackgroundTransparency = 0
Headshot.BorderSizePixel = 0
Headshot.Image = 'rbxthumb://type=AvatarHeadShot&id=1&w=420&h=420'
Headshot.ScaleType = Enum.ScaleType.Crop
Headshot.Parent = Holder
addCorner(Headshot, UDim.new(0, 14))

local AvatarStroke = Instance.new('UIStroke')
AvatarStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
AvatarStroke.Color = ACCENT
AvatarStroke.Thickness = 1.75
AvatarStroke.Transparency = 0.12
AvatarStroke.Parent = Headshot

local HurtFlash = Instance.new('Frame')
HurtFlash.Size = UDim2.fromScale(1, 1)
HurtFlash.BackgroundTransparency = 1
HurtFlash.BackgroundColor3 = Color3.new(1, 0, 0)
HurtFlash.BorderSizePixel = 0
HurtFlash.Parent = Headshot
addCorner(HurtFlash, UDim.new(0, 14))

local HeadshotBlur = addBlur(Headshot)
HeadshotBlur.Enabled = false

local Name = Instance.new('TextLabel')
Name.Size = UDim2.fromOffset(144, 22)
Name.Position = UDim2.fromOffset(80, 29)
Name.BackgroundTransparency = 1
Name.Text = 'Target name'
Name.TextXAlignment = Enum.TextXAlignment.Left
Name.TextYAlignment = Enum.TextYAlignment.Center
Name.TextSize = 16
Name.TextTruncate = Enum.TextTruncate.AtEnd
Name.TextColor3 = Color3.fromRGB(245, 245, 248)
Name.TextStrokeTransparency = 1
Name.FontFace = uipallet.FontSemiBold

local NameShadow = Name:Clone()
NameShadow.Position = UDim2.fromOffset(81, 30)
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

local VerifiedBadge = Instance.new('Frame')
VerifiedBadge.Name = 'VerifiedBadge'
VerifiedBadge.Size = UDim2.fromOffset(14, 14)
VerifiedBadge.Position = UDim2.fromOffset(236, 33)
VerifiedBadge.BackgroundColor3 = Color3.fromRGB(205, 205, 214)
VerifiedBadge.BorderSizePixel = 0
VerifiedBadge.Parent = Holder
addCorner(VerifiedBadge, UDim.new(1, 0))

local VerifiedCheck = Instance.new('TextLabel')
VerifiedCheck.Size = UDim2.fromScale(1, 1)
VerifiedCheck.BackgroundTransparency = 1
VerifiedCheck.Text = '✓'
VerifiedCheck.TextColor3 = Color3.fromRGB(18, 18, 22)
VerifiedCheck.TextSize = 11
VerifiedCheck.TextXAlignment = Enum.TextXAlignment.Center
VerifiedCheck.TextYAlignment = Enum.TextYAlignment.Center
VerifiedCheck.FontFace = uipallet.FontSemiBold
VerifiedCheck.Parent = VerifiedBadge

local badgeText, badgeFont
local function updateBadgePosition()
	if badgeText == Name.Text and badgeFont == Name.FontFace then
		return
	end

	badgeText, badgeFont = Name.Text, Name.FontFace
	local bounds = getfontbounds(Name.Text, Name.TextSize, Name.FontFace).X
	if bounds <= 0 then
		bounds = #Name.Text * Name.TextSize * 0.52
	end

	VerifiedBadge.Position = UDim2.fromOffset(math.clamp(80 + bounds + 6, 84, 226), 33)
end
updateBadgePosition()

local Subtitle = Instance.new('TextLabel')
Subtitle.Name = 'Subtitle'
Subtitle.Size = UDim2.fromOffset(150, 14)
Subtitle.Position = UDim2.fromOffset(80, 51)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = 'Player information'
Subtitle.TextXAlignment = Enum.TextXAlignment.Left
Subtitle.TextYAlignment = Enum.TextYAlignment.Center
Subtitle.TextSize = 11
Subtitle.TextColor3 = Color3.fromRGB(146, 146, 158)
Subtitle.TextStrokeTransparency = 1
Subtitle.FontFace = uipallet.Font
Subtitle.Parent = Holder

local HealthPill = Instance.new('Frame')
HealthPill.Name = 'HealthPill'
HealthPill.AnchorPoint = Vector2.new(1, 0)
HealthPill.Position = UDim2.new(1, -14, 0, 30)
HealthPill.Size = UDim2.fromOffset(78, 24)
HealthPill.BackgroundColor3 = Color3.fromRGB(18, 14, 17)
HealthPill.BackgroundTransparency = 0.15
HealthPill.BorderSizePixel = 0
HealthPill.Parent = Holder
addCorner(HealthPill, UDim.new(1, 0))

local HealthPillStroke = Instance.new('UIStroke')
HealthPillStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
HealthPillStroke.Color = ACCENT
HealthPillStroke.Thickness = 1
HealthPillStroke.Transparency = 0.3
HealthPillStroke.Parent = HealthPill

local Heart = Instance.new('TextLabel')
Heart.Name = 'Heart'
Heart.Size = UDim2.fromOffset(18, 24)
Heart.Position = UDim2.fromOffset(9, 0)
Heart.BackgroundTransparency = 1
Heart.Text = '♥'
Heart.TextColor3 = ACCENT
Heart.TextSize = 14
Heart.TextXAlignment = Enum.TextXAlignment.Center
Heart.TextYAlignment = Enum.TextYAlignment.Center
Heart.FontFace = uipallet.FontSemiBold
Heart.Parent = HealthPill

local HealthValue = Instance.new('TextLabel')
HealthValue.Name = 'HealthValue'
HealthValue.Position = UDim2.fromOffset(27, 0)
HealthValue.Size = UDim2.fromOffset(43, 24)
HealthValue.BackgroundTransparency = 1
HealthValue.Text = '100%'
HealthValue.TextXAlignment = Enum.TextXAlignment.Right
HealthValue.TextYAlignment = Enum.TextYAlignment.Center
HealthValue.TextSize = 13
HealthValue.TextColor3 = Color3.fromRGB(245, 245, 248)
HealthValue.FontFace = uipallet.FontSemiBold
HealthValue.Parent = HealthPill

local HealthBKG = Instance.new('Frame')
HealthBKG.Name = 'HealthBKG'
HealthBKG.Size = UDim2.fromOffset(242, 12)
HealthBKG.Position = UDim2.fromOffset(80, 74)
HealthBKG.BackgroundColor3 = Color3.fromRGB(24, 18, 21)
HealthBKG.BorderSizePixel = 0
HealthBKG.ClipsDescendants = true
HealthBKG.Parent = Holder
addCorner(HealthBKG, UDim.new(1, 0))

local HealthTrackStroke = Instance.new('UIStroke')
HealthTrackStroke.Color = Color3.fromRGB(125, 28, 40)
HealthTrackStroke.Thickness = 1
HealthTrackStroke.Transparency = 0.2
HealthTrackStroke.Parent = HealthBKG

local HealthLag = Instance.new('Frame')
HealthLag.Name = 'HealthLag'
HealthLag.Size = UDim2.fromScale(1, 1)
HealthLag.BackgroundColor3 = Color3.fromRGB(255, 50, 65)
HealthLag.BackgroundTransparency = 0.45
HealthLag.BorderSizePixel = 0
HealthLag.Parent = HealthBKG
addCorner(HealthLag, UDim.new(1, 0))

local Health = Instance.new('Frame')
Health.Name = 'Health'
Health.Size = UDim2.fromScale(1, 1)
Health.Position = UDim2.fromOffset(0, 0)
Health.BackgroundColor3 = Color3.new(1, 1, 1)
Health.BorderSizePixel = 0
Health.ClipsDescendants = true
Health.Parent = HealthBKG
addCorner(Health, UDim.new(1, 0))

local HealthGradient = Instance.new('UIGradient')
HealthGradient.Rotation = 90
HealthGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 118, 126)),
	ColorSequenceKeypoint.new(0.42, Color3.fromRGB(255, 46, 62)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(158, 10, 26))
})
HealthGradient.Parent = Health

local HealthGloss = Instance.new('Frame')
HealthGloss.Name = 'Gloss'
HealthGloss.Size = UDim2.new(1, 0, 0.42, 0)
HealthGloss.Position = UDim2.fromOffset(0, 0)
HealthGloss.BackgroundColor3 = Color3.new(1, 1, 1)
HealthGloss.BackgroundTransparency = 0.84
HealthGloss.BorderSizePixel = 0
HealthGloss.Parent = Health

Health:GetPropertyChangedSignal('Size'):Connect(function()
	Health.Visible = Health.Size.X.Scale > 0.01
end)

local Armor = Instance.new('Frame')
Armor.Name = 'Armor'
Armor.Size = UDim2.fromScale(0, 1)
Armor.AnchorPoint = Vector2.new(1, 0)
Armor.Position = UDim2.fromScale(1, 0)
Armor.BackgroundColor3 = Color3.fromRGB(255, 190, 64)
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
Stroke.Thickness = 1.5
Stroke.Color = Color3.fromHSV(0.44, 1, 1)
Stroke.Parent = Holder

local function UpdateCustomColors(hue, sat, val)
	local base = Color3.fromHSV(hue, sat, val)
	local darkVal = math.max(val - 0.12, 0.065)
	local dark = Color3.fromHSV(hue, sat, darkVal)

	Holder.BackgroundColor3 = base
	Headshot.BackgroundColor3 = dark
	HealthBKG.BackgroundColor3 = dark
	HealthPill.BackgroundColor3 = dark
	AvatarStroke.Color = Color3.fromHSV(hue, math.min(sat * 0.8, 1), math.min(val + 0.16, 1))
	HealthPillStroke.Color = AvatarStroke.Color
end

local function ResetColors()
	Holder.BackgroundColor3 = CARD_COLOR
	Headshot.BackgroundColor3 = Color3.fromRGB(20, 18, 22)
	HealthBKG.BackgroundColor3 = Color3.fromRGB(24, 18, 21)
	HealthPill.BackgroundColor3 = Color3.fromRGB(18, 14, 17)
	AvatarStroke.Color = ACCENT
	HealthPillStroke.Color = ACCENT
end

TargetInfoOverlay:CreateFont({
	Name = 'Font',
	Default = 'Arimo',
	Function = function(val)
		Name.FontFace = val
		HealthValue.FontFace = val
		updateBadgePosition()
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
		HeaderTitle.TextStrokeTransparency = callback and 1 or 0.35
		Subtitle.TextStrokeTransparency = callback and 1 or 0.35
		BlurHolder.Enabled = callback
		EdgeStroke.Enabled = callback
		HeaderLine.Visible = callback
		AvatarGlow.Visible = callback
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
	Default = 0.2,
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
		updateBadgePosition()
		VerifiedBadge.Visible = entity.Player ~= nil
		Headshot.Image = 'rbxthumb://type=AvatarHeadShot&id='..(entity.Player and entity.Player.UserId or 1)..'&w=420&h=420'

		if not entity.Character then
			entity.Health = entity.Health or 0
			entity.MaxHealth = entity.MaxHealth or 100
		end

		local maxHealth = entity.MaxHealth and entity.MaxHealth > 0 and entity.MaxHealth or 100
		if entity.Health ~= self.Health or maxHealth ~= self.MaxHealth then
			local percent = math.max(entity.Health / maxHealth, 0)
			local clamped = math.min(percent, 1)
			local previous = self.Percent or clamped

			if percent < previous then
				tween:Tween(HealthLag, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Size = UDim2.fromScale(clamped, 1)
				}, 'targetlag')
			else
				tween:Cancel(HealthLag, 'targetlag')
				HealthLag.Size = UDim2.fromScale(clamped, 1)
			end

			tween:Tween(Health, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = UDim2.fromScale(clamped, 1)
			})

			tween:Tween(Armor, TweenInfo.new(0.3), {
				Size = UDim2.fromScale(math.clamp(percent - 1, 0, 0.8), 1)
			})

			HealthValue.Text = tostring(math.floor(clamped * 100 + 0.5))..'%'

			if self.Health > entity.Health and self.LastTarget == entity then
				tween:Cancel(HurtFlash)
				HurtFlash.BackgroundTransparency = 0.3
				tween:Tween(HurtFlash, TweenInfo.new(0.5), {
					BackgroundTransparency = 1
				})
			end

			self.Percent = clamped
			self.Health = entity.Health
			self.MaxHealth = maxHealth
		end

		if not entity.Character then
			table.clear(entity)
		end

		self.LastTarget = entity
	end
end

larp.Libraries.targetinfo = targetinfo
