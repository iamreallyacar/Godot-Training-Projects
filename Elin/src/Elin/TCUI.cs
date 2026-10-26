using UnityEngine;

public class TCUI : TC
{
	private RectTransform _rect;

	protected Vector3 lastPos;

	public override bool isUI => true;

	public override Vector3 FixPos
	{
		get
		{
			//IL_0005: Unknown result type (might be due to invalid IL or missing references)
			return TC._setting.textPos;
		}
	}

	protected virtual void Awake()
	{
		_rect = ((Component)(object)this).Rect();
	}

	public override void OnDraw(ref Vector3 pos)
	{
		//IL_001b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0020: Unknown result type (might be due to invalid IL or missing references)
		GameObject go = ((Component)this).gameObject;
		Vector3 _pos = pos;
		EMono.core.actionsLateUpdate.Add(() =>
		{
			//IL_0018: Unknown result type (might be due to invalid IL or missing references)
			//IL_001d: Unknown result type (might be due to invalid IL or missing references)
			//IL_0028: Unknown result type (might be due to invalid IL or missing references)
			//IL_002d: Unknown result type (might be due to invalid IL or missing references)
			//IL_0032: Unknown result type (might be due to invalid IL or missing references)
			//IL_0045: Unknown result type (might be due to invalid IL or missing references)
			//IL_004a: Unknown result type (might be due to invalid IL or missing references)
			//IL_014f: Unknown result type (might be due to invalid IL or missing references)
			//IL_0150: Unknown result type (might be due to invalid IL or missing references)
			//IL_015b: Unknown result type (might be due to invalid IL or missing references)
			//IL_0160: Unknown result type (might be due to invalid IL or missing references)
			//IL_0165: Unknown result type (might be due to invalid IL or missing references)
			//IL_0171: Unknown result type (might be due to invalid IL or missing references)
			//IL_012b: Unknown result type (might be due to invalid IL or missing references)
			//IL_0144: Unknown result type (might be due to invalid IL or missing references)
			//IL_0149: Unknown result type (might be due to invalid IL or missing references)
			//IL_014e: Unknown result type (might be due to invalid IL or missing references)
			if ((Object)(object)go != (Object)null)
			{
				lastPos = _pos;
				Vector3 val = Camera.main.WorldToScreenPoint(_pos);
				val.z = 0f;
				Vector3 val2 = FixPos;
				if (render != null && render.hasActor && !render.actor.isPCC && Object.op_Implicit((Object)(object)render.actor) && Object.op_Implicit((Object)(object)render.actor.sr) && Object.op_Implicit((Object)(object)render.actor.sr.sprite))
				{
					float num = 128f / SpriteData.BaseHeight(render.actor.sr.sprite);
					int pivotY = render.owner.Pref.pivotY;
					val2 = FixPos + new Vector3(0f, num * ((float)pivotY - 48f), 0f);
				}
				val += val2 * EMono.screen.Zoom;
				((Transform)_rect).position = val;
			}
		});
	}

	public void DrawImmediate(ref Vector3 pos)
	{
		//IL_0006: Unknown result type (might be due to invalid IL or missing references)
		//IL_000b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0010: Unknown result type (might be due to invalid IL or missing references)
		//IL_001d: Unknown result type (might be due to invalid IL or missing references)
		//IL_001f: Unknown result type (might be due to invalid IL or missing references)
		//IL_002e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0033: Unknown result type (might be due to invalid IL or missing references)
		//IL_0038: Unknown result type (might be due to invalid IL or missing references)
		//IL_003f: Unknown result type (might be due to invalid IL or missing references)
		Vector3 val = Camera.main.WorldToScreenPoint(pos);
		val.z = 0f;
		val += FixPos * EMono.screen.Zoom;
		((Transform)_rect).position = val;
	}
}
