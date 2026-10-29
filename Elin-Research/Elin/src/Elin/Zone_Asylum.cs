public class Zone_Asylum : Zone_Civilized
{
	public override bool UseFog => lv <= 0;
}
