using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class UIInspector : ELayer
{
	public InspectGroup group;

	public LayoutGroup layoutBody;

	public LayoutGroup layoutButtons;

	public UIButton mold;

	public Vector3 offset;

	public Vector3 modPos;

	public SoundData soundPop;

	public WindowChara windowChara;

	public RectTransform rectInfo;

	public RectTransform rectRoom;

	public UINote note;

	public UINote noteRoom;

	public UIText textName;

	public UIImage bg;

	public Point point;

	private bool initialized;

	public bool IsActive => ((Component)this).gameObject.activeSelf;

	public void SetVisible(bool enable)
	{
		((Component)this).gameObject.SetActive(enable && group != null);
		if (enable && group != null)
		{
			Refresh();
		}
	}

	public void Hide()
	{
		group = null;
		point = null;
		((Component)this).gameObject.SetActive(false);
	}

	public bool InspectUnderMouse()
	{
		if (!Scene.HitPoint.IsValid)
		{
			return false;
		}
		List<IInspect> source = ELayer.scene.mouseTarget.pos.ListInspectorTargets();
		point = Scene.HitPoint;
		Inspect(source.NextItem(group?.FirstTarget));
		return true;
	}

	public void Inspect(IInspect newTarget)
	{
		if (group?.FirstTarget != newTarget)
		{
			Inspect(InspectGroup.Create(newTarget));
		}
	}

	public void Inspect(InspectGroup g)
	{
		((Component)this).gameObject.SetActive(true);
		if (!initialized)
		{
			windows.Add(windowChara.window);
			initialized = true;
			mold = ((Component)(object)layoutButtons).CreateMold<UIButton>((string)null);
			IUISkin[] componentsInChildren = ((Component)((Component)this).transform).GetComponentsInChildren<IUISkin>(true);
			for (int i = 0; i < componentsInChildren.Length; i++)
			{
				componentsInChildren[i].ApplySkin();
			}
			InitInspector();
		}
		group = g;
		soundPop.Play();
		Refresh();
	}

	public void OnUpdate()
	{
		if (group == null || !IsActive)
		{
			return;
		}
		if (!group.CanInspect())
		{
			Hide();
			return;
		}
		foreach (IInspect target in group.targets)
		{
			DrawHighlight(target, selected: true);
		}
	}

	public void Refresh()
	{
		//IL_0126: Unknown result type (might be due to invalid IL or missing references)
		//IL_0130: Expected Obj, but got Unknown
		if (!group.CanInspect())
		{
			Hide();
			return;
		}
		group.SetActions();
		((Component)(object)layoutButtons).DestroyChildren();
		foreach (InspectGroup.Item item in group.actions)
		{
			if (!group.Solo && !item.multi)
			{
				continue;
			}
			UIButton uIButton = Util.Instantiate<UIButton>(mold, (Component)(object)layoutButtons);
			uIButton.icon.sprite = SpriteSheet.Get(item.idSprite.IsEmpty("icon_" + item.text)) ?? uIButton.icon.sprite;
			uIButton.mainText.SetText((item.textFunc != null) ? item.textFunc() : item.text.lang());
			((UnityEvent)((Button)uIButton).onClick).AddListener((UnityAction)(() =>
			{
				if (group.CanInspect())
				{
					if (item.sound)
					{
						soundPop.Play();
					}
					foreach (IInspect target in group.targets)
					{
						item.action(target);
					}
				}
				if (group == null || !group.CanInspect())
				{
					Hide();
				}
				else
				{
					Refresh();
				}
			}));
			((Component)(object)uIButton).RebuildLayout(recursive: true);
		}
		Chara chara = group.FirstTarget as Chara;
		bool flag = group.Solo && chara != null && chara.IsHomeMember();
		Room room = null;
		if (!flag && ELayer.core.IsGameStarted && point != null)
		{
			room = point.cell.room;
		}
		bool flag2 = room != null;
		((Component)(object)windowChara).SetActive(flag);
		((Component)(object)rectInfo).SetActive(!flag);
		((Component)(object)rectRoom).SetActive(flag2);
		note.Clear();
		if (flag)
		{
			windowChara.SetChara(chara);
		}
		else if (group.Solo)
		{
			group.FirstTarget.WriteNote(note);
		}
		else
		{
			note.AddHeader(group.GetName());
			note.Build();
		}
		if (flag2)
		{
			UINote uINote = noteRoom;
			uINote.Clear();
			uINote.AddHeader("Room");
			uINote.AddText(room.points.Count.ToString() ?? "");
			uINote.Build();
		}
		((Component)(object)layoutButtons).RebuildLayout(recursive: true);
		((Component)(object)layoutBody).RebuildLayout();
		group.FirstTarget.OnInspect();
	}

	public void DrawHighlight(IInspect i, bool selected = false)
	{
		//IL_0019: Unknown result type (might be due to invalid IL or missing references)
		//IL_001e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0069: Unknown result type (might be due to invalid IL or missing references)
		//IL_0082: Unknown result type (might be due to invalid IL or missing references)
		//IL_0087: Unknown result type (might be due to invalid IL or missing references)
		//IL_008c: Unknown result type (might be due to invalid IL or missing references)
		if (i is Area || i is EloPos)
		{
			return;
		}
		Vector3 v = i.InspectPosition;
		Point inspectPoint = i.InspectPoint;
		if (inspectPoint == null)
		{
			return;
		}
		MeshPass meshPass = ((inspectPoint.HasNonWallBlock || inspectPoint.HasBlockRecipe) ? ELayer.screen.guide.passGuideBlock : ELayer.screen.guide.passGuideFloor);
		if (i is Chara)
		{
			v += ((Component)ELayer.screen.pcOrbit.crystal).transform.position;
			ELayer.screen.tileMap.passIcon.Add(ref v, 1f);
			return;
		}
		if (i is Thing)
		{
			Thing thing = i as Thing;
			if (thing.IsInstalled && thing.sourceCard.multisize)
			{
				if (selected)
				{
					thing.ForeachPoint((Point pos, bool main) =>
					{
						//IL_0007: Unknown result type (might be due to invalid IL or missing references)
						//IL_000c: Unknown result type (might be due to invalid IL or missing references)
						v = pos.Position();
						v.z -= 0.01f;
						ELayer.screen.guide.passGuideFloor.Add(ref v, 7f);
					});
				}
				return;
			}
			if (thing.TileType.IsBlockMount)
			{
				meshPass = ELayer.screen.guide.passGuideBlock;
			}
		}
		else if (i is TaskBuild)
		{
			Recipe recipe = (i as TaskBuild).recipe;
			if (recipe.MultiSize)
			{
				if (selected)
				{
					i.InspectPoint.ForeachMultiSize(recipe.W, recipe.H, (Point pos, bool main) =>
					{
						//IL_0007: Unknown result type (might be due to invalid IL or missing references)
						//IL_000c: Unknown result type (might be due to invalid IL or missing references)
						v = pos.Position();
						v.z -= 0.01f;
						ELayer.screen.guide.passGuideBlock.Add(ref v, 7f);
					});
				}
				return;
			}
		}
		v.z -= 0.01f;
		meshPass.Add(ref v, 7f);
	}
}
