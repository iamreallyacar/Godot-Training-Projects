using System;
using System.Collections.Generic;
using System.Linq;
using UnityEngine;
using UnityEngine.UI;

public class Thing : Card
{
	public const int MaxFurnitureEnc = 12;

	public SourceThing.Row source;

	public int stackOrder;

	public string tempName;

	public bool isEquipped => c_equippedSlot != 0;

	public bool IsMeleeWithAmmo
	{
		get
		{
			if (trait is TraitToolRange)
			{
				return isEquipped;
			}
			return false;
		}
	}

	public int range => source.range;

	public int Penetration
	{
		get
		{
			if (source.substats.Length == 0)
			{
				return 0;
			}
			return source.substats[0];
		}
	}

	public override bool isThing => true;

	public override CardRow sourceCard => source;

	public override SourcePref Pref
	{
		get
		{
			SourcePref pref = trait.GetPref();
			if (pref != null)
			{
				return pref;
			}
			CardRow cardRow = ((source.origin != null && !source.pref.UsePref) ? source.origin : source);
			return cardRow.replacer.data?.pref ?? cardRow.pref;
		}
	}

	public override int SelfWeight
	{
		get
		{
			if (!IsUnique)
			{
				return (int)((long)(isWeightChanged ? c_weight : source.weight) * (long)material.weight / 100);
			}
			if (!isWeightChanged)
			{
				return source.weight;
			}
			return c_weight;
		}
	}

	public override int[] Tiles => TileRow._tiles;

	public override RenderRow TileRow
	{
		get
		{
			if (trait is TraitFakeTile)
			{
				if (trait is TraitFakeBlock)
				{
					return EClass.sources.blocks[refVal];
				}
				return EClass.sources.objs[refVal];
			}
			return base.TileRow;
		}
	}

	public bool CanSearchContents
	{
		get
		{
			if (IsContainer && c_lockLv == 0 && !isNPCProperty)
			{
				return trait.CanSearchContent;
			}
			return false;
		}
	}

	public bool IsSharedContainer
	{
		get
		{
			if (IsContainer && c_lockLv == 0 && !isNPCProperty)
			{
				Window.SaveData obj = GetObj<Window.SaveData>(2);
				if (obj == null)
				{
					return false;
				}
				return obj.sharedType == ContainerSharedType.Shared;
			}
			return false;
		}
	}

	public bool CanAutoFire(Chara c, Card tg, bool reloading = false)
	{
		if (GetRootCard() != c)
		{
			return false;
		}
		if (HasTag(CTAG.throwWeapon))
		{
			return true;
		}
		if (!trait.CanAutofire)
		{
			return false;
		}
		if (trait is TraitToolRange)
		{
			if ((c.IsPCFaction && c.body.IsTooHeavyToEquip(this)) | reloading)
			{
				return false;
			}
		}
		else if (trait is TraitAbility && c.IsPC)
		{
			Act act = (trait as TraitAbility).act;
			Element element = c.elements.GetElement(act.id);
			if (act is Spell && (element == null || (element.vPotential == 0 && !EClass.pc.ability.Has(element.id))))
			{
				return false;
			}
		}
		return true;
	}

	public int GetEfficiency()
	{
		return 50 + LV * 10 + encLV * 10 + (int)rarity * 10 + (int)blessedState * 10;
	}

	public override void SetSource()
	{
		source = EClass.sources.things.map.TryGetValue(id);
		if (source != null && source.isOrigin)
		{
			source = EClass.sources.cards.firstVariations[id] as SourceThing.Row;
			id = source.id;
		}
		if (source == null)
		{
			Debug.LogWarning((object)("Thing " + id + " not found"));
			id = "ash3";
			source = EClass.sources.things.map[id];
		}
	}

	public override void OnCreate(int genLv)
	{
		if (bp.blesstedState.HasValue)
		{
			SetBlessedState(bp.blesstedState.GetValueOrDefault());
		}
		else if (category.ignoreBless == 0 && bp.rarity == Rarity.Random && rarity != Rarity.Artifact)
		{
			if (EClass.rnd(25) == 0)
			{
				SetBlessedState(BlessedState.Blessed);
			}
			else if (EClass.rnd(25) == 0)
			{
				SetBlessedState(BlessedState.Cursed);
			}
			else if (EClass.rnd(50) == 0 && category.slot != 0)
			{
				SetBlessedState(BlessedState.Doomed);
			}
		}
		if (!EClass.debug.autoIdentify && (!source.unknown_JP.IsEmpty() || (category.slot != 0 && rarity >= Rarity.Superior)))
		{
			c_IDTState = 5;
		}
		string text = id;
		if (text == "bill_tax" || text == "bill")
		{
			c_bill = 100 + EClass.rnd(100);
		}
		if (category.slot != 0)
		{
			int num = 0;
			if (rarity == Rarity.Superior)
			{
				num = EClass.rnd(3);
			}
			else if (rarity == Rarity.Legendary)
			{
				num = EClass.rnd(4) + 2;
			}
			else if (rarity == Rarity.Mythical)
			{
				num = EClass.rnd(3) + 5;
			}
			else if (rarity >= Rarity.Artifact)
			{
				num = EClass.rnd(2) + 1;
			}
			if (num > 0 && !HasTag(CTAG.godArtifact) && !HasTag(CTAG.noRandomEnc))
			{
				for (int i = 0; i < num; i++)
				{
					AddEnchant(genLv);
				}
			}
		}
		if (IsRangedWeapon && !IsMeleeWithAmmo)
		{
			if (HasTag(CTAG.godArtifact))
			{
				AddSocket();
				AddSocket();
			}
			else
			{
				int num2 = 1;
				int num3 = ((EClass.rnd(10) == 0) ? 1 : 0);
				if (rarity == Rarity.Superior)
				{
					num2 = 2 + num3;
				}
				else if (rarity == Rarity.Legendary)
				{
					num2 = EClass.rnd(2) + 3 + num3;
				}
				else if (rarity == Rarity.Mythical)
				{
					num2 = EClass.rnd(2) + 4 + num3;
				}
				else if (rarity >= Rarity.Artifact)
				{
					num2 = EClass.rnd(2) + 1;
				}
				if (id == "bow_vindale")
				{
					num2 = 4;
				}
				if (num2 > 0)
				{
					for (int j = 0; j < num2; j++)
					{
						AddSocket();
					}
					if (!bp.isCraft)
					{
						for (int k = 0; k < EClass.rnd(num2 + 1); k++)
						{
							Tuple<SourceElement.Row, int> enchant = GetEnchant(genLv, (SourceElement.Row r) => r.tag.Contains("modRanged"), neg: false);
							if (enchant != null && InvOwnerMod.IsValidRangedMod(this, enchant.Item1))
							{
								ApplySocket(enchant.Item1.id, enchant.Item2);
							}
						}
					}
				}
			}
		}
		if (id == "shield_flower")
		{
			SourceElement.Row randomElement = Element.GetRandomElement(genLv);
			elements.SetBase(randomElement.alias.Replace("ele", "miasma_"), 20);
		}
		if ((bp.rarity != Rarity.Normal || bp.qualityBonus != 0) && rarity < Rarity.Artifact && category.tag.Contains("enc"))
		{
			int num4 = 0;
			if (EClass.rnd(6) == 0)
			{
				if (bp.qualityBonus == 0)
				{
					num4 = EClass.rnd(EClass.rnd(14) + 1);
					if (num4 == 1 && EClass.rnd(3) != 0)
					{
						num4 = 0;
					}
					if (num4 > 0)
					{
						num4 += EClass.rnd(Guild.Thief.FurnitureBonus());
					}
				}
				else if (bp.qualityBonus < 0)
				{
					if (EClass.rnd(3) == 0)
					{
						num4 = 1;
					}
				}
				else if (bp.qualityBonus >= 10)
				{
					num4 = Mathf.Min(bp.qualityBonus / 10 + 2, 8) + EClass.rnd(EClass.rnd(5) + 1);
				}
			}
			if (num4 > 0)
			{
				if (num4 > 12)
				{
					num4 = 12;
				}
				SetEncLv(num4);
			}
		}
		if (HasTag(CTAG.randomSkin))
		{
			idSkin = EClass.rnd(source.skins.Length + 1);
		}
		if (source.useDyeColor)
		{
			Dye(source.colorType.Split('/')[1]);
		}
	}

	public override void ApplyMaterialElements(bool remove)
	{
		Chara chara = null;
		if (EClass.core.IsGameStarted && isEquipped)
		{
			chara = GetRootCard()?.Chara;
			if (chara != null)
			{
				elements.SetParent();
			}
		}
		elements.ApplyMaterialElementMap(this, remove);
		if (chara != null)
		{
			elements.SetParent(chara);
		}
	}

	public override void ApplyMaterial(bool remove = false)
	{
		if (source.HasTag(CTAG.replica))
		{
			isReplica = true;
		}
		if (remove)
		{
			ApplyMaterialElements(remove: true);
			bool flag = (isFireproof = false);
			isAcidproof = flag;
			return;
		}
		bool pvSet = false;
		bool dmgSet = false;
		bool hitSet = false;
		if (sourceCard.quality == 4)
		{
			if (source.offense.Length != 0)
			{
				c_diceDim = source.offense[1];
			}
			if (source.offense.Length > 2)
			{
				SetBase(66, source.offense[2]);
			}
			if (source.offense.Length > 3)
			{
				SetBase(67, source.offense[3]);
			}
			if (source.defense.Length != 0)
			{
				SetBase(64, source.defense[0]);
			}
			if (source.defense.Length > 1)
			{
				SetBase(65, source.defense[1]);
			}
		}
		else
		{
			int num = 120;
			bool flag3 = !IsAmmo;
			if (rarity <= Rarity.Crude)
			{
				num = 150;
			}
			else if (rarity == Rarity.Superior)
			{
				num = 100;
			}
			else if (rarity >= Rarity.Legendary)
			{
				num = 80;
			}
			if (source.offense.Length != 0)
			{
				c_diceDim = source.offense[1] * material.dice / (num + (flag3 ? EClass.rnd(25) : 0));
			}
			if (source.offense.Length > 2)
			{
				SetBase(66, source.offense[2] * material.atk * 9 / (num - (flag3 ? EClass.rnd(30) : 0)));
			}
			if (source.offense.Length > 3)
			{
				SetBase(67, source.offense[3] * material.dmg * 5 / (num - (flag3 ? EClass.rnd(30) : 0)));
			}
			if (source.defense.Length != 0)
			{
				SetBase(64, source.defense[0] * material.dv * 7 / (num - (flag3 ? EClass.rnd(30) : 0)));
			}
			if (source.defense.Length > 1)
			{
				SetBase(65, source.defense[1] * material.pv * 9 / (num - (flag3 ? EClass.rnd(30) : 0)));
			}
		}
		if (isReplica)
		{
			if (source.offense.Length != 0)
			{
				c_diceDim = Mathf.Max(source.offense[1] / 3, 1);
			}
			if (source.offense.Length > 2)
			{
				SetBase(66, source.offense[2] / 3);
			}
			if (source.offense.Length > 3)
			{
				SetBase(67, source.offense[3] / 3);
			}
			if (source.defense.Length != 0)
			{
				SetBase(64, source.defense[0] / 3);
			}
			if (source.defense.Length > 1)
			{
				SetBase(65, source.defense[1] / 3);
			}
		}
		if (IsEquipmentOrRangedOrAmmo)
		{
			if (IsWeapon || IsAmmo)
			{
				if (dmgSet)
				{
					elements.ModBase(67, encLV + ((blessedState == BlessedState.Blessed) ? 1 : 0));
				}
			}
			else if (pvSet)
			{
				elements.ModBase(65, (encLV + ((blessedState == BlessedState.Blessed) ? 1 : 0)) * 2);
			}
		}
		if (sockets != null)
		{
			for (int i = 0; i < sockets.Count; i++)
			{
				int num2 = sockets[i];
				int num3 = num2 / 1000;
				if ((num3 == 67) & dmgSet)
				{
					elements.ModBase(67, num2 % 1000);
				}
				if ((num3 == 66) & hitSet)
				{
					elements.ModBase(66, num2 % 1000);
				}
				if ((num3 == 65) & pvSet)
				{
					elements.ModBase(65, num2 % 1000);
				}
			}
		}
		if (material == null || material.elements == null)
		{
			Debug.Log((object)(idMaterial + "/" + material?.name + "/" + material?.elements));
		}
		ApplyMaterialElements(remove: false);
		string[] bits = material.bits;
		foreach (string text in bits)
		{
			if (!(text == "fire"))
			{
				if (text == "acid")
				{
					isAcidproof = true;
				}
			}
			else
			{
				isFireproof = true;
			}
		}
		if (rarity >= Rarity.Artifact)
		{
			bool flag = (isFireproof = true);
			isAcidproof = flag;
		}
		_colorInt = 0;
		void SetBase(int ele, int a)
		{
			elements.SetBase(ele, a);
			if (ele == 67)
			{
				dmgSet = true;
			}
			if (ele == 65)
			{
				pvSet = true;
			}
			if (ele == 66)
			{
				hitSet = true;
			}
		}
	}

	public override string GetName(NameStyle style, int _num = -1)
	{
		int num = ((_num == -1) ? Num : _num);
		string text = "";
		string text2 = "";
		string text3 = "";
		string text4 = "";
		string sig = "";
		string text5 = "";
		string text6 = source.GetText("unit");
		ArticleStyle style2 = ((style == NameStyle.FullNoArticle) ? ArticleStyle.None : ArticleStyle.Default);
		bool num2 = IsIdentified || source.unknown.IsEmpty();
		bool isEquipmentOrRangedOrAmmo = IsEquipmentOrRangedOrAmmo;
		bool flag = Lang.setting.nameStyle == 0;
		if (num2)
		{
			if (c_idRefCard.IsEmpty() && !c_altName.IsEmpty())
			{
				text = c_altName;
			}
			else
			{
				string[] array = trait.GetName().Split(',');
				text = array[0];
				if (array.Length > 1)
				{
					text6 = array[1];
				}
			}
			if (text.IsEmpty())
			{
				text = id;
			}
			if (isEquipmentOrRangedOrAmmo && IsIdentified && rarity >= Rarity.Legendary)
			{
				if (rarity != Rarity.Artifact && !material.GetTextArray("altName").IsEmpty())
				{
					text = material.GetTextArray("altName")[0] + Lang.space + text;
				}
				goto IL_0215;
			}
			if (source.naming == "m" || (source.naming == "ms" && material != source.DefaultMaterial))
			{
				if (isEquipmentOrRangedOrAmmo)
				{
					string[] textArray = material.GetTextArray("altName");
					if (textArray != null && textArray.Length >= 2)
					{
						text = material.GetTextArray("altName")[1] + Lang.space + text;
						goto IL_01f2;
					}
				}
				text = "_of2".lang(material.GetName(), text);
			}
			goto IL_01f2;
		}
		text = "unknown";
		string idUnknown = source.GetText("unknown");
		if (idUnknown.StartsWith("#"))
		{
			Rand.UseSeed(EClass.game.seed + (trait.CanStack ? sourceCard._index : uid) + refVal, () =>
			{
				idUnknown = Lang.GetList(idUnknown.Remove(0, 1)).RandomItem();
			});
		}
		text = idUnknown;
		goto IL_0499;
		IL_0499:
		if (GetBool(125))
		{
			text = "_halfeaten".lang(text);
		}
		if (c_bill != 0)
		{
			text = "_of".lang(Lang._currency(c_bill, showUnit: true, 0), text);
		}
		trait.SetName(ref text);
		if (tier > 0)
		{
			text = Lang.GetList((category.id == "fish") ? "quality_fish" : "quality_general")[Mathf.Clamp(tier, 0, 3)] + text;
		}
		switch (style)
		{
		case NameStyle.Simple:
			return text;
		case NameStyle.Ref:
			return text;
		default:
		{
			if (!c_refText.IsEmpty())
			{
				text = "_named".lang(c_refText, text);
			}
			if (IsIdentified)
			{
				int hIT = HIT;
				int dMG = DMG;
				if ((IsMeleeWeapon || IsRangedWeapon || IsAmmo || hIT != 0 || dMG != 0) && source.offense.Length != 0)
				{
					string text7 = "";
					if (source.offense[0] != 0)
					{
						text7 = text7 + source.offense[0] + "d" + c_diceDim;
					}
					if (dMG != 0)
					{
						text7 += ((IsMeleeWeapon || IsRangedWeapon || IsAmmo) ? dMG.ToText() : (dMG.ToString() ?? ""));
					}
					if (hIT != 0)
					{
						text7 = text7 + ((dMG != 0 || source.offense[0] != 0) ? ", " : "") + hIT;
					}
					text2 = text2 + " (" + text7.IsEmpty(" - ") + ")";
				}
				int dV = DV;
				int pV = PV;
				if (dV != 0 || pV != 0)
				{
					text2 += " [";
					text2 = text2 + dV + ", " + pV;
					text2 += "]";
				}
				if (trait.HasCharges && trait.ShowCharges)
				{
					text2 = text2 + " " + "itemCharges".lang(c_charges.ToString() ?? "");
				}
			}
			else if (c_IDTState == 3 || c_IDTState == 1)
			{
				text2 = Lang.space + "(" + TextRarity.ToTitleCase() + ")";
			}
			if (IsDecayed)
			{
				text = "rotten".lang() + text;
			}
			else if (IsRotting)
			{
				text = "rotting".lang() + text;
			}
			if (IsIdentified)
			{
				if (blessedState != BlessedState.Normal)
				{
					text4 = ("bs" + blessedState).lang();
				}
				switch (rarity)
				{
				case Rarity.Artifact:
					style2 = ArticleStyle.None;
					text3 = "★";
					text = (isEquipmentOrRangedOrAmmo ? text.Bracket(3) : text);
					break;
				case Rarity.Legendary:
				case Rarity.Mythical:
					style2 = ArticleStyle.The;
					text3 = "☆";
					if (isEquipmentOrRangedOrAmmo)
					{
						Rand.UseSeed(uid + EClass.game.seed, () =>
						{
							sig = AliasGen.GetRandomAlias(true).Bracket((rarity == Rarity.Mythical) ? 3 : 2);
						});
						sig = Lang.space + sig;
					}
					break;
				}
			}
			if (encLV != 0)
			{
				if (category.tag.Contains("enc"))
				{
					if (c_altName.IsEmpty())
					{
						string[] list = Lang.GetList("quality_furniture");
						text = "_qualityFurniture".lang(list[Mathf.Clamp(encLV - 1, 0, list.Length - 1)], text);
					}
				}
				else
				{
					sig = sig + Lang.space + ((encLV > 0) ? ("+" + encLV) : (encLV.ToString() ?? ""));
				}
			}
			if (c_lockLv != 0 && c_revealLock)
			{
				sig = sig + Lang.space + "+" + c_lockLv;
			}
			if (isLostProperty)
			{
				text = "_lostproperty".lang(text);
			}
			if (trait is TraitEquipItem && EClass.player.eqBait == this && EClass.player.eqBait.GetRootCard() == EClass.pc)
			{
				text5 += "equippedItem".lang();
			}
			if (!c_note.IsEmpty() && (!isBackerContent || EClass.core.config.backer.Show(c_note)))
			{
				string text8 = c_note;
				if (text8.StartsWith('@'))
				{
					text8 = Lang.Note.map.TryGetValue(text8.TrimStart('@'))?.GetText("text") ?? c_note;
				}
				string text9 = (category.IsChildOf("book") ? "_written" : "_engraved");
				if (id == "grave_dagger1" || id == "grave_dagger2")
				{
					text9 = "_daggerGrave";
				}
				text = ((!text8.Contains("_bracketLeft".lang())) ? text9.lang(text8, text) : (text9 + "Alt").lang(text8, text));
			}
			if (flag)
			{
				text = ((num <= 1) ? (text4 + text) : "_unit".lang(num.ToFormat() ?? "", text4 + text, text6));
			}
			else if (trait is TraitAbility)
			{
				text = text.ToTitleCase(wholeText: true);
			}
			else
			{
				text = ((!text6.IsEmpty() && (IsIdentified || source.unknown.IsEmpty())) ? "_unit".lang((num == 1) ? "" : (num.ToFormat() ?? ""), text, (text4 + text6).AddArticle(num, style2, source.unit)) : (text4 + text).AddArticle(num, style2, source.name));
			}
			if (rarity >= Rarity.Legendary)
			{
				text = text.ToTitleCase(wholeText: true);
			}
			string text10;
			if (isSale && things.Count > 0)
			{
				text10 = "forSale2".lang();
			}
			else
			{
				text10 = ((isSale || (parentThing != null && parentThing.isSale && TraitSalesTag.CanTagSale(this, insideContainer: true))) ? "forSale".lang(Lang._currency(GetPrice(CurrencyType.Money, sell: true, PriceType.PlayerShop), "money")) : "");
			}
			if (trait is TraitSalesTag && isOn && !GetStr(11).IsEmpty())
			{
				text10 += "soldOut".lang(EClass.sources.categories.map[GetStr(11)].GetName());
			}
			if (GetInt(101) != 0)
			{
				text5 = "_limitedStock".lang(text5);
			}
			return text5 + text3 + text + sig + text2 + text10;
		}
		}
		IL_01f2:
		if (source.naming == "ma")
		{
			text = material.GetName();
		}
		goto IL_0215;
		IL_0215:
		if (!c_idRefCard.IsEmpty() && trait.RefCardName != RefCardName.None)
		{
			string text11 = c_altName.IsEmpty(refCard.GetName());
			if (!c_idRefCard2.IsEmpty())
			{
				text11 = "_and".lang(text11, c_altName2.IsEmpty(refCard2.GetName()));
			}
			if (!(text11 == "*r"))
			{
				if (source.name2.IsEmpty())
				{
					if (source.naming.Contains("last"))
					{
						text = text + Lang.space + text11;
					}
					else if (source.naming.Contains("first"))
					{
						text = text11 + Lang.space + text;
					}
					else
					{
						text = ((!source.naming.Contains("of")) ? (text6.IsEmpty() ? "_of3" : "_of2").lang(text11, text) : "_of".lang(text11, text));
					}
				}
				else
				{
					string text12 = source.GetTextArray("name2")[0].Replace("#1g", EClass.pc.faith.NameShort);
					string str = c_extraNameRef;
					string defaultStr = ((refCard == null) ? text11 : (refCard.isChara ? refCard.GetName() : refCard.GetText()));
					text = text12.Replace("#1b", str.IsEmpty(defaultStr)).Replace("#1", c_extraNameRef.IsEmpty(text11));
				}
			}
			else
			{
				string text13 = refCard.GetText("aka");
				if (!text13.IsEmpty())
				{
					text = "_of".lang(text13, text);
				}
			}
		}
		goto IL_0499;
	}

	public override string GetHoverText()
	{
		string text = "";
		text = text + " <size=14>(" + Lang._weight(ChildrenAndSelfWeight) + ")</size> ";
		if (EClass.debug.showExtra)
		{
			text += Environment.NewLine;
			text = text + "id:" + id + "  tile:" + source.idRenderData + "/" + ((source.tiles.Length != 0) ? ((object)source.tiles[0]) : "-")?.ToString() + " num:" + Num + " lv:" + LV + " enc:" + encLV + " / " + material.alias;
		}
		string hoverText = trait.GetHoverText();
		if (!hoverText.IsEmpty())
		{
			text = text + Environment.NewLine + hoverText;
		}
		return base.GetHoverText() + text;
	}

	public override string GetExtraName()
	{
		string text = "";
		if (trait.ShowChildrenNumber && c_lockLv == 0 && EClass._zone.IsPCFactionOrTent)
		{
			if (things.Count > 0)
			{
				text += "childCount".lang(things.Count.ToString() ?? "");
			}
			else if (trait.CanOpenContainer)
			{
				text += "empty".lang();
			}
		}
		if ((trait is TraitRoomPlate || trait is TraitHouseBoard) && pos.IsValid)
		{
			Room room = pos.cell.room;
			if (EClass.debug.enable && room != null && room.data.group != 0)
			{
				text = text + " #" + room.data.group;
			}
		}
		return text;
	}

	public override int GetPrice(CurrencyType currency = CurrencyType.Money, bool sell = false, PriceType priceType = PriceType.Default, Chara c = null)
	{
		int price = base.GetPrice(currency, sell, priceType, c);
		string str = GetStr("price_calc_override");
		if (!str.IsEmpty())
		{
			var anon = new
			{
				@base = price,
				lv = LV,
				rarity = rarityLv
			};
			int result = default;
			if (CalcEvalHelper.TryEvaluateAsCalc(str, ref result, (object)anon))
			{
				return result;
			}
		}
		return price;
	}

	public List<Element> ListLimitedValidTraits(bool limit)
	{
		List<Element> list = new List<Element>();
		if (ShowFoodEnc)
		{
			foreach (Element value in elements.dict.Values)
			{
				if (value.IsFoodTraitMain && value.Value > 0)
				{
					list.Add(value);
				}
			}
			list.Sort((Element a, Element b) => ElementContainer.GetSortVal(b) - ElementContainer.GetSortVal(a));
			if (limit && list.Count > 5)
			{
				int num = list.Count - 5;
				for (int num2 = 0; num2 < num; num2++)
				{
					list.RemoveAt(list.Count - 1);
				}
			}
		}
		return list;
	}

	public List<Element> ListValidTraits(bool isCraft, bool limit)
	{
		List<Element> list = ListLimitedValidTraits(limit);
		bool showFoodEnc = ShowFoodEnc;
		bool flag = EClass.debug.enable || EClass.pc.HasElement(1650);
		if (showFoodEnc)
		{
			foreach (Element value in elements.dict.Values)
			{
				if (value.IsFoodTrait && !list.Contains(value) && (isCraft || flag || value.IsFoodTraitMain) && (!value.IsFoodTraitMain || value.Value < 0))
				{
					list.Add(value);
				}
			}
		}
		foreach (Element value2 in elements.dict.Values)
		{
			if ((isCraft || flag || ((!value2.IsFoodTrait || value2.IsFoodTraitMain) && (!showFoodEnc || !value2.IsTrait || value2.Value >= 0))) && !list.Contains(value2) && (value2.IsTrait || (value2.IsFoodTrait && !value2.IsFoodTraitMain)))
			{
				list.Add(value2);
			}
		}
		return list;
	}

	public override void WriteNote(UINote n, Action<UINote> onWriteNote = null, IInspect.NoteMode mode = IInspect.NoteMode.Default, Recipe recipe = null)
	{
		//IL_01e5: Unknown result type (might be due to invalid IL or missing references)
		if (sourceCard._origin == "dish")
		{
			CheckJustCooked();
		}
		string text = ((trait is TraitLunchLove) ? "_heart".lang().TagColor(FontColor.Bad) : "");
		n.Clear();
		string text2 = "";
		TraitAbility traitAbility = trait as TraitAbility;
		bool showEQStats = IsEquipmentOrRangedOrAmmo;
		bool flag = mode == IInspect.NoteMode.Product;
		bool flag2 = IsIdentified | flag;
		text2 = Name;
		if (rarity == Rarity.Legendary || rarity == Rarity.Mythical)
		{
			string text3;
			if (text2.Contains("『"))
			{
				text3 = "『";
			}
			else
			{
				text3 = (text2.Contains("《") ? "《" : "");
			}
			if (text3 != "")
			{
				string[] array = text2.Split(text3);
				text2 = array[0] + Environment.NewLine + text3 + array[1];
			}
		}
		if (flag)
		{
			if (!(trait is TraitPotionAlchemy))
			{
				text2 = recipe.GetName();
			}
			if (trait.CraftNum > 1)
			{
				text2 = text2 + " x " + trait.CraftNum;
			}
		}
		if (mode != IInspect.NoteMode.Recipe)
		{
			if (trait is TraitAbility)
			{
				EClass.pc.elements.GetOrCreateElement((trait as TraitAbility).act.id).AddHeaderAbility(n);
			}
			else
			{
				UIItem uIItem = n.AddHeaderCard(text2);
				SetImage(uIItem.image2);
				((Component)(object)uIItem.image2).Rect().pivot = new Vector2(0.5f, 0.5f);
				string text4 = Num.ToFormat() ?? "";
				ref float reference = ref 0.01f * (float)ChildrenAndSelfWeight * 0.1f;
				string text5;
				if (ChildrenAndSelfWeight != 0)
				{
					text5 = ((ChildrenAndSelfWeight >= 1000) ? "F1" : "F2");
				}
				else
				{
					text5 = "F0";
				}
				string text6 = reference.ToString(text5) + "s";
				if (things.Count > 0)
				{
					text4 = text4 + " (" + things.Count + ")";
				}
				if (ChildrenAndSelfWeight != SelfWeight)
				{
					text6 = text6 + " (" + (Mathf.Ceil(0.01f * (float)SelfWeight) * 0.1f).ToString("F1") + "s)";
				}
				text2 = "_quantity".lang(text4 ?? "", text6);
				if (EClass.debug.showExtra)
				{
					text2 = text2 + "(" + ChildrenAndSelfWeight + ")";
				}
				if (flag && recipe != null && Object.op_Implicit((Object)(object)LayerCraft.Instance))
				{
					text2 = text2 + "  " + "_recipe_lv".lang(recipe.RecipeLv.ToString() ?? "");
				}
				uIItem.text2.SetText(text2);
				if (showEQStats & flag2)
				{
					text2 = "";
					if (DV != 0 || PV != 0 || HIT != 0 || DMG != 0 || Penetration != 0)
					{
						if (DMG != 0)
						{
							text2 = text2 + "DMG".lang() + ((DMG > 0) ? "+" : "") + DMG + ", ";
						}
						if (HIT != 0)
						{
							text2 = text2 + "HIT".lang() + ((HIT > 0) ? "+" : "") + HIT + ", ";
						}
						if (DV != 0)
						{
							text2 = text2 + "DV".lang() + ((DV > 0) ? "+" : "") + DV + ", ";
						}
						if (PV != 0)
						{
							text2 = text2 + "PV".lang() + ((PV > 0) ? "+" : "") + PV + ", ";
						}
						if (Penetration != 0)
						{
							text2 = text2 + "PEN".lang() + ((Penetration > 0) ? "+" : "") + Penetration + "%, ";
						}
						text2 = text2.TrimEnd(' ').TrimEnd(',');
					}
					if (!text2.IsEmpty())
					{
						n.AddText("NoteText_eqstats", text2);
					}
					if (trait is TraitToolRange traitToolRange)
					{
						n.AddText("NoteText_eqstats", "tip_range".lang(traitToolRange.BestDist.ToString() ?? ""));
					}
				}
				else
				{
					string text7 = "";
					if (EClass.debug.showExtra)
					{
						int totalQuality = GetTotalQuality();
						int totalQuality2 = GetTotalQuality(applyBonus: false);
						text7 = text7 + "Lv. " + LV + " TQ. " + GetTotalQuality() + ((totalQuality == totalQuality2) ? "" : (" (" + totalQuality2 + ")"));
					}
					if (HasElement(10))
					{
						text7 = text7 + (text7.IsEmpty() ? "" : "  ") + "_nutrition".lang(Evalue(10).ToFormat() ?? "");
					}
					if ((category.IsChildOf("throw") || category.IsChildOf("resource") || trait.IsTool) && !(trait is TraitAbility))
					{
						text7 = text7 + (text7.IsEmpty() ? "" : "  ") + "_hardness".lang(material.hardness.ToString() ?? "");
					}
					if (flag && recipe != null && Object.op_Implicit((Object)(object)LayerCraft.Instance))
					{
						text7 = text7 + (text7.IsEmpty() ? "" : "  ") + "_max_quality".lang(recipe.GetQualityBonus().ToString() ?? "");
					}
					if (!text7.IsEmpty())
					{
						n.AddText("NoteText_eqstats", text7);
					}
				}
			}
			string detail = GetDetail();
			if (!detail.IsEmpty())
			{
				LayoutElement component = ((Component)n.AddText("NoteText_flavor", detail)).GetComponent<LayoutElement>();
				if (flag)
				{
					component.preferredWidth = 400f;
				}
				n.Space(8);
			}
		}
		if (trait is TraitBookPlan)
		{
			TraitBookPlan traitBookPlan = trait as TraitBookPlan;
			n.AddText("NoteText_flavor", traitBookPlan.source.GetDetail());
			n.Space(8);
		}
		if (traitAbility != null)
		{
			n.Space(8);
			Act act = traitAbility.CreateAct();
			Element orCreateElement = EClass.pc.elements.GetOrCreateElement(act.source.id);
			orCreateElement._WriteNote(n, EClass.pc.elements, null, isRef: false, addHeader: false);
			orCreateElement._WriteNote(n, EClass.pc, act);
			return;
		}
		if (EClass.debug.showExtra)
		{
			n.AddText("(id:" + id + " tile:" + (source.tiles.IsEmpty() ? "-" : ((object)source.tiles[0]))?.ToString() + ") lv:" + LV + " price:" + GetPrice());
		}
		Card root = GetRootCard();
		if (root != null && root != EClass.pc && root != this && root.ExistsOnMap && !((parent as Thing)?.trait is TraitChestMerchant))
		{
			n.AddText("isChildOf".lang(GetRootCard().Name), FontColor.ItemName);
		}
		if (flag2)
		{
			AddTextWithIcon("isMadeOf".lang(material.GetText(), material.hardness.ToString() ?? ""), EClass.core.refs.icons.enc.mat, FontColor.Default);
		}
		AddText("isCategorized".lang(category.GetText()), FontColor.Default);
		if (category.skill != 0)
		{
			int key = category.skill;
			int key2 = 132;
			if (IsRangedWeapon && !IsMeleeWeapon)
			{
				key2 = 133;
			}
			if (trait is TraitToolRangeCane)
			{
				key2 = 304;
			}
			if (Evalue(482) > 0)
			{
				key = 305;
				key2 = 304;
			}
			AddText("isUseSkill".lang(EClass.sources.elements.map[key].GetName().ToTitleCase(wholeText: true), EClass.sources.elements.map[key2].GetName().ToTitleCase(wholeText: true)), FontColor.Default);
		}
		if (IsContainer)
		{
			AddText("isContainer".lang(things.MaxCapacity.ToString() ?? ""), FontColor.Default);
		}
		if (c_lockLv != 0)
		{
			AddText((c_lockedHard ? "isLockedHard" : "isLocked").lang(c_lockLv.ToString() ?? ""), FontColor.Warning);
		}
		if (isCrafted && recipe == null)
		{
			AddText("isCrafted".lang(), FontColor.Default);
		}
		if (trait.Decay > 0)
		{
			string text8 = "";
			if (IsDecayed)
			{
				text8 = "isRotten";
			}
			else if (IsRotting)
			{
				text8 = "isRotting";
			}
			else
			{
				text8 = ((!IsFresn) ? "isNotFresh" : "isFresh");
			}
			AddText(text8.lang(), FontColor.Default);
		}
		if (isDyed)
		{
			AddText("isDyed".lang(DyeMat.GetName() ?? ""), FontColor.Default);
		}
		if (IsEquipment)
		{
			text2 = "isEquipable".lang(Element.Get(category.slot).GetText());
			AddText(text2, FontColor.Default);
		}
		if (isFireproof)
		{
			AddText("isFreproof", FontColor.Default);
		}
		if (isAcidproof)
		{
			AddText("isAcidproof", FontColor.Default);
		}
		if (trait.OriginalElectricity > 0)
		{
			AddText("isGenerateElectricity".lang(trait.OriginalElectricity.ToString() ?? ""), FontColor.Default);
		}
		if (trait.OriginalElectricity < 0)
		{
			AddText("isConsumeElectricity".lang(Mathf.Abs(trait.OriginalElectricity).ToString() ?? ""), FontColor.Default);
		}
		if (IsUnique)
		{
			AddText("isPrecious", FontColor.Default);
		}
		if (isCopy)
		{
			AddText("isCopy", FontColor.Default);
		}
		if (flag && HasTag(CTAG.noMix))
		{
			AddText("isNoMix", FontColor.Default);
		}
		if (!trait.CanBeDestroyed)
		{
			AddText("isIndestructable", FontColor.Default);
		}
		if (GetInt(107) > 0)
		{
			AddText("isLicked", FontColor.Great);
		}
		if (HasRune())
		{
			AddTextWithIcon("isRuneAdded", EClass.core.refs.icons.enc.rune, FontColor.Great);
		}
		if (!c_idDeity.IsEmpty())
		{
			Religion religion = EClass.game.religions.Find(c_idDeity) ?? EClass.game.religions.Eyth;
			AddText("isDeity".lang(religion.Name), FontColor.Myth);
		}
		if (c_uidAttune != 0)
		{
			Chara chara = EClass.game.cards.globalCharas.Find(c_uidAttune);
			AddText("isAttuned".lang((chara == null) ? "???" : chara.NameSimple), FontColor.Ether);
		}
		if (GetBool(128))
		{
			AddText("isPartyFood", FontColor.Ether);
		}
		if (isGifted && GetRoot() != EClass.pc)
		{
			AddText("isGifted", FontColor.Ether);
		}
		if (isNPCProperty)
		{
			AddText("isNPCProperty", FontColor.Ether);
		}
		if (c_priceFix != 0)
		{
			AddText(((c_priceFix > 0) ? "isPriceUp" : "isPriceDown").lang(Mathf.Abs(c_priceFix).ToString() ?? ""), FontColor.Ether);
		}
		if (noSell)
		{
			AddText("isNoSell", FontColor.Ether);
		}
		if (trait.IsOnlyUsableByPc)
		{
			AddText("isOnlyUsableByPC", FontColor.Ether);
		}
		if (isStolen)
		{
			AddText("isStolen", FontColor.Ether);
		}
		if (c_isImportant)
		{
			AddText("isMarkedImportant", FontColor.Ether);
		}
		if (GetInt(25) != 0)
		{
			AddText("isDangerLv".lang((GetInt(25) + 1).ToString() ?? "", (EClass.pc.FameLv + 10).ToString() ?? ""), FontColor.Default);
		}
		FontColor col = FontColor.Util;
		if (trait is TraitToolCrowbar)
		{
			AddText("canPryOpen", col);
		}
		else if (trait is TraitTool && !(trait is TraitToolRange))
		{
			if (HasElement(220))
			{
				AddText("canMine".lang(), col);
			}
			if (HasElement(225))
			{
				AddText("canLumberjack".lang(), col);
				AddText("canLumberjack2".lang(), col);
			}
			if (HasElement(230))
			{
				AddText("canDig", col);
			}
			if (HasElement(286))
			{
				AddText("canFarm", col);
			}
			if (HasElement(245))
			{
				AddText("canFish", col);
			}
			if (HasElement(237))
			{
				AddText("canTame", col);
			}
		}
		if (trait is TraitToolMusic)
		{
			AddText("canPlayMusic".lang(), col);
		}
		if (Lang.Has("hint_" + trait.ToString()))
		{
			AddText("hint_" + trait.ToString(), FontColor.Util);
		}
		if (Lang.Has("hint_" + trait.ToString() + "2"))
		{
			AddText("hint_" + trait.ToString() + "2", FontColor.Util);
		}
		if (HasTag(CTAG.tourism))
		{
			AddText("isTourism", FontColor.Util);
		}
		string langPlaceType = TileType.LangPlaceType;
		if (langPlaceType == "place_Door" || langPlaceType == "place_WallMount")
		{
			AddText(TileType.LangPlaceType + "_hint".lang(), FontColor.Util);
		}
		if (trait.IsHomeItem)
		{
			AddText("isHomeItem".lang(), FontColor.Util);
		}
		if (HasTag(CTAG.throwWeapon))
		{
			AddText("isThrowWeapon", FontColor.Default);
		}
		if (EClass.debug.showExtra && HasTag(CTAG.throwWeaponEnemy))
		{
			AddText("isThrowWeaponEnemy", FontColor.Default);
		}
		if (trait is TraitFoodFishSlice)
		{
			AddText("isNoProcessIng", FontColor.Default);
		}
		if (trait.CanDrink(EClass.pc))
		{
			AddText("isDrinkable", FontColor.Default);
		}
		else if (trait.CanEat(EClass.pc))
		{
			AddText("isEdible", FontColor.Default);
		}
		if (FoodEffect.IsLeftoverable(this))
		{
			AddText("isLeftoverable", FontColor.Default);
		}
		if (HasTag(CTAG.rareResource))
		{
			AddText("isRareResource", FontColor.Great);
		}
		if (trait is TraitBed traitBed)
		{
			AddText("isBed".lang(traitBed.MaxHolders.ToString() ?? ""), FontColor.Default);
		}
		bool showAsEquipment = IsEquipmentOrRangedOrAmmo || IsThrownWeapon || trait is TraitToolMusic;
		bool showTraits = !showAsEquipment || ShowFoodEnc;
		bool infoMode = mode == IInspect.NoteMode.Info;
		List<Element> listTrait = ListValidTraits(isCraft: false, !infoMode);
		List<Element> list = ListValidTraits(isCraft: false, limit: false);
		if (list.Count - listTrait.Count <= 1)
		{
			listTrait = list;
		}
		if (flag2)
		{
			Element element = elements.GetElement(653);
			if (element != null)
			{
				AddText("isAlive".lang(element.vBase.ToString() ?? "", (element.vExp / 10).ToString() ?? "", (element.ExpToNext / 10).ToString() ?? ""), FontColor.Great);
			}
			string[] rangedSubCats = new string[2] { "eleConvert", "eleAttack" };
			elements.AddNote(n, (Element e) =>
			{
				if (!showAsEquipment && !e.HasTag("itemEnc"))
				{
					return false;
				}
				if (trait is TraitToolRange && category.slot == 0 && !(e is Ability) && !rangedSubCats.Contains(e.source.categorySub) && !e.HasTag("modRanged"))
				{
					return false;
				}
				if (e.IsTrait || (showTraits && listTrait.Contains(e)))
				{
					return false;
				}
				if (!e.IsGlobalElement)
				{
					bool flag4 = IsWeapon || IsRangedWeapon || IsAmmo || IsThrownWeapon || trait is TraitToolMusic;
					if (IsEquipment && category.slot != 35 && source.elementMap.ContainsKey(e.id))
					{
						flag4 = true;
					}
					if (e.source.tag.Contains("weaponEnc") && !flag4)
					{
						return false;
					}
					if (e.source.IsWeaponEnc && !(category.IsChildOf("shield") | flag4))
					{
						return false;
					}
				}
				return (!showEQStats || (e.id != 64 && e.id != 65 && e.id != 66 && e.id != 67)) ? true : false;
			}, null, ElementContainer.NoteMode.Default, addRaceFeat: false, (Element e, string s) =>
			{
				if (mode != IInspect.NoteMode.Info)
				{
					return s;
				}
				int num = e.Value;
				if (e.source.IsWeaponEnc && (!e.source.tag.Contains("modRanged") || e.id == 609) && isEquipped && root.isChara)
				{
					int num2 = e.id;
					if (num2 != 482 && (uint)(num2 - 660) > 2u && num2 != 666)
					{
						num = num * (100 + AttackProcess.GetTwoHandEncBonus(root.Chara, this)) / 100;
					}
				}
				string text10 = " (" + e.Value + ((e.Value == num) ? "" : (" → " + num)) + ")";
				string text11 = "_bracketLeft３".lang() + e.Name + "_bracketRight３".lang();
				return s + text10 + " " + text11;
			});
			if (sockets != null)
			{
				foreach (int socket in sockets)
				{
					AddText((socket == 0) ? "emptySocket".lang() : "socket".lang(EClass.sources.elements.map[socket / 1000].GetName(), (socket % 1000).ToString() ?? ""), FontColor.Gray);
				}
			}
		}
		trait.WriteNote(n, flag2);
		if (c_DNA != null)
		{
			bool flag3 = EClass.pc.HasElement(1274) && !Object.op_Implicit((Object)(object)LayerDragGrid.Instance) && category.id != "relic";
			if (c_DNA.cost > 0)
			{
				n.AddText("NoteText_enc", "isCostFeatPoint".lang((flag3 ? (c_DNA.cost * EClass.pc.GeneCostMTP / 100 + " (" + c_DNA.cost + ")") : ((object)c_DNA.cost))?.ToString() ?? ""));
			}
			if (EClass.debug.showExtra)
			{
				n.AddText("NoteText_enc", "duration:" + c_DNA.GetDurationHour());
			}
			c_DNA.WriteNote(n, this, flag3 ? EClass.pc : null);
			if (flag3)
			{
				c_DNA.WriteNoteExtra(n, this, EClass.pc);
			}
		}
		if (flag2)
		{
			if (showTraits)
			{
				elements.AddNote(n, (Element e) => listTrait.Contains(e), null, ElementContainer.NoteMode.BonusTrait, addRaceFeat: false, (Element e, string s) => s + GetTextTrait(e), (UINote uINote, Element e) =>
				{
				});
				if (listTrait.Count != list.Count)
				{
					AddText("traitOther".lang((list.Count - listTrait.Count).ToString() ?? ""), FontColor.Default);
				}
			}
			if (c_mixedFoodData != null)
			{
				n.AddHeader("isMixedFood");
				foreach (string text13 in c_mixedFoodData.texts)
				{
					AddText("_bullet".lang() + text13 + text, FontColor.Default);
				}
			}
		}
		else
		{
			AddText("isUnidentified".lang(), FontColor.Flavor);
			if (c_IDTState == 1)
			{
				AddText("isUnidentified2".lang(), FontColor.Flavor);
			}
		}
		if (mode == IInspect.NoteMode.Product && HasCraftBonusTrait())
		{
			n.AddHeader("HeaderAdditionalTrait", "additional_trait");
			foreach (Element item in ListCraftBonusTraits())
			{
				item.AddEncNote(n, this, ElementContainer.NoteMode.BonusTrait, (Element e, string s) => s + GetTextTrait(e));
			}
		}
		if (EClass.debug.showExtra)
		{
			n.AddText("decay:" + decay);
			n.AddText(isDyed + "/" + id + "/" + refVal + "/" + LV + "/" + trait);
			if (source.origin != null)
			{
				n.AddText(source.origin.id);
			}
		}
		if (id == "statue_weird")
		{
			AddText("weirdStatue", FontColor.Default);
		}
		if (isReplica)
		{
			AddText("isReplica", FontColor.Passive);
		}
		if (flag2 && mode != IInspect.NoteMode.Product)
		{
			Chara chara2 = GetRootCard() as Chara;
			if (parentCard?.trait is TraitChestMerchant)
			{
				chara2 = null;
			}
			if (c_equippedSlot != 0 && category.slot == 35 && chara2 != null)
			{
				AddAttackEvaluation(n, chara2, this);
			}
			if (IsThrownWeapon || IsRangedWeapon || (IsMeleeWeapon && c_equippedSlot == 0))
			{
				n.AddHeader("headerAttackEval");
				AttackProcess.Current.Prepare(chara2 ?? EClass.pc, this, null, null, 0, IsThrownWeapon);
				string text9 = AttackProcess.Current.GetText();
				text9 = text9.TagColor(() => true);
				n.AddText(text9);
			}
		}
		if (ammoData != null)
		{
			n.AddHeader("headerAttackAmmo");
			n.AddText(ammoData.Name);
		}
		onWriteNote?.Invoke(n);
		if (mode == IInspect.NoteMode.Product && IsEquipmentOrRangedOrAmmo)
		{
			AddText("isProductWarning", FontColor.Default);
		}
		if (Object.op_Implicit((Object)(object)LayerDragGrid.Instance))
		{
			LayerDragGrid.Instance.owner.OnWriteNote(this, n);
		}
		if (EClass.debug.showExtra)
		{
			foreach (Element value in elements.dict.Values)
			{
				n.AddText(value.source.alias + "/" + value.Value + "/" + value.vBase + "/" + value.vSource);
			}
		}
		n.Build();
		void AddText(string text10, FontColor color)
		{
			n.AddText("NoteText_enc", text10, color);
		}
		void AddTextWithIcon(string text10, Sprite sprite, FontColor color)
		{
			UIItem uIItem2 = n.AddText("NoteText_enc", text10, color);
			((Component)(object)uIItem2.image1).SetActive(enable: true);
			uIItem2.image1.sprite = sprite;
		}
		string GetTextTrait(Element e)
		{
			string text10 = e.source.GetText("textExtra");
			if (text10.IsEmpty())
			{
				return "";
			}
			if (e.id == 710)
			{
				text10 = text10.Replace("#1", $"{0.1f * (float)(e.Value + 10):F1}");
			}
			string text11 = "";
			if (e.id == 2 && mode == IInspect.NoteMode.Product)
			{
				int num = recipe.GetQualityBonus() / 10;
				if (num >= 0)
				{
					num++;
				}
				text11 = "qualityLimit".lang(num.ToString() ?? "");
			}
			int num2 = e.Value / 10;
			num2 = ((e.Value < 0) ? (num2 - 1) : (num2 + 1));
			string text12 = num2.ToString() ?? "";
			if (EClass.pc.HasElement(1250) && HasElement(710) && e.IsFoodTrait && e.id != 710)
			{
				text12 = (int)((float)num2 * 0.1f * (float)(Evalue(710) + 10)) + " (" + num2 + ")";
			}
			text10 = "Lv." + text12 + text11 + " " + text10;
			if (infoMode && e.IsFoodTraitMain)
			{
				text10 += "traitAdditive".lang();
			}
			return (" <size=12>" + text10 + "</size>").TagColor(FontColor.Passive);
		}
	}

	public static void AddAttackEvaluation(UINote n, Chara chara, Thing current = null)
	{
		n.AddHeader("headerAttackEval");
		int num = 0;
		foreach (BodySlot slot in chara.body.slots)
		{
			if (slot.thing == null || slot.elementId != 35 || slot.thing.source.offense.Length < 2)
			{
				continue;
			}
			AttackProcess.Current.Prepare(chara, slot.thing, null, null, num);
			string text = AttackProcess.Current.GetText();
			if (slot.thing == current)
			{
				text = text.TagColor(() => true);
			}
			n.AddText(text);
			num++;
		}
		AttackProcess.Current.Prepare(chara, null);
		string text2 = AttackProcess.Current.GetText();
		if (num == 0)
		{
			text2 = text2.TagColor(() => true);
		}
		n.AddText(text2);
	}

	public override void SetRenderParam(RenderParam p)
	{
		p.matColor = colorInt;
		p.mat = material;
		if (!renderer.usePass)
		{
			return;
		}
		switch (trait.tileMode)
		{
		case Trait.TileMode.DefaultNoAnime:
			if (source._altTiles.Length != 0 && trait.UseAltTiles)
			{
				p.tile = source._altTiles[dir % source._altTiles.Length] * ((!flipX) ? 1 : (-1));
			}
			else
			{
				p.tile = sourceCard._tiles[dir % sourceCard._tiles.Length] * ((!flipX) ? 1 : (-1));
			}
			break;
		case Trait.TileMode.FakeBlock:
		{
			SourceBlock.Row row2 = EClass.sources.blocks[refVal];
			p.tile = row2._tiles[dir % row2._tiles.Length];
			if (row2.tileType.IsFullBlock)
			{
				p.color += 1572864f;
			}
			break;
		}
		case Trait.TileMode.FakeObj:
		{
			SourceObj.Row row = EClass.sources.objs[refVal];
			p.tile = row._tiles[dir % row._tiles.Length];
			break;
		}
		case Trait.TileMode.SignalAnime:
			if (source._altTiles.Length != 0 && trait.UseAltTiles)
			{
				p.tile = source._altTiles[dir % source._altTiles.Length] * ((!flipX) ? 1 : (-1));
			}
			else
			{
				p.tile = sourceCard._tiles[dir % sourceCard._tiles.Length] * ((!flipX) ? 1 : (-1));
			}
			if (animeCounter > 0f && source.anime.Length != 0)
			{
				animeCounter += Time.deltaTime;
				int num3 = (int)(animeCounter / (0.001f * (float)source.anime[1]));
				if (num3 > ((source.anime.Length > 2) ? source.anime[2] : source.anime[0]))
				{
					animeCounter = 0f;
				}
				else
				{
					p.tile += num3 % source.anime[0] * ((!flipX) ? 1 : (-1));
				}
			}
			break;
		case Trait.TileMode.Illumination:
			if (isOn || isRoofItem)
			{
				int num4 = (int)((float)uid + Time.realtimeSinceStartup * 5f);
				int num5 = (int)(Time.realtimeSinceStartup * 5f);
				p.tile = (sourceCard._tiles[dir % sourceCard._tiles.Length] + num4 % 3 + 1) * ((!flipX) ? 1 : (-1));
				if (num5 % 16 == 0)
				{
					p.color = 5242880f;
				}
				else if (num5 % 11 == 0)
				{
					p.color = 7864320f;
				}
				else
				{
					p.color = 13107200f;
				}
			}
			else
			{
				p.tile = sourceCard._tiles[dir % sourceCard._tiles.Length] * ((!flipX) ? 1 : (-1));
			}
			break;
		case Trait.TileMode.Door:
			if (source._altTiles.Length != 0 && trait.UseAltTiles)
			{
				p.tile = source._altTiles[dir % source._altTiles.Length] * ((!flipX) ? 1 : (-1));
			}
			else
			{
				p.tile = sourceCard._tiles[dir % sourceCard._tiles.Length] * ((!flipX) ? 1 : (-1));
			}
			if (parent is Zone && pos.cell.HasFullBlock)
			{
				p.tile += ((p.tile < 0f) ? (-64) : 64);
			}
			if (trait is TraitDoorSwing traitDoorSwing && traitDoorSwing.IsOpen())
			{
				p.tile += ((!(p.tile < 0f)) ? 1 : (-1));
			}
			break;
		default:
		{
			if (source._altTiles.Length != 0 && trait.UseAltTiles)
			{
				p.tile = source._altTiles[dir % source._altTiles.Length] * ((!flipX) ? 1 : (-1));
			}
			else
			{
				p.tile = sourceCard._tiles[dir % sourceCard._tiles.Length] * ((!flipX) ? 1 : (-1));
			}
			float time = Time.realtimeSinceStartup;
			if (source.animeNoSync)
			{
				Rand.UseSeed(uid, () =>
				{
					time += EClass.rnd(1000);
				});
			}
			if (source.anime.Length == 0 || !trait.IsAnimeOn)
			{
				break;
			}
			if (source.anime.Length > 2)
			{
				int num = (int)(time * 1000f / (float)source.anime[1] % (float)source.anime[2]);
				if (num == source.anime[0] - 1 && source.anime.Length > 3)
				{
					PlaySound("anime_sound" + source.anime[3]);
				}
				if (num < source.anime[0])
				{
					p.tile += num * ((!(p.tile < 0f)) ? 1 : (-1));
				}
			}
			else
			{
				int num2 = (int)(time * 1000f / (float)source.anime[1] % (float)source.anime[0]);
				p.tile += num2 * ((!(p.tile < 0f)) ? 1 : (-1));
			}
			break;
		}
		}
		if (trait.IdSkin != 0 && sourceCard.skins.Length != 0)
		{
			int num6 = sourceCard.skins.TryGet(trait.IdSkin - 1);
			num6 = num6 / 100 * (int)source.renderData.pass.pmesh.tiling.x + num6 % 100;
			p.tile += ((p.tile < 0f) ? (-num6) : num6);
		}
	}

	public override SubPassData GetSubPassData()
	{
		Chara chara = GetRootCard() as Chara;
		if ((!trait.ShowAsTool || (chara == EClass.pc && HotItemHeld.disableTool)) && (chara?.held == this || (!isRoofItem && placeState != PlaceState.installed && renderer.data.subCrate.enable && parent is Zone)))
		{
			if (!renderer.data.subCrate.enable)
			{
				return EClass.setting.pass.subCrate;
			}
			return renderer.data.subCrate;
		}
		return SubPassData.Default;
	}

	public override bool CanStackTo(Thing to)
	{
		if (trait.HasCharges || to.isEquipped || isModified || to.isModified || to.id != id || to.idMaterial != idMaterial || to.refVal != refVal || to.blessedState != blessedState || to.rarityLv != rarityLv || to.tier != tier || to.idSkin != idSkin || to.isGifted != isGifted)
		{
			return false;
		}
		if ((to.isDyed || isDyed) && to.c_dyeMat != c_dyeMat)
		{
			return false;
		}
		if (c_idRefCard != to.c_idRefCard || c_idRefCard2 != to.c_idRefCard2)
		{
			return false;
		}
		if (IsDecayed != to.IsDecayed)
		{
			return false;
		}
		if (!trait.CanStackTo(to))
		{
			return false;
		}
		if (noSell != to.noSell || isCopy != to.isCopy)
		{
			return false;
		}
		if (isStolen != to.isStolen)
		{
			return false;
		}
		if (isCrafted != to.isCrafted)
		{
			return false;
		}
		if ((to.isWeightChanged || isWeightChanged) && to.SelfWeight != SelfWeight)
		{
			return false;
		}
		if (to.c_IDTState != c_IDTState)
		{
			return false;
		}
		if (to.c_priceAdd != c_priceAdd || to.c_priceFix != c_priceFix || to.c_priceCopy != c_priceCopy)
		{
			return false;
		}
		if (to.ChildrenAndSelfWeight + ChildrenAndSelfWeight > 1000000000)
		{
			return false;
		}
		if (trait.IsRequireFuel && c_charges != to.c_charges)
		{
			return false;
		}
		if (c_altName != to.c_altName)
		{
			return false;
		}
		if (Num + to.Num <= 0)
		{
			return false;
		}
		bool flag = false;
		if (to.parent is Card)
		{
			Window.SaveData windowSaveData = (to.parent as Card).GetWindowSaveData();
			if (windowSaveData != null && windowSaveData.compress)
			{
				flag = true;
			}
		}
		if (flag)
		{
			if (encLV != to.encLV && !IsFood)
			{
				return false;
			}
			if (elements.dict.Count() != to.elements.dict.Count())
			{
				return false;
			}
			foreach (Element value in elements.dict.Values)
			{
				Element element = to.elements.GetElement(value.id);
				if (element == null)
				{
					return false;
				}
				if (element.Value != value.Value)
				{
					_ = value.id;
					_ = 770;
				}
			}
			int num = (to.encLV = Mathf.CeilToInt((float)MathEx.ClampToInt(((long)encLV * (long)Num + (long)to.encLV * (long)to.Num) / ((long)Num + (long)to.Num))));
			encLV = num;
			foreach (Element value2 in elements.dict.Values)
			{
				Element element2 = to.elements.GetElement(value2.id);
				value2.vBase = (element2.vBase = MathEx.ClampToInt(((long)value2.vBase * (long)Num + (long)element2.vBase * (long)to.Num) / ((long)Num + (long)to.Num)));
			}
			return true;
		}
		if (encLV != to.encLV)
		{
			return false;
		}
		if (elements.dict.Count() != to.elements.dict.Count())
		{
			return false;
		}
		foreach (Element value3 in elements.dict.Values)
		{
			Element element3 = to.elements.GetElement(value3.id);
			if (element3 == null || value3.vBase / 10 * 10 != element3.vBase / 10 * 10)
			{
				return false;
			}
		}
		return true;
	}

	public void GetIngredients(Recipe.Ingredient ing, List<Thing> list)
	{
		if (ing.CanSetThing(this))
		{
			list.Add(this);
		}
		if (things.Count <= 0 || c_lockLv != 0 || isNPCProperty)
		{
			return;
		}
		foreach (Thing thing in things)
		{
			thing.GetIngredients(ing, list);
		}
	}

	public bool IsValidIngredient(Recipe.Ingredient ing)
	{
		if (isDestroyed)
		{
			return false;
		}
		if (GetRootCard().Dist(EClass.pc) > 1 || !ing.CanSetThing(this))
		{
			return false;
		}
		return true;
	}

	public void GetRecipes(HashSet<Recipe> recipes)
	{
	}

	public void GetDisassembles(List<Thing> list)
	{
	}

	public void Disassemble()
	{
	}

	public void ShowSplitMenu(ButtonGrid button, InvOwner.Transaction trans = null)
	{
		int count = 1;
		UIContextMenu m = EClass.ui.CreateContextMenuInteraction();
		bool buy = trans != null;
		UIButton buttonBuy = null;
		UIItem itemSlider = null;
		itemSlider = ((Component)m.AddSlider("sliderSplitMenu", "adjustmentNum", (float a) => (!EClass.core.IsGameStarted) ? "" : ("/" + Num), count, (float b) =>
		{
			count = (int)b;
			if (trans != null)
			{
				trans.num = count;
			}
			UpdateButton();
		}, 1f, Num, isInt: true, hideOther: false, useInput: true)).GetComponent<UIItem>();
		if (buy)
		{
			buttonBuy = m.AddButton("invBuy", () =>
			{
				Process();
			});
		}
		m.onDestroy = () =>
		{
			if ((!buy || Input.GetKeyDown((KeyCode)13) || Input.GetKeyDown((KeyCode)271)) && !m.wasCanceled)
			{
				Process();
			}
		};
		m.Show();
		if (Object.op_Implicit((Object)(object)buttonBuy))
		{
			((Component)buttonBuy).gameObject.AddComponent<CanvasGroup>();
		}
		UpdateButton();
		void Process()
		{
			if (!EClass.core.IsGameStarted || (Object)(object)button == (Object)null || button.card == null)
			{
				Debug.Log((object)"Split bug1");
			}
			else if (button.card.isDestroyed || button.card.Num < count)
			{
				Debug.Log((object)"Split bug2");
			}
			else if (EClass.pc.isDead)
			{
				Debug.Log((object)"Split bug3");
			}
			else if (count != 0 && !Input.GetMouseButton(1))
			{
				if (trans != null)
				{
					trans.Process(startTransaction: true);
				}
				else
				{
					DragItemCard dragItemCard = new DragItemCard(button);
					if (count != Num)
					{
						Thing thing = button.card.Split(Num - count);
						button.invOwner.Container.AddThing(thing, tryStack: false);
						thing.invX = dragItemCard.from.invX;
						thing.invY = dragItemCard.from.invY;
						thing.posInvX = button.card.Thing.posInvX;
						thing.posInvY = button.card.Thing.posInvY;
					}
					EClass.ui.StartDrag(dragItemCard);
				}
			}
		}
		void UpdateButton()
		{
			((Text)itemSlider.text1).text = GetName(NameStyle.FullNoArticle, 1);
			((Text)itemSlider.text2).text = Lang._weight(SelfWeight * count);
			if (Object.op_Implicit((Object)(object)buttonBuy))
			{
				buttonBuy.mainText.SetText(trans.GetTextDetail());
				((Component)(object)buttonBuy.mainText).RebuildLayoutTo<UIButton>();
				((Selectable)buttonBuy).interactable = trans.IsValid();
				((Component)(object)buttonBuy).RebuildLayout(recursive: true);
				((Component)buttonBuy).gameObject.GetComponent<CanvasGroup>().alpha = (trans.IsValid() ? 1f : 0.9f);
			}
		}
	}

	public void ShowSplitMenu2(ButtonGrid button, string lang, Action<int> onSplit = null)
	{
		int count = 1;
		UIContextMenu m = EClass.ui.CreateContextMenuInteraction();
		UIButton buttonBuy = null;
		UIItem itemSlider = null;
		itemSlider = ((Component)m.AddSlider("sliderSplitMenu", "adjustmentNum", (float a) => (!EClass.core.IsGameStarted) ? "" : ("/" + Num), count, (float b) =>
		{
			count = (int)b;
			UpdateButton();
		}, 1f, Num, isInt: true, hideOther: false, useInput: true)).GetComponent<UIItem>();
		buttonBuy = m.AddButton("invBuy", () =>
		{
			Process();
		});
		m.onDestroy = () =>
		{
			if ((Input.GetKeyDown((KeyCode)13) || Input.GetKeyDown((KeyCode)271)) && !m.wasCanceled)
			{
				Process();
			}
		};
		m.Show();
		if (Object.op_Implicit((Object)(object)buttonBuy))
		{
			((Component)buttonBuy).gameObject.AddComponent<CanvasGroup>();
		}
		UpdateButton();
		void Process()
		{
			if (!EClass.core.IsGameStarted || (Object)(object)button == (Object)null || button.card == null)
			{
				Debug.Log((object)"Split bug1");
			}
			else if (button.card.isDestroyed || button.card.Num < count)
			{
				Debug.Log((object)"Split bug2");
			}
			else if (EClass.pc.isDead)
			{
				Debug.Log((object)"Split bug3");
			}
			else if (count != 0 && !Input.GetMouseButton(1))
			{
				onSplit?.Invoke(count);
			}
		}
		void UpdateButton()
		{
			((Text)itemSlider.text1).text = GetName(NameStyle.FullNoArticle, 1);
			((Text)itemSlider.text2).text = Lang._weight(SelfWeight * count);
			buttonBuy.mainText.SetText(lang.lang(count.ToString() ?? ""));
			((Component)(object)buttonBuy.mainText).RebuildLayoutTo<UIButton>();
			((Selectable)buttonBuy).interactable = true;
			((Component)(object)buttonBuy).RebuildLayout(recursive: true);
		}
	}

	public void DoAct(Act act)
	{
		if (!EClass.pc.HasNoGoal || (act.LocalAct && EClass._zone.IsRegion))
		{
			SE.Beep();
			return;
		}
		EClass.player.hotItemToRestore = EClass.player.currentHotItem;
		if (act.IsAct)
		{
			act.Perform(EClass.pc);
			return;
		}
		AIAct aI = act as AIAct;
		EClass.pc.SetAI(aI);
		ActionMode.Adv.SetTurbo();
	}

	public static Tuple<SourceElement.Row, int> GetEnchant(long lv, Func<SourceElement.Row, bool> func, bool neg)
	{
		List<SourceElement.Row> list = new List<SourceElement.Row>();
		int num = 0;
		long num2 = lv + 5 + EClass.rndSqrt(10);
		foreach (SourceElement.Row row in EClass.sources.elements.rows)
		{
			if ((!neg || !row.tag.Contains("flag")) && func(row) && row.LV < num2)
			{
				list.Add(row);
				num += row.chance;
			}
		}
		if (num == 0)
		{
			return null;
		}
		int num3 = EClass.rnd(num);
		int num4 = 0;
		foreach (SourceElement.Row item in list)
		{
			num4 += item.chance;
			if (num3 < num4)
			{
				string text = EClass.sources.elements.map[item.id].category;
				bool flag = text == "skill" || text == "attribute" || text == "resist";
				float num5 = 3f + Mathf.Min((float)(lv / 10), 15f) + Mathf.Sqrt((float)(lv * item.encFactor / 100));
				int num6 = (item.mtp + EClass.rnd(item.mtp + (int)num5)) / item.mtp * ((!(flag & neg)) ? 1 : (-1));
				if (item.encFactor == 0 && num6 > 25)
				{
					num6 = 25;
				}
				return new Tuple<SourceElement.Row, int>(item, num6);
			}
		}
		return null;
	}

	public void TryLickEnchant(Chara c, bool msg = true, Chara tg = null, BodySlot slot = null)
	{
		//IL_0098: Unknown result type (might be due to invalid IL or missing references)
		//IL_009e: Unknown result type (might be due to invalid IL or missing references)
		//IL_01d4: Unknown result type (might be due to invalid IL or missing references)
		//IL_01da: Unknown result type (might be due to invalid IL or missing references)
		if (!IsEquipment || IsCursed || rarity <= Rarity.Normal || GetInt(107) > 0)
		{
			return;
		}
		SetInt(107, 1);
		if (tg == null)
		{
			Rand.SetSeed(EClass.world.date.day + source._index + c.uid);
			if (msg)
			{
				c.Say("lick", c, this);
				PlaySound("offering");
				PlayEffect("mutation");
			}
			Element element = AddEnchant(LV);
			if (element != null)
			{
				SetInt(107, element.id);
			}
		}
		else
		{
			Rand.SetSeed(uid);
			List<Element> list = new List<Element>();
			foreach (Element value in elements.dict.Values)
			{
				if (value.id != 67 && value.id != 66 && value.id != 64 && value.id != 65)
				{
					list.Add(value);
				}
			}
			if (list.Count > 0)
			{
				Element element2 = list.RandomItem();
				elements.ModBase(element2.id, Mathf.Max(EClass.rnd(Mathf.Abs(element2.vBase / 5)), 1));
				SetInt(107, element2.id);
			}
			if (msg)
			{
				c.Say("lick2", c, tg, slot.name.ToLower());
				tg.PlaySound("offering");
				tg.PlayEffect("mutation");
			}
		}
		Rand.SetSeed();
	}

	public Element AddEnchant(int lv = -1)
	{
		if (IsToolbelt || IsLightsource)
		{
			return null;
		}
		Tuple<SourceElement.Row, int> enchant = GetEnchant(lv, (SourceElement.Row r) => r.IsEncAppliable(category), IsCursed);
		if (enchant == null)
		{
			return null;
		}
		return elements.ModBase(enchant.Item1.id, enchant.Item2);
	}

	public void RemoveEnchant()
	{
	}

	public void Attune(Chara c)
	{
		Msg.Say("attuned", this, c);
		c_uidAttune = c.uid;
	}

	public Thing Identify(bool show = true, IDTSource idtSource = IDTSource.Identify)
	{
		if (IsIdentified)
		{
			return this;
		}
		string @ref = "";
		string text = "";
		if (show)
		{
			@ref = GetName(NameStyle.Full, Num);
		}
		Rarity rarity = idtSource switch
		{
			IDTSource.SkillHigh => Rarity.Legendary, 
			IDTSource.Skill => Rarity.Superior, 
			_ => Rarity.Normal, 
		};
		if (rarity != Rarity.Normal && ((IsEquipmentOrRangedOrAmmo && base.rarity >= rarity) || base.rarity >= Rarity.Mythical))
		{
			c_IDTState = 3;
		}
		else if (base.rarity >= Rarity.Mythical && idtSource != IDTSource.SuperiorIdentify)
		{
			c_IDTState = 1;
		}
		else
		{
			c_IDTState = 0;
		}
		if (show)
		{
			text = GetName(NameStyle.Full, Num);
			if (c_IDTState == 0)
			{
				Msg.Say("identified", @ref, text);
			}
			else
			{
				Msg.Say((idtSource == IDTSource.Skill) ? "identified3" : "identified2", @ref, text, TextRarity);
			}
		}
		if (IsIdentified)
		{
			GetRootCard()?.TryStack(this);
		}
		LayerInventory.SetDirty(this);
		return this;
	}

	public override bool MatchEncSearch(string s)
	{
		if (trait is TraitGene)
		{
			DNA dNA = c_DNA;
			if (dNA == null || dNA.type == DNA.Type.Brain || dNA.type == DNA.Type.Inferior)
			{
				return false;
			}
			for (int i = 0; i < dNA.vals.Count; i += 2)
			{
				SourceElement.Row row = EClass.sources.elements.map.TryGetValue(dNA.vals[i]);
				if (row.name.ToLower().Contains(s))
				{
					return true;
				}
				if (row.GetName().ToLower().Contains(s))
				{
					return true;
				}
			}
		}
		else
		{
			if (!IsIdentified)
			{
				return false;
			}
			foreach (Element value in elements.dict.Values)
			{
				if (value.Value != 0)
				{
					if (value.source.name.ToLower().Contains(s))
					{
						return true;
					}
					if (value.source.GetName().ToLower().Contains(s))
					{
						return true;
					}
				}
			}
		}
		return false;
	}
}
public static class THING
{
	public const string potionCureCorruption = "1165";
}
