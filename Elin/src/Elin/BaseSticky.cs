using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class BaseSticky : EClass
{
	public UIItem item;

	public virtual string idSound => "sticky";

	public virtual int idIcon => 0;

	public virtual bool animate => true;

	public virtual bool bold => false;

	public virtual bool ShouldShow => true;

	public virtual bool Removable => false;

	public virtual bool ForceShowText => false;

	public virtual bool AllowMultiple => false;

	public virtual bool RemoveOnClick => false;

	public virtual string idLang => "";

	public WidgetSticky widget => WidgetSticky.Instance;

	public virtual string GetText()
	{
		return idLang.lang();
	}

	public virtual void Refresh()
	{
	}

	public virtual void OnClick()
	{
	}

	public virtual void RefreshButton()
	{
		//IL_0062: Unknown result type (might be due to invalid IL or missing references)
		//IL_006c: Expected Obj, but got Unknown
		UIButton button = item.button1;
		SetText();
		if (idIcon == -1)
		{
			((Component)(object)button.icon).SetActive(enable: false);
		}
		else
		{
			button.icon.sprite = widget.icons[idIcon];
			((Graphic)button.icon).SetNativeSize();
		}
		((UnityEvent)((Button)button).onClick).AddListener((UnityAction)(() =>
		{
			OnClick();
			if (RemoveOnClick)
			{
				WidgetSticky.Instance._Remove(this);
			}
		}));
		button.onRightClick = () =>
		{
			if (Removable)
			{
				widget._Remove(this);
			}
			else
			{
				SE.Beep();
			}
			EInput.Consume();
		};
		((Component)(object)button.mainText).SetActive(widget.extra.showText || ForceShowText);
		((Component)(object)button).RebuildLayout();
	}

	public virtual void SetText()
	{
		UIButton button = item.button1;
		((Text)button.mainText).fontStyle = (FontStyle)(bold ? 1 : 0);
		button.mainText.SetText(GetText());
	}
}
