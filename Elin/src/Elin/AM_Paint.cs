using UnityEngine;

public class AM_Paint : AM_BaseTileSelect
{
	public SpriteRenderer srRect;

	public TraitPainter painter;

	private bool completed;

	public override BaseTileSelector.SelectType selectType => BaseTileSelector.SelectType.None;

	public override bool ShowActionHint => false;

	public override bool ShowMouseoverTarget => false;

	public override bool enableMouseInfo => false;

	public override bool ShowMaskedThings => false;

	public override void OnActivate()
	{
		srRect = Util.Instantiate<SpriteRenderer>("Media/Graphics/paintRect", (Component)null);
		completed = false;
		Msg.Say((painter.PaintType == TraitPainter.Type.Camera) ? "askPhoto" : "askPaint");
	}

	public override void OnDeactivate()
	{
		Object.Destroy((Object)(object)((Component)srRect).gameObject);
	}

	public void SetPainter(TraitPainter p)
	{
		painter = p;
		Activate();
	}

	public override void OnUpdateInput()
	{
		//IL_006d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0066: Unknown result type (might be due to invalid IL or missing references)
		//IL_0077: Unknown result type (might be due to invalid IL or missing references)
		//IL_007c: Unknown result type (might be due to invalid IL or missing references)
		//IL_008d: Unknown result type (might be due to invalid IL or missing references)
		//IL_008e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0098: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e8: Unknown result type (might be due to invalid IL or missing references)
		if (completed)
		{
			return;
		}
		bool flag = true;
		TraitCanvas canvas = painter.GetCanvas();
		if (canvas == null || canvas.owner.GetRootCard() != EClass.pc)
		{
			Deactivate();
			return;
		}
		if (EClass.ui.isPointerOverUI)
		{
			flag = false;
		}
		srRect.color = (flag ? Color.green : Color.red);
		Vector3 mousePosition = Input.mousePosition;
		((Component)srRect).transform.position = Camera.main.ScreenToWorldPoint(mousePosition).SetZ(-100f);
		float num = 0.02f / EClass.screen.Zoom;
		Sprite sprite = canvas.owner.GetSprite();
		((Component)srRect).transform.localScale = new Vector3(SpriteData.BaseWidth(sprite) * num, SpriteData.BaseHeight(sprite) * num, 1f);
		if (!EInput.leftMouse.clicked)
		{
			return;
		}
		if (!flag)
		{
			SE.Beep();
			return;
		}
		((Renderer)srRect).enabled = false;
		completed = true;
		EClass.core.actionsNextFrame.Add(() =>
		{
			EClass.core.actionsNextFrame.Add(() =>
			{
				ActionMode.DefaultMode.Activate();
				EClass.pc.SetAI(new AI_Paint
				{
					painter = painter,
					canvas = canvas,
					data = canvas.owner.GetPaintData()
				});
			});
		});
	}
}
