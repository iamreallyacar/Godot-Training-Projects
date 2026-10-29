using UnityEngine;

public class ModMinigame<T> : MiniGame where T : Component
{
	public T game;

	public void Load()
	{
		Debug.Log((object)path);
		if (!Object.op_Implicit((Object)(object)game))
		{
			asset = AssetBundle.LoadFromFile(path + "/Asset_" + id + "/asset");
			Object val = asset.LoadAsset(id);
			Debug.Log((object)val);
			Object val2 = Object.Instantiate(val);
			go = (GameObject)(object)((val2 is GameObject) ? val2 : null);
			Debug.Log((object)go);
			game = go.GetComponentInChildren<T>();
		}
		SetAudioMixer(go);
		Debug.Log((object)game);
	}

	public void Kill()
	{
		Object.Destroy((Object)(object)go);
		game = default;
		if (Object.op_Implicit((Object)(object)asset))
		{
			asset.Unload(true);
		}
	}
}
