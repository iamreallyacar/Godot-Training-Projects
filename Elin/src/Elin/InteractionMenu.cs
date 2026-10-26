using UnityEngine;
using UnityEngine.UI;

public class InteractionMenu : EMono
{
	public LayoutGroup layout;

	public UIButton mold;

	public Vector3 offset;

	public Vector3 modPos;

	public SoundData soundPop;

	private void Awake()
	{
		mold = ((Component)(object)layout).CreateMold<UIButton>((string)null);
	}

	public void Show()
	{
		((Component)(object)layout).RebuildLayout(recursive: true);
		soundPop.Play();
	}

	public UIButton Add()
	{
		return Util.Instantiate<UIButton>(mold, (Component)(object)layout);
	}

	public void Clear()
	{
		((Component)(object)layout).DestroyChildren();
	}
}
