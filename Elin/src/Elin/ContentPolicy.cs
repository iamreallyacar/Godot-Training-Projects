using System.Linq;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class ContentPolicy : EContent
{
	public UIList listPolicyLaw;

	public UIList listPolicyEconomy;

	public UIList listPolicyLife;

	public UIList listUtility;

	public Material matGrayscale;

	public override void OnSwitchContent(int idTab)
	{
		EClass.Branch.policies.Validate();
		RefreshPolicy();
	}

	public void RefreshPolicy()
	{
		RefreshPolicyList(listPolicyLaw, "law", "department_law");
		RefreshPolicyList(listPolicyEconomy, "economy", "department_economy");
		RefreshPolicyList(listPolicyLife, "life", "department_life");
		RefreshPolicyList(listUtility, "utility", "department_utility");
		((Component)(object)listUtility).SetActive(EClass.Branch.lv >= 2 || EClass.debug.enable);
		RefreshPolicyIcons();
		((Component)(object)((Component)this).GetComponentInParent<Layer>()).RebuildLayout(recursive: true);
		((Component)(object)this).RebuildLayout(recursive: true);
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
					if (!a.active)
					{
						if ((a.Cost > 0 && EClass.Branch.policies.CurrentAP() + a.Cost > EClass.Branch.MaxAP) || !CanActivate(a))
						{
							SE.Beep();
							return;
						}
						if (a.id == 2514 && EClass.pc.faction.CountTaxFreeLand() >= 3)
						{
							SE.Beep();
							return;
						}
					}
					SE.ClickOk();
					a.active = !a.active;
					if (a.id == 2705)
					{
						EClass.pc.faction.SetGlobalPolicyActive(2705, a.active);
					}
					if (a.id == 2708)
					{
						EClass.pc.faction.SetGlobalPolicyActive(2708, a.active);
					}
					if (a.id == 2710)
					{
						EClass.pc.faction.SetGlobalPolicyActive(2710, a.active);
					}
					if (a.id == 2711)
					{
						EClass.pc.faction.SetGlobalPolicyActive(2711, a.active);
					}
					if (a.id == 2712)
					{
						EClass.pc.faction.SetGlobalPolicyActive(2712, a.active);
					}
					EClass.Branch.policies.RefreshEffects();
					RefreshPolicyIcons();
				}));
				b.refObj = a;
				b.tooltip.onShowTooltip = (UITooltip tp) =>
				{
					a.WriteNote(tp.note);
				};
			},
			onList = (UIList.SortMode m) =>
			{
				foreach (Policy item in EClass.Branch.policies.list.Where((Policy p) => p.source.categorySub == cat))
				{
					list.Add(item);
				}
			},
			onSort = (Policy a, UIList.SortMode m) => a.GetSortVal(m),
			onRefresh = null
		};
		list.List();
		((Component)list).GetComponentInChildren<CanvasGroup>().alpha = ((list.items.Count > 0) ? 0.9f : 0.4f);
		static bool CanActivate(Policy p)
		{
			if (p.id == 2515 && EClass.Branch.policies.IsActive(2516))
			{
				return false;
			}
			if (p.id == 2516 && EClass.Branch.policies.IsActive(2515))
			{
				return false;
			}
			if (p.id == 2814 && EClass.Branch.policies.IsActive(2823))
			{
				return false;
			}
			if (p.id == 2823 && EClass.Branch.policies.IsActive(2814))
			{
				return false;
			}
			return true;
		}
	}

	public void RefreshPolicyIcons()
	{
		int num = EClass.Branch.policies.CurrentAP();
		UIList[] array = new UIList[4] { listPolicyLaw, listPolicyLife, listPolicyEconomy, listUtility };
		for (int i = 0; i < array.Length; i++)
		{
			UIButton[] componentsInChildren = ((Component)array[i]).GetComponentsInChildren<UIButton>();
			foreach (UIButton obj in componentsInChildren)
			{
				Policy policy = obj.refObj as Policy;
				((Graphic)obj.icon).material = (policy.active ? null : matGrayscale);
				((Component)(object)obj.imageCheck).SetActive(policy.active);
				obj.subText.SetText(policy.Cost.ToString() ?? "", (num + policy.Cost <= EClass.Branch.MaxAP || policy.active) ? FontColor.Good : FontColor.Bad);
			}
		}
	}
}
