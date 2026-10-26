using System;
using System.Collections.Generic;
using System.Runtime.CompilerServices;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class LayerTextureViewer : ELayer
{
	[Serializable]
	[CompilerGenerated]
	private sealed class _003C_003Ec
	{
		public static readonly _003C_003Ec _003C_003E9 = new _003C_003Ec();

		public static UnityAction _003C_003E9__22_0;

		internal void _003COnInit_003Eb__22_0()
		{
			Util.ShowExplorer(CorePath.user + "Texture Replace/dummy.txt");
		}
	}

	public RawImage imageTex;

	public Image highlight;

	public Image moldMarker;

	public TextureData data;

	public UIScrollView view;

	public Scrollbar scrollbarH;

	public Scrollbar scrollvarV;

	public UIText textHint;

	public Transform transMask;

	public float scale;

	public float highlightSize;

	public List<Image> markers = new List<Image>();

	public Vector2 markerFix;

	public Color colorUser;

	public Color colorMod;

	public Color colorLocal;

	public int sizeX;

	public int sizeY;

	public bool fixZoom;

	public bool snow;

	public Vector2 test;

	private bool zoom;

	public override void OnInit()
	{
		//IL_0062: Unknown result type (might be due to invalid IL or missing references)
		//IL_006d: Expected Obj, but got Unknown
		//IL_0038: Unknown result type (might be due to invalid IL or missing references)
		//IL_003d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0043: Expected Obj, but got Unknown
		windows[0].AddBottomSpace();
		Window window = windows[0];
		UnityAction val = _003C_003Ec._003C_003E9__22_0;
		if (val == null)
		{
			UnityAction val2 = () =>
			{
				Util.ShowExplorer(CorePath.user + "Texture Replace/dummy.txt");
			};
			_003C_003Ec._003C_003E9__22_0 = val2;
			val = val2;
		}
		window.AddBottomButton("openUser", val);
		windows[0].AddBottomButton("toggleSnowTexture", () =>
		{
			SE.Tab();
			snow = !snow;
			OnSwitchContent(windows[0]);
		});
	}

	public override void OnSwitchContent(Window window)
	{
		data = ELayer.core.textures.texMap.TryGetValue(window.CurrentTab.idLang + (snow ? "Snow" : "")) ?? ELayer.core.textures.texMap[window.CurrentTab.idLang];
		RefreshPage();
		scrollbarH.value = 0f;
		scrollvarV.value = 1f;
	}

	public void RefreshPage()
	{
		//IL_00f1: Unknown result type (might be due to invalid IL or missing references)
		//IL_01e6: Unknown result type (might be due to invalid IL or missing references)
		//IL_020e: Unknown result type (might be due to invalid IL or missing references)
		//IL_023c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0234: Unknown result type (might be due to invalid IL or missing references)
		//IL_022c: Unknown result type (might be due to invalid IL or missing references)
		scale = 0.5f;
		switch (data.id)
		{
		case "objS":
		case "objSS":
		case "objSSnow":
		case "objSSSnow":
			scale = 1f;
			break;
		}
		if (zoom)
		{
			scale *= 2f;
		}
		if (fixZoom)
		{
			scale /= ELayer.ui.canvasScaler.scaleFactor;
		}
		imageTex.texture = null;
		imageTex.texture = (Texture)(object)data.tex;
		((Graphic)imageTex).rectTransform.sizeDelta = new Vector2((float)((Texture)data.tex).width * scale, (float)((Texture)data.tex).height * scale);
		((Component)(object)imageTex).RebuildLayoutTo<Layer>();
		foreach (Image marker in markers)
		{
			Object.Destroy((Object)(object)((Component)marker).gameObject);
		}
		markers.Clear();
		foreach (TextureReplace value in data.dictReplace.Values)
		{
			Image val = Util.Instantiate<Image>(moldMarker, (Component)(object)((Component)imageTex).transform.parent);
			((Graphic)val).rectTransform.sizeDelta = new Vector2(((float)Mathf.Max(value.w, data.tileW) + highlightSize * 2f) * scale, ((float)Mathf.Max(value.h, data.tileH) + highlightSize * 2f) * scale);
			SetPos((Component)(object)val, value.index % 100, value.index / 100 * -1, highlightSize, markerFix);
			((Graphic)val).color = ((value.source == TextureReplace.Source.Local) ? colorLocal : ((value.source == TextureReplace.Source.User) ? colorUser : colorMod));
			markers.Add(val);
		}
	}

	public void SetPos(Component r, int x, int y, float size = 0f, Vector2 posFix = default(Vector2))
	{
		//IL_0064: Unknown result type (might be due to invalid IL or missing references)
		//IL_0069: Unknown result type (might be due to invalid IL or missing references)
		//IL_006b: Unknown result type (might be due to invalid IL or missing references)
		r.Rect().anchoredPosition = new Vector2((float)(x * data.tileW) * scale * test.x - highlightSize * scale, (float)(y * data.tileH) * scale * test.y + highlightSize * scale) + posFix;
	}

	private void Update()
	{
		//IL_0024: Unknown result type (might be due to invalid IL or missing references)
		//IL_0029: Unknown result type (might be due to invalid IL or missing references)
		//IL_0045: Unknown result type (might be due to invalid IL or missing references)
		//IL_0062: Unknown result type (might be due to invalid IL or missing references)
		//IL_007f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0084: Unknown result type (might be due to invalid IL or missing references)
		//IL_0176: Unknown result type (might be due to invalid IL or missing references)
		//IL_0191: Unknown result type (might be due to invalid IL or missing references)
		//IL_0197: Unknown result type (might be due to invalid IL or missing references)
		_ = ((Graphic)imageTex).rectTransform;
		Vector2 val = default;
		RectTransformUtility.ScreenPointToLocalPointInRectangle(((Graphic)imageTex).rectTransform, Vector2.op_Implicit(Input.mousePosition), ELayer.ui.canvas.worldCamera, ref val);
		int num = (int)val.x / (int)((float)data.tileW * scale);
		int num2 = (int)val.y / (int)((float)data.tileH * scale);
		if (EInput.axis != Vector2.zero)
		{
			sizeX = Mathf.Clamp(sizeX + (int)EInput.axis.x, 1, 5);
			sizeY = Mathf.Clamp(sizeY + (int)EInput.axis.y * -1, 1, 5);
			EInput.requireAxisReset = true;
		}
		if (EInput.middleMouse.clicked)
		{
			SE.Tab();
			zoom = !zoom;
			RefreshPage();
		}
		bool flag = InputModuleEX.IsPointerOver((Component)(object)transMask);
		((Component)(object)highlight).SetActive(flag);
		if (!flag)
		{
			return;
		}
		((Graphic)highlight).rectTransform.sizeDelta = new Vector2(((float)(data.tileW * sizeX) + highlightSize * 2f) * scale, ((float)(data.tileH * sizeY) + highlightSize * 2f) * scale);
		SetPos((Component)(object)highlight, num, num2, highlightSize);
		string text = data.id + "_";
		int index = Mathf.Abs(num2) * 100 + num;
		text += index;
		((Text)textHint).text = text + ((sizeX == 1 && sizeY == 1) ? "" : ("(" + sizeX + "x" + sizeY + ")"));
		if (!EInput.leftMouse.clicked)
		{
			return;
		}
		UIContextMenu uIContextMenu = ELayer.ui.CreateContextMenuInteraction();
		TextureReplace replace = data.dictReplace.TryGetValue(index);
		if (replace != null)
		{
			uIContextMenu.AddButton("open_replace", () =>
			{
				Util.Run(replace.file.FullName);
			});
			if (replace.source != TextureReplace.Source.Mod)
			{
				uIContextMenu.AddButton("delete_replace", () =>
				{
					try
					{
						data.DeleteReplace(replace);
						data.ForceRefresh();
					}
					catch
					{
					}
					SE.Trash();
					RefreshPage();
				});
			}
		}
		else
		{
			uIContextMenu.AddButton("create_replace", () =>
			{
				data.CreateReplace(index, CorePath.user + "Texture Replace/", TextureReplace.Source.User, sizeX, sizeY);
				SE.Change();
				RefreshPage();
			});
		}
		if (ELayer._zone.isMapSaved && (replace == null || replace.source != TextureReplace.Source.Local))
		{
			uIContextMenu.AddButton("create_replaceLocal", () =>
			{
				string text2 = ELayer._zone.pathSave + "Texture Replace";
				IO.CreateDirectory(text2);
				data.CreateReplace(index, text2 + "/", TextureReplace.Source.Local, sizeX, sizeY);
				SE.Change();
				RefreshPage();
			});
		}
		uIContextMenu.Show();
	}
}
