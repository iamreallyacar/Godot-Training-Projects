using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

public class LayerArea : ELayer
{
	public Area area;

	public Anime animeButton;

	public LayoutGroup layout;

	public UIButton moldButton;

	public RectTransform transMenu;

	public Vector3 offset;

	public Vector3 modPos;

	public override void OnInit()
	{
		BuildMenu.Hide();
		moldButton = ((Component)(object)layout).CreateMold<UIButton>((string)null);
	}

	public void SetArea(Area a)
	{
		area = a;
		ShowPage();
	}

	public override void OnKill()
	{
		BuildMenu.Show();
	}

	public void ShowPage()
	{
		//IL_0006: Unknown result type (might be due to invalid IL or missing references)
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0011: Unknown result type (might be due to invalid IL or missing references)
		//IL_0077: Unknown result type (might be due to invalid IL or missing references)
		//IL_007d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0084: Unknown result type (might be due to invalid IL or missing references)
		//IL_0089: Unknown result type (might be due to invalid IL or missing references)
		((Transform)transMenu).position = Input.mousePosition + offset;
		((Component)(object)layout).DestroyChildren();
		AddButton();
		AddButton();
		AddButton();
		((Component)(object)layout).RebuildLayout(recursive: true);
		((Behaviour)layout).enabled = false;
		List<UIButton> componentsInDirectChildren = ((Component)(object)layout).GetComponentsInDirectChildren<UIButton>(true);
		for (int i = 0; i < componentsInDirectChildren.Count; i++)
		{
			UIButton uIButton = componentsInDirectChildren[i];
			((Component)uIButton).transform.position = ((Component)uIButton).transform.position + modPos * (float)i;
			animeButton.Play(((Component)uIButton).transform);
		}
	}

	public void AddButton()
	{
		Util.Instantiate<UIButton>(moldButton, (Component)(object)layout);
	}
}
