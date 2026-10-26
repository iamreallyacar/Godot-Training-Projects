using System;
using System.Collections.Generic;
using System.IO;
using Ionic.Zip;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class LayerLoadGame : ELayer
{
	public UIList list;

	public GameObject goInfo;

	public GameObject goNoInfo;

	public GameObject goInfo2;

	public GameObject goCloudWarn;

	public UINote note;

	public UIButton buttonLoad;

	public UIButton buttonDelete;

	public UIButton buttonBackup;

	public UIButton buttonOpen;

	public UIButton buttonListBackup;

	public UIButton buttonMove;

	public UIButton buttonRename;

	public List<GameIndex> worlds;

	public Portrait portrait;

	public UIText textAka;

	public UIText textName;

	public UIText textInfo;

	public UIText textRace;

	public UIText textJob;

	public UIText textDeepest;

	public UIText textDays;

	private string pathRoot;

	private string idDest;

	private string pathBackup;

	private bool backup;

	private bool cloud => ELayer.core.config.cloud;

	public void Init(bool _backup, string _pathBackup = "", string _idDest = "")
	{
		//IL_0163: Unknown result type (might be due to invalid IL or missing references)
		//IL_016e: Expected Obj, but got Unknown
		//IL_0032: Unknown result type (might be due to invalid IL or missing references)
		//IL_0037: Unknown result type (might be due to invalid IL or missing references)
		//IL_0049: Unknown result type (might be due to invalid IL or missing references)
		//IL_0055: Unknown result type (might be due to invalid IL or missing references)
		//IL_0061: Unknown result type (might be due to invalid IL or missing references)
		//IL_0102: Unknown result type (might be due to invalid IL or missing references)
		//IL_0109: Expected Obj, but got Unknown
		backup = _backup;
		pathBackup = _pathBackup;
		idDest = _idDest;
		if (backup)
		{
			for (int i = 0; i < 2; i++)
			{
				Vector2 anchoredPosition = ((Component)(object)windows[i]).Rect().anchoredPosition;
				((Component)(object)windows[i]).Rect().anchoredPosition = new Vector2(anchoredPosition.x + 40f, anchoredPosition.y - 30f);
			}
		}
		if (!backup && Application.isEditor)
		{
			FileInfo[] files = new DirectoryInfo("D:\\Download").GetFiles();
			foreach (FileInfo fileInfo in files)
			{
				if (fileInfo.Name.StartsWith("world") && fileInfo.Name.EndsWith(".zip"))
				{
					string fileNameWithoutExtension = Path.GetFileNameWithoutExtension(fileInfo.Name);
					string text = CorePath.RootSave + fileNameWithoutExtension;
					if (!Directory.Exists(text))
					{
						Directory.CreateDirectory(text);
						new StreamWriter(new MemoryStream());
						ReadOptions val = new ReadOptions();
						ZipFile.Read(fileInfo.FullName, val).ExtractAll(text);
					}
				}
			}
		}
		RefreshList();
		if (!backup)
		{
			windows[0].ClearBottomButtons();
			windows[0].AddBottomButton("toggleCloud", () =>
			{
				ELayer.core.config.cloud = !ELayer.core.config.cloud;
				SE.Tab();
				RefreshList();
			});
		}
	}

	public void RefreshList(string id = null)
	{
		if (!backup)
		{
			windows[0].SetCaption("saveList".lang() + (cloud ? (" " + "isCloud".lang()) : ""));
		}
		ref string reference = ref pathRoot;
		string text;
		if (backup)
		{
			text = pathBackup;
		}
		else
		{
			text = (cloud ? CorePath.RootSaveCloud : CorePath.RootSave);
		}
		reference = text;
		worlds = GameIO.GetGameList(pathRoot, backup, !backup && !cloud);
		goCloudWarn.SetActive(cloud && !backup);
		goInfo.SetActive(false);
		goNoInfo.SetActive(true);
		list.Clear();
		list.callbacks = new UIList.Callback<GameIndex, UIButton>
		{
			onInstantiate = (GameIndex a, UIButton b) =>
			{
				FontColor c = (ELayer.core.version.IsSaveCompatible(a.version) ? FontColor.Good : FontColor.Bad);
				string s = a.Title + ((ELayer.core.IsGameStarted && a.id == Game.id) ? "currentSave".lang() : "") + Environment.NewLine;
				b.mainText.SetText(s, c);
				b.subText.SetText(a.RealDate ?? "");
				b.subText2.SetText((a.permaDeath ? "★" : "") + a.pcName + " (" + a.zoneName + ")", c);
				((Component)b).GetComponent<UIItem>().text1.SetText(a.version.GetText() + (cloud ? (" " + "isCloud".lang()) : ""));
			},
			onClick = (GameIndex a, UIButton b) =>
			{
				RefreshInfo(a);
			}
		};
		foreach (GameIndex world in worlds)
		{
			list.Add(world);
		}
		list.Refresh();
		if (list.items.Count == 0)
		{
			((Component)(object)buttonLoad).SetActive(enable: false);
			((Component)(object)buttonDelete).SetActive(enable: false);
			goNoInfo.SetActive(true);
		}
		if (id == null)
		{
			return;
		}
		list.Select((GameIndex a) => a.id == id);
		foreach (GameIndex world2 in worlds)
		{
			if (world2.id == id)
			{
				RefreshInfo(world2);
			}
		}
	}

	public void RefreshInfo(GameIndex i)
	{
		//IL_02ac: Unknown result type (might be due to invalid IL or missing references)
		//IL_02b1: Unknown result type (might be due to invalid IL or missing references)
		//IL_02e0: Unknown result type (might be due to invalid IL or missing references)
		goInfo.SetActive(true);
		goNoInfo.SetActive(false);
		note.Clear();
		note.AddTopic("version".lang(), i.version.GetText());
		note.AddTopic("date_real".lang(), i.RealDate);
		note.AddTopic("date_game".lang(), i.GameData);
		note.AddTopic("ID", i.id);
		bool flag = ELayer.core.version.IsSaveCompatible(i.version) && !i.IsCorrupted;
		goInfo2.SetActive(flag);
		if (i.IsCorrupted)
		{
			note.Space();
			note.AddText("corrupted_folder".lang(), FontColor.Bad);
		}
		else if (!flag)
		{
			note.Space();
			note.AddText("incompatible".lang(), FontColor.Bad);
		}
		else
		{
			note.AddTopic("currentZone".lang(), i.zoneName);
		}
		textAka.SetText(i.aka);
		textName.SetText(i.pcName);
		textDays.SetText("infoHire".lang(i.days.ToString() ?? ""));
		textDeepest.SetText("deepestLv2".lang(i.deepest.ToString() ?? ""));
		textRace.SetText(ELayer.sources.races.map.TryGetValue(i.idRace)?.GetName().ToTitleCase() ?? "");
		textJob.SetText(ELayer.sources.jobs.map.TryGetValue(i.idJob)?.GetName().ToTitleCase() ?? "");
		if (!i.idPortrait.IsEmpty())
		{
			((Component)(object)portrait).SetActive(enable: true);
			Color white = Color.white;
			ColorUtility.TryParseHtmlString("#" + i.color, ref white);
			portrait.SetPortrait(i.idPortrait, white);
		}
		else
		{
			((Component)(object)portrait).SetActive(enable: false);
		}
		note.Build();
		int num = 0;
		if (!backup)
		{
			num = GameIO.GetGameList((cloud ? CorePath.PathBackupCloud : CorePath.PathBackup) + i.id + "/").Count;
		}
		buttonListBackup.mainText.SetText("listBackup".lang() + " (" + num + ")");
		((Component)(object)buttonListBackup).SetActive(!backup && num > 0);
		((Component)(object)buttonDelete).SetActive(!backup && !ELayer.core.IsGameStarted);
		((Component)(object)buttonBackup).SetActive(!backup && (!ELayer.core.IsGameStarted || i.id == Game.id));
		((Component)(object)buttonOpen).SetActive(backup);
		((Component)(object)buttonMove).SetActive(!backup && !ELayer.core.IsGameStarted);
		buttonMove.mainText.SetText((cloud ? "fromCloud" : "toCloud").lang());
		((Component)(object)buttonRename).SetActive(!backup && !cloud && !ELayer.core.IsGameStarted);
		((Button)(object)buttonRename).SetOnClick(() =>
		{
			Dialog.InputName("dialogTeleportId", i.id, (bool cancel, string text) =>
			{
				if (!cancel && !text.IsEmpty())
				{
					try
					{
						if (Directory.Exists(CorePath.RootSave + text))
						{
							throw new Exception(text + " already exists.");
						}
						Directory.Move(CorePath.RootSave + i.id, CorePath.RootSave + text);
						if (Directory.Exists(CorePath.PathBackup + i.id))
						{
							if (Directory.Exists(CorePath.PathBackup + text))
							{
								throw new Exception("Backup/" + text + " already exists.");
							}
							Directory.Move(CorePath.PathBackup + i.id, CorePath.PathBackup + text);
						}
						RefreshList(text);
					}
					catch (Exception ex)
					{
						ELayer.ui.Say(ex.Message);
					}
				}
			});
		});
		((Button)(object)buttonMove).SetOnClick(() =>
		{
			Dialog.YesNo("dialog_switchCloud", () =>
			{
				string sourceDirName = (cloud ? CorePath.RootSaveCloud : CorePath.RootSave) + i.id;
				string text = (cloud ? CorePath.RootSave : CorePath.RootSaveCloud) + i.id;
				string text2 = (cloud ? CorePath.PathBackupCloud : CorePath.PathBackup) + i.id;
				string text3 = (cloud ? CorePath.PathBackup : CorePath.PathBackupCloud) + i.id;
				bool flag2 = Directory.Exists(text2);
				if (Directory.Exists(text) || Directory.Exists(text3))
				{
					SE.Beep();
					ELayer.ui.Say("cloud_conflict");
				}
				else
				{
					SE.Play("mutation");
					try
					{
						if (flag2)
						{
							Debug.Log((object)"Converting Backup files:");
							Directory.Move(text2, text3);
							foreach (GameIndex game in GameIO.GetGameList(((!cloud) ? CorePath.PathBackupCloud : CorePath.PathBackup) + i.id + "/"))
							{
								Debug.Log((object)("Processing:" + game.id + ": " + game.path));
								if (!cloud)
								{
									GameIO.PrepareSteamCloud(game.id, game.path);
								}
							}
						}
						Debug.Log((object)"Converting Current World:");
						Directory.Move(sourceDirName, text);
						i.path = text;
						i.cloud = !cloud;
						GameIO.UpdateGameIndex(i);
						if (i.cloud)
						{
							GameIO.PrepareSteamCloud(i.id);
						}
					}
					catch (Exception ex)
					{
						ELayer.ui.Say(ex.Message);
					}
					RefreshList();
				}
			});
		});
		((UnityEventBase)((Button)buttonLoad).onClick).RemoveAllListeners();
		((UnityEventBase)((Button)buttonDelete).onClick).RemoveAllListeners();
		((Button)(object)buttonLoad).SetOnClick(() =>
		{
			LayerTitle.KillActor();
			if (backup)
			{
				Dialog.YesNo("dialog_restoreWarning", () =>
				{
					GameIO.DeleteGame(idDest, cloud, deleteBackup: false);
					IO.CopyDir(pathRoot + "/" + i.id, (cloud ? CorePath.RootSaveCloud : CorePath.RootSave) + "/" + idDest);
					SE.WriteJournal();
					Close();
					Game.TryLoad(idDest, cloud, () =>
					{
						Game.Load(idDest, cloud);
					});
				});
			}
			else
			{
				if (!i.madeBackup && i.version.IsBelow(ELayer.core.version))
				{
					GameIO.MakeBackup(i);
					ELayer.ui.Say("backupDone");
					i.madeBackup = true;
					GameIO.UpdateGameIndex(i);
				}
				Game.TryLoad(i.id, cloud, () =>
				{
					Game.Load(i.id, cloud);
				});
			}
		});
		((Button)(object)buttonDelete).SetOnClick(() =>
		{
			Dialog.YesNo("dialogDeleteGame", () =>
			{
				GameIO.DeleteGame(i.id, cloud);
				worlds = null;
				RefreshList();
				SE.Trash();
			});
		});
		((Button)(object)buttonListBackup).SetOnClick(() =>
		{
			ELayer.ui.AddLayer<LayerLoadGame>().Init(_backup: true, (cloud ? CorePath.PathBackupCloud : CorePath.PathBackup) + i.id + "/", i.id);
		});
		((Button)(object)buttonBackup).SetOnClick(() =>
		{
			if (ELayer.core.IsGameStarted)
			{
				ELayer.game.backupTime = 0.0;
				ELayer.game.Save();
			}
			i.cloud = cloud;
			GameIO.MakeBackup(i);
			ELayer.ui.Say("backupDone");
			SE.WriteJournal();
			RefreshInfo(i);
		});
		((Button)(object)buttonOpen).SetOnClick(() =>
		{
			Util.ShowExplorer(i.path);
		});
		((Component)(object)buttonLoad).SetActive(flag);
	}
}
