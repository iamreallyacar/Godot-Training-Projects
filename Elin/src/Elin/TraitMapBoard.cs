using System.Collections.Generic;
using CreativeSpore.SuperTilemapEditor;
using UnityEngine;
using UnityEngine.UI;

public class TraitMapBoard : TraitBoard
{
	public override bool IsHomeItem => true;

	public override void TrySetAct(ActPlan p)
	{
		if (!EClass.debug.enable && !EClass._zone.IsPCFactionOrTent)
		{
			return;
		}
		p.TrySetAct("actChangeHomeIcon", () =>
		{
			//IL_00e4: Unknown result type (might be due to invalid IL or missing references)
			UIContextMenu uIContextMenu = EClass.ui.CreateContextMenuInteraction();
			GridLayoutGroup parent = uIContextMenu.AddGridLayout();
			HashSet<int> hashSet = new HashSet<int>();
			foreach (Spatial value in EClass.game.spatials.map.Values)
			{
				if (value.icon > 0)
				{
					hashSet.Add(value.icon);
				}
			}
			foreach (int item in hashSet)
			{
				UIButton uIButton = Util.Instantiate<UIButton>("UI/Element/Button/ButtonContainerIcon", (Component)(object)parent);
				int _i = item;
				uIButton.icon.sprite = TilemapUtils.GetOrCreateTileSprite(EClass.scene.elomap.actor.tileset, item);
				((Transform)((Component)(object)uIButton.icon).Rect()).localScale = new Vector3(2f, 2f, 1f);
				((Button)(object)uIButton).SetOnClick(() =>
				{
					SE.Click();
					EClass._zone.icon = _i;
					EClass.ui.contextMenu.currentMenu.Hide();
					EClass.scene.elomap.SetZone(EClass._zone.x, EClass._zone.y, EClass._zone, updateMesh: true);
				});
			}
			uIContextMenu.Show();
			return false;
		}, owner);
		p.TrySetAct("actChangeBlockHeight", () =>
		{
			UIContextMenu uIContextMenu = EClass.ui.CreateContextMenuInteraction();
			uIContextMenu.AddSlider("adjustment", (float a) => a.ToString() ?? "", EClass._map.config.blockHeight * 10f, (float b) =>
			{
				EClass._map.config.blockHeight = b * 0.1f;
			}, 0f, 40f, isInt: true, hideOther: false);
			uIContextMenu.Show();
			return false;
		}, owner);
		if (EClass._zone.IsSkyLevel)
		{
			p.TrySetAct("actChangeSkyBlockHeight", () =>
			{
				UIContextMenu uIContextMenu = EClass.ui.CreateContextMenuInteraction();
				uIContextMenu.AddSlider("adjustment", (float a) => a.ToString() ?? "", EClass._map.config.skyBlockHeight, (float b) =>
				{
					EClass._map.config.skyBlockHeight = (int)b;
				}, 1f, 20f, isInt: true, hideOther: false);
				uIContextMenu.Show();
				return false;
			}, owner);
		}
		p.TrySetAct("actChangeMapBG", () =>
		{
			LayerList layerList = EClass.ui.AddLayer<LayerList>().SetSize(400f);
			List<MapBG> list = Util.EnumToList<MapBG>();
			for (int i = 0; i < list.Count; i++)
			{
				layerList.Add(list[i].ToString(), (int a) =>
				{
					EClass._map.config.bg = list[a];
					EClass.scene.RefreshBG();
				});
			}
			layerList.Show();
			return false;
		}, owner);
		p.TrySetAct("actChangeShadowStrength", () =>
		{
			UIContextMenu uIContextMenu = EClass.ui.CreateContextMenuInteraction();
			uIContextMenu.AddSlider("adjustment", (float a) => a + "%", EClass._map.config.shadowStrength * 100f, (float b) =>
			{
				EClass._map.config.shadowStrength = b * 0.01f;
				EClass.screen.RefreshAll();
			}, 0f, 400f, isInt: true, hideOther: false);
			uIContextMenu.Show();
			return false;
		}, owner);
		p.TrySetAct("actChangeHeightShadowStrength", () =>
		{
			UIContextMenu uIContextMenu = EClass.ui.CreateContextMenuInteraction();
			uIContextMenu.AddSlider("adjustment", (float a) => a + "%", EClass._map.config.heightLightMod * 1000f, (float b) =>
			{
				EClass._map.config.heightLightMod = b * 0.001f;
			}, 0f, 100f, isInt: true, hideOther: false);
			uIContextMenu.Show();
			return false;
		}, owner);
		p.TrySetAct("actChangeFogDensity", () =>
		{
			LayerList layerList = EClass.ui.AddLayer<LayerList>().SetSize(400f);
			List<FogType> list = Util.EnumToList<FogType>();
			for (int i = 0; i < list.Count; i++)
			{
				layerList.Add((list[i].ToString() == "Blizard") ? "Blizzard" : list[i].ToString(), (int a) =>
				{
					EClass._map.config.fog = list[a];
					EClass.screen.RefreshAll();
				});
			}
			layerList.Show();
			return false;
		}, owner);
		p.TrySetAct("actChangeSkyColor", () =>
		{
			//IL_0019: Unknown result type (might be due to invalid IL or missing references)
			//IL_0032: Unknown result type (might be due to invalid IL or missing references)
			EClass.ui.AddLayer<LayerColorPicker>().SetColor(EClass._map.config.colorScreen.Get(), new Color(0f, 0f, 0f, 0f), (PickerState state, Color _c) =>
			{
				//IL_000f: Unknown result type (might be due to invalid IL or missing references)
				EClass._map.config.colorScreen.Set(_c);
				EClass.screen.RefreshGrading();
			});
			return false;
		}, owner);
		p.TrySetAct("actChangeSeaColor", () =>
		{
			//IL_0019: Unknown result type (might be due to invalid IL or missing references)
			//IL_0032: Unknown result type (might be due to invalid IL or missing references)
			EClass.ui.AddLayer<LayerColorPicker>().SetColor(EClass._map.config.colorSea.Get(), new Color(0f, 0f, 0f, 0f), (PickerState state, Color _c) =>
			{
				//IL_000f: Unknown result type (might be due to invalid IL or missing references)
				EClass._map.config.colorSea.Set(_c);
				EClass.screen.RefreshGrading();
			});
			return false;
		}, owner);
		bool flag = !EClass._map.IsIndoor || EClass._zone is Zone_Tent;
		if (EClass._map.config.reverseRoof)
		{
			flag = !flag;
		}
		p.TrySetAct("actToggleMapRoof".lang((flag ? "on" : "off").lang()), () =>
		{
			EClass._map.config.reverseRoof = !EClass._map.config.reverseRoof;
			SE.ClickOk();
			return false;
		}, owner);
	}
}
