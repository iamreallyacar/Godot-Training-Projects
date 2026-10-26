using System.Linq;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class LayerPolicy : ELayer
{
	public UIList listPolicyLaw;

	public UIList listPolicyEconomy;

	public UIList listPolicyLife;

	public Material matGrayscale;

	public override void OnInit()
	{
		RefreshPolicy();
	}

	public void RefreshPolicy()
	{
		RefreshPolicyList(listPolicyLaw, "law", "department_law");
		RefreshPolicyList(listPolicyEconomy, "economy", "department_economy");
		RefreshPolicyList(listPolicyLife, "life", "department_life");
		RefreshPolicyIcons();
	}

	public void RefreshPolicyList(UIList list, string cat, string plan)
	{
		list.callbacks = new UIList.Callback<Policy, UIButton>
		{
			onClick = (Policy a, UIButton b) =>
			{
			},
			onInstantiate = (Policy a, UIButton b) =>
			{
				//IL_0037: Unknown result type (might be due to invalid IL or missing references)
				//IL_0041: Expected Obj, but got Unknown
				b.mainText.SetText(a.Name);
				((UnityEvent)((Button)b).onClick).AddListener((UnityAction)(() =>
				{
					if (!a.active && ELayer.Branch.policies.CurrentAP() + a.Cost > ELayer.Branch.MaxAP)
					{
						SE.Beep();
					}
					else
					{
						SE.ClickOk();
						a.active = !a.active;
						ELayer.Branch.policies.RefreshEffects();
						RefreshPolicyIcons();
					}
				}));
				b.refObj = a;
				b.tooltip.onShowTooltip = (UITooltip tp) =>
				{
					a.WriteNote(tp.note);
				};
			},
			onList = (UIList.SortMode m) =>
			{
				foreach (Policy item in ELayer.Branch.policies.list.Where((Policy p) => p.source.categorySub == cat))
				{
					list.Add(item);
				}
			},
			onSort = (Policy a, UIList.SortMode m) => a.GetSortVal(m),
			onRefresh = null
		};
		list.List();
		((Component)list).GetComponentInChildren<CanvasGroup>().alpha = ((list.items.Count > 0) ? 0.9f : 0.4f);
	}

	public void RefreshPolicyIcons()
	{
		int num = ELayer.Branch.policies.CurrentAP();
		UIList[] array = new UIList[3] { listPolicyLaw, listPolicyLife, listPolicyEconomy };
		for (int i = 0; i < array.Length; i++)
		{
			UIButton[] componentsInChildren = ((Component)array[i]).GetComponentsInChildren<UIButton>();
			foreach (UIButton obj in componentsInChildren)
			{
				Policy policy = obj.refObj as Policy;
				((Graphic)obj.icon).material = (policy.active ? null : matGrayscale);
				((Component)(object)obj.imageCheck).SetActive(policy.active);
				obj.subText.SetText(policy.Cost.ToString() ?? "", (num + policy.Cost <= ELayer.Branch.MaxAP || policy.active) ? FontColor.Good : FontColor.Bad);
			}
		}
	}
}
