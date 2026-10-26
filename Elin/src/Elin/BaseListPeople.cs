using System;
using System.Collections.Generic;
using System.Linq;
using UnityEngine;

public class BaseListPeople : ListOwner<Chara, ItemGeneral>
{
	public Chara owner;

	public FactionMemberType memberType;

	public new LayerPeople layer => base.layer as LayerPeople;

	public override string IdHeaderRow => "HeaderRowPeople";

	public virtual bool ShowCharaSheet => false;

	public virtual bool ShowShowMode => false;

	public virtual LayerPeople.ShowMode ShowMode => layer.showMode;

	public virtual bool ShowGoto => false;

	public virtual bool ShowHome => false;

	public virtual bool IsDisabled(Chara c)
	{
		if (!c.isDead && c.memberType != FactionMemberType.Guest)
		{
			return !c.IsInHomeZone();
		}
		return false;
	}

	public override void List()
	{
		list.callbacks = new UIList.Callback<Chara, ItemGeneral>
		{
			onInstantiate = (Chara a, ItemGeneral b) =>
			{
			},
			onRedraw = (Chara a, ItemGeneral b, int i) =>
			{
				b.SetChara(a, this);
				OnInstantiate(a, b);
				b.Build();
			},
			onClick = (Chara c, ItemGeneral i) =>
			{
				OnClick(c, i);
			},
			onSort = (Chara a, UIList.SortMode m) =>
			{
				a.SetSortVal(m);
				return -a.sortVal;
			},
			onList = (UIList.SortMode m) =>
			{
				OnList();
			},
			onRefresh = null
		};
		list.List();
	}

	public override void OnInstantiate(Chara a, ItemGeneral b)
	{
		SetSubText(a, b);
		if (ShowHome)
		{
			if (a.IsPCFaction)
			{
				Sprite icon = a.affinity.GetIcon();
				if (Object.op_Implicit((Object)(object)icon))
				{
					Util.Instantiate<UIItem>("UI/Element/Grid/Attach/affinity", (Component)(object)b).image1.sprite = icon;
				}
			}
			AddSubButtonWork(b, a);
			Room room = a.FindRoom();
			TraitBed bed = a.FindBed();
			UIButton uIButton = b.AddSubButton(EClass.core.refs.icons.home, () =>
			{
				if (room == null)
				{
					SE.BeepSmall();
				}
				else
				{
					EClass.pc.SetAI(new AI_Goto(room.GetRandomFreePos(), 1));
					layer.Close();
				}
			}, null, (UITooltip t) =>
			{
				t.note.Clear();
				t.note.AddHeader("infoHome".lang((room != null) ? room.Name : "none".lang()));
				t.note.AddTopic("TopicLeft", "infoBed".lang(), (bed != null) ? bed.Name.ToTitleCase() : "none".lang());
				t.note.Build();
				if (room != null)
				{
					EClass.core.actionsNextFrame.Add(() =>
					{
					});
				}
			}, "home");
			uIButton.icon.SetAlpha((bed != null) ? 1f : 0.4f);
			((Component)(object)uIButton).SetActive(enable: true);
			if (a.IsPCFaction)
			{
				UIButton sub2 = null;
				sub2 = b.AddSubButton(EClass.core.refs.icons.sharedEquip, () =>
				{
					a.SetInt(113, (a.GetInt(113) == 0) ? 1 : 0);
					SE.Tab();
					sub2.icon.SetAlpha((a.GetInt(113) == 1) ? 0.4f : 1f);
					UIButton.TryShowTip();
				}, null, (UITooltip t) =>
				{
					t.note.Clear();
					t.note.AddHeader("infoSharedEquip".lang((a.GetInt(113) == 1) ? "none".lang() : "infoSharedEquip_on".lang()));
					t.note.Build();
				}, "sharedEquip");
				sub2.icon.SetAlpha((a.GetInt(113) == 1) ? 0.4f : 1f);
				((Component)(object)sub2).SetActive(enable: true);
			}
			else
			{
				((Component)(object)b.AddSubButton(EClass.core.refs.icons.sharedEquip, null, null, null, "sharedEquip")).SetActive(enable: false);
			}
		}
		else
		{
			((Component)(object)b.AddSubButton(EClass.core.refs.icons.work, null, null, null, "room")).SetActive(enable: false);
			((Component)(object)b.AddSubButton(EClass.core.refs.icons.home, null, null, null, "home")).SetActive(enable: false);
			((Component)(object)b.AddSubButton(EClass.core.refs.icons.sharedEquip, null, null, null, "sharedEquip")).SetActive(enable: false);
		}
		if (ShowCharaSheet && EClass.debug.showExtra)
		{
			b.AddSubButton(EClass.core.refs.icons.inspect, () =>
			{
				SE.Play("pop_paper");
				LayerChara layerChara = EClass.ui.AddLayerDontCloseOthers<LayerChara>();
				layerChara.windows[0].SetRect(EClass.core.refs.rects.center);
				layerChara.SetChara(a);
			}, "charaInfo", null, "sheet");
		}
		if (IsDisabled(a))
		{
			((Component)(object)b).GetOrCreate<CanvasGroup>().alpha = 0.6f;
			return;
		}
		CanvasGroup component = ((Component)b).GetComponent<CanvasGroup>();
		if (Object.op_Implicit((Object)(object)component))
		{
			component.alpha = 1f;
		}
	}

	public void AddSubButtonWork(ItemGeneral b, Chara a)
	{
		BaseArea roomWork = a.GetRoomWork();
		bool flag = true;
		foreach (Hobby item in a.ListWorks().Concat(a.ListHobbies()))
		{
			if (item.GetEfficiency(a) <= 0)
			{
				flag = false;
				break;
			}
		}
		UIButton uIButton = b.AddSubButton(EClass.core.refs.icons.work, () =>
		{
			if (roomWork == null)
			{
				SE.BeepSmall();
			}
			else
			{
				EClass.pc.SetAI(new AI_Goto(roomWork.GetRandomFreePos(), 1));
				layer.Close();
			}
		}, null, (UITooltip t) =>
		{
			WriteHobbies(t, a, roomWork);
		}, "room");
		uIButton.icon.SetAlpha(flag ? 1f : 0.4f);
		((Component)(object)uIButton).SetActive(enable: true);
	}

	public void WriteHobbies(UITooltip t, Chara a, BaseArea roomWork)
	{
		t.note.Clear();
		t.note.AddHeader("infoWork".lang((roomWork != null) ? roomWork.Name : "none".lang()));
		foreach (Hobby item in a.ListWorks())
		{
			AddText(item, "work", a.source.works.Contains(item.source.alias));
		}
		foreach (Hobby item2 in a.ListHobbies())
		{
			AddText(item2, "hobby", a.source.hobbies.Contains(item2.source.alias));
		}
		if (a.IsPCParty)
		{
			t.note.Space(8);
			t.note.AddText("workNotActive_party".lang(), FontColor.Warning);
		}
		if (a.IsPCFactionOrMinion && !a.trait.IsCountAsResident)
		{
			t.note.AddText("notCountResident".lang(), FontColor.Good);
		}
		t.note.Build();
		void AddText(Hobby h, string lang, bool fix)
		{
			int efficiency = h.GetEfficiency(a);
			string text = h.Name;
			if (fix)
			{
				text += "*";
			}
			text = text.TagColor((efficiency == 0) ? FontColor.Warning : FontColor.Good);
			string[] array = Lang.GetList("work_lv");
			string text2 = array[Mathf.Clamp(efficiency / 50, (efficiency != 0) ? 1 : 0, array.Length - 1)];
			t.note.AddTopic("TopicLeft", lang.lang(), text + " (" + text2 + ")");
			if (!h.source.destTrait.IsEmpty())
			{
				bool flag = EClass._map.FindThing(Type.GetType("Trait" + h.source.destTrait + ", Elin"), a) != null;
				List<CardRow> list = EClass.sources.cards.rows.Where((CardRow cardRow2) => cardRow2.trait.Length != 0 && Type.GetType("Trait" + h.source.destTrait).IsAssignableFrom(Type.GetType("Trait" + cardRow2.trait[0]))).ToList();
				list.Sort((CardRow cardRow2, CardRow b) => cardRow2.LV - b.LV);
				CardRow cardRow = list[0];
				t.note.AddText("NoteText_small", "・ " + "workDestTrait".lang(cardRow.GetName().ToTitleCase().TagColor(flag ? FontColor.Good : FontColor.Warning)));
			}
			if (efficiency == 0)
			{
				t.note.AddText("NoteText_small", "・ " + "workNotActive".lang());
			}
			else
			{
				for (int num = 0; num < h.source.things.Length; num += 2)
				{
					float num2 = Mathf.Max(1f, (float)((long)h.source.things[num + 1].ToInt() * (long)efficiency * a.homeBranch.GetProductBonus(a) / 100 / 1000));
					string text3 = h.source.things[num];
					string s = (text3.StartsWith("#") ? EClass.sources.categories.map[text3.Replace("#", "")].GetName() : EClass.sources.cards.map[h.source.things[num]].GetName());
					if (h.source.alias == "Breeding")
					{
						num2 = a.race.breeder * 100 / 2500;
						num2 = num2 * (float)((!(text3 == "_egg")) ? 1 : 2) / 3f;
						if (a.race.breeder > 0 && num2 <= 0f)
						{
							num2 = 1f;
						}
					}
					num2 = (float)Math.Round(num2, 1);
					t.note.AddText("NoteText_small", "・ " + "work_produce".lang(s.ToTitleCase(), num2.ToString() ?? ""));
				}
				if (!h.source.elements.IsEmpty())
				{
					for (int num3 = 0; num3 < h.source.elements.Length; num3 += 2)
					{
						SourceElement.Row row = EClass.sources.elements.map[h.source.elements[num3]];
						int num4 = h.source.elements[num3 + 1];
						float num5 = ((num4 < 0 || row.id == 2115 || row.id == 2207) ? ((float)(num4 / 10)) : Mathf.Max((float)((h.GetEfficiency(a) > 0) ? 1 : 0), (float)((long)num4 * (long)h.GetEfficiency(a) * a.homeBranch.efficiency / 100 / 1000)));
						t.note.AddText("NoteText_small", "・ " + "workBonus_skill".lang(row.GetName().ToTitleCase(), ((num4 > 0) ? "+" : "") + num5) + ((row.id == 2115 || row.id == 2207) ? (" " + "fixedFactionSkill".lang()) : ""), (num4 >= 0) ? FontColor.Default : FontColor.Bad);
					}
				}
				string[] array2 = h.source.GetDetail().SplitNewline();
				foreach (string text4 in array2)
				{
					if (!text4.IsEmpty())
					{
						t.note.AddText("NoteText_small", "・ " + text4);
					}
				}
			}
			t.note.Space(1);
		}
	}

	public virtual void SetSubText(Chara a, ItemGeneral b)
	{
		switch (ShowMode)
		{
		case LayerPeople.ShowMode.Race:
			b.SetSubText(a.race.GetName().ToTitleCase(wholeText: true), 300, FontColor.Default, (TextAnchor)3);
			break;
		case LayerPeople.ShowMode.Job:
			b.SetSubText(a.job.GetName().ToTitleCase(wholeText: true), 300, FontColor.Default, (TextAnchor)3);
			break;
		case LayerPeople.ShowMode.Work:
		{
			string text = a.GetTextWork(simple: true) + "," + a.GetTextHobby(simple: true);
			b.SetSubText(text.TrimEnd(','), 300, FontColor.Default, (TextAnchor)3);
			break;
		}
		}
	}

	public override void OnClick(Chara c, ItemGeneral i)
	{
		if (!c.IsAliveInCurrentZone)
		{
			if (c.currentZone != EClass._zone)
			{
				Msg.Say("isIn", c, (c.currentZone == null) ? "???" : c.currentZone.Name);
			}
			SE.BeepSmall();
			return;
		}
		UIContextMenu uIContextMenu = EClass.ui.CreateContextMenuInteraction().SetHighlightTarget(i);
		if (c.IsGuest())
		{
			uIContextMenu.AddButton("findMember", () =>
			{
				EClass.pc.SetAI(new AI_Goto(c, 1));
				layer.Close();
			});
		}
		else if (c.IsHomeMember())
		{
			if (!c.IsPC)
			{
				uIContextMenu.AddButton("findMember", () =>
				{
					EClass.pc.SetAI(new AI_Goto(c, 1));
					layer.Close();
				});
			}
			uIContextMenu.AddButton("changeName", () =>
			{
				Dialog.InputName("dialogChangeName", c.c_altName.IsEmpty(c.NameSimple), (bool cancel, string text) =>
				{
					if (!cancel)
					{
						if (text == "*r")
						{
							text = NameGen.getRandomName(false);
						}
						c.c_altName = text;
						layer.OnSwitchContent(layer.windows[0]);
					}
				});
			});
			if (c != EClass.pc)
			{
				if (c.sourceCard.idActor.IsEmpty())
				{
					if (c.pccData == null)
					{
						uIContextMenu.AddButton("editPCC", () =>
						{
							EClass.ui.AddLayer<LayerEditPortrait>().Activate(c);
						});
						if (!c.IsPC)
						{
							uIContextMenu.AddButton("editSkin", () =>
							{
								LayerEditSkin layerEditSkin = EClass.ui.AddLayer<LayerEditSkin>();
								layerEditSkin.SetOnKill(() =>
								{
									list.Refresh();
								});
								layerEditSkin.Activate(c);
							});
						}
						uIContextMenu.AddButton("togglePCC", () =>
						{
							bool isSynced = c.isSynced;
							c.pccData = PCCData.Create(c.IDPCCBodySet);
							c.pccData.Randomize(c.IDPCCBodySet, (PCCGenProfile)null, true);
							if (isSynced)
							{
								c.renderer.OnLeaveScreen();
							}
							EClass.scene.syncList.Remove(c.renderer);
							c._CreateRenderer();
							if (isSynced)
							{
								EClass.scene.syncList.Add(c.renderer);
								c.renderer.OnEnterScreen();
							}
							list.Refresh();
							SE.Click();
							WidgetRoster.SetDirty();
						});
					}
					else
					{
						uIContextMenu.AddButton("editPCC", () =>
						{
							EClass.ui.AddLayer<LayerEditPCC>("LayerPCC/LayerEditPCC").Activate(c, (Mode)0);
						});
						uIContextMenu.AddButton("togglePCC", () =>
						{
							bool isSynced = c.isSynced;
							if (isSynced)
							{
								c.renderer.OnLeaveScreen();
							}
							EClass.scene.syncList.Remove(c.renderer);
							c.pccData = null;
							c._CreateRenderer();
							if (isSynced)
							{
								EClass.scene.syncList.Add(c.renderer);
								c.renderer.OnEnterScreen();
							}
							list.Refresh();
							WidgetRoster.SetDirty();
						});
					}
				}
				if (c.homeBranch == EClass.Branch)
				{
					uIContextMenu.AddButton("makeMaid", () =>
					{
						if (EClass.Branch.uidMaid == c.uid)
						{
							EClass.Branch.uidMaid = 0;
						}
						else
						{
							EClass.Branch.uidMaid = c.uid;
						}
						list.Refresh();
						SE.Click();
					});
				}
				int num = c.GetInt(36);
				bool isLivestockTimerOn = memberType == FactionMemberType.Default && !EClass.world.date.IsExpired(num);
				int remainingHours = EClass.world.date.GetRemainingHours(num);
				if (!c.IsPCParty)
				{
					UIContextMenu uIContextMenu2 = uIContextMenu;
					string idLang;
					if (c.memberType == FactionMemberType.Livestock)
					{
						idLang = "daMakeResident";
					}
					else
					{
						idLang = (isLivestockTimerOn ? "daMakeLivestock2".lang(Date.GetText(remainingHours)) : "daMakeLivestock");
					}
					uIContextMenu2.AddButton(idLang, () =>
					{
						if (isLivestockTimerOn)
						{
							SE.Beep();
						}
						else
						{
							if (c.memberType == FactionMemberType.Livestock)
							{
								c.SetInt(36, EClass.world.date.GetRaw() + 14400);
							}
							EClass.Branch.ChangeMemberType(c, (c.memberType != FactionMemberType.Livestock) ? FactionMemberType.Livestock : FactionMemberType.Default);
							foreach (ListOwner owner in layer.multi.owners)
							{
								owner.RefreshTab();
							}
							List();
							SE.Click();
						}
					});
				}
				uIContextMenu.AddButton("addToReserve".lang() + " (" + EClass.Home.listReserve.Count + "/" + EClass.Home.GetMaxReserve() + ")", () =>
				{
					if (EClass.Home.listReserve.Count >= EClass.Home.GetMaxReserve())
					{
						SE.Beep();
						Msg.Say("reserveLimit");
						return;
					}
					SE.MoveZone();
					EClass.Home.AddReserve(c);
					list.List();
					foreach (ListOwner owner2 in layer.multi.owners)
					{
						owner2.RefreshTab();
					}
				});
			}
		}
		uIContextMenu.Show();
	}

	public override void OnList()
	{
		if (memberType == FactionMemberType.Guest)
		{
			foreach (Chara chara in EClass._map.charas)
			{
				if (chara.IsGuest())
				{
					list.Add(chara);
				}
			}
			return;
		}
		foreach (Chara member in EClass.Branch.members)
		{
			if (member.memberType == memberType && !member.isSummon)
			{
				list.Add(member);
			}
		}
		foreach (Chara member2 in EClass.pc.party.members)
		{
			if (member2.memberType == memberType && !list.Contains(member2))
			{
				list.Add(member2);
			}
		}
	}

	public override void OnRefreshMenu()
	{
		WindowMenu menuLeft = window.menuLeft;
		menuLeft.Clear();
		if (!main)
		{
			return;
		}
		menuLeft.AddButton2Line("sort", () => list.sortMode.ToString(), (UIButton b) =>
		{
			list.NextSort();
		});
		if (ShowShowMode)
		{
			Lang.GetList("info_people");
			menuLeft.AddButton2Line("info", () => "show" + layer.showMode, (UIButton b) =>
			{
				layer.showMode = layer.showMode.NextEnum();
				List();
			});
		}
	}
}
