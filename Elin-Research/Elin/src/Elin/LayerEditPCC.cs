using System;
using System.Collections.Generic;
using System.Linq;
using UnityEngine;
using UnityEngine.Events;

public class LayerEditPCC : ELayer
{
	public Mode mode;

	public UIPCC uiPCC;

	public Portrait portrait;

	public Chara chara;

	public UISlider sliderPortrait;

	public PCCData backup;

	public string backupPortrait;

	public bool applied;

	private Color lastHair;

	public bool UniformMode
	{
		get
		{
			//IL_0001: Unknown result type (might be due to invalid IL or missing references)
			//IL_0007: Invalid comparison between Unknown and I4
			//IL_000a: Unknown result type (might be due to invalid IL or missing references)
			//IL_0010: Invalid comparison between Unknown and I4
			if ((int)mode != 3)
			{
				return (int)mode == 4;
			}
			return true;
		}
	}

	public bool IsMale
	{
		get
		{
			//IL_0001: Unknown result type (might be due to invalid IL or missing references)
			//IL_0007: Invalid comparison between Unknown and I4
			return (int)mode == 3;
		}
	}

	public void Activate(Chara _chara, Mode m, string idUniform = null, Action _onKill = null)
	{
		//IL_0024: Unknown result type (might be due to invalid IL or missing references)
		//IL_0025: Unknown result type (might be due to invalid IL or missing references)
		//IL_0086: Unknown result type (might be due to invalid IL or missing references)
		//IL_0090: Expected Obj, but got Unknown
		//IL_0172: Unknown result type (might be due to invalid IL or missing references)
		//IL_019a: Unknown result type (might be due to invalid IL or missing references)
		//IL_01a5: Expected Obj, but got Unknown
		//IL_01be: Unknown result type (might be due to invalid IL or missing references)
		//IL_01c9: Expected Obj, but got Unknown
		//IL_021e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0229: Expected Obj, but got Unknown
		chara = (_chara.IsPCC ? _chara : ELayer.pc);
		mode = m;
		uiPCC.exportPath = CorePath.user + "PCC/";
		uiPCC.onShowPalette = (PCC pcc, string id, Part part, TestActor actor) =>
		{
			//IL_0037: Unknown result type (might be due to invalid IL or missing references)
			//IL_003c: Unknown result type (might be due to invalid IL or missing references)
			//IL_003d: Unknown result type (might be due to invalid IL or missing references)
			//IL_003e: Unknown result type (might be due to invalid IL or missing references)
			LayerColorPicker layerColorPicker = ELayer.ui.AddLayer<LayerColorPicker>();
			Color color = pcc.data.GetColor(id);
			layerColorPicker.SetColor(color, color, (PickerState state, Color _c) =>
			{
				//IL_0011: Unknown result type (might be due to invalid IL or missing references)
				pcc.data.SetColor(id, _c);
				actor.Reset();
			});
		};
		uiPCC.onRefreshParts = SetPccPicker;
		PCCData newData = new PCCData();
		newData.Set(chara.pccData);
		backup = IO.DeepCopy<PCCData>(newData);
		backupPortrait = chara.c_idPortrait;
		if (UniformMode)
		{
			ELayer.game.uniforms.Apply(newData, idUniform, IsMale, false);
			windows[0].SetCaption("_uniform".lang(ELayer.sources.jobs.map[idUniform].GetName().ToTitleCase(), IsMale ? "male".lang() : "female".lang()));
		}
		else
		{
			ELayer.game.uniforms.Apply(newData, PCCUniformManager.dummy);
		}
		uiPCC.Init(newData, mode);
		SetPortraitSlider();
		windows[0].AddBottomButton("removeAllCloth", () =>
		{
			uiPCC.RemoveAll();
			ELayer.Sound.Play("offering");
		});
		windows[0].AddBottomButton("reset", () =>
		{
			if (UniformMode)
			{
				ELayer.game.uniforms.RemoveUniform(newData);
			}
			uiPCC.Reset(backup);
			chara.c_idPortrait = backupPortrait;
			SetPortraitSlider();
			ELayer.Sound.Play("offering");
			newData.colors.Clear();
		});
		if (UniformMode)
		{
			PCCData otherUni = ELayer.game.uniforms.GetUniform(idUniform, !IsMale);
			if (otherUni != null)
			{
				windows[0].AddBottomButton("copyUniform", () =>
				{
					//IL_0000: Unknown result type (might be due to invalid IL or missing references)
					//IL_0006: Expected Obj, but got Unknown
					PCCData val = new PCCData();
					val.Set(chara.pccData);
					ELayer.game.uniforms.Apply(val, otherUni);
					uiPCC.Reset(val);
					ELayer.Sound.Play("offering");
				});
			}
		}
		((Component)(object)windows[2]).SetActive(enable: true);
		((Component)(object)portrait).SetActive(!UniformMode);
		if (_onKill != null)
		{
			SetOnKill(_onKill);
		}
	}

	public void Apply()
	{
		//IL_0073: Unknown result type (might be due to invalid IL or missing references)
		PCCData data = uiPCC.pcc.data;
		ELayer.game.uniforms.Apply(data, chara.job.id, IsMale, true);
		chara.pccData.Set(data);
		PCC.Get(chara.pccData).Build(false);
		chara.SetInt(105, IntColor.ToInt(chara.pccData.GetHairColor(false)));
		applied = true;
	}

	public void OnClickChangePortrait()
	{
		ELayer.ui.AddLayer<LayerEditPortrait>().Activate(chara, uiPCC.pcc.data, (Color c) =>
		{
			portrait.SetChara(chara, uiPCC.actor.data);
			uiPCC.actor.Reset();
		});
	}

	public void OnClickPartPicker(UIItemPCC uiItemPcc)
	{
		ELayer.ui.AddLayer<LayerPickPCC>("LayerPCC/LayerPickPCC").Activate(uiPCC, uiItemPcc);
	}

	public override void OnKill()
	{
		Apply();
		foreach (Layer item in ELayer.ui.layers.Where((Layer l) => l is LayerPickPCC).ToList())
		{
			item.Close();
		}
	}

	private void Update()
	{
		//IL_0011: Unknown result type (might be due to invalid IL or missing references)
		//IL_0016: Unknown result type (might be due to invalid IL or missing references)
		//IL_0017: Unknown result type (might be due to invalid IL or missing references)
		//IL_0019: Unknown result type (might be due to invalid IL or missing references)
		//IL_0047: Unknown result type (might be due to invalid IL or missing references)
		//IL_0048: Unknown result type (might be due to invalid IL or missing references)
		Color hairColor = uiPCC.actor.data.GetHairColor(false);
		if (hairColor != lastHair)
		{
			portrait.SetChara(chara, uiPCC.actor.data);
			lastHair = hairColor;
		}
		int wheel = EInput.wheel;
		if (InputModuleEX.IsPointerOver((Component)(object)((Component)windows[1]).transform))
		{
			if (wheel < 0)
			{
				uiPCC.actor.provider.NextDir(15f);
			}
			if (wheel > 0)
			{
				uiPCC.actor.provider.PrevDir();
			}
		}
	}

	public void SetPortraitSlider()
	{
		if (Object.op_Implicit((Object)(object)sliderPortrait))
		{
			List<ModItem<Sprite>> list = Portrait.ListPlayerPortraits(chara.bio.gender, chara != ELayer.pc);
			list.Sort((ModItem<Sprite> a, ModItem<Sprite> b) => Lang.comparer.Compare(a.id, b.id));
			sliderPortrait.SetList(list.Find((ModItem<Sprite> a) => a.id == chara.c_idPortrait), list, (int a, ModItem<Sprite> b) =>
			{
				chara.c_idPortrait = b.id;
				portrait.SetChara(chara, uiPCC.actor.data);
			}, (ModItem<Sprite> a) => (!a.id.IsEmpty()) ? a.id : "None");
		}
	}

	public void SetPccPicker()
	{
		//IL_0044: Unknown result type (might be due to invalid IL or missing references)
		//IL_004e: Expected Obj, but got Unknown
		foreach (UIItemPCC item in uiPCC.items)
		{
			((UnityEvent)item.buttonPicker.onClick).AddListener((UnityAction)(() =>
			{
				OnClickPartPicker(item);
			}));
			((Component)item.buttonPicker).GetComponent<ButtonGeneral>().tooltip.lang = "LayerPickPCC".lang();
		}
	}
}
