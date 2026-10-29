using System.Collections.Generic;
using System.Linq;
using UnityEngine;

public class ContentTactics : ContentConfig
{
	public UIButton toggleFollowDist;

	public UIButton toggleDontWander;

	public UIButton toggleAbortOnAllyDying;

	public UIButton toggleAbortOnAllyDead;

	public UIButton toggleAbortOnKill;

	public UIButton toggleOnEnemyDead;

	public UIButton toggleOnHalfHP;

	public UIButton toggleAbortOnItemLoss;

	public UIButton toggleBUseHotbar;

	public UIButton toggleBUseFav;

	public UIButton toggleBUseInventory;

	public UIButton toggleBTurbo;

	public UIButton toggleBCastParty;

	public UIButton toggleBDontChangeTarget;

	public UIButton toggleBDontAutoAttackNeutral;

	public UIButton toggleBDontChase;

	public UIButton toggleDetail;

	public UIButton togglePrefKeepPlaying;

	public UIButton togglePickFish;

	public UIButton toggleAutoEat;

	public UIDropdown ddTactics;

	public Transform transDetail;

	public override void OnInstantiate()
	{
		Refresh();
	}

	public void Refresh()
	{
		ConfigAutoCombat at = EClass.game.config.autoCombat;
		ConfigPreference pref = EClass.game.config.preference;
		List<SourceTactics.Row> list = EClass.sources.tactics.rows.Where((SourceTactics.Row t) => t.tag.Contains("pc")).ToList();
		toggleDetail.SetToggle(at.detail, (bool a) =>
		{
			at.detail = !at.detail;
			Refresh();
		});
		((Component)(object)transDetail).SetActive(at.detail);
		ddTactics.SetList(list.FindIndex((SourceTactics.Row t) => t.id == at.idType), list, (SourceTactics.Row a, int b) => a.GetName(), (int a, SourceTactics.Row b) =>
		{
			at.idType = b.id;
			EClass.pc._tactics = null;
		});
		togglePrefKeepPlaying.SetToggle(pref.keepPlayingMusic, (bool on) =>
		{
			pref.keepPlayingMusic = on;
		});
		togglePickFish.SetToggle(pref.pickFish, (bool on) =>
		{
			pref.pickFish = on;
		});
		toggleAutoEat.SetToggle(pref.autoEat, (bool on) =>
		{
			pref.autoEat = on;
		});
		toggleAbortOnKill.SetToggle(at.abortOnKill, (bool on) =>
		{
			at.abortOnKill = on;
		});
		toggleAbortOnItemLoss.SetToggle(at.abortOnItemLoss, (bool on) =>
		{
			at.abortOnItemLoss = on;
		});
		toggleAbortOnAllyDying.SetToggle(at.abortOnAllyDying, (bool on) =>
		{
			at.abortOnAllyDying = on;
		});
		toggleAbortOnAllyDead.SetToggle(at.abortOnAllyDead, (bool on) =>
		{
			at.abortOnAllyDead = on;
		});
		toggleOnEnemyDead.SetToggle(at.abortOnEnemyDead, (bool on) =>
		{
			at.abortOnEnemyDead = on;
		});
		toggleOnHalfHP.SetToggle(at.abortOnHalfHP, (bool on) =>
		{
			at.abortOnHalfHP = on;
		});
		toggleBUseHotbar.SetToggle(at.bUseHotBar, (bool on) =>
		{
			at.bUseHotBar = on;
		});
		toggleBUseFav.SetToggle(at.bUseFav, (bool on) =>
		{
			at.bUseFav = on;
		});
		toggleBCastParty.SetToggle(at.bCastParty, (bool on) =>
		{
			at.bCastParty = on;
		});
		toggleBUseInventory.SetToggle(at.bUseInventory, (bool on) =>
		{
			at.bUseInventory = on;
		});
		toggleBDontAutoAttackNeutral.SetToggle(at.bDontAutoAttackNeutral, (bool on) =>
		{
			at.bDontAutoAttackNeutral = on;
		});
		toggleBTurbo.SetToggle(at.turbo, (bool on) =>
		{
			at.turbo = on;
		});
		toggleBDontChangeTarget.SetToggle(at.bDontChangeTarget, (bool on) =>
		{
			at.bDontChangeTarget = on;
		});
		toggleBDontChase.SetToggle(at.bDontChase, (bool on) =>
		{
			at.bDontChase = on;
		});
		toggleFollowDist.SetToggle(EClass.game.config.tactics.allyKeepDistance, (bool on) =>
		{
			EClass.game.config.tactics.allyKeepDistance = on;
		});
		toggleDontWander.SetToggle(EClass.game.config.tactics.dontWander, (bool on) =>
		{
			EClass.game.config.tactics.dontWander = on;
		});
		((Component)(object)((Component)this).transform).RebuildLayout(recursive: true);
		((Component)(object)((Component)this).transform).RebuildLayoutTo<Layer>();
	}
}
