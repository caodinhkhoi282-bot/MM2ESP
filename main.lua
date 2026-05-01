local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer

local espOn = false
local highlights = {}
local savedRoles = {}
local lastAlive = 0

-- GUI
local gui = Instance.new("ScreenGui")
gui.Parent = gethui and gethui() or game.CoreGui
gui.Name = "MM2ESP"

local frame = Instance.new("Frame")
frame.Parent = gui
frame.Size = UDim2.new(0,180,0,95)
frame.Position = UDim2.new(0,20,0,180)
frame.BackgroundColor3 = Color3.fromRGB(10,10,10)
frame.BorderSizePixel = 0
Instance.new("UICorner", frame).CornerRadius = UDim.new(0,14)

local stroke = Instance.new("UIStroke")
stroke.Parent = frame
stroke.Color = Color3.fromRGB(0,170,255)
stroke.Thickness = 2.5

local title = Instance.new("TextLabel")
title.Parent = frame
title.Size = UDim2.new(1,0,0,28)
title.BackgroundColor3 = Color3.fromRGB(0,80,255)
title.Text = "ESP MM2"
title.TextScaled = true
title.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", title).CornerRadius = UDim.new(0,14)

local button = Instance.new("TextButton")
button.Parent = frame
button.Size = UDim2.new(0,140,0,30)
button.Position = UDim2.new(0,20,0,35)
button.Text = "Start ESP"
button.TextScaled = true
button.TextColor3 = Color3.new(1,1,1)
button.BackgroundColor3 = Color3.fromRGB(255,0,0)
Instance.new("UICorner", button).CornerRadius = UDim.new(0,10)

local credit = Instance.new("TextLabel")
credit.Parent = frame
credit.Size = UDim2.new(1,0,0,15)
credit.Position = UDim2.new(0,0,1,-16)
credit.BackgroundTransparency = 1
credit.Text = "By DINH_KHOI28215"
credit.TextScaled = true
credit.TextColor3 = Color3.fromRGB(0,170,255)

-- kéo GUI
local dragging = false
local dragStart
local startPos

title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = frame.Position
	end
end)

title.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

UIS.TouchMoved:Connect(function(input)
	if dragging then
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

-- check đang trong trận
local function inGameRound()
	for _, plr in pairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character and plr.Character:FindFirstChild("Humanoid") then
			if plr.Character.Humanoid.Health > 0 then
				return true
			end
		end
	end
	return false
end

-- xóa esp
local function removeESP()
	for _, v in pairs(highlights) do
		if v then
			v:Destroy()
		end
	end

	for _, plr in pairs(Players:GetPlayers()) do
		if plr.Character and plr.Character:FindFirstChild("Head") then
			local old = plr.Character.Head:FindFirstChild("RoleESP")
			if old then
				old:Destroy()
			end
		end
	end

	highlights = {}
end

-- role
local function getRole(plr)
	local char = plr.Character
	if not char then
		return "INNOCENT", Color3.fromRGB(0,255,0)
	end

	local backpack = plr:FindFirstChild("Backpack")

	for _, item in pairs(char:GetChildren()) do
		if item:IsA("Tool") and item.Name:lower():find("knife") then
			savedRoles[plr] = "MURDER"
			return "MURDER", Color3.fromRGB(255,0,0)
		end
	end

	if backpack then
		for _, item in pairs(backpack:GetChildren()) do
			if item:IsA("Tool") and item.Name:lower():find("knife") then
				savedRoles[plr] = "MURDER"
				return "MURDER", Color3.fromRGB(255,0,0)
			end
		end
	end

	for _, item in pairs(char:GetChildren()) do
		if item:IsA("Tool") and item.Name:lower():find("gun") then
			savedRoles[plr] = "SHERIFF"
			return "SHERIFF", Color3.fromRGB(0,0,255)
		end
	end

	if backpack then
		for _, item in pairs(backpack:GetChildren()) do
			if item:IsA("Tool") and item.Name:lower():find("gun") then
				savedRoles[plr] = "SHERIFF"
				return "SHERIFF", Color3.fromRGB(0,0,255)
			end
		end
	end

	if savedRoles[plr] then
		if savedRoles[plr] == "MURDER" then
			return "MURDER", Color3.fromRGB(255,0,0)
		elseif savedRoles[plr] == "SHERIFF" then
			return "SHERIFF", Color3.fromRGB(0,0,255)
		end
	end

	return "INNOCENT", Color3.fromRGB(0,255,0)
end

-- tạo esp
local function createESP()
	removeESP()

	if not inGameRound() then
		return
	end

	for _, plr in pairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character then
			local char = plr.Character
			local head = char:FindFirstChild("Head")
			local roleText, roleColor = getRole(plr)

			local hl = Instance.new("Highlight")
			hl.Parent = char
			hl.FillColor = roleColor
			hl.FillTransparency = 0.5
			hl.OutlineColor = Color3.new(1,1,1)
			hl.OutlineTransparency = 0
			highlights[plr] = hl

			if head then
				local bill = Instance.new("BillboardGui")
				bill.Name = "RoleESP"
				bill.Parent = head
				bill.Size = UDim2.new(0,100,0,40)
				bill.StudsOffset = Vector3.new(0,2,0)
				bill.AlwaysOnTop = true

				local text = Instance.new("TextLabel")
				text.Parent = bill
				text.Size = UDim2.new(1,0,1,0)
				text.BackgroundTransparency = 1
				text.Text = roleText
				text.TextScaled = true
				text.TextColor3 = roleColor
				text.TextStrokeTransparency = 0
			end
		end
	end
end

-- round mới
local function checkNewRound()
	local alive = 0

	for _, plr in pairs(Players:GetPlayers()) do
		if plr.Character and plr.Character:FindFirstChild("Humanoid") then
			if plr.Character.Humanoid.Health > 0 then
				alive += 1
			end
		end
	end

	if alive > lastAlive then
		savedRoles = {}
	end

	lastAlive = alive
end

button.MouseButton1Click:Connect(function()
	espOn = not espOn
	if espOn then
		button.Text = "Stop ESP"
		button.BackgroundColor3 = Color3.fromRGB(0,255,0)
	else
		button.Text = "Start ESP"
		button.BackgroundColor3 = Color3.fromRGB(255,0,0)
		removeESP()
	end
end)

while task.wait(0.3) do
	checkNewRound()
	if espOn then
		createESP()
	end
end
