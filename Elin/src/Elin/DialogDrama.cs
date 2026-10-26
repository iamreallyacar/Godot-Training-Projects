using System;
using Applibot;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class DialogDrama : EMono
{
	[Header("Dialog")]
	public Text textName;

	public Text textBio;

	public Text textAffinity;

	public Text textNoInterest;

	public Text textFav;

	public Text textRank;

	public GameObject transInterest;

	public GameObject transAffinity;

	public GameObject transFav;

	public GameObject transRank;

	public UIText textMain;

	public HyphenationJpn hypen;

	public Transform transChoices;

	private UIButton moldButton;

	public GameObject iconNext;

	public GameObject goAffinity;

	public Portrait portrait;

	public LayoutGroup layoutInterest;

	public Transform moldInterest;

	public Font fontRune;

	public Glitch glitch;

	public Image imageBgAdv;

	private bool warned;

	private void Awake()
	{
		moldButton = ((Component)(object)transChoices).CreateMold<UIButton>((string)null);
	}

	public virtual UIButton AddChoice(DramaChoice choice, string text, Action func = null, bool deactivateOnChoice = true)
	{
		//IL_005f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0069: Expected Obj, but got Unknown
		//IL_007e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0088: Expected Obj, but got Unknown
		if (!((Component)transChoices).gameObject.activeSelf)
		{
			((Component)transChoices).gameObject.SetActive(true);
		}
		UIButton uIButton = Util.Instantiate<UIButton>(moldButton, (Component)(object)transChoices);
		((Text)uIButton.mainText).text = text;
		if (deactivateOnChoice)
		{
			((UnityEvent)((Button)uIButton).onClick).AddListener((UnityAction)Deactivate);
		}
		if (func != null)
		{
			((UnityEvent)((Button)uIButton).onClick).AddListener((UnityAction)(() =>
			{
				func();
			}));
		}
		((Component)(object)uIButton).RebuildLayout();
		choice.button = uIButton;
		return uIButton;
	}

	public void ClearChoice()
	{
		((Component)(object)transChoices).DestroyChildren();
		((Component)transChoices).gameObject.SetActive(false);
	}

	public virtual void SetText(string detail = "", bool center = false)
	{
		if (Object.op_Implicit((Object)(object)fontRune))
		{
			if (detail.StartsWith("#rune"))
			{
				detail = detail.Replace("#rune", "");
			}
			else
			{
				textMain.ApplySkin();
			}
		}
		textMain.SetText(detail);
		((Component)(object)textMain).RebuildLayoutTo<LayerDrama>();
	}

	public void Deactivate()
	{
	}
}
