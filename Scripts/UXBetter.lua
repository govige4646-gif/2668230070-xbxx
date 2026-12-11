--原mod：装备交互优化|拖动换装//作者：IsAuthentic//modid：2614740724
--这么多注脚真是辛苦了大佬，更难得的是还不加密，希望看到这句话的仙友们别乱动这个lua，这是对原作者的尊重

print("======UXBetterMod Working======");

local FairyGUI = CS.FairyGUI;
local UXBetterMod = GameMain:GetMod("UXBetterMod");
local QQTools = {};

function UXBetterMod:OnAfterLoad()
    print('UXBetterMod OnAfterLoad')
end

function UXBetterMod:OnInit()
    self:GetAuthority();
    CS.FairyGUI.DragDropManager.inst._agent:SetSize(50, 40);
    CS.FairyGUI.DragDropManager.inst._agent.autoSize = false;
    self.timedelta = 0;
    print('UXBetterMod OnInit')
end

function UXBetterMod:OnStep(dt)
    -- print('UXBetterMod OnStep')
    self:BindDragDrop(dt);
end

function UXBetterMod:OnSetHotKey() -- 更新了热键方法
    print("======UXBetterMod OnSet HotKey======")
    local tbHotKey = {{
        ID = "UXBetterMod",
        Name = "绑定快捷键",
        Type = "Mod",
        InitialKey1 = "LeftControl+O"
    } -- , 
    -- {
    --     ID = "UXBetterMod2",
    --     Name = "测试用",
    --     Type = "Mod",
    --     InitialKey1 = "LeftControl+I"
    -- }
    };

    return tbHotKey;
end

function UXBetterMod:OnHotKey(ID, state)
    if ID == "UXBetterMod" and state == "down" then
        print("======UXBetterMod HotKey Down======")
    end

    -- if ID == "UXBetterMod2" and state == "down" then
    --     -- self:ShowClothesInfo();
    --     self:ShowTargetUI()
    -- end
end

--- 功能1 拖动装备 测试 ---

-- 重要的事件函数,static void
function UXBetterMod.OnEquiptItemDragStart(context)
    -- 取消掉源拖动，也就是源Obj不会被实际拖动
    context:PreventDefault();
    -- context:StopPropagation();
    -- icon是这个对象的替身图片，userData可以是任意数据，底层不作解析。context.data是手指的id。
    local equipButton = context.sender; -- sender是触发drag事件的Gobject
    local touchPointID = context.data;
    local icon = equipButton.m_icon.url;

    local this_emEquipType = equipButton.data; -- Panel_Equpt的初始化函数
    -- 定义在Panel_Equpt.UpdateDate() ->Wnd_TipPopPanel.AddBind()
    local equiptId = equipButton.data2;
    local npcId = equipButton.data3;

    -- npc.Equip:GetEquipReal(this_emEquipType);
    -- local npc = CS.Wnd_NpcInfo.Instance.npc; 
    local userData = {
        [0] = equiptId,
        [1] = npcId
    }

    local a = CS.FairyGUI.DragDropManager.inst._agent;

    -- print(a._content._contentRect.width, a._content._contentRect.height)
    UXBetterMod:MyStartDrag(nil, icon, userData, touchPointID);

end

function UXBetterMod.OnHeadNpcDrop(context)
    -- 拖动我们希望的结果是,走过去,交换装备.
    -- 走动而不是直接换是为了保留原生感
    -- 同时走过去再换,允许人取消当前job，保留了误操作的挽回可能
    local equiptId, sourceNpcId = context.data[0], context.data[1];
    local equiptItem = CS.XiaWorld.ThingMgr.Instance:FindThingByID(equiptId);
    local sourceNpc = CS.XiaWorld.ThingMgr.Instance:FindThingByID(sourceNpcId);
    -- print("ondrop receive", equiptItem:GetName(), 'from', sourceNpc:GetName());

    local receiveHeadBtn = context.sender;
    local receiveNpc = UXBetterMod:FindPupilByName(receiveHeadBtn.title);
    -- print('receiveNpc', receiveHeadBtn.title, receiveNpc);

    if sourceNpcId == receiveNpc.ID then
        return;
    end

    local color = QQTools.GetRateColor(equiptItem)

    local itemStr = "[Color=" .. color .. "]" .. equiptItem:GetName() .. "[/color]";
    local msg = "要将 [B]" .. itemStr .. "[/B] 转让给 [B]" .. receiveNpc:GetName() .. "[/B] 吗？";

    local successFunc = function(obj)
        if (obj == "1") then
            sourceNpc.Equip:UnEquipItem(equiptItem, true, 0); -- 确认时，源npc脱装备。
            UXBetterMod.AddEquiptItemJob(receiveNpc, equiptItem); -- 然后给目标npc增加任务
        end
        CS.Wnd_TipPopPanel.Instance:Hide();
    end

    -- 静态方法。
    CS.Wnd_Message.Show(msg, 2, successFunc, true, "装备", 0, 1600, nil);

end

function UXBetterMod.AddEquiptItemJob(npc, equiptItem)
    -- 如果想立即执行
    -- equiptItem.Key = 0;
    local param = equiptItem;
    local cmd = npc:AddCommand("EquipItem", param);
    local job = CS.XiaWorld.JobMgr.Instance:CreateJob("JobEquipItem", cmd, nil);
    npc.JobEngine:BeginJobImmediately(job);
    -- print('added job equipt item');
end

function UXBetterMod.OnEquiptItemDragEnd(context)
    -- 保留能力,暂不处理
    -- print('dragEnd')
    -- print('22', context.sender, context.sender, '|', context.sender.url, context.data)
    -- -- print(context.data, context.sender.title)
end

--- End Static方法

----- DragDrop相关方法

function UXBetterMod:ShowFirstNpc()
    if self.ShowFirstNpcFlag then
        return;
    end

    xlua.private_accessible(CS.Panel_ThingInfo)
    xlua.private_accessible(CS.Wnd_NpcInfo)

    -- 如果不去主动打开,不会触发wnd_NpcInfo的OnInit(),即wnd_Equpt会是nil
    -- self:ShowFirstNpc();
    -- 获得全部NPC,返回的list按id排序.
    local listNpc = CS.XiaWorld.WorldMgr.Instance.curWorld.map.Things:GetPlayerActiveNpcs(g_emNpcRaceType.Wisdom);
    local c = listNpc[0]; -- 获得第一个

    -- 选中第一个
    CS.XiaWorld.UILogicMgr.Instance.BasicMode:SelectThing(c);
    -- wnd_NpcInfo:ShowOrUpdate({c, 4}); -- 参数类型对不上..不能转为数组[]吧..弱类型一时爽.
    -- 没办法了,模拟HotKey事件吧
    local gbutton = CS.Wnd_GameMain.Instance.PanelThingInfo.Panel.m_NpcInfoBnts:GetChildAt(0);
    gbutton:FireClick(true, false);
    gbutton.onClick:Call();

    -- 模拟完了,至少信息窗口里的所有面板都初始化完了
    -- 然后关闭信息窗口
    local wnd_NpcInfo = CS.Wnd_NpcInfo.Instance;
    wnd_NpcInfo:Hide(); -- 趁玩家不注意!一闪而过!

    CS.XiaWorld.UILogicMgr.Instance.BasicMode:ClearSelect();

    self.ShowFirstNpcFlag = true;
end

function UXBetterMod:MyStartDrag(source, icon, sourceData, touchPointID)
    local ddMgr = CS.FairyGUI.DragDropManager.inst;
    if ddMgr._agent.parent ~= nil then
        return;
    end

    -- 启动
    ddMgr._sourceData = sourceData;
    ddMgr._agent.url = icon;
    -- 设置url后会立即加载资源,但是FairyGUI的原生StartDrag里不修正显示...导致icon多大显示就多大
    -- 人工调节一下大小
    local itemW, itemH = ddMgr._agent._content.width, ddMgr._agent._content.height;
    -- 以20x20为基础
    local s1 = itemW / ddMgr._agent.width;
    local s2 = itemH / ddMgr._agent.height;
    local s = nil;
    if s1 > s2 then
        s = s1
    else
        s = s2;
    end
    ddMgr._agent._content.width = itemW / s;
    ddMgr._agent._content.height = itemH / s;

    ddMgr._agent.align = CS.FairyGUI.AlignType.Center;
    ddMgr._agent.verticalAlign = CS.FairyGUI.VertAlignType.Middle;

    local GRoot = CS.FairyGUI.GRoot;
    local Stage = CS.FairyGUI.Stage;
    GRoot.inst:AddChild(ddMgr._agent);
    local touchPoint = Stage.inst:GetTouchPosition(touchPointID);
    local localXY = GRoot.inst:GlobalToLocal(touchPoint);
    -- print('touchPoint', touchPoint, 'localXY', localXY)

    localXY.x = localXY.x + (itemW - itemW / s);
    localXY.y = localXY.y + (itemH - itemH / s);
    ddMgr._agent.xy = localXY;
    localXY.x = 0;
    localXY.y = 0;
    ddMgr._agent._content.xy = localXY;

    ddMgr._agent:StartDrag(touchPointID);
end

function UXBetterMod:AddDragItemFunc()
    -- 绑定装备的dragdrop事件
    -- 有个问题在于何时绑定。Wnd_NpcInfo只有在第一次打开的时候才会初始化,连带着初始化下面的6个子panel.
    -- 解决方案,先来一次show, hide

    -- local panel_ThingInfo = CS.Wnd_GameMain.Instance.PanelThingInfo;
    local wnd_NpcInfo = CS.Wnd_NpcInfo.Instance;

    -- 可能需要判空.
    local equiptPanel = CS.Wnd_NpcInfo.Instance.EquptPanel; -- Panel_Equpt class
    local dictButtons = equiptPanel.bnts; -- Dict<g_emEquipType,UI_Bnt_EquipItem>

    -- local btnCell1 = dictButtons[CS.XiaWorld.g_emEquipType.Cell1];
    -- btnCell1.draggable = true;
    -- btnCell1.onDragStart:Add(OnEquiptItemDragStart);
    -- print('nbb1')

    -- 为每个装备栏增加drag
    for k, v in pairs(dictButtons) do
        v.draggable = true;
        v.onDragStart:Remove(self.OnEquiptItemDragStart);
        v.onDragStart:Add(self.OnEquiptItemDragStart);
        -- print('add', k, v.title); -- 6个普通道具没有title属性.
    end

    -- 监听单例的事件结束
    CS.FairyGUI.DragDropManager.inst.dragAgent.onDragEnd:Remove(self.OnEquiptItemDragEnd);
    CS.FairyGUI.DragDropManager.inst.dragAgent.onDragEnd:Add(self.OnEquiptItemDragEnd);

    -- print('Add succeed')
    self.addDragItemFuncFlag = true;
end

function UXBetterMod:AddHeadNpcDropFunc()
    -- 为顶部panel添加onDrop事件
    -- 注意到头部panel的人物数量是动态变化的，需要实时绑定。
    local glistHeadNpc = CS.Wnd_GameMain.Instance.UIInfo.m_lisNpcs; -- Glist
    local listNpcButton = glistHeadNpc._children; -- List<UI_Bnt_NpcHead>
    local numPeople = listNpcButton.Count; -- 含狗在内的数量,且第一个固定为狗.
    local curNpcBtn, curNpcName = nil, nil;

    for i = 1, numPeople do
        curNpcBtn = listNpcButton[i - 1];
        curNpcName = curNpcBtn.title;
        curNpcBtn.onDrop:Remove(self.OnHeadNpcDrop);
        curNpcBtn.onDrop:Add(self.OnHeadNpcDrop);
        -- print(i, curNpcName, 'add drop func');
    end

end

function UXBetterMod:BindDragDrop(dt)

    -- drag部分
    if not self.showFirstNpcFlag and not pcall(function()
        self:ShowFirstNpc();
    end) then
        return;
    end

    if not self.addDragItemFuncFlag and not pcall(function()
        self:AddDragItemFunc();
    end) then
        return;
    end
    -- -- 装备栏的绑定不必更新
    -- self.bindDraFlag = true;

    -- 下面是drop部分，隔一段时间就需要更新一下。
    if self.timedelta < 1 then
        self.timedelta = self.timedelta + dt;
    else
        self:AddHeadNpcDropFunc();
        self.timedelta = 0;
    end

end

--- end 拖动

--- 功能函数
function UXBetterMod:GetAuthority()
    xlua.private_accessible(CS.Wnd_GameMain)
    xlua.private_accessible(CS.Panel_ThingInfo);
    xlua.private_accessible(CS.Wnd_NpcInfo);
    xlua.private_accessible(CS.Panel_Equpt);

    xlua.private_accessible(CS.XiaWorld.CommandMgr);
    xlua.private_accessible(CS.XiaWorld.CommandEquipItem);
    xlua.private_accessible(CS.XiaWorld.NpcSkillData);

    xlua.private_accessible(CS.FairyGUI.DragDropManager);
    xlua.private_accessible(CS.FairyGUI.GList);
    xlua.private_accessible(CS.FairyGUI.GComponent);
    xlua.private_accessible(CS.FairyGUI.GLoader);
    xlua.private_accessible(CS.FairyGUI.DisplayObject);

end

function UXBetterMod:FindPupilByName(name)
    -- 这个方法只返回门徒.map里还有一些方法可以查全图的妖兽,敌人啥的.
    -- 按中文名来找,如果是英文版本不知道会有啥bug...
    local listNpc = CS.XiaWorld.WorldMgr.Instance.curWorld.map.Things:GetPlayerActiveNpcs(g_emNpcRaceType.Wisdom);
    for i = 1, listNpc.Count do
        local curNpc = listNpc[i - 1];
        if curNpc:GetName() == name then
            return curNpc;
        end
    end
    return nil;
end

--- End 功能函数

------ QQTools all static methods with dot ------

function QQTools.GetRateColor(item)
    local c_ = CS.XiaWorld.GameDefine.GetRateColor(item.Rate); -- rgba
    local color = CS.XiaWorld.GameUlt.Color2HtmlString(c_);
    color = string.format("%s", color);
    return "#" .. color
end

function QQTools.GetColoredItemName(item)

    local c_ = CS.XiaWorld.GameDefine.GetRateColor(item.Rate); -- rgba
    local color = CS.XiaWorld.GameUlt.Color2HtmlString(c_);
    local fmt = "[color=#" .. color .. "]%s[/color]";
    local res = string.format(fmt, item:GetName());
    return res
end

function QQTools.GetXY()
    local nCurMouseKey = CS.UI_WorldLayer.Instance.MouseGridKey;
    return QQTools.Key2PointStr(nCurMouseKey);

end

function QQTools.Key2PointStr(key)
    local coord = GridMgr:Key2P(key);
    local x, y = coord[0], coord[1];
    return string.format("(%d,%d)", x, y)
end

function QQTools.PrintTable(tb)
    for k, v in pairs(tb) do
        print('k=', k, ' v=', v);
    end
end
------ End QQTools

function UXBetterMod:ShowTargetUI()
    print(CS.FairyGUI.GRoot.inst.touchTarget);
end

--- Start 测试代码

--[[ 
function UXBetterMod:ShowClothesInfo()
    local wnd_NpcInfo = CS.Wnd_NpcInfo.Instance;
    local panel_Equpt = wnd_NpcInfo.EquptPanel;
    local dictButtons = panel_Equpt.bnts;

    local btn = dictButtons[CS.XiaWorld.g_emEquipType.Clothes]
    local itemId = btn.data2;
    local item = CS.XiaWorld.ThingMgr.Instance:FindThingByID(itemId);

    print(btn.title, item:GetName(), itemId, item.Key);
end ]]

--[[ function UXBetterMod:ShowEquiptClothInfo()
    xlua.private_accessible(CS.Wnd_NpcInfo);
    xlua.private_accessible(CS.Panel_Equpt);
    local wnd_NpcInfo = CS.Wnd_NpcInfo.Instance;
    if wnd_NpcInfo == nil then
        return;
    end

    local wnd_Equpt = wnd_NpcInfo.EquptPanel; -- Panel_Equpt class
    if wnd_Equpt == nil then
        return;
    end

    local dict_bnts = wnd_Equpt.bnts;
    if dict_bnts == nil then
        print('nn')
    end
    local yf_button = dict_bnts[CS.XiaWorld.g_emEquipType.Clothes];

    print(yf_button.m_title.text); -- 衣服
    print(yf_button.m_use.text); -- 可激活
    print(yf_button.m_count.text); -- 9999999 七个。
    print(yf_button.m_icon.url); -- thingid://11490
end ]]

-- function UXBetterMod:ShowHeadNpcList()

--     xlua.private_accessible(CS.Wnd_GameMain)
--     xlua.private_accessible(CS.FairyGUI.GList);
--     xlua.private_accessible(CS.FairyGUI.GComponent);

--     local lisHeadNpc = CS.Wnd_GameMain.Instance.UIInfo.m_lisNpcs; -- Glist
--     local lisNpc = lisHeadNpc._children; -- List<UI_Bnt_NpcHead>
--     print(lisNpc.Count) -- 33
--     print(lisHeadNpc.numItems) -- 33

--     -- 含灵宠在内的全部
--     for i = 1, lisNpc.Count do
--         local c = lisNpc[i - 1];
--         print(i, c.title) -- 名字
--         -- c.m_Nei.selectedIndex  -- 1按内门显示蓝色灵气条,0隐藏蓝色条
--         -- c.m_Body.selectedIndex --1显示体修红色真焏条
--         -- c.m_ling.scaleX  -- 剩余灵气/真焏长度[0,1]
--         -- c.m_TipP.scaleX --进度条的剩余部分长度 [0,1]
--         -- c.m_Vistor.selectedIndex -- 1显示访客
--     end
-- end

-- 现在的问题是panel ting info 不一定被初始化了.
-- local pt = CS.Panel_ThingInfo.Instance;

--[[ local wnd_GameMain = CS.Wnd_GameMain.Instance;
local pt = wnd_GameMain.PanelThingInfo; ]]

-- local a = pt.Panel.m_n28; -- m_n28 --情绪条
-- print(a.title, a.text, a.tooltips)
-- pt.Panel.m_NpcInfoBnts  -- 几个按钮打开属性面板心情面板
-- pt.Panel.m_NpcInfoBnts.selectedIndex  0,1234对应不同面板

---

