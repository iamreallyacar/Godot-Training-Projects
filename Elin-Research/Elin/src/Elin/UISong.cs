using UnityEngine;
using UnityEngine.UI;

public class UISong : EMono
{
	public static UISong Instance;

	public Gauge gauge;

	public Image bar;

	public SoundSource source;

	public Part part;

	public BGMData bgm;

	public float ratio;

	public Vector3 posFix;

	private float timer;

	private void Awake()
	{
		Instance = this;
	}

	public void SetSong(SoundSource _source, BGMData _bgm, Part _part)
	{
		//IL_0029: Unknown result type (might be due to invalid IL or missing references)
		//IL_002e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0033: Unknown result type (might be due to invalid IL or missing references)
		//IL_0034: Unknown result type (might be due to invalid IL or missing references)
		//IL_0036: Unknown result type (might be due to invalid IL or missing references)
		//IL_0045: Unknown result type (might be due to invalid IL or missing references)
		//IL_004a: Unknown result type (might be due to invalid IL or missing references)
		//IL_004f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0062: Unknown result type (might be due to invalid IL or missing references)
		source = _source;
		part = _part;
		bgm = _bgm;
		Vector3 val = Camera.main.WorldToScreenPoint(EMono.pc.pos.Position());
		val += posFix * EMono.screen.Zoom;
		val.z = 0f;
		((Transform)((Component)(object)this).Rect()).position = val;
	}

	private void Update()
	{
		//IL_0145: Unknown result type (might be due to invalid IL or missing references)
		//IL_014f: Unknown result type (might be due to invalid IL or missing references)
		if ((Object)(object)source.source == (Object)null)
		{
			Kill();
			return;
		}
		AudioSource val = source.source;
		ratio = Mathf.Clamp((val.time - part.start) / (part.duration + bgm.song.fadeIn), 0f, 1f);
		if ((EMono.pc.ai is GoalManualMove || EMono.pc.IsMoving) && ratio < 0.1f)
		{
			Kill();
		}
		else if (EMono.game == null || !EMono.core.IsGameStarted || (Object)(object)source == (Object)null || !source.isPlaying || ratio >= 0.99f || (ratio <= 0f && !(EMono.pc.ai is AI_PlayMusic)))
		{
			timer += Core.delta;
			if (timer > 0.3f)
			{
				Kill();
			}
		}
		else
		{
			timer = 0f;
			RectTransform rectTransform = ((Graphic)bar).rectTransform;
			rectTransform.sizeDelta = new Vector2(gauge.originalWidth * ratio, rectTransform.sizeDelta.y);
		}
	}

	public void Kill()
	{
		Object.DestroyImmediate((Object)(object)((Component)this).gameObject);
	}
}
