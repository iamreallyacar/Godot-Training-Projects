using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using HeathenEngineering.SteamworksIntegration;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.Events;
using UnityEngine.UI;

public class LayerMod : ELayer
{
	private sealed class PreviewEntry
	{
		public Sprite sprite;

		public bool ownsTexture;

		public PreviewType kind;
	}

	private sealed class HoverRelay : MonoBehaviour, IPointerEnterHandler, IEventSystemHandler
	{
		public Action onEnter;

		public void OnPointerEnter(PointerEventData eventData)
		{
			onEnter?.Invoke();
		}
	}

	private const string urlWorkshopItem = "https://steamcommunity.com/sharedfiles/filedetails/?id=";

	public static LayerMod Instance;

	public UIList list;

	public UIList list2;

	public UIText textRestart;

	public UIText textNoResult;

	public UIButton toggleDisableMods;

	public UIButton buttonClearSearch;

	public InputField inputSearch;

	public UIScrollView panelScroll;

	public UIHeader panelHeader;

	public UINote panelNote;

	public UIItem infoTitle;

	public UIItem infoPreview;

	public UIItem infoPreviewNote;

	public UIItem infoAuthor;

	public UIItem infoVersion;

	public UIItem infoId;

	public UIItem infoWorkshop;

	public UIItem infoStatus;

	public UIItem infoProblems;

	public UIItem infoTags;

	public UIItem infoRequires;

	public UIItem infoIncompatible;

	public UIItem infoLoadAfter;

	public UIItem infoLoadBefore;

	public UIItem infoDescription;

	public GameObject infoSpace;

	public Sprite spriteNoPreview;

	private UIButton buttonFilter;

	private UIButton buttonCollapse;

	private BaseModPackage panelTarget;

	private float timerSearch;

	private bool wasSearchFocused;

	private string lastSearch = "";

	private string[] searchTerms = Array.Empty<string>();

	private Filter filterMode;

	private readonly Dictionary<BaseModPackage, string> searchCache = new Dictionary<BaseModPackage, string>();

	private readonly Dictionary<BaseModPackage, PreviewEntry> previews = new Dictionary<BaseModPackage, PreviewEntry>();

	public ModManager manager => ELayer.core.mods;

	public bool HasFilter
	{
		get
		{
			//IL_000a: Unknown result type (might be due to invalid IL or missing references)
			//IL_0010: Invalid comparison between Unknown and I4
			if (searchTerms.Length == 0)
			{
				return (int)filterMode > 0;
			}
			return true;
		}
	}

	private void Move(object row, int a)
	{
		List<object> items = list.items;
		int num = items.IndexOf(row);
		if (a > 0 && row is ModGroup { collapsed: false } modGroup)
		{
			a += Members(modGroup).Count;
		}
		if (num < 0 || num + a < 0 || num + a >= items.Count)
		{
			SE.BeepSmall();
			return;
		}
		object obj = items[num + a];
		ModGroup modGroup2;
		bool num2;
		if (!HasFilter && row is BaseModPackage baseModPackage)
		{
			modGroup2 = (obj as BaseModPackage)?.group;
			if (a <= 0)
			{
				if (baseModPackage.group == null)
				{
					num2 = modGroup2 != null;
					goto IL_00b8;
				}
			}
			else if (baseModPackage.group != null)
			{
				num2 = modGroup2 != baseModPackage.group;
				goto IL_00b8;
			}
		}
		goto IL_00de;
		IL_00b8:
		if (num2)
		{
			if (a > 0)
			{
				LeaveGroup(baseModPackage);
			}
			baseModPackage.group = ((a > 0) ? null : modGroup2);
			OnReorder();
			return;
		}
		goto IL_00de;
		IL_00de:
		MoveTo(row, obj);
	}

	private void MoveTo(object row, object target)
	{
		List<BaseModPackage> packages = ((BaseModManager)(object)manager).packages;
		List<ModGroup> emptyGroups = manager.emptyGroups;
		List<object> items = this.list.items;
		ModGroup modGroup = row as ModGroup;
		BaseModPackage baseModPackage = target as BaseModPackage;
		ModGroup modGroup2 = (target as ModGroup) ?? ((modGroup == null) ? null : baseModPackage?.group);
		if (target == null || target == row || (baseModPackage != null && baseModPackage.builtin) || (modGroup != null && modGroup == modGroup2))
		{
			SE.BeepSmall();
			RefreshLists();
			return;
		}
		bool flag = items.IndexOf(row) < items.IndexOf(target);
		List<BaseModPackage> block = ((modGroup != null) ? Members(modGroup) : new List<BaseModPackage> { (BaseModPackage)row });
		bool flag2 = emptyGroups.Contains(modGroup2);
		if (block.Count == 0)
		{
			(BaseModPackage, int) tuple = (modGroup.after, emptyGroups.IndexOf(modGroup));
			emptyGroups.Remove(modGroup);
			if (flag2)
			{
				modGroup.after = modGroup2.after;
				emptyGroups.Insert(emptyGroups.IndexOf(modGroup2) + (flag ? 1 : 0), modGroup);
			}
			else
			{
				List<BaseModPackage> list = ((modGroup2 != null) ? Members(modGroup2) : null);
				BaseModPackage edge;
				if (list == null || list.Count <= 0)
				{
					edge = baseModPackage;
				}
				else
				{
					edge = (flag ? list[^1] : list[0]);
				}
				modGroup.after = (flag ? edge : packages.TakeWhile((BaseModPackage p) => p != edge).LastOrDefault((BaseModPackage p) => !p.builtin));
				emptyGroups.Insert(GetGroupIndex(modGroup.after, !flag), modGroup);
			}
			BaseModPackage after = modGroup.after;
			int num = emptyGroups.IndexOf(modGroup);
			var (baseModPackage2, num2) = tuple;
			if (after == baseModPackage2 && num == num2)
			{
				SE.BeepSmall();
				RefreshLists();
			}
			else
			{
				OnReorder(restart: false);
			}
			return;
		}
		bool flag3 = ((modGroup == null) & flag) && (flag2 || (modGroup2 != null && !modGroup2.collapsed));
		ModGroup modGroup3;
		if (modGroup != null)
		{
			modGroup3 = block[0].group;
		}
		else if (modGroup2 == null)
		{
			modGroup3 = baseModPackage.group;
		}
		else
		{
			modGroup3 = (flag3 ? modGroup2 : null);
		}
		if (modGroup == null && modGroup3 != block[0].group)
		{
			LeaveGroup(block[0]);
		}
		int num3 = packages.IndexOf(block[0]);
		BaseModPackage after2 = packages.TakeWhile((BaseModPackage p) => p != block[0]).LastOrDefault((BaseModPackage p) => !p.builtin);
		foreach (BaseModPackage item in block)
		{
			packages.Remove(item);
		}
		List<BaseModPackage> list2 = ((modGroup2 != null) ? Members(modGroup2) : null);
		bool flag4 = flag && !flag3;
		BaseModPackage baseModPackage3;
		if (list2 == null)
		{
			baseModPackage3 = baseModPackage;
		}
		else if (list2.Count != 0)
		{
			baseModPackage3 = (flag4 ? list2[^1] : list2[0]);
		}
		else
		{
			baseModPackage3 = null;
		}
		int num4;
		if (baseModPackage3 != null)
		{
			num4 = packages.IndexOf(baseModPackage3) + (flag4 ? 1 : 0);
		}
		else if (flag2 && !block.Contains(modGroup2.after))
		{
			num4 = ((modGroup2.after != null) ? (packages.IndexOf(modGroup2.after) + 1) : packages.Count((BaseModPackage p) => p.builtin));
		}
		else
		{
			num4 = num3;
		}
		if (!flag2 && num4 == num3 && modGroup3 == block[0].group)
		{
			SE.BeepSmall();
			RefreshLists();
			return;
		}
		packages.InsertRange(num4, block);
		BaseModPackage baseModPackage4 = (flag2 ? modGroup2.after : null);
		foreach (ModGroup item2 in emptyGroups)
		{
			if (block.Contains(item2.after) && (num4 != num3 || ((flag2 & flag) && emptyGroups.IndexOf(item2) <= emptyGroups.IndexOf(modGroup2))))
			{
				item2.after = after2;
			}
			else if ((((baseModPackage3 != null) & flag4) && item2.after == baseModPackage3) || (flag2 && !flag && item2.after == baseModPackage4 && emptyGroups.IndexOf(item2) >= emptyGroups.IndexOf(modGroup2)))
			{
				item2.after = block[^1];
			}
		}
		block[0].group = modGroup3;
		OnReorder();
	}

	private void OnReorder(bool restart = true)
	{
		SE.Tab();
		if (restart)
		{
			((Component)(object)textRestart).SetActive(enable: true);
		}
		manager.emptyGroups.RemoveAll((ModGroup g) => ((BaseModManager)(object)manager).packages.Any((BaseModPackage p) => p.group == g));
		ELayer.core.mods.SaveLoadOrder();
		RefreshLists();
	}

	public void RefreshLists()
	{
		list.List();
		list2.List();
		if (Object.op_Implicit((Object)(object)textNoResult))
		{
			((Component)(object)textNoResult).SetActive(HasFilter && list.items.Count == 0);
		}
		if (Object.op_Implicit((Object)(object)buttonCollapse))
		{
			((Text)buttonCollapse.mainText).text = (Groups().Any((ModGroup g) => !g.collapsed) ? "mod_group_collapse_all" : "mod_group_expand_all").lang();
			((Component)(object)windows[0].rectBottom).RebuildLayout(recursive: true);
		}
	}

	public override void OnInit()
	{
		//IL_011c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0127: Expected Obj, but got Unknown
		//IL_0140: Unknown result type (might be due to invalid IL or missing references)
		//IL_014b: Expected Obj, but got Unknown
		//IL_0165: Unknown result type (might be due to invalid IL or missing references)
		//IL_0170: Expected Obj, but got Unknown
		//IL_01c9: Unknown result type (might be due to invalid IL or missing references)
		((Component)(object)textRestart).SetActive(enable: false);
		toggleDisableMods.SetToggle(ELayer.config.other.disableMods, (bool on) =>
		{
			ELayer.config.other.disableMods = on;
			ELayer.config.Save();
			((Component)(object)textRestart).SetActive(enable: true);
		});
		Instance = this;
		foreach (BaseModPackage package in ((BaseModManager)(object)manager).packages)
		{
			package.UpdateMeta(updateOnly: true);
			searchCache[package] = ModSearch.BuildText(package);
		}
		list.dragScrollView = ((Component)list).GetComponentInParent<UIScrollView>();
		list.dragViewport = ((Component)(object)windows[0]).Rect();
		list.onDragBegin = (object row) =>
		{
			if (row is ModGroup g)
			{
				SetMembersActive(g, active: false);
			}
		};
		list.callbacks = CreateCallbacks(list, builtin: false);
		list2.callbacks = CreateCallbacks(list2, builtin: true);
		InitSearchUI();
		windows[0].AddBottomButton("mod_preset", ShowPresetMenu);
		windows[0].AddBottomButton("mod_group_new", NewGroup);
		buttonCollapse = windows[0].AddBottomButton("mod_group_collapse_all", CollapseAll);
		((Button)(object)infoPreview.button1).SetOnClick(() =>
		{
			ShowPreview(panelTarget);
		});
		RefreshLists();
		ShowInfo(FirstInfoTarget());
		UIList uIList = list;
		Component mold = list.callbacks.GetMold();
		uIList.dragEdgeSize = ((mold != null) ? mold.Rect().sizeDelta.y : 34f);
	}

	private UIList.Callback<object, ItemMod> CreateCallbacks(UIList target, bool builtin)
	{
		return new UIList.Callback<object, ItemMod>
		{
			onClick = (object a, ItemMod b) =>
			{
			},
			onInstantiate = (object row, ItemMod b) =>
			{
				if (row is ModGroup g)
				{
					SetGroupRow(g, b);
				}
				else
				{
					SetModRow((ModPackage)row, b);
				}
			},
			onList = (UIList.SortMode a) =>
			{
				ModGroup modGroup = null;
				if (!builtin && !HasFilter)
				{
					foreach (ModGroup emptyGroup in manager.emptyGroups)
					{
						if (emptyGroup.after == null)
						{
							target.Add(emptyGroup);
						}
					}
				}
				foreach (BaseModPackage package in ((BaseModManager)(object)manager).packages)
				{
					if (package.builtin == builtin && (builtin || Match(package)))
					{
						if (!HasFilter && package.group != modGroup)
						{
							modGroup = package.group;
							if (modGroup != null)
							{
								target.Add(modGroup);
							}
						}
						if (HasFilter || modGroup == null || !modGroup.collapsed)
						{
							target.Add(package);
						}
						if (!HasFilter)
						{
							foreach (ModGroup emptyGroup2 in manager.emptyGroups)
							{
								if (emptyGroup2.after == package)
								{
									target.Add(emptyGroup2);
								}
							}
						}
					}
				}
			},
			onRefresh = Refresh,
			onDragReorder = (object row, int a) =>
			{
				if (row is ModGroup g)
				{
					SetMembersActive(g, active: true);
				}
				if (a != 0)
				{
					List<object> items = target.items;
					int num = items.IndexOf(row);
					MoveTo(row, items[Mathf.Clamp(num + a, 0, items.Count - 1)]);
				}
			},
			canDragReorder = (object row) => !(row is BaseModPackage baseModPackage) || !baseModPackage.builtin
		};
	}

	private void SetModRow(ModPackage a, ItemMod b)
	{
		//IL_032b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0335: Expected Obj, but got Unknown
		//IL_034c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0356: Expected Obj, but got Unknown
		//IL_01de: Unknown result type (might be due to invalid IL or missing references)
		b.package = (BaseModPackage)(object)a;
		string title = ((((BaseModPackage)(object)a).group != null && !HasFilter) ? "   " : "") + (((BaseModManager)(object)ELayer.core.mods).packages.IndexOf((BaseModPackage)(object)a) + 1) + ". " + (((BaseModPackage)(object)a).isInPackages ? "[Local] " : "") + ((BaseModPackage)(object)a).title.IsEmpty(((BaseModPackage)(object)a).dirInfo.Name);
		UIText mainText = b.buttonActivate.mainText;
		string s = FitTitle(b.buttonActivate.mainText, title);
		FontColor c;
		if (!((BaseModPackage)(object)a).IsValidVersion() || ((BaseModPackage)(object)a).blockedBy != null || !((BaseModPackage)(object)a).langDepError.IsEmpty())
		{
			c = FontColor.Bad;
		}
		else
		{
			c = (((BaseModPackage)(object)a).activated ? FontColor.ButtonGeneral : FontColor.Passive);
		}
		mainText.SetText(s, c);
		((Text)b.buttonActivate.subText).text = ((BaseModPackage)(object)a).version;
		((Text)b.buttonLock.mainText).text = ((BaseModPackage)(object)a).author;
		ItemMod itemMod = ((((BaseModPackage)(object)a).group != null && !HasFilter) ? list.GetPair<ItemMod>((object)((BaseModPackage)(object)a).group) : null);
		((Component)(object)b.imageMember).SetActive(Object.op_Implicit((Object)(object)itemMod));
		if (Object.op_Implicit((Object)(object)itemMod))
		{
			((Graphic)b.imageMember).color = ((Graphic)itemMod.buttonActivate.mainText).color;
		}
		((Component)(object)b.buttonUp).SetActive(!((BaseModPackage)(object)a).builtin);
		((Component)(object)b.buttonDown).SetActive(!((BaseModPackage)(object)a).builtin);
		((Component)(object)b.buttonConfig).SetActive(a.onBuildConfig != null);
		((Button)(object)b.buttonConfig).SetOnClick(() =>
		{
			LayerModConfig.Open(a);
		});
		b.buttonToggle.SetToggle(((BaseModPackage)(object)a).willActivate);
		((Button)(object)b.buttonUp).SetOnClick(() =>
		{
			Move(a, -1);
		});
		((Button)(object)b.buttonDown).SetOnClick(() =>
		{
			Move(a, 1);
		});
		((Component)(object)b.buttonActivate).GetOrCreate<HoverRelay>().onEnter = () =>
		{
			ShowInfo((BaseModPackage)(object)a);
		};
		UIButton bt = b.buttonToggle;
		((Button)(object)bt).SetOnClick(() =>
		{
			((BaseModPackage)(object)a).willActivate = !((BaseModPackage)(object)a).willActivate;
			bt.SetCheck(((BaseModPackage)(object)a).willActivate);
			ELayer.core.mods.SaveLoadOrder();
			((Component)(object)textRestart).SetActive(enable: true);
			if (((BaseModPackage)(object)a).group != null && !HasFilter)
			{
				SetGroupRow(((BaseModPackage)(object)a).group, list.GetPair<ItemMod>((object)((BaseModPackage)(object)a).group));
			}
		});
		((Selectable)bt).interactable = !((BaseModPackage)(object)a).builtin;
		((UnityEvent)((Button)b.buttonActivate).onClick).AddListener((UnityAction)(() =>
		{
			Refresh();
			UIContextMenu uIContextMenu = ELayer.ui.CreateContextMenuInteraction().SetHighlightTarget(b.buttonActivate);
			if (!((BaseModPackage)(object)a).builtin)
			{
				if (ELayer.debug.enable || (!BaseCore.IsOffline && ((BaseModPackage)(object)a).isInPackages && !ELayer.core.version.demo))
				{
					uIContextMenu.AddButton("mod_publish", () =>
					{
						Core.TryWarnUpload(() =>
						{
							Dialog.YesNo("mod_publish_warn".lang(((BaseModPackage)(object)a).title, ((BaseModPackage)(object)a).id, ((BaseModPackage)(object)a).author), () =>
							{
								ELayer.core.steam.CreateUserContent((BaseModPackage)(object)a);
							});
						});
					});
				}
				uIContextMenu.AddButton(((BaseModPackage)(object)a).willActivate ? "mod_deactivate" : "mod_activate", () =>
				{
					SE.Click();
					((BaseModPackage)(object)a).willActivate = !((BaseModPackage)(object)a).willActivate;
					ELayer.core.mods.SaveLoadOrder();
					RefreshLists();
					((Component)(object)textRestart).SetActive(enable: true);
				});
				if (!((BaseModPackage)(object)a).isInPackages && !((EMod)a).workshopId.IsEmpty())
				{
					uIContextMenu.AddButton("mod_convert_local", () =>
					{
						SE.Click();
						string path = PathStringExtension.SanitizeDirectoryName("Mod_" + ((EMod)a).workshopId + "_" + ((BaseModPackage)(object)a).id, '_');
						string text = Path.Combine(BaseModManager.rootMod, path);
						a.CopyContentTo(text);
						ModPackage modPackage = manager.AddPackage(new DirectoryInfo(text), isInPackages: true);
						((BaseModPackage)(object)modPackage).UpdateMeta(true);
						searchCache[(BaseModPackage)(object)modPackage] = ModSearch.BuildText((BaseModPackage)(object)modPackage);
						((BaseModManager)(object)manager).packages.Move((BaseModPackage)(object)modPackage, ((BaseModManager)(object)manager).packages.IndexOf((BaseModPackage)(object)a) - ((BaseModManager)(object)manager).packages.Count + 2);
						((BaseModPackage)(object)modPackage).group = ((BaseModPackage)(object)a).group;
						((BaseModPackage)(object)modPackage).willActivate = false;
						((BaseModPackage)(object)modPackage).activated = false;
						ELayer.core.mods.SaveLoadOrder();
						RefreshLists();
						((Component)(object)textRestart).SetActive(enable: true);
					});
				}
				if (((BaseModPackage)(object)a).isInPackages && ((EMod)a).IsSourceLocalizable)
				{
					uIContextMenu.AddButton("mod_export_text", () =>
					{
						SE.Click();
						string text = ((EMod)a).UpdateSourceLocalizationFile(Lang.langCode, true);
						ELayer.ui.Say(text);
					});
				}
				AddGroupButtons(uIContextMenu, (BaseModPackage)(object)a);
			}
			if (a.onBuildConfig != null)
			{
				uIContextMenu.AddButton("config", () =>
				{
					SE.Click();
					LayerModConfig.Open(a);
				});
			}
			if (ModPreview.FindPreviewFile((BaseModPackage)(object)a) != null || Object.op_Implicit((Object)(object)SteamPreview((BaseModPackage)(object)a)))
			{
				uIContextMenu.AddButton("mod_preview", () =>
				{
					ShowPreview((BaseModPackage)(object)a);
				});
			}
			if (!((EMod)a).workshopId.IsEmpty())
			{
				uIContextMenu.AddButton("mod_info_workshop", () =>
				{
					SE.Click();
					Application.OpenURL("https://steamcommunity.com/sharedfiles/filedetails/?id=" + ((EMod)a).workshopId.Trim());
				});
			}
			if (!((BaseModPackage)(object)a).id.IsEmpty())
			{
				uIContextMenu.AddButton("mod_id_copy", () =>
				{
					SE.Click();
					GUIUtility.systemCopyBuffer = ((BaseModPackage)(object)a).id;
					ELayer.ui.Say("mod_id_copied".lang(((BaseModPackage)(object)a).id));
				});
			}
			uIContextMenu.AddButton("mod_info", () =>
			{
				SE.Click();
				if (!((BaseModPackage)(object)a).dirInfo.Exists)
				{
					SE.BeepSmall();
					ELayer.ui.Say(((BaseModPackage)(object)a).dirInfo.FullName);
				}
				else
				{
					string text = ((BaseModPackage)(object)a).dirInfo.FullName + "/package.xml";
					Util.ShowExplorer(File.Exists(text) ? text : ((BaseModPackage)(object)a).dirInfo.FullName);
				}
			});
			uIContextMenu.Show();
		}));
		((UnityEvent)((Button)b.buttonLock).onClick).AddListener((UnityAction)Refresh);
	}

	private List<BaseModPackage> Members(ModGroup g)
	{
		return ((BaseModManager)(object)manager).packages.Where((BaseModPackage p) => p.group == g).ToList();
	}

	private IEnumerable<ModGroup> Groups()
	{
		return (from p in ((BaseModManager)(object)manager).packages
			select p.@group into g
			where g != null
			select g).Distinct().Concat(manager.emptyGroups);
	}

	private void SetMembersActive(ModGroup g, bool active)
	{
		if (g.collapsed)
		{
			return;
		}
		foreach (BaseModPackage item in Members(g))
		{
			list.GetPair(item).component.SetActive(active);
		}
	}

	private void LeaveGroup(BaseModPackage p)
	{
		ModGroup g = p.group;
		if (g != null && !((BaseModManager)(object)manager).packages.Any((BaseModPackage m) => m != p && m.group == g))
		{
			manager.emptyGroups.Insert(GetGroupIndex(p, last: false), g);
			g.after = ((BaseModManager)(object)manager).packages.TakeWhile((BaseModPackage m) => m != p).LastOrDefault((BaseModPackage m) => !m.builtin);
		}
	}

	private int GetGroupIndex(BaseModPackage anchor, bool last)
	{
		List<BaseModPackage> l = ((BaseModManager)(object)manager).packages;
		return manager.emptyGroups.Count((ModGroup e) => l.IndexOf(e.after) < l.IndexOf(anchor) || (last && e.after == anchor));
	}

	private void NewGroup()
	{
		if (ModManager.disableMod)
		{
			SE.BeepSmall();
			return;
		}
		SE.Click();
		InputGroupName("mod_group_default_name".lang(), (string name) =>
		{
			if (HasFilter)
			{
				ClearSearch();
			}
			ModGroup item = new ModGroup
			{
				name = name,
				after = ((BaseModManager)(object)manager).packages.LastOrDefault((BaseModPackage p) => !p.builtin)
			};
			manager.emptyGroups.Add(item);
			OnReorder(restart: false);
			((Component)(object)((ScrollRect)list.dragScrollView).content).RebuildLayout(recursive: true);
			((ScrollRect)list.dragScrollView).verticalNormalizedPosition = 0f;
		});
	}

	private void SetGroupRow(ModGroup g, ItemMod b)
	{
		//IL_0120: Unknown result type (might be due to invalid IL or missing references)
		//IL_0125: Unknown result type (might be due to invalid IL or missing references)
		//IL_0142: Unknown result type (might be due to invalid IL or missing references)
		//IL_0147: Unknown result type (might be due to invalid IL or missing references)
		//IL_014f: Unknown result type (might be due to invalid IL or missing references)
		//IL_015a: Unknown result type (might be due to invalid IL or missing references)
		//IL_01a0: Unknown result type (might be due to invalid IL or missing references)
		//IL_0197: Unknown result type (might be due to invalid IL or missing references)
		//IL_01aa: Unknown result type (might be due to invalid IL or missing references)
		List<BaseModPackage> members = Members(g);
		int on = members.Count((BaseModPackage p) => p.willActivate);
		string text;
		if (members.Count != 0)
		{
			text = (g.collapsed ? "[+] " : "[-] ");
		}
		else
		{
			text = "";
		}
		string title = text + g.name;
		UIText mainText = b.buttonActivate.mainText;
		((Text)mainText).fontStyle = (FontStyle)1;
		mainText.SetText(FitTitle(mainText, title, (members.Count > 0) ? (" (" + on + "/" + members.Count + ")") : ""), FontColor.Topic);
		Color topic = ((Graphic)mainText).color;
		Color? color = g.color;
		if (color.HasValue)
		{
			Color valueOrDefault = color.GetValueOrDefault();
			mainText.SetText(((Text)mainText).text, valueOrDefault.Multiply(0.45f, 0f));
		}
		((Component)(object)b.imageGroup).SetActive(enable: true);
		((Graphic)b.imageGroup).color = (g.color ?? topic).SetAlpha(0.4f);
		((Text)b.buttonActivate.subText).text = "";
		((Text)b.buttonLock.mainText).text = "";
		((Button)(object)b.buttonUp).SetOnClick(() =>
		{
			Move(g, -1);
		});
		((Button)(object)b.buttonDown).SetOnClick(() =>
		{
			Move(g, 1);
		});
		b.buttonToggle.SetToggle(on > 0 && on == members.Count);
		((Selectable)b.buttonToggle).interactable = members.Count > 0;
		((Button)(object)b.buttonToggle).SetOnClick(() =>
		{
			foreach (BaseModPackage item in members)
			{
				item.willActivate = on != members.Count;
			}
			OnReorder();
		});
		((Button)(object)b.buttonActivate).SetOnClick(() =>
		{
			g.collapsed = !g.collapsed;
			OnReorder(restart: false);
		});
		((Component)(object)b.buttonRename).SetActive(enable: true);
		((Button)(object)b.buttonRename).SetOnClick(() =>
		{
			InputGroupName(g.name, (string name) =>
			{
				g.name = name;
				OnReorder(restart: false);
			});
		});
		((Component)(object)b.buttonColor).SetActive(enable: true);
		((Button)(object)b.buttonColor).SetOnClick(() =>
		{
			//IL_0029: Unknown result type (might be due to invalid IL or missing references)
			//IL_0020: Unknown result type (might be due to invalid IL or missing references)
			//IL_002f: Unknown result type (might be due to invalid IL or missing references)
			ELayer.ui.AddLayer<LayerColorPicker>().SetColor(g.color ?? topic, topic, (PickerState state, Color c) =>
			{
				//IL_0018: Unknown result type (might be due to invalid IL or missing references)
				//IL_001a: Unknown result type (might be due to invalid IL or missing references)
				//IL_0026: Unknown result type (might be due to invalid IL or missing references)
				c.a = topic.a;
				g.color = ((c == topic) ? ((Color?)null) : new Color?(c));
				if (state == PickerState.Confirm)
				{
					OnReorder(restart: false);
				}
				else
				{
					SetGroupRow(g, b);
				}
			});
		});
		((Component)(object)b.buttonDisband).SetActive(enable: true);
		((Button)(object)b.buttonDisband).SetOnClick(() =>
		{
			foreach (BaseModPackage item2 in members)
			{
				item2.group = null;
			}
			manager.emptyGroups.Remove(g);
			OnReorder(restart: false);
		});
	}

	private void AddGroupButtons(UIContextMenu m, BaseModPackage a)
	{
		m.AddButton("mod_group_new", () =>
		{
			InputGroupName("mod_group_default_name".lang(), (string name) =>
			{
				SetGroup(a, new ModGroup
				{
					name = name
				});
			});
		});
		List<ModGroup> groups = (from g in Groups()
			where g != a.@group
			select g).ToList();
		if (groups.Count > 0)
		{
			m.AddButton("mod_group_move", () =>
			{
				SE.Click();
				Dialog.List("mod_group_select", groups, (ModGroup g) => g.name, (int i, string _) =>
				{
					SetGroup(a, groups[i]);
					return true;
				}, canCancel: true);
			});
		}
		if (a.group != null)
		{
			m.AddButton("mod_group_remove", () =>
			{
				SetGroup(a, null);
			});
		}
	}

	private void SetGroup(BaseModPackage p, ModGroup g)
	{
		if (HasFilter)
		{
			ClearSearch();
		}
		List<BaseModPackage> packages = ((BaseModManager)(object)manager).packages;
		List<ModGroup> emptyGroups = manager.emptyGroups;
		ModGroup host = ((g != null && packages.Any((BaseModPackage m) => m.group == g)) ? g : p.group);
		BaseModPackage baseModPackage = ((host == null) ? null : packages.LastOrDefault((BaseModPackage m) => m != p && m.group == host));
		if (g != p.group)
		{
			LeaveGroup(p);
		}
		int num = packages.IndexOf(p);
		BaseModPackage after = packages.TakeWhile((BaseModPackage m) => m != p).LastOrDefault((BaseModPackage m) => !m.builtin);
		packages.Remove(p);
		int num2;
		if (emptyGroups.Contains(g))
		{
			if (g.after == p)
			{
				num2 = num;
			}
			else
			{
				num2 = ((g.after != null) ? (packages.IndexOf(g.after) + 1) : packages.Count((BaseModPackage m) => m.builtin));
			}
		}
		else
		{
			num2 = ((baseModPackage != null) ? (packages.IndexOf(baseModPackage) + 1) : num);
		}
		packages.Insert(num2, p);
		BaseModPackage baseModPackage2 = (emptyGroups.Contains(g) ? g.after : null);
		foreach (ModGroup item in emptyGroups)
		{
			if (item.after == p && num2 != num)
			{
				item.after = after;
			}
			else if (emptyGroups.Contains(g) && item.after == baseModPackage2 && emptyGroups.IndexOf(item) >= emptyGroups.IndexOf(g))
			{
				item.after = p;
			}
		}
		p.group = g;
		if (g != null)
		{
			g.collapsed = false;
		}
		OnReorder();
	}

	private void CollapseAll()
	{
		List<ModGroup> list = Groups().ToList();
		if (list.Count == 0)
		{
			SE.BeepSmall();
			return;
		}
		bool collapsed = list.Any((ModGroup g) => !g.collapsed);
		foreach (ModGroup item in list)
		{
			item.collapsed = collapsed;
		}
		OnReorder(restart: false);
	}

	private void InputGroupName(string text, Action<string> onInput)
	{
		Dialog.InputName("mod_group_name", text, (bool cancel, string s) =>
		{
			if (!cancel)
			{
				string text2 = (s ?? "").Trim();
				if (text2.IsEmpty())
				{
					SE.BeepSmall();
				}
				else
				{
					onInput(text2);
				}
			}
		});
	}

	private static string FitTitle(UIText text, string title, string suffix = "")
	{
		//IL_0001: Unknown result type (might be due to invalid IL or missing references)
		//IL_0006: Unknown result type (might be due to invalid IL or missing references)
		//IL_000b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0019: Unknown result type (might be due to invalid IL or missing references)
		//IL_001e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0037: Unknown result type (might be due to invalid IL or missing references)
		//IL_0078: Unknown result type (might be due to invalid IL or missing references)
		TextGenerationSettings generationSettings = ((Text)text).GetGenerationSettings(Vector2.zero);
		TextGenerator cachedTextGeneratorForLayout = ((Text)text).cachedTextGeneratorForLayout;
		Rect rect = ((Graphic)text).rectTransform.rect;
		float num = rect.width * ((Text)text).pixelsPerUnit;
		if (cachedTextGeneratorForLayout.GetPreferredWidth(title + suffix, generationSettings) <= num)
		{
			return title + suffix;
		}
		int num2 = title.Length;
		while (num2 > 1 && cachedTextGeneratorForLayout.GetPreferredWidth(title[..num2].TrimEnd() + ".." + suffix, generationSettings) > num)
		{
			num2--;
		}
		return title[..num2].TrimEnd() + ".." + suffix;
	}

	private bool Match(BaseModPackage p)
	{
		//IL_002d: Unknown result type (might be due to invalid IL or missing references)
		if (!searchCache.TryGetValue(p, out var value))
		{
			value = (searchCache[p] = ModSearch.BuildText(p));
		}
		return ModSearch.Match(p, value, searchTerms, filterMode);
	}

	private void InitSearchUI()
	{
		//IL_00b6: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c1: Expected Obj, but got Unknown
		if (Object.op_Implicit((Object)(object)inputSearch))
		{
			inputSearch.SetTextWithoutNotify("");
			Graphic placeholder = inputSearch.placeholder;
			Text val = (Text)(object)((placeholder is Text) ? placeholder : null);
			if (val != null)
			{
				val.text = "mod_search".lang();
			}
			((UnityEvent<string>)(object)inputSearch.onValueChanged).AddListener((UnityAction<string>)Search);
			((UnityEvent<string>)(object)inputSearch.onSubmit).AddListener((UnityAction<string>)Search);
		}
		if (Object.op_Implicit((Object)(object)buttonClearSearch))
		{
			((Button)(object)buttonClearSearch).SetOnClick(ClearSearchText);
		}
		buttonFilter = windows[0].AddBottomButton("mod_filter", CycleFilter);
		RefreshFilterButton();
	}

	public void Search(string s)
	{
		lastSearch = s ?? "";
		timerSearch = 0.15f;
		if (Object.op_Implicit((Object)(object)buttonClearSearch))
		{
			((Component)(object)buttonClearSearch).SetActive(!lastSearch.IsEmpty());
		}
	}

	private void ClearSearchText()
	{
		SE.Click();
		if (Object.op_Implicit((Object)(object)inputSearch))
		{
			inputSearch.SetTextWithoutNotify("");
		}
		Search("");
	}

	public void ClearSearch()
	{
		//IL_0059: Unknown result type (might be due to invalid IL or missing references)
		if (Object.op_Implicit((Object)(object)inputSearch))
		{
			inputSearch.SetTextWithoutNotify("");
		}
		if (Object.op_Implicit((Object)(object)buttonClearSearch))
		{
			((Component)(object)buttonClearSearch).SetActive(enable: false);
		}
		lastSearch = "";
		timerSearch = 0f;
		searchTerms = Array.Empty<string>();
		filterMode = (Filter)0;
		RefreshFilterButton();
		RefreshLists();
	}

	private void CycleFilter()
	{
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0012: Unknown result type (might be due to invalid IL or missing references)
		//IL_001a: Unknown result type (might be due to invalid IL or missing references)
		//IL_001c: Unknown result type (might be due to invalid IL or missing references)
		SE.Click();
		filterMode = ModSearch.Filters[(filterMode + 1) % ModSearch.Filters.Length];
		RefreshFilterButton();
		RefreshLists();
	}

	private void RefreshFilterButton()
	{
		//IL_0029: Unknown result type (might be due to invalid IL or missing references)
		if (Object.op_Implicit((Object)(object)buttonFilter))
		{
			((Text)buttonFilter.mainText).text = "mod_filter".lang() + ": " + FilterLabel(filterMode).lang();
			((Component)(object)windows[0].rectBottom).RebuildLayout(recursive: true);
		}
	}

	private static string FilterLabel(Filter f)
	{
		//IL_0000: Unknown result type (might be due to invalid IL or missing references)
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
		//IL_001c: Expected I4, but got Unknown
		return (f - 1) switch
		{
			0 => "mod_filter_enabled", 
			1 => "mod_filter_disabled", 
			2 => "mod_filter_problem", 
			3 => "mod_filter_local", 
			4 => "mod_filter_workshop", 
			_ => "all", 
		};
	}

	private void LateUpdate()
	{
		if (timerSearch > 0f)
		{
			timerSearch -= Core.delta;
			if (timerSearch <= 0f)
			{
				timerSearch = 0f;
				searchTerms = ModSearch.Terms(lastSearch);
				RefreshLists();
			}
		}
		if (Object.op_Implicit((Object)(object)inputSearch))
		{
			bool isFocused = inputSearch.isFocused;
			EventSystem current = EventSystem.current;
			if (wasSearchFocused && !isFocused && Object.op_Implicit((Object)(object)current) && (Object)(object)current.currentSelectedGameObject == (Object)(object)((Component)inputSearch).gameObject)
			{
				current.SetSelectedGameObject((GameObject)null);
			}
			wasSearchFocused = isFocused;
		}
	}

	private PreviewEntry GetThumb(BaseModPackage p)
	{
		if (previews.TryGetValue(p, out var value))
		{
			return value;
		}
		value = new PreviewEntry();
		Texture2D val = LoadPreviewTexture(p, mipmap: true, out value.kind, out var owns);
		if (Object.op_Implicit((Object)(object)val))
		{
			Texture2D val2 = ModPreview.Downscale(val, 280, owns);
			value.sprite = SpriteHelper.ToSprite(val2);
			value.ownsTexture = owns || (Object)(object)val2 != (Object)(object)val;
		}
		previews[p] = value;
		return value;
	}

	private static Texture2D LoadPreviewTexture(BaseModPackage p, bool mipmap, out PreviewType kind, out bool owns)
	{
		kind = (PreviewType)0;
		owns = true;
		FileInfo fileInfo = ModPreview.FindPreviewFile(p);
		if (fileInfo != null)
		{
			try
			{
				Texture2D val = ModPreview.LoadTexture(File.ReadAllBytes(fileInfo.FullName), ref kind, mipmap);
				if (Object.op_Implicit((Object)(object)val))
				{
					return val;
				}
			}
			catch (Exception ex)
			{
				Debug.LogWarning((object)("#mod preview " + fileInfo.FullName + ": " + ex.Message));
			}
		}
		Texture2D val2 = SteamPreview(p);
		if (Object.op_Implicit((Object)(object)val2))
		{
			owns = false;
			if ((int)kind == 0)
			{
				kind = (PreviewType)2;
			}
		}
		return val2;
	}

	private static Texture2D SteamPreview(BaseModPackage p)
	{
		object item = p.item;
		WorkshopItem val = (WorkshopItem)((item is WorkshopItem) ? item : null);
		if (val == null || !Object.op_Implicit((Object)(object)val.previewImage) || ((Texture)val.previewImage).width <= 2)
		{
			return null;
		}
		return val.previewImage;
	}

	private BaseModPackage FirstInfoTarget()
	{
		return list.items.OfType<BaseModPackage>().FirstOrDefault() ?? ((BaseModManager)(object)manager).packages.FirstOrDefault();
	}

	private void ShowInfo(BaseModPackage p)
	{
		//IL_0043: Unknown result type (might be due to invalid IL or missing references)
		//IL_0048: Unknown result type (might be due to invalid IL or missing references)
		//IL_0056: Unknown result type (might be due to invalid IL or missing references)
		//IL_005b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0060: Unknown result type (might be due to invalid IL or missing references)
		//IL_0064: Unknown result type (might be due to invalid IL or missing references)
		//IL_0077: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b5: Unknown result type (might be due to invalid IL or missing references)
		//IL_014e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0153: Unknown result type (might be due to invalid IL or missing references)
		//IL_0157: Unknown result type (might be due to invalid IL or missing references)
		//IL_015c: Unknown result type (might be due to invalid IL or missing references)
		//IL_016e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0177: Unknown result type (might be due to invalid IL or missing references)
		//IL_017c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0185: Unknown result type (might be due to invalid IL or missing references)
		//IL_0194: Unknown result type (might be due to invalid IL or missing references)
		//IL_0199: Unknown result type (might be due to invalid IL or missing references)
		//IL_01a2: Unknown result type (might be due to invalid IL or missing references)
		//IL_01af: Unknown result type (might be due to invalid IL or missing references)
		//IL_01b4: Unknown result type (might be due to invalid IL or missing references)
		//IL_01be: Unknown result type (might be due to invalid IL or missing references)
		//IL_01c3: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f1: Unknown result type (might be due to invalid IL or missing references)
		//IL_04a1: Unknown result type (might be due to invalid IL or missing references)
		if (p == null || p == panelTarget)
		{
			return;
		}
		panelTarget = p;
		UIText text = infoTitle.text1;
		text.SetText(p.title.IsEmpty(p.dirInfo.Name));
		Rect rect = ((Graphic)text).rectTransform.rect;
		TextGenerationSettings generationSettings = ((Text)text).GetGenerationSettings(new Vector2(rect.width, 0f));
		generationSettings.horizontalOverflow = (HorizontalWrapMode)0;
		TextGenerator cachedTextGeneratorForLayout = ((Text)text).cachedTextGeneratorForLayout;
		cachedTextGeneratorForLayout.Populate(((Text)text).text, generationSettings);
		if (cachedTextGeneratorForLayout.lineCount < 2)
		{
			((Text)text).text = ((Text)text).text + "\n";
		}
		if (cachedTextGeneratorForLayout.lineCount > 2)
		{
			string text2 = ((Text)text).text;
			int num = cachedTextGeneratorForLayout.lines[2].startCharIdx;
			do
			{
				string text3 = (((Text)text).text = text2[..(num -= 1)].TrimEnd() + "..");
				cachedTextGeneratorForLayout.Populate(text3, generationSettings);
			}
			while (num > 1 && cachedTextGeneratorForLayout.lineCount > 2);
		}
		PreviewEntry thumb = GetThumb(p);
		((Component)(object)infoPreview).SetActive(enable: true);
		infoPreview.image1.sprite = thumb.sprite ?? spriteNoPreview;
		Image image = infoPreview.image1;
		rect = image.sprite.rect;
		Vector2 size = rect.size;
		RectTransform rectTransform = ((Graphic)infoPreview.image2).rectTransform;
		rect = ((Graphic)image).rectTransform.rect;
		float num2 = rect.width / size.x;
		rect = ((Graphic)image).rectTransform.rect;
		rectTransform.sizeDelta = size * Mathf.Min(num2, rect.height / size.y) + Vector2.one * 18f;
		SetTopic(infoAuthor, p.author.IsEmpty("-"), null);
		SetTopic(infoVersion, p.version.IsEmpty("-"), null);
		SetTopic(infoId, p.id, null);
		string text5 = ModLoadOrderPreset.WorkshopId(p);
		SetTopic(infoWorkshop, text5.IsEmpty() ? p.dirInfo.Name : text5, text5.IsEmpty() ? "mod_filter_local" : "mod_filter_workshop");
		SetTopic(infoStatus, (!p.builtin && !p.willActivate) ? "mod_filter_disabled".lang() : null, null);
		List<string> list = new List<string>();
		if (p.blockedBy != null)
		{
			list.Add("mod_info_blocked".lang(p.blockedBy.title.IsEmpty(p.blockedBy.id)));
		}
		if (!p.langDepError.IsEmpty())
		{
			string[] array = p.langDepError.Split('\t');
			list.Add(array[0].lang(string.Join("mod_info_or".lang(), array, 1, array.Length - 1)));
		}
		if (p.duplicateOf != null)
		{
			list.Add("mod_info_duplicate".lang(p.duplicateOf.title.IsEmpty(p.duplicateOf.dirInfo?.Name).IsEmpty(p.duplicateOf.id)));
		}
		if (!p.IsValidVersion())
		{
			list.Add("mod_info_old_version".lang(p.version, ELayer.core.versionMod.GetText()));
		}
		if (!p.parseError.IsEmpty())
		{
			list.Add("mod_info_parse_error".lang(p.parseError));
		}
		SetInfo(infoProblems, string.Join("\n", list));
		UIItem item = infoTags;
		string[] tags = p.tags;
		SetTopic(item, (tags != null && tags.Length > 0) ? string.Join(", ", p.tags) : null, null);
		SetTopic(infoRequires, IdList(p.dependency, alternatives: true), null);
		SetTopic(infoIncompatible, IdList(p.incompatible, alternatives: false), null);
		SetTopic(infoLoadAfter, IdList(p.loadAfter, alternatives: false), null);
		SetTopic(infoLoadBefore, IdList(p.loadBefore, alternatives: false), null);
		infoSpace.SetActive(!p.description.IsEmpty());
		SetInfo(infoDescription, p.description);
		panelNote.Build();
		((ScrollRect)panelScroll).content.anchoredPosition = Vector2.zero;
		static string IdList(string[][] rows, bool alternatives)
		{
			if (rows == null)
			{
				return null;
			}
			string sep = (alternatives ? "mod_info_or".lang() : "\n");
			return string.Join("\n", from row in rows
				where row != null && row.Length > 0
				select string.Join(sep, row.Where((string id) => !id.IsEmpty())) into line
				where !line.IsEmpty()
				select line);
		}
		static void SetInfo(UIItem uIItem, string value)
		{
			((Component)(object)uIItem).SetActive(!value.IsEmpty());
			if (!value.IsEmpty())
			{
				uIItem.text1.SetText(value);
			}
		}
		static void SetTopic(UIItem uIItem, string value, string lang)
		{
			((Component)(object)uIItem).SetActive(!value.IsEmpty());
			if (!value.IsEmpty())
			{
				if (lang != null)
				{
					uIItem.text1.SetText(lang.lang());
				}
				uIItem.text2.SetText(value);
			}
		}
	}

	private void ShowPreview(BaseModPackage a)
	{
		SE.Click();
		Texture2D tex = LoadPreviewTexture(a, mipmap: false, out var _, out var owns);
		if (!Object.op_Implicit((Object)(object)tex))
		{
			SE.BeepSmall();
			ELayer.ui.Say("mod_preview_unsupported");
			return;
		}
		Sprite image = SpriteHelper.ToSprite(tex);
		LayerImage layerImage = ELayer.ui.AddLayer<LayerImage>();
		layerImage.SetImage(image);
		layerImage.SetOnKill(() =>
		{
			Object.Destroy((Object)(object)tex);
			if (owns)
			{
				Object.Destroy((Object)(object)tex);
			}
		});
	}

	private void ShowPresetMenu()
	{
		SE.Click();
		if (ModManager.disableMod)
		{
			Dialog.Ok("mod_preset_disabled");
			return;
		}
		UIContextMenu uIContextMenu = ELayer.ui.CreateContextMenu();
		uIContextMenu.AddButton("mod_preset_save", SavePreset);
		uIContextMenu.AddButton("mod_preset_load", () =>
		{
			SelectPreset(ApplyPresetFile);
		});
		uIContextMenu.AddButton("mod_preset_delete", () =>
		{
			SelectPreset(DeletePreset);
		});
		uIContextMenu.AddButton("mod_preset_copy", CopyPreset);
		uIContextMenu.AddButton("mod_preset_paste", PastePreset);
		uIContextMenu.AddButton("mod_preset_folder", () =>
		{
			Directory.CreateDirectory(CorePath.PathLoadOrderPreset);
			Util.ShowExplorer(CorePath.PathLoadOrderPreset, selectFirstFile: true);
		});
		uIContextMenu.Show();
	}

	private void SavePreset()
	{
		Dialog.InputName("mod_preset_name", "mod_preset_default_name".lang(), (bool cancel, string text) =>
		{
			if (!cancel)
			{
				string name = PathStringExtension.SanitizeFileName((text ?? "").Trim(), '_').Trim();
				if (name.IsEmpty())
				{
					SE.BeepSmall();
				}
				else if (File.Exists(ModManager.GetPresetPath(name)))
				{
					Dialog.YesNo("mod_preset_overwrite".lang(name), () =>
					{
						WritePreset(name);
					});
				}
				else
				{
					WritePreset(name);
				}
			}
		});
	}

	private void WritePreset(string name)
	{
		if (!manager.SavePreset(name, out var _))
		{
			SE.BeepSmall();
			return;
		}
		SE.Click();
		ELayer.ui.Say("mod_preset_saved".lang(name));
	}

	private void SelectPreset(Action<FileInfo> onSelect)
	{
		List<FileInfo> files = manager.ListPresets();
		if (files.Count == 0)
		{
			Dialog.Ok("mod_preset_none");
			return;
		}
		Dialog.List("mod_preset_select", files, (FileInfo f) => Path.GetFileNameWithoutExtension(f.Name), (int i, string _) =>
		{
			onSelect(files[i]);
			return true;
		}, canCancel: true);
	}

	private void ApplyPresetFile(FileInfo file)
	{
		if (!manager.TryLoadPresetFile(file, out var preset, out var _))
		{
			Dialog.Ok("mod_preset_invalid");
		}
		else
		{
			ConfirmPreset(preset);
		}
	}

	private void DeletePreset(FileInfo file)
	{
		string name = Path.GetFileNameWithoutExtension(file.Name);
		Dialog.YesNo("mod_preset_delete_confirm".lang(name), () =>
		{
			if (file.Exists)
			{
				file.Delete();
			}
			SE.Trash();
			ELayer.ui.Say("mod_preset_deleted".lang(name));
		});
	}

	private void CopyPreset()
	{
		Preset val = ModLoadOrderPreset.Save((IEnumerable<BaseModPackage>)((BaseModManager)(object)manager).packages, "", ELayer.core.version.GetText());
		if (val.entries.Count == 0)
		{
			SE.BeepSmall();
			return;
		}
		GUIUtility.systemCopyBuffer = ModLoadOrderPreset.Serialize(val);
		SE.Click();
		ELayer.ui.Say("mod_preset_copied");
	}

	private void PastePreset()
	{
		Preset val = default;
		string text = default;
		if (!ModLoadOrderPreset.TryParse(GUIUtility.systemCopyBuffer, ref val, ref text))
		{
			Dialog.Ok("mod_preset_invalid");
			return;
		}
		if (val.name.IsEmpty())
		{
			val.name = "mod_preset_default_name".lang();
		}
		ConfirmPreset(val);
	}

	private void ConfirmPreset(Preset preset)
	{
		List<Entry> list = ModLoadOrderPreset.FindMissing((IEnumerable<BaseModPackage>)((BaseModManager)(object)manager).packages, preset);
		if (list.Count == 0)
		{
			ApplyPreset(preset);
			return;
		}
		Dialog.YesNo("mod_preset_missing".lang(DescribeEntries(list, 15)), () =>
		{
			ApplyPreset(preset);
		}, null, "mod_preset_apply", "cancel");
	}

	private static string DescribeEntries(List<Entry> entries, int max)
	{
		StringBuilder stringBuilder = new StringBuilder();
		for (int i = 0; i < entries.Count && i < max; i++)
		{
			Entry val = entries[i];
			stringBuilder.Append(val.title.IsEmpty() ? val.id : (val.title + " (" + val.id + ")")).Append('\n');
		}
		if (entries.Count > max)
		{
			stringBuilder.Append("mod_preset_more".lang((entries.Count - max).ToString() ?? "")).Append('\n');
		}
		return stringBuilder.ToString().TrimEnd();
	}

	private void ApplyPreset(Preset preset)
	{
		if (HasFilter)
		{
			ClearSearch();
		}
		ApplyResult val = manager.ApplyPreset(preset);
		SE.Tab();
		((Component)(object)textRestart).SetActive(enable: true);
		RefreshLists();
		string text = ELayer.core.version.GetText();
		if (!preset.gameVersion.IsEmpty() && preset.gameVersion != text)
		{
			ELayer.ui.Say("mod_preset_version_warn".lang(preset.gameVersion, text));
		}
		ELayer.ui.Say("mod_preset_applied".lang(preset.name, val.enabled.ToString() ?? "", val.missing.Count.ToString() ?? ""));
	}

	public void Refresh()
	{
	}

	public override void OnKill()
	{
		if (Object.op_Implicit((Object)(object)TooltipManager.Instance))
		{
			TooltipManager.Instance.HideTooltips(immediate: true);
		}
		foreach (PreviewEntry value in previews.Values)
		{
			if (Object.op_Implicit((Object)(object)value.sprite))
			{
				if (value.ownsTexture)
				{
					Object.Destroy((Object)(object)value.sprite.texture);
				}
				Object.Destroy((Object)(object)value.sprite);
			}
		}
		previews.Clear();
		ELayer.core.mods.SaveLoadOrder();
		if ((Object)(object)Instance == (Object)(object)this)
		{
			Instance = null;
		}
	}
}
