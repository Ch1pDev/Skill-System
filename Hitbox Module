--// SERVICES
local DebrisService = game:GetService("Debris")

--// TYPES
export type HitboxData = {
	Size : Vector3,
	CFrame : CFrame,
	Movable : boolean,
	AttachData: {
		Part0 : Part?,
		C0 : CFrame,
		C1 : CFrame,
		AttachType : "Motor6D" | "Weld" | "WeldConstraint",
	},
	Filter: {Model?},
	DestroyTimer : number,
	TouchOnePlayer : boolean,
}

--// MAIN
local Hitbox = {}
Hitbox.Visualizer = false

local function AssignConnection(HitboxPart: Part, HitboxData: HitboxData, callback: () -> any?) : Model? | {Model?} --TouchOnePlayer hitbox works for finishers too
	if HitboxData.Movable then
		local HasHit = {} :: {Model?}
		local HitTarget = nil :: Model? or nil
		local TouchedConnection: RBXScriptConnection = nil
		
		TouchedConnection = HitboxPart.Touched:Connect(function(hit: BasePart?) --Connection will automatically disconnect when the hitbox is deleted
			local HitParent = hit.Parent
			if not HitParent:FindFirstChild("Humanoid") or HitParent.Humanoid.Health <= 0 or HasHit[HitParent] or HitParent:GetAttribute("LeaderboardNPC") then return end
			
			if HitboxData.TouchOnePlayer then --If the hitbox is designed to only touch one player.
				HitTarget = HitParent
				callback(HitParent)
				TouchedConnection:Disconnect()
			else
				HasHit[HitParent] = true
				callback(HitParent)
			end
		end)
		
		if not HitboxData.TouchOnePlayer then
			return HasHit --This is only if the hitbox is meant to touch multiple players
		else --If the hitbox is supposed to touch only one player then return that specific target
			return HitTarget
		end
		
	else
		local OverlapParams = OverlapParams.new()
		OverlapParams.FilterDescendantsInstances = HitboxData.Filter
		OverlapParams.FilterType = Enum.RaycastFilterType.Exclude

		local HasHit = {}
		local Targets = workspace:GetPartsInPart(HitboxPart, OverlapParams)
		
		if next(Targets) == nil then --if the hitbox didnt hit any player
			return nil
		end

		for _, target in Targets do
			local TargetParent = target.Parent
			if not TargetParent:FindFirstChild("Humanoid") or TargetParent.Humanoid.Health <= 0 or HasHit[TargetParent] or TargetParent:GetAttribute("LeaderboardNPC") then continue end
			HasHit[TargetParent] = TargetParent

			if HitboxData.TouchOnePlayer then --If the hitbox is designed to only touch one player.
				callback(TargetParent)
				return TargetParent
			else
				callback(TargetParent)
			end
		end
		
		if not HitboxData.TouchOnePlayer then
			return HasHit --This is only if the hitbox is meant to touch multiple players
		else --If the hitbox is supposed to touch only one player then return nil
			return nil
		end
	end
end

function Hitbox.CreatePlainHitbox(HitboxData: HitboxData)
	local hitbox = Instance.new("Part")
	hitbox.Size = HitboxData.Size
	hitbox.CanCollide = false
	hitbox.Anchored = if HitboxData.Movable and HitboxData.AttachData then false else true
	hitbox.Transparency = Hitbox.Visualizer and 0.7 or 1
	hitbox.Color = Color3.fromRGB(255, 0, 0)
	hitbox.Massless = true
	hitbox.CFrame = HitboxData.CFrame
	hitbox.Parent = workspace.Debris
	DebrisService:AddItem(hitbox, HitboxData.DestroyTimer)
	
	if HitboxData.AttachData then
		local AttachData = HitboxData.AttachData
		
		local Attach = Instance.new(AttachData.AttachType)
		Attach.Part0 = AttachData.Part0
		Attach.Part1 = hitbox
		Attach.C0 = AttachData.C0 or CFrame.new(0, 0, 0)
		Attach.C1 = AttachData.C1 or CFrame.new(0, 0, 0)
		Attach.Parent = AttachData.Part0
	end
	
	return hitbox
end

local function Finisher(Hitbox: Part?, HitboxData: HitboxData, Callback: () -> any?, FinisherCallback: () -> any) -- Finisher that touches multiple players.
	-- Make the params
	local OverlapParams = OverlapParams.new()
	OverlapParams.FilterDescendantsInstances = HitboxData.Filter
	OverlapParams.FilterType = Enum.RaycastFilterType.Exclude

	-- Get targets
	local HasHit = {}
	local HasHitTracker = {}
	local Targets = workspace:GetPartsInPart(Hitbox, OverlapParams)
	
	local FinisherHealthRequirement = 5
	local HasFoundFinisher = false

	-- Return nil if no target
	if next(Targets) == nil then
		return nil
	end

	-- Get all the targets and put them inside the list
	for _, target in Targets do
		local TargetCharacter = target.Parent

		if not TargetCharacter:FindFirstChild("Humanoid") or TargetCharacter.Humanoid.Health <= 0 or HasHitTracker[TargetCharacter] then continue end
		HasHit[#HasHit + 1] = {TargetCharacter, TargetCharacter.Humanoid.Health} --Creates a table with the target and the target's humanoid health
		HasHitTracker[TargetCharacter] = true
	end
	
	-- Sort the table according to Lowest Health -> Highets Health
	table.sort(HasHit, function(a, b)
		return a[2] < b[2] --[2] indicates to the health of the target as shown above
	end)
	
	-- Loop through the HasHit table
	for _, TargetData in ipairs(HasHit) do
		
		-- If it hasn't found a finisher yet
		if not HasFoundFinisher then
			-- Check if the target meets the health requirement for the finisher which is less than 5 HP
			if TargetData[2] <= FinisherHealthRequirement then
				
				-- Use the finisher callback here
				FinisherCallback(TargetData[1])
				HasFoundFinisher = true -- This makes it so the finisher is only valid for ONE PERSON ONLY!!!
				continue -- Continue the loop so other players can still get damaged 
			end
		end
		Callback(TargetData[1])
	end
end


--// FUNCTIONS (Shared)
function Hitbox.Create(HitboxData: HitboxData, callback: () -> any?) --Essentially creates a hitbox and assigns a hit connection to it
	local hitbox = Hitbox.CreatePlainHitbox(HitboxData)
	return AssignConnection(hitbox, HitboxData, callback)
end

function Hitbox.CreateFinisher(HitboxData: HitboxData, Callback: () -> any?, FinisherCallback: () -> any) --Essentially creates a hitbox and assigns a hit/finisher connection to it
	local hitbox = Hitbox.CreatePlainHitbox(HitboxData)
	return Finisher(hitbox, HitboxData, Callback, FinisherCallback)
end

return Hitbox
