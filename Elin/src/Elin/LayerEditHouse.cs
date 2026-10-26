using System.Collections.Generic;
using System.IO;
using System.Linq;
using SFB;
using UnityEngine;
using UnityEngine.UI;

public class LayerEditHouse : ELayer
{
	public TraitHouseBoard board;

	public UISlider sliderBlock;

	public UISlider sliderRoof;

	public UISlider sliderRamp;

	public UISlider sliderWallHeight;

	public UISlider sliderHeightFix;

	public UISlider sliderDeco;

	public UISlider sliderDeco2;

	public UISlider sliderDecoFix;

	public UISlider sliderDecoFix2;

	public UIDropdown ddRoofStyle;

	public UIDropdown ddTemplate;

	public UIButton toggleReverse;

	public UIButton toggleAltRoof;

	public UIButton buttonColorRoof;

	public UIButton buttonColorBlock;

	public UIButton buttonColorDeco;

	public UIButton buttonColorDeco2;

	public UIButton toggleAtrium;

	public int maxWallDeco;

	private bool first = true;

	public TraitHouseBoard.Data data => board.data;

	public override void OnInit()
	{
		//IL_0018: Unknown result type (might be due to invalid IL or missing references)
		//IL_0023: Expected Obj, but got Unknown
		windows[0].AddBottomButton("save", () =>
		{
			ELayer.core.WaitForEndOfFrame(() =>
			{
				string text = StandaloneFileBrowser.SaveFilePanel("Save Template", CorePath.LotTemplate, "new house", "tpl");
				if (!string.IsNullOrEmpty(text))
				{
					IO.SaveFile(text, board.data);
					RefreshTemplates();
				}
			});
		});
	}

	public void SetBoard(TraitHouseBoard b)
	{
		if (Object.op_Implicit((Object)(object)BuildMenu.Instance))
		{
			((Component)(object)BuildMenu.Instance).SetActive(enable: false);
		}
		ELayer.screen.tileMap.usingHouseBoard = true;
		board = b;
		ddRoofStyle.SetList(data.idRoofStyle, ELayer.screen.tileMap.roofStyles, (RoofStyle a, int i) => a.GetName(i).lang(), (int a, RoofStyle roofStyle) =>
		{
			data.idRoofStyle = a;
			ApplyData();
			RefreshBlockList();
		});
		toggleReverse.SetToggle(data.reverse, (bool on) =>
		{
			data.reverse = on;
			ApplyData();
		});
		toggleAltRoof.SetToggle(data.altRoof, (bool on) =>
		{
			data.altRoof = on;
			ApplyData();
		});
		List<int> blocks = new List<int>();
		int num = 0;
		blocks.Add(0);
		foreach (SourceObj.Row row in ELayer.sources.objs.rows)
		{
			if (row.tileType == TileType.Roof && !row.tag.Contains("hidden"))
			{
				blocks.Add(row.id);
			}
		}
		num = blocks.IndexOf(data.idRoofTile);
		if (num == -1)
		{
			num = 0;
		}
		sliderRoof.SetList(num, blocks, (int a, int idRoofTile) =>
		{
			data.idRoofTile = idRoofTile;
			ApplyData();
		}, (int a) => blocks.IndexOf(a).ToString() ?? "");
		List<int> ramps = new List<int>();
		foreach (SourceBlock.Row row2 in ELayer.sources.blocks.rows)
		{
			if (row2.tileType == TileType.Stairs || row2.tileType == TileType.Slope)
			{
				ramps.Add(row2.id);
			}
		}
		int num2 = ramps.IndexOf(data.idRamp);
		if (num2 == -1)
		{
			num2 = 0;
		}
		sliderRamp.SetList(num2, ramps, (int a, int idRamp) =>
		{
			data.idRamp = idRamp;
			ApplyData();
		}, (int a) => ramps.IndexOf(a).ToString() ?? "");
		((Slider)(object)sliderWallHeight).SetSlider(data.height, (float a) =>
		{
			data.height = (int)a;
			ApplyData();
			return a.ToString() ?? "";
		}, 1, 20);
		((Slider)(object)sliderHeightFix).SetSlider(data.heightFix, (float a) =>
		{
			data.heightFix = (int)a;
			ApplyData();
			return a.ToString() ?? "";
		}, 0, 60);
		((Slider)(object)sliderDecoFix).SetSlider(data.decoFix, (float a) =>
		{
			data.decoFix = (int)a;
			ApplyData();
			return a.ToString() ?? "";
		}, -20, 20);
		((Slider)(object)sliderDecoFix2).SetSlider(data.decoFix2, (float a) =>
		{
			data.decoFix2 = (int)a;
			ApplyData();
			return a.ToString() ?? "";
		}, -20, 400);
		((Slider)(object)sliderDeco).SetSlider(data.idDeco, (float a) =>
		{
			data.idDeco = (int)a;
			ApplyData();
			return a.ToString() ?? "";
		}, 0, maxWallDeco);
		((Slider)(object)sliderDeco2).SetSlider(data.idDeco2, (float a) =>
		{
			data.idDeco2 = (int)a;
			ApplyData();
			return a.ToString() ?? "";
		}, 0, maxWallDeco);
		if (first)
		{
			RefreshTemplates();
		}
		RefreshBlockList();
		first = false;
	}

	private void RefreshBlockList()
	{
		//IL_013f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0144: Unknown result type (might be due to invalid IL or missing references)
		//IL_017b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0180: Unknown result type (might be due to invalid IL or missing references)
		//IL_01b7: Unknown result type (might be due to invalid IL or missing references)
		//IL_01bc: Unknown result type (might be due to invalid IL or missing references)
		//IL_01f3: Unknown result type (might be due to invalid IL or missing references)
		//IL_01f8: Unknown result type (might be due to invalid IL or missing references)
		bool flag = ELayer.screen.tileMap.roofStyles[data.idRoofStyle].type != RoofStyle.Type.FlatFloor;
		List<int> blocks = new List<int>();
		if (flag)
		{
			foreach (SourceBlock.Row row in ELayer.sources.blocks.rows)
			{
				if (row.tileType == TileType.Block)
				{
					blocks.Add(row.id);
				}
			}
		}
		else
		{
			foreach (SourceFloor.Row row2 in ELayer.sources.floors.rows)
			{
				blocks.Add(row2.id);
			}
		}
		int num = blocks.IndexOf(data.idBlock);
		if (num == -1)
		{
			num = 0;
		}
		sliderBlock.SetList(num, blocks, (int a, int b) =>
		{
			data.idBlock = b;
			ApplyData();
		}, (int a) => blocks.IndexOf(a).ToString() ?? "");
		((Graphic)buttonColorRoof.icon).color = Color32.op_Implicit(IntColor.FromInt(data.colRoof));
		((Button)(object)buttonColorRoof).SetOnClick(() =>
		{
			//IL_001a: Unknown result type (might be due to invalid IL or missing references)
			//IL_001f: Unknown result type (might be due to invalid IL or missing references)
			//IL_0034: Unknown result type (might be due to invalid IL or missing references)
			//IL_0039: Unknown result type (might be due to invalid IL or missing references)
			ELayer.ui.AddLayer<LayerColorPicker>().SetColor(Color32.op_Implicit(IntColor.FromInt(data.colRoof)), Color32.op_Implicit(IntColor.FromInt(data.colRoof)), (PickerState state, Color c) =>
			{
				//IL_000b: Unknown result type (might be due to invalid IL or missing references)
				//IL_0026: Unknown result type (might be due to invalid IL or missing references)
				data.colRoof = IntColor.ToInt(c);
				((Graphic)buttonColorRoof.icon).color = c;
				board.ApplyData();
			});
		});
		((Graphic)buttonColorBlock.icon).color = Color32.op_Implicit(IntColor.FromInt(data.colBlock));
		((Button)(object)buttonColorBlock).SetOnClick(() =>
		{
			//IL_001a: Unknown result type (might be due to invalid IL or missing references)
			//IL_001f: Unknown result type (might be due to invalid IL or missing references)
			//IL_0034: Unknown result type (might be due to invalid IL or missing references)
			//IL_0039: Unknown result type (might be due to invalid IL or missing references)
			ELayer.ui.AddLayer<LayerColorPicker>().SetColor(Color32.op_Implicit(IntColor.FromInt(data.colBlock)), Color32.op_Implicit(IntColor.FromInt(data.colBlock)), (PickerState state, Color c) =>
			{
				//IL_000b: Unknown result type (might be due to invalid IL or missing references)
				//IL_0026: Unknown result type (might be due to invalid IL or missing references)
				data.colBlock = IntColor.ToInt(c);
				((Graphic)buttonColorBlock.icon).color = c;
				board.ApplyData();
			});
		});
		((Graphic)buttonColorDeco.icon).color = Color32.op_Implicit(IntColor.FromInt(data.colDeco));
		((Button)(object)buttonColorDeco).SetOnClick(() =>
		{
			//IL_001a: Unknown result type (might be due to invalid IL or missing references)
			//IL_001f: Unknown result type (might be due to invalid IL or missing references)
			//IL_0034: Unknown result type (might be due to invalid IL or missing references)
			//IL_0039: Unknown result type (might be due to invalid IL or missing references)
			ELayer.ui.AddLayer<LayerColorPicker>().SetColor(Color32.op_Implicit(IntColor.FromInt(data.colDeco)), Color32.op_Implicit(IntColor.FromInt(data.colDeco)), (PickerState state, Color c) =>
			{
				//IL_000b: Unknown result type (might be due to invalid IL or missing references)
				//IL_0026: Unknown result type (might be due to invalid IL or missing references)
				data.colDeco = IntColor.ToInt(c);
				((Graphic)buttonColorDeco.icon).color = c;
				board.ApplyData();
			});
		});
		((Graphic)buttonColorDeco2.icon).color = Color32.op_Implicit(IntColor.FromInt(data.colDeco2));
		((Button)(object)buttonColorDeco2).SetOnClick(() =>
		{
			//IL_001a: Unknown result type (might be due to invalid IL or missing references)
			//IL_001f: Unknown result type (might be due to invalid IL or missing references)
			//IL_0034: Unknown result type (might be due to invalid IL or missing references)
			//IL_0039: Unknown result type (might be due to invalid IL or missing references)
			ELayer.ui.AddLayer<LayerColorPicker>().SetColor(Color32.op_Implicit(IntColor.FromInt(data.colDeco2)), Color32.op_Implicit(IntColor.FromInt(data.colDeco2)), (PickerState state, Color c) =>
			{
				//IL_000b: Unknown result type (might be due to invalid IL or missing references)
				//IL_0026: Unknown result type (might be due to invalid IL or missing references)
				data.colDeco2 = IntColor.ToInt(c);
				((Graphic)buttonColorDeco2.icon).color = c;
				board.ApplyData();
			});
		});
	}

	public void RefreshTemplates()
	{
		FileInfo[] list = (from a in new DirectoryInfo(CorePath.LotTemplate).GetFiles()
			where a.Name.EndsWith(".tpl")
			select a).ToArray();
		ddTemplate.SetList(0, list, (FileInfo a, int b) => a.Name, (int a, FileInfo b) =>
		{
			int idBGM = board.data.idBGM;
			board.data = IO.LoadFile<TraitHouseBoard.Data>(b.FullName);
			board.data.idBGM = idBGM;
			ApplyData();
			SetBoard(board);
		});
	}

	public void ApplyData()
	{
		board.ApplyData();
		((Component)(object)toggleAltRoof).SetActive(board.data.idRoofTile != 0);
	}

	public override void OnKill()
	{
		ELayer.screen.tileMap.usingHouseBoard = false;
		if (Object.op_Implicit((Object)(object)BuildMenu.Instance))
		{
			((Component)(object)BuildMenu.Instance).SetActive(enable: true);
		}
	}
}
