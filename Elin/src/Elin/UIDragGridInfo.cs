using System.Collections.Generic;
using System.Linq;
using UnityEngine;
using UnityEngine.UI;

public class UIDragGridInfo : EMono
{
	public Window window;

	public UIText textHeader;

	public Transform transMold;

	public Transform moldThing;

	public Transform moldPlus;

	public Transform moldEqual;

	public Transform moldOr;

	public Transform moldCat;

	public Transform moldUnknown;

	public UIList list;

	public Card owner;

	public UINote note;

	private void Awake()
	{
		((Component)(object)window).SetActive(enable: false);
		((Component)(object)transMold).SetActive(enable: false);
	}

	public void Refresh()
	{
		Init(owner);
	}

	public void Init(Card _owner)
	{
		owner = _owner;
		TraitCrafter crafter = owner.trait as TraitCrafter;
		if (crafter == null)
		{
			return;
		}
		((Text)textHeader).text = "knownRecipe".lang();
		List<SourceRecipe.Row> recipes = EMono.sources.recipes.rows.Where((SourceRecipe.Row r) => r.factory == crafter.IdSource).ToList();
		if (recipes.Count == 0)
		{
			return;
		}
		list.callbacks = new UIList.Callback<SourceRecipe.Row, LayoutGroup>
		{
			onClick = (SourceRecipe.Row a, LayoutGroup b) =>
			{
			},
			onInstantiate = (SourceRecipe.Row a, LayoutGroup b) =>
			{
				for (int i = 0; i < crafter.numIng; i++)
				{
					if (i != 0)
					{
						Util.Instantiate<Transform>(moldPlus, (Component)(object)b);
					}
					string[] array = i switch
					{
						1 => a.ing2, 
						0 => a.ing1, 
						_ => a.ing3, 
					};
					if (array.IsEmpty())
					{
						break;
					}
					string[] array2 = array;
					foreach (string text in array2)
					{
						if (text != array[0])
						{
							Util.Instantiate<Transform>(moldOr, (Component)(object)b);
						}
						AddThing(text, null);
					}
				}
				Util.Instantiate<Transform>(moldEqual, (Component)(object)b);
				AddThing(a.thing, (a.type == "FixedResource") ? "noInherit" : null);
				void AddThing(string id, string lang)
				{
					if (id.IsEmpty() || id == "notImplemented" || id == "any")
					{
						((Component)Util.Instantiate<Transform>(moldUnknown, (Component)(object)b)).GetComponentInChildren<UIButton>().tooltip.lang = "???";
					}
					else
					{
						id = id.Replace("%", "@");
						string[] array3 = id.Split('@');
						string text2 = "";
						id = array3[0];
						if (id.StartsWith('#'))
						{
							text2 = id.Replace("#", "");
							id = EMono.sources.categories.map[text2].GetIdThing();
						}
						CardRow cardRow = EMono.sources.cards.map[id];
						SourceMaterial.Row mat = cardRow.DefaultMaterial;
						if (array3.Length >= 2)
						{
							mat = ((!(array3[1] == "gelatin")) ? EMono.sources.materials.alias[array3[1]] : EMono.sources.materials.alias["jelly"]);
						}
						Transform val = Util.Instantiate<Transform>(moldThing, (Component)(object)b);
						Image componentInChildren = ((Component)val).GetComponentInChildren<Image>();
						UIButton component = ((Component)componentInChildren).GetComponent<UIButton>();
						cardRow.SetImage(componentInChildren, null, cardRow.GetColorInt(mat));
						string s = cardRow.GetName();
						if (!text2.IsEmpty() || lang != null)
						{
							((Component)Util.Instantiate<Transform>(moldCat, (Component)(object)val)).GetComponentInChildren<UIText>().SetText((lang ?? "category").lang());
							if (lang == null)
							{
								string name = EMono.sources.categories.map[text2].GetName();
								s = "ingCat".lang(name);
							}
						}
						component.tooltip.lang = s.ToTitleCase();
					}
				}
			},
			onList = (UIList.SortMode m) =>
			{
				foreach (SourceRecipe.Row item in recipes)
				{
					if (item.tag.Contains("known") || EMono.player.knownCraft.Contains(item.id) || EMono.debug.godCraft)
					{
						list.Add(item);
					}
				}
			}
		};
		list.List();
		TraitRollingFortune traitRollingFortune = owner.trait as TraitRollingFortune;
		((Component)(object)note).SetActive(traitRollingFortune != null);
		if (traitRollingFortune != null)
		{
			EMono._zone.GetOrCreateFortuneRollData().WriteNote(note);
		}
		((Component)(object)window).SetActive(enable: true);
		((Component)(object)window).RebuildLayout(recursive: true);
	}

	public void InitFuel(Card _owner)
	{
		owner = _owner;
		((Text)textHeader).text = "knownFuel".lang();
		List<SourceThing.Row> fuels = new List<SourceThing.Row>();
		foreach (SourceThing.Row row in EMono.sources.things.rows)
		{
			if (owner.trait.IsFuel(row.id))
			{
				fuels.Add(row);
			}
		}
		list.callbacks = new UIList.Callback<SourceThing.Row, LayoutGroup>
		{
			onClick = (SourceThing.Row a, LayoutGroup b) =>
			{
			},
			onInstantiate = (SourceThing.Row a, LayoutGroup b) =>
			{
				AddThing(a.id);
				Util.Instantiate<Transform>(moldEqual, (Component)(object)b);
				AddThing(owner.id);
				void AddThing(string id)
				{
					if (id.IsEmpty() || id == "notImplemented" || id == "any")
					{
						((Component)Util.Instantiate<Transform>(moldUnknown, (Component)(object)b)).GetComponentInChildren<UIButton>().tooltip.lang = "???";
					}
					else
					{
						id = id.Replace("%", "@");
						string[] array = id.Split('@');
						string cat = "";
						id = array[0];
						if (id.StartsWith('#'))
						{
							cat = id.Replace("#", "");
							List<CardRow> list = EMono.sources.cards.rows.Where((CardRow r) => r.Category.IsChildOf(cat)).ToList();
							list.Sort((CardRow cardRow2, CardRow cardRow3) => cardRow2.value - cardRow3.value);
							id = list[0].id;
						}
						CardRow cardRow = EMono.sources.cards.map[id];
						SourceMaterial.Row mat = cardRow.DefaultMaterial;
						if (array.Length >= 2)
						{
							mat = ((!(array[1] == "gelatin")) ? EMono.sources.materials.alias[array[1]] : EMono.sources.materials.alias["jelly"]);
						}
						Transform val = Util.Instantiate<Transform>(moldThing, (Component)(object)b);
						Image componentInChildren = ((Component)val).GetComponentInChildren<Image>();
						UIButton component = ((Component)componentInChildren).GetComponent<UIButton>();
						cardRow.SetImage(componentInChildren, null, cardRow.GetColorInt(mat));
						string s = cardRow.GetName();
						if (!cat.IsEmpty())
						{
							Transform val2 = Util.Instantiate<Transform>(moldCat, (Component)(object)val);
							string name = EMono.sources.categories.map[cat].GetName();
							((Component)val2).GetComponentInChildren<UIText>().SetText("(" + "category".lang() + ")");
							s = "ingCat".lang(name);
						}
						component.tooltip.lang = s.ToTitleCase();
					}
				}
			},
			onList = (UIList.SortMode m) =>
			{
				foreach (SourceThing.Row item in fuels)
				{
					list.Add(item);
				}
			}
		};
		list.List();
		((Component)(object)window).SetActive(enable: true);
		((Component)(object)window).RebuildLayout(recursive: true);
	}
}
