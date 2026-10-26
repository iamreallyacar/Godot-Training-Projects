using UnityEngine;

public class LittlePopper : EMono
{
	public static LittlePopper Instance;

	public static bool skipPop;

	public static bool showStock;

	public PopManager pop;

	private void Awake()
	{
		Instance = this;
	}

	public static void OnAddStockpile(Thing t, int num)
	{
		if (Object.op_Implicit((Object)(object)Instance) && showStock && !skipPop)
		{
			Instance._OnAddStockpile(t, num);
		}
	}

	public void _OnAddStockpile(Thing t, int num)
	{
		//IL_0036: Unknown result type (might be due to invalid IL or missing references)
		//IL_003c: Unknown result type (might be due to invalid IL or missing references)
		//IL_003f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0045: Unknown result type (might be due to invalid IL or missing references)
		pop.PopText(t.NameSimple + " (" + Lang._ChangeNum(t.Num - num, t.Num) + ")", null, "PopStock");
	}
}
