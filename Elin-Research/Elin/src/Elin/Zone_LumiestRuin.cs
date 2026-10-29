public class Zone_LumiestRuin : Zone
{
	public override bool UseFog => lv <= 0;

	public override void OnActivate()
	{
		_ = visitCount;
	}
}
