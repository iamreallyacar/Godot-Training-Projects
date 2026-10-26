using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class UIHangIcon : EMono
{
	public static int clicked;

	public Image image;

	public UIButton button;

	public string id;

	public bool rightClick;

	public bool windowCorner;

	private Sprite original;

	public static Sprite lastCorner;

	private void Awake()
	{
		//IL_0063: Unknown result type (might be due to invalid IL or missing references)
		//IL_006d: Expected Obj, but got Unknown
		if (!Object.op_Implicit((Object)(object)image) && Object.op_Implicit((Object)(object)button))
		{
			image = ((Selectable)button).image;
		}
		original = image.sprite;
		if (Object.op_Implicit((Object)(object)button) && !rightClick)
		{
			((UnityEvent)((Button)button).onClick).AddListener((UnityAction)OnClick);
		}
		Refresh();
	}

	public void OnClickCorner()
	{
		clicked++;
		Debug.Log((object)clicked);
		if (clicked >= 50)
		{
			Steam.GetAchievement(ID_Achievement.WINDOW_CHARM);
		}
		SE.Play("Ambience/Random/windchime1");
	}

	public void OnClick()
	{
		if (!EMono.core.IsGameStarted)
		{
			return;
		}
		ActionMode.DefaultMode.Activate();
		if (EMono.ui.contextMenu.isActive)
		{
			EMono.ui.contextMenu.currentMenu.Hide();
			EInput.rightMouse.Consume();
		}
		LayerCollectible layerCollectible = EMono.ui.ToggleLayer<LayerCollectible>();
		if ((Object)(object)layerCollectible == (Object)null)
		{
			return;
		}
		EMono.ui.hud.hint.Show("h_hang");
		layerCollectible.onClick = (Hoard.Item a) =>
		{
			EMono.player.hangIcons[id] = a.id;
			if ((Object)(object)this != (Object)null && (Object)(object)((Component)this).gameObject != (Object)null)
			{
				Refresh();
			}
			return true;
		};
	}

	public void Refresh()
	{
		if (!Object.op_Implicit((Object)(object)Core.Instance))
		{
			return;
		}
		if (!EMono.core.IsGameStarted || (windowCorner && !EMono.core.config.ui.cornerHoard))
		{
			image.sprite = (lastCorner = EMono.core.refs.spritesCorner.NextItem(lastCorner));
		}
		else
		{
			string str = ((!windowCorner) ? EMono.player.hangIcons.TryGetValue(id) : EMono.player.hoard.items.RandomItem()?.id);
			if (!str.IsEmpty())
			{
				image.sprite = EMono.player.hoard.GetSprite(str);
			}
		}
		((Graphic)image).SetNativeSize();
	}
}
