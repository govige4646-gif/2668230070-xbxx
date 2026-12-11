print("this is XBxx")
local XBxx = GameMain:GetMod("XBxx");
local ShowTradePrice = nil--交易价格是否载入
local GlobleDataMgr = CS.XiaWorld.GlobleDataMgr.Instance--快速画符

function XBxx:OnBeforeInit()
			--开门秘闻
		local things = CS.XiaWorld.ThingMgr.Instance:GetDef(CS.XiaWorld.g_emThingType.Building,"Door_WanYao").StoryBnts;
		local flag = nil;
		local bnt = CS.XiaWorld.MenuData()
			bnt.Name = "入门"
			bnt.Desc = "开发身体密藏"
			bnt.Story = "Story_YiJieLieFeng2"
			bnt.Cost = "3"
			bnt.Icon = "res/Sprs/ui/icon_baishi01"
			bnt.Appoint = "3"
			local count = things.Count
				flag = 0;
			for i = 0 , count - 1 , 1 do
				if things[i].Name == "入门" then
					flag = 1;
				end
			end
			if flag == 0 then
				things:Add(bnt)
			end
	--双喜
	local bnt = CS.XiaWorld.MenuData()
		bnt.Name = "临门"
		bnt.Desc = "尝试和这位道友进行交流"
		bnt.Story = "Story_YiJieLieFeng3"
		bnt.Cost = "3"
		bnt.Icon = "res/Sprs/ui/icon_hand"
		bnt.Appoint = "3"
		if CS.XiaWorld.ThingMgr.Instance:GetDef(CS.XiaWorld.g_emThingType.Npc,"NpcBase").StoryBnts == nil then
			CS.XiaWorld.ThingMgr.Instance:GetDef(CS.XiaWorld.g_emThingType.Npc,"NpcBase").StoryBnts = {}
			CS.XiaWorld.ThingMgr.Instance:GetDef(CS.XiaWorld.g_emThingType.Npc,"NpcBase").StoryBnts:Add(bnt)
		else
			local count = CS.XiaWorld.ThingMgr.Instance:GetDef(CS.XiaWorld.g_emThingType.Npc,"NpcBase").StoryBnts.Count
				flag = 0;
			for i = 0 , count - 1 , 1 do
				if CS.XiaWorld.ThingMgr.Instance:GetDef(CS.XiaWorld.g_emThingType.Npc,"NpcBase").StoryBnts[i].Name == "临门" then
					flag = 1;
				end
			end
			if flag == 0 then
				CS.XiaWorld.ThingMgr.Instance:GetDef(CS.XiaWorld.g_emThingType.Npc,"NpcBase").StoryBnts:Add(bnt)
			end
		end
	--交易价格
	if ShowTradePrice == nil then
		local mod = CS.ModsMgr.Instance:FindMod("XBxx", "", true);
		local assembly = CS.System.Reflection.Assembly.LoadFrom(mod.Path .. "\\Library\\ShowTradePrice.dll")
		local type = assembly:GetType("PracticeAssister.ShowTradePrice")
			ShowTradePrice = CS.System.Activator.CreateInstance(type)
	end

end

function XBxx:OnEnter()
--藏经阁建筑上限
	xlua.private_accessible(CS.CangJingGeMgr)
	CS.CangJingGeMgr.Instance.BOOK_SHELF_MEMORY = 10000
	CS.CangJingGeMgr.Instance:ResetBookSelf()

--快速画符
	local data = PracticeMgr.m_mapSpellDefs;
	local count = 0;
	local newvalue = 105;
	for k, v in pairs(data) do
		local s , cv = GlobleDataMgr.FuSaves:TryGetValue(k)
		if s and cv > newvalue then
			GlobleDataMgr.FuSaves:Remove(k)
		end
		GlobleDataMgr:SaveFuValue(k,newvalue);	
		local spelldef = PracticeMgr:GetSpellDef(k)
		local spellname = spelldef.DisplayName;
		print(spellname , " 快速画符品质已修改为：" , newvalue);
		count = count + 1;
	end
	--快速画符

	CS.XiaWorld.World.Instance.map:SetNoFog();--直接进入游戏后开启迷雾驱散
	print("迷雾驱散成功");
	--门派人数（可按需要在这里开启）
	--CS.XiaWorld.GameDefine.SchoolMaxNpc = {36,36,72,180};
	--print("门派最大人数修改为: 180 ");
	--CS.XiaWorld.GameDefine.SchoolMaxDNpc = {36,36,72,180};
	--print("门派最大人数修改为: 180");
	--震慑
	self.mod_enable = true;
	local Event = GameMain:GetMod("_Event");
	Event:RegisterEvent(g_emEvent.SelectNpc,  
	function(evt, item, objs) 
		if item ~= self.last_item then
			self.last_item = item
			self:AddBtn2Npcs(evt, item, objs); 
		end
	end, "Goodbye");
	--灵幽淬判断物品
	Event:RegisterEvent(g_emEvent.SelectItem,  
	function(evt, item, objs) 
		if item ~= self.last_item then
			self.last_item = item
			self:AddBtn2Item(evt, item, objs); 
		end
	end, "灵幽淬");--灵幽淬判断物品

	if World.GameMode == CS.XiaWorld.g_emGameMode.Fight then
		self.mod_enable = false;
	end
	print("灵幽淬+信门已激活");
	--交易价格
	if ShowTradePrice ~= nil then ShowTradePrice:Enter(); end

end

function XBxx:OnInit()
	--交易价格
	if ShowTradePrice ~= nil then ShowTradePrice:Init(); end
	
	xlua.private_accessible(CS.Wnd_World)--心仪之物
	xlua.private_accessible(CS.Wnd_JianghuTalk)

	XBxx.tbFertilityColor = {}
	XBxx.tbFertilityColor[XT("土壤肥沃")] = "#FF9100"
	XBxx.tbFertilityColor[XT("土壤丰饶")] = "#C80001"
	XBxx.tbFertilityColor[XT("土壤良质")] = "#1E90FF"
	XBxx.tbFertilityColor[XT("土壤贫瘠")] = "#00FF00"

	local tbEventMod = GameMain:GetMod("_Event")
	tbEventMod:RegisterEvent(g_emEvent.WindowEvent, self.OnWindowEvent, self)
	print("初始化信门按键");
end

--信门
function XBxx:OnLeave()
	print("信门已关闭");
end
function XBxx:AddBtn2Npcs(evt, thing, objs)
	print(thing);
	if not self.mod_enable then
		return;
	end
	if thing ~= nil and thing.ThingType == g_emThingType.Npc then--if thing.GongKind == g_emGongKind.Body then体修功法end
	-- and thing.IsVistor观察者 IsMortal凡人 IsBrokenNeck突破 IsWalkTrader行商 IsAlive活物 IsAbsorbLing能从环境里吸收灵气 IsAlly盟友 IsBoss头目 IsBrPregnant被放逐 IsCorpse尸体 IsDeath死亡 IsDisciple内门弟子 IsEliteEnemy超凡敌人 IsFlying飞行 IsGrowthLingShou成长灵兽 IsHide隐身状态 IsInRemote历练中 IsLingering弥留 IsLingShou灵兽 IsMagicRank可释放神通 IsMiniFollower小跟班 IsMoving移动 IsOutsTypeNpc出去 IsPassiveAttacker被动攻击的npc，普通的动物 IsPuppet傀儡 IsRent租来的帮手 IsSleeping沉睡 IsSmartRace智能生物，可以有自主行为 IsWaiMen外门弟子 IsWarningAttacker是否是出现的时候需要在小地图上显示，在地图上显示模型 IsZombie僵尸
		thing:RemoveBtnData("信门");
		thing:AddBtnData(
			"信门", 
			"res/Sprs/ui/icon_hand", 
			"GameMain:GetMod('XBxx'):XBxxZS(bind)", 
			"命令此人跳一段《第三套全国中学生广播体操 舞动青春》", 
			nil
		);
		thing:RemoveBtnData("锁门");
		thing:AddBtnData(
			"锁门", 
			"res/Sprs/ui/icon_hand", 
			"GameMain:GetMod('XBxx'):FHSM(bind)", 
			"强大的封魂锁识，直接降伏各方妖孽", 
			nil
		);
	end

	if thing.GongKind == g_emGongKind.God then
		thing:RemoveBtnData("信门（神）");
		thing:RemoveBtnData("信门");
		thing:AddBtnData(
			"信门（神）", 
			"res/Sprs/ui/icon_hand", 
			"GameMain:GetMod('XBxx'):shenxiu(bind)", 
			"命令此人跳一段《第三套全国中学生广播体操 舞动青春》", 
			nil
		);
	end
end

function XBxx:FHSM(npc)

	npc:AddMood("BaseExpect2");--门派好感
	npc:AddModifier("Modifier_WaitLeave");--添加离开倒计时
	npc:SetCamp(CS.XiaWorld.Fight.g_emFightCamp.Player);
	npc.JobEngine:ClearJob();
	npc.JobEngine:ClearBehaviour();
	npc:InitBehaviour();--初始化行为
	npc:AddModifier("Modifier_Item_Dan_FabaoNumAdd");--法宝数量+1
	npc.PropertyMgr.Practice:BrokenNeck();--突破瓶颈
	-- npc:AddModifier("SysPracticeDie");--道基已毁
	npc:AddModifier("SysTool_QingLianShan_SiXiang");--天劫延迟
	-- npc:AddModifier("Modifier_Sys_SuppressGodCall");--天劫抵抗
	npc.PropertyMgr.Practice:AddMagic("Magic_MakeHorse");--封灵术
	npc.PropertyMgr.Practice:AddMagic("FengshuiItemOpen");--风水鉴定
	npc.PropertyMgr.Practice:AddMagic("PrayForSun");--驱云诀
	npc.PropertyMgr.Practice:AddMagic("LingStoneMake");--炼制灵石
	npc.PropertyMgr.Practice:AddMagic("LingCrystalMake");--炼制灵晶
	npc.PropertyMgr.Practice:AddMagic("BuildMine");--造山术
	npc.PropertyMgr.Practice:AddMagic("AbsorbGong_9_1");--天心正法
	npc.PropertyMgr.Practice:AddMagic("AbsorbGong_9_2");--天魔解体大法
	npc.PropertyMgr.Practice:AddMagic("AbsorbGong_9_3");--爆发之力
	npc.PropertyMgr.Practice:AddMagic("BuildLing");--山河
	npc.PropertyMgr.Practice:AddMagic("BuildLingWater");
	npc.PropertyMgr.Practice:AddMagic("BuildFertileSoil");
	npc.PropertyMgr.Practice:AddMagic("BuildSea");
	npc.PropertyMgr.Practice:AddMagic("BuildLand");
	npc.PropertyMgr.Practice:AddMagic("DianHua");--造化气息
	npc.PropertyMgr.Practice:AddMagic("Magic_Angry");--万象通心决
	npc.PropertyMgr.Practice:AddMagic("Magic_Happy");
	npc.PropertyMgr.Practice:AddMagic("Magic_Miss");
	npc.PropertyMgr.Practice:AddMagic("Magic_Afraid");
	npc.PropertyMgr.Practice:AddMagic("Magic_Worry");
	--npc.PropertyMgr.Practice:AddMagic("PlantGrowUp_Gong1");--天霖诀
	npc.PropertyMgr.Practice:AddMagic("PrayForZhenShuiJieJie_Gong1");--九阴真水
	--npc.PropertyMgr.Practice:AddMagic("FengshuiItemCreate");--风水凝练
	npc.PropertyMgr.Practice:AddMagic("PrayForBeiDouJianJie_Gong8");--北斗剑界
	--npc.PropertyMgr.Practice:AddMagic("LPlantGrowUp_Gong9");--万木回春
	npc.PropertyMgr.Practice:AddMagic("PrayForZhenHuoJieJie_Gong10");--九阳神火界
	npc.PropertyMgr.Practice:AddMagic("BuildRain");--甘霖术
	npc.PropertyMgr.Practice:AddMagic("RebornSelf");--玄牝重生法
	npc.PropertyMgr.Practice:AddMagic("MakeSoulCrystal");--凝珀诀
	npc.PropertyMgr.Practice:AddMagic("MakePuppet");--御灵术
	npc.PropertyMgr.Practice:AddMagic("SeachSoul");--搜魂大法
	npc.PropertyMgr.Practice:AddMagic("AbsorbLing_Aoe");--灵息诀
	npc.PropertyMgr.Practice:AddMagic("AbsorbLing_Thing");--托体同山诀
	npc.PropertyMgr.Practice:AddMagic("AbsorbLing_Item");--吸星掌
	npc.PropertyMgr.Practice:AddMagic("BuildBody");--再造术
	npc.PropertyMgr.Practice:AddMagic("RobBodyHigh");--阳神夺舍
	npc.PropertyMgr.Practice:AddMagic("Prophesy");--周天神算
	npc.PropertyMgr.Practice:AddMagic("Prophesy_MapStory");--大衍神算
	npc.PropertyMgr.Practice:AddMagic("PrayForRainstorm");--祈天经
	npc.PropertyMgr.Practice:AddMagic("PrayForFohn");
	npc.PropertyMgr.Practice:AddMagic("PrayForDustStorm");
	npc.PropertyMgr.Practice:AddMagic("PrayForMiasma");
	npc.PropertyMgr.Practice:AddMagic("PrayForLightningStorm");
	npc.PropertyMgr.Practice:AddMagic("Healing_Intelligence");--醍醐灌顶
	npc.PropertyMgr.Practice:AddMagic("Healing_Charisma");--再造形神
	npc.PropertyMgr.Practice:AddMagic("Healing_Perception");--开天眼
	npc.PropertyMgr.Practice:AddMagic("Linghunwenzhong");--神灵问踪
	npc.PropertyMgr.Practice:AddMagic("YouTongLing_Item");--神灵问踪
	npc.PropertyMgr.Practice:AddMagic("LingTongLing_Building");--神灵问踪
	npc.PropertyMgr.Practice:AddMagic("ZaoHuaSuTi");--造化塑体
	npc.FightBody:AddSkill("Ls_Fanshi");--反噬600-240DEBUFF
	npc.FightBody:AddSkill("Ls_Rongduan");--熔断600-240DEBUFF
	npc.FightBody:AddSkill("Ls_Confuse");--迷惑600-240DEBUFF
	npc.FightBody:AddSkill("Ls_SkillWater");--水雷大法40-240
	npc.FightBody:AddSkill("Ls_SkillWater5");--水雷大法120-480AOE
	npc.FightBody:AddSkill("Ls_Ci");--元磁神光100-400
	npc.FightBody:AddSkill("Ls_JinThunder");--庚金雷100-400
	npc.FightBody:AddZhenSkill("ZhenTempAura");--加热
	npc.FightBody:AddZhenSkill("ZhenModifyArea");--变大
	npc.FightBody:AddZhenSkill("ZhenShield");--开盾
	npc.FightBody:AddZhenSkill("TransLing");--灵气转移
	npc.FightBody:AddZhenSkill("Reducetability");--降低稳定度
	npc.FightBody:AddZhenSkill("RevealZhen");--暴露阵眼
	npc.FightBody:AddZhenSkill("FightSkill_Zhen_RevealZhen1");--衍化先天
	npc.FightBody:AddZhenSkill("FightSkill_Zhen_RevealZhen2");--北斗破妄
	npc.FightBody:AddZhenSkill("FightSkill_Zhen_ZhenShield1");--五峰御界
	npc.FightBody:AddZhenSkill("FightSkill_Zhen_ZhenShield2");--天地五方不灭界
	npc.FightBody:AddZhenSkill("FightSkill_Zhen_ZhenArea1");--先天木灵界
	npc.FightBody:AddZhenSkill("FightSkill_Zhen_ZhenArea2");--诸天六御清灵胜境
	npc.FightBody:AddZhenSkill("FightSkill_Zhen_JointJian1");--凤御神剑
	npc.FightBody:AddZhenSkill("FightSkill_Zhen_JointSkill1");--龙吟神咒
	npc.FightBody:AddZhenSkill("FightSkill_Zhen_Stability1");--龙魂神裂法
	npc.FightBody:AddZhenSkill("FightSkill_Zhen_Stability2");--涅槃
	npc.FightBody:AddZhenSkill("FightSkill_Zhen_ZhuXian");--诛仙

end
function XBxx:shenxiu(npc)

	npc.PropertyMgr.Practice:AddMagic("God_BeliveMe");--劝化
	npc.PropertyMgr.Practice:AddMagic("God_ProductUp1");--感召
	npc.PropertyMgr.Practice:AddMagic("God_ProductUp2");--应愿
	npc.PropertyMgr.Practice:AddMagic("God_ProductUp3");--尊法
	npc.PropertyMgr.Practice:AddMagic("God_Jingxin");--静心
	npc.PropertyMgr.Practice:AddMagic("God_DefuseZhinian");--涤心
	npc.PropertyMgr.Practice:AddMagic("God_GodLike");--神化
	npc.PropertyMgr.Practice:AddMagic("God_TongLing_Plant");--神恩
	npc.JobEngine:ClearJob();
	npc.JobEngine:ClearBehaviour();
	npc:InitBehaviour();--初始化行为
	npc:AddModifier("GodCityBuiling_ThunderDefend");--天劫衰减
	npc:AddModifier("GodPractice_Xinzhai");--心斋
	-- npc:ModifierProperty("GodPractice_GodPowerEffect_B",-10,0);--情绪减值
	-- npc:AddModifier("GodPractice_GodPowerEffect_B");--神性3档
	npc:AddModifier("Sys_ShenXiu_Magic_JingXin");--静心
	npc:RemoveModifier("SysPracticeDie");--移除道基已毁
end

function XBxx:XBxxZS(npc)

	--npc.Equip:UnEquipAll();--脱掉所有装备
	npc:RemoveModifier("SysVistorModifier");--移除访客时间
	npc:RemoveModifier("SysGodMonsterModifier");--移除降临型访客时间
	npc:RemoveModifier("Modifier_WaitLeave");--移除离开倒计时
	npc:RemoveModifier("LcForbidFabao");--移除反噬
	npc:RemoveModifier("LcForbidSkill");--移除熔断
	npc:RemoveModifier("LingShou_fanshi");--移除灵宠反噬
	npc:RemoveModifier("SysPracticeDie");--移除道基已毁
	npc:RemoveModifier("SysConcealmentRobModifier");--降低盗窃被发现几率BornComa
	npc:RemoveModifier("BornComa");--移除魂锁
	npc.JobEngine:ClearJob();
	npc.JobEngine:ClearBehaviour();
	npc:InitBehaviour();--初始化行为
		-- local Jing = npc.PropertyMgr.Practice.LogicStage					
		-- local FaBao = npc:GetProperty("NpcFight_FabaoPowerAddP")				
		-- local FaShu = npc:GetProperty("NpcFight_SpellPowerAddP")				
		-- local shield1 = npc:GetProperty("NpcFight_ShieldConversionRateAddP") 	
		-- local shield2 = npc:GetProperty("NpcFight_ShieldConversionRate")		
		-- local Jin = npc:GetProperty("NpcFight_ShieldConversionRate")			
		-- local Mu = npc:GetProperty("NpcFight_ShieldConversionRate")				
		-- local Shui = npc:GetProperty("NpcFight_ShieldConversionRate")			
		-- local Huo = npc:GetProperty("NpcFight_ShieldConversionRate")			
		-- local Tu = npc:GetProperty("NpcFight_ShieldConversionRate")				
		-- npc.PropertyMgr:SetPropertyOverwrite("NpcFight_FabaoPowerAddP",FaBao-(FaBao/2)*(1+Jing/20));
		-- npc.PropertyMgr:SetPropertyOverwrite("NpcFight_SpellPowerAddP",FaShu-(FaShu/2)*(1+Jing/20));
		-- npc.PropertyMgr:SetPropertyOverwrite("NpcFight_ShieldConversionRateAddP",shield1+(shield1/5)*(1+Jing/10));
		-- npc.PropertyMgr:SetPropertyOverwrite("NpcFight_ShieldConversionRate",shield2+(shield2/5)*(1+Jing/10));
		-- npc.PropertyMgr:SetPropertyOverwrite("NpcFight_ShieldResistanceToJin",Jin+Jin*(1-Jing/10));
		-- npc.PropertyMgr:SetPropertyOverwrite("NpcFight_ShieldResistanceToMu",Mu+Mu*(1-Jing/10));
		-- npc.PropertyMgr:SetPropertyOverwrite("NpcFight_ShieldResistanceToShui",Shui+Shui*(1-Jing/10));
		-- npc.PropertyMgr:SetPropertyOverwrite("NpcFight_ShieldResistanceToHuo",Huo+Huo*(1-Jing/10));
		-- npc.PropertyMgr:SetPropertyOverwrite("NpcFight_ShieldResistanceToTu",Tu+Tu*(1-Jing/10));


end



--灵幽淬法宝天劫
function XBxx:AddBtn2Item(evt, thing, objs)
	print(thing);
	if not self.mod_enable then
		return;
	end
	if thing ~= nil and thing.ThingType == g_emThingType.Item then 
		--thing:RemoveBtnData("翻倍");
		--thing:AddBtnData(
		--	"翻倍", 
		--	"res/Sprs/ui/icon_flag", 
		--	"GameMain:GetMod('XBxx'):XBxxs(bind)", 
		--	"使物品的堆叠数量翻倍（超出堆叠上限的部分在读档后消失，可以重新翻倍一遍）", 
		--	nil
		--);
		thing:RemoveBtnData("幽淬");
		thing:AddBtnData(
			"幽淬", 
			"res/Sprs/ui/icon_hand", 
			"GameMain:GetMod('XBxx'):YouCuiItems(bind)", 
			"物品品质大于12阶时，品质一阶;物品品质大于12阶时，增加灵气9999点", 
			nil
		);
		thing:RemoveBtnData("灵淬");
		thing:AddBtnData(
			"灵淬", 
			"res/Sprs/ui/icon_hand", 
			"GameMain:GetMod('XBxx'):LingCuiItems(bind)", 
			"灵淬物品一次，必然成功", 
			nil
		);
		if thing.IsFaBao == true or thing.IsGrowthLingShou == true then
			thing:RemoveBtnData("天劫");
			thing:AddBtnData(
				"天劫", 
				"res/Sprs/ui/icon_hand", 
				"GameMain:GetMod('XBxx'):TianJie(bind)", 
				"让法宝获得三十六重天劫洗练", 
				nil
			);
		elseif thing.IsFabaoEmbryo == true then
			thing:RemoveBtnData("秘宝激活");
			thing:AddBtnData(
				"秘宝激活", 
				"res/Sprs/ui/icon_hand", 
				"GameMain:GetMod('XBxx'):mibaojihuo(bind)", 
				"让秘宝吸收太玄真炁直接激活", 
				nil
			);
		end
	end
end

--function XBxx:XBxxs(item)--堆叠翻倍
--	iCount = item.Count;
--	if iCount >= 1000 then	--存盘的时候会被修正，和物品的最大堆叠数量取min
--		return;
--	end
--	item:ChangeCount(iCount*2)CS.XiaWorld.FabaoEventMgr.SetMaxFabaoActive(self.target);
--end

function XBxx:YouCuiItems(item)
	lingcost = item.Rate*1;
	local lingvalue = item.LingV;
	if (item.Rate < 12) then
		if(lingvalue>lingcost)then
			item:SoulCrystalYouPowerUp(100)
			item:AddLing(-lingcost);
		elseif (lingvalue<lingcost) then
			item:AddLing(9999);
		end
	else
		if (lingvalue>100000) then
			item:AddLing(99999);
		else
			item:AddLing(99999);
		end
	end
	if (lingvalue>1000000000) then
		item:AddLing(9999999);
	end
end

function XBxx:LingCuiItems(item)
	item:SoulCrystalLingPowerUp(100)
end

function XBxx:FullLing(item)
	print(item.MaxLing)
	print(item.LingV)
	iLing = item.MaxLing - item.LingV;
	item:AddLing(iLing);
end

function XBxx:TianJie(item)
		item.Fabao:	AddGodCount(1);
end

function XBxx:mibaojihuo(item)
	local last = WorldLua:GetFlag(item, 1);
	local curday = WorldLua.DayCount;
	if last >= curday then
		WorldLua:ShowMsgBox(item:GetName().."今日的太玄真炁已被取走（请在游戏时间一天后重试）", "太玄真炁");
		return false;
	end
	WorldLua:SetFlag(item, 1, curday);	
	WorldLua:ShowMsgBox(item:GetName().."成功将太玄真炁吸入其中", "太玄真炁");
	CS.XiaWorld.FabaoEventMgr.SetMaxFabaoActive(item);
	return false;
end

--格子信息
function XBxx:OnRender(_)
	self:ShowGridInfo()
end

function XBxx:ShowGridInfo()

	if CS.UI_WorldLayer.Instance == nil then
		return
	end

	if GridMgr == nil then
		return
	end

	if CS.Wnd_GameMain.Instance.UIInfo == nil then
		return
	end

	if self.bHasResizeTextArea ~= true then
		CS.Wnd_GameMain.Instance.UIInfo.m_n32.UBBEnabled = true
		CS.Wnd_GameMain.Instance.UIInfo.m_n32:SetSize(230, 240)
		self.bHasResizeTextArea = true
	end

	local nCurMouseKey = CS.UI_WorldLayer.Instance.MouseGridKey
	if nCurMouseKey == self.nLastMouseKey and self.bForceUpdate ~= true then
		return
	end
	self.nLastMouseKey = nCurMouseKey
	self.bForceUpdate = nil

	if not GridMgr:KeyVaild(nCurMouseKey) then
		return
	end

	local fLing = Map:GetLing(nCurMouseKey)
	local fLingAddion = Map.Effect:GetEffect(nCurMouseKey, CS.XiaWorld.g_emMapEffectKind.LingAddion)
	local fLingAddionInFact = Map.Effect:GetEffect(nCurMouseKey, CS.XiaWorld.g_emMapEffectKind.LingAddion, 0, true)
	local fToMaxLingAddionTime = 0
	if fLingAddion ~= fLingAddionInFact then
		local MapEffectData = Map.Effect:GetEffectData(nCurMouseKey, CS.XiaWorld.g_emMapEffectKind.LingAddion)
		fToMaxLingAddionTime = MapEffectData.creattime + 3000 - TolSecond
		self.bForceUpdate = true
	end

	local strLingAddion = ""
	if fLingAddion == 0 then
		strLingAddion = "无"
	elseif fToMaxLingAddionTime == 0 then
		strLingAddion = string.format("%.2f[color=#00FF00](已达到理论值)[/color]", fLingAddionInFact)
	else
		strLingAddion = string.format("%.2f[color=#FF0000](%s后到%.2f)[/color]", fLingAddionInFact, self:GameTime2Str(fToMaxLingAddionTime), fLingAddion)
	end
	if CS.Wnd_GameMain.Instance.openFengshui then
		local EArray = Map:GetElement(nCurMouseKey)
		local EPArray = Map:GetElementProportion(nCurMouseKey)
		CS.Wnd_GameMain.Instance.UIInfo.m_n32.text = string.format("灵气:%.2f\n聚灵:%s\n[color=#FFEB68]金  %05.2f  %02.0f%%[/color]\n[color=#78C84E]木  %05.2f  %02.0f%%[/color]\n[color=#81C1F5]水  %05.2f  %02.0f%%[/color]\n[color=#DA494E]火  %05.2f  %02.0f%%[/color]\n[color=#986B39]土  %05.2f  %02.0f%%[/color]",
				fLing,
				strLingAddion,
				EArray[1], EPArray[1] * 100,
				EArray[2], EPArray[2] * 100,
				EArray[3], EPArray[3] * 100,
				EArray[4], EPArray[4] * 100,
				EArray[5], EPArray[5] * 100)
		return
	end

	local fTemperature = Map:GetTemperature(nCurMouseKey)
	local fFertility = Map:GetFertility(nCurMouseKey)
	local fBeauty = Map:GetBeauty(nCurMouseKey, true)
	local fLight = Map:GetLight(nCurMouseKey)
	local strTerrainName = Map.Terrain:GetTerrainName(nCurMouseKey, true)
	local TerrainDef = Map.Terrain:GetTerrain(nCurMouseKey)

	local nX = (nCurMouseKey - nCurMouseKey % Map.Size) / Map.Size + 1
	local nY = nCurMouseKey % Map.Size + 1
	local strMsg0 = Map.Terrain:GetTerrainName(nCurMouseKey, false)
	local strMsg1 = self:GetValueByMap(GameDefine.FertilityDesc, fFertility)
	local strMsg3 = self:GetValueByMap(GameDefine.TemperatureDesc, fTemperature)
	local strMsg2 = self:GetValueByMap(GameDefine.BeautyDesc, fBeauty)
	local strMsg4 = self:GetValueByMap(GameDefine.LightDesc, fLight)
	local strMsg5 = ""
	local strMsg6 = ""
	local strMsg7 = tostring(fTemperature)
	local strMsg8 = ""

	if AreaMgr:CheckArea(nCurMouseKey, "Room") ~= nil then
		strMsg5 = XT("(室)")
	end

	if TerrainDef.IsWater and Map.Snow:GetSnow(nCurMouseKey) >= 200 then
		strMsg8 = XT("(冰)")
	end

	if strTerrainName ~= nil and strTerrainName ~= "" then
		strMsg6 = string.format("(%s)", strTerrainName)
	end

	-- {0}{8}{6}\n{1}\n{2}\n{4}\n{3}{5}({7:f1}℃)
	CS.Wnd_GameMain.Instance.UIInfo.m_n32.text = string.format("灵气:%.2f\n聚灵:%s\n%s%s%s(%d, %d)\n%s[color=%s](%.2f)[/color]\n%s(%.2f)\n%s(%.2f)\n%s%s(%.1f℃)",
			fLing,
			strLingAddion,
			strMsg0, strMsg8, strMsg6, nX, nY,
			strMsg1, self.tbFertilityColor[strMsg1], fFertility,
			strMsg2, fBeauty,
			strMsg4, fLight,
			strMsg3, strMsg5, strMsg7)
end

function XBxx:OnWindowEvent(pThing, pObjs)
	local pWnd = pObjs[0]
	local iArg = pObjs[1]
	if pWnd == CS.Wnd_SchoolTrade.Instance and iArg == 1 then
		pWnd.UIInfo.m_itemvalue.visible = true
		pWnd.UIInfo.m_friendpontvalue.visible = true
		pWnd.UIInfo.m_friendpontvalue.y = pWnd.UIInfo.m_itemvalue.y - pWnd.UIInfo.m_friendpontvalue.actualHeight
	end
	
	if pWnd == CS.Wnd_World.Instance and iArg == 1 then--心仪之物
		self:OnWorldWndShow()
	end
	if pWnd == CS.Wnd_JianghuTalk.Instance then
		self:OnTalkWndShow()
	end
	
end

--------------------------------【【心仪之物
function XBxx:OnWorldWndShow()
	local listChild = CS.Wnd_World.Instance.bnts
	for k, v in pairs(listChild) do
		v.onClick:Add(function()
			self:KnowLeaderAllData(k)
		end)
	end
end

function XBxx:OnTalkWndShow()
	if self._bAddEvent4TalkWnd ~= true then
		self._bAddEvent4TalkWnd = true
		CS.Wnd_JianghuTalk.Instance.UIInfo.m_n89.onClick:Add(XBxx.KnowNpcAllDataWhenTalk)
	end
end

function XBxx:KnowLeaderAllData(strPlaceName)
	local pPlaceData = PlacesMgr:GetPlaceDef(strPlaceName)
	if pPlaceData == nil then
		return
	end
	local pLeader = CS.XiaWorld.TradeMgr.Instance.SchoolTrade:Get(pPlaceData.School).Leader
	if pLeader == nil then
		return
	end
	CS.XiaWorld.JianghuMgr.Instance:KnowNpcAllData(pLeader.lseed)
end

function XBxx.KnowNpcAllDataWhenTalk()
	local nSeed = CS.Wnd_JianghuTalk.Instance.targetseed
	CS.XiaWorld.JianghuMgr.Instance:KnowNpcAllData(nSeed)
	CS.XiaWorld.JianghuMgr.Instance:AddKnowNpcData(nSeed, CS.XiaWorld.g_emJHNpcDataType.None, 100)
end
-------------------------------心仪之物】】

function XBxx:GetValueByMap(tbMap, Key)
	local Value
	for k, v in pairs(tbMap) do
		if Key >= k then
			return v
		end
		Value = v
	end
	return Value
end

function XBxx:GetTooltipsWindow()
	return GameMain:GetMod("Windows"):GetWindow("ShowGridMoreInfo_TooltipsWindow")
end

-- 游戏的时间转成便于现实阅读的时间格式
function XBxx:GameTime2Str(fGameTime)
	if fGameTime > 600 then
		return string.format("%.2f天", fGameTime / 600)
	end
	local fReallyTime = fGameTime / 600 * 24 * 3600
	local nHour = math.modf(fReallyTime / 3600)
	local nMin = math.modf(fReallyTime % 3600 / 60)
	return string.format("%02d:%02d", nHour, nMin)
end

function XBxx:BindFertilityColor(strFertility)
	return string.format("[coolor=#%s]%s[color]", self.tbFertilityColor[strFertility], strFertility)
end






-------------------------------------------------------双喜

function XBxx:BiaoBaiPD()-----------------------给npc表白
	npc1 = ThingMgr:FindThingByID(story:GetBindThing().ID)
	npc2 = ThingMgr:FindThingByID(me.npcObj.ID)
	if npc1.Camp == npc2.Camp and npc1.Race.RaceType == npc2.Race.RaceType then
		if npc1.PropertyMgr.RelationData:IsRelationShipWith("Lover",npc2) or npc1.PropertyMgr.RelationData:IsRelationShipWith("Spouse",npc2) then--是恋人或夫妻就不执行表白
			return false;
		else
			return true;
		end
	end
	return false;
end

function XBxx:BiaoBai()-------------------------都是如狼似虎的成年人了，表白直接接受
	npc1 = ThingMgr:FindThingByID(story:GetBindThing().ID)
	npc2 = ThingMgr:FindThingByID(me.npcObj.ID)
	if npc1.Sex == npc2.Sex then
		npc1.PropertyMgr.RelationData:AddRelationShip(npc2,"Friend");
		me:AddMsg(""..npc1.Name.."爽快得答应了"..npc2.Name.."的结拜邀请，就在此时此刻"..npc1.Name.."与"..npc2.Name.."不求同年同月同日生，但求同年同月死！在此立下天道之誓！")
	else
		npc2.PropertyMgr.RelationData:AddRelationShip(npc1,"Lover");
		me:AddMsg(""..npc1.Name.."接受了"..npc2.Name.."的表白，他们成为了恋人！");
	end
end


------------------------------------------------行房许可
function XBxx:JiaoPeiPD()
	local nan = nil;
	local nv = nil;
	local id1 = me.npcObj.ID;
	local id2 = story:GetBindThing().ID;
	if me.npcObj.Sex ==CS.XiaWorld.g_emNpcSex.Male then
		nan = ThingMgr:FindThingByID(id1)
		nv = ThingMgr:FindThingByID(id2)
	else
		nan = ThingMgr:FindThingByID(id2)
		nv = ThingMgr:FindThingByID(id1)
	end
	if nan.Age >= 1 and nv.Age >= 1 then
		if nan.PropertyMgr.BodyData:PartIsBroken("Genitals") == false then
			XBxx:JiaoPei()
			nan:AddMood("Tool_PerfectWorld");--完美世界心情
			nan:AddMood("Magic1");--好心情
			nan:AddMood("BaseExpect2");--门派好感
			nv:AddMood("Dan_Happiness");--神仙快乐水
			nv:AddMood("Illusion1");--幻想世界心情
		else
			me:AddMsg("大哥...没有那根东西你怎么玩呀？");
		end
	else
		me:AddMsg("你个禽兽！未成年都不放过？！");
		me:AddMood("Illusion2");--可怕幻觉200
		me:AddMood("BeKick");--被驱逐100
		me:AddMood("BeSale");--被赠送100
		me:AddMood("DevilBlood");--魔念60
		me:AddMood("Iamdying");--寿元将尽40
		me:AddMood("Magic2");--巨大悲痛40
		me:AddMood("ZhenkongJie");--真空劫40
		me:AddMood("Temperature1");--极寒40
		me:AddMood("Temperature9");--炙热40
		me:AddMood("Pain1");--痛不欲生40
		me:AddMood("Consciousness1");--神志不清40
		me:AddMood("ClosedRoom");--出不去40
		GameUlt.TriggerEvent(30021, nil);
	end
end

function XBxx:JiaoPei()--------------------------行房现场
	world:SetRandomSeed()
	npc1 = story:GetBindThing();
	npc2 = me.npcObj;
	local nan = nil;
	local nv = nil;
	local value1 = 24;
	local value2 = 24;
	if npc1.Sex == CS.XiaWorld.g_emNpcSex.Male then--双方性别判断
		nan = npc1;
		nv = npc2;
	else
		nan = npc2;
		nv = npc1;
	end
	if npc1.Disciple == true then--双方修行进度怀孕赋值判断
		value1 = npc1.LuaHelper:GetGLevel() * 2 + 24
	end
	if npc2.Disciple == true then
		value2 = npc2.LuaHelper:GetGLevel() * 2 + 24
	end

	local random = npc1.LuaHelper:RandomInt(0,100)
	if nan.Race.RaceType == nv.Race.RaceType then
		if nan.Sex == nv.Sex then
			nan:AddMood("Dan_Happiness");
			nv:AddMood("Dan_Happiness");
			me:AddMsg("少儿不宜场面进行中...");
			me:AddMsg("两位虽然性别相同，但的确是真爱，他们享受了精神肉体上的愉悦。");
		elseif random >= (value1 + value2) then
			nan:AddMood("Dan_Happiness");--换成原版神仙快乐水
			nv:AddMood("Dan_Happiness");
			me:AddMsg("少儿不宜场面进行中...");
			me:AddMsg("一番翻云覆雨过后，双方都身心愉快！");
			XBxx:huaiyun();--怀孕命中
			else
			nan:AddMood("Dan_Happiness");
			nv:AddMood("Dan_Happiness");
			me:AddMsg("少儿不宜场面进行中...");
			me:AddMsg("一番翻云覆雨过后，双方都身心愉快！感觉天气变得更好了");
			world:BeginWeather("LingUpWave_Sp");--加个天气庆祝一下
			world:BeginWeather("ZuShiBiHu");
		end
	else
		me:AddMsg("￥%&@%差点拔不出来#￥@##*...&%#￥@￥");
		nan:AddMood("Illusion2");--可怕幻觉200
		nan:AddMood("BeKick");--被驱逐100
		nan:AddMood("BeSale");--被赠送100
		nan:AddMood("DevilBlood");--魔念60
		nan:AddMood("Iamdying");--寿元将尽40
		nan:AddMood("Magic2");--巨大悲痛40
		nan:AddMood("ZhenkongJie");--真空劫40
		nan:AddMood("Temperature1");--极寒40
		nan:AddMood("Temperature9");--炙热40
		nan:AddMood("Pain1");--痛不欲生40
		nan:AddMood("Consciousness1");--神志不清40
		nan:AddMood("ClosedRoom");--出不去40
		GameUlt.TriggerEvent(30021, nil);--强力杀手
	end
end

function XBxx:huaiyun()--直接生孩子
	if npc2.Sex == CS.XiaWorld.g_emNpcSex.Female then
		local mother = npc2.Name
		local father = npc1.Name
			npc1 = ThingMgr:FindThingByID(story:GetBindThing().ID);
			npc2 = ThingMgr:FindThingByID(me.npcObj.ID);
	else
		local mother = npc1.Name
		local father = npc2.Name
			npc2 = ThingMgr:FindThingByID(story:GetBindThing().ID);
			npc1 = ThingMgr:FindThingByID(me.npcObj.ID);
	end
	local father = npc1;
	local mother = npc2;
	local Fname = father.Name;
	local Mname = mother.Name;
	local sex = nil;
		PreName = father.PropertyMgr.PrefixName
	local npc = CS.XiaWorld.NpcRandomMechine.RandomNpc("Human");
	local FatherFeature = father.PropertyMgr.FeatureList[npc.LuaHelper:RandomInt(0,father.PropertyMgr.FeatureList.Count-1)].Name
	local MotherFeature = mother.PropertyMgr.FeatureList[npc.LuaHelper:RandomInt(0,mother.PropertyMgr.FeatureList.Count-1)].Name
		CS.XiaWorld.NpcMgr.Instance:AddNpc(npc,mother.Key,Map,CS.XiaWorld.Fight.g_emFightCamp.Player);
		npc.PropertyMgr.RelationData:AddRelationShip(mother, "Parent");
		npc.PropertyMgr.RelationData:AddRelationShip(father, "Parent");
		npc.PropertyMgr.Age = 1;
		npc:ChangeRank(CS.XiaWorld.g_emNpcRank.Worker);
		npc.PropertyMgr.BaseData:AddAddion(CS.XiaWorld.g_emNpcBasePropertyType.Charisma,(mother.LuaHelper:GetCharisma() + father.LuaHelper:GetCharisma())/2 - npc.PropertyMgr.Charisma +npc.LuaHelper:RandomInt(-2,2));
		npc.PropertyMgr.BaseData:AddAddion(CS.XiaWorld.g_emNpcBasePropertyType.Luck,(mother.LuaHelper:GetLuck() + father.LuaHelper:GetLuck())/2- npc.PropertyMgr.Luck +npc.LuaHelper:RandomInt(-2,2));
		npc.PropertyMgr.BaseData:AddAddion(CS.XiaWorld.g_emNpcBasePropertyType.Intelligence,(mother.LuaHelper:GetIntelligence() + father.LuaHelper:GetIntelligence())/2- npc.PropertyMgr.Intelligence +npc.LuaHelper:RandomInt(-2,2));
		npc.PropertyMgr.BaseData:AddAddion(CS.XiaWorld.g_emNpcBasePropertyType.Perception,(mother.LuaHelper:GetPerception() + father.LuaHelper:GetPerception())/2- npc.PropertyMgr.Perception +npc.LuaHelper:RandomInt(-2,2));
		npc.PropertyMgr.BaseData:AddAddion(CS.XiaWorld.g_emNpcBasePropertyType.Physique,(mother.LuaHelper:GetPhysique() + father.LuaHelper:GetPhysique())/2- npc.PropertyMgr.Physique +npc.LuaHelper:RandomInt(-2,2));
		npc.PropertyMgr:AddFeature(MotherFeature);
		npc.PropertyMgr:AddFeature(FatherFeature);
		npc.PropertyMgr:AddFeature("SonOfDestiny");--命运之子
		npc.PropertyMgr:AddFeature("LunHui_48");--受欢迎
		npc:AddModifier("Boss_Zhulong_OnlyYangDamage");--只有阳属性（火木）的法宝和技能才能造成全部伤害。土属性的法宝可以造成较少伤害。阴属性法宝造成的伤害会被吸收。
		npc:AddModifier("Boss_Zhulong_OnlyYingDamage");--只有阴属性（金水）的法宝和技能才能造成全部伤害。土属性的法宝可以造成较少伤害。阳属性法宝造成的伤害会被吸收。
		npc:AddModifier("Boss_Xiongfeng_taiyangzhiyan");--太阳之眼
		npc:AddModifier("Modifier_Sys_CangJingGe");--修行底蕴
		npc:AddModifier("Modifier_Guard_BaBuZhong_5");--术法御器护甲战斗1八部天龙

	if npc.Sex == CS.XiaWorld.g_emNpcSex.Female then
		npc.PropertyMgr:ChangeName(PreName,NpcMgr:GetRandomSuffixName("Human", CS.XiaWorld.g_emNpcSex.Female))
		npc.HairID = mother.HairID;
		sex = "女孩"
	else
		npc.PropertyMgr:ChangeName(PreName,NpcMgr:GetRandomSuffixName("Human", CS.XiaWorld.g_emNpcSex.Male))
		npc.HairID = father.HairID;
		sex = "男孩"
	end

	if  npc.view ~= nil then
		npc.view.needUpdateMod = true;
	end

	local Skill = npc.PropertyMgr.SkillData;
	local g_emNpcSkillType = CS.XiaWorld.g_emNpcSkillType;
	local YING = npc:GetName()
	local ffname = NpcMgr.FeatureMgr:GetDef(FatherFeature).DisplayName;
	local mfname = NpcMgr.FeatureMgr:GetDef(MotherFeature).DisplayName;
	local FGong = nil;
	local MGong = nil;
	local Cancel = "登仙路";
	local FDisplayName = nil;
	local MDisplayName = nil;

	if father.IsDisciple == true then
		FDisplayName = CS.XiaWorld.PracticeMgr.Instance:GetGongDef(father.LuaHelper:GetGongName()).DisplayName
		FGong = "父系传承【"..FDisplayName.."】"
	else
		FGong = "父系无传承功法"
	end

	if mother.IsDisciple == true then
		MDisplayName = CS.XiaWorld.PracticeMgr.Instance:GetGongDef(mother.LuaHelper:GetGongName()).DisplayName
		MGong = "母系继承【"..MDisplayName.."】"
	else
		MGong = "母系无传承功法"
	end

	world:ShowStoryBox("[size=14][color=#f44336]恭喜！出生的是个"..sex.."！\n该婴儿名为"..YING.."，其属性：\n继承了父亲["..father.Name.."]的【"..ffname.."】特性      \n继承了母亲["..mother.Name.."]的【"..mfname.."】特性[/color][/size][color=#b87333]\n【神识】"..npc.LuaHelper:GetPerception().."   【根骨】"..npc.LuaHelper:GetPhysique().."    【魅力】"..npc.LuaHelper:GetCharisma().."    【悟性】"..npc.LuaHelper:GetIntelligence().."   【机缘】"..npc.LuaHelper:GetLuck().."\n气感："..Skill:GetSkillLevel(g_emNpcSkillType.Qi).."   战斗："..Skill:GetSkillLevel(g_emNpcSkillType.Fight).."   社交："..Skill:GetSkillLevel(g_emNpcSkillType.SocialContact).."   岐黄："..Skill:GetSkillLevel(g_emNpcSkillType.Medicine).."   \n厨艺："..Skill:GetSkillLevel(g_emNpcSkillType.Cooking).."   筑工："..Skill:GetSkillLevel(g_emNpcSkillType.Building).."   农耕："..Skill:GetSkillLevel(g_emNpcSkillType.Farming).."   采矿："..Skill:GetSkillLevel(g_emNpcSkillType.Mining).."   \n雅艺："..Skill:GetSkillLevel(g_emNpcSkillType.Art).."   巧匠："..Skill:GetSkillLevel(g_emNpcSkillType.Manual).."   斗法："..Skill:GetSkillLevel(g_emNpcSkillType.DouFa).."   丹器："..Skill:GetSkillLevel(g_emNpcSkillType.DanQi).."   [/color]\n是让婴儿回归世俗还是登上仙路？请慎重选择！","婴儿出生",{FGong,MGong,"送回世俗",Cancel},
		function(key)
			if key == 0 then
				if father.IsDisciple == true then
					npc.PropertyMgr.Practice:Up2Disciple(father.LuaHelper:GetGongName())
					return ""..YING.."继承了父亲"..father.Name.."的功法——"..FDisplayName.."！"
				else
					return "父亲不是内门弟子，所以不能传承功法！"
				end
				GameUlt.TriggerEvent(1000, nil)
				GameUlt.TriggerEvent(1002, nil)
			end
			if key == 1 then
				if mother.IsDisciple == true then
					npc.PropertyMgr.Practice:Up2Disciple(mother.LuaHelper:GetGongName())
					return ""..YING.."继承了母亲"..mother.Name.."的功法——"..MDisplayName.."！"
				else
					return "母亲不是内门弟子，所以不能传承功法！"
				end
				GameUlt.TriggerEvent(1000, nil)
				GameUlt.TriggerEvent(1002, nil)
			end
			if key == 2 then
				ThingMgr:RemoveThing(npc);
				XBxx:ZhenXianDiRen();
				XBxx:ZhenXiantixiu();
				XBxx:ZhenXianshenxiu();
				GameUlt.TriggerEvent(30021, nil);--强力杀手
				return ""..YING.."因天资愚钝，不符合贵派入门要求而被门派强制勒令遗弃在门派之外的泥泞路段上，正待生死听天由命。恰在此时，路边几个神智不清的老乞丐竟突然如疯狗般冲过去把"..YING.."撕得粉碎，然后齐齐向着这里袭来了。"
			end
			if key == 3 then
				mother:AddSimpleActionCommand(6,"ksXL","祝贺");
				father:AddMemery(""..Fname.."非常地高兴，因为他成为了一个父亲！");
				mother:AddMemery(""..Mname.."非常地高兴，因为她成为了一个母亲！");
				return ""..YING.."哇哇大哭了起来，似在为自己得以登仙路而庆贺。"
			end
		end
	);
end

function XBxx:ZhenXianDiRen()
	npc = CS.XiaWorld.NpcRandomMechine.RandomNpc("Human");
	CS.XiaWorld.NpcMgr.Instance:AddNpc(npc,Map:RandomBronGrid(),Map,CS.XiaWorld.Fight.g_emFightCamp.Enemy);
	CS.XiaWorld.ThingMgr.Instance:EquptNpc(npc,12,CS.XiaWorld.g_emNpcRichLable.Richest);
	npc.PropertyMgr.Practice:ChangeGong("Gong_3_Jin");
	npc.PropertyMgr.Practice.GodCount = 999
	while(npc.LuaHelper:GetGLevel() ~= 12)
	do
			npc.PropertyMgr.Practice:AddPractice(7599999)
			npc.PropertyMgr.Practice:BrokenNeck();
		if npc.LuaHelper:GetGLevel() == 12 then
		while(npc.PropertyMgr.Practice.StageValue ~= npc.PropertyMgr.Practice.CurStage.Value)
			do
				npc.PropertyMgr.Practice:AddPractice(20000000)
				npc.PropertyMgr.Practice:BrokenNeck();
			end
		end
	end
	npc.PropertyMgr.Practice:MakeGold(1000000);
	npc.PropertyMgr.Practice:RandomTree();
	npc:AddLing(99999999);
	npc.FightBody.AutoNext = true;
	npc.FightBody.IsAttacker = true;
	npc.FightBody.AttackWait = 5;
	npc:AddModifier("Modifier_WaitLeave");--添加离开倒计时
	npc.EnemyType = CS.XiaWorld.Fight.g_emEnemyType.Attacker;
	npc:AddTitle("太一魔门余孽");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_BasePropertie");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_BaseFightPropertie");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_Ling");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_Shield");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_FabaoAtk");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_FabaoSpeed");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_FabaoLing");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_FabaoDisp");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_FabaoNum");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_FightSkillAtk");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_FightSkillCD");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_Comeback");
	npc.PropertyMgr:AddModifier("Modifier_NomalNpc_BasePropertie_God");
end

function XBxx:ZhenXiantixiu()
	npc = CS.XiaWorld.NpcRandomMechine.RandomNpc("Human");
	CS.XiaWorld.NpcMgr.Instance:AddNpc(npc,Map:RandomBronGrid(),Map,CS.XiaWorld.Fight.g_emFightCamp.Enemy);
	CS.XiaWorld.ThingMgr.Instance:EquptNpc(npc,12,CS.XiaWorld.g_emNpcRichLable.Richest);
	npc.PropertyMgr.Practice:ChangeGong("Body_Gong_5");
	npc.PropertyMgr.Practice.GodCount = 999
	npc.FightBody.AutoNext = true;
	npc.FightBody.IsAttacker = true;
	npc.FightBody.AttackWait = 5;
	npc.EnemyType = CS.XiaWorld.Fight.g_emEnemyType.Attacker;
	npc:AddTitle("太一魔门余孽");
	npc:AddModifier("Modifier_WaitLeave");--添加离开倒计时
	npc.PropertyMgr:AddModifier("Modifier_BodyPractice_Boss_BaseValue");
	npc.PropertyMgr:AddModifier("Modifier_BodyPractice_Boss_BaseFightValue");
	npc.PropertyMgr:AddModifier("Modifier_BodyPractice_Boss_Atk");
	npc.PropertyMgr:AddModifier("Modifier_BodyPractice_Boss_Def");
	npc.PropertyMgr:AddModifier("Modifier_BodyPractice_Boss_Dodge");
	npc.PropertyMgr:AddModifier("Modifier_BodyPractice_Boss_CatchFabao");
	npc.PropertyMgr:AddModifier("Modifier_BodyPractice_Boss_ArmorPenetration");
	npc.PropertyMgr:AddModifier("Modifier_BodyPractice_Boss_Strong");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_Comeback");
	npc.PropertyMgr:AddModifier("Modifier_BodyPractice_Glv12");
end

function XBxx:ZhenXianshenxiu()
	npc = CS.XiaWorld.NpcRandomMechine.RandomNpc("Human");
	CS.XiaWorld.NpcMgr.Instance:AddNpc(npc,Map:RandomBronGrid(),Map,CS.XiaWorld.Fight.g_emFightCamp.Enemy);
	CS.XiaWorld.ThingMgr.Instance:EquptNpc(npc,12,CS.XiaWorld.g_emNpcRichLable.Richest);
	npc.PropertyMgr.Practice:ChangeGong("God_Gong_3");
	npc.PropertyMgr.Practice.GodCount = 999
	while(npc.LuaHelper:GetGLevel() ~= 12)
	do
			npc.PropertyMgr.Practice:AddPractice(499999)
			npc.PropertyMgr.Practice:BrokenNeck();
		if npc.LuaHelper:GetGLevel() == 12 then
		while(npc.PropertyMgr.Practice.StageValue ~= npc.PropertyMgr.Practice.CurStage.Value)
			do
				npc.PropertyMgr.Practice:AddPractice(20000000)
				npc.PropertyMgr.Practice:BrokenNeck();
			end
		end
	end

	npc.FightBody.AutoNext = true;
	npc.FightBody.IsAttacker = true;
	npc.FightBody.AttackWait = 5;
	npc:AddModifier("Modifier_WaitLeave");--添加离开倒计时
	npc.EnemyType = CS.XiaWorld.Fight.g_emEnemyType.Attacker;
	npc:AddTitle("太一魔门余孽");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_BasePropertie");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_BaseFightPropertie");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_Ling");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_Shield");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_FabaoAtk");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_FabaoSpeed");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_FabaoLing");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_FabaoDisp");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_FabaoNum");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_FightSkillAtk");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_FightSkillCD");
	npc.PropertyMgr:AddModifier("Modifier_SpNpc_Comeback");
	npc.PropertyMgr:AddModifier("Modifier_Guard_Other_12")
	npc.PropertyMgr:AddModifier("Modifier_Guard_Other_11");
	npc.PropertyMgr:AddModifier("Modifier_Guard_Other_10");
	npc.PropertyMgr:AddModifier("Modifier_Guard_Other_9");
	npc.PropertyMgr:AddModifier("Modifier_Guard_Other_8");
	npc.PropertyMgr:AddModifier("Modifier_Guard_Other_7");
	npc.PropertyMgr:AddModifier("Modifier_Guard_Other_6");
	npc.PropertyMgr:AddModifier("Modifier_Guard_Other_5");
	npc.PropertyMgr:AddModifier("Modifier_Guard_Other_4");
	npc.PropertyMgr:AddModifier("Modifier_Guard_Other_3");
	npc.PropertyMgr:AddModifier("Modifier_Guard_Other_2");
	npc.PropertyMgr:AddModifier("Modifier_Guard_Other_1");
	npc.PropertyMgr:AddModifier("Modifier_Guard_YouMing_1");
	npc.PropertyMgr:AddModifier("Modifier_Guard_YouMing_2");
	npc.PropertyMgr:AddModifier("Modifier_Guard_YouMing_3");
	npc.PropertyMgr:AddModifier("Modifier_Guard_YouMing_4");
	npc.PropertyMgr:AddModifier("Modifier_Guard_YouMing_5");
	npc.PropertyMgr:AddModifier("Modifier_Guard_YouMing_6");
	npc.PropertyMgr:AddModifier("Modifier_Guard_YouMing_7");
end

function XBxx:zhujihelian()
	me:AddMsg(XT("[NAME]感到事态非常紧急，在此地疯狂筑基了一百年！垦下了无敌金仙之基！。但是[NAME]老感觉头上有什么存在正看着自己的身子"));
	local npcjc = me.npcObj.PropertyMgr.SkillData;
	local npcbc = me.npcObj.PropertyMgr.BaseData;
	local npcxl = me.npcObj.PropertyMgr;
	local npcjc = me.npcObj.PropertyMgr.SkillData;

	-- 气感
	npcjc:AddSkillLove(CS.XiaWorld.g_emNpcSkillType.Qi,200);
	npcjc:AddSkillLevelOverAddion(CS.XiaWorld.g_emNpcSkillType.Qi,200);
	npcjc:AddSkillLevelAddion(CS.XiaWorld.g_emNpcSkillType.Qi,200);
	-- 战斗
	npcjc:AddSkillLove(CS.XiaWorld.g_emNpcSkillType.Fight,200);
	npcjc:AddSkillLevelOverAddion(CS.XiaWorld.g_emNpcSkillType.Fight,200);
	npcjc:AddSkillLevelAddion(CS.XiaWorld.g_emNpcSkillType.Fight,200);
	-- 处世
	npcjc:AddSkillLove(CS.XiaWorld.g_emNpcSkillType.SocialContact,200);
	npcjc:AddSkillLevelOverAddion(CS.XiaWorld.g_emNpcSkillType.SocialContact,200);
	npcjc:AddSkillLevelAddion(CS.XiaWorld.g_emNpcSkillType.SocialContact,200);
	-- 岐黄
	npcjc:AddSkillLove(CS.XiaWorld.g_emNpcSkillType.Medicine,200);
	npcjc:AddSkillLevelOverAddion(CS.XiaWorld.g_emNpcSkillType.Medicine,200);
	npcjc:AddSkillLevelAddion(CS.XiaWorld.g_emNpcSkillType.Medicine,200);
	-- 烹饪
	npcjc:AddSkillLove(CS.XiaWorld.g_emNpcSkillType.Cooking,200);
	npcjc:AddSkillLevelOverAddion(CS.XiaWorld.g_emNpcSkillType.Cooking,200);
	npcjc:AddSkillLevelAddion(CS.XiaWorld.g_emNpcSkillType.Cooking,200);
	-- 建筑
	npcjc:AddSkillLove(CS.XiaWorld.g_emNpcSkillType.Building,200);
	npcjc:AddSkillLevelOverAddion(CS.XiaWorld.g_emNpcSkillType.Building,200);
	npcjc:AddSkillLevelAddion(CS.XiaWorld.g_emNpcSkillType.Building,200);
	-- 耕作
	npcjc:AddSkillLove(CS.XiaWorld.g_emNpcSkillType.Farming,200);
	npcjc:AddSkillLevelOverAddion(CS.XiaWorld.g_emNpcSkillType.Farming,200);
	npcjc:AddSkillLevelAddion(CS.XiaWorld.g_emNpcSkillType.Farming,200);
	-- 采掘
	npcjc:AddSkillLove(CS.XiaWorld.g_emNpcSkillType.Mining,200);
	npcjc:AddSkillLevelOverAddion(CS.XiaWorld.g_emNpcSkillType.Mining,200);
	npcjc:AddSkillLevelAddion(CS.XiaWorld.g_emNpcSkillType.Mining,200);
	-- 雅艺
	npcjc:AddSkillLove(CS.XiaWorld.g_emNpcSkillType.Art,200);
	npcjc:AddSkillLevelOverAddion(CS.XiaWorld.g_emNpcSkillType.Art,200);
	npcjc:AddSkillLevelAddion(CS.XiaWorld.g_emNpcSkillType.Art,200);
	-- 制作
	npcjc:AddSkillLove(CS.XiaWorld.g_emNpcSkillType.Manual,200);
	npcjc:AddSkillLevelOverAddion(CS.XiaWorld.g_emNpcSkillType.Manual,200);
	npcjc:AddSkillLevelAddion(CS.XiaWorld.g_emNpcSkillType.Manual,200);
	-- 斗法
	npcjc:AddSkillLove(CS.XiaWorld.g_emNpcSkillType.DouFa,200);
	npcjc:AddSkillLevelOverAddion(CS.XiaWorld.g_emNpcSkillType.DouFa,200);
	npcjc:AddSkillLevelAddion(CS.XiaWorld.g_emNpcSkillType.DouFa,200);
	-- 丹器
	npcjc:AddSkillLove(CS.XiaWorld.g_emNpcSkillType.DanQi,200);
	npcjc:AddSkillLevelOverAddion(CS.XiaWorld.g_emNpcSkillType.DanQi,200);
	npcjc:AddSkillLevelAddion(CS.XiaWorld.g_emNpcSkillType.DanQi,200);
	-- 御器
	npcjc:AddSkillLove(CS.XiaWorld.g_emNpcSkillType.Fabao,200);
	npcjc:AddSkillLevelOverAddion(CS.XiaWorld.g_emNpcSkillType.Fabao,200);
	npcjc:AddSkillLevelAddion(CS.XiaWorld.g_emNpcSkillType.Fabao,200);
	-- 法术
	npcjc:AddSkillLove(CS.XiaWorld.g_emNpcSkillType.FightSkill,200);
	npcjc:AddSkillLevelOverAddion(CS.XiaWorld.g_emNpcSkillType.FightSkill,200);
	npcjc:AddSkillLevelAddion(CS.XiaWorld.g_emNpcSkillType.FightSkill,200);
	-- 护体
	npcjc:AddSkillLove(CS.XiaWorld.g_emNpcSkillType.Barrier,200);
	npcjc:AddSkillLevelOverAddion(CS.XiaWorld.g_emNpcSkillType.Barrier,200);
	npcjc:AddSkillLevelAddion(CS.XiaWorld.g_emNpcSkillType.Barrier,200);
	-- 阵法
	npcjc:AddSkillLove(CS.XiaWorld.g_emNpcSkillType.Zhen,200);
	npcjc:AddSkillLevelOverAddion(CS.XiaWorld.g_emNpcSkillType.Zhen,200);
	npcjc:AddSkillLevelAddion(CS.XiaWorld.g_emNpcSkillType.Zhen,200);

	-- 根骨
	npcbc:AddAddion(CS.XiaWorld.g_emNpcBasePropertyType.Physique,100);
	-- 神识
	npcbc:AddAddion(CS.XiaWorld.g_emNpcBasePropertyType.Perception,100);
	-- 魅力
	npcbc:AddAddion(CS.XiaWorld.g_emNpcBasePropertyType.Charisma,100);
	-- 悟性
	npcbc:AddAddion(CS.XiaWorld.g_emNpcBasePropertyType.Intelligence,100);
	-- 机缘
	npcbc:AddAddion(CS.XiaWorld.g_emNpcBasePropertyType.Luck,100);

	-- -- 阵法稳定+规模
	npcxl:ModifierProperty("NpcFight_ZhenKeyPointNum",100,0); 
	npcxl:ModifierProperty("NpcFight_ZhenEnginePower",100,0);
	-- -- 潜行值+移速
	npcxl:ModifierProperty("NpcFight_SneakValue",15,0); 
	npcxl:ModifierProperty("MoveSpeed",100,0);
	
	npcxl:ModifierProperty("GodPractice_GodPowerAddV",5,0);--神性加值
	npcxl:ModifierProperty("GodCity_MaxResident",500000,0);--最大居民
	npcxl:ModifierProperty("MindStateBaseValue",100,0);--心境基础值
	npcxl:ModifierProperty("GodCity_PracticeEffect",10,0);--信仰神殿
	npcxl:ModifierProperty("GodCity_MaxCoreBeliever",10,0);--最大核心信徒
	npcxl:ModifierProperty("GodCity_ThunderAddion",-10,0);--天劫衰减
	npcxl:ModifierProperty("FatigueConsumeConstant",0,-10);--疲劳消耗根本减值
	npcxl:ModifierProperty("NutritionConsumeConstant",0,-10);--食物消耗根本减值
	npcxl:ModifierProperty("WaterConsumeConstant",0,-10);--饮水消耗根本减值
	npcxl:ModifierProperty("HappyConsumeConstant",0,-10);--娱乐消耗根本减值
	npcxl:ModifierProperty("NutritionWaterAutoRecover",10,0);--食物饮水恢复加值
	npcxl:ModifierProperty("EmotionAmplificationFactor",-10,0);--情绪减值
	npcxl:ModifierProperty("NutritionToJingYuanK",10,0);--精元恢复加值
	npcxl:ModifierProperty("WorldMapFlySpeedAddP",10,0);--历练速度加值
	
	npcxl:ModifierProperty("PotentialOfBasepracticeAddValue",10,0);--潜力加值
	npcxl:ModifierProperty("PracticeRateAddPFromDan",0,10);--金丹修炼加值
	npcxl:ModifierProperty("DeepPracticeSpeedSpecialCoefficient",0,10);--深度修炼加值
	npcxl:ModifierProperty("SocialInclination",5,0);--社交加值
	npcxl:ModifierProperty("BaseEmotionAddV",5,0);--心情加值
	npcxl:ModifierProperty("SocialContactLevelAddValue",5,0);--社交等级加值
	npcxl:ModifierProperty("TreatSuccessChance",0,1);--治疗成功加值
	npcxl:ModifierProperty("TreatmentExpectQuality",0,1);--治疗质量加值
	npcxl:ModifierProperty("TreatmentRealQualityPercentMin",0,1);--治疗质量百分比最小值加值
	npcxl:ModifierProperty("TreatmentRealQualityPercentMax",0,1);--治疗质量百分比最大值加值
	npcxl:ModifierProperty("RecoveryPower",0,2);--自然恢复力加值
	npcxl:ModifierProperty("NeckCountdownAddV",1000,0);--天劫时间加值
	npcxl:ModifierProperty("ComfyTMax",100,0);--最大舒适度加值
	npcxl:ModifierProperty("ComfyTMin",-100,0);--最小舒适度加值
	npcxl:ModifierProperty("ToleranceTMax",100,0);--最大温度加值
	npcxl:ModifierProperty("ToleranceTMin",-100,0);--最小温度加值
	npcxl:ModifierProperty("NpcFight_ShieldConversionRate",10,0);--灵气护甲转换率加值
	npcxl:ModifierProperty("NpcFight_ShieldResistanceToJin",10,0);--金抗加值
	npcxl:ModifierProperty("NpcFight_ShieldResistanceToMu",10,0);--木抗加值
	npcxl:ModifierProperty("NpcFight_ShieldResistanceToShui",10,0);--水抗加值
	npcxl:ModifierProperty("NpcFight_ShieldResistanceToHuo",10,0);--火抗加值
	npcxl:ModifierProperty("NpcFight_ShieldResistanceToTu",10,0);--土抗加值

	npcxl:ModifierProperty("LingAbsorbSpeed",0,1);--灵气吸收速度加值
	npcxl:ModifierProperty("NpcFight_FabaoPowerAddP",0,100);--法宝威力加值
	npcxl:ModifierProperty("NpcFight_FabaoLingRecoverAddP",0,100);--法宝灵气回复加值
	npcxl:ModifierProperty("NpcFight_FabaoMaxLingAddP",0,100);--法宝最大灵气加值
	npcxl:ModifierProperty("NpcFight_FabaoFlySpeedAddP",10,0);--法宝飞行速度加值
	npcxl:ModifierProperty("NpcFight_FabaoTurnSpeedAddP",10,0);--法宝转弯速度加值
	npcxl:ModifierProperty("NpcFight_FabaoLingRecoverK",5,0);--法宝灵气回复系数加值
	npcxl:ModifierProperty("BodyPractice_SuperPartAddp_AtkPower",0,500);--秘体攻击威力加值
	npcxl:ModifierProperty("BodyPractice_SuperPartAddp_DefPower",0,500);--秘体防御威力加值
	npcxl:ModifierProperty("BodyPractice_SuperPartAddp_CatchFabao",0,5);--法宝夺取加值
	npcxl:ModifierProperty("BodyPractice_SuperPartAddp_ArmorPenetration",5,0);--灵气护盾穿透率加值
	npcxl:ModifierProperty("BodyPratice_BodyStrong",10,0);--身体强壮度加值
	npcxl:ModifierProperty("BodyPratice_CatchFaboValue",10,0);--法宝夺取加值
	npcxl:ModifierProperty("PainTolerance",2,0);--疼痛感忍耐加值
	npcxl:ModifierProperty("NpcFight_SpellPowerAddP",0,1000);--阵法威力加值
	npcxl:ModifierProperty("NpcFight_SpellCoolDownAddP",0,10);--阵法冷却速度加值
	npcxl:ModifierProperty("NpcFight_BaseDodgeChance",0,10);--基础躲避几率加值
	npcxl:ModifierProperty("NpcFight_BaseHitChance",0,10);--攻击命中加值
	npcxl:ModifierProperty("NpcFight_FabaoNum",10,0);--法宝数量加值
	npcxl:ModifierProperty("IntelligenceSkillEXPConstant",0,10);--学习能力加值
	npcxl:ModifierProperty("PracticeRateAddPFromDan",0,10);--瓶颈突破成功率加值
	npcxl:ModifierProperty("GlobalEfficiency",0,10);--全局工作速度加值
	npcxl:ModifierProperty("ButcherYieldEfficiency",0,10);--屠宰产量加值
	npcxl:ModifierProperty("MadeQualityAddValue",0,10);--制作品质加值
	npcxl:ModifierProperty("NiceDreamHappenPercent",5,0);--做美梦加值
	npcxl:ModifierProperty("InspirationCoefficient",0,1);--领悟几率加值
	npcxl:ModifierProperty("FabaoMake_SpeedAddV",10,0);--法宝制作速度加值
	npcxl:ModifierProperty("FabaoMake_SuccessRateAddV",5,0);--法宝制作成功加值
	npcxl:ModifierProperty("FabaoMake_LingInheritRateAddV",5,0);--法宝制作品阶加值
	npcxl:ModifierProperty("FabaoMake_QualityAddV",5,0);--法宝制作品质加值
	npcxl:ModifierProperty("FabaoMake_TwelveRateChance",5,0);--神器成功率加值
	npcxl:ModifierProperty("DanMake_SpeedAddV",10,0);--丹药炼制速度加值
	npcxl:ModifierProperty("DanMake_SuccessRateAddV",10,0);--丹药炼制成功率加值
	npcxl:ModifierProperty("DanMake_YieldAddP",10,0);--丹药炼制产量加值
	npcxl:ModifierProperty("MagicDamageRecoveryPowerAddV",10,0);--元素伤害恢复加值
	npcxl:ModifierProperty("GongMatch_JinAddV",10,0);--金功法匹配
	npcxl:ModifierProperty("GongMatch_MuAddV",10,0);--木
	npcxl:ModifierProperty("GongMatch_ShuiAddV",10,0);--水
	npcxl:ModifierProperty("GongMatch_HuoAddV",10,0);--火
	npcxl:ModifierProperty("GongMatch_TuAddV",10,0);--土
	npcxl:ModifierProperty("GongMatch_NoneAddV",10,0);--无
	npcxl:ModifierProperty("SmithingQualityAddValue",10,0);--锻造质量加值
	npcxl:ModifierProperty("HandworkQualityAddValue",10,0);--手工质量加值
	npcxl:ModifierProperty("TailoringQualityAddValue",10,0);--裁剪质量加值
	npcxl:ModifierProperty("NpcLingMaxValue",1000,1000);--灵气最大值加值
	npcxl:ModifierProperty("BodyPratice_MaxZhenQi",1000,0);--最大真气加值
	
	npcxl:ModifierProperty("BodyPractice_MaxFoodAddtion",10,0);--最大食物等级加值
	npcxl:ModifierProperty("BodyPratice_DefenseRecoverZhenQi",10,0);--防御回复真气加值
	npcxl:ModifierProperty("BodyPratice_RecoverZhenQi",1000,0);--回复真气加值
	npcxl:ModifierProperty("BodyPractice_AngerFireEffectAddp",10,0);--激狂之怒效果加值
	npcxl:ModifierProperty("BodyPratice_QuenchingSpeed",10,0);--淬体速度加值
	npcxl:ModifierProperty("BodyPractice_Other_TunaAddp",10,0);--吐纳加值
	npcxl:ModifierProperty("BodyPractice_AngerFireNum",10,0);--激狂之怒情绪数量加值
	npcxl:ModifierProperty("BodyPractice_AngerFireDuration",10,0);--激狂之怒持续时间加值
	npcxl:ModifierProperty("BodyPractice_EatItemMaxRate",10,0);--吞噬物品最大品质加值
	npcxl:ModifierProperty("BodyPractice_EatItemProduceRateAddp",10,0);--吞噬物品生成品质加值
	npcxl:ModifierProperty("BodyPractice_EatItemProduceCountAddp",10,0);--吞噬物品生成数量加值
	npcxl:ModifierProperty("BodyPratice_BodyRecover",10,0);--伤势恢复加值
	
end

function XBxx:mangongxihuo()
	me:AddMsg(XT("[NAME]觉得凡事欲速则不达，遂往自己身上加了许多负重"));
	local npcxl = me.npcObj.PropertyMgr;
	npcxl:ModifierProperty("WorldMapFlySpeedAddP",-20,0);--历练速度减值
end