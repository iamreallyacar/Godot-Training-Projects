using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class ItemResearch : UIItem
{
	public Image imageExp;

	public Image goFocus;

	public ResearchPlan plan;

	public void SetPlan(ResearchPlan p, UIList list, FactionBranch branch, LayerTech layer)
	{
		//IL_0149: Unknown result type (might be due to invalid IL or missing references)
		//IL_0153: Expected Obj, but got Unknown
		bool isFinished = !branch.researches.plans.Contains(p);
		plan = p;
		((Text)button1.mainText).text = p.Name;
		((Component)(object)goFocus).SetActive(branch.researches.focused == p);
		string text = p.source.tech.ToString("#,0").TagColorGoodBad(() => branch.researches.CanCompletePlan(p));
		((Text)button1.subText).text = text;
		((Component)(object)button1.subText).SetActive(!isFinished);
		imageExp.fillAmount = (float)branch.resources.knowledge.value / (float)p.source.tech;
		button1.tooltip.onShowTooltip = (UITooltip tp) =>
		{
			p.WriteNote(tp.note);
		};
		((UnityEvent)((Button)button1).onClick).AddListener((UnityAction)(() =>
		{
			if (!isFinished)
			{
				if (!branch.researches.CanCompletePlan(p))
				{
					SE.Beep();
				}
				else
				{
					UIContextMenu uIContextMenu = EClass.ui.CreateContextMenuInteraction().SetHighlightTarget(button1);
					uIContextMenu.AddButton("buy", () =>
					{
						branch.resources.knowledge.Mod(-p.source.tech);
						branch.researches.CompletePlan(p);
						layer.RefreshTech();
					});
					uIContextMenu.Show();
				}
			}
		}));
	}
}
