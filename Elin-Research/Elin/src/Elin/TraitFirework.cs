using UnityEngine;

public class TraitFirework : TraitEffect
{
	public override string Path => "Firework/" + GetID().IsEmpty("bees");

	public string GetID()
	{
		return ((Object)EClass.core.refs.fireworks[id % EClass.core.refs.fireworks.Count]).name;
	}

	public override void OnCreate(int lv)
	{
		id = EClass.rnd(EClass.core.refs.fireworks.Count);
	}

	public override bool OnUse(Chara c)
	{
		//IL_0003: Unknown result type (might be due to invalid IL or missing references)
		//IL_0009: Unknown result type (might be due to invalid IL or missing references)
		Proc();
		owner.ModNum(-1);
		return base.OnUse(c);
	}

	public override void SetName(ref string s)
	{
		s = "_firework".lang(s, (id + 1).ToString() ?? "");
	}
}
