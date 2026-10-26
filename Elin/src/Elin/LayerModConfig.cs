using System;
using UnityEngine;
using UnityEngine.UI;

public class LayerModConfig : ELayer
{
	public UINote note;

	public UIButton buttonReset;

	public UIButton buttonFile;

	public ModPackage current;

	public static void Open(ModPackage p)
	{
		ELayer.ui.AddLayerDontCloseOthers<LayerModConfig>("LayerMod/LayerModConfig").Show(p);
	}

	public override void OnInit()
	{
		//IL_002c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0037: Expected Obj, but got Unknown
		//IL_0055: Unknown result type (might be due to invalid IL or missing references)
		//IL_0060: Expected Obj, but got Unknown
		buttonReset = windows[0].AddBottomButton("resetConfigTab".lang("mod".lang()), () =>
		{
			Dialog.YesNo("dialogResetConfigTab".lang(((Text)windows[0].textCaption).text), () =>
			{
				try
				{
					current.onResetConfig?.Invoke();
				}
				catch (Exception ex)
				{
					ModUtil.LogModError(ex.ToString(), (BaseModPackage)(object)current);
				}
				Show(current);
			});
		});
		buttonFile = windows[0].AddBottomButton("mod_info", () =>
		{
			Util.ShowExplorer(current.configPath);
		});
	}

	public void Show(ModPackage p)
	{
		current = p;
		windows[0].SetCaption(((BaseModPackage)(object)p).title.IsEmpty(((BaseModPackage)(object)p).dirInfo.Name));
		((Component)(object)buttonReset).SetActive(p.onResetConfig != null);
		((Component)(object)buttonFile).SetActive(!p.configPath.IsEmpty());
		note.Clear();
		((Component)(object)windows[0]).RebuildLayout();
		((Component)(object)note).RebuildLayoutTo<Layer>();
		try
		{
			p.onBuildConfig(note);
		}
		catch (Exception ex)
		{
			ModUtil.LogModError(ex.ToString(), (BaseModPackage)(object)p);
		}
		note.Build();
	}
}
