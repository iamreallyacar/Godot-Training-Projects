using UnityEngine;
using UnityEngine.UI;

public class LayerQuickMenu : ELayer
{
	public CircularRadialButton radial;

	public Vector2 oriPos;

	public float closeDist;

	public override void OnInit()
	{
		//IL_00e7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ec: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f4: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f9: Unknown result type (might be due to invalid IL or missing references)
		//IL_00fb: Unknown result type (might be due to invalid IL or missing references)
		QuickMenu quickMenu = new QuickMenu();
		quickMenu.Build();
		for (int i = 0; i < quickMenu.items.Count; i++)
		{
			QuickMenu.Item item = quickMenu.items[i];
			UIButton uIButton = radial.AddOption(SpriteSheet.Get("icon_" + item.id), () =>
			{
				if (item.action != null)
				{
					item.action();
					Close();
				}
				else
				{
					HotItemActionMode.Execute(item.id);
				}
			});
			if (item.id.IsEmpty())
			{
				((Component)(object)uIButton.icon).SetActive(enable: false);
				((Behaviour)((Selectable)uIButton).image).enabled = false;
			}
			else
			{
				((Behaviour)uIButton.icon).enabled = Object.op_Implicit((Object)(object)uIButton.icon.sprite);
				uIButton.tooltip.text = item.id.lang();
			}
		}
		((Component)radial).transform.position = Vector2.op_Implicit(oriPos = Vector2.op_Implicit(EInput.mpos));
		radial.Init();
	}

	public override void OnUpdateInput()
	{
		//IL_0000: Unknown result type (might be due to invalid IL or missing references)
		//IL_0005: Unknown result type (might be due to invalid IL or missing references)
		//IL_000b: Unknown result type (might be due to invalid IL or missing references)
		if (Vector2.Distance(Vector2.op_Implicit(EInput.mpos), oriPos) > closeDist)
		{
			Close();
			return;
		}
		if (Input.GetMouseButtonDown(0))
		{
			if (!InputModuleEX.IsPointerOver((Component)(object)((Component)this).transform))
			{
				Close();
				return;
			}
		}
		else if (!Application.isEditor && Input.anyKeyDown)
		{
			Close();
			return;
		}
		EInput.ConsumeWheel();
	}
}
