using System;
using System.Reflection;

public sealed class ElinPreSaveAttribute : ElinGameIOEventAttribute
{
	public override void Register(MethodInfo method)
	{
		Action<GameIOContext> handler = MethodExtension.CreateDelegate<Action<GameIOContext>>(method);
		BaseModManager.SubscribeEvent("elin.game.pre_save", handler);
	}
}
