using System.IO;
using System.Linq;
using UnityEngine;

public static class GalleryFlattenAndRename
{
	public static string root = CorePath.CorePackage.ETC + "/Gallery";

	public static UD_Int_String dict;

	public const int ThumbMaxW = 360;

	public const int ThumbMaxH = 240;

	public static UD_Int_String Run()
	{
		dict = new UD_Int_String();
		MoveAllFilesUnderSubfoldersToRoot(root);
		string[] array = Directory.GetDirectories(root, "*", SearchOption.AllDirectories).ToArray();
		for (int i = 0; i < array.Length; i++)
		{
			Directory.Delete(array[i], recursive: true);
		}
		array = Directory.GetFiles(root, "*", SearchOption.TopDirectoryOnly);
		foreach (string text in array)
		{
			if (text.EndsWith("meta"))
			{
				File.Delete(text);
			}
		}
		RenameAllFilesToLeadingNumber(root);
		array = Directory.GetFiles(root, "*", SearchOption.TopDirectoryOnly);
		foreach (string text2 in array)
		{
			if (text2.EndsWith("meta"))
			{
				File.Delete(text2);
			}
		}
		CreateThumbnailsSameFolder(root, 360, 240);
		Debug.Log((object)("[Gallery] Done. Total:" + dict.Count));
		return dict;
	}

	private static void MoveAllFilesUnderSubfoldersToRoot(string root)
	{
		string[] directories = Directory.GetDirectories(root, "*", SearchOption.AllDirectories);
		for (int i = 0; i < directories.Length; i++)
		{
			string[] files = Directory.GetFiles(directories[i], "*", SearchOption.TopDirectoryOnly);
			foreach (string text in files)
			{
				string text2 = Path.Combine(root, Path.GetFileName(text));
				if (!File.Exists(text2))
				{
					File.Move(text, text2);
				}
			}
		}
	}

	private static void RenameAllFilesToLeadingNumber(string root)
	{
		string[] files = Directory.GetFiles(root, "*", SearchOption.TopDirectoryOnly);
		foreach (string text in files)
		{
			string extension = Path.GetExtension(text);
			if (IsImageExt(extension))
			{
				string text2 = Path.GetFileNameWithoutExtension(text).Split('_')[0];
				string text3 = Path.Combine(root, text2 + extension);
				if (text != text3)
				{
					File.Move(text, text3);
				}
				dict[text2.ToInt()] = text2 + extension;
			}
		}
	}

	private static void CreateThumbnailsSameFolder(string root, int maxW, int maxH)
	{
		//IL_0081: Unknown result type (might be due to invalid IL or missing references)
		//IL_0088: Expected Obj, but got Unknown
		string[] files = Directory.GetFiles(root, "*", SearchOption.TopDirectoryOnly);
		foreach (string text in files)
		{
			if (text.EndsWith(".meta"))
			{
				continue;
			}
			string path = text + "_t";
			if (File.Exists(path))
			{
				continue;
			}
			string text2 = Path.GetExtension(text).ToLowerInvariant();
			if (!IsImageExt(text2) || Path.GetFileName(text).Contains(text2 + "_t"))
			{
				continue;
			}
			byte[] array = File.ReadAllBytes(text);
			Texture2D val = new Texture2D(2, 2, (TextureFormat)4, false, false);
			if (!ImageConversion.LoadImage(val, array))
			{
				Object.DestroyImmediate((Object)(object)val);
				continue;
			}
			int width = ((Texture)val).width;
			int height = ((Texture)val).height;
			float num = Mathf.Min((float)maxW / (float)width, (float)maxH / (float)height);
			if (num > 1f)
			{
				num = 1f;
			}
			int w = Mathf.Max(1, Mathf.RoundToInt((float)width * num));
			int h = Mathf.Max(1, Mathf.RoundToInt((float)height * num));
			Texture2D val2 = ResizeTo(val, w, h);
			byte[] bytes = ((!(text2 == ".png")) ? ImageConversion.EncodeToJPG(val2, 90) : ImageConversion.EncodeToPNG(val2));
			File.WriteAllBytes(path, bytes);
			Object.DestroyImmediate((Object)(object)val);
			Object.DestroyImmediate((Object)(object)val2);
		}
	}

	private static bool IsImageExt(string ext)
	{
		if (!(ext == ".png") && !(ext == ".jpg"))
		{
			return ext == ".jpeg";
		}
		return true;
	}

	private static Texture2D ResizeTo(Texture2D src, int w, int h)
	{
		//IL_0023: Unknown result type (might be due to invalid IL or missing references)
		//IL_0028: Unknown result type (might be due to invalid IL or missing references)
		//IL_0037: Unknown result type (might be due to invalid IL or missing references)
		//IL_0043: Unknown result type (might be due to invalid IL or missing references)
		//IL_0058: Expected Obj, but got Unknown
		RenderTexture temporary = RenderTexture.GetTemporary(w, h, 0, (RenderTextureFormat)0, (RenderTextureReadWrite)2);
		RenderTexture active = RenderTexture.active;
		Graphics.Blit((Texture)(object)src, temporary);
		RenderTexture.active = temporary;
		Texture2D val = new Texture2D(w, h, (TextureFormat)4, false, false);
		val.ReadPixels(new Rect(0f, 0f, (float)w, (float)h), 0, 0);
		val.Apply(false, false);
		RenderTexture.active = active;
		RenderTexture.ReleaseTemporary(temporary);
		return val;
	}
}
