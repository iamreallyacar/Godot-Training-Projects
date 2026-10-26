using System;
using Empyrean.ColorPicker;
using UnityEngine;
using UnityEngine.UI;

public class UIColorPicker : EMono
{
	public ColorPicker picker;

	public Action<PickerState, Color> onChangeColor;

	public Color resetColor;

	public Color startColor;

	public GridLayoutGroup layoutColors;

	public void SetColor(Color _startColor, Color _resetColor, Action<PickerState, Color> _onChangeColor)
	{
		//IL_0074: Unknown result type (might be due to invalid IL or missing references)
		//IL_0079: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ea: Unknown result type (might be due to invalid IL or missing references)
		//IL_00eb: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f2: Unknown result type (might be due to invalid IL or missing references)
		//IL_0108: Unknown result type (might be due to invalid IL or missing references)
		//IL_0114: Unknown result type (might be due to invalid IL or missing references)
		UIItem t = ((Component)(object)layoutColors).CreateMold<UIItem>((string)null);
		for (int i = 0; i < 8; i++)
		{
			UIItem item = Util.Instantiate<UIItem>(t, (Component)(object)layoutColors);
			int _i = i;
			((Graphic)item.button1.icon).color = Color32.op_Implicit(IntColor.FromInt(EMono.core.config.colors[_i]));
			((Button)(object)item.button1).SetOnClick(() =>
			{
				//IL_0020: Unknown result type (might be due to invalid IL or missing references)
				picker.SelectColor(((Graphic)item.button1.icon).color);
			});
			((Button)(object)item.button2).SetOnClick(() =>
			{
				//IL_0020: Unknown result type (might be due to invalid IL or missing references)
				//IL_004f: Unknown result type (might be due to invalid IL or missing references)
				((Graphic)item.button1.icon).color = picker.SelectedColor;
				EMono.core.config.colors[_i] = IntColor.ToInt(picker.SelectedColor);
				SE.Tab();
			});
		}
		((Component)(object)layoutColors).RebuildLayout();
		picker.ColorUpdated += (Color c) =>
		{
			//IL_0007: Unknown result type (might be due to invalid IL or missing references)
			_onChangeColor(PickerState.Modify, c);
		};
		startColor = _startColor;
		resetColor = _resetColor;
		picker.Init();
		picker.SelectColor(_startColor);
		picker.SelectColor(_startColor);
		onChangeColor = _onChangeColor;
	}
}
