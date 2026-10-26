using System;
using UnityEngine;
using UnityEngine.UI;

[Serializable]
public class HUD : EClass
{
	public ActionHint hint;

	public Transform frame;

	public UIHangIcon hangCorner;

	public Image imageDrag;

	public Image imageCover;

	public CanvasGroup cgDrag;

	public UIText textDrag;

	public UIText textDrag2;

	public UIText textMouseHintRight;

	public UIText textMouseHintLeft;

	public Vector3 imageDragFix;

	public Vector3 imageDragFix2;

	public Vector3 textMouseHintFix;

	public Vector3 textMouseHintFixLeft;

	public int marginImageDrag;

	public Image imageRight;

	public UIText textRight;

	public UIText textLeft;

	public UIText textMiddle;

	public UIText textWheel;

	public Transform transRight;

	public Vector2 rightTextPos;

	public Vector2 leftTextPos;

	public Vector2 wheelTextPos;

	public Vector2 wheelTextPos2;

	public Vector3 transRightPos;

	public void HideMouseInfo()
	{
		((Component)(object)transRight).SetActive(enable: false);
	}

	public void SetDragImage(Image i, string text = null, UIText uiText = null)
	{
		//IL_0041: Unknown result type (might be due to invalid IL or missing references)
		//IL_005f: Unknown result type (might be due to invalid IL or missing references)
		//IL_006b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0076: Unknown result type (might be due to invalid IL or missing references)
		//IL_0111: Unknown result type (might be due to invalid IL or missing references)
		//IL_009c: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a8: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b4: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d6: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00fc: Unknown result type (might be due to invalid IL or missing references)
		//IL_012b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0123: Unknown result type (might be due to invalid IL or missing references)
		//IL_0130: Unknown result type (might be due to invalid IL or missing references)
		if ((Object)(object)i == (Object)null)
		{
			((Component)(object)imageDrag).SetActive(enable: false);
			SetDragText();
			return;
		}
		imageDrag.sprite = i.sprite;
		((Graphic)imageDrag).SetNativeSize();
		((Graphic)imageDrag).color = ((Graphic)i).color;
		RectTransform val = ((Component)(object)imageDrag).Rect();
		RectTransform val2 = ((Component)(object)i).Rect();
		val.sizeDelta = val2.sizeDelta;
		((Transform)val).localScale = ((Transform)val2).localScale;
		val.pivot = val2.pivot;
		if (Object.op_Implicit((Object)(object)uiText))
		{
			RectTransform rectTransform = ((Graphic)textDrag2).rectTransform;
			RectTransform rectTransform2 = ((Graphic)uiText).rectTransform;
			rectTransform.pivot = rectTransform2.pivot;
			rectTransform.anchorMin = rectTransform2.anchorMin;
			rectTransform.anchorMax = rectTransform2.anchorMax;
			textDrag2.size = uiText.size;
			((Text)textDrag2).fontStyle = ((Text)uiText).fontStyle;
			((Component)imageDrag).transform.position = ((Component)i).transform.position;
			((Transform)rectTransform).position = ((Transform)rectTransform2).position;
		}
		((Component)imageDrag).transform.position = EInput.mpos + (EClass.game.UseGrid ? imageDragFix2 : imageDragFix2);
		SetDragText(text);
		Util.ClampToScreen(((Component)(object)imageDrag).Rect(), marginImageDrag);
		((Component)(object)imageDrag).SetActive(enable: true);
	}

	public void SetDragText(string text = null, string text2 = null)
	{
		if (text != null && text != ((Text)textDrag).text)
		{
			((Text)textDrag).text = text.lang();
		}
		((Component)(object)((Component)textDrag).transform.parent).SetActive(!text.IsEmpty());
		if (text2 != null && text2 != ((Text)textDrag2).text)
		{
			((Text)textDrag2).text = text2.lang();
		}
		((Component)(object)textDrag2).SetActive(!text2.IsEmpty());
	}
}
