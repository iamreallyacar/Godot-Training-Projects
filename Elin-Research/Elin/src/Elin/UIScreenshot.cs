using System;
using System.IO;
using UnityEngine;
using UnityEngine.UI;

public class UIScreenshot : EMono
{
	public static UIScreenshot Instance;

	public Image imageFrame;

	public InputField inputName;

	public UIButton buttonSave;

	public UIButton buttonCancel;

	public bool isDeactivating;

	public static UIScreenshot Create()
	{
		return Util.Instantiate<UIScreenshot>("UI/Util/UIScreenshot", (Component)(object)EMono.ui);
	}

	private void Awake()
	{
		Instance = this;
		EMono.ui.Hide(0f);
	}

	public void Activate(PartialMap partial, DirectoryInfo dir, Action<PartialMap> onSave = null, bool isUpdate = false)
	{
		inputName.text = (MapPiece.IsEditor ? GetUniqueName("") : EMono._zone.Name);
		if (isUpdate)
		{
			inputName.text = (MapPiece.IsEditor ? partial.ID : partial.name);
		}
		((Button)(object)buttonSave).SetOnClick(() =>
		{
			isDeactivating = true;
			SE.Play("camera");
			((Component)this).GetComponent<CanvasGroup>().alpha = 0f;
			string text = dir.FullName + "/" + (MapPiece.IsEditor ? inputName.text.IsEmpty("new") : GetUniqueName("user")) + ".mp";
			if (isUpdate)
			{
				if (MapPiece.IsEditor)
				{
					PartialMap.Delete(partial.path);
				}
				else
				{
					text = partial.path;
				}
			}
			partial.name = inputName.text.IsEmpty(EMono._zone.Name);
			partial.path = text;
			File.Copy(PartialMap.PathTemp, text, overwrite: true);
			SavePreview(text, partial.name, () =>
			{
				if (Object.op_Implicit((Object)(object)PartialMapMenu.Instance))
				{
					PartialMapMenu.Instance.Refresh();
				}
				Deactivate();
				if (onSave != null)
				{
					onSave(partial);
				}
			});
		});
		string GetUniqueName(string id)
		{
			for (int i = 1; i < 999999; i++)
			{
				if (!File.Exists(dir.FullName + "/" + id + i + ".mp"))
				{
					return id + i;
				}
			}
			return id;
		}
	}

	private void Update()
	{
		if (isDeactivating)
		{
			EInput.Consume();
		}
		else if (EInput.rightMouse.clicked || Input.GetKeyDown((KeyCode)27))
		{
			Deactivate();
		}
	}

	public static void SavePreview(string path, string name, Action onSave)
	{
		EMono.core.actionsNextFrame.Add(() =>
		{
			EMono.core.actionsNextFrame.Add(() =>
			{
				//IL_0033: Unknown result type (might be due to invalid IL or missing references)
				//IL_0055: Unknown result type (might be due to invalid IL or missing references)
				//IL_005d: Unknown result type (might be due to invalid IL or missing references)
				//IL_0064: Expected Obj, but got Unknown
				//IL_0083: Unknown result type (might be due to invalid IL or missing references)
				//IL_0085: Unknown result type (might be due to invalid IL or missing references)
				//IL_008f: Unknown result type (might be due to invalid IL or missing references)
				//IL_0095: Unknown result type (might be due to invalid IL or missing references)
				//IL_009c: Expected Obj, but got Unknown
				//IL_00b4: Unknown result type (might be due to invalid IL or missing references)
				Texture2D val = ScreenCapture.CaptureScreenshotAsTexture();
				((Texture)val).filterMode = (FilterMode)0;
				int num = 300;
				int num2 = 200;
				float num3 = (float)num / (float)Screen.width;
				float num4 = (float)num2 / (float)Screen.height;
				Vector2 val2 = new Vector2(num3, num4);
				Vector2 val3 = new Vector2((1f - num3) * 0.5f, (1f - num4) * 0.5f);
				RenderTexture val4 = new RenderTexture(num, num2, 0);
				((Texture)val4).filterMode = (FilterMode)0;
				val4.Create();
				RenderTexture active = RenderTexture.active;
				RenderTexture.active = val4;
				Graphics.Blit((Texture)(object)val, val4, val2, val3);
				Texture2D val5 = new Texture2D(num, num2, val.format, false);
				((Texture)val5).filterMode = (FilterMode)0;
				val5.ReadPixels(new Rect(0f, 0f, (float)num, (float)num2), 0, 0);
				val5.Apply();
				RenderTexture.active = active;
				val4.Release();
				File.WriteAllBytes(path.GetFullFileNameWithoutExtension() + ".jpg", ImageConversion.EncodeToJPG(val5));
				File.WriteAllText(path.GetFullFileNameWithoutExtension() + ".txt", name);
				Object.Destroy((Object)(object)val5);
				Object.Destroy((Object)(object)val);
				Object.Destroy((Object)(object)val4);
				onSave?.Invoke();
			});
		});
	}

	public void Deactivate()
	{
		Object.Destroy((Object)(object)((Component)this).gameObject);
		EMono.ui.Show(0f);
		EInput.Consume();
	}
}
