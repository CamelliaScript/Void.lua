	local player = game.Players.LocalPlayer

	local function PlayCamelliaText()

		local COLOR_RED_PASTEL = Color3.fromRGB(255, 100, 100)
		local LP = player

		local gui = Instance.new("ScreenGui")
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.Parent = LP:WaitForChild("PlayerGui")

		local mainText = Instance.new("TextLabel")
		mainText.Size = UDim2.new(1, 0, 0, 100)
		mainText.Position = UDim2.new(0, 0, -0.2, 0)
		mainText.BackgroundTransparency = 1
		mainText.Text = "Camellia"
		mainText.Font = Enum.Font.SourceSansBold
		mainText.TextSize = 60
		mainText.TextColor3 = COLOR_RED_PASTEL
		mainText.TextStrokeTransparency = 1
		mainText.Parent = gui

		local outlines = {}
		local offsets = {
			{1,1}, {-1,-1}, {2,2}, {-2,-2}
		}

		for _,v in ipairs(offsets) do
			local o = Instance.new("TextLabel")
			o.Size = mainText.Size
			o.Position = mainText.Position + UDim2.new(0, v[1], 0, v[2])
			o.BackgroundTransparency = 1
			o.Text = mainText.Text
			o.Font = mainText.Font
			o.TextSize = mainText.TextSize
			o.TextColor3 = Color3.fromRGB(255,255,255)
			o.ZIndex = mainText.ZIndex - 1
			o.Parent = gui
			table.insert(outlines, o)
		end


		local startY = -0.2
		local endY = 0.4
		local duration = 1.2
		local fps = 120
		local steps = duration * fps
		local waitTime = 1 / fps

		for i = 1, steps do
			local t = i / steps
			local alpha = 1 - (1 - t)^3
			local posY = startY + (endY - startY) * alpha
			mainText.Position = UDim2.new(0, 0, posY, 0)
			for idx, o in ipairs(outlines) do
				o.Position = mainText.Position + UDim2.new(0, offsets[idx][1], 0, offsets[idx][2])
			end
			task.wait(waitTime)
		end

		
		task.delay(2, function()
			for i = 1, 20 do
				local alpha = 1 - (i / 20)
				mainText.TextTransparency = alpha
				for _,o in ipairs(outlines) do
					o.TextTransparency = alpha
				end
				task.wait(0.05)
			end
			gui:Destroy()
		end)
	end


	local function setupCharacter(character)
		local hrp = character:WaitForChild("HumanoidRootPart")
		local humanoid = character:WaitForChild("Humanoid")

		
		PlayCamelliaText()

		local function startFall()

			task.wait(1)

			
			for _, child in pairs(hrp:GetChildren()) do
				if child:IsA("Attachment") then
					child:Destroy()
				end
			end

			
			for _, part in pairs(character:GetChildren()) do
				if part:IsA("BasePart") and part ~= hrp then
					local bp = part:FindFirstChildOfClass("BodyPosition")
					local bv = part:FindFirstChildOfClass("BodyVelocity")
					local bg = part:FindFirstChildOfClass("BodyGyro")

					if bp then bp:Destroy() end
					if bv then bv:Destroy() end
					if bg then bg:Destroy() end
				end
			end

			local vel = Instance.new("BodyVelocity")
			vel.Velocity = Vector3.new(0, -500, 0)
			vel.MaxForce = Vector3.new(0, math.huge, 0)
			vel.Parent = hrp

			task.spawn(function()
				while hrp and humanoid.Health > 0 do
					task.wait(0.1)
					if hrp.Position.Y <= -10000 then
						humanoid.Health = 0
						vel:Destroy()
						break
					end
				end
			end)
		end

		if humanoid:GetState() == Enum.HumanoidStateType.Physics then
			task.spawn(startFall)
		else
			humanoid.StateChanged:Connect(function(_, newState)
				if newState == Enum.HumanoidStateType.Physics then
					task.spawn(startFall)
				end
			end)
		end
	end

	player.CharacterAdded:Connect(setupCharacter)

	if player.Character then
		setupCharacter(player.Character)
	end
