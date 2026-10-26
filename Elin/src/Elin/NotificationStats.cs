using System;
using UnityEngine;
using UnityEngine.UI;

public class NotificationStats : BaseNotification
{
	public Func<BaseStats> stats;

	public override bool Visible => !text.IsEmpty();

	public override bool Interactable => !stats().source.GetDetail().IsEmpty();

	public override Action<UITooltip> onShowTooltip => (UITooltip t) =>
	{
		stats().WriteNote(t.note);
	};

	public override Sprite Sprite => stats().GetSprite();

	public override void OnClick()
	{
		EClass.ui.AddLayer<LayerChara>().SetChara(EClass.pc);
	}

	public override int GetSortVal()
	{
		return 5000000 + stats().GetSortVal();
	}

	public override void OnRefresh()
	{
		//IL_0085: Unknown result type (might be due to invalid IL or missing references)
		BaseStats baseStats = stats();
		text = baseStats.GetText() + ((EClass.debug.showExtra && !baseStats.GetText().IsEmpty()) ? ("(" + baseStats.GetValue() + ")") : "");
		((Graphic)item.button.mainText).color = baseStats.GetColor(item.button.skinRoot.GetButton().colorProf);
	}
}
