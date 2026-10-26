using System;
using UnityEngine;
using UnityEngine.UI;

public class EffectText : Effect
{
	public static RectTransform transRoot;

	public Text textMain;

	public RectTransform rect;

	public RectTransform body;

	public bool addBrackets;

	[NonSerialized]
	public Vector3 pos;

	public EffectText Play(Vector3 _pos, string text, float _duration = 0f)
	{
		//IL_0012: Unknown result type (might be due to invalid IL or missing references)
		//IL_0014: Unknown result type (might be due to invalid IL or missing references)
		//IL_0019: Unknown result type (might be due to invalid IL or missing references)
		//IL_001f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0024: Unknown result type (might be due to invalid IL or missing references)
		//IL_0029: Unknown result type (might be due to invalid IL or missing references)
		//IL_002e: Unknown result type (might be due to invalid IL or missing references)
		((Component)this).transform.SetParent((Transform)(object)transRoot, false);
		pos = _pos + posFix + randomRange.Random();
		if (addBrackets)
		{
			text = "* " + text + " *";
		}
		textMain.text = text;
		LateUpdate();
		return this;
	}

	public EffectText SetColor(Color c)
	{
		//IL_0006: Unknown result type (might be due to invalid IL or missing references)
		((Graphic)textMain).color = c;
		return this;
	}

	public EffectText SetSize(float a)
	{
		textMain.fontSize = (int)(a * (float)textMain.fontSize);
		return this;
	}

	public void LateUpdate()
	{
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_001c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0021: Unknown result type (might be due to invalid IL or missing references)
		RectTransform val = rect;
		Vector3 worldPoint = pos;
		Transform parent = ((Transform)rect).parent;
		((Transform)val).localPosition = Vector2.op_Implicit(Util.WorldToUIPos(worldPoint, (RectTransform)(object)((parent is RectTransform) ? parent : null)));
	}
}
