public class TraitToolBrushStrip : TraitTool
{
	public override bool IsTool => true;

	public override void TrySetHeldAct(ActPlan p)
	{
		p.pos.Things.ForEach((Thing t) =>
		{
			if (!t.isMasked && !t.isHidden && t.isDyed)
			{
				p.TrySetAct("actHammerFurniture".lang(t.Name), () =>
				{
					//IL_0047: Unknown result type (might be due to invalid IL or missing references)
					//IL_004d: Unknown result type (might be due to invalid IL or missing references)
					Msg.Say("upgrade", t, owner.GetName(NameStyle.Full, 1));
					SE.Play("build_area");
					t.PlayEffect("buff");
					t.Dye((SourceMaterial.Row)null);
					return false;
				});
			}
		});
		if (p.pos.HasObj && p.pos.cell.isObjDyed)
		{
			p.TrySetAct("actHammerFurniture".lang(p.pos.cell.GetObjName()), () =>
			{
				Msg.Say("upgrade", p.pos.cell.GetObjName(), owner.GetName(NameStyle.Full, 1));
				SE.Play("build_area");
				p.pos.PlayEffect("buff");
				p.pos.cell.isObjDyed = false;
				p.pos.cell.objMat = p.pos.sourceObj.DefaultMaterial.id;
				return false;
			});
		}
	}
}
