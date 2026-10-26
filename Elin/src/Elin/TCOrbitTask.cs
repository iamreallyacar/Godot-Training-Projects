using TMPro;
using UnityEngine;

public class TCOrbitTask : TCOrbit
{
	public TaskDesignation task;

	public TextMeshPro text;

	public void SetOwner(TaskDesignation _task)
	{
		//IL_001d: Unknown result type (might be due to invalid IL or missing references)
		task = _task;
		((Component)this).transform.position = task.pos.Position();
		UpdateText();
	}

	public override void Refresh()
	{
		//IL_0032: Unknown result type (might be due to invalid IL or missing references)
		float num = Mathf.Clamp(1f / EMono.screen.Zoom, 0f, 1.5f);
		text.transform.localScale = new Vector3(num, num, 1f);
		((Behaviour)text).enabled = EMono.screen.Zoom > 0.4f;
	}

	public void UpdateText()
	{
		((TMP_Text)text).text = task.GetTextOrbit();
	}

	public void UpdateText(string s)
	{
		((TMP_Text)text).text = s;
	}
}
