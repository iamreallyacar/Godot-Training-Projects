using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class LayerCraftFloat : ELayer
{
	public static LayerCraftFloat Instance;

	public UIDynamicList list;

	public Recipe recipe;

	public UIButton moldButtonContext;

	public int maxSize;

	public int paddingY;

	public int paddingY2;

	public string idLastRecipe;

	public override void OnInit()
	{
		Instance = this;
	}

	public override void OnSwitchContent(Window window)
	{
		if (ELayer.core.IsGameStarted)
		{
			ELayer.game.updater.recipe.Build(ELayer.pc.pos, RecipeUpdater.Mode.Immediate);
		}
	}

	public void Update()
	{
		if (EInput.middleMouse.down)
		{
			ButtonGrid componentOf = InputModuleEX.GetComponentOf<ButtonGrid>();
			if (Object.op_Implicit((Object)(object)componentOf) && ((Component)componentOf).transform.IsChildOf(((Component)this).transform))
			{
				Recipe recipe = componentOf.recipe;
				if (recipe != null && windows[0].idTab == 0)
				{
					ShowContextMenu(recipe);
				}
			}
		}
		if (Input.GetMouseButton(0))
		{
			ButtonGrid componentOf2 = InputModuleEX.GetComponentOf<ButtonGrid>();
			if (Object.op_Implicit((Object)(object)componentOf2) && ((Component)componentOf2).transform.IsChildOf(((Component)this).transform) && ELayer.player.waitingInput && ELayer.pc.HasNoGoal && componentOf2.recipe.id == idLastRecipe)
			{
				list.callbacks.OnClick(componentOf2.recipe, (Component)(object)componentOf2);
			}
		}
		else
		{
			idLastRecipe = null;
		}
	}

	public void OnCompleteCraft()
	{
	}

	public void RefreshCraft()
	{
		list.callbacks = new UIList.Callback<Recipe, ButtonGrid>
		{
			onClick = (Recipe a, ButtonGrid b) =>
			{
				ELayer.ui.RemoveLayers();
				ELayer.game.updater.recipe.Build(ELayer.pc.pos, RecipeUpdater.Mode.Validate);
				if (!RecipeUpdater.recipes.Contains(a))
				{
					SE.BeepSmall();
					ELayer.game.updater.recipe.Build(ELayer.pc.pos, RecipeUpdater.Mode.Immediate);
				}
				else
				{
					a.OnChangeIngredient();
					recipe = a;
					idLastRecipe = recipe.id;
					if (!ELayer.player.waitingInput)
					{
						SE.BeepSmall();
					}
					else
					{
						TaskCraft taskCraft = new TaskCraft
						{
							recipe = recipe,
							num = 1,
							repeat = false,
							floatMode = true
						};
						taskCraft.ResetReq();
						if (!taskCraft.IsIngredientsValid(destoryResources: false, taskCraft.num))
						{
							SE.Beep();
						}
						else
						{
							ELayer.pc.SetAI(taskCraft);
							ActionMode.Adv.SetTurbo();
						}
					}
				}
			},
			onRedraw = (Recipe a, ButtonGrid b, int i) =>
			{
				b.SetCraftRecipe(a, ButtonGrid.Mode.RecipeGrid, tooltip: true);
				if (!ELayer.player.recipes.hoveredRecipes.Contains(a.id))
				{
					b.Attach("recipe_new", rightAttach: false);
				}
				b.onRightClick = () =>
				{
					ShowContextMenu(a);
				};
			},
			onList = (UIList.SortMode m) =>
			{
				foreach (Recipe recipe in RecipeUpdater.recipes)
				{
					list.Add(recipe);
				}
			}
		};
		list.List();
		RefreshSize();
		list.dsv.OnResize();
	}

	public void ShowContextMenu(Recipe a)
	{
		//IL_02c2: Unknown result type (might be due to invalid IL or missing references)
		//IL_02cc: Expected Obj, but got Unknown
		UIContextMenu m = ELayer.ui.CreateContextMenuInteraction();
		Point point = ELayer.pc.pos.Copy();
		foreach (Recipe.Ingredient ing in a.ingredients)
		{
			UIContextMenu uIContextMenu = ((a.ingredients.Count == 1) ? m : m.AddChild(ing.GetName() + "x" + ing.req));
			List<Thing> list = new List<Thing>();
			foreach (Thing thing in ELayer.pc.things)
			{
				thing.GetIngredients(ing, list);
			}
			for (int i = point.x - 1; i < point.x + 2; i++)
			{
				if (i < 0 || i >= ELayer._map.Size)
				{
					continue;
				}
				for (int j = point.z - 1; j < point.z + 2; j++)
				{
					if (j < 0 || j >= ELayer._map.Size)
					{
						continue;
					}
					Cell cell = ELayer._map.cells[i, j];
					if (cell.detail == null || cell.detail.things.Count == 0)
					{
						continue;
					}
					foreach (Thing thing2 in cell.detail.things)
					{
						thing2.GetIngredients(ing, list);
					}
				}
			}
			foreach (Thing t in list)
			{
				UIButton uIButton = Util.Instantiate<UIButton>(moldButtonContext, (Component)null);
				uIContextMenu.AddGameObject<UIButton>(uIButton);
				t.SetImage(uIButton.icon);
				((Text)uIButton.mainText).text = t.Name + ((t.parent == ELayer.pc) ? "" : ("(" + ((t.parent == ELayer._zone) ? "ground".lang() : (t.parent as Card)?.Name) + ")"));
				((UnityEvent)((Button)uIButton).onClick).AddListener((UnityAction)(() =>
				{
					ing.thing = t;
					SE.ClickOk();
					this.list.List();
					m.Hide();
				}));
			}
		}
		m.Show();
	}

	public void RefreshDisassemble()
	{
		list.callbacks = new UIList.Callback<Thing, ButtonGrid>
		{
			onClick = (Thing a, ButtonGrid b) =>
			{
				if (!ELayer.player.waitingInput)
				{
					SE.BeepSmall();
				}
				else
				{
					a.Disassemble();
					ELayer.player.EndTurn();
				}
			},
			onRedraw = (Thing a, ButtonGrid b, int i) =>
			{
				b.SetCard(a, ButtonGrid.Mode.RecipeGrid, (UINote n) =>
				{
					RecipeSource recipeSource = RecipeManager.Get(a.id);
					if (recipeSource != null)
					{
						n.Space();
						Recipe.Create(recipeSource).WriteReqSkill(n);
					}
				});
				((Component)(object)b.mainText).SetActive(enable: false);
			},
			onList = (UIList.SortMode m) =>
			{
				foreach (Thing item in RecipeUpdater.listD)
				{
					list.Add(item);
				}
			}
		};
		list.List();
		RefreshSize();
		list.dsv.OnResize();
	}

	public void RefreshSize()
	{
		//IL_0035: Unknown result type (might be due to invalid IL or missing references)
		//IL_004b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0089: Unknown result type (might be due to invalid IL or missing references)
		((Behaviour)((Component)list.dsv).GetComponent<UIScrollView>()).enabled = list.ItemCount > 0;
		RectTransform val = ((Component)(object)windows[0]).Rect();
		float x = val.sizeDelta.x;
		float num = ((Component)(object)list).Rect().sizeDelta.y;
		if (num > (float)maxSize)
		{
			num = maxSize;
		}
		val.sizeDelta = new Vector2(x, num + (float)((list.ItemCount > 0) ? paddingY : paddingY2));
		((Component)(object)val).RebuildLayout();
	}
}
