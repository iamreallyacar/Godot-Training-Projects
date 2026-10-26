using DG.Tweening;
using DG.Tweening.Core;
using DG.Tweening.Plugins.Options;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class UIQueue : EMono
{
	public static UIQueue Instance;

	public LayoutGroup layout;

	public UIButton mold;

	public QueueManager queues => EMono.player.queues;

	private void OnEnable()
	{
		Instance = this;
	}

	private void OnDisable()
	{
		Instance = null;
	}

	public void OnAdd(Queue q, bool insert = false)
	{
		//IL_0041: Unknown result type (might be due to invalid IL or missing references)
		//IL_004b: Expected Obj, but got Unknown
		UIButton uIButton = (q.button = Util.Instantiate<UIButton>(mold, (Component)(object)layout));
		((UnityEvent)((Button)uIButton).onClick).AddListener((UnityAction)(() =>
		{
			if (q.CanCancel)
			{
				queues.Cancel(q);
			}
		}));
		if (insert)
		{
			((Component)uIButton).transform.SetAsFirstSibling();
		}
		uIButton.tooltip.onShowTooltip = (UITooltip a) =>
		{
			string text = q.interaction.GetType().ToString() + "\n";
			text += q.interaction.status;
			a.textMain.SetText(text);
		};
		TweenSettingsExtensions.From<TweenerCore<Vector3, Vector3, VectorOptions>>(ShortcutExtensions.DOScale(((Component)uIButton).transform, 0f, 0.2f));
	}

	public void OnRemove(Queue q)
	{
		//IL_0057: Unknown result type (might be due to invalid IL or missing references)
		//IL_0061: Expected Obj, but got Unknown
		if (!((Selectable)q.button).interactable)
		{
			return;
		}
		((Selectable)q.button).interactable = false;
		TweenSettingsExtensions.OnComplete<TweenerCore<Vector3, Vector3, VectorOptions>>(ShortcutExtensions.DOScale(((Component)q.button).transform, 0f, 0.3f), (TweenCallback)(() =>
		{
			if (Object.op_Implicit((Object)(object)((Component)q.button).gameObject))
			{
				Object.DestroyImmediate((Object)(object)((Component)q.button).gameObject);
			}
		}));
	}

	public void OnSetOwner()
	{
		if (!Object.op_Implicit((Object)(object)mold))
		{
			mold = ((Component)(object)layout).CreateMold<UIButton>((string)null);
		}
		((Component)(object)layout).DestroyChildren();
	}

	private void Update()
	{
		if (queues.list.Count > 0 && !queues.currentQueue.interaction.IsRunning)
		{
			OnRemove(queues.currentQueue);
		}
	}
}
