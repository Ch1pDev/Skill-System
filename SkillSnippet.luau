elseif event == "Torture" then
		if tick() - debounces[player.UserId]["Katana"]["Torture"] >= GetCooldown("Katana", "Torture") then
			debounces[player.UserId]["Katana"]["Torture"] = tick() -- Reset the cooldown
			local Cooldown = GetCooldown("Katana", "Torture") -- Get the cooldown

			local Target = HitboxModule.Create({ --Creates a hitbox that Assigns a hit connection tied to a callback function in this script
				Size = Vector3.new(5, 5, 5),
				CFrame = data.CFrame,
				Movable = false,
				AttachData = nil,
				Filter = {character},
				DestroyTimer = 0.2,
				TouchOnePlayer = true
			}, function(Target)
				if ServerFunctions.InitiateCounterCheck(character, Target, player, game.Players:GetPlayerFromCharacter(Target), debounces) then  --If the player gets countered
					State.SetState(player.Character, "InAction", false)
					ManualCooldown:FireClient(player, "Katana", "Barrage End")

					task.delay(Cooldown, function()
						StateManager.SetState(player, "Katana", "Torture", false)
					end)
					return
				end
				
				-- Uses AlignPosition and AlignOrientation for the grabbing of 2 characters
				Grab.Grab(
					{
						User = player.Character,
						Target = Target,
						SkillName = "Torture",
						Ragdoll = true,
						RagdollTime = weaponData["Katana"]["Torture"]["Ragdoll"],
						DisableAutoRotate = false,
					}
				)
				
				katanaRemote:FireAllClients("Torture", {User = player.Character, Target = Target}) --Visual purposes on all clients
				ServerFunctions.AddUltimateValue(character, Target, "Katana", "Torture") -- Adds ultimate bar for the caster if it lands
				Target.Humanoid:TakeDamage(weaponData["Katana"]["Torture"]["Damage"]) -- Gets the damage from helper module and damages the target
				
				task.spawn(function()
					task.wait(1.1)
					
					for i = 1, 7 do
						ServerFunctions.AddUltimateValue(character, Target, "Katana", "Torture")
						Target.Humanoid:TakeDamage(weaponData["Katana"]["Torture"]["Damage"])
						task.wait(0.15)
					end
				end)
				
				--Delays 3 seconds cause the skill lasts 3 seconds
				task.delay(3, function()
					State.SetState(player.Character, "InAction", false)
					ManualCooldown:FireClient(player, "Katana", "Barrage End")

					task.delay(16, function()
						StateManager.SetState(player, "Katana", "Torture", false) -- Basically a state machine for skills specifically
					end)
				end)
			end)
			
			--If there isn't a target, Reset InAction state, Handles Cooldown (Client Sided), Resets Grip of katana (Client Sided as well)
			if not Target then
				State.SetState(player.Character, "InAction", false)
				katanaRemote:FireClient(player, "ResetGrip", {Character = character, Active = false})
				ManualCooldown:FireClient(player, "Katana", "Barrage End")
				
				task.delay(Cooldown, function()
					StateManager.SetState(player, "Katana", "Torture", false) -- Basically a state machine for skills specifically
				end)
			end
		end
