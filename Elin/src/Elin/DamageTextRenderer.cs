using UnityEngine;

public class DamageTextRenderer : EClass
{
	public Card lastTarget;

	public Card lastAttacker;

	public Element lastElement = Element.Void;

	public int sum;

	public int num;

	public void Add(Card target, Card attacker, int dmg, Element e = null)
	{
		if (e == null)
		{
			e = Element.Void;
		}
		if (lastTarget != target || lastAttacker != attacker || lastElement.id != e.id)
		{
			Flush();
			lastTarget = target;
			lastAttacker = attacker;
			lastElement = e;
		}
		sum += dmg;
		num++;
		if (!EClass.core.config.test.stackNumbers)
		{
			Flush();
		}
	}

	public void Flush()
	{
		//IL_002e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0047: Unknown result type (might be due to invalid IL or missing references)
		//IL_004c: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b4: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ba: Unknown result type (might be due to invalid IL or missing references)
		//IL_00bc: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c8: Unknown result type (might be due to invalid IL or missing references)
		//IL_00cf: Unknown result type (might be due to invalid IL or missing references)
		//IL_008c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0091: Unknown result type (might be due to invalid IL or missing references)
		//IL_007b: Unknown result type (might be due to invalid IL or missing references)
		//IL_006a: Unknown result type (might be due to invalid IL or missing references)
		//IL_0163: Unknown result type (might be due to invalid IL or missing references)
		//IL_00fa: Unknown result type (might be due to invalid IL or missing references)
		//IL_0103: Unknown result type (might be due to invalid IL or missing references)
		//IL_010c: Unknown result type (might be due to invalid IL or missing references)
		//IL_011a: Unknown result type (might be due to invalid IL or missing references)
		if (this.num != 0)
		{
			Card card = lastTarget;
			Card card2 = lastAttacker;
			Element element = lastElement;
			Popper popper = EClass.scene.popper.Pop(card.renderer.PositionCenter(), "DamageNum");
			Color c = EClass.Colors.textColors.damage;
			if (card2 != null)
			{
				if (card2.IsPC)
				{
					c = EClass.Colors.textColors.damagePC;
				}
				else
				{
					c = (card2.IsPCFaction ? EClass.Colors.textColors.damagePCParty : EClass.Colors.textColors.damage);
				}
			}
			if (element != Element.Void)
			{
				c = EClass.Colors.elementColors.TryGetValue(element.source.alias);
				float num = (c.r + c.g + c.b) / 3f;
				num = ((num > 0.5f) ? 0f : (0.6f - num));
				c = new Color(c.r + num, c.g + num, c.b + num, 1f);
			}
			popper.SetText((this.num == 1) ? (sum.ToFormat() ?? "") : (sum.ToFormat() + "<size=18> (x" + this.num + ")</size>"), c);
			sum = (this.num = 0);
		}
	}
}
