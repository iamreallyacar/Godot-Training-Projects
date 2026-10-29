using UnityEngine;
using UnityEngine.UI;

public class NotificationBuff : NotificationCondition
{
	public override int idSprite => 0;

	public override bool Interactable => true;

	public override ItemNotice GetMold()
	{
		return WidgetStats.Instance.moldBuff;
	}

	public override void OnRefresh()
	{
		if ((Object)(object)item.button.icon.sprite == (Object)(object)EClass.core.refs.spriteDefaultCondition)
		{
			OnInstantiate();
		}
		text = condition.GetText() + (EClass.debug.showExtra ? (" " + condition.value) : "");
		item.textDuration.SetText(condition.TextDuration);
		((Component)(object)item.textDuration).SetActive(condition.HasDuration);
	}

	public override void OnInstantiate()
	{
		//IL_0036: Unknown result type (might be due to invalid IL or missing references)
		item.button.icon.sprite = condition.GetSprite();
		((Graphic)item.button.icon).color = condition.GetSpriteColor();
		((Graphic)item.button.icon).SetNativeSize();
	}
}
