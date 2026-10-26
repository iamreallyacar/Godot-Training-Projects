using System;
using DG.Tweening;
using DG.Tweening.Core;
using DG.Tweening.Plugins.Options;
using UnityEngine;
using UnityEngine.UI;

public class WidgetMouseover : Widget
{
	public static WidgetMouseover Instance;

	public Chara roster;

	public UIText textName;

	public LayoutGroup layout;

	public CanvasGroup cg;

	public Tween tween;

	private float timer;

	public override void OnActivate()
	{
		Instance = this;
		Hide(immediate: true);
	}

	public void Refresh()
	{
		timer += Core.delta;
		PointTarget mouseTarget = EMono.scene.mouseTarget;
		if (!mouseTarget.hasTargetChanged && timer < 0.1f)
		{
			return;
		}
		timer = 0f;
		bool flag = EInput.isShiftDown && mouseTarget.pos.Equals(EMono.pc.pos) && (EMono.pc.ride != null || EMono.pc.parasite != null);
		if (((!flag && mouseTarget.target == null) || (ActionMode.IsAdv && Input.GetMouseButton(0))) && roster == null)
		{
			Hide();
			return;
		}
		string text = "";
		Card card = mouseTarget.card;
		if (roster != null && roster.ExistsOnMap)
		{
			flag = false;
			card = roster;
		}
		if (flag)
		{
			if (EMono.pc.ride != null)
			{
				text += EMono.pc.ride.GetHoverText();
				text += EMono.pc.ride.GetHoverText2();
			}
			if (EMono.pc.parasite != null)
			{
				if (EMono.pc.ride != null)
				{
					text += Environment.NewLine;
				}
				text += EMono.pc.parasite.GetHoverText();
				text += EMono.pc.parasite.GetHoverText2();
			}
		}
		else if (card != null)
		{
			if (EMono._zone.IsRegion && !card.IsPCFactionOrMinion)
			{
				text = "???";
			}
			else
			{
				text = card.GetHoverText();
				if (roster == null)
				{
					int count = EMono.scene.mouseTarget.cards.Count;
					if (count > 1)
					{
						text += "otherCards".lang((count - 1).ToString() ?? "");
					}
				}
				text += card.GetHoverText2();
				if (roster == null && mouseTarget.target != card)
				{
					text = text + Environment.NewLine + mouseTarget.target.InspectName;
				}
			}
		}
		else if (mouseTarget.target != null)
		{
			text = mouseTarget.target.InspectName;
		}
		Show(text);
	}

	public void Show(string s)
	{
		((Component)(object)layout).SetActive(enable: true);
		cg.alpha = 1f;
		TweenUtil.KillTween(ref tween, false);
		((Text)textName).text = s;
		switch (((Component)(object)this).Rect().GetAnchor())
		{
		case RectPosition.TopLEFT:
		case RectPosition.BottomLEFT:
			layout.childAlignment = (TextAnchor)3;
			break;
		case RectPosition.TopRIGHT:
		case RectPosition.BottomRIGHT:
			layout.childAlignment = (TextAnchor)5;
			break;
		default:
			layout.childAlignment = (TextAnchor)4;
			break;
		}
		((Component)(object)layout).RebuildLayout();
	}

	public void Hide(bool immediate = false)
	{
		//IL_0046: Unknown result type (might be due to invalid IL or missing references)
		//IL_0050: Expected Obj, but got Unknown
		((Graphic)imageBG).raycastTarget = false;
		if (immediate)
		{
			((Component)(object)layout).SetActive(enable: false);
			return;
		}
		TweenUtil.KillTween(ref tween, false);
		tween = (Tween)(object)TweenSettingsExtensions.SetEase<TweenerCore<float, float, FloatOptions>>(TweenSettingsExtensions.OnComplete<TweenerCore<float, float, FloatOptions>>(DOTweenModuleUI.DOFade(cg, 0f, 0.3f), (TweenCallback)(() =>
		{
			if (Object.op_Implicit((Object)(object)layout))
			{
				((Component)(object)layout).SetActive(enable: false);
			}
		})), (Ease)5);
	}

	public override void OnManagerActivate()
	{
		base.OnManagerActivate();
		((Graphic)imageBG).raycastTarget = true;
		Show("[" + Lang.Get("WidgetMouseover") + "]");
	}

	public override void OnManagerDeactivate()
	{
		base.OnManagerDeactivate();
		Hide(immediate: true);
	}
}
