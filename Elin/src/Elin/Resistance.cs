using UnityEngine;
using UnityEngine.UI;

public class Resistance : Element
{
	public override bool ShowPotential => false;

	public override bool ShowXP => false;

	public override string ShortName => EClass.sources.elements.alias.TryGetValue(source.aliasParent)?.GetName() ?? source.aliasParent;

	public override bool CanLink(ElementContainer owner)
	{
		return !IsGlobalElement;
	}

	public override Sprite GetIcon(string suffix = "")
	{
		return SpriteSheet.Get("Media/Graphics/Icon/Element/icon_elements", "ele_" + source.alias) ?? SpriteSheet.Get("Media/Graphics/Icon/Element/icon_elements", "ele_resist");
	}

	public override void SetTextValue(UIText text, bool shorten = false)
	{
		((Text)text).text = "";
	}
}
