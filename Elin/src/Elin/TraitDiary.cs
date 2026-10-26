public class TraitDiary : TraitScroll
{
	public override void OnRead(Chara c)
	{
		//IL_00a3: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a9: Unknown result type (might be due to invalid IL or missing references)
		if (!c.IsPC)
		{
			c.SayNothingHappans();
			return;
		}
		Msg.Say("diary_" + GetParam(1));
		Chara chara = CharaGen.Create(GetParam(1));
		chara.c_daysWithPC = EClass.player.stats.days + 365 + EClass.rnd(365);
		EClass._zone.AddCard(chara, EClass.pc.pos.GetNearestPoint(allowBlock: false, allowChara: false));
		chara.MakeAlly(msg: false);
		chara.PlaySound("identify");
		chara.PlayEffect("teleport");
		if (c.IsPC && GetParam(1) == "sister")
		{
			Steam.GetAchievement(ID_Achievement.DIARY);
		}
		owner.ModNum(-1);
	}
}
