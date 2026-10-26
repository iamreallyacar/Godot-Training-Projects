using UnityEngine;
using UnityEngine.UI;

public class WidgetExpHome : Widget
{
	public class Extra
	{
		public bool lv;

		public bool knowledge;

		public bool influence;
	}

	public GameObject goLv;

	public UIText textLv;

	public UIItem itemExp;

	public UIItem itemKnowledge;

	public UIItem itemInfluence;

	public Extra extra => config.extra as Extra;

	public override object CreateExtra()
	{
		return new Extra();
	}

	public override void OnActivate()
	{
		Build();
		((MonoBehaviour)this).InvokeRepeating("Refresh", 0.5f, 0.5f);
	}

	public void Build()
	{
		((Component)(object)this).RebuildLayout();
		Refresh();
	}

	public void OnClick()
	{
		if (EMono.ui.BlockInput)
		{
			SE.BeepSmall();
			return;
		}
		LayerChara layerChara = EMono.ui.ToggleLayer<LayerChara>();
		if (Object.op_Implicit((Object)(object)layerChara))
		{
			layerChara.SetChara(EMono.pc).windows[0].SwitchContent(2);
			layerChara.windowChara.ToggleFeatMode();
		}
	}

	public void Refresh()
	{
		goLv.SetActive(EMono.pc.feat > 0);
		((Text)textLv).text = EMono.pc.feat.ToString() ?? "";
		((Text)itemExp.text1).text = EMono.pc.exp + "/" + EMono.pc.ExpToNext;
		itemExp.image1.fillAmount = (float)EMono.pc.exp / (float)EMono.pc.ExpToNext + 0.01f;
	}
}
