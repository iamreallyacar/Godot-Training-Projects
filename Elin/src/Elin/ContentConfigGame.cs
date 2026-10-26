using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class ContentConfigGame : ContentConfig
{
	public UIButton toggleFogBounds;

	public UIButton toggleOffhand;

	public UIButton toggleAntiSpider;

	public UIButton toggleShowInvBG;

	public UIButton toggleConfirmGive;

	public UIButton toggleWarnCrime;

	public UIButton toggleWarnMana;

	public UIButton toggleWarnDisassemble;

	public UIButton toggleHoldMiddle;

	public UIButton toggleHoldDoubleClick;

	public UIButton toggleConfirmExit;

	public UIButton toggleUseAbilityOnHotkey;

	public UIButton toggleHideWeapon;

	public UIButton toggleNetSend;

	public UIButton toggleNet;

	public UIButton toggleAdult;

	public UIButton toggleDisableAutoStairs;

	public UIButton toggleSmoothPick;

	public UIButton toggleMarkStack;

	public UIButton toggleRefIcon;

	public UIButton toggleShippingResult;

	public UIButton toggleShiftToUseNegativeAbility;

	public UIButton toggleAutoBackup;

	public UIButton toggleSortEach;

	public UIButton toggleHighlightEnemy;

	public UISelectableGroup groupBackerFilter;

	public UISelectableGroup groupBorder;

	public UISelectableGroup groupRide;

	public Slider sliderWait;

	public Slider sliderBackupNum;

	public Slider sliderBackupInterval;

	public UIButton toggleWaitOnDebuff;

	public UIButton toggleWaitOnRange;

	public UIButton toggleWaitOnMelee;

	public UIButton toggleTutorial;

	public UIButton toggleAdvanceMenu;

	public UIButton toggleHaltOnSpotEnemy;

	public UIButton toggleHaltOnSpotTrap;

	public override void OnInstantiate()
	{
		toggleDisableAutoStairs.SetToggle(config.game.disableAutoStairs, (bool on) =>
		{
			config.game.disableAutoStairs = on;
		});
		toggleConfirmGive.SetToggle(config.game.confirmGive, (bool on) =>
		{
			config.game.confirmGive = on;
		});
		toggleWarnCrime.SetToggle(config.game.warnCrime, (bool on) =>
		{
			config.game.warnCrime = on;
		});
		toggleWarnMana.SetToggle(config.game.warnMana, (bool on) =>
		{
			config.game.warnMana = on;
		});
		toggleWarnDisassemble.SetToggle(config.game.warnDisassemble, (bool on) =>
		{
			config.game.warnDisassemble = on;
		});
		toggleFogBounds.SetToggle(config.game.dontRenderOutsideMap, (bool on) =>
		{
			config.game.dontRenderOutsideMap = on;
		});
		toggleShowInvBG.SetToggle(config.game.showInvBG, (bool on) =>
		{
			config.game.showInvBG = on;
		});
		toggleHaltOnSpotEnemy.SetToggle(config.game.haltOnSpotEnemy, (bool on) =>
		{
			config.game.haltOnSpotEnemy = on;
		});
		toggleHaltOnSpotTrap.SetToggle(config.game.haltOnSpotTrap, (bool on) =>
		{
			config.game.haltOnSpotTrap = on;
		});
		toggleHideWeapon.SetToggle(config.game.hideWeapons, (bool on) =>
		{
			config.game.hideWeapons = on;
		});
		toggleSmoothPick.SetToggle(config.game.smoothPick, (bool on) =>
		{
			config.game.smoothPick = on;
		});
		toggleMarkStack.SetToggle(config.game.markStack, (bool on) =>
		{
			config.game.markStack = on;
		});
		toggleWaitOnDebuff.SetToggle(config.game.waitOnDebuff, (bool on) =>
		{
			config.game.waitOnDebuff = on;
		});
		toggleWaitOnRange.SetToggle(config.game.waitOnRange, (bool on) =>
		{
			config.game.waitOnRange = on;
		});
		toggleWaitOnMelee.SetToggle(config.game.waitOnMelee, (bool on) =>
		{
			config.game.waitOnMelee = on;
		});
		toggleTutorial.SetToggle(config.game.tutorial, (bool on) =>
		{
			config.game.tutorial = on;
		});
		toggleShippingResult.SetToggle(config.game.showShippingResult, (bool on) =>
		{
			config.game.showShippingResult = on;
		});
		toggleHighlightEnemy.SetToggle(config.game.highlightEnemy, (bool on) =>
		{
			config.game.highlightEnemy = on;
		});
		toggleAdvanceMenu.SetToggle(config.game.advancedMenu, (bool on) =>
		{
			config.game.advancedMenu = on;
		});
		toggleSortEach.SetToggle(config.game.sortEach, (bool on) =>
		{
			config.game.sortEach = on;
		});
		toggleAntiSpider.SetToggle(config.game.antiSpider, (bool on) =>
		{
			config.game.antiSpider = on;
			if (EClass.core.IsGameStarted)
			{
				foreach (Chara chara in EClass._map.charas)
				{
					chara._CreateRenderer();
				}
				foreach (Thing thing in EClass._map.things)
				{
					thing._CreateRenderer();
				}
			}
		});
		toggleOffhand.SetToggle(config.game.showOffhand, (bool on) =>
		{
			config.game.showOffhand = on;
			EClass.pc.SetTempHand();
		});
		toggleHoldMiddle.SetToggle(config.game.holdMiddleButtonToHold, (bool on) =>
		{
			config.game.holdMiddleButtonToHold = on;
		});
		toggleShiftToUseNegativeAbility.SetToggle(config.game.shiftToUseNegativeAbilityOnSelf, (bool on) =>
		{
			config.game.shiftToUseNegativeAbilityOnSelf = on;
		});
		toggleHoldDoubleClick.SetToggle(config.game.doubleClickToHold, (bool on) =>
		{
			config.game.doubleClickToHold = on;
		});
		toggleConfirmExit.SetToggle(config.game.confirmMapExit, (bool on) =>
		{
			config.game.confirmMapExit = on;
		});
		toggleUseAbilityOnHotkey.SetToggle(config.game.useAbilityOnHotkey, (bool on) =>
		{
			config.game.useAbilityOnHotkey = on;
		});
		toggleNetSend.SetToggle(config.net.sendEvent, (bool on) =>
		{
			config.net.sendEvent = on;
		});
		toggleAdult.SetToggle(config.net.noAdult, (bool on) =>
		{
			config.net.noAdult = on;
		});
		SetSlider(sliderWait, config.game.waiter, (float a) =>
		{
			config.game.waiter = (int)a;
			return Lang.Get("gameWait_duration") + "(" + 25f * a + "%)";
		});
		SetSlider(sliderBackupNum, config.game.numBackup, (float a) =>
		{
			config.game.numBackup = (int)a;
			return "backupNum".lang(a.ToString() ?? "");
		});
		SetSlider(sliderBackupInterval, config.game.backupInterval, (float a) =>
		{
			config.game.backupInterval = (int)a;
			return "backupInterval".lang((a * 30f).ToString() ?? "");
		});
		toggleAutoBackup.SetToggle(config.game.autoBackup, (bool on) =>
		{
			config.game.autoBackup = on;
			((Component)(object)sliderBackupInterval).SetActive(on);
		});
		((Component)(object)sliderBackupInterval).SetActive(config.game.autoBackup);
		SetGroup(groupRide, config.game.showRide, (int a) =>
		{
			config.game.showRide = a;
			config.Apply();
		});
		SetGroup(groupBackerFilter, config.backer.filter, (int a) =>
		{
			config.backer.filter = a;
			config.Apply();
		});
		SetGroup(groupBorder, config.game.showBorder, (int a) =>
		{
			config.game.showBorder = a;
			config.Apply();
		});
	}

	public void SetGroup(UISelectableGroup group, int value, UnityAction<int> action)
	{
		group.Init(value, action);
	}
}
