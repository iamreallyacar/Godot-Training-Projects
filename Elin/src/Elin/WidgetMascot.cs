using System.IO;
using UnityEngine;
using UnityEngine.UI;

public class WidgetMascot : Widget
{
	public RawImage image;

	public UIText text;

	public int intervalSay;

	public string[] linesDefault;

	public string[] linesSiege;

	public string[] linesShutup;

	public Vector2 textPos;

	private int nextSay = 2;

	private bool first = true;

	private bool isSiege;

	private bool isShut;

	public override bool ShowStyleMenu => false;

	public override void OnActivate()
	{
		string path = string.Concat(CorePath.coreWidget + config.id + "/", "default.png");
		string text = Lang.setting.dir + "Widget/" + config.id + "/";
		string path2 = text + "default.txt";
		string path3 = text + "siege.txt";
		string path4 = text + "shutup.txt";
		if (File.Exists(path2))
		{
			linesDefault = IO.LoadTextArray(path2);
		}
		if (File.Exists(path3))
		{
			linesSiege = IO.LoadTextArray(path3);
		}
		if (File.Exists(path4))
		{
			linesShutup = IO.LoadTextArray(path4);
		}
		if (File.Exists(path))
		{
			image.texture = (Texture)(object)IO.LoadPNG(path, (FilterMode)0);
		}
		Say("");
		((MonoBehaviour)this).InvokeRepeating("_Update", 1f, 1f);
	}

	private void Update()
	{
		//IL_0040: Unknown result type (might be due to invalid IL or missing references)
		if (isShut && InputModuleEX.IsPointerOver((Component)(object)((Component)this).transform))
		{
			SE.Play("teleport");
			((Component)this).transform.position = new Vector3((float)EMono.rnd(Screen.width), (float)EMono.rnd(Screen.height), 0f);
			OnChangePosition();
			ClampToScreen();
		}
	}

	public void _Update()
	{
		if (nextSay > 0)
		{
			nextSay--;
		}
		else
		{
			if (isShut)
			{
				return;
			}
			isSiege = EMono._zone.events.GetEvent<ZoneEventSiege>() != null;
			string[] array = (isSiege ? linesSiege : linesDefault);
			if (array != null)
			{
				string str = ((EMono.rnd(2) == 0) ? "" : array.RandomItem());
				if (first)
				{
					str = array[0];
					first = false;
				}
				Say(str);
			}
		}
	}

	public override void OnFlip()
	{
		//IL_0022: Unknown result type (might be due to invalid IL or missing references)
		((Component)image).transform.localScale = new Vector3((float)(flip ? 1 : (-1)), 1f, 1f);
	}

	public void Say(string[] lines)
	{
		Say(lines.RandomItem());
	}

	public void Say(string str)
	{
		//IL_0038: Unknown result type (might be due to invalid IL or missing references)
		Transform parent = ((Component)text).transform.parent;
		if (str.IsEmpty())
		{
			((Component)(object)parent).SetActive(enable: false);
		}
		else
		{
			((Component)(object)parent).SetActive(enable: true);
			((Text)text).text = str;
			ClampToScreenEnsured((Component)(object)parent, textPos);
		}
		nextSay = intervalSay + EMono.rnd(intervalSay);
		if (isSiege)
		{
			nextSay /= 2;
		}
	}

	public override void OnSetContextMenu(UIContextMenu m)
	{
		m.AddToggle("shutup", isShut, (bool a) =>
		{
			isShut = a;
			config.annoyPlayer = isShut;
			if (isShut)
			{
				Say(linesShutup);
			}
		});
		SetBaseContextMenu(m);
	}
}
