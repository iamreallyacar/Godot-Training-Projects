using System;
using System.Collections.Generic;
using System.Runtime.CompilerServices;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class BuildMenu : EMono
{
	public enum Mode
	{
		Build,
		None,
		Hide,
		Area,
		PartialMap
	}

	[Serializable]
	[CompilerGenerated]
	private sealed class _003C_003Ec
	{
		public static readonly _003C_003Ec _003C_003E9 = new _003C_003Ec();

		public static UnityAction _003C_003E9__35_0;

		public static Action<UITooltip> _003C_003E9__35_1;

		public static Comparison<object> _003C_003E9__54_5;

		public static Comparison<object> _003C_003E9__54_6;

		public static Comparison<object> _003C_003E9__54_7;

		internal void _003COnActivate_003Eb__35_0()
		{
			EMono._map.tasks.undo.Perform();
		}

		internal void _003COnActivate_003Eb__35_1(UITooltip tp)
		{
			EMono._map.tasks.undo.WriteNote(tp.note);
		}

		internal int _003CRefreshCategory_003Eb__54_5(object a, object b)
		{
			return string.Compare((a as Recipe).id, (b as Recipe).id);
		}

		internal int _003CRefreshCategory_003Eb__54_6(object a, object b)
		{
			return (a as Recipe).renderRow.sort - (b as Recipe).renderRow.sort;
		}

		internal int _003CRefreshCategory_003Eb__54_7(object a, object b)
		{
			Recipe recipe = a as Recipe;
			Recipe recipe2 = b as Recipe;
			int num = recipe.renderRow.sort - recipe2.renderRow.sort;
			if (num == 0)
			{
				RecipeCard recipeCard = recipe as RecipeCard;
				RecipeCard recipeCard2 = recipe2 as RecipeCard;
				num = ((recipeCard == null || recipeCard2 == null) ? string.Compare(recipe.id, recipe2.id) : string.Compare(recipeCard.sourceCard._origin.IsEmpty(recipeCard.sourceCard.id), recipeCard2.sourceCard._origin.IsEmpty(recipeCard2.sourceCard.id)));
				if (num == 0)
				{
					num = (recipe.IngAsProduct ? recipe.ingredients[0].uid : 0) - (recipe2.IngAsProduct ? recipe2.ingredients[0].uid : 0);
				}
			}
			return num;
		}
	}

	public GridLayoutGroup gridTab;

	public UISelectableGroup groupTab;

	public UIDynamicList list;

	public UIDynamicList listArea;

	public Dictionary<string, int> catDic = new Dictionary<string, int>();

	public UIRecipeInfo info1;

	public UIRecipeInfo info2;

	public RectTransform transOption;

	public RectTransform transMain;

	public Vector2 posInfo2;

	public Vector2 posInfo1;

	public Vector2 posOption;

	public CanvasGroup cg;

	public float hideSpeed;

	public float intervalSearch;

	public bool moveInfo1;

	public TerrainMenu terrainMenu;

	public InputField inputSearch;

	public string currentCat;

	public string lastCat;

	public UIButton buttonClearSearch;

	[NonSerialized]
	public string[] categories = new string[20]
	{
		"wall", "floor", "foundation", "door", "furniture", "storage", "spot", "mount", "facility", "tool",
		"deco", "mech", "light", "junk", "ext", "goods", "food", "obj", "other", "area"
	};

	[NonSerialized]
	public ButtonRecipe lastButtonRecipe;

	public Dictionary<string, int> counts = new Dictionary<string, int>();

	public Dictionary<string, UIButton> tabs = new Dictionary<string, UIButton>();

	private Vector2 orgPos;

	private Vector2 orgPosOption;

	public static BuildMenu Instance;

	public UIButton buttonUndo;

	public static bool dirtyCat;

	private float timerSearch;

	public string lastSearch;

	public HashSet<Recipe> searchRecipes = new HashSet<Recipe>();

	private bool firstRefresh = true;

	public Mode mode => EMono.scene.actionMode.buildMenuMode;

	public static void Toggle()
	{
		EMono.player.hotbars.ResetHotbar(3);
		EMono.player.hotbars.bars[3].dirty = true;
		EMono.player.hotbars.ResetHotbar(4);
		EMono.player.hotbars.bars[4].dirty = true;
		if (ActionMode.LastBuildMode == ActionMode.Build || ActionMode.LastBuildMode == ActionMode.Picker)
		{
			ActionMode.Inspect.Activate();
		}
		else if (ActionMode.LastBuildMode != null)
		{
			ActionMode.LastBuildMode.Activate();
		}
		else if (EMono.debug.godBuild || (EMono.Branch != null && EMono.Branch.elements.Has(4006)))
		{
			ActionMode.Inspect.Activate();
		}
		else
		{
			ActionMode.Terrain.Activate();
		}
	}

	public static void Activate()
	{
		if (!Object.op_Implicit((Object)(object)Instance))
		{
			Instance = Util.Instantiate<BuildMenu>("UI/BuildMenu/BuildMenu", (Component)(object)EMono.ui);
			Instance.Init();
		}
		if (EMono.debug.godBuild)
		{
			EMono._map.RevealAll();
		}
		RecipeManager.BuildList();
		Instance.OnActivate();
		EMono.screen.focusPos = null;
	}

	public void OnActivate()
	{
		//IL_0124: Unknown result type (might be due to invalid IL or missing references)
		//IL_0129: Unknown result type (might be due to invalid IL or missing references)
		//IL_012f: Expected Obj, but got Unknown
		if (EMono.debug.godBuild && EMono.debug.GetDebugContainer() == null)
		{
			EMono.debug.EnableDebugResource();
		}
		EMono.ui.HideFloats();
		((Component)(object)this).SetActive(mode != Mode.None);
		((Component)(object)transMain).SetActive(mode == Mode.Build && (EMono.debug.godBuild || EMono._zone.elements.Has(4005) || (EMono._zone is Zone_Tent && EMono.pc.homeBranch.elements.Has(4005))));
		switch (mode)
		{
		case Mode.Build:
		{
			string cat = EMono.player.pref.lastBuildCategory.IsEmpty("wall");
			SelectCategory(cat);
			Refresh();
			((Component)(object)((Component)cg).GetComponentInChildren<UIScrollView>())?.RebuildLayout(recursive: true);
			((UnityEventBase)((Button)buttonUndo).onClick).RemoveAllListeners();
			ButtonClickedEvent onClick = ((Button)buttonUndo).onClick;
			UnityAction val = _003C_003Ec._003C_003E9__35_0;
			if (val == null)
			{
				UnityAction val2 = () =>
				{
					EMono._map.tasks.undo.Perform();
				};
				_003C_003Ec._003C_003E9__35_0 = val2;
				val = val2;
			}
			((UnityEvent)onClick).AddListener(val);
			buttonUndo.SetTooltip("note", (UITooltip tp) =>
			{
				EMono._map.tasks.undo.WriteNote(tp.note);
			});
			break;
		}
		case Mode.Area:
			RefreshCategoryArea();
			Refresh();
			break;
		}
		if (EMono.debug.enable)
		{
			EMono._map.ResetEditorPos();
		}
		EMono.screen.RefreshAll();
	}

	public static void Deactivate()
	{
		if (Object.op_Implicit((Object)(object)Instance))
		{
			Object.DestroyImmediate((Object)(object)((Component)Instance).gameObject);
			if (EMono.game.altUI)
			{
				EMono._zone.RefreshBGM();
			}
			EMono.ui.ShowFloats();
			EMono.screen.RefreshAll();
		}
	}

	public void Init()
	{
		//IL_002c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0042: Unknown result type (might be due to invalid IL or missing references)
		//IL_0047: Unknown result type (might be due to invalid IL or missing references)
		//IL_0053: Unknown result type (might be due to invalid IL or missing references)
		//IL_0058: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e1: Expected Obj, but got Unknown
		info1.Init();
		info2.Init();
		((Component)info2).transform.position = ((Component)info1).transform.position;
		orgPos = ((Component)(object)info1).Rect().anchoredPosition;
		orgPosOption = transOption.anchoredPosition;
		for (int i = 0; i < categories.Length; i++)
		{
			if (!categories[i].IsEmpty())
			{
				catDic.Add(categories[i], i);
			}
		}
		UIButton t = ((Component)(object)gridTab).CreateMold<UIButton>((string)null);
		for (int j = 0; j < categories.Length - 1; j++)
		{
			int _i = j;
			UIButton uIButton = Util.Instantiate<UIButton>(t, (Component)(object)gridTab);
			((UnityEvent)((Button)uIButton).onClick).AddListener((UnityAction)(() =>
			{
				ClearSearch(refresh: false);
				SelectCategory(categories[_i]);
			}));
			uIButton.mainText.SetText(("cat_" + categories[j]).lang());
			tabs[categories[j]] = uIButton;
			if (categories[j].IsEmpty())
			{
				((Component)(object)uIButton.mainText).SetActive(enable: false);
				((Selectable)uIButton).interactable = false;
			}
		}
		groupTab.Init(-1);
		((Component)(object)EMono.ui.hud.frame).SetActive(EMono.game.altUI);
		((UnityEvent<string>)(object)inputSearch.onValueChanged).AddListener((UnityAction<string>)Search);
		((UnityEvent<string>)(object)inputSearch.onSubmit).AddListener((UnityAction<string>)Search);
		if (EMono.game.altUI)
		{
			EMono.Sound.SwitchPlaylist(EMono.Sound.playlistBuild, true);
		}
	}

	public void Search(string s)
	{
		s = s.ToLower();
		((Component)(object)buttonClearSearch).SetActive(inputSearch.text != "");
		if (!(s == lastSearch))
		{
			timerSearch = intervalSearch;
			lastSearch = s;
		}
	}

	private void _Search()
	{
		string s = lastSearch;
		RecipeManager.BuildList();
		HashSet<Recipe> newRecipes = new HashSet<Recipe>();
		if (!s.IsEmpty())
		{
			foreach (RecipeSource item in RecipeManager.list)
			{
				if (!item.ShouldList() || item.isBridgePillar || (!EMono.debug.godBuild && !item.alwaysKnown && !EMono.player.recipes.knownRecipes.ContainsKey(item.id)) || (!item.row.GetSearchName(jp: false).Contains(s) && !item.row.GetSearchName(jp: true).Contains(s) && !item.id.Contains(s) && !item.row.category.Contains(s)))
				{
					continue;
				}
				for (int i = 0; i < ((item.row.skins == null) ? 1 : (item.row.skins.Length + 1)); i++)
				{
					Recipe recipe = Recipe.Create(item);
					recipe.idSkin = i;
					if (recipe == null)
					{
						Debug.Log((object)(item.Name + "/" + item.id));
					}
					else
					{
						newRecipes.Add(recipe);
					}
				}
			}
			foreach (Thing thing in EMono._map.Stocked.Things)
			{
				if (!EMono._map.Stocked.ShouldListAsResource(thing) || (!thing.source.name.Contains(s) && !thing.source.name_JP.Contains(s) && !thing.NameOne.Contains(s)))
				{
					continue;
				}
				Recipe recipe2 = Recipe.Create(thing);
				if (recipe2.source.ShouldList())
				{
					if (recipe2 == null)
					{
						Debug.Log((object)(thing.Name + "/" + thing.id));
					}
					else
					{
						newRecipes.Add(recipe2);
					}
				}
			}
			EMono.pc.things.Foreach((Thing t) =>
			{
				if (t.trait.CanBeDropped && !t.trait.CanOnlyCarry && !t.isEquipped && (t.source.name.Contains(s) || t.source.name_JP.Contains(s) || t.NameOne.Contains(s)))
				{
					Recipe recipe3 = Recipe.Create(t);
					if (recipe3.source.ShouldList())
					{
						if (recipe3 == null)
						{
							Debug.Log((object)(t.Name + "/" + t.id));
						}
						else
						{
							newRecipes.Add(recipe3);
						}
					}
				}
			});
		}
		if (!newRecipes.SetEquals(searchRecipes))
		{
			searchRecipes = newRecipes;
			RefreshCategory(currentCat);
		}
		lastSearch = s;
	}

	public void ClearSearch()
	{
		ClearSearch(refresh: true);
	}

	public void ClearSearch(bool refresh)
	{
		SE.Click();
		inputSearch.text = "";
		timerSearch = 0f;
		lastSearch = "";
		if (refresh)
		{
			RefreshCategory(currentCat);
		}
	}

	public static void Show()
	{
		if (Object.op_Implicit((Object)(object)Instance))
		{
			((Component)(object)Instance).SetActive(enable: true);
		}
	}

	public static void Hide()
	{
		if (Object.op_Implicit((Object)(object)Instance))
		{
			((Component)(object)Instance).SetActive(enable: false);
		}
	}

	private void LateUpdate()
	{
		Refresh();
		if (timerSearch > 0f)
		{
			timerSearch -= Core.delta;
			if (timerSearch <= 0f)
			{
				_Search();
			}
		}
	}

	public void Refresh()
	{
		//IL_00c9: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c1: Unknown result type (might be due to invalid IL or missing references)
		//IL_0114: Unknown result type (might be due to invalid IL or missing references)
		//IL_010c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0140: Unknown result type (might be due to invalid IL or missing references)
		//IL_0160: Unknown result type (might be due to invalid IL or missing references)
		//IL_0181: Unknown result type (might be due to invalid IL or missing references)
		ButtonGrid buttonGrid = InputModuleEX.GetComponentOf<ButtonGrid>();
		if (Object.op_Implicit((Object)(object)buttonGrid) && buttonGrid.recipe == null && buttonGrid.area == null)
		{
			buttonGrid = null;
		}
		bool flag = EMono.scene.actionMode.ShouldHideBuildMenu || (EMono.scene.actionMode != ActionMode.Build && EMono.scene.actionMode != ActionMode.Inspect && EMono.scene.actionMode != ActionMode.EditArea);
		((Component)(object)cg).SetActive(!flag, (bool enabled) =>
		{
			if (enabled)
			{
				list.RefreshHighlight();
				groupTab.RefreshButtons();
			}
		});
		((Component)(object)groupTab).SetActive(EMono.scene.actionMode != ActionMode.EditArea);
		transOption.anchoredPosition = (((Component)groupTab).gameObject.activeInHierarchy ? orgPosOption : posOption);
		if (info1.hideMode != flag || firstRefresh)
		{
			info1.hideMode = flag;
			if (moveInfo1)
			{
				((Component)(object)info1).Rect().anchoredPosition = (flag ? posInfo1 : orgPos);
			}
		}
		if (Object.op_Implicit((Object)(object)buttonGrid) && !flag)
		{
			((Component)info2).transform.position = ((Component)buttonGrid).transform.position;
			((Component)(object)info2).Rect().anchoredPosition = new Vector2(((Component)(object)info2).Rect().anchoredPosition.x + posInfo2.x, posInfo2.y);
			if (buttonGrid.area != null)
			{
				info2.SetArea(buttonGrid.area);
			}
			else
			{
				info2.SetRecipe(buttonGrid.recipe);
			}
			((Component)(object)info2).SetActive(enable: true);
		}
		else
		{
			((Component)(object)info2).SetActive(enable: false);
		}
		firstRefresh = false;
	}

	public void SelectCategory(string cat)
	{
		if (dirtyCat || !(currentCat == cat))
		{
			dirtyCat = false;
			groupTab.Select(catDic[cat]);
			RefreshCategory(cat);
		}
	}

	public void Select(AM_Picker.Result r)
	{
		EInput.Consume(consumeAxis: false, 10);
		Debug.Log((object)EInput.skipFrame);
		ClearSearch(refresh: false);
		RefreshCategory(r.source.recipeCat);
		foreach (object @object in list.objects)
		{
			Recipe recipe = @object as Recipe;
			if (r.source == recipe.source && (r.thing == null || r.thing.idSkin == recipe.idSkin))
			{
				int index = list.GetIndex(recipe);
				if (index != -1)
				{
					list.dsv.scrollByItemIndex(index);
					list.Refresh();
				}
				break;
			}
		}
		ButtonGrid[] componentsInChildren = ((Component)list).GetComponentsInChildren<ButtonGrid>();
		foreach (ButtonGrid buttonGrid in componentsInChildren)
		{
			if (buttonGrid.recipe.source == r.source && (r.thing == null || r.thing.idSkin == buttonGrid.recipe.idSkin))
			{
				info1.lastMats[buttonGrid.recipe.id] = r.mat.id;
				((UnityEvent)((Button)buttonGrid).onClick).Invoke();
				break;
			}
		}
	}

	public void Unselect()
	{
		info1.SetRecipe(null);
		list.Select(null);
	}

	public void RefreshCategoryArea()
	{
		UIDynamicList uIDynamicList = listArea;
		List<Area> list = new List<Area>();
		foreach (SourceArea.Row row in EMono.sources.areas.rows)
		{
			Area area = Area.Create(row.id);
			area.data.name = null;
			list.Add(area);
		}
		uIDynamicList.Clear();
		object selected = null;
		uIDynamicList.callbacks = new UIList.Callback<Area, ButtonGrid>
		{
			onClick = (Area a, ButtonGrid b) =>
			{
				SE.Click();
				ActionMode.CreateArea.SetArea(a);
				if (EMono.scene.actionMode != ActionMode.CreateArea)
				{
					ActionMode.CreateArea.Activate();
				}
				EMono.ui.hud.hint.Refresh();
				info1.SetArea(a);
			},
			onRedraw = (Area a, ButtonGrid b, int i) =>
			{
				b.SetRecipe(a);
				if (info1.area != null && a.source == info1.area.source)
				{
					selected = a;
				}
			}
		};
		foreach (Area item in list)
		{
			if (item.isListable)
			{
				uIDynamicList.Add(item);
			}
		}
		uIDynamicList.List();
	}

	public void RefreshCategory(string cat)
	{
		cat = cat.IsEmpty(categories[0]);
		EMono.player.pref.lastBuildCategory = cat;
		currentCat = cat;
		list.Clear();
		object selected = null;
		counts.Clear();
		list.callbacks = new UIList.Callback<Recipe, ButtonGrid>
		{
			onClick = (Recipe a, ButtonGrid b) =>
			{
				SE.Click();
				EMono.ui.hud.hint.Refresh();
				EMono.player.pref.lastBuildRecipe = a.source.id;
				if (a.UseStock && (a.ingredients[0].uid == 0 || a.ingredients[0].thing == null))
				{
					Debug.LogError((object)("expection: invalid ingredient:" + a.ingredients[0].uid));
				}
				if (info1.recipe != a && !a.UseStock)
				{
					foreach (Recipe.Ingredient ingredient in a.ingredients)
					{
						ingredient.SetThing();
					}
				}
				if (a.UseStock && (a.ingredients[0].uid == 0 || a.ingredients[0].thing == null))
				{
					Debug.LogError((object)("expection: invalid ingredient:" + a.ingredients[0].uid));
				}
				info1.SetRecipe(a);
				if (a.UseStock && (a.ingredients[0].uid == 0 || a.ingredients[0].thing == null))
				{
					Debug.LogError((object)("expection: invalid ingredient:" + a.ingredients[0].uid));
				}
				a.OnChangeIngredient();
				ActionMode.Build.StartBuild(a, () => list.GetComp<ButtonGrid>((object)a));
				info1.SetRecipe(a);
				list.Select(a);
				if (a.UseStock && (a.ingredients[0].uid == 0 || a.ingredients[0].thing == null))
				{
					Debug.LogError((object)("expection: invalid ingredient:" + a.ingredients[0].uid));
				}
			},
			onRedraw = (Recipe a, ButtonGrid b, int i) =>
			{
				((Component)(object)b).SetActive(a != null);
				if (a != null)
				{
					b.SetRecipe(a);
					if (info1.recipe != null && a.id == info1.recipe.id)
					{
						selected = a;
					}
					a.BuildIngredientList();
				}
			},
			onList = (UIList.SortMode m) =>
			{
				string[] array = categories;
				foreach (string key in array)
				{
					counts[key] = 0;
				}
				if (inputSearch.text != "")
				{
					foreach (Recipe searchRecipe in searchRecipes)
					{
						if (searchRecipe.UseStock)
						{
							Thing thing = searchRecipe.ingredients[0].thing;
							if (thing == null || thing.isDestroyed || thing.ExistsOnMap || (thing.parentCard != null && thing.parentCard.c_lockLv > 0))
							{
								continue;
							}
						}
						list.Add(searchRecipe);
					}
					return;
				}
				foreach (RecipeSource item in RecipeManager.list)
				{
					if (EMono.debug.godBuild || !(item.row.GetAlias != "block_invisi") || (item.ShouldList() && !item.row.tileType.EditorTile && EMono.player.recipes.IsKnown(item.id) && (item.row.factory.Length == 0 || !(item.row.factory[0] == "none"))))
					{
						counts[item.recipeCat]++;
						if (!(item.recipeCat != cat))
						{
							for (int j = 0; j < ((item.row.skins != null) ? item.row.skins.Length : 0) + 1; j++)
							{
								Recipe recipe = Recipe.Create(item);
								recipe.idSkin = j;
								list.Add(recipe);
							}
						}
					}
				}
				if (!EMono.debug.hidePCItemsInBuild)
				{
					foreach (Thing thing2 in EMono._map.Stocked.Things)
					{
						if (EMono._map.Stocked.ShouldListAsResource(thing2))
						{
							counts[thing2.trait.RecipeCat]++;
							if (thing2.trait.RecipeCat == cat)
							{
								Card rootCard = thing2.GetRootCard();
								if (rootCard != null && rootCard.c_lockLv == 0)
								{
									list.Add(thing2.trait.GetBuildModeRecipe());
								}
							}
						}
					}
					EMono.pc.things.Foreach((Thing t) =>
					{
						if (!t.trait.CanOnlyCarry && t.trait.CanBeDropped && !t.c_isImportant && !t.isEquipped && !(t.trait is TraitAbility))
						{
							counts[t.trait.RecipeCat]++;
							if (t.trait.RecipeCat == cat && t.invY != 1)
							{
								list.Add(t.trait.GetBuildModeRecipe());
							}
						}
					});
				}
				if (cat == "other")
				{
					list.objects.Sort((object a, object b) => string.Compare((a as Recipe).id, (b as Recipe).id));
				}
				else if (cat == "wall" || cat == "floor" || cat == "foundation" || cat == "obj")
				{
					list.objects.Sort((object a, object b) => (a as Recipe).renderRow.sort - (b as Recipe).renderRow.sort);
				}
				else
				{
					list.objects.Sort((object a, object b) =>
					{
						Recipe recipe2 = a as Recipe;
						Recipe recipe3 = b as Recipe;
						int num = recipe2.renderRow.sort - recipe3.renderRow.sort;
						if (num == 0)
						{
							RecipeCard recipeCard = recipe2 as RecipeCard;
							RecipeCard recipeCard2 = recipe3 as RecipeCard;
							num = ((recipeCard == null || recipeCard2 == null) ? string.Compare(recipe2.id, recipe3.id) : string.Compare(recipeCard.sourceCard._origin.IsEmpty(recipeCard.sourceCard.id), recipeCard2.sourceCard._origin.IsEmpty(recipeCard2.sourceCard.id)));
							if (num == 0)
							{
								num = (recipe2.IngAsProduct ? recipe2.ingredients[0].uid : 0) - (recipe3.IngAsProduct ? recipe3.ingredients[0].uid : 0);
							}
						}
						return num;
					});
				}
				array = categories;
				foreach (string text in array)
				{
					if (!(text == "area") && !(text == ""))
					{
						if (counts[text] == 0)
						{
							((Text)tabs[text].subText).text = "";
						}
						else
						{
							((Text)tabs[text].subText).text = counts[text].ToString() ?? "";
						}
					}
				}
			}
		};
		list.List();
		if (lastCat != currentCat)
		{
			list.Scroll();
		}
		groupTab.Select(catDic[cat]);
		if (selected != null)
		{
			list.Select(selected);
		}
		lastCat = currentCat;
		((Component)(object)list).RebuildLayoutTo<BuildMenu>();
	}

	public void OnClickPicker()
	{
		ActionMode.Picker.Activate();
	}
}
