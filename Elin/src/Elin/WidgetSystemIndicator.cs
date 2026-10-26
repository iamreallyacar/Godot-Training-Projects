using UnityEngine;
using UnityEngine.UI;

public class WidgetSystemIndicator : Widget
{
	public static WidgetSystemIndicator Instance;

	public GameObject goMuteBGM;

	public GameObject goHideBalloon;

	public GameObject goLowBlock;

	public UIText textDebug;

	public static void Refresh()
	{
		if (Object.op_Implicit((Object)(object)Instance))
		{
			Instance._Refresh();
		}
	}

	public override void OnActivate()
	{
		Instance = this;
		_Refresh();
	}

	public void _Refresh()
	{
		goMuteBGM.SetActive(EMono.Sound.muteBGM);
		goHideBalloon.SetActive(!((Component)EMono.ui.rectDynamic).gameObject.activeSelf);
		goLowBlock.SetActive(EMono.game.config.showRoof);
		((Component)(object)textDebug).SetActive(EMono.debug.enable);
		((Text)textDebug).text = "*Debug* " + EMono.core.version.GetText();
		((Component)(object)this).RebuildLayout(recursive: true);
	}

	public override void OnFlip()
	{
		//IL_002f: Unknown result type (might be due to invalid IL or missing references)
		((LayoutGroup)((Component)this).GetComponent<HorizontalLayoutGroup>()).childAlignment = (TextAnchor)(flip ? 8 : 6);
		((Component)(object)this).Rect().pivot = new Vector2((float)(flip ? 1 : 0), 0f);
	}
}
