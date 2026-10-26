using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

public class WidgetDate : Widget
{
	public class Extra
	{
		public bool date;

		public bool realDate;

		public bool period;

		public bool room;

		public bool clock;

		public bool loc;

		public bool weather;
	}

	public static WidgetDate Instance;

	public Text textTime;

	public Text textLevel;

	public RectTransform rectClock;

	public RectTransform rectFieldEffect;

	public GridLayoutGroup gridFieldEffect;

	public Image imageHour;

	public Color colorFestival;

	public UIButton moldButtonFieldEffect;

	public Extra extra => config.extra as Extra;

	public override object CreateExtra()
	{
		return new Extra();
	}

	public override void OnActivate()
	{
		Instance = this;
		_Refresh();
		((MonoBehaviour)this).InvokeRepeating("_Refresh", 0.1f, 0.1f);
	}

	public void _Refresh()
	{
		//IL_01db: Unknown result type (might be due to invalid IL or missing references)
		//IL_0208: Unknown result type (might be due to invalid IL or missing references)
		//IL_049a: Unknown result type (might be due to invalid IL or missing references)
		//IL_0524: Unknown result type (might be due to invalid IL or missing references)
		//IL_0514: Unknown result type (might be due to invalid IL or missing references)
		//IL_05b7: Unknown result type (might be due to invalid IL or missing references)
		//IL_05fb: Unknown result type (might be due to invalid IL or missing references)
		if (EMono.game.activeZone == null)
		{
			return;
		}
		string text = "";
		GameDate date = EMono.world.date;
		text += (extra.date ? EMono.world.date.GetText(Date.TextFormat.Widget) : "");
		if (extra.period)
		{
			text = text + " (" + EMono.world.date.periodOfDay.ToString().lang() + ") ";
		}
		text += (extra.realDate ? (" (" + DateTime.Now.ToString("H:mm") + ") ") : "");
		if (extra.loc)
		{
			text = text + " " + EMono._zone.NameWithLevel;
			if (EMono._zone is Zone_Dungeon)
			{
				text += EMono._zone.TextDangerLv;
			}
			if (EMono._zone.isClaimable && !EMono._zone.IsPCFaction)
			{
				text += " (";
				List<Element> list = EMono._zone.ListLandFeats();
				foreach (Element item in list)
				{
					if (item != list[0])
					{
						text += ", ";
					}
					text += item.Name;
				}
				text += ")";
			}
		}
		if (EMono._zone.idCurrentSubset != null)
		{
			text += (" (" + (EMono._zone.idExport + "_" + EMono._zone.idCurrentSubset).lang() + ")").TagColor(colorFestival);
		}
		if (EMono._zone.isPeace)
		{
			text = text + " " + "zone_peace".lang().TagColor(colorFestival);
		}
		if (EMono.debug.showExtra)
		{
			text = text + " <size=12>(" + ((Object)EMono._zone.biome).name + "/Lv:" + EMono._zone.lv + "/Danger:" + EMono._zone.DangerLv + "/_danger:" + EMono._zone._dangerLv + "/elec:" + EMono._zone.electricity + ")</size>";
			if (EMono._zone.IsInstance)
			{
				text += "Instance";
			}
		}
		if (extra.weather)
		{
			text = text + " - " + EMono.world.weather.GetName();
		}
		if (extra.room && EMono.pc.IsInActiveZone && EMono._zone.IsPCFaction)
		{
			Room room = EMono.pc.Cell.room;
			if (room != null)
			{
				text = text + " (" + room.Name + ")";
			}
			if (EMono.pc.pos.area != null)
			{
				text = text + " (" + EMono.pc.pos.area.Name + ")";
			}
		}
		text += EMono._zone.TextWidgetDate;
		foreach (ZoneEvent item2 in EMono._zone.events.list)
		{
			text += item2.TextWidgetDate;
		}
		if (EMono.game.IsSurvival)
		{
			text += "raid_till".lang(EMono.game.survival.flags.raidLv.ToString() ?? "", (EMono.game.survival.gateZone != null) ? EMono.game.survival.gateZone.NameWithDangerLevel : "???");
		}
		if (EMono.Branch != null && EMono.Branch.luckyMonth)
		{
			text = text + " " + "lucky_month".lang().TagColor(Msg.colors.colors["save"]);
		}
		if (EMono.debug.enable)
		{
			text += " *DEBUG MODE*";
		}
		textTime.text = text;
		((Component)(object)rectClock).SetActive(extra.clock);
		if (extra.clock)
		{
			((Component)imageHour).transform.localEulerAngles = new Vector3(0f, 0f, (float)(-date.hour * 30 + 90));
		}
		_ = ((Component)this).transform.position.x / (float)Screen.width;
		bool flag = config.pivot == RectPosition.BottomRIGHT || config.pivot == RectPosition.TopRIGHT || config.pivot == RectPosition.Right;
		((Component)(object)this).Rect().SetPivot(flag ? 1 : 0, 0f);
		rectClock.SetAnchor(flag ? 1 : 0, 1f, flag ? 1 : 0, 1f);
		rectClock.anchoredPosition = new Vector2((float)(flag ? (-60) : 60), -75f);
		rectFieldEffect.SetAnchor(flag ? 1 : 0, 1f, flag ? 1 : 0, 1f);
		rectFieldEffect.anchoredPosition = new Vector2((float)(flag ? (-120) : 120), -75f);
		gridFieldEffect.startCorner = (Corner)(flag ? 1 : 0);
		((LayoutGroup)gridFieldEffect).childAlignment = (TextAnchor)(flag ? 2 : 0);
		foreach (UIButton componentsInDirectChild in ((Component)(object)gridFieldEffect).GetComponentsInDirectChildren<UIButton>(true))
		{
			if (!(componentsInDirectChild.refObj is FieldEffect fieldEffect) || fieldEffect.owner != EMono._zone.fieldElements || fieldEffect.Value == 0)
			{
				Object.DestroyImmediate((Object)(object)((Component)componentsInDirectChild).gameObject);
			}
		}
		foreach (Element e in EMono._zone.fieldElements.dict.Values)
		{
			FieldEffect f = e as FieldEffect;
			if ((Object)(object)f.button == (Object)null)
			{
				UIButton uIButton = Util.Instantiate<UIButton>(moldButtonFieldEffect, (Component)(object)gridFieldEffect);
				f.button = uIButton;
				uIButton.refObj = e;
			}
			f.button.icon.sprite = f.GetSprite();
			f.button.SetTooltip("note", (UITooltip t) =>
			{
				e.WriteNote(t.note, EMono._zone.fieldElements, (UINote n) =>
				{
					e._WriteNote(t.note, EMono.pc, f);
				});
			});
		}
		((Component)(object)textTime).RebuildLayout();
	}

	public override void OnChangePivot()
	{
		_Refresh();
	}

	public static void Refresh()
	{
		if (Object.op_Implicit((Object)(object)Instance))
		{
			Instance._Refresh();
		}
	}

	public override void OnSetContextMenu(UIContextMenu m)
	{
		UIContextMenu uIContextMenu = m.AddChild("setting");
		uIContextMenu.AddToggle("showPeriodOfDay", extra.period, (bool a) =>
		{
			extra.period = a;
			_Refresh();
		});
		uIContextMenu.AddToggle("showRealDate", extra.realDate, (bool a) =>
		{
			extra.realDate = a;
			_Refresh();
		});
		uIContextMenu.AddToggle("showRoom", extra.room, (bool a) =>
		{
			extra.room = a;
			_Refresh();
		});
		uIContextMenu.AddToggle("showClock", extra.clock, (bool a) =>
		{
			extra.clock = a;
			_Refresh();
		});
		uIContextMenu.AddToggle("showLoc", extra.loc, (bool a) =>
		{
			extra.loc = a;
			_Refresh();
		});
		uIContextMenu.AddToggle("showWeather", extra.weather, (bool a) =>
		{
			extra.weather = a;
			_Refresh();
		});
		SetBaseContextMenu(m);
	}
}
