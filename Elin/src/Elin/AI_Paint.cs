using System.Collections.Generic;

public class AI_Paint : AIAct
{
	public TraitPainter painter;

	public TraitCanvas canvas;

	public byte[] data;

	public bool IsValidTarget()
	{
		return true;
	}

	public override IEnumerable<Status> Run()
	{
		bool isCamera = painter.PaintType == TraitPainter.Type.Camera;
		if (painter.ExistsOnMap)
		{
			owner.LookAt(painter.owner);
		}
		Progress_Custom seq = new Progress_Custom
		{
			canProgress = () => IsValidTarget(),
			onProgressBegin = () =>
			{
			},
			onProgress = (Progress_Custom p) =>
			{
				//IL_0059: Unknown result type (might be due to invalid IL or missing references)
				//IL_005f: Unknown result type (might be due to invalid IL or missing references)
				owner.PlaySound(isCamera ? "camera" : painter.owner.material.GetSoundImpact());
				painter.owner.renderer.PlayAnime(AnimeID.Shiver);
			},
			onProgressComplete = () =>
			{
				Thing thing = canvas.owner.Split(1);
				thing.c_textureData = data;
				thing.isModified = true;
				EClass.pc.TryHoldCard(thing);
			}
		}.SetDuration(isCamera ? 2 : 10);
		yield return Do(seq);
	}
}
