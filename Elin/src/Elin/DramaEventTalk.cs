using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class DramaEventTalk : DramaEvent
{
	public string text;

	public string idCancelJump;

	public List<DramaChoice> choices = new List<DramaChoice>();

	public bool center;

	public bool canCancel;

	public bool unknown;

	public float timer;

	public Func<string> funcText;

	public DramaEventTalk()
	{
	}

	public DramaEventTalk(string _idActor, Func<string> func)
	{
		if (_idActor.Contains("?"))
		{
			unknown = true;
		}
		idActor = _idActor.Replace("?", "");
		funcText = func;
	}

	public DramaEventTalk(string _idActor, string _text, List<DramaChoice> listChoice = null)
	{
		if (_idActor.Contains("?"))
		{
			unknown = true;
		}
		idActor = _idActor.Replace("?", "");
		text = _text;
		if (listChoice == null)
		{
			return;
		}
		foreach (DramaChoice item in listChoice)
		{
			AddChoice(item);
		}
	}

	public void AddChoice(DramaChoice choice)
	{
		choices.Add(choice);
	}

	public override bool Play()
	{
		if (progress == 0)
		{
			InitDialog();
			if (sequence.firstTalk == null)
			{
				sequence.firstTalk = this;
			}
			timer = 0f;
			((Component)(object)sequence.dialog).SetActive(enable: true);
			actor.Talk(sequence.message + ((funcText != null) ? funcText() : text), choices, center, unknown);
			sequence.message = "";
			progress++;
		}
		else
		{
			timer += Time.deltaTime;
			if (timer < 0.08f)
			{
				return false;
			}
			if (canCancel && (EInput.rightMouse.down || Input.GetKeyDown((KeyCode)27) || Input.GetKeyDown((KeyCode)304)))
			{
				ResetDialog();
				if (temp)
				{
					sequence.tempEvents.Clear();
				}
				EClass.Sound.Play("click_chat");
				if (idCancelJump == "back")
				{
					return true;
				}
				if (idCancelJump.IsEmpty())
				{
					sequence.Exit();
				}
				else
				{
					sequence.Play(idCancelJump);
				}
				return false;
			}
			int num = 0;
			foreach (DramaChoice choice in choices)
			{
				if (choice.activeCondition != null && !choice.activeCondition())
				{
					continue;
				}
				string inputString = Input.inputString;
				if (Object.op_Implicit((Object)(object)choice.button) && inputString == ((num + 1).ToString() ?? ""))
				{
					if (Object.op_Implicit((Object)(object)choice.button.soundClick))
					{
						SoundManager.current.Play(choice.button.soundClick);
					}
					((UnityEvent)((Button)choice.button).onClick).Invoke();
					return false;
				}
				num++;
			}
			if (num == 0 && (EInput.leftMouse.down || EInput.rightMouse.down || Input.GetKeyDown((KeyCode)271) || Input.GetKey((KeyCode)306) || EInput.action == EAction.Confirm || EInput.action == EAction.Wait || Input.GetKeyDown((KeyCode)13) || Input.GetKeyDown((KeyCode)27)))
			{
				ResetDialog();
				if ((Object)(object)EClass.ui.GetTopLayer() == (Object)(object)layer)
				{
					Typewriter typewriter = sequence.dialog.textMain.typewriter;
					if (Object.op_Implicit((Object)(object)typewriter) && !typewriter.IsFinished)
					{
						typewriter.Skip();
						return false;
					}
					((Component)actor).gameObject.SetActive(false);
					EClass.Sound.Play("click_chat");
					if (temp)
					{
						sequence.tempEvents.Clear();
						if (!idJump.IsEmpty())
						{
							sequence.Play(idJump);
							return false;
						}
						return true;
					}
					if (idJump.IsEmpty())
					{
						sequence.PlayNext();
					}
					else
					{
						sequence.Play(idJump);
					}
					return false;
				}
			}
		}
		return false;
	}

	public void InitDialog()
	{
		//IL_0077: Unknown result type (might be due to invalid IL or missing references)
		//IL_0061: Unknown result type (might be due to invalid IL or missing references)
		if (idActor == "*")
		{
			manager.SetDialog("Mono");
		}
		if (idActor == "*2")
		{
			manager.SetDialog("Default2");
		}
		((Graphic)manager.imageBG).color = (Color)((idActor == "*") ? new Color(0.6f, 0.6f, 0.6f) : Color.white);
	}

	public void ResetDialog()
	{
		//IL_000b: Unknown result type (might be due to invalid IL or missing references)
		((Graphic)manager.imageBG).color = Color.white;
		if (idActor == "*" || idActor == "*2")
		{
			manager.SetDialog();
		}
	}
}
