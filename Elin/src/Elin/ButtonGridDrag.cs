using System;
using UnityEngine.EventSystems;

public class ButtonGridDrag : ButtonGrid, IDragHandler, IEventSystemHandler
{
	public IDragParent dragParent;

	[NonSerialized]
	public bool dragged;

	public override void SetDragParent(IDragParent p)
	{
		dragParent = p;
	}

	public void OnDrag(PointerEventData data)
	{
		//IL_0012: Unknown result type (might be due to invalid IL or missing references)
		//IL_0023: Unknown result type (might be due to invalid IL or missing references)
		//IL_0029: Invalid comparison between Unknown and I4
		if (dragParent != null && (!CanDragLeftButton || (int)data.button == 0) && (CanDragLeftButton || (int)data.button == 1))
		{
			if (!dragged)
			{
				SE.DragStart();
				dragged = true;
				dragParent.OnStartDrag(this);
				OnPointerUpOnDrag(data);
			}
			else
			{
				dragParent.OnDrag(this);
			}
		}
	}

	public override void OnPointerUp(PointerEventData eventData)
	{
		if (dragged)
		{
			dragged = false;
			dragParent.OnEndDrag(this);
			UIInventory.RefreshAllList();
		}
		else
		{
			base.OnPointerUp(eventData);
		}
	}
}
