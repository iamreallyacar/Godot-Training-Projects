using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class LayerPickPCC : ELayer
{
	public UIItemPCCPart mold;

	public LayoutGroup layoutParts;

	private UIItemPCC _uiItemPcc;

	private UIPCC _uiPcc;

	private List<UIItemPCCPart> _items = new List<UIItemPCCPart>();

	private List<Outline> _outlines = new List<Outline>();

	private static readonly Dictionary<Part, BaseModPackage> _cached = new Dictionary<Part, BaseModPackage>();

	private static readonly Regex _idRegex = new Regex("(\\d+)|(\\D+)", RegexOptions.Compiled);

	public void Activate(UIPCC uiPcc, UIItemPCC uiItemPcc)
	{
		_uiPcc = uiPcc;
		_uiItemPcc = uiItemPcc;
		PopulateButtons();
	}

	private void Update()
	{
		SpriteProvider provider = _uiPcc.actor.provider;
		int frame = (provider.currentFrame + 2) % 4;
		foreach (UIItemPCCPart item in _items)
		{
			item.SetSpriteIndex(provider.currentDir, frame);
		}
	}

	public void PopulateButtons()
	{
		//IL_00a1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ab: Expected Obj, but got Unknown
		//IL_0130: Unknown result type (might be due to invalid IL or missing references)
		//IL_013a: Expected Obj, but got Unknown
		//IL_0171: Unknown result type (might be due to invalid IL or missing references)
		//IL_0176: Unknown result type (might be due to invalid IL or missing references)
		//IL_0192: Unknown result type (might be due to invalid IL or missing references)
		//IL_0193: Unknown result type (might be due to invalid IL or missing references)
		List<Part> list = _uiItemPcc.parts.ToList();
		list.Sort(PartSorter);
		foreach (Part part in list)
		{
			UIItemPCCPart item = Util.Instantiate<UIItemPCCPart>(mold, (Component)(object)layoutParts);
			if (part == _uiItemPcc.part)
			{
				SetOutline(item.outline);
			}
			if (part == null)
			{
				((UnityEvent)((Button)item.button).onClick).AddListener((UnityAction)(() =>
				{
					((Slider)_uiItemPcc.slider).value = 0f;
					SetOutline(item.outline);
				}));
				item.button.tooltip.lang = "empty";
			}
			else
			{
				ModItem<Texture2D> modItem = part.modTextures.TryGetValue("walk");
				if (modItem == null)
				{
					Object.Destroy((Object)(object)((Component)item).gameObject);
					continue;
				}
				item.button.tooltip.lang = GetPartProviderString(part);
				((UnityEvent)((Button)item.button).onClick).AddListener((UnityAction)(() =>
				{
					((Slider)_uiItemPcc.slider).value = _uiItemPcc.parts.IndexOf(part);
					SetOutline(item.outline);
				}));
				item.SetSprites(IO.LoadPNG(modItem.fileInfo.FullName, (FilterMode)0));
				Color color = _uiPcc.pcc.data.GetColor(_uiItemPcc.idPartSet);
				((Graphic)item.button.icon).color = _uiPcc.pccm.ApplyColorMod(color);
			}
			_items.Add(item);
		}
		void SetOutline(Outline outline)
		{
			_outlines.Add(outline);
			foreach (Outline outline in _outlines)
			{
				((Behaviour)outline).enabled = false;
			}
			((Behaviour)outline).enabled = true;
		}
	}

	public static string GetPartProviderString(Part part)
	{
		//IL_002c: Unknown result type (might be due to invalid IL or missing references)
		return "ID: " + part.id + "\n<i>" + GetPartProvider(part).title.TagColor(Color.cyan) + "</i>\n" + PathStringExtension.ShortPath(part.dir);
	}

	public static BaseModPackage GetPartProvider(Part part)
	{
		if (part == null)
		{
			return null;
		}
		if (_cached.TryGetValue(part, out var value))
		{
			return value;
		}
		string dir = part.dir;
		value = BaseModManager.Instance.packages.FirstOrDefault((BaseModPackage p) => dir.StartsWith(p.dirInfo.FullName)) ?? new BaseModPackage
		{
			title = "unknownAuthor".lang()
		};
		return _cached[part] = value;
	}

	public static int PartSorter(Part lhs, Part rhs)
	{
		if (lhs == null)
		{
			if (rhs != null)
			{
				return -1;
			}
			return 0;
		}
		if (rhs == null)
		{
			return 1;
		}
		int num = GetPartSortOrder(lhs);
		int num2 = GetPartSortOrder(rhs);
		if (num != num2)
		{
			return num - num2;
		}
		string id = lhs.id;
		string id2 = rhs.id;
		if (id == id2)
		{
			return 0;
		}
		bool flag = int.TryParse(id, out var result);
		bool flag2 = int.TryParse(id2, out var result2);
		if (flag & flag2)
		{
			return result.CompareTo(result2);
		}
		if (flag)
		{
			return -1;
		}
		if (flag2)
		{
			return 1;
		}
		MatchCollection matchCollection = _idRegex.Matches(id);
		MatchCollection matchCollection2 = _idRegex.Matches(id2);
		int num3 = Math.Min(matchCollection.Count, matchCollection2.Count);
		for (int i = 0; i < num3; i++)
		{
			string value = matchCollection[i].Value;
			string value2 = matchCollection2[i].Value;
			bool flag3 = int.TryParse(value, out var result3);
			bool flag4 = int.TryParse(value2, out var result4);
			int num4 = ((!(flag3 & flag4)) ? string.Compare(value, value2, StringComparison.OrdinalIgnoreCase) : result3.CompareTo(result4));
			if (num4 != 0)
			{
				return num4;
			}
		}
		return matchCollection.Count - matchCollection2.Count;
		static int GetPartSortOrder(Part part)
		{
			int num5 = BaseModManager.Instance.packages.IndexOf(GetPartProvider(part));
			if (num5 < 0)
			{
				return int.MaxValue;
			}
			return num5;
		}
	}
}
