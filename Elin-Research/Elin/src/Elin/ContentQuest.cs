using System;
using UnityEngine;
using UnityEngine.UI;

public class ContentQuest : EContent
{
	public UIList list;

	public UIText textClient;

	public UIText textTitle;

	public UIText textDetail;

	public UIText textHours;

	public UIText textNote;

	public UIText textReward;

	public UIText textZone;

	public Portrait portrait;

	public UIButton buttonAbandon;

	public override void OnSwitchContent(int idTab)
	{
		list.sortMode = UIList.SortMode.ByValue;
		list.callbacks = new UIList.Callback<Quest, ItemGeneral>
		{
			onInstantiate = (Quest a, ItemGeneral b) =>
			{
				b.SetSound();
				string text = a.GetTitle();
				if (EClass.debug.showExtra)
				{
					text = text + "(" + a.phase + ")";
				}
				b.button1.mainText.SetText(a.TitlePrefix + text);
				b.SetSubText(a.TextDeadline, 260, FontColor.Default, (TextAnchor)5);
				((Component)(object)b.button2).SetActive(EClass.debug.enable && a.CanAutoAdvance);
				if (EClass.debug.enable && a.CanAutoAdvance)
				{
					((Button)(object)b.button2).SetOnClick(() =>
					{
						if (a.task != null)
						{
							a.CompleteTask();
						}
						else if (a is QuestSequence)
						{
							a.NextPhase();
						}
						else
						{
							a.Complete();
						}
						list.List();
					});
				}
				((Button)(object)b.button3).SetOnClick(() =>
				{
					a.track = !a.track;
					if (!Object.op_Implicit((Object)(object)WidgetQuestTracker.Instance))
					{
						EClass.player.questTracker = true;
						EClass.ui.widgets.ActivateWidget("QuestTracker");
						WidgetHotbar.RefreshButtons();
					}
					WidgetQuestTracker.Instance.Refresh();
					list.Select(a);
					SelectQuest(a);
					RefreshTrackButtons();
				});
			},
			onClick = (Quest a, ItemGeneral b) =>
			{
				SelectQuest(a);
			},
			onList = (UIList.SortMode m) =>
			{
				foreach (Quest item in EClass.game.quests.list)
				{
					list.Add(item);
				}
			},
			onSort = (Quest a, UIList.SortMode m) => -EClass.sources.quests.rows.IndexOf(a.source)
		};
		list.List();
		SelectQuest(list.items[0] as Quest);
		RefreshTrackButtons();
	}

	public void RefreshTrackButtons()
	{
		foreach (UIList.ButtonPair button in list.buttons)
		{
			ClassExtension.SetActive(enable: (button.obj as Quest).track, c: (Component)(object)(button.component as ItemGeneral).button3.icon);
		}
	}

	public void SelectQuest(Quest q)
	{
		((Component)(object)buttonAbandon).SetActive(q.CanAbandon);
		((Button)(object)buttonAbandon).SetOnClick(() =>
		{
			Dialog.YesNo("dialog_abandonQuest", () =>
			{
				Msg.Say("questAbandon", q.GetTitle());
				q.Fail();
				OnSwitchContent(0);
			});
		});
		((Text)textClient).text = q.person.NameBraced;
		textReward.SetText(q.GetRewardText());
		string text = q.GetDetail(onJournal: true);
		if (EClass.debug.showExtra && q.person != null)
		{
			text += Environment.NewLine;
			text = text + q.person.id + "/" + q.person.name + "/" + q.person.chara?.ToString() + Environment.NewLine;
			if (q is QuestDeliver questDeliver)
			{
				text = text + questDeliver.uidDest + "/" + questDeliver.DestChara;
			}
		}
		textDetail.SetText(text);
		((Text)textHours).text = q.TextDeadline;
		((Text)textZone).text = q.ClientZone?.Name ?? "-";
		portrait.SetPerson(q.person);
		((Component)(object)this).RebuildLayout(recursive: true);
	}
}
