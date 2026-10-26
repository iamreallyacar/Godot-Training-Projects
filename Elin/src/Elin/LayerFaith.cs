using System;
using System.Collections.Generic;
using DG.Tweening;
using DG.Tweening.Core;
using DG.Tweening.Plugins.Options;
using UnityEngine;
using UnityEngine.UI;

public class LayerFaith : ELayer
{
	[Serializable]
	public class Slot
	{
		public float scale;

		public float alpha;

		public Vector2 position;

		public Ease ease;
	}

	public Vector2 startPos;

	public float time;

	public float bgAlpha;

	public float startDelay;

	public Slot slotVoid;

	public List<Slot> slots;

	public UIItem moldItem;

	public LayoutGroup layout;

	public Action<Religion> onWorship;

	[NonSerialized]
	public bool isBranchFaith;

	[NonSerialized]
	public int index;

	[NonSerialized]
	public List<UIItem> items = new List<UIItem>();

	[NonSerialized]
	public List<UIItem> orders = new List<UIItem>();

	public void Activate(Religion r, Action<Religion> _onWorship)
	{
		onWorship = _onWorship;
		if (r == null)
		{
			foreach (Religion item in ELayer.game.religions.list)
			{
				if (!item.IsMinorGod)
				{
					AddReligion(item);
				}
			}
			isBranchFaith = true;
		}
		else
		{
			AddReligion(r);
		}
		TweenUtil.Tween(startDelay, (Action)RefreshSlots, (Action)null);
		SE.Play("zoomIn");
	}

	private void Update()
	{
		if (EInput.wheel != 0)
		{
			Move((EInput.wheel > 0) ? 1 : (-1));
		}
	}

	public void Move(int a)
	{
		index += a;
		if (index >= items.Count)
		{
			index = 0;
		}
		else if (index < 0)
		{
			index = items.Count - 1;
		}
		RefreshSlots();
		SE.Play("zoomOut");
	}

	public void RefreshSlots()
	{
		//IL_0181: Unknown result type (might be due to invalid IL or missing references)
		//IL_01b9: Unknown result type (might be due to invalid IL or missing references)
		//IL_01ec: Unknown result type (might be due to invalid IL or missing references)
		//IL_021f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0253: Unknown result type (might be due to invalid IL or missing references)
		//IL_026b: Unknown result type (might be due to invalid IL or missing references)
		//IL_027e: Unknown result type (might be due to invalid IL or missing references)
		//IL_02a8: Unknown result type (might be due to invalid IL or missing references)
		//IL_02d2: Unknown result type (might be due to invalid IL or missing references)
		orders.Clear();
		int num = index;
		for (int i = 0; i < items.Count; i++)
		{
			if (num >= items.Count)
			{
				num = 0;
			}
			orders.Add(items[num]);
			num++;
		}
		for (int j = 0; j < items.Count; j++)
		{
			Slot slot = ((j >= slots.Count) ? slotVoid : slots[j]);
			UIItem item = orders[j];
			bool flag = j == 2;
			if (items.Count == 1)
			{
				flag = true;
				slot = slots[2];
			}
			((Graphic)item.button1.icon).raycastTarget = !flag;
			if (j == 1)
			{
				((Button)(object)item.button1).SetOnClick(() =>
				{
					Move(-1);
				});
			}
			if (j == 3)
			{
				((Button)(object)item.button1).SetOnClick(() =>
				{
					Move(1);
				});
			}
			((Button)(object)item.button2).SetOnClick(() =>
			{
				Religion religion = item.refObj as Religion;
				if (religion.IsAvailable || !isBranchFaith)
				{
					Close();
					onWorship(religion);
				}
				else
				{
					SE.Beep();
				}
			});
			((Button)(object)item.button3).SetOnClick(() =>
			{
				Close();
			});
			TweenSettingsExtensions.SetEase<TweenerCore<float, float, FloatOptions>>(DOTweenModuleUI.DOFade(((Component)item.button2).GetComponent<CanvasGroup>(), flag ? 1f : 0f, time), slot.ease);
			TweenSettingsExtensions.SetEase<TweenerCore<float, float, FloatOptions>>(DOTweenModuleUI.DOFade(((Component)item.button3).GetComponent<CanvasGroup>(), flag ? 1f : 0f, time), slot.ease);
			TweenSettingsExtensions.SetEase<TweenerCore<Color, Color, ColorOptions>>(DOTweenModuleUI.DOFade((Text)(object)item.text1, flag ? 1f : 0f, time), slot.ease);
			TweenSettingsExtensions.SetEase<TweenerCore<Color, Color, ColorOptions>>(DOTweenModuleUI.DOFade((Text)(object)item.text3, flag ? 1f : 0f, time), slot.ease);
			TweenSettingsExtensions.SetEase<TweenerCore<Color, Color, ColorOptions>>(DOTweenModuleUI.DOFade(item.image2, flag ? bgAlpha : 0f, time), slot.ease);
			TweenSettingsExtensions.SetEase<TweenerCore<Vector2, Vector2, VectorOptions>>(DOTweenModuleUI.DOAnchorPos(((Component)(object)item).Rect(), slot.position, time, false), slot.ease);
			TweenSettingsExtensions.SetEase<TweenerCore<Vector3, Vector3, VectorOptions>>(ShortcutExtensions.DOScale((Transform)(object)((Component)(object)item).Rect(), slot.scale, time), slot.ease);
			TweenSettingsExtensions.SetEase<TweenerCore<float, float, FloatOptions>>(DOTweenModuleUI.DOFade(((Component)item).GetComponent<CanvasGroup>(), slot.alpha, time), slot.ease);
		}
	}

	public void AddReligion(Religion r)
	{
		//IL_00a7: Unknown result type (might be due to invalid IL or missing references)
		UIItem uIItem = Util.Instantiate<UIItem>(moldItem, (Component)(object)layout);
		uIItem.text1.SetText(r.source.GetDetail());
		uIItem.text2.SetText(r.Name);
		uIItem.button1.icon.sprite = Resources.Load<Sprite>("Media/Graphics/Image/Faction/" + r.source.id);
		if (isBranchFaith && !r.IsAvailable)
		{
			uIItem.button2.mainText.SetText("faithUnavailable".lang());
		}
		uIItem.refObj = r;
		items.Add(uIItem);
		((Component)(object)uIItem).Rect().anchoredPosition = startPos;
	}
}
