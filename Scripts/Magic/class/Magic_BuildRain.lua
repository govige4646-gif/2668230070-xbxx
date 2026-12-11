--甘霖
local tbTable = GameMain:GetMod("MagicHelper");
local tbMagic = tbTable:GetMagic("Magic_BuildRain");


function tbMagic:Init()
	self.data = {};
end

function tbMagic:TargetCheck(k, t)	
	return true;
end
function tbMagic:EnableCheck(npc)
	return true;
end

function tbMagic:MagicEnter(IDs, IsThing)
	self.bind:EnterFlying();
	self.begin = IDs[0];
end

function tbMagic:MagicStep(dt, duration)--返回值  0继续 1成功并结束 -1失败并结束 duration:已持续时间
	if duration >= 4 and self.data.did ~= true then
		self.data.did = true;
		WorldLua:PlayEffect("Effect/System/RainPrefab", self.begin, 5);
		GridMgr:DoAroundKeyLua(self.begin, 4, 
		function(i, grid)
			if GridMgr:KeyVaild(grid) then
				Map.Spread:SetSpread(grid, "Fire", 0);
				local oldplant = Map.Things:GetThingAtGrid(grid, "Plant");
				if oldplant ~= nil then
					if oldplant.def.Plant.Kind ~= g_emPlantKind.Mine then
						oldplant:SetGrowEffectAddP(0.5, 2400);
					else
						return false;
					end
				end
				local npcs = Map.Things:GetNpcByKey(grid);
				if npcs ~= nil then
					for i = 0, npcs.Count-1, 1 do
						local npc = npcs[i];
						if npc ~= nil and npc.IsSleeping and npc.IsDeath == false and npc.CanDoAction then
							npc:CallWeakUp();
						end
					end
				end			
				
			end
			return true;
		end
		);
	end
	if duration >= 5 then 
		return 1;
	end
	return 0;
end


function tbMagic:MagicLeave(success)
	self.grids = nil;
	self.bind:LeaveFlying();
	local bds = ThingMgr:GetThingList(g_emThingType.Building, "Building_Jiaolong_Hanyu")
	if (bds == nil) then
		return
	end
	local c = bds.Count
	local toPos = self.bind.Pos
	for i=0,c-1 do
		local bd = bds[i]
		WorldLua:FlyLineEffect(bd.Pos, toPos, 0.3, nil, "#DB5CFF", nil, nil, "Effect/System/FlyLineBig");
		ThingMgr:RemoveThing(bd)
	end
end

function tbMagic:OnGetSaveData()
	return self.data;
end

function tbMagic:OnLoadData(tbData,IDs, IsThing)	
	self.begin = IDs[0];
	self.data = taData or {};
end
