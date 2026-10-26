using UnityEngine.UI;

public class ItemStatistics : EMono
{
	public UIText textVisitor;

	public UIText textInn;

	public UIText textTourism;

	public UIText textShip;

	public UIText textShop;

	public UIText textTax;

	public void Refresh(FactionBranch.Statistics stat)
	{
		FactionBranch.Statistics lastStatistics = EMono.Branch.lastStatistics;
		((Text)textVisitor).text = stat.visitor + " (" + lastStatistics.visitor + ")";
		((Text)textInn).text = F(stat.inn, lastStatistics.inn);
		((Text)textTourism).text = F(stat.tourism, lastStatistics.tourism);
		((Text)textShip).text = F(stat.ship, lastStatistics.ship);
		((Text)textShop).text = F(stat.shop, lastStatistics.shop);
		((Text)textTax).text = F(stat.tax, lastStatistics.tax);
		static string F(long a, long b)
		{
			return a.ToFormat() + " (" + b.ToFormat() + ")";
		}
	}
}
