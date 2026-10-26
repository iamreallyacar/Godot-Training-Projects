using Newtonsoft.Json;
using UnityEngine;
using UnityEngine.UI;

public class HotItemContext : HotItem
{
	[JsonProperty]
	public string id;

	[JsonProperty]
	public bool autoExpand;

	public override string Name => ("m_" + id).lang();

	public override string TextTip => id.lang();

	public override string pathSprite
	{
		get
		{
			if (!(id == "system"))
			{
				return "icon_" + id;
			}
			return "icon_m_system";
		}
	}

	public override Transition Transition
	{
		get
		{
			//IL_0009: Unknown result type (might be due to invalid IL or missing references)
			if (!AutoExpand)
			{
				return base.Transition;
			}
			return (Transition)0;
		}
	}

	public bool AutoExpand => autoExpand;

	public override void OnHover(UIButton b)
	{
		if (AutoExpand && !EClass.ui.BlockInput)
		{
			OnClick(null, null);
		}
	}

	public override void OnClick(UIButton b)
	{
		//IL_0018: Unknown result type (might be due to invalid IL or missing references)
		//IL_001d: Unknown result type (might be due to invalid IL or missing references)
		if (!EClass.ui.contextMenu.isActive)
		{
			Show(id, Vector2.op_Implicit(UIButton.buttonPos));
		}
	}

	public override void OnShowContextMenu(UIContextMenu m)
	{
		m.AddToggle("autoExpand", autoExpand, (bool on) =>
		{
			autoExpand = on;
		});
	}

	public static void Show(string id, Vector3 pos)
	{
		//IL_0a99: Unknown result type (might be due to invalid IL or missing references)
		//IL_0a9a: Unknown result type (might be due to invalid IL or missing references)
		string menuName = ((id == "system") ? "ContextSystem" : "ContextMenu");
		UIContextMenu m = EClass.ui.contextMenu.Create(menuName);
		GameDate d = EClass.core.game.world.date;
		Game.Config conf = EClass.game.config;
		bool isRegion = EClass._zone.IsRegion;
		if (!(id == "mapTool"))
		{
			if (id == "system")
			{
				UIContextMenu uIContextMenu = m.AddChild("etc");
				uIContextMenu.AddButton("LayerFeedback".lang() + " (" + ((object)EInput.keys.report.key/*cast due to constrained. prefix*/).ToString() + ")", () =>
				{
					EClass.ui.ToggleFeedback();
				});
				uIContextMenu.AddButton("LayerConsole", () =>
				{
					EClass.ui.AddLayer<LayerConsole>();
				});
				uIContextMenu.AddButton("LayerCredit", () =>
				{
					EClass.ui.AddLayer<LayerCredit>();
				});
				uIContextMenu.AddButton("announce", () =>
				{
					EClass.ui.AddLayer("LayerAnnounce");
				});
				uIContextMenu.AddButton("about", () =>
				{
					EClass.ui.AddLayer("LayerAbout");
				});
				uIContextMenu.AddButton("hideUI", () =>
				{
					SE.ClickGeneral();
					EClass.ui.ToggleCanvas();
				});
				UIContextMenu uIContextMenu2 = m.AddChild("tool");
				uIContextMenu2.AddButton("LayerMod", () =>
				{
					EClass.ui.AddLayer<LayerMod>();
				});
				uIContextMenu2.AddButton("LayerTextureViewer", () =>
				{
					EClass.ui.AddLayer<LayerTextureViewer>();
				});
				uIContextMenu2.AddButton("OpenCustomFolder", () =>
				{
					Util.ShowExplorer(CorePath.custom + "Portrait");
				});
				if (ModUtil.contextMenuProxies.Count > 0)
				{
					UIContextMenu parent = m.AddChild("mod");
					foreach (ContextMenuProxy contextMenuProxy in ModUtil.contextMenuProxies)
					{
						PopulateMenu(parent, contextMenuProxy);
					}
				}
				m.AddSeparator();
				m.AddButton("help", () =>
				{
					LayerHelp.Toggle("general", "1");
				});
				m.AddButton("widget", () =>
				{
					EClass.ui.AddLayer<LayerWidget>();
				});
				m.AddButton("config", () =>
				{
					EClass.ui.AddLayer<LayerConfig>();
				});
				m.AddButton("worldSetting", () =>
				{
					EClass.ui.AddLayer<LayerWorldSetting>();
				});
				m.AddSeparator();
				m.AddButton("LayerHoard", () =>
				{
					EClass.ui.AddLayer<LayerHoard>();
				});
				m.AddSeparator();
				if (!EClass.game.principal.disableManualSave || EClass.debug.enable)
				{
					m.AddButton("save", () =>
					{
						EClass.game.Save();
					});
					m.AddButton("load", () =>
					{
						EClass.ui.AddLayer<LayerLoadGame>().Init(_backup: false);
					});
				}
				m.AddSeparator();
				m.AddButton("title", () =>
				{
					EClass.game.GotoTitle();
				});
				m.AddButton("quit", EClass.game.Quit);
				((Component)m).GetComponent<Image>().SetAlpha(1f);
			}
		}
		else if (EClass.scene.actionMode.IsBuildMode)
		{
			if (EClass.debug.enable)
			{
				m.AddButton("Reset Map", () =>
				{
					Zone.forceRegenerate = true;
					EClass._zone.Activate();
				});
				m.AddChild("Map Subset");
				m.AddSeparator();
				AddSliderMonth();
				AddSliderHour();
				AddSliderWeather();
			}
		}
		else
		{
			if (!isRegion && ((Component)EClass.scene.flock).gameObject.activeSelf)
			{
				m.AddButton("birdView", () =>
				{
					EClass.scene.ToggleBirdView();
				});
			}
			AddTilt();
			m.AddToggle("highlightArea", conf.highlightArea, (bool a) =>
			{
				EClass.scene.ToggleHighlightArea();
			});
			m.AddToggle("noRoof", conf.noRoof, (bool a) =>
			{
				EClass.scene.ToggleRoof();
			});
			if (EClass._zone.IsRegion)
			{
				m.AddSlider("zoomRegion", (float a) => a * (float)CoreConfig.ZoomStep + "%", conf.regionZoom / CoreConfig.ZoomStep, (float b) =>
				{
					conf.regionZoom = (int)b * CoreConfig.ZoomStep;
				}, 100 / CoreConfig.ZoomStep, 200 / CoreConfig.ZoomStep, isInt: true, hideOther: false);
			}
			else if (ActionMode.Adv.zoomOut2)
			{
				m.AddSlider("zoomAlt", (float a) => a * (float)CoreConfig.ZoomStep + "%", conf.zoomedZoom / CoreConfig.ZoomStep, (float b) =>
				{
					conf.zoomedZoom = (int)b * CoreConfig.ZoomStep;
				}, 50 / CoreConfig.ZoomStep, 200 / CoreConfig.ZoomStep, isInt: true, hideOther: false);
			}
			else
			{
				m.AddSlider("zoom", (float a) => a * (float)CoreConfig.ZoomStep + "%", conf.defaultZoom / CoreConfig.ZoomStep, (float b) =>
				{
					conf.defaultZoom = (int)b * CoreConfig.ZoomStep;
				}, 50 / CoreConfig.ZoomStep, 200 / CoreConfig.ZoomStep, isInt: true, hideOther: false);
			}
			m.AddSlider("backDrawAlpha", (float a) => a + "%", EClass.game.config.backDrawAlpha, (float b) =>
			{
				EClass.game.config.backDrawAlpha = (int)b;
			}, 0f, 50f, isInt: true, hideOther: false);
			if (EClass.debug.enable)
			{
				m.AddSeparator();
				AddSliderMonth();
				m.AddSlider("sliderDay", (float a) => a.ToString() ?? "", EClass.world.date.day, (float b) =>
				{
					if ((int)b != EClass.world.date.day)
					{
						EClass.world.date.day = (int)b - 1;
						EClass.world.date.AdvanceDay();
					}
					EClass._map.RefreshAllTiles();
					EClass.screen.RefreshAll();
				}, 1f, 30f, isInt: true, hideOther: false);
				AddSliderHour();
				AddSliderWeather();
				m.AddSlider("sliderAnimeSpeed", (float a) => EClass.game.config.animeSpeed + "%", EClass.game.config.animeSpeed, (float b) =>
				{
					EClass.game.config.animeSpeed = (int)b;
				}, 0f, 100f, isInt: true, hideOther: false);
				UIContextMenu uIContextMenu3 = m.AddChild("debug");
				uIContextMenu3.AddToggle("reveal_map", EClass.debug.revealMap, (bool a) =>
				{
					EClass.debug.ToggleRevealMap();
				});
				uIContextMenu3.AddToggle("test_los", EClass.debug.testLOS, (bool a) =>
				{
					Toggle(ref EClass.debug.testLOS);
				});
				uIContextMenu3.AddToggle("test_los2", EClass.debug.testLOS2, (bool a) =>
				{
					Toggle(ref EClass.debug.testLOS2);
				});
				uIContextMenu3.AddToggle("godBuild", EClass.debug.godBuild, (bool a) =>
				{
					Toggle(ref EClass.debug._godBuild);
				});
				uIContextMenu3.AddToggle("godMode", EClass.debug.godMode, (bool a) =>
				{
					Toggle(ref EClass.debug.godMode);
				});
				uIContextMenu3.AddToggle("autoAdvanceQuest", EClass.debug.autoAdvanceQuest, (bool a) =>
				{
					Toggle(ref EClass.debug.autoAdvanceQuest);
				});
				uIContextMenu3.AddSlider("slopeMod", (float a) => a.ToString() ?? "", conf.slopeMod, (float b) =>
				{
					EClass.game.config.slopeMod = (int)b;
					(EClass.pc.renderer as CharaRenderer).first = true;
				}, 0f, 500f, isInt: true, hideOther: false);
			}
		}
		m.Show(Vector2.op_Implicit(pos));
		if (id == "system")
		{
			m.hideOnMouseLeave = false;
		}
		void AddSliderHour()
		{
			m.AddSlider("sliderTime", (float a) => a.ToString() ?? "", d.hour, (float b) =>
			{
				Weather.Condition currentCondition = EClass.world.weather._currentCondition;
				if (d.hour != (int)b)
				{
					d.hour = (int)b - 1;
					d.AdvanceHour();
					EClass.world.weather.SetCondition(currentCondition);
				}
				EClass.pc.faith.OnChangeHour();
				EClass._map.RefreshFOV(EClass.pc.pos.x, EClass.pc.pos.z, 20, recalculate: true);
				EClass.screen.RefreshAll();
			}, 0f, 23f, isInt: true, hideOther: false);
		}
		void AddSliderMonth()
		{
			m.AddSlider("sliderMonth", (float a) => a.ToString() ?? "", EClass.world.date.month, (float b) =>
			{
				if (d.month != (int)b)
				{
					d.month = (int)b - 1;
					d.AdvanceMonth();
				}
				EClass.player.holyWell++;
				EClass._map.RefreshAllTiles();
				EClass.screen.RefreshAll();
				EClass.pc.c_daysWithGod += 30;
				EClass.pc.RefreshFaithElement();
			}, 1f, 12f, isInt: true, hideOther: false);
		}
		void AddSliderWeather()
		{
			m.AddSlider("sliderWeather", (float a) => EClass.world.weather.GetName(((int)a).ToEnum<Weather.Condition>()) ?? "", (float)EClass.world.weather._currentCondition, (float b) =>
			{
				EClass.world.weather.SetCondition(((int)b).ToEnum<Weather.Condition>());
			}, 0f, 7f, isInt: true, hideOther: false);
		}
		void AddTilt()
		{
			m.AddToggle("alwaysTilt".lang() + (isRegion ? "(Region)" : ""), isRegion ? conf.tiltRegion : conf.tilt, (bool a) =>
			{
				EClass.scene.ToggleTilt();
			});
			m.AddSlider("tiltPower", (float a) => a.ToString() ?? "", isRegion ? conf.tiltPowerRegion : conf.tiltPower, (float b) =>
			{
				if (isRegion)
				{
					conf.tiltPowerRegion = (int)b;
				}
				else
				{
					conf.tiltPower = (int)b;
				}
				EClass.scene.camSupport.tiltShift.blurArea = 0.1f * b;
			}, 0f, 150f, isInt: true, hideOther: false);
		}
		static void PopulateMenu(UIContextMenu uIContextMenu4, ContextMenuProxy proxy)
		{
			if (proxy.isMenu)
			{
				UIContextMenu parent2 = uIContextMenu4.AddChild(proxy.DisplayName);
				{
					foreach (ContextMenuProxy child in proxy.children)
					{
						PopulateMenu(parent2, child);
					}
					return;
				}
			}
			uIContextMenu4.AddButton(proxy.DisplayName, proxy.onClick);
		}
		static void Toggle(ref bool flag)
		{
			flag = !flag;
			WidgetMenuPanel.OnChangeMode();
			EClass.player.hotbars.ResetHotbar(2);
			SE.ClickGeneral();
		}
	}
}
