using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using HeathenEngineering.SteamworksIntegration;
using HeathenEngineering.SteamworksIntegration.API;
using Steamworks;
using UnityEngine;
using UnityEngine.Events;

public class Steam : MonoBehaviour
{
	public static Steam Instance;

	public SteamworksBehaviour steamworks;

	public UserGeneratedContentQueryManager ugc;

	public WorkshopItem testData;

	public BaseModPackage currentPackage;

	private void Awake()
	{
		Instance = this;
	}

	public void Init()
	{
		SteamAPI.Init();
		BaseCore.IsOffline = !Client.LoggedOn || (Object)(object)SteamSettings.behaviour == (Object)null;
	}

	public void CheckUpdate()
	{
	}

	public void CheckDLC()
	{
		Debug.Log((object)HasDLC(ID_DLC.Test));
	}

	public static bool HasDLC(ID_DLC id)
	{
		return id switch
		{
			ID_DLC.CursedManor => true, 
			ID_DLC.BackerReward => EClass.core.config.HasBackerRewardCode(), 
			_ => EClass.core.config.HasBackerRewardCode(), 
		};
	}

	public static void GetAchievement(ID_Achievement id)
	{
		if (BaseCore.IsOffline)
		{
			return;
		}
		try
		{
			foreach (AchievementObject achievement in Instance.steamworks.settings.achievements)
			{
				if (achievement.Id == id.ToString())
				{
					if (achievement.IsAchieved)
					{
						return;
					}
					try
					{
						achievement.Unlock();
						achievement.Store();
						EClass.ui.Say("sys_acv".lang(achievement.Name), Resources.Load<Sprite>("Media/Graphics/Icon/Achievement/acv_" + id));
						SE.Play("achievement");
						return;
					}
					catch (Exception ex)
					{
						Debug.LogError((object)("Error Achievement 1:" + ex));
						return;
					}
				}
			}
		}
		catch (Exception ex2)
		{
			Debug.LogError((object)("Error Achievement 2:" + ex2));
		}
		Debug.Log((object)("Achievement not found:" + id));
	}

	public static void ResetAllAchievement()
	{
		foreach (AchievementObject achievement in Instance.steamworks.settings.achievements)
		{
			achievement.ClearAchievement();
			achievement.Store();
		}
	}

	public static void ResetAchievement(ID_Achievement id)
	{
		AchievementObject val = Instance.steamworks.settings.achievements.FirstOrDefault((AchievementObject a) => a.Id == id.ToString());
		if ((Object)(object)val != (Object)null)
		{
			val.ClearAchievement();
			val.Store();
		}
	}

	public void TestHasDLC()
	{
		Debug.Log((object)HasDLC(ID_DLC.Test));
		Debug.Log((object)HasDLC(ID_DLC.CursedManor));
	}

	public void CreateUserContent(BaseModPackage p)
	{
		LayerProgress.Start("Uploading").onCancel = () =>
		{
		};
		p.UpdateMeta(updateOnly: true);
		currentPackage = p;
		QueryAllMyPublished(CreateOrUpdateUserContent, (string error) =>
		{
			LayerProgress.completed = true;
			Debug.LogError((object)error);
			Dialog.Ok("mod_publish_error");
		});
	}

	public static void QueryAllMyPublished(Action<List<WorkshopItem>> onComplete, Action<string> onFail = null, float timeout = 10f)
	{
		List<WorkshopItem> results = new List<WorkshopItem>();
		HashSet<PublishedFileId_t> ids = new HashSet<PublishedFileId_t>();
		uint page = 1u;
		bool done = false;
		UgcQuery query = UgcQuery.GetMyPublished();
		ExecutePage();
		if (!done && Object.op_Implicit((Object)(object)Instance))
		{
			((MonoBehaviour)Instance).StartCoroutine(Timeout());
		}
		void ExecutePage()
		{
			query.SetReturnKeyValueTags(true);
			if (!query.Execute((UnityAction<UgcQuery>)HandleResults))
			{
				ReportError("UgcQuery.Execute failed at page " + page);
			}
		}
		void HandleResults(UgcQuery q)
		{
			if (!done)
			{
				results.AddRange(q.ResultsList.Where((WorkshopItem r) =>
				{
					//IL_0007: Unknown result type (might be due to invalid IL or missing references)
					return ids.Add(r.FileId);
				}));
				if (q.ResultsList.Count == 0 || page >= q.pageCount)
				{
					done = true;
					query.Dispose();
					onComplete?.Invoke(results);
				}
				else
				{
					query.SetPage(++page);
					ExecutePage();
				}
			}
		}
		void ReportError(string error)
		{
			if (!done)
			{
				done = true;
				query.Dispose();
				if (onFail != null)
				{
					onFail(error);
				}
				else
				{
					Debug.LogError((object)error);
				}
			}
		}
		IEnumerator Timeout()
		{
			uint lastPage = page;
			float time = Time.realtimeSinceStartup;
			while (!done)
			{
				if (lastPage != page)
				{
					lastPage = page;
					time = Time.realtimeSinceStartup;
				}
				if (Time.realtimeSinceStartup - time > timeout)
				{
					ReportError("UgcQuery timed out at page " + page + " (" + results.Count + " items fetched)");
					break;
				}
				yield return null;
			}
		}
	}

	private void CreateOrUpdateUserContent(List<WorkshopItem> items)
	{
		//IL_00e3: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e8: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f7: Unknown result type (might be due to invalid IL or missing references)
		//IL_0116: Unknown result type (might be due to invalid IL or missing references)
		//IL_0118: Unknown result type (might be due to invalid IL or missing references)
		//IL_0053: Unknown result type (might be due to invalid IL or missing references)
		//IL_0058: Unknown result type (might be due to invalid IL or missing references)
		//IL_005a: Unknown result type (might be due to invalid IL or missing references)
		//IL_006d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0082: Unknown result type (might be due to invalid IL or missing references)
		//IL_0087: Unknown result type (might be due to invalid IL or missing references)
		//IL_009e: Unknown result type (might be due to invalid IL or missing references)
		Debug.Log((object)"Creating Content2");
		BaseModPackage baseModPackage = currentPackage;
		Debug.Log((object)items.Count);
		foreach (WorkshopItem item in items)
		{
			if (item.keyValueTags.IsEmpty())
			{
				continue;
			}
			StringKeyValuePair[] keyValueTags = item.keyValueTags;
			foreach (StringKeyValuePair val in keyValueTags)
			{
				if (val.key == "id" && val.value == baseModPackage.id)
				{
					UserData owner = item.Owner;
					if (owner.IsMe)
					{
						Debug.Log((object)"Updating Content");
						UpdateUserContent(item.FileId);
						return;
					}
				}
			}
		}
		Debug.Log((object)"Creating Content");
		WorkshopItemData val2 = CreateItemData(baseModPackage);
		val2.Create((WorkshopItemPreviewFile[])null, (string[])null, new WorkshopItemKeyValueTag[1]
		{
			new WorkshopItemKeyValueTag
			{
				key = "id",
				value = baseModPackage.id
			}
		}, (Action<WorkshopItemDataCreateStatus>)((WorkshopItemDataCreateStatus result) =>
		{
			//IL_0006: Unknown result type (might be due to invalid IL or missing references)
			//IL_001f: Unknown result type (might be due to invalid IL or missing references)
			//IL_0030: Unknown result type (might be due to invalid IL or missing references)
			LayerProgress.completed = true;
			if (result.hasError)
			{
				Dialog.Ok("mod_publish_error");
				EClass.ui.Say(result.errorMessage);
				Debug.Log((object)("error:" + result.errorMessage));
			}
			else
			{
				Dialog.Ok("mod_created");
				Debug.Log((object)"created");
			}
		}), (Action<UGCUpdateHandle_t>)null, (Action<CreateItemResult_t>)null);
	}

	public void UpdateUserContent(PublishedFileId_t fileId)
	{
		//IL_0013: Unknown result type (might be due to invalid IL or missing references)
		//IL_0018: Unknown result type (might be due to invalid IL or missing references)
		//IL_001b: Unknown result type (might be due to invalid IL or missing references)
		Debug.Log((object)"Updating Content");
		BaseModPackage p = currentPackage;
		WorkshopItemData val = CreateItemData(p);
		val.publishedFileId = fileId;
		val.Update((Action<WorkshopItemDataUpdateStatus>)((WorkshopItemDataUpdateStatus result) =>
		{
			//IL_0006: Unknown result type (might be due to invalid IL or missing references)
			//IL_001f: Unknown result type (might be due to invalid IL or missing references)
			//IL_0030: Unknown result type (might be due to invalid IL or missing references)
			LayerProgress.completed = true;
			if (result.hasError)
			{
				Dialog.Ok("mod_publish_error");
				EClass.ui.Say(result.errorMessage);
				Debug.Log((object)("error:" + result.errorMessage));
			}
			else
			{
				Dialog.Ok("mod_updated");
				Debug.Log((object)"updated");
			}
		}), (Action<UGCUpdateHandle_t>)null);
	}

	public WorkshopItemData CreateItemData(BaseModPackage p)
	{
		//IL_002e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0041: Unknown result type (might be due to invalid IL or missing references)
		//IL_0046: Unknown result type (might be due to invalid IL or missing references)
		//IL_004b: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a0: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a5: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a6: Unknown result type (might be due to invalid IL or missing references)
		//IL_00de: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00fc: Unknown result type (might be due to invalid IL or missing references)
		//IL_010b: Unknown result type (might be due to invalid IL or missing references)
		//IL_010c: Unknown result type (might be due to invalid IL or missing references)
		//IL_016e: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e8: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f2: Unknown result type (might be due to invalid IL or missing references)
		FileInfo fileInfo = new FileInfo(p.dirInfo.FullName + "/preview.jpg");
		DirectoryInfo directoryInfo = new DirectoryInfo(p.dirInfo.FullName);
		WorkshopItemData val = new WorkshopItemData
		{
			appId = AppData.op_Implicit(steamworks.settings.applicationId),
			title = p.title,
			description = p.description,
			content = directoryInfo,
			preview = fileInfo,
			metadata = (p.id ?? ""),
			tags = p.tags,
			visibility = (ERemoteStoragePublishedFileVisibility)0
		};
		switch (p.visibility)
		{
		case "Unlisted":
			val.visibility = (ERemoteStoragePublishedFileVisibility)3;
			break;
		case "Private":
			val.visibility = (ERemoteStoragePublishedFileVisibility)2;
			break;
		case "FriendsOnly":
			val.visibility = (ERemoteStoragePublishedFileVisibility)1;
			break;
		}
		Debug.Log((object)Client.Owner.id);
		Debug.Log((object)val.appId);
		Debug.Log((object)p.id);
		Debug.Log((object)(directoryInfo.Exists + "/" + directoryInfo.FullName));
		Debug.Log((object)(fileInfo.Exists + "/" + fileInfo.FullName));
		return val;
	}
}
