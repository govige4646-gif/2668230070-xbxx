--搬山术
local tbTable = GameMain:GetMod("MagicHelper");
local tbMagic = tbTable:GetMagic("Magic_BuildMine");

local _COSTLING = 0;
local _R = 5;
local tbMine = 
{
	{100,"RockBrown"},
	{100,"RockGray"},
	{100,"RockMarble"},
	{100,"RockJade"},
	{100,"RockCinnabar"},
	{100,"IronOre"},
	{100,"CopperOre"},
	{100,"SilverOre"},
	{100,"Darksteel"},
};


function tbMagic:Init()
end

function tbMagic:TargetCheck(k, t)	
	return true;
end
function tbMagic:EnableCheck(npc)
	return true;
end

function tbMagic:MagicEnter(IDs, IsThing)
	self.curIndex = 0;
	self.jump = 0;
	self.bind:EnterFlying();
	self.begin = IDs[0];
end


function tbMagic:MagicStep(dt, duration)--返回值  0继续 1成功并结束 -1失败并结束 duration:已持续时间
		if self.grids == nil then
		self.grids = GridMgr:GetAroundGrid(self.begin, _R, false);
	end
	self:SetProgress(self.curIndex/self.grids.Count);--UI上显示的进度
	self.jump = self.jump + dt;	
	if self.jump >= 0.4 then
		local key = self.grids[self.curIndex];
		if self:CreateMine(key) then
			self.bind:AddLing(-_COSTLING);
			self.jump = 0;
		end		
		self.curIndex = self.curIndex + 1;	
		if self.curIndex >= self.grids.Count or  self.bind.LingV < _COSTLING then
			return 1;
		end		
	end
	return 0;
end

function tbMagic:CreateMine(key)
	if Map:CheckGridWalkAble(key, false) == false then
		return false;
	end
	local g_emPlantKind = CS.XiaWorld.g_emPlantKind;
	local Things = Map.Things;
	local oldbuilding = Things:GetThingAtGrid(key, 4);
	if oldbuilding == nil then
		local oldplant = Things:GetThingAtGrid(key, 3);
		if oldplant ~= nil then
			if oldplant.def.Plant.Kind ~= g_emPlantKind.Mine then
				ThingMgr:RemoveThing(oldplant, false, false);
			else
				return false;
			end
		end
		local olditem = Things:GetThingAtGrid(key, 2);
		local index = Lib:CountRateTable(tbMine, 1);
		ThingMgr:AddPlantThing(key, tbMine[index][2],nil); 
		world:PlayEffect(34, key, 5);
		if olditem ~= nil then
			olditem:PickUp();
			Map:DropItem(olditem, key);
		end
		return true;
	end		
	return false;
end

function tbMagic:MagicLeave(success)
	self.grids = nil;
	self.bind:LeaveFlying();
end

function tbMagic:OnGetSaveData()
	return {
	Index = self.curIndex,
	Jump = self.jump
	};
end

function tbMagic:OnLoadData(tbData,IDs, IsThing)	
	self.begin = IDs[0];
	self.curIndex = tbData.Index or 0;
	self.jump = tbData.Jump or 0;	
end
