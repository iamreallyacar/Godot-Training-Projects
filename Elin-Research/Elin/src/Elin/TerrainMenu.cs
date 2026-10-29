using UnityEngine;
using UnityEngine.UI;

public class TerrainMenu : EMono
{
	public UISlider sliderRadius;

	public ActionMode am;

	public UISelectableGroup group;

	public int radius;

	public void Show(ActionMode _am)
	{
		bool useSubMenu = _am.UseSubMenu;
		am = _am;
		((Component)this).gameObject.SetActive(useSubMenu);
		if (!useSubMenu)
		{
			return;
		}
		((Slider)sliderRadius).value = am.brushRadius;
		((Component)(object)((Component)sliderRadius).transform.parent).SetActive(am.UseSubMenuSlider);
		group.checkbox = !am.SubMenuAsGroup;
		foreach (UIButton componentsInDirectChild in ((Component)(object)group).GetComponentsInDirectChildren<UIButton>(true))
		{
			((Component)(object)componentsInDirectChild).SetActive(enable: true);
		}
		group.Init(am.SubMenuModeIndex, (int a) =>
		{
			am.OnClickSubMenu(a);
		});
		for (int num = 0; num < group.list.Count; num++)
		{
			UIButton uIButton = group.list[num];
			string text = am.OnSetSubMenuButton(num, uIButton);
			((Component)(object)uIButton).SetActive(text != null);
			if (text != null)
			{
				uIButton.mainText.SetText(text.lang());
			}
		}
		((Component)(object)this).RebuildLayout(recursive: true);
	}

	public void OnChangeRadius(float a)
	{
		am.brushRadius = (int)a;
		((Text)sliderRadius.textMain).text = "radius".lang() + ": " + am.brushRadius;
	}
}
