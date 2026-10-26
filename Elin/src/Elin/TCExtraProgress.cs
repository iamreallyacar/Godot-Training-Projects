using UnityEngine;
using UnityEngine.UI;

public class TCExtraProgress : TCExtraUI
{
	public enum ProgressType
	{
		Gene
	}

	public ProgressType progressType;

	public GameObject goBar;

	public Image bar;

	public Image bgBar;

	public UIText textProgress;

	public float refreshInterval;

	private float timer;

	public override void OnSetOwner()
	{
		Refresh();
	}

	private void Update()
	{
		timer -= Core.delta;
		if (timer < 0f)
		{
			timer += refreshInterval;
			Refresh();
		}
	}

	public void Refresh()
	{
		//IL_006b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0081: Unknown result type (might be due to invalid IL or missing references)
		//IL_008b: Unknown result type (might be due to invalid IL or missing references)
		if (owner == null)
		{
			return;
		}
		TraitGeneMachine traitGeneMachine = owner.trait as TraitGeneMachine;
		bool flag = owner.isOn && owner.IsInstalled && traitGeneMachine.IsTargetUsingGene();
		goBar.SetActive(flag);
		if (flag)
		{
			float progress = traitGeneMachine.GetProgress();
			((Graphic)bar).rectTransform.sizeDelta = new Vector2(progress * ((Graphic)bgBar).rectTransform.sizeDelta.x, ((Graphic)bgBar).rectTransform.sizeDelta.y);
			if (Object.op_Implicit((Object)(object)textProgress))
			{
				((Text)textProgress).text = traitGeneMachine.GetProgressText();
			}
		}
	}
}
