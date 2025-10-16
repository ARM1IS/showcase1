--# showcase
--my code that was used to create combat system for my client
	--exlained
	local onhitevent = game.ReplicatedStorage.Events.OnHit --event to recieve info about hit

	local onattt = game.ReplicatedStorage.Events.att -- event to recieve and change plr attacking value and use it to do clashing or parry and check if dmg is needed

	local onparry = game.ReplicatedStorage.Events.parr -- event to recieve info about parry

	local onlock = game.ReplicatedStorage.Events.blockevent -- even to recieve info about block

	local zapaskaebat = game.ReplicatedStorage.Events.dodge -- event to recieve  info about dodge to see if plr dodging an attack

	local debris = game:GetService("Debris") -- finding game service 

	local RagdolHandler = require(game.ServerStorage:WaitForChild("RagdollHandler")) -- requiring ragdoll handler from serverstorage to use it


	local PlayParryEffect =  game.ReplicatedStorage:WaitForChild("PlayParryEffect") --event to play parry effect when needed
	local parryfailanim = Instance.new("Animation") -- parry fail animation
	parryfailanim.AnimationId = "rbxassetid://121965237324909" -- parry fail animation id to load

	local parrydone = Instance.new("Animation") -- parry done animation (using when plr succesfully parried)
	parrydone.AnimationId = "rbxassetid://119285639519088"


	local dmgtake1 = Instance.new("Animation") -- dmg take anim to play anim when plr recieves dmg
	dmgtake1.AnimationId = "rbxassetid://76087215188167"

	local dmgtake2 = Instance.new("Animation") -- second dmg take anim to play anim when plr recieves dmg
	dmgtake2.AnimationId = "rbxassetid://122673947690302"

	onattt.OnServerEvent:Connect(function(player, smth, ragdoll) -- function that connected to attackevent
		if smth == true	then -- script recieves true or false and checks if this val is true or false to continue
			player.Character.Attacked.Value = true -- if smth = true then script sets plr attack val to true, so we can detect it for parry or dodge
			if ragdoll == true then -- this val checks if ragdoll true of false
				player.Character.Attacked.ragdollatt.Value = true -- changes attack value,so i can detect it
			end
		elseif smth == false then -- same as true but reacts to false
			player.Character.Attacked.Value = false
			if player.Character.Attacked.ragdollatt.Value == true then --same
				player.Character.Attacked.ragdollatt.Value = false -- turns off plr ragdolling so plr's attack will no longer ragdoll
			end
		end
	end)

	onlock.OnServerEvent:Connect(function(player, smth) --recieves event
		if smth == true then	
			player.Character.Block.Value = true -- changed block value inside plr to true
		else	
			player.Character.Block.Value = false -- changed block value inside plr to false
		end
	end)

	onparry.OnServerEvent:Connect(function(player, smth) -- function that detects parry event
		local stunTime = 0.55 -- time so parry to stun
		if smth == true then -- this smth means should script turn on Parry or no
			player.Character.Parry.Value = true -- turns on Parry val inside plr to make it easier to detect for me
		elseif smth == false then -- if not parry
			if player.Character.Parry.Value == true then -- double check if not parry
				print(player.Character.Parry.Value) -- just prints value of parry made it to check how it for debugging
				player.Character.Parry.Value = false -- sets val to false :/
			end
		else
		end
	end)


	zapaskaebat.OnServerEvent:Connect(function(player, smth) -- this function reacts on event that means "DASH"
		if smth == true then -- checks if value if true or false
			player.Character.Dodge.Value = true -- sets value inside plr to true to make it detectable for script 
			local ezsound = player.Character.Torso:FindFirstChild("dodges") -- finds sounds if he cant find then creates it
			if ezsound then
				ezsound:Play() -- playing sound if found
			else -- creates sound and plays it
				local sound = Instance.new("Sound")
				sound.Name = "dodges" -- changes sound name to prevent script making a lot of those sounds and just create and use one
				sound.Parent = player.Character.Torso
				sound.Volume = 1
				sound.RollOffMaxDistance = 75
				sound.RollOffMinDistance = 10
				sound.SoundId = "rbxassetid://6128977275"
				sound:Play()
			end
			local ezvf = player.Character.Torso:FindFirstChild("Flashstep") -- finds effect inside plr's body
			if ezvf then -- if found then enables it
				ezvf.Enabled = true
			else -- if no then creates it
				local coole = game.ServerStorage.other.Flashstep:Clone()
				coole.Parent = player.Character.Torso
				coole.Enabled = true
			end
		else -- checks if smth equals false and turns dash off
			local ezvf = player.Character.Torso:FindFirstChild("Flashstep") -- finding effect inside plr
			if ezvf then -- if found then enables it
				ezvf.Enabled = false
			else-- if no then creates it
				local coole = game.ServerStorage.other.Flashstep:Clone()
				coole.Parent = player.Character.Torso
				coole.Enabled = false
			end
			player.Character.Dodge.Value = false -- sets value inside plr to false so he wont dodge
			local dodgeui = player.Character:FindFirstChild("dodgeui")
			if dodgeui then -- finds cool visual if no then creates it
				dodgeui.BillboardGui.Stunned.Text = "Dodged" -- txt :/
				dodgeui.BillboardGui.Stunned.TextColor3 = Color3.new(0.666667, 1, 1) -- color
				dodgeui.BillboardGui.Stunned.Visible = false
			else -- creates gui on top of plr's head to make cool visual
				local dodgeui = game.ServerStorage.other.stun:Clone()
				local stunweld = game.ServerStorage.other.stunweld:Clone()
				dodgeui.Name = "dodgeui"
				dodgeui.Parent = player.Character
				dodgeui.Position =player.Character.Head.Position  + Vector3.new(0,2,0)
				stunweld.Parent = player.Character.Head
				stunweld.Part0 = player.Character.Head
				stunweld.Part1 = dodgeui
				dodgeui.BillboardGui.Stunned.Text = "Dodged"
				dodgeui.BillboardGui.Stunned.TextColor3 = Color3.new(0.666667, 1, 1)
				dodgeui.BillboardGui.Stunned.Visible = false
			end
		end
	end)




	onhitevent.OnServerEvent:Connect(function(player, hithum, dmg, knockback) -- bigges event that controls whole combat base on plr's values
		if player.Character.Stunned.Value == false and player.Character.Attacked.Value == true then -- this check prevents plr from attacking if he stunned
			if hithum.Parent.Parry.Value == true then -- checks if HITHUM( person's humanoid that you hit) parry or no
				print("parried") -- prints for debugging
				for _, plr in pairs(game.Players:GetPlayers()) do -- plays parry effect for all plrs in game
					PlayParryEffect:FireClient(plr, hithum.Parent.HumanoidRootPart.Position)
				end
				local parrydanime = hithum:LoadAnimation(parrydone) -- plays succesfull parry anim inside enemy's humanoid
				parrydanime:Play()
				local ezsound = hithum.Parent.Torso:FindFirstChild("ezSound") -- finds sound 
				if ezsound then -- if found then plays it
					ezsound:Play()
				else -- else creates it
					local sound = Instance.new("Sound")
					sound.Name = "ezSound"
					sound.Parent = hithum.Parent.Torso
					sound.Volume = 1
					sound.RollOffMaxDistance = 75
					sound.RollOffMinDistance = 10
					sound.SoundId = "rbxassetid://120335056243870"
					sound:Play()
				end
				if hithum.Parent.Name == "PArryRig" then -- made this part for Parrying dummy to prevent it from disabling parry
					--there nothing 
				else -- this part is for plrs
					hithum.Parent.Parry.Value = false -- turns off enemy parry val cuz he parried already
					print("kent parried parry turned off to prevent stun") -- debug print for me to understand what works and what no
					for _, plr in pairs(game.Players:GetPlayers()) do -- finds all plrs in game and plays effect for them
						PlayParryEffect:FireClient(plr, hithum.Parent.HumanoidRootPart.Position)
					end
					local parrydanime = hithum:LoadAnimation(parrydone)-- playing succesfull parry anim
					parrydanime:Play()
				end
				player.Character.Stunned.Value = true -- sets stund val inside player to prevent it from dmging or parry 
				player.Character.Stunned.Value1.Value = 1.85 -- changes for how long plr is stunned
				local stunui = player.Character:FindFirstChild("stun") -- finds stun ui
				if stunui then -- if foubnd then makes it vivisble
					stunui.BillboardGui.Stunned.Visible = true
				else -- else creates it
					local stunui = game.ServerStorage.other.stun:Clone() -- just taking block from server storage and putting it inside plr
					local stunweld = game.ServerStorage.other.stunweld:Clone()
					stunui.Parent = player.Character
					stunui.Position =player.Character.Head.Position  + Vector3.new(0,2,0)
					stunweld.Parent = player.Character.Head -- welding it to plr's head
					stunweld.Part0 = player.Character.Head
					stunweld.Part1 = stunui
					stunui.BillboardGui.Stunned.Visible = true -- enabling it
				end
				local savedspeed -- made this to save plr's speed so i can give him it back after stun
				local animator = player.Character.Humanoid:WaitForChild("Animator") -- find plr's animator
				if player.Character.Humanoid.WalkSpeed == 5 and player.Character.Stunned.Value == true then -- double check to prevent bugs if plr's speed already decresed then we do nothing
				else -- else we saving his speed
					savedspeed = player.Character.Humanoid.WalkSpeed
				end
				player.Character.Humanoid.WalkSpeed = 5 -- changing speed to 5 to slow down a plr to make visibility of his stun
				local parryfailanime = animator:LoadAnimation(parryfailanim)
				parryfailanime:Play() -- loading and playing anim
				player.Character.Humanoid.AutoRotate = false -- disabling plr rotating so he cant rotate w mouse
				task.delay(1.85, function() -- delaying task for 1.85 seconds cuz its our's stun time, i could write there stuntime but why not lol 
					if parryfailanime.IsPlaying then -- checks if anim still playing if yes then stops it and gives plr his speed back also enables plr's character rotation
						parryfailanime:Stop()
						print(player.Name.." animation stopped")
						player.Character.Humanoid.WalkSpeed = savedspeed
						player.Character.Humanoid.AutoRotate = true
					end
				end)
			elseif hithum.Parent.Dodge.Value == true then -- this things checks if plr who got hit is doding or no
				print("dodged") -- print for debugg
				local ezsound = hithum.Parent.Torso:FindFirstChild("dodges") -- finds dodge sound
				if ezsound then
					ezsound:Play() -- if found then plays it
				else -- creates sound and puts it into plr
					local sound = Instance.new("Sound")
					sound.Name = "dodges"
					sound.Parent = hithum.Parent.Torso
					sound.Volume = 1
					sound.RollOffMaxDistance = 75
					sound.RollOffMinDistance = 10
					sound.SoundId = "rbxassetid://6128977275"
					sound:Play()
				end
				local ezvf = hithum.Parent.Torso:FindFirstChild("Flashstep") -- finds effects of flashstep
				if ezvf then
					ezvf:Emit() --if found then emits it to make effect of dodge
				else -- else creates it
					local coole = game.ServerStorage.other.Flashstep:Clone()
					coole.Parent = hithum.Parent.Torso
					--	coolez.CFrame = Character.Torso.CFrame
					coole:Emit()
				end
				local dodgeui = hithum.Parent:FindFirstChild("dodgeui") -- checks if dodge ui was already made or no
				if dodgeui then -- if yes then enables it
					dodgeui.BillboardGui.Stunned.Visible = true
					dodgeui.Script.Enabled = true
					dodgeui.BillboardGui.Stunned.TextColor3 = Color3.new(0.666667, 1, 1)
				else -- esle creates it and weld inside plr
					local dodgeui = game.ServerStorage.other.stun:Clone()
					local stunweld = game.ServerStorage.other.stunweld:Clone()
					dodgeui.Name = "dodgeui"
					dodgeui.Parent = hithum.Parent
					dodgeui.Position =hithum.Parent.Head.Position  + Vector3.new(0,2,0)
					stunweld.Parent = hithum.Parent.Head
					stunweld.Part0 = hithum.Parent.Head
					stunweld.Part1 = dodgeui
					dodgeui.BillboardGui.Stunned.Visible = true
					dodgeui.BillboardGui.Stunned.Text = "Dodged"
					dodgeui.BillboardGui.Stunned.TextColor3 = Color3.new(0.666667, 1, 1)
					dodgeui.Script.Enabled = true
				end
			elseif hithum.Parent.Attacked.Value == true and hithum.Parent.Attacked.ragdollatt.Value == false and player.Character.Attacked.Value == true and player.Character.Attacked.ragdollatt.Value == false then -- this thing checks if plr and hithum is attacking and none of them have ragdollattack cuz ragdoll attack can not be clashed
				print(hithum.Parent.Name.." clashing w "..player.Name) -- print for debug
				for _, plr in pairs(game.Players:GetPlayers()) do -- plays parry effect
					PlayParryEffect:FireClient(plr, hithum.Parent.HumanoidRootPart.Position)
					PlayParryEffect:FireClient(plr, player.Character.HumanoidRootPart.Position)
				end
				------------------------------
				local parrydanime2 = player.Character.Humanoid:LoadAnimation(parrydone) -- plays parry anim for plr
				parrydanime2:Play()
				local ezsound2 = player.Character.Torso:FindFirstChild("ezSound") -- find parry sounbd
				if ezsound2 then -- if found then cool abnd play
					ezsound2:Play()
				else --  else creates it and puts inside plr
					local sound = Instance.new("Sound")
					sound.Name = "ezSound"
					sound.Parent = hithum.Parent.Torso
					sound.Volume = 1
					sound.RollOffMaxDistance = 75
					sound.RollOffMinDistance = 10
					sound.SoundId = "rbxassetid://120335056243870"
					sound:Play()
				end
				------------------------------	
				local parrydanime = hithum:LoadAnimation(parrydone) -- same for enemy(hithum)
				parrydanime:Play()
				local ezsound = hithum.Parent.Torso:FindFirstChild("ezSound") -- same for enemy(hithum)
				if ezsound then
					ezsound:Play() -- same for enemy(hithum)
				else -- same for enemy(hithum)
					local sound = Instance.new("Sound")
					sound.Name = "ezSound"
					sound.Parent = hithum.Parent.Torso
					sound.Volume = 1
					sound.RollOffMaxDistance = 75
					sound.RollOffMinDistance = 10
					sound.SoundId = "rbxassetid://120335056243870"
					sound:Play()
				end
				---------------------------	
				hithum.Parent.Stunned.Value = true -- enables stun for hithum
				hithum.Parent.Stunned.Value1.Value = 0.5 -- sets stuntime for hithum
				player.Character.Stunned.Value = true-- enables stun for plr
				player.Character.Stunned.Value1.Value = 0.5 -- sets stuntime for plr
				--------------------------------------------------------------
				local stunui = player.Character:FindFirstChild("stun") -- finds stun ui
				if stunui then -- if found tyhen makes it visible
					stunui.BillboardGui.Stunned.Visible = true
				else -- else creates it and welds to plr
					local stunui = game.ServerStorage.other.stun:Clone()
					local stunweld = game.ServerStorage.other.stunweld:Clone()
					stunui.Parent = player.Character
					stunui.Position =player.Character.Head.Position  + Vector3.new(0,2,0)
					stunweld.Parent = player.Character.Head
					stunweld.Part0 = player.Character.Head
					stunweld.Part1 = stunui
					stunui.BillboardGui.Stunned.Visible = true
				end
				local savedspeed -- saving plr speed as we did befoer
				local animator = player.Character.Humanoid:WaitForChild("Animator")
				if player.Character.Humanoid.WalkSpeed == 5 and player.Character.Stunned.Value == true then -- double check if plr speed if not 5 to prevent bugs w walkspeed
				else
					savedspeed = player.Character.Humanoid.WalkSpeed -- saves plr's walkspeed
				end
				player.Character.Humanoid.WalkSpeed = 5 -- sets walkspeed to 5 toi slow down
				------------------------------------------------------------------
				local enemystunui = hithum.Parent:FindFirstChild("stun") -- im tired of typing explanaton ((,, finds if enemy have stun ui welded to him or no
				if enemystunui then
					enemystunui.BillboardGui.Stunned.Visible = true -- if yes then makes it visibl;e
				else --  esle creates it and weld
					local enemystunui = game.ServerStorage.other.stun:Clone()
					local stunweld = game.ServerStorage.other.stunweld:Clone()
					enemystunui.Parent = hithum.Parent
					enemystunui.Position = hithum.Parent.Head.Position  + Vector3.new(0,2,0)
					stunweld.Parent = hithum.Parent.Head
					stunweld.Part0 = hithum.Parent.Head
					stunweld.Part1 = enemystunui
					enemystunui.BillboardGui.Stunned.Visible = true
				end
				local enemysavedspeed -- saving enemy speed as we did before w plr
				local animator = hithum:WaitForChild("Animator")
				if hithum.WalkSpeed == 5 and hithum.Parent.Stunned.Value == true then
				else
					enemysavedspeed = hithum.WalkSpeed --same thing as plr
				end
				hithum.WalkSpeed = 5--same thing as plr
				-----------------------------------------------------------------------------------	
				task.delay(0.5, function()
					print(player.Name.." and "..hithum.Parent.Name.." speed returned") -- debug print
					player.Character.Humanoid.WalkSpeed = savedspeed -- returns plr's saved speed
					hithum.WalkSpeed = enemysavedspeed    -- returns enemy's saved speed
				end)
			else -- final else to detect block and deal dmg
				--	player.Character.Attacked.Value = false
				if hithum.Parent.Block.Value == true then -- if script finds block value true then it reduces dmg and prevents stun
					hithum:TakeDamage(dmg/2) -- here is reduction
					print(hithum.Parent.Name.." Blocking")
				else -- dmg part
					if player.Character.Attacked.ragdollatt.Value == true then -- if plr got hit w radgoll attack then
						if knockback then -- if script recieved knockback val inside event
							local bv = Instance.new("BodyVelocity")
							bv.MaxForce = Vector3.new(100000, 100000, 100000) --pushes plr
							bv.P = math.huge
							bv.Velocity = knockback
							bv.Parent = hithum.Parent.HumanoidRootPart
							debris:AddItem(bv, 0.2)
						end
						RagdolHandler.Stun(hithum,1.35) -- sets ragdoll to 1.35 secs
					end
					hithum:TakeDamage(dmg) -- dealas dmg to hitted hum
					hithum.Parent.Stunned.Value = true -- sets hithum stun val to true to prevent him from attack or else blahg blah lbha aeladlkasdlaasdasfsdGDAFSGSDGDSV
					hithum.Parent.Stunned.Value1.Value = 1.35 -- sets enemy's ragdoll time
					local stunui = hithum.Parent:FindFirstChild("stun")
					if stunui then -- already wrote about it
						stunui.BillboardGui.Stunned.Visible = true
					else-- already wrote about it
						local stunui = game.ServerStorage.other.stun:Clone()
						local stunweld = game.ServerStorage.other.stunweld:Clone()
						stunui.Parent = hithum.Parent
						stunui.Position = hithum.Parent.Head.Position  + Vector3.new(0,2,0)
						stunweld.Parent = hithum.Parent.Head
						stunweld.Part0 = hithum.Parent.Head
						stunweld.Part1 = stunui
						stunui.BillboardGui.Stunned.Visible = true-- already wrote about it
					end
				end
				local animator = hithum:WaitForChild("Animator") -- finds hithum animator
				local anim = math.random(1,2) -- getting random number from 1 to 2 to check what anim should sript play
				local dmgtakeeee
				if anim == 1 then -- obviously
					dmgtakeeee = animator:LoadAnimation(dmgtake1) -- obviously
				else -- obviously
					dmgtakeeee = animator:LoadAnimation(dmgtake2) -- obviously
				end -- obviously
				dmgtakeeee:Play() -- plays dmg take sound
				local savedspeed
				if player.Character.Humanoid.WalkSpeed == 5 and player.Character.Stunned.Value == true then -- checks if plr speed is no 5
				else
					savedspeed = player.Character.Humanoid.WalkSpeed -- saves plr's speed
				end
				task.delay(1.35, function() --waiting......................................as fasdfgsdfhgasdf sacvchrstgfey4wtdcrssrfgety
					if dmgtakeeee.IsPlaying then -- if anim still playing then turn it off and give plr's speed back also enables rotate
						dmgtakeeee:Stop()
						print(player.Name.." animation stopped")
						player.Character.Humanoid.WalkSpeed = savedspeed
						player.Character.Humanoid.AutoRotate = true
					end
				end)
			end	
		end
	end)

	---that took time
