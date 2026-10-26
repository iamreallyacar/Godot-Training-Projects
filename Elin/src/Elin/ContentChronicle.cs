using UnityEngine;
using UnityEngine.UI;

public class ContentChronicle : EContent
{
	public UIList list;

	public override void OnSwitchContent(int idTab)
	{
		list.callbacks = new UIList.Callback<MsgLog.Data, UIItem>
		{
			onInstantiate = (MsgLog.Data a, UIItem b) =>
			{
				((Text)b.text1).text = a.text;
				if (!a.col.IsEmpty())
				{
					b.text1.SetColor(a.col.ToEnum<FontColor>());
				}
			}
		};
		list.Clear();
		foreach (MsgLog.Data item in EClass.game.log.GetList())
		{
			list.Add(item);
		}
		list.Refresh();
		((Component)(object)this).RebuildLayout(recursive: true);
	}
}
