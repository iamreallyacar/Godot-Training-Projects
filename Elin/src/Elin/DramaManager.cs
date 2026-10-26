using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;
using DG.Tweening;
using DG.Tweening.Core;
using DG.Tweening.Plugins.Options;
using UnityEngine;
using UnityEngine.UI;

public class DramaManager : EMono
{
	public static Chara TG;

	public LayerDrama layer;

	public CanvasGroup cg;

	public CanvasGroup cgCover;

	public UIDynamicList listCredit;

	public Transform actorPos;

	public Transform endroll;

	public DramaActor moldActor;

	public DramaSequence sequence;

	public DramaOutcome outcome;

	public DialogDrama dialog;

	public DramaSetup setup;

	public GameObject goSkip;

	public Image imageBG;

	public Image imageCover;

	public Font[] fonts;

	public Person tg;

	public bool bgmChanged;

	private List<DramaEvent> customEvents = new List<DramaEvent>();

	public List<DramaChoice> _choices = new List<DramaChoice>();

	public Dictionary<string, string> customTalkTopics = new Dictionary<string, string>();

	public Dictionary<string, string> dictLocalize = new Dictionary<string, string>();

	public float creditSpeed;

	[NonSerialized]
	public string path;

	private string lastIF;

	private string lastIF2;

	private SoundSource lastSound;

	public DramaEventTalk lastTalk;

	public bool enableTone;

	public bool customEventsAdded;

	public bool idDefaultPassed;

	public int countLine;

	private string idDefault;

	private string textReplace;

	public static Dictionary<string, ExcelData> dictCache = new Dictionary<string, ExcelData>((IEqualityComparer<string>?)PathComparer.Default);

	public bool keepAmbientBGM => !bgmChanged;

	public EScriptSubmission Scripting => EScriptSubmission.Create(setup.book);

	public DramaActor tgActor => sequence.GetActor("tg");

	private void Update()
	{
		try
		{
			sequence?.OnUpdate();
		}
		catch (Exception ex)
		{
			layer.Close();
			ModUtil.LogModError("error during drama play\n" + ex.GetType().Name + ": " + ex.Message, new FileInfo(path));
			Debug.LogException(ex);
		}
	}

	public DramaSequence Play(DramaSetup setup)
	{
		this.setup = setup;
		((Component)(object)cgCover).SetActive(enable: false);
		((Component)(object)endroll).SetActive(enable: false);
		tg = setup.person;
		SetDialog();
		sequence = new DramaSequence
		{
			setup = setup,
			manager = this,
			id = setup.sheet
		};
		Load();
		sequence.lastStep = (sequence.lastlastStep = setup.step);
		if (!setup.forceJump.IsEmpty())
		{
			sequence.Play(setup.forceJump);
		}
		else
		{
			sequence.Play();
		}
		return sequence;
	}

	public DramaSequence Load()
	{
		//IL_029e: Unknown result type (might be due to invalid IL or missing references)
		sequence.Clear();
		customEvents.Clear();
		customTalkTopics.Clear();
		moldActor = ((Component)(object)actorPos).CreateMold<DramaActor>((string)null);
		if (tg != null)
		{
			sequence.AddActor("tg", tg);
		}
		sequence.AddActor("pc", new Person(EMono.pc));
		string text = PackageIterator.GetFiles("Dialog/Drama/" + setup.book + ".xlsx", true).LastOrDefault()?.FullName;
		ExcelData excelData = dictCache.TryGetValue(text);
		if (excelData != null && excelData.IsModified())
		{
			excelData = null;
		}
		if (excelData == null)
		{
			excelData = new ExcelData();
		}
		excelData.maxEmptyRows = 10;
		path = (excelData.path = text ?? (CorePath.DramaData + setup.book + ".xlsx"));
		List<Dictionary<string, string>> list = excelData.BuildList(setup.sheet);
		dictCache[excelData.path] = excelData;
		string key = text ?? (CorePath.DramaDataLocal + setup.book + ".xlsx");
		if (!File.Exists(key))
		{
			key = excelData.path;
		}
		ExcelData excelData2 = dictCache.TryGetValue(key);
		if (excelData2 != excelData)
		{
			if (excelData2 != null && excelData2.IsModified())
			{
				excelData2 = null;
			}
			if (excelData2 == null)
			{
				excelData2 = new ExcelData();
			}
			excelData2.maxEmptyRows = 10;
			excelData2.path = key;
			dictCache[excelData2.path] = excelData2;
		}
		dictLocalize.Clear();
		string[] array = new string[3]
		{
			"text_" + Lang.langCode,
			"text",
			"text_EN"
		};
		foreach (Dictionary<string, string> item in excelData2.BuildList(setup.sheet))
		{
			string text2 = item["id"];
			if (text2.IsEmpty())
			{
				continue;
			}
			string value = null;
			string[] array2 = array;
			foreach (string key2 in array2)
			{
				if (item.TryGetValue(key2, out value) && !value.IsEmpty())
				{
					break;
				}
			}
			if (value == null)
			{
				value = "[ID '" + text2 + "'] <empty text>";
			}
			if (!dictLocalize.TryAdd(text2, value))
			{
				string text3 = dictLocalize[text2];
				dictLocalize[text2] = ("[DUPLICATE ID '" + text2 + "']\n").TagColor(Color.red) + text3;
				Debug.LogWarning((object)("#drama duplicate id '" + text2 + "' at " + path + "\n" + text3 + " -> " + value));
			}
		}
		idDefault = setup.step;
		lastTalk = null;
		enableTone = (customEventsAdded = (idDefaultPassed = false));
		countLine = 0;
		for (int j = 0; j < list.Count; j++)
		{
			try
			{
				ParseLine(list[j]);
			}
			catch (Exception ex)
			{
				Debug.LogException(ex);
			}
			countLine++;
		}
		AddCustomEvents();
		sequence.steps["end"] = 99999;
		sequence.AddActor("narrator", new Person("narrator"));
		return sequence;
	}

	public void AddCustomEvents(string idCustom = "Resident")
	{
		if (customEventsAdded)
		{
			return;
		}
		DramaCustomSequence dramaCustomSequence = new DramaCustomSequence
		{
			manager = this,
			idDefault = idDefault,
			idCustom = idCustom,
			events = customEvents,
			setup = sequence.setup,
			sequence = sequence
		};
		CustomEvent(() =>
		{
			sequence.Exit();
		});
		if (tg != null && tg.hasChara)
		{
			TG = tg.chara;
			dramaCustomSequence.Build(tg.chara);
		}
		if (!sequence.setup.textData.IsEmpty())
		{
			dramaCustomSequence.BuildTextData();
		}
		foreach (DramaEvent customEvent in customEvents)
		{
			AddEvent(customEvent);
		}
		customEventsAdded = true;
	}

	public void ParseLine(Dictionary<string, string> item)
	{
		string text = item.TryGetValue("step");
		if (text == "//")
		{
			return;
		}
		if (text == idDefault)
		{
			idDefaultPassed = true;
		}
		string[] array = item.TryGetValue("action")?.Split('/');
		string action = array.TryGet(0, returnNull: true);
		string actor = item.GetValueOrDefault("actor", "#1");
		string[] p = item.TryGetValue("param")?.Split(',') ?? Array.Empty<string>();
		string p2 = ((p.Length != 0) ? p[0] : "");
		string p3 = ((p.Length > 1) ? p[1] : "");
		string p4 = ((p.Length > 2) ? p[2] : "");
		float.TryParse(p2, out var p0f);
		float.TryParse(p3, out var result);
		string text2 = item.TryGetValue("text_JP");
		bool flag = !text2.IsEmpty();
		string id = item["id"];
		if (!id.IsEmpty())
		{
			text2 = dictLocalize.TryGetValue(id);
			flag = !text2.IsEmpty();
		}
		if (flag && text2.StartsWith("$") && tg != null && tg.hasChara)
		{
			string text3 = text2.Split(' ')[0];
			text2 = text2.Replace(text3, tg.chara.GetTalkText(text3[1..]));
		}
		string jump = item.TryGetValue("jump");
		string text4 = item.TryGetValue("if");
		string iF = item.TryGetValue("if2");
		string cHECK = item.TryGetValue("check");
		bool flag2 = false;
		if (!text.IsEmpty() && !sequence.steps.ContainsKey(text) && action != "choice" && action != "cancel")
		{
			sequence.steps.Add(text, sequence.events.Count);
		}
		if (text4 == "*")
		{
			text4 = lastIF;
			iF = lastIF2;
		}
		else
		{
			lastIF = text4;
			lastIF2 = iF;
		}
		if (!CheckIF(text4) || !CheckIF(iF))
		{
			if (action == "reload")
			{
				string id2 = "flag" + countLine;
				sequence.AddStep(id2);
			}
			return;
		}
		if (LayerDrama.fromBook && action == "editPlaylist")
		{
			action = "BGM";
		}
		switch (action)
		{
		case "disableFullPortrait":
			AddEvent(() =>
			{
				sequence.fullPortrait = false;
			});
			break;
		case "enableTone":
			enableTone = true;
			break;
		case "canSkip":
			AddEvent(() =>
			{
				sequence.skipJump = p2;
			});
			break;
		case "screenLock":
			layer.ShowScreenLock(p2);
			break;
		case "haltBGM":
			EMono.Sound.haltUpdate = true;
			break;
		case "forceBGM":
			AddEvent(() =>
			{
				SoundManager.ForceBGM();
			});
			break;
		case "setFlag":
			AddEvent(() =>
			{
				if (p2.StartsWith("*"))
				{
					Quest quest = EMono.game.quests.Get(p2.TrimStart('*'));
					quest?.ChangePhase(p3.ToInt(quest.GetType()));
				}
				else
				{
					EMono.player.dialogFlags[p2] = (p3.IsEmpty() ? 1 : int.Parse(p3));
				}
			});
			break;
		case "reload":
		{
			string __step = "flag" + countLine;
			AddEvent(() =>
			{
				Load();
				sequence.Play(jump.IsEmpty(__step));
			}, 0.01f, halt: true);
			sequence.AddStep(__step);
			break;
		}
		case "inject":
		{
			DramaEventTalk dramaEventTalk = lastTalk;
			if (idDefaultPassed)
			{
				AddCustomEvents(p2);
			}
			lastTalk = dramaEventTalk;
			break;
		}
		case "topic":
			customTalkTopics[p2] = text2;
			break;
		case "cancel":
			lastTalk.canCancel = true;
			lastTalk.idCancelJump = jump;
			break;
		case "_choices":
			foreach (DramaChoice choice in _choices)
			{
				lastTalk.AddChoice(choice);
			}
			break;
		case "choice":
		{
			if (array.Length > 1)
			{
				switch (array[1])
				{
				case "quest":
					text2 = "deQuest".lang();
					jump = "_quest";
					break;
				case "depart":
					text2 = "depart".lang();
					jump = "_depart";
					break;
				case "rumor":
					text2 = "letsTalk".lang();
					jump = "_rumor";
					break;
				case "buy":
					text2 = "daBuy".lang();
					jump = "_buy";
					break;
				case "sell":
					text2 = "daSell".lang();
					jump = "_sell";
					break;
				case "give":
					text2 = "daGive".lang();
					jump = "_give";
					break;
				case "trade":
					text2 = "daTrade".lang();
					jump = "_trade";
					break;
				case "bye":
					text2 = "bye".lang();
					jump = "_bye";
					break;
				}
			}
			flag2 = true;
			DramaChoice dramaChoice = new DramaChoice(text2, jump, p2, cHECK, text4);
			lastTalk.AddChoice(dramaChoice);
			var (invoke, invokeP) = CustomDramaExpansion.BuildInvokeExpression(item.TryGetValue("param"));
			if (invoke.Method != null)
			{
				dramaChoice.idAction = "";
				dramaChoice.SetCondition(() => invoke.SafeInvoke(this, item, invokeP));
			}
			break;
		}
		case "addTempActor":
		{
			Person person = new Person(actor);
			Chara chara = EMono.game.cards.globalCharas.Find(actor) ?? EMono._map.FindChara(actor);
			if (chara != null)
			{
				person.SetChara(chara);
			}
			sequence.AddActor(actor, person);
			break;
		}
		case "addActor":
		{
			if (actor == "god")
			{
				sequence.AddActor(actor, new Person(LayerDrama.currentReligion));
				break;
			}
			DramaActor dramaActor = sequence.AddActor(actor, new Person(actor));
			if (!text2.IsEmpty())
			{
				dramaActor.owner.tempName = text2;
			}
			break;
		}
		case "invoke":
			if (LayerDrama.fromBook)
			{
				break;
			}
			if (jump.IsEmpty())
			{
				AddEvent(() =>
				{
					typeof(DramaOutcome).GetMethod(p[0]).Invoke(outcome, null);
				});
				break;
			}
			AddEvent(() =>
			{
			}, () => (!(bool)typeof(DramaOutcome).GetMethod(p[0]).Invoke(outcome, null)) ? "" : jump);
			flag2 = true;
			break;
		case "refAction1":
			AddEvent(() =>
			{
				LayerDrama.refAction1();
			});
			break;
		case "refAction2":
			AddEvent(() =>
			{
				LayerDrama.refAction2();
			});
			break;
		case "setBG":
			AddEvent(() =>
			{
				if (p2.IsEmpty())
				{
					((Behaviour)imageBG).enabled = false;
				}
				else
				{
					((Behaviour)imageBG).enabled = true;
					imageBG.sprite = Resources.Load<Sprite>("Media/Graphics/Image/Drama/" + p2) ?? ModUtil.LoadSprite(p2);
				}
			});
			break;
		case "setBG2":
			AddEvent(() =>
			{
				Util.Instantiate<Transform>("Media/Graphics/Image/Drama/" + p2, (Component)(object)layer).SetAsFirstSibling();
			});
			break;
		case "setAdvBG":
			AddEvent(() =>
			{
				if (p2.IsEmpty())
				{
					((Behaviour)dialog.imageBgAdv).enabled = false;
				}
				else
				{
					((Behaviour)dialog.imageBgAdv).enabled = true;
					dialog.imageBgAdv.sprite = Resources.Load<Sprite>("Media/Graphics/Image/Drama/" + p2) ?? ModUtil.LoadSprite(p2);
				}
			});
			break;
		case "glitch":
			AddEvent(() =>
			{
				DramaActor.useGlitch = true;
			});
			break;
		case "setDialog":
			AddEvent(() =>
			{
				SetDialog(p2.IsEmpty("Default"));
			});
			break;
		case "Playlist":
			AddEvent(() =>
			{
				LayerDrama.haltPlaylist = false;
				EMono.Sound.StopBGM(0f, false, (Action)null);
				EMono.Sound.currentBGM = null;
				bgmChanged = true;
			});
			break;
		case "editPlaylist":
			AddEvent(() =>
			{
				List<int> list = new List<int>();
				string[] array2 = p;
				foreach (string s in array2)
				{
					list.Add(int.Parse(s));
				}
				EMono._zone.SetBGM(list);
			});
			break;
		case "BGM":
			AddEvent(() =>
			{
				LayerDrama.haltPlaylist = true;
				LayerDrama.maxBGMVolume = true;
				EMono.Sound.PlayBGM((SoundData)(object)EMono.core.refs.dictBGM[p2.ToInt()], 0f, 0f);
				bgmChanged = true;
			});
			break;
		case "BGMStay":
			AddEvent(() =>
			{
				EMono.Sound.PlayBGM((SoundData)(object)EMono.core.refs.dictBGM[p2.ToInt()], 0f, 0f);
			});
			break;
		case "lastBGM":
			AddEvent(() =>
			{
				EMono.Sound.StopBGM(p0f, true, (Action)null);
			});
			break;
		case "stopBGM":
			AddEvent(() =>
			{
				LayerDrama.haltPlaylist = true;
				EMono.Sound.StopBGM(p0f, false, (Action)null);
				EMono.Sound.currentBGM = null;
			});
			break;
		case "sound":
			AddEvent(() =>
			{
				if (p3 != "")
				{
					SoundManager.current.MuteBGMFor(float.Parse(p3, CultureInfo.InvariantCulture));
				}
				SoundSource val = lastSound;
				if (val != null)
				{
					val.Stop();
				}
				lastSound = EMono.Sound.Play(p2);
			});
			break;
		case "haltPlaylist":
			LayerDrama.haltPlaylist = true;
			break;
		case "keepBGM":
			LayerDrama.keepBGM = true;
			break;
		case "alphaInOut":
			AddEvent(() =>
			{
				DOTween.Kill((object)cg, false);
				cg.alpha = 1f;
				TweenSettingsExtensions.SetDelay<TweenerCore<float, float, FloatOptions>>(DOTweenModuleUI.DOFade(cg, 0f, p0f), 0.1f);
			}, p0f, halt: true);
			AddEvent(new DramaEventWait((result == 0f) ? 0.1f : result));
			AddEvent(() =>
			{
				DOTween.Kill((object)cg, false);
				cg.alpha = 0f;
				TweenSettingsExtensions.SetDelay<TweenerCore<float, float, FloatOptions>>(DOTweenModuleUI.DOFade(cg, 1f, p0f), 0.1f);
			}, p0f);
			break;
		case "alphaIn":
			AddEvent(() =>
			{
				DOTween.Kill((object)cg, false);
				cg.alpha = 0f;
				TweenSettingsExtensions.SetDelay<TweenerCore<float, float, FloatOptions>>(DOTweenModuleUI.DOFade(cg, 1f, p0f), 0.1f);
			}, p0f);
			break;
		case "alphaOut":
			AddEvent(() =>
			{
				DOTween.Kill((object)cg, false);
				cg.alpha = 1f;
				TweenSettingsExtensions.SetDelay<TweenerCore<float, float, FloatOptions>>(DOTweenModuleUI.DOFade(cg, 0f, p0f), 0.1f);
			}, p0f, halt: true);
			break;
		case "fadeIn":
			AddEvent(() =>
			{
				//IL_0025: Unknown result type (might be due to invalid IL or missing references)
				//IL_002c: Unknown result type (might be due to invalid IL or missing references)
				((Graphic)imageCover).color = ((p3 != null && p3 == "white") ? Color.white : Color.black);
				((Component)(object)cgCover).SetActive(enable: true);
				cgCover.alpha = 1f;
				TweenSettingsExtensions.SetDelay<TweenerCore<float, float, FloatOptions>>(DOTweenModuleUI.DOFade(cgCover, 0f, p0f), 0.1f);
			}, p0f);
			break;
		case "fadeOut":
			AddEvent(() =>
			{
				//IL_0025: Unknown result type (might be due to invalid IL or missing references)
				//IL_002c: Unknown result type (might be due to invalid IL or missing references)
				((Graphic)imageCover).color = ((p3 != null && p3 == "white") ? Color.white : Color.black);
				((Component)(object)cgCover).SetActive(enable: true);
				cgCover.alpha = 0f;
				TweenSettingsExtensions.SetDelay<TweenerCore<float, float, FloatOptions>>(DOTweenModuleUI.DOFade(cgCover, 1f, p0f), 0.1f);
			}, p0f, halt: true);
			break;
		case "fadeInOut":
			AddEvent(() =>
			{
				//IL_0025: Unknown result type (might be due to invalid IL or missing references)
				//IL_002c: Unknown result type (might be due to invalid IL or missing references)
				((Graphic)imageCover).color = ((p4 != null && p4 == "white") ? Color.white : Color.black);
				((Component)(object)cgCover).SetActive(enable: true);
				cgCover.alpha = 0f;
				TweenSettingsExtensions.SetDelay<TweenerCore<float, float, FloatOptions>>(DOTweenModuleUI.DOFade(cgCover, 1f, p0f), 0.1f);
			}, p0f, halt: true);
			AddEvent(new DramaEventWait((result == 0f) ? 0.1f : result));
			AddEvent(() =>
			{
				//IL_0025: Unknown result type (might be due to invalid IL or missing references)
				//IL_002c: Unknown result type (might be due to invalid IL or missing references)
				((Graphic)imageCover).color = ((p4 != null && p4 == "white") ? Color.white : Color.black);
				((Component)(object)cgCover).SetActive(enable: true);
				cgCover.alpha = 1f;
				TweenSettingsExtensions.SetDelay<TweenerCore<float, float, FloatOptions>>(DOTweenModuleUI.DOFade(cgCover, 0f, p0f), 0.1f);
			}, p0f);
			break;
		case "hideUI":
			AddEvent(() =>
			{
				EMono.ui.Hide(p0f);
			});
			break;
		case "hideDialog":
			AddEvent(() =>
			{
				((Component)(object)dialog).SetActive(enable: false);
			});
			break;
		case "fadeEnd":
			if (p0f == 0f)
			{
				p0f = 1f;
			}
			AddEvent(() =>
			{
				//IL_000b: Unknown result type (might be due to invalid IL or missing references)
				((Graphic)imageCover).color = Color.black;
				((Component)(object)cgCover).SetActive(enable: true);
				cgCover.alpha = 0f;
				TweenSettingsExtensions.SetDelay<TweenerCore<float, float, FloatOptions>>(DOTweenModuleUI.DOFade(cgCover, 1f, p0f), 0.1f);
			}, p0f, halt: true);
			AddEvent(() =>
			{
				((Component)(object)dialog).SetActive(enable: false);
				((Behaviour)imageBG).enabled = false;
			});
			AddEvent(() =>
			{
				DOTween.Kill((object)cg, false);
				cg.alpha = 1f;
				TweenSettingsExtensions.SetDelay<TweenerCore<float, float, FloatOptions>>(DOTweenModuleUI.DOFade(cg, 0f, p0f), 0.1f);
			}, p0f, halt: true);
			break;
		case "endroll":
			AddEvent(new DramaEventEndRoll());
			break;
		case "showSkip":
			goSkip.SetActive(true);
			break;
		case "canCancel":
			AddEvent(() =>
			{
				sequence.canCancel = bool.Parse(p2);
			});
			break;
		case "wait":
			AddEvent(new DramaEventWait(p0f));
			break;
		case "end":
			AddEvent(new DramaEventExit());
			break;
		case "modAffinity":
			AddEvent(() =>
			{
				int num = int.Parse(p2);
				if (EMono.debug.enable)
				{
					num *= 10;
				}
				EMono.pc.ModAffinity(tg.chara, num);
			});
			break;
		case "acceptQuest":
			if (LayerDrama.fromBook)
			{
				break;
			}
			AddEvent(() =>
			{
				Quest quest = EMono.game.quests.globalList.Where((Quest a) => a.source.id == p2).First();
				EMono.game.quests.globalList.Remove(quest);
				EMono.game.quests.Start(quest);
			});
			break;
		case "startQuest":
			AddEvent(() =>
			{
				Quest quest = Quest.Create(p2);
				if (!quest.HasDLC)
				{
					Msg.Say("(Failed DLC check)");
				}
				else
				{
					EMono.game.quests.Start(quest);
					LayerDrama.currentQuest = quest;
					if (tg != null && tg.chara != null)
					{
						Debug.Log((object)("Starting Quest:" + quest?.ToString() + "/" + tg.chara.quest?.ToString() + "/" + (quest == tg.chara.quest)));
					}
				}
			});
			break;
		case "setQuestClient":
			AddEvent(() =>
			{
				if (LayerDrama.currentQuest != null)
				{
					LayerDrama.currentQuest.SetClient(tg.chara, assignQuest: false);
				}
			});
			break;
		case "updateJournal":
			AddEvent(() =>
			{
				EMono.game.quests.UpdateJournal();
			});
			break;
		case "addKeyItem":
			if (!LayerDrama.fromBook)
			{
				AddEvent(() =>
				{
					int num = p3.ToInt();
					EMono.player.ModKeyItem(p2, (num == 0) ? 1 : num);
				});
			}
			break;
		case "drop":
			if (!LayerDrama.fromBook)
			{
				AddEvent(() =>
				{
					Msg.Say("dropReward");
					CardBlueprint.SetNormalRarity();
					Thing t = ThingGen.Create(p2);
					EMono._zone.AddCard(t, EMono.pc.pos);
				});
			}
			break;
		case "completeQuest":
			if (!LayerDrama.fromBook)
			{
				AddEvent(() =>
				{
					EMono.game.quests.Complete(p2.IsEmpty() ? LayerDrama.currentQuest : EMono.game.quests.Get(p2));
					LayerDrama.currentQuest = null;
				});
			}
			break;
		case "nextPhase":
			if (!LayerDrama.fromBook)
			{
				AddEvent(() =>
				{
					EMono.game.quests.Get(p2).NextPhase();
				});
			}
			break;
		case "changePhase":
			if (!LayerDrama.fromBook)
			{
				AddEvent(() =>
				{
					EMono.game.quests.Get(p2).ChangePhase(p3.ToInt());
				});
			}
			break;
		case "addResource":
			AddEvent(() =>
			{
				EMono.BranchOrHomeBranch.resources.Get(p2).Mod(p3.ToInt());
			});
			break;
		case "getAchievement":
			AddEvent(() =>
			{
				if (new string[2] { "ONEV", "NERUN2" }.Contains(p2))
				{
					Steam.GetAchievement(p2.ToEnum<ID_Achievement>());
				}
			});
			break;
		case "bossText":
			AddEvent(() =>
			{
				foreach (Chara chara3 in EMono._map.charas)
				{
					if (chara3.bossText)
					{
						chara3.renderer.ShowBossText();
					}
				}
			});
			break;
		case "shake":
			AddEvent(() =>
			{
				Shaker.ShakeCam();
			});
			break;
		case "tutorial":
			LayerDrama.Instance.SetOnKill(() =>
			{
				Tutorial.Play(p2);
			});
			break;
		case "slap":
			AddEvent(() =>
			{
				LayerDrama.Instance.SetOnKill(() =>
				{
					tg.chara.Slap(EMono.pc);
				});
			});
			break;
		case "removeItem":
			AddEvent(() =>
			{
				Thing thing = EMono.pc.things.Find(p2);
				int num = p3.ToInt();
				thing?.ModNum((num == 0) ? (-1) : (-num));
			});
			break;
		case "destroyItem":
			AddEvent(() =>
			{
				EMono.pc.things.Find(p2).Destroy();
			});
			break;
		case "focus":
			AddEvent(() =>
			{
				Point pos = sequence.setup.person.chara.pos.Copy();
				EMono.scene.screenElin.focusOption = new BaseGameScreen.FocusOption
				{
					pos = pos
				};
			});
			break;
		case "focusChara":
			AddEvent(() =>
			{
				Point pos = EMono._map.FindChara(p2).pos.Copy();
				EMono.scene.screenElin.focusOption = new BaseGameScreen.FocusOption
				{
					pos = pos,
					speed = p3.IsEmpty("2").ToFloat()
				};
			});
			break;
		case "focusPC":
			AddEvent(() =>
			{
				EMono.scene.screenElin.focusOption = new BaseGameScreen.FocusOption
				{
					player = true,
					speed = p2.IsEmpty("2").ToFloat()
				};
			});
			break;
		case "focusPos":
			AddEvent(() =>
			{
				EMono.scene.screenElin.focusOption = new BaseGameScreen.FocusOption
				{
					pos = new Point(p2.ToInt(), p3.ToInt()),
					speed = p4.IsEmpty("2").ToFloat()
				};
			});
			break;
		case "unfocus":
			AddEvent(() =>
			{
				EMono.scene.screenElin.focusOption = null;
			});
			break;
		case "setAlwaysVisible":
			AddEvent(() =>
			{
				LayerDrama.alwaysVisible = EMono._map.FindChara(p2);
			});
			break;
		case "effect":
			AddEvent(() =>
			{
				Point point = new Point(p[1].ToInt(), p[2].ToInt());
				Effect.Get(p2).Play(point);
			});
			break;
		case "effectEmbarkIn":
			AddEvent(() =>
			{
				EMono._map.RevealAll();
				Util.Instantiate("UI/Layer/LayerEmbark/EmbarkActor_crystal");
			});
			break;
		case "effectEmbarkOut":
			AddEvent(() =>
			{
				Object.FindObjectOfType<EmbarkActor>().Hide();
			});
			break;
		case "propEnter":
			AddEvent(() =>
			{
				//IL_0082: Unknown result type (might be due to invalid IL or missing references)
				//IL_004a: Unknown result type (might be due to invalid IL or missing references)
				DramaProp component = ((Component)Util.Instantiate("Media/Drama/Prop/" + p2)).GetComponent<DramaProp>();
				((Object)component).name = p2;
				if (p3.IsEmpty())
				{
					((Component)component).transform.position = ((Component)EMono.scene.cam).transform.position;
				}
				else
				{
					Point point = new Point(p[1].ToInt(), p[2].ToInt());
					((Component)component).transform.position = point.PositionCenter();
				}
				component.Enter();
			});
			break;
		case "propLeave":
			AddEvent(() =>
			{
				GameObject.Find(p2).GetComponent<DramaProp>().Leave();
			});
			break;
		case "destroy":
			AddEvent(() =>
			{
				Chara chara2 = EMono._map.FindChara(p2);
				if (chara2 != null)
				{
					chara2.Destroy();
				}
				else
				{
					Debug.Log((object)("Drama.destroy chara not found:" + p2));
				}
			});
			break;
		case "bout_win":
		case "bout_lose":
			AddEvent(() =>
			{
				LayerDrama.Instance.SetOnKill(() =>
				{
					Zone zone = EMono.game.spatials.Find(EMono._zone.instance.uidZone);
					if (action == "bout_win")
					{
						zone.events.AddPreEnter(new ZonePreEnterBoutWin
						{
							target = tg.chara
						});
					}
					EMono.pc.MoveZone(zone);
				});
			});
			break;
		case "moveZone":
			AddEvent(() =>
			{
				EMono.player.MoveZone(EMono.pc.currentZone);
			});
			break;
		case "save":
			AddEvent(() =>
			{
				EMono.game.Save(isAutoSave: false, silent: true);
			});
			break;
		case "setHour":
			AddEvent(() =>
			{
				EMono.world.date.hour = (int)p0f;
				EMono.world.date.min = 0;
				EMono.scene.OnChangeHour();
				EMono.scene.screenElin.RefreshAll();
				EMono.pc.RecalculateFOV();
			});
			break;
		case "%worship":
			AddEvent(() =>
			{
				LayerDrama.currentReligion.JoinFaith(EMono.pc);
				Tutorial.Reserve("faith");
			});
			break;
		case "replace":
			AddEvent(() =>
			{
				textReplace = text2;
			});
			break;
		default:
			if (CustomDramaExpansion.ParseAction(action, this, item))
			{
				return;
			}
			if (!flag)
			{
				break;
			}
			lastTalk = AddEvent(new DramaEventTalk(actor, () =>
			{
				//IL_0080: Unknown result type (might be due to invalid IL or missing references)
				if (!textReplace.IsEmpty())
				{
					text2 = textReplace;
					textReplace = null;
				}
				if (text2.StartsWith("#eval"))
				{
					string text5 = text2[5..].Trim();
					if (!EScript.IsScriptingAvailable)
					{
						return ("[ID '" + id + "'] <scripting is disabled>").TagColor(Color.red);
					}
					Func<EDramaScriptState, object> func = Scripting.Compile<EDramaScriptState>(text5);
					EDramaScriptState arg = new EDramaScriptState
					{
						dm = this,
						line = item
					};
					text2 = StringHelper.TryToString(func(arg), "[ID '" + id + "'] <scripting returns no text>");
				}
				if (tg != null && (actor == "tg" || actor.IsEmpty()))
				{
					text2 = (enableTone ? tg.ApplyTone(text2) : text2);
				}
				return text2;
			})) as DramaEventTalk;
			lastTalk.center = p2 == "center";
			break;
		case "new":
		case "saveBGM":
		case "checkAffinity":
			break;
		}
		if (!string.IsNullOrEmpty(jump) && !flag2)
		{
			AddEvent(new DramaEventGoto(jump));
		}
	}

	public Chara GetChara(string id)
	{
		return GetPerson(id)?.chara;
	}

	public Person GetPerson(string id)
	{
		return GetActor(id)?.owner;
	}

	public DramaActor GetActor(string id)
	{
		return sequence.GetActor(id);
	}

	public DramaEvent AddEvent(DramaEvent e)
	{
		return sequence.AddEvent(e);
	}

	public DramaEventMethod AddEvent(Action func, float duration = 0f, bool halt = false)
	{
		return AddEvent(new DramaEventMethod(func, duration, halt)) as DramaEventMethod;
	}

	public DramaEventMethod AddEvent(Action func, Func<string> funcJump)
	{
		return AddEvent(new DramaEventMethod(func)
		{
			jumpFunc = funcJump
		}) as DramaEventMethod;
	}

	public DramaEvent CustomEvent(Action func, string step = null, float duration = 0f, bool halt = false)
	{
		DramaEventMethod dramaEventMethod = new DramaEventMethod(func, duration, halt)
		{
			step = step
		};
		customEvents.Add(dramaEventMethod);
		return dramaEventMethod;
	}

	public void SetDialog(string id = "Default")
	{
		DialogDrama[] componentsInChildren = ((Component)this).GetComponentsInChildren<DialogDrama>(true);
		foreach (DialogDrama dialogDrama in componentsInChildren)
		{
			if (Object.op_Implicit((Object)(object)dialogDrama.portrait))
			{
				((Component)(object)dialogDrama.portrait.imageFull).SetActive(enable: false);
			}
			((Component)(object)dialogDrama).SetActive(enable: false);
			if (((Object)dialogDrama).name == "Dialog" + id)
			{
				dialog = dialogDrama;
			}
		}
	}

	public bool CheckIF(string IF)
	{
		if (IF == null || IF.IsEmpty())
		{
			return true;
		}
		string[] array = IF.Split(',');
		switch (array[0])
		{
		case "garden_bloom":
			foreach (Chara member in EMono.pc.party.members)
			{
				if (member.CanBloom())
				{
					return true;
				}
			}
			return false;
		case "wedding_whoring":
			return false;
		case "duponne_mino":
			return EMono.pc.things.Find("minohorn") != null;
		case "duponne_rescued":
			if (EMono.game.quests.GetPhase<QuestNegotiationDarkness>() == 4)
			{
				return EMono._map.FindChara("lurie_boss") != null;
			}
			return false;
		case "duponne_gone":
			if (EMono.game.quests.GetPhase<QuestNegotiationDarkness>() == 4 && !EMono.player.flags.killedDuponne && EMono._map.FindChara("lurie_boss") == null)
			{
				return EMono.pc.things.Find("duponneball") == null;
			}
			return false;
		case "duponne_killed":
			if (EMono.game.quests.GetPhase<QuestNegotiationDarkness>() == 4)
			{
				return EMono.player.flags.killedDuponne;
			}
			return false;
		case "survival":
			return EMono.game.IsSurvival;
		case "!survival":
			return !EMono.game.IsSurvival;
		case "fromBook":
			return LayerDrama.fromBook;
		case "nerun_nadenade":
			if (!EMono.game.startVersion.IsBelow(0, 23, 232))
			{
				return EMono.player.stats.death2 == 0;
			}
			return false;
		case "nerun_nadenade2":
			GameLang.refDrama1 = EMono.player.stats.death2.ToString() ?? "";
			return EMono.player.stats.death2 >= 100;
		case "!fromBook":
			return !LayerDrama.fromBook;
		case "WindRest":
			return EMono._zone is Zone_WindRest;
		case "guild_promote":
			return Guild.CurrentDrama.relation.exp >= Guild.CurrentDrama.relation.ExpToNext;
		case "guild_maxpromote":
			return Guild.CurrentDrama.relation.rank >= Guild.CurrentDrama.relation.MaxRank;
		case "scratch_check":
			return EMono.game.dateScratch > EMono.game.world.date.GetRaw();
		case "sister_money":
			return EMono.pc.GetCurrency() >= 10000;
		case "fiamaPet":
			if (EMono.pc.homeBranch != null)
			{
				foreach (Chara member2 in EMono.pc.homeBranch.members)
				{
					if (member2.isDead && member2.CanRevive() && member2.GetInt(100) != 0)
					{
						return true;
					}
				}
			}
			return false;
		case "hasMelilithCurse":
			return EMono.pc.HasElement(1206);
		case "merchant":
			return Guild.CurrentDrama == Guild.Merchant;
		case "fighter":
			return Guild.CurrentDrama == Guild.Fighter;
		case "thief":
			return Guild.CurrentDrama == Guild.Thief;
		case "mage":
			return Guild.CurrentDrama == Guild.Mage;
		case "hasDLC":
			return Steam.HasDLC(array[1].ToEnum<ID_DLC>());
		case "hasFlag":
			return EMono.player.dialogFlags.TryGetValue(array[1], 0) != 0;
		case "!hasFlag":
			return EMono.player.dialogFlags.TryGetValue(array[1], 0) == 0;
		case "!hasMiscreation":
			return !EMono.pc.party.HasElement(1248, excludePC: true);
		case "hasItem":
			return EMono.pc.things.Find(array[1]) != null;
		case "nasuDeliver":
			if (EMono.game.quests.GetPhase<QuestNasu>() == 2)
			{
				return EMono.pc.things.Find("backpack_holding") != null;
			}
			return false;
		case "isCompleted":
			return EMono.game.quests.IsCompleted(array[1]);
		case "costRecruit":
			if (EMono.Branch != null && EMono.Branch.IsRecruit(tg.chara))
			{
				return EMono.pc.GetCurrency("money2") >= CalcGold.Hire(tg.chara);
			}
			return true;
		case "costRecruitTicket":
			if (EMono.Branch != null && EMono.Branch.IsRecruit(tg.chara))
			{
				return EMono.pc.things.Find("ticket_resident") != null;
			}
			return false;
		case "letterTrial":
			if (Guild.CurrentQuest is QuestGuildMage && Guild.CurrentQuest.phase == 0)
			{
				return EMono.pc.things.Find("letter_trial") != null;
			}
			return false;
		default:
			if (array.Length > 2)
			{
				bool flag = EMono.player.dialogFlags.TryGetValue(array[1], out var value);
				int num = 0;
				if (array[1].StartsWith("*"))
				{
					string text = array[1].TrimStart('*');
					Quest quest = EMono.game.quests.Get(text);
					if (text == "guild")
					{
						quest = Guild.CurrentQuest;
					}
					flag = quest != null;
					if (!EMono.game.quests.completedIDs.Contains(text))
					{
						value = quest?.phase ?? (-1);
					}
					else
					{
						value = 999;
						flag = true;
					}
					num = ((!int.TryParse(array[2], out var result)) ? ((quest != null) ? array[2].ToInt(quest.GetType()) : 0) : result);
				}
				else
				{
					num = int.Parse(array[2]);
				}
				switch (array[0])
				{
				case "=":
					if (!flag && num == -1)
					{
						return true;
					}
					if (flag && value == num)
					{
						return true;
					}
					break;
				case "!":
					if (!flag || value != num)
					{
						return true;
					}
					break;
				case ">":
					if (flag && value > num)
					{
						return true;
					}
					break;
				case ">=":
					if (flag && value >= num)
					{
						return true;
					}
					break;
				case "<":
					if (!flag || value < num)
					{
						return true;
					}
					break;
				case "<=":
					if (!flag || value <= num)
					{
						return true;
					}
					break;
				}
				return false;
			}
			return setup.tag == IF;
		}
	}

	public void Show()
	{
		SE.PopDrama();
		((Component)(object)layer).SetActive(enable: true);
		layer.cg.alpha = 0f;
		DOTweenModuleUI.DOFade(layer.cg, 1f, 0.3f);
	}

	public void Hide()
	{
		((Component)(object)layer).SetActive(enable: false);
	}
}
