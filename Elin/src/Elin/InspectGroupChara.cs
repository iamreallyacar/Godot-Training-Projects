public class InspectGroupChara : InspectGroup<Chara>
{
	public override string MultiName => "Chara";

	public override void OnSetActions()
	{
		Chara first = FirstTarget;
		string text = "charaInfo".lang();
		if (!first.IsHomeMember())
		{
			text = text + "(" + "unidentified".lang() + ")";
		}
		if (first.IsHomeMember())
		{
			Add("tTalk".lang(), "", () =>
			{
				first.ShowDialog();
			});
			return;
		}
		Add(text, "", () =>
		{
			if (!first.IsHomeMember())
			{
				SE.Beep();
			}
		});
	}
}
