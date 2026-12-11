-- 封印术
local tbTable = GameMain:GetMod("MagicHelper");
local tbMagic = tbTable:GetMagic("Magic_JY2Horse");


function tbMagic:Init()
end

function tbMagic:TargetCheck(k, t)
	local tLuaHelper = t.LuaHelper
	if (not t.IsEliteEnemy) then
		self:SetCheckMsg(XT("对昏迷弥留妖兽封灵复活否则复活招降斩执念，施法者元神期以上会强制分神并元气大伤"))
		return true
	end

	return true;
end

function tbMagic:MagicEnter(IDs, IsThing)
	self.TargetID = IDs[0]
	self.target = ThingMgr:FindThingByID(self.TargetID)
	self.tLuaHelper = self.target.LuaHelper
	self.IsDisciple = self.tLuaHelper:IsDisciple()
end

function tbMagic:MagicStep(dt, duration)--返回值  0继续 1成功并结束 -1失败并结束		
	self:SetProgress(duration/self.magic.Param1);
	if duration >= self.magic.Param1 then	
		return 1;	
	end
	return 0;
end

function tbMagic:MagicLeave(success)
			
	if success == true then
			local target = ThingMgr:FindThingByID(self.TargetID)
			if target ~= nil and self.target.IsEliteEnemy and (self.target:CheckHealthState(g_emNpcHealthState.Coma) or self.target.IsLingering) then--1目标不为空2目标是妖兽3目标是昏迷状态或者弥留状态
				local tLuaHelper = self.target.LuaHelper;--封印
				local toSmall = false;
				if (self.target.RaceDefName ~= "JYFrog") then
					toSmall =  WorldLua:RandomInt(1, 3) == 3;
				end;
				local scale = 2;
				local newthing = tLuaHelper:MakeHorseFromSelf(toSmall, scale);
				local format = XT("天苍%s年第%s天，%s将%s%s%s封印，化为灵契。");
				local leveltxt = GameDefine.GetGongStageLevelTxt(self.target.PropertyMgr.Practice.GongStateLevel, self.target.GongKind);
				local desc = string.format(format, GameDefine.GetDisplayYear(World.YearCount), World.YearDayCount + 1, self.bind:GetName(), leveltxt, self.target.Race.DisplayName, self.target:GetName());
				newthing:SetDesc(desc);
				WorldLua:PlayEffect(90016, self.target.Key, 3);
				
				target:Resurrection();--还魂
				target:AddMood("BeResurrection");
				WorldLua:PlayEffect("Effect/A/Prefabs/Projectiles/Light/LightImpactNormal", target.Pos, 5);
				
				self.bind.LuaHelper:DivideGodSoul(false,5);--分神
			else
				if World.GameMode ~= CS.XiaWorld.g_emGameMode.Fight then--在门派时
					if self.target:CheckSpecialFlag(g_emNpcSpecailFlag.FALG_LINGXIZHOU) > 0 then
						target:Resurrection();--还魂
						target:AddMood("BeResurrection");
						WorldLua:PlayEffect("Effect/A/Prefabs/Projectiles/Light/LightImpactNormal", target.Pos, 5);
				
						self.bind.LuaHelper:DivideGodSoul(true,5);--分神
						self.target.LuaHelper:DivideGodSoul(false,5);--分神
						self.target.LuaHelper:ModifierProperty("MaxAge",100);
					
						self.target:SetSpecialFlag(g_emNpcSpecailFlag.FLAG_SEE_UNKNOW_AUCTION, 1)--火眼金睛
			
						local index = target.PropertyMgr.Practice:GetRandomObsessionMindCanLook();--斩念		
						target.PropertyMgr.Practice:UpGradeObsessionMind(index);
						WorldLua:PlayEffect("Effect/A/Prefabs/Projectiles/Light/LightImpactNormal", target.Pos, 5);
					else
						target:Resurrection();--还魂
						target:AddMood("BeResurrection");
						WorldLua:PlayEffect("Effect/A/Prefabs/Projectiles/Light/LightImpactNormal", target.Pos, 5);
				
						self.bind.LuaHelper:DivideGodSoul(true,5);--分神
						self.target.LuaHelper:DivideGodSoul(false,5);--分神
						self.target.LuaHelper:ModifierProperty("MaxAge",100);
						
						self.tLuaHelper:SetCamp(g_emFightCamp.Player, true);
						self.tLuaHelper:AddGongBySense();--归属感
						target:AddMood("BaseExpect2");
						self.target:SetSpecialFlag(g_emNpcSpecailFlag.FALG_LINGXIZHOU, 1)
						
						
						self.target:SetSpecialFlag(g_emNpcSpecailFlag.FLAG_SEE_UNKNOW_AUCTION, 1)--火眼金睛
			
						local index = target.PropertyMgr.Practice:GetRandomObsessionMindCanLook();--斩念		
						target.PropertyMgr.Practice:UpGradeObsessionMind(index);
						WorldLua:PlayEffect("Effect/A/Prefabs/Projectiles/Light/LightImpactNormal", target.Pos, 5);
					end
				else
					target:Resurrection();--还魂
					self.tLuaHelper:SetCamp(g_emFightCamp.Player, true);--, true直接设置成玩家会傻掉None中立、Player玩家、Friend友军、Enemy敌人
					target:AddMood("BaseExpect2");
					WorldLua:PlayEffect("Effect/A/Prefabs/Projectiles/Light/LightImpactNormal", target.Pos, 5);
				end
			end
	end

	self.TargetID = nil
	self.target = nil
	self.IsDisciple = nil
	self.tLuaHelper = nil
end


function tbMagic:OnGetSaveData()
	return {IsDisciple = self.IsDisciple};	
end

function tbMagic:OnLoadData(tbData,IDs, IsThing)	
	self.TargetID = IDs[0]
	self.target = CS.XiaWorld.ThingMgr.Instance:FindThingByID(self.TargetID)
	self.tLuaHelper = self.target.LuaHelper
	self.IsDisciple = tbData.IsDisciple
end
