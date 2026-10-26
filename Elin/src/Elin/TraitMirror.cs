public class TraitMirror : Trait
{
	public override void TrySetHeldAct(ActPlan p)
	{
		if (p.IsSelf)
		{
			TrySetAct(p);
		}
	}

	public override void TrySetAct(ActPlan p)
	{
		p.TrySetAct("actDress", () =>
		{
			EClass.ui.AddLayer<LayerEditPCC>("LayerPCC/LayerEditPCC").Activate(EClass.pc, (Mode)1);
			return false;
		}, owner);
		p.TrySetAct("actDress2", () =>
		{
			EClass.ui.AddLayer<LayerEditPCC>("LayerPCC/LayerEditPCC").Activate(EClass.pc, (Mode)2);
			return false;
		}, owner);
	}
}
