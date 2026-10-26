using UnityEngine.Events;
using UnityEngine.UI;

public class LayerDebug : ELayer
{
	public UIList list;

	public override void OnSwitchContent(Window window)
	{
		list.Clear();
		list.callbacks = new UIList.Callback<CoreDebug.DebugCommand, UIButton>
		{
			onClick = (CoreDebug.DebugCommand a, UIButton b) =>
			{
			},
			onInstantiate = (CoreDebug.DebugCommand a, UIButton b) =>
			{
				//IL_0023: Unknown result type (might be due to invalid IL or missing references)
				//IL_002d: Expected Obj, but got Unknown
				((Text)b.mainText).text = a.name;
				((UnityEvent)((Button)b).onClick).AddListener((UnityAction)a.action.Invoke);
			}
		};
		foreach (CoreDebug.DebugCommand command in ELayer.debug.commands)
		{
			if (command.cat == window.idTab)
			{
				list.Add(command);
			}
		}
		list.Refresh();
	}
}
