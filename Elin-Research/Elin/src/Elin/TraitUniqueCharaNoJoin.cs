public class TraitUniqueCharaNoJoin : TraitUniqueChara
{
	public override bool CanInvite => false;

	public override bool CanChangeAffinity
	{
		get
		{
			if (owner.Chara.source.recruitItems.IsEmpty())
			{
				return owner.IsPCFaction;
			}
			return true;
		}
	}
}
