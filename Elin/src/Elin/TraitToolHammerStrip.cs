public class TraitToolHammerStrip : TraitTool
{
	public override bool IsTool => true;

	public override void TrySetHeldAct(ActPlan p)
	{
		p.pos.Things.ForEach((Thing t) =>
		{
			if (!t.isMasked && !t.isHidden && t.category.tag.Contains("enc") && t.encLV > 0)
			{
				p.TrySetAct("actHammerFurniture".lang(t.Name), () =>
				{
					//IL_0047: Unknown result type (might be due to invalid IL or missing references)
					//IL_004d: Unknown result type (might be due to invalid IL or missing references)
					Msg.Say("upgrade", t, owner.GetName(NameStyle.Full, 1));
					SE.Play("build_area");
					t.PlayEffect("buff");
					t.SetEncLv(0);
					return false;
				}, t);
			}
		});
	}
}
