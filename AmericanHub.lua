-- ==========================================================
-- The American Hub — Custom Script Manager (cleaned up)
-- ==========================================================
-- Fixes vs. original:
--   * Single-instance guards (no duplicate windows / loops on re-click)
--   * Modern UserInputService drag (Frame.Draggable is deprecated)
--   * Fixed sub-menu layout (dropdown no longer covers the inputs)
--   * Removed duplicate flash math + unused outer orbitAngle
--   * mainLoop stops cleanly and won't stack multiple loops
-- ==========================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Reusable modern drag handler (replaces deprecated .Draggable)
local function makeDraggable(frame, handle)
	handle = handle or frame
	local dragging, dragStart, startPos
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

-- ======================================================
-- MAIN HUB (single instance)
-- ======================================================
if PlayerGui:FindFirstChild("AmericanHub") then
	PlayerGui.AmericanHub:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AmericanHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

-- Re-open icon
local OpenIconBtn = Instance.new("ImageButton")
OpenIconBtn.Size = UDim2.new(0, 50, 0, 50)
OpenIconBtn.Position = UDim2.new(0.02, 0, 0.4, 0)
OpenIconBtn.Image = "rbxassetid://2112026633"
OpenIconBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
OpenIconBtn.Visible = false
OpenIconBtn.Active = true
OpenIconBtn.Parent = ScreenGui
Instance.new("UICorner", OpenIconBtn).CornerRadius = UDim.new(0, 8)
makeDraggable(OpenIconBtn)

-- Main frame
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 350, 0, 250)
MainFrame.Position = UDim2.new(0.35, 0, 0.3, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.Active = true
MainFrame.Parent = ScreenGui
makeDraggable(MainFrame)

local BackgroundImage = Instance.new("ImageLabel")
BackgroundImage.Size = UDim2.new(1, 0, 1, 0)
BackgroundImage.Image = "rbxassetid://2112026633"
BackgroundImage.ImageColor3 = Color3.fromRGB(150, 150, 150)
BackgroundImage.BackgroundTransparency = 1
BackgroundImage.ZIndex = 1
BackgroundImage.Parent = MainFrame

local HubTitle = Instance.new("TextLabel")
HubTitle.Size = UDim2.new(0, 250, 0, 30)
HubTitle.Position = UDim2.new(0, 15, 0, 5)
HubTitle.BackgroundTransparency = 1
HubTitle.Text = "THE AMERICAN HUB"
HubTitle.Font = Enum.Font.SourceSansBold
HubTitle.TextSize = 20
HubTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
HubTitle.TextXAlignment = Enum.TextXAlignment.Left
HubTitle.ZIndex = 2
HubTitle.Parent = MainFrame

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -35, 0, 5)
CloseBtn.Text = "[X]"
CloseBtn.Font = Enum.Font.SourceSansBold
CloseBtn.TextSize = 16
CloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
CloseBtn.BackgroundTransparency = 1
CloseBtn.ZIndex = 2
CloseBtn.Parent = MainFrame

local ContentFrame = Instance.new("ScrollingFrame")
ContentFrame.Size = UDim2.new(1, -30, 1, -50)
ContentFrame.Position = UDim2.new(0, 15, 0, 40)
ContentFrame.BackgroundTransparency = 1
ContentFrame.CanvasSize = UDim2.new(0, 0, 0, 300)
ContentFrame.ZIndex = 2
ContentFrame.Parent = MainFrame

local BossFightBtn = Instance.new("TextButton")
BossFightBtn.Size = UDim2.new(1, 0, 0, 40)
BossFightBtn.Position = UDim2.new(0, 0, 0, 5)
BossFightBtn.Text = "Execute: Boss Fight (Look Evade)"
BossFightBtn.Font = Enum.Font.SourceSansBold
BossFightBtn.TextSize = 16
BossFightBtn.BackgroundColor3 = Color3.fromRGB(40, 50, 80)
BossFightBtn.TextColor3 = Color3.fromRGB(255, 255, 100)
BossFightBtn.ZIndex = 3
BossFightBtn.Parent = ContentFrame
Instance.new("UICorner", BossFightBtn).CornerRadius = UDim.new(0, 5)

CloseBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = false
	OpenIconBtn.Visible = true
end)

OpenIconBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = true
	OpenIconBtn.Visible = false
end)

-- ======================================================
-- BOSS FIGHT MODULE
-- ======================================================
BossFightBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = false
	OpenIconBtn.Visible = true

	-- Single-instance guard: focus existing window instead of stacking a new one
	local existing = PlayerGui:FindFirstChild("BossFightControls")
	if existing then
		existing.Enabled = true
		return
	end

	local ScreenGui2 = Instance.new("ScreenGui")
	ScreenGui2.Name = "BossFightControls"
	ScreenGui2.ResetOnSpawn = false
	ScreenGui2.Parent = PlayerGui

	local MainFrame2 = Instance.new("Frame")
	MainFrame2.Size = UDim2.new(0, 220, 0, 360)
	MainFrame2.Position = UDim2.new(0.1, 0, 0.3, 0)
	MainFrame2.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
	MainFrame2.Active = true
	MainFrame2.Parent = ScreenGui2
	makeDraggable(MainFrame2)

	local TargetLabel = Instance.new("TextLabel")
	TargetLabel.Size = UDim2.new(0, 170, 0, 25)
	TargetLabel.Position = UDim2.new(0, 10, 0, 10)
	TargetLabel.BackgroundTransparency = 1
	TargetLabel.Text = "Target: None"
	TargetLabel.TextXAlignment = Enum.TextXAlignment.Left
	TargetLabel.TextColor3 = Color3.fromRGB(255, 255, 100)
	TargetLabel.Parent = MainFrame2

	-- Close [X] for the boss panel: stops any running loop, then removes the UI
	local CloseBtn2 = Instance.new("TextButton")
	CloseBtn2.Size = UDim2.new(0, 28, 0, 28)
	CloseBtn2.Position = UDim2.new(1, -34, 0, 8)
	CloseBtn2.Text = "[X]"
	CloseBtn2.Font = Enum.Font.SourceSansBold
	CloseBtn2.TextSize = 16
	CloseBtn2.TextColor3 = Color3.fromRGB(255, 100, 100)
	CloseBtn2.BackgroundTransparency = 1
	CloseBtn2.ZIndex = 12
	CloseBtn2.Parent = MainFrame2

	local PlayerListBtn = Instance.new("TextButton")
	PlayerListBtn.Size = UDim2.new(0, 200, 0, 30)
	PlayerListBtn.Position = UDim2.new(0, 10, 0, 40)
	PlayerListBtn.Text = "Select Player ▼"
	PlayerListBtn.Parent = MainFrame2

	-- Inputs now sit BELOW the dropdown zone so they never get covered
	local DistLabel = Instance.new("TextLabel")
	DistLabel.Size = UDim2.new(0, 100, 0, 25)
	DistLabel.Position = UDim2.new(0, 10, 0, 80)
	DistLabel.BackgroundTransparency = 1
	DistLabel.Text = "Teleport Dist:"
	DistLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	DistLabel.Parent = MainFrame2

	local DistInput = Instance.new("TextBox")
	DistInput.Size = UDim2.new(0, 80, 0, 25)
	DistInput.Position = UDim2.new(0, 120, 0, 80)
	DistInput.Text = "5"
	DistInput.Parent = MainFrame2

	local SpeedLabel = Instance.new("TextLabel")
	SpeedLabel.Size = UDim2.new(0, 100, 0, 25)
	SpeedLabel.Position = UDim2.new(0, 10, 0, 115)
	SpeedLabel.BackgroundTransparency = 1
	SpeedLabel.Text = "Stage 2 Speed:"
	SpeedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	SpeedLabel.Parent = MainFrame2

	local SpeedInput = Instance.new("TextBox")
	SpeedInput.Size = UDim2.new(0, 80, 0, 25)
	SpeedInput.Position = UDim2.new(0, 120, 0, 115)
	SpeedInput.Text = "12"
	SpeedInput.Parent = MainFrame2

	local StageBtn = Instance.new("TextButton")
	StageBtn.Size = UDim2.new(0, 200, 0, 35)
	StageBtn.Position = UDim2.new(0, 10, 0, 155)
	StageBtn.Text = "MODE: STAGE 1 (Random)"
	StageBtn.BackgroundColor3 = Color3.fromRGB(50, 80, 150)
	StageBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	StageBtn.Parent = MainFrame2

	local ToggleBtn = Instance.new("TextButton")
	ToggleBtn.Size = UDim2.new(0, 200, 0, 45)
	ToggleBtn.Position = UDim2.new(0, 10, 0, 205)
	ToggleBtn.Text = "ACTIVATE BOSS"
	ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 0)
	ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	ToggleBtn.Parent = MainFrame2

	-- Dropdown drawn LAST + high ZIndex so it overlays cleanly when open
	local DropdownScroll = Instance.new("ScrollingFrame")
	DropdownScroll.Size = UDim2.new(0, 200, 0, 120)
	DropdownScroll.Position = UDim2.new(0, 10, 0, 70)
	DropdownScroll.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	DropdownScroll.Visible = false
	DropdownScroll.CanvasSize = UDim2.new(0, 0, 0, 100)
	DropdownScroll.ZIndex = 10
	DropdownScroll.Parent = MainFrame2

	local targetPlayer = nil
	local active = false
	local currentStage = 1
	local loopToken = 0 -- guards against stacked loops

	local function updateDropdown()
		for _, child in ipairs(DropdownScroll:GetChildren()) do
			if child:IsA("TextButton") then child:Destroy() end
		end
		local count = 0
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then
				count += 1
				local pBtn = Instance.new("TextButton")
				pBtn.Size = UDim2.new(1, 0, 0, 25)
				pBtn.Position = UDim2.new(0, 0, 0, (count - 1) * 25)
				pBtn.Text = p.DisplayName .. " (@" .. p.Name .. ")"
				pBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
				pBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
				pBtn.ZIndex = 11
				pBtn.Parent = DropdownScroll
				pBtn.MouseButton1Click:Connect(function()
					targetPlayer = p
					TargetLabel.Text = "Target: " .. p.Name
					DropdownScroll.Visible = false
				end)
			end
		end
		DropdownScroll.CanvasSize = UDim2.new(0, 0, 0, count * 25)
	end

	PlayerListBtn.MouseButton1Click:Connect(function()
		DropdownScroll.Visible = not DropdownScroll.Visible
		if DropdownScroll.Visible then updateDropdown() end
	end)

	StageBtn.MouseButton1Click:Connect(function()
		if currentStage == 1 then
			currentStage = 2
			StageBtn.Text = "MODE: STAGE 2 (Chase)"
			StageBtn.BackgroundColor3 = Color3.fromRGB(150, 50, 150)
		elseif currentStage == 2 then
			currentStage = 3
			StageBtn.Text = "MODE: STAGE 3 (Free Look-Evade)"
			StageBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
		elseif currentStage == 3 then
			currentStage = 4
			StageBtn.Text = "MODE: STAGE 4 (Glitch Tear)"
			StageBtn.BackgroundColor3 = Color3.fromRGB(120, 0, 160)
		else
			currentStage = 1
			StageBtn.Text = "MODE: STAGE 1 (Random)"
			StageBtn.BackgroundColor3 = Color3.fromRGB(50, 80, 150)
		end
	end)

	local function forceRandomFlash(targetRoot, myRoot, distThrottle, rng)
		local randomX = rng:NextNumber(-distThrottle, distThrottle)
		local randomZ = rng:NextNumber(-distThrottle, distThrottle)
		local randomYaw = rng:NextNumber(0, math.pi * 2)
		myRoot.CFrame = targetRoot.CFrame
			* CFrame.new(randomX, 0, randomZ)
			* CFrame.Angles(0, randomYaw, 0)
	end

	-- Stage 4: strobe/tear illusion on your OWN character, then snap far away.
	-- Because your client owns your character's parts, rapidly scattering each
	-- limb's CFrame replicates to others as a glitchy vibrating "tear", while the
	-- Humanoid tugging parts back each frame adds the strobe. Non-destructive:
	-- when the burst ends the Humanoid re-assembles the body normally.
	local function glitchTear(myChar, myRoot, targetRoot, distThrottle, rng)
		local parts = {}
		for _, d in ipairs(myChar:GetDescendants()) do
			if d:IsA("BasePart") then
				table.insert(parts, d)
			end
		end
		local anchor = myRoot.Position
		-- Rapid directional vibrate + body-part split
		for _ = 1, 10 do
			for _, part in ipairs(parts) do
				part.CFrame = CFrame.new(anchor)
					* CFrame.new(
						rng:NextNumber(-3, 3),
						rng:NextNumber(-3, 3),
						rng:NextNumber(-3, 3))
					* CFrame.Angles(
						rng:NextNumber(0, math.pi * 2),
						rng:NextNumber(0, math.pi * 2),
						rng:NextNumber(0, math.pi * 2))
			end
			task.wait()
		end
		-- Snap far out of sight (much larger throw than the normal flash)
		forceRandomFlash(targetRoot, myRoot, distThrottle * 25, rng)
	end

	local function mainLoop(myToken)
		local rng = Random.new()

		-- Stage 2 touch tracking: flash away only when the target actually
		-- makes contact with you. We hook the local root's .Touched event and
		-- re-hook it whenever your character/root changes (e.g. after respawn).
		local touchedByTarget = false
		local touchConn = nil
		local watchedRoot = nil
		local function hookTouch(root)
			if touchConn then touchConn:Disconnect() end
			touchedByTarget = false
			watchedRoot = root
			touchConn = root.Touched:Connect(function(hit)
				local tChar = targetPlayer and targetPlayer.Character
				if tChar and hit:IsDescendantOf(tChar) then
					touchedByTarget = true
				end
			end)
		end
		while active and myToken == loopToken do
			local distThrottle = tonumber(DistInput.Text) or 5
			local speedThrottle = tonumber(SpeedInput.Text) or 12

			local myChar = LocalPlayer.Character
			local targetChar = targetPlayer and targetPlayer.Character
			local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
			local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")

			if targetRoot and myRoot then
				if currentStage == 1 then
					forceRandomFlash(targetRoot, myRoot, distThrottle, rng)
					task.wait(0.05)

				elseif currentStage == 2 then
					-- Chase straight in and ONLY flash away on actual contact.
					if myRoot ~= watchedRoot then hookTouch(myRoot) end
					-- Physical .Touched can miss on fast CFrame teleports, so also
					-- treat a real overlap (~3.5 studs, bodies intersecting) as touch.
					local vectorToTarget = targetRoot.Position - myRoot.Position
					local contact = touchedByTarget or vectorToTarget.Magnitude <= 3.5
					if contact then
						local a = rng:NextNumber(0, math.pi * 2)
						local offset = Vector3.new(math.cos(a) * distThrottle, 0, math.sin(a) * distThrottle)
						myRoot.CFrame = CFrame.new(targetRoot.Position + offset, targetRoot.Position)
						touchedByTarget = false
					else
						local step = vectorToTarget.Unit * (speedThrottle * 0.016)
						myRoot.CFrame = CFrame.new(myRoot.Position + step, targetRoot.Position)
					end
					task.wait(0.016)

				elseif currentStage == 3 then
					local lookVector = targetRoot.CFrame.LookVector
					local dirToMe = (myRoot.Position - targetRoot.Position).Unit
					local dot = lookVector:Dot(dirToMe)
					local dist = (targetRoot.Position - myRoot.Position).Magnitude
					if dot > 0.25 and dist < 60 then
						forceRandomFlash(targetRoot, myRoot, distThrottle, rng)
						task.wait(0.2)
					else
						task.wait(0.02)
					end

				elseif currentStage == 4 then
					local lookVector = targetRoot.CFrame.LookVector
					local dirToMe = (myRoot.Position - targetRoot.Position).Unit
					local dot = lookVector:Dot(dirToMe)
					local dist = (targetRoot.Position - myRoot.Position).Magnitude
					if dot > 0.25 and dist < 60 then
						glitchTear(myChar, myRoot, targetRoot, distThrottle, rng)
						task.wait(0.3)
					else
						task.wait(0.02)
					end
				end
			else
				task.wait(0.5)
			end
		end
		if touchConn then touchConn:Disconnect() end
	end

	ToggleBtn.MouseButton1Click:Connect(function()
		active = not active
		if active then
			ToggleBtn.Text = "SHUT DOWN BOSS"
			ToggleBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
			loopToken += 1
			local myToken = loopToken
			task.spawn(function() mainLoop(myToken) end)
		else
			ToggleBtn.Text = "ACTIVATE BOSS"
			ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 0)
			loopToken += 1 -- invalidates any running loop
		end
	end)

	CloseBtn2.MouseButton1Click:Connect(function()
		active = false
		loopToken += 1 -- stop any running loop before tearing down the UI
		ScreenGui2:Destroy()
	end)
end)
