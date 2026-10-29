using System;
using System.Reflection;

public sealed class ElinPreLoadAttribute : ElinGameIOEventAttribute
{
	public override void Register(MethodInfo method)
	{
		Action<GameIOContext> handler = MethodExtension.CreateDelegate<Action<GameIOContext>>(method);
		BaseModManager.SubscribeEvent("elin.game.pre_load", handler);
	}
}
