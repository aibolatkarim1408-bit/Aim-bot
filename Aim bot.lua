local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera

-------------------------------------------------------------------------
-- 🛠️ ТІЗІМДЕРДІ РЕТТЕУ ОРНЫ (Ойыншылардың аттарын "Аты" деп жазыңыз)
-------------------------------------------------------------------------

-- 🟢 АҚ ТІЗІМ (Whitelist): Аимбот ТЕК осы тізімдегі адамдарды ғана көздейді.
-- Егер бұл тізім бос болса {}, онда картадағы барлық адамды көздей береді.
local WHITELIST = {
	"ОйыншыАты1",
	"ОйыншыАты2"
}

-- 🔴 ҚАРА ТІЗІМ (Blacklist): Аимбот бұл адамдарды ЕШҚАШАН көздемейді (мысалы: достарыңыз).
local BLACKLIST = {
	"ДосыңыздыңАты1",
	"ДосыңыздыңАты2"
}

-------------------------------------------------------------------------

-- Тізімде аты бар-жоғын тексеретін көмекші функция
local function tableContains(tbl, value)
	for _, v in ipairs(tbl) do
		if v == value then
			return true
		end
	end
	return false
end

-- Ең жақын нысананы табу функциясы
local function getClosestTarget()
	local closestTarget = nil
	local shortestDistance = math.huge
	local localCharacter = localPlayer.Character
	
	if not localCharacter or not localCharacter:FindFirstChild("HumanoidRootPart") then 
		return nil 
	end
	
	local localHRP = localCharacter.HumanoidRootPart

	-- Барлық объектілерді тексереміз
	for _, object in ipairs(workspace:GetDescendants()) do
		if object:IsA("Model") and object ~= localCharacter then
			local humanoid = object:FindFirstChildOfClass("Humanoid")
			local head = object:FindFirstChild("Head")
			
			if humanoid and humanoid.Health > 0 and head then
				local targetName = object.Name -- Нысананың (ойыншының) аты
				
				-- 1. Қара тізімді тексеру (Егер қара тізімде болса, аттап өтеді)
				if tableContains(BLACKLIST, targetName) then
					continue
				end
				
				-- 2. Ақ тізімді тексеру (Егер ақ тізім бос болмаса және нысана онда жоқ болса, аттап өтеді)
				if #WHITELIST > 0 and not tableContains(WHITELIST, targetName) then
					continue
				end
				
				local targetHRP = object:FindFirstChild("HumanoidRootPart")
				if targetHRP then
					-- Екі ортадағы қашықтықты есептеу
					local distance = (localHRP.Position - targetHRP.Position).Magnitude
					if distance < shortestDistance then
						shortestDistance = distance
						closestTarget = head
					end
				end
			end
		end
	end
	return closestTarget
end

-- Әр кадр сайын камераны нысанаға бұру
RunService.RenderStepped:Connect(function()
	local targetHead = getClosestTarget()
	if targetHead then
		camera.CFrame = CFrame.new(camera.CFrame.Position, targetHead.Position)
	end
end)
