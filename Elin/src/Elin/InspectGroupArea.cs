public class InspectGroupArea : InspectGroup<Area>
{
	public override string MultiName => "Area";

	public override void OnSetActions()
	{
		Area first = FirstTarget;
		Add("expandArea", "", () =>
		{
			ActionMode.ExpandArea.Activate(first);
		});
		Add("shrinkArea", "", () =>
		{
			ActionMode.ExpandArea.Activate(first, _shrink: true);
		});
		Add("delete", "", () =>
		{
			SE.Play("trash");
			EClass._map.rooms.RemoveArea(first);
		});
	}
}
