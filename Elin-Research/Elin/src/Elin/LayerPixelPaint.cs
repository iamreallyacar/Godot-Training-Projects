using System;
using Empyrean.ColorPicker;
using SFB;
using UnityEngine;
using UnityEngine.UI;

public class LayerPixelPaint : ELayer
{
	public PixelPaint paint;

	public GridLayoutGroup layoutColors;

	public ColorPicker picker;

	public Action onApply;

	private void Update()
	{
		if (Input.GetKeyDown((KeyCode)27))
		{
			Close();
		}
	}

	public void SetCanvas(TraitCanvas c)
	{
		//IL_0058: Unknown result type (might be due to invalid IL or missing references)
		//IL_005d: Unknown result type (might be due to invalid IL or missing references)
		onApply = () =>
		{
			//IL_0040: Unknown result type (might be due to invalid IL or missing references)
			//IL_0046: Unknown result type (might be due to invalid IL or missing references)
			c.owner.PlaySound(c.owner.material.GetSoundImpact());
			c.owner.renderer.PlayAnime(AnimeID.Shiver);
			Thing thing = c.owner.Split(1);
			thing.c_textureData = ImageConversion.EncodeToPNG(paint.tex);
			thing.isModified = true;
			thing.ClearPaintSprite();
			thing.GetPaintSprite();
			thing.renderer.RefreshSprite();
			Close();
		};
		paint.scale = c.SizeGrid;
		paint.size = new Vector2Int(c.Width, c.Height);
		InitPaint();
		if (c.owner.c_textureData != null)
		{
			ImageConversion.LoadImage(paint.tex, c.owner.c_textureData);
		}
		paint.imageMask.texture = (Texture)(object)c.owner.GetSprite().texture;
		((Graphic)paint.imageMask).SetNativeSize();
		((Graphic)paint.imagePreview).SetNativeSize();
	}

	public void InitPaint()
	{
		//IL_0060: Unknown result type (might be due to invalid IL or missing references)
		//IL_0065: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d6: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e1: Expected Obj, but got Unknown
		//IL_00fa: Unknown result type (might be due to invalid IL or missing references)
		//IL_0105: Expected Obj, but got Unknown
		//IL_011e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0129: Expected Obj, but got Unknown
		UIItem t = ((Component)(object)layoutColors).CreateMold<UIItem>((string)null);
		for (int i = 0; i < 8; i++)
		{
			UIItem item = Util.Instantiate<UIItem>(t, (Component)(object)layoutColors);
			int _i = i;
			((Graphic)item.button1.icon).color = Color32.op_Implicit(IntColor.FromInt(ELayer.core.config.colors[_i]));
			((Button)(object)item.button1).SetOnClick(() =>
			{
				//IL_001b: Unknown result type (might be due to invalid IL or missing references)
				picker.SelectColor(((Graphic)item.button1.icon).color);
			});
			((Button)(object)item.button2).SetOnClick(() =>
			{
				//IL_001b: Unknown result type (might be due to invalid IL or missing references)
				//IL_0045: Unknown result type (might be due to invalid IL or missing references)
				((Graphic)item.button1.icon).color = picker.SelectedColor;
				ELayer.core.config.colors[_i] = IntColor.ToInt(picker.SelectedColor);
				SE.Tab();
			});
		}
		((Component)(object)layoutColors).RebuildLayout();
		windows[0].AddBottomButton("apply", () =>
		{
			onApply?.Invoke();
		});
		windows[0].AddBottomButton("loadImage", () =>
		{
			DialogLoad(() =>
			{
			});
		});
		windows[0].AddBottomButton("cancel", () =>
		{
			Close();
		});
		paint.Init();
	}

	public void DialogLoad(Action onLoad = null)
	{
		ELayer.core.WaitForEndOfFrame(() =>
		{
			//IL_00bd: Unknown result type (might be due to invalid IL or missing references)
			string[] array = StandaloneFileBrowser.OpenFilePanel("Load PNG Image", CorePath.CustomDrawing, "png", multiselect: false);
			if (array.Length != 0)
			{
				Texture2D val = IO.LoadPNG(array[0], (FilterMode)0);
				if ((Object)(object)val != (Object)null)
				{
					int num = (paint.size.x - ((Texture)val).width) / 2;
					int num2 = (paint.size.y - ((Texture)val).height) / 2;
					if (num < 0)
					{
						num = 0;
					}
					if (num2 < 0)
					{
						num2 = 0;
					}
					for (int i = 0; i < ((Texture)val).height && i < paint.size.y; i++)
					{
						for (int j = 0; j < ((Texture)val).width && j < paint.size.x; j++)
						{
							paint.tex.SetPixel(num + j, num2 + i, val.GetPixel(j, i));
						}
					}
					paint.tex.Apply();
					SE.Change();
					Object.Destroy((Object)(object)val);
				}
			}
		});
	}
}
