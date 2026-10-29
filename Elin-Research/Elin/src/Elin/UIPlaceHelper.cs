using UnityEngine;
using UnityEngine.UI;

public class UIPlaceHelper : EMono
{
	public UIRawImage bgGrid;

	public ButtonGrid buttonHeight;

	public ButtonGrid buttonFreePlace;

	public ButtonGrid buttonAutoWall;

	public void Refresh()
	{
		//IL_020d: Unknown result type (might be due to invalid IL or missing references)
		Recipe recipe = HotItemHeld.recipe;
		bool flag = recipe != null;
		if (EMono.player.currentHotItem.Thing == null || (EMono.player.currentHotItem.Thing.trait.IsTool && !HotItemHeld.disableTool))
		{
			flag = false;
		}
		((Component)this).gameObject.SetActive(flag);
		if (flag)
		{
			ActionMode.Build.recipe = recipe;
			((Component)(object)buttonAutoWall).SetActive(enable: false);
			((Text)buttonAutoWall.mainText).text = (EMono.game.config.autoWall ? "On" : "Off");
			buttonAutoWall.icon.SetAlpha(EMono.game.config.autoWall ? 1f : 0.4f);
			((Button)(object)buttonAutoWall).SetOnClick(() =>
			{
				SE.Tab();
				EMono.game.config.autoWall = !EMono.game.config.autoWall;
				Refresh();
			});
			((Component)(object)buttonFreePlace).SetActive(enable: false);
			((Text)buttonFreePlace.mainText).text = (EMono.game.config.freePos ? "On" : "Off");
			buttonFreePlace.icon.SetAlpha(EMono.game.config.freePos ? 1f : 0.4f);
			((Button)(object)buttonFreePlace).SetOnClick(() =>
			{
				SE.Tab();
				EMono.game.config.freePos = !EMono.game.config.freePos;
				Refresh();
			});
			((Component)(object)buttonHeight).SetActive(recipe.MaxAltitude != 0);
			((Text)buttonHeight.mainText).text = ((ActionMode.Build.altitude >= 0) ? "+" : "") + ActionMode.Build.altitude;
			((Button)(object)buttonHeight).SetOnClick(() =>
			{
				SE.Tab();
				ActionMode.Build.ModAltitude(1);
				Refresh();
			});
			buttonHeight.onRightClick = () =>
			{
				SE.Tab();
				ActionMode.Build.ModAltitude(-1);
				Refresh();
			};
			buttonHeight.onInputWheel = (int a) =>
			{
				SE.Tab();
				ActionMode.Build.ModAltitude(a);
				Refresh();
			};
			((RawImage)bgGrid).uvRect = new Rect(1f, 1f, (float)((Component)(object)this).GetComponentsInDirectChildren<ButtonGrid>(false).Count, 1f);
			((Component)(object)this).RebuildLayout();
		}
	}
}
