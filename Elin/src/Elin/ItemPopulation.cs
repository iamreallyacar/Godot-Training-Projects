using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class ItemPopulation : EMono
{
	public UIItem header;

	public LayoutGroup layout;

	public void SetTopic(ContentPopulation.Topic t)
	{
		//IL_0053: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ea: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e3: Unknown result type (might be due to invalid IL or missing references)
		//IL_0127: Unknown result type (might be due to invalid IL or missing references)
		//IL_0116: Unknown result type (might be due to invalid IL or missing references)
		//IL_013c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0153: Unknown result type (might be due to invalid IL or missing references)
		//IL_015d: Expected Obj, but got Unknown
		((Text)header.text1).text = t.header + "  ( " + t.list.Count + " )";
		((Graphic)header.image1).color = ContentPopulation.Instance.colors[t.color];
		UIButton t2 = ((Component)(object)layout).CreateMold<UIButton>((string)null);
		foreach (Chara c in t.list)
		{
			UIButton uIButton = Util.Instantiate<UIButton>(t2, (Component)(object)layout);
			uIButton.icon.sprite = c.GetSprite();
			((Graphic)uIButton.icon).SetNativeSize();
			((Component)uIButton.icon).transform.localScale = (Vector3)(c.IsPCC ? Vector3.one : new Vector3(0.7f, 0.7f, 1f));
			((Graphic)uIButton.icon).rectTransform.pivot = (c.IsPCC ? new Vector2(0.5f, 0f) : new Vector2(0.5f, 0.1f));
			((Graphic)uIButton.icon).rectTransform.anchoredPosition = Vector2.zero;
			((UnityEvent)((Button)uIButton).onClick).AddListener((UnityAction)(() =>
			{
				EMono.ui.AddLayerDontCloseOthers<LayerChara>().SetChara(c);
			}));
			uIButton.tooltip.onShowTooltip = (UITooltip a) =>
			{
				((Text)a.textMain).text = c.Name;
			};
		}
	}
}
