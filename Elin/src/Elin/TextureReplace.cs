using System;
using System.IO;
using UnityEngine;

public class TextureReplace
{
	public enum Source
	{
		User,
		Mod,
		Local
	}

	public DateTime date;

	public Texture2D tex;

	public FileInfo file;

	public TextureData data;

	public int index;

	public int w;

	public int h;

	public Source source;

	public TextureReplace original;

	public bool user => source == Source.User;

	public void TryRefresh(bool force)
	{
		if (File.Exists(file.FullName))
		{
			DateTime lastWriteTime = File.GetLastWriteTime(file.FullName);
			bool flag = date.Year != 1 && date.Equals(lastWriteTime);
			if ((!flag | force) || !Object.op_Implicit((Object)(object)tex))
			{
				Load(flag);
			}
			date = lastWriteTime;
		}
	}

	public void Load(bool dateMatched)
	{
		if (Object.op_Implicit((Object)(object)tex))
		{
			Object.Destroy((Object)(object)tex);
		}
		tex = IO.LoadPNG(file.FullName, (FilterMode)0);
		w = ((Texture)tex).width;
		h = ((Texture)tex).height;
		int num = index % 100 * data.tileW;
		int num2 = ((Texture)data.tex).height - index / 100 * data.tileH - ((Texture)tex).height;
		Graphics.CopyTexture((Texture)(object)tex, 0, 0, 0, 0, ((Texture)tex).width, ((Texture)tex).height, (Texture)(object)data.tex, 0, 0, num, num2);
	}

	public void DestoryTex()
	{
		Object.Destroy((Object)(object)tex);
	}
}
