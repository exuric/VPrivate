local fonts = {
	props.Default,
	'Vape',
	'Custom'
}

for _, v in Enum.Font:GetEnumItems() do
	if not table.find(fonts, v.Name) then
		table.insert(fonts, v.Name)
	end
end

local vapeFont
local function getVapeFont()
	if vapeFont then
		return vapeFont
	end

	local ok, font = pcall(function()
		local regular = getlarpasset('LarpV4/assets/larp/proximanova.ttf')
		local bold = getlarpasset('LarpV4/assets/larp/proximanova_bold.ttf')
		if type(regular) ~= 'string' or regular == '' or type(bold) ~= 'string' or bold == '' then
			error('missing Vape font assets')
		end

		local familyPath = 'LarpV4/assets/larp/proximanova.json'
		local family = '{"name":"Proxima Nova","faces":[{"name":"Regular","weight":400,"style":"normal","assetId":"'..regular..'"},{"name":"Bold","weight":700,"style":"normal","assetId":"'..bold..'"}]}'
		writefile(familyPath, family)
		return Font.new(getcustomasset(familyPath), Enum.FontWeight.Regular)
	end)

	if not ok or not font then
		local fallbackOk, fallback = pcall(Font.new, 'rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium)
		font = fallbackOk and fallback or Font.fromEnum(Enum.Font.Gotham)
	end

	vapeFont = font
	return vapeFont
end

local component = {
	Value = Font.fromEnum(Enum.Font[fonts[1]])
}
local fontdropdown
local fontbox
props.Function = props.Function or function() end

fontdropdown = components.Dropdown({
	Name = props.Name,
	List = fonts,
	Function = function(val)
		fontbox.Object.Visible = val == 'Custom' and fontdropdown.Object.Visible
		if val == 'Vape' then
			component.Value = getVapeFont()
			props.Function(component.Value)
		elseif val ~= 'Custom' then
			component.Value = Font.fromEnum(Enum.Font[val])
			props.Function(component.Value)
		else
			pcall(function()
				component.Value = Font.fromId(tonumber(fontbox.Value))
			end)

			props.Function(component.Value)
		end
	end,
	Darker = props.Darker,
	Visible = props.Visible
}, children, api)
component.Object = fontdropdown.Object

fontbox = components.TextBox({
	Name = props.Name..' Asset',
	Placeholder = 'font (rbxasset)',
	Function = function()
		if fontdropdown.Value == 'Custom' then
			pcall(function()
				component.Value = Font.fromId(tonumber(fontbox.Value))
			end)

			props.Function(component.Value)
		end
	end,
	Visible = false,
	Darker = true
}, children, api)

fontdropdown.Object:GetPropertyChangedSignal('Visible'):Connect(function()
	fontbox.Object.Visible = fontdropdown.Object.Visible and fontdropdown.Value == 'Custom'
end)

return component