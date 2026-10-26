using System;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class ContentConfig : EContent
{
	public CoreConfig config => Core.Instance.config;

	public void SetSlider(Slider slider, float value, Func<float, string> action)
	{
		((UnityEventBase)slider.onValueChanged).RemoveAllListeners();
		((UnityEvent<float>)(object)slider.onValueChanged).AddListener((UnityAction<float>)((float a) =>
		{
			((Text)((Component)slider).GetComponentInChildren<UIText>(true)).text = action(a);
		}));
		slider.value = value;
		((Text)((Component)slider).GetComponentInChildren<UIText>(true)).text = action(value);
	}
}
