using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class LayerHire : ELayer
{
	public UIList list;

	public override void OnAfterInit()
	{
		Refresh();
	}

	public void Refresh()
	{
		list.Clear();
		list.callbacks = new UIList.Callback<HireInfo, ButtonChara>
		{
			onClick = (HireInfo a, ButtonChara b) =>
			{
			},
			onInstantiate = (HireInfo a, ButtonChara b) =>
			{
				//IL_0072: Unknown result type (might be due to invalid IL or missing references)
				//IL_007c: Expected Obj, but got Unknown
				//IL_0093: Unknown result type (might be due to invalid IL or missing references)
				//IL_009d: Expected Obj, but got Unknown
				Chara chara = a.chara;
				b.SetChara(chara, ButtonChara.Mode.Hire);
				CalcGold.Hire(chara);
				((Text)b.item.text2).text = a.Days.ToString() ?? "";
				((UnityEvent)((Button)b.item.button1).onClick).AddListener((UnityAction)(() =>
				{
					a.isNew = false;
					Refresh();
					ELayer.ui.AddLayerDontCloseOthers<LayerChara>().SetChara(a.chara);
				}));
				((UnityEvent)((Button)b.item.button2).onClick).AddListener((UnityAction)(() =>
				{
					//IL_003c: Unknown result type (might be due to invalid IL or missing references)
					//IL_0046: Expected Obj, but got Unknown
					a.isNew = false;
					a.chara.ShowDialog("_chara", "4-1").onKill.AddListener((UnityAction)Refresh);
				}));
				((Component)(object)b.item.image1).SetActive(a.isNew);
			},
			onRefresh = null
		};
		foreach (HireInfo item in ELayer.Home.listReserve)
		{
			if (!item.chara.IsHomeMember() && !item.chara.currentZone.IsPlayerFaction)
			{
				list.Add(item);
			}
		}
		list.Refresh();
		((Component)(object)this).RebuildLayout(recursive: true);
	}

	public override void OnKill()
	{
		ELayer.Branch.ClearNewRecruits();
	}
}
