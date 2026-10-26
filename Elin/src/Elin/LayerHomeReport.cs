using UnityEngine;

public class LayerHomeReport : ELayer
{
	public override void OnInit()
	{
		((Component)this).GetComponentInChildren<UIHomeInfo>().Refresh();
	}
}
