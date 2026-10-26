using System;
using Empyrean.ColorPicker;
using UnityEngine;

public class LayerColorPicker : ELayer
{
	public UIColorPicker uiPicker;

	public ColorPicker picker => uiPicker.picker;

	public Action<PickerState, Color> onChangeColor => uiPicker.onChangeColor;

	public Color resetColor
	{
		get
		{
			//IL_0006: Unknown result type (might be due to invalid IL or missing references)
			return uiPicker.resetColor;
		}
	}

	public Color startColor
	{
		get
		{
			//IL_0006: Unknown result type (might be due to invalid IL or missing references)
			return uiPicker.startColor;
		}
	}

	public void SetColor(Color _startColor, Color _resetColor, Action<PickerState, Color> _onChangeColor)
	{
		//IL_0006: Unknown result type (might be due to invalid IL or missing references)
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		uiPicker.SetColor(_startColor, _resetColor, _onChangeColor);
	}

	public void OnClickConfirm()
	{
		//IL_000d: Unknown result type (might be due to invalid IL or missing references)
		onChangeColor(PickerState.Confirm, picker.SelectedColor);
		Close();
	}

	public void OnClickCancel()
	{
		//IL_0008: Unknown result type (might be due to invalid IL or missing references)
		onChangeColor(PickerState.Cancel, startColor);
		Close();
	}

	public void OnClickReset()
	{
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_0019: Unknown result type (might be due to invalid IL or missing references)
		picker.SelectColor(resetColor);
		onChangeColor(PickerState.Reset, resetColor);
	}

	public override bool OnBack()
	{
		//IL_0041: Unknown result type (might be due to invalid IL or missing references)
		if (picker.dropper.coroutine != null)
		{
			picker.dropper.Stop();
			picker.dropper.onDropCanceled();
			return false;
		}
		onChangeColor(PickerState.Cancel, startColor);
		return base.OnBack();
	}

	public override void OnKill()
	{
		if (picker.dropper.coroutine != null)
		{
			picker.dropper.Stop();
			picker.dropper.onDropCanceled();
		}
		base.OnKill();
		EInput.Consume();
	}
}
