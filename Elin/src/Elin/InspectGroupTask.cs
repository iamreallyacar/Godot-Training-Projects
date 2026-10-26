public class InspectGroupTask : InspectGroup<TaskPoint>
{
	public override string MultiName => "Task";

	public override void OnSetActions()
	{
		TaskPoint firstTarget = FirstTarget;
		Add("cancel".lang() + "\n(" + firstTarget.Name + ")", "", (TaskPoint t) =>
		{
			t.Destroy();
		}, sound: true);
	}
}
