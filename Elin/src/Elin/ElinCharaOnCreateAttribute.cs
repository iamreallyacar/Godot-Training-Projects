using System;
using System.Reflection;

[AttributeUsage(AttributeTargets.Method)]
public sealed class ElinCharaOnCreateAttribute : ElinEventBaseAttribute
{
	public override void Register(MethodInfo method)
	{
		Action<Chara> handler = MethodExtension.CreateDelegate<Action<Chara>>(method);
		BaseModManager.SubscribeEvent("elin.chara_created", handler);
	}
}
