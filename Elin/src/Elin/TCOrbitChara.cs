using UnityEngine;

public class TCOrbitChara : TCOrbit
{
	public GameObject goIcon;

	public SpriteRenderer iconRelation;

	public SpriteRenderer iconStatus;

	public SpriteRenderer barHP;

	public SpriteRenderer bgMP;

	public SpriteRenderer bgHP;

	public SpriteRenderer barHP2;

	public SpriteRenderer bgHP2;

	public new Chara owner;

	private float timer;

	private bool showHP;

	private bool showIcon;

	private bool showHP2;

	public override void OnSetOwner()
	{
		owner = base.owner as Chara;
		RenderData data = owner.renderer.data;
		goIcon.transform.SetLocalPositionY(data.offset.y + data.size.y + 0.32f + owner.Pref.heightFix);
		timer = 0f;
		Refresh();
		RefreshAll();
	}

	public override void Refresh()
	{
		//IL_0094: Unknown result type (might be due to invalid IL or missing references)
		timer += Time.deltaTime;
		if (timer > 0.2f)
		{
			timer = 0f;
			RefreshAll();
		}
		if ((!owner.isHidden || EMono.pc.CanSee(owner)) && (showHP || showHP2 || showIcon))
		{
			if (!((Component)this).gameObject.activeSelf)
			{
				((Component)this).gameObject.SetActive(true);
			}
			((Component)this).transform.position = owner.renderer.position;
		}
		else if (((Component)this).gameObject.activeSelf)
		{
			((Component)this).gameObject.SetActive(false);
		}
	}

	public override void RefreshAll()
	{
		//IL_0335: Unknown result type (might be due to invalid IL or missing references)
		showHP = (showHP2 = (showIcon = false));
		if (owner.isDead || owner.host != null)
		{
			return;
		}
		_ = owner.ai;
		_ = EMono.core.refs.orbitIcons;
		Emo2 emo = owner.emoIcon;
		if (emo == Emo2.none)
		{
			if (!owner.IsPC && !owner.IsHostile() && ((owner.affinity.CanGiveCard() && !EMono.player.codex.DroppedCard(owner.id)) || owner.GetInt(71) == -2))
			{
				emo = Emo2.hintEvent;
			}
			else if (owner.isRestocking && (!owner.IsPCParty || EMono._zone.IsPCFaction) && owner.trait.GetRestockedIcon() != Emo2.none && !(EMono._zone is Zone_Dungeon) && !EMono._zone.IsInstance)
			{
				emo = owner.trait.GetRestockedIcon();
			}
			else if ((owner.quest != null && EMono.game.quests.list.Contains(owner.quest)) || owner.trait.ShouldShowQuestIcon())
			{
				emo = Emo2.hint;
			}
		}
		if (EMono.player.currentHotItem.Thing != null && EMono.player.currentHotItem.Thing.trait.GetHeldEmo(owner) != Emo2.none)
		{
			emo = EMono.player.currentHotItem.Thing.trait.GetHeldEmo(owner);
		}
		showIcon = emo != Emo2.none;
		if (showIcon)
		{
			iconStatus.sprite = EMono.core.refs.spritesEmo[(int)emo];
		}
		((Component)(object)iconStatus).SetActive(showIcon);
		bool flag = owner.isChara && owner.HasElement(1421);
		float num = (float)owner.hp / (float)owner.MaxHP;
		if (flag)
		{
			num = (float)(owner.hp + owner.mana.value) / (float)(owner.MaxHP + owner.mana.max);
		}
		showHP = num < 0.9f && (owner.IsPCParty || owner.IsHostile() || (owner.enemy != null && owner.enemy.IsPCParty)) && !owner.IsPCFactionMinion;
		if (showHP)
		{
			if (flag)
			{
				float num2 = (float)owner.mana.max / (float)(owner.mana.max + owner.MaxHP);
				((Component)bgMP).transform.localScale = new Vector3(num2, 1f, 1f);
			}
			((Component)barHP).transform.SetLocalScaleX(Mathf.Max(0f, num));
			((Component)(object)barHP).SetActive(enable: true);
			((Component)(object)bgHP).SetActive(enable: true);
			((Component)(object)bgMP).SetActive(flag);
		}
		else
		{
			((Component)(object)barHP).SetActive(enable: false);
			((Component)(object)bgHP).SetActive(enable: false);
			if (Object.op_Implicit((Object)(object)bgMP))
			{
				((Component)(object)bgMP).SetActive(enable: false);
			}
		}
		if (Object.op_Implicit((Object)(object)barHP2))
		{
			float num3 = Mathf.Min(new float[3]
			{
				1f,
				(owner.parasite != null) ? ((float)owner.parasite.hp / (float)owner.parasite.MaxHP) : 1f,
				(owner.ride != null) ? ((float)owner.ride.hp / (float)owner.ride.MaxHP) : 1f
			});
			showHP2 = num3 < 0.9f;
			if (showHP2)
			{
				((Component)barHP2).transform.SetLocalScaleX(Mathf.Max(0f, num3));
				((Component)(object)barHP2).SetActive(enable: true);
				((Component)(object)bgHP2).SetActive(enable: true);
			}
			else
			{
				((Component)(object)barHP2).SetActive(enable: false);
				((Component)(object)bgHP2).SetActive(enable: false);
			}
		}
	}
}
