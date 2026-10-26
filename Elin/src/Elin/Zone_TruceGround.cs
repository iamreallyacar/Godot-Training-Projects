public class Zone_TruceGround : Zone
{
	public override bool ShouldRegenerate => Version.Get(version).IsBelow(0, 23, 7);

	public override bool UseFog => lv <= 0;
}
