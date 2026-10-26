using System;
using System.Collections.Generic;
using UnityEngine.UI;

public class TraitMoongateEx : TraitMoongate
{
	public override bool OnUse(Chara c)
	{
		if (EClass.core.version.demo)
		{
			Msg.SayNothingHappen();
			return false;
		}
		Core.TryWarnMod(() =>
		{
			_OnUse();
		}, warn: false);
		return false;
	}

	public void _OnUse()
	{
		List<MapMetaData> list = ListSavedUserMap();
		list.ForeachReverse((MapMetaData m) =>
		{
			if (EClass.core.config.net.noAdult && m.tag.HasTag("adult"))
			{
				list.Remove(m);
			}
		});
		if (list.Count == 0)
		{
			EClass.pc.SayNothingHappans();
			return;
		}
		foreach (MapMetaData item in list)
		{
			bool flag = false;
			foreach (string item2 in EClass.player.favMoongate)
			{
				_ = item2;
				if (EClass.player.favMoongate.Contains(item.id))
				{
					flag = true;
					break;
				}
			}
			if (!flag)
			{
				EClass.player.favMoongate.Remove(item.id);
			}
		}
		Sort();
		LayerList layer = null;
		bool skipDialog = false;
		layer = EClass.ui.AddLayer<LayerList>().SetList2(list, (MapMetaData a) => a.name, (MapMetaData a, ItemGeneral b) =>
		{
			LoadMap(a);
		}, (MapMetaData a, ItemGeneral b) =>
		{
			b.AddSubButton(EClass.core.refs.icons.trash, () =>
			{
				if (skipDialog)
				{
					func();
				}
				else
				{
					Dialog.Choice("dialogDeleteGame", (Dialog d) =>
					{
						d.AddButton("yes".lang(), () =>
						{
							func();
						});
						d.AddButton("yesAndSkip".lang(), () =>
						{
							func();
							skipDialog = true;
						});
						d.AddButton("no".lang());
					});
				}
			});
			UIButton uIButton = b.AddSubButton(EClass.core.refs.icons.fav, () =>
			{
				SE.ClickGeneral();
				EClass.player.ToggleFavMoongate(a.id);
				Sort();
				EClass.ui.FreezeScreen(0.1f);
				layer.list.List();
			});
			uIButton.icon.SetAlpha(EClass.player.favMoongate.Contains(a.id) ? 1f : 0.3f);
			((Graphic)uIButton.icon).SetNativeSize();
			void func()
			{
				IO.DeleteFile(a.path);
				list.Remove(a);
				EClass.ui.FreezeScreen(0.1f);
				layer.list.List();
				SE.Trash();
			}
		}).SetSize(500f)
			.SetTitles("wMoongate") as LayerList;
		static DateTime GetDate(MapMetaData meta)
		{
			int num = EClass.player.favMoongate.IndexOf(meta.id);
			if (num == -1)
			{
				return meta.date;
			}
			return meta.date + new TimeSpan(-3650 - num, 0, 0, 0, 0);
		}
		void Sort()
		{
			list.Sort((MapMetaData a, MapMetaData b) => DateTime.Compare(GetDate(a), GetDate(b)));
		}
	}
}
