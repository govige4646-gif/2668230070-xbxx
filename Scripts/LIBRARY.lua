local YOULING = GameMain:GetMod("LIBRARY");
local time = 0;
local flag = 0;

function YOULING:OnStep(dt)
if flag == 0 then
time = time + dt;
if time >= 10 then
flag = 1;
--地点全开
	CS.XiaWorld.PlacesMgr.Instance:UnlockAll();
--(水)太和功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("Gong_1_Shui")
--(木)多宝功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("Gong_2_Mu")
--(金)七杀功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("Gong_3_Jin")
--(无)玉清功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("Gong_4_None")
--(土)偷天功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("Gong_5_Tu")
--(火)九转功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("Gong_6_Huo")
--(火)太上功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("Gong_7_Huo")
--(金)北斗功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("Gong_8_Jin")
--(木)长生功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("Gong_9_Mu")
--(火)三阳功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("Gong_10_Huo")
--(土)葵花功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("Gong_11_Tu")
--(无)符修功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("Gong_12_None")
--(无)武当功法解锁
	--CS.XiaWorld.SchoolMgr.Instance:UnLockGong("Gong_13_None")
--(神)九天功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("God_Gong_1")
--(神)诸天功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("God_Gong_2")
--(神)幽冥功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("God_Gong_3")
--(体)形意功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("Body_Gong_1")
--(体)金身功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("Body_Gong_2")
--(体)圣体功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("Body_Gong_3")
--(体)邪体功法解锁
	CS.XiaWorld.SchoolMgr.Instance:UnLockGong("Body_Gong_5")
	
	CS.XiaWorld.SchoolMgr.Instance:UnlockBuilding("Door_WanYao")
end
end
end
