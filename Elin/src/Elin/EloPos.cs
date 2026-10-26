using System;
using UnityEngine;
using UnityEngine.UI;

public class EloPos : EClass, IInspect
{
	public Zone zone;

	public EloMap.Cell cell;

	public EloMap.TileInfo tile;

	public int gx;

	public int gy;

	public EloMap elomap => EClass.scene.elomapActor.elomap;

	public EloMapActor actor => EClass.scene.elomapActor;

	bool IInspect.CanInspect => true;

	string IInspect.InspectName => gx + "/" + gy;

	Point IInspect.InspectPoint => Point.Invalid;

	Vector3 IInspect.InspectPosition
	{
		get
		{
			//IL_0000: Unknown result type (might be due to invalid IL or missing references)
			return Vector3.zero;
		}
	}

	void IInspect.OnInspect()
	{
	}

	void IInspect.WriteNote(UINote n, Action<UINote> onWriteNote = null, IInspect.NoteMode mode = IInspect.NoteMode.Default, Recipe recipe = null)
	{
		n.Clear();
		UIItem uIItem = n.AddHeaderCard(zone.Name);
		uIItem.image2.sprite = tile.sprite;
		((Graphic)uIItem.image2).SetNativeSize();
		n.AddHeaderTopic("mainFaction".lang());
		n.AddText(zone.mainFaction.name);
		n.Space();
		n.AddHeaderTopic("listRoamers".lang());
		int num = 0;
		foreach (Chara value in EClass.game.cards.globalCharas.Values)
		{
			if (value.currentZone == zone)
			{
				n.AddText(value.Name);
				num++;
				if (num > 5)
				{
					break;
				}
			}
		}
		if (num == 0)
		{
			n.AddText("????????");
		}
		n.Build();
	}
}
