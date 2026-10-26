using UnityEngine;

public class vfxController : MonoBehaviour
{
	public GameObject[] starFx01Prefabs;

	public GameObject[] starFx02Prefabs;

	public GameObject[] starFx03Prefabs;

	public GameObject[] starFx04Prefabs;

	public GameObject[] starFx05Prefabs;

	public GameObject[] DesStarFxObjs;

	public GameObject[] bgFxPrefabs;

	public int currentStarImage;

	public int currentStarFx;

	public int currentLevel;

	public int currentBgFx;

	private void Start()
	{
		currentStarImage = 0;
		currentStarFx = 0;
		currentLevel = 3;
		currentBgFx = 1;
	}

	public void ChangedStarImage(int i)
	{
		currentStarImage = i;
		PlayStarFX();
	}

	public void ChangedStarFX(int i)
	{
		currentStarFx = i;
		PlayStarFX();
	}

	public void ChangedLevel(int i)
	{
		currentLevel = i;
		PlayStarFX();
	}

	public void ChangedBgFx(int i)
	{
		currentBgFx = i;
		PlayStarFX();
	}

	public void PlayStarFX()
	{
		DesStarFxObjs = GameObject.FindGameObjectsWithTag("Effects");
		GameObject[] desStarFxObjs = DesStarFxObjs;
		for (int i = 0; i < desStarFxObjs.Length; i++)
		{
			Object.Destroy((Object)(object)desStarFxObjs[i].gameObject);
		}
		if (currentBgFx != 0)
		{
			Object.Instantiate<GameObject>(bgFxPrefabs[currentBgFx]);
		}
		switch (currentStarImage)
		{
		case 0:
			Object.Instantiate<GameObject>(starFx01Prefabs[currentStarFx]);
			starFxController.myStarFxController.ea = currentLevel;
			break;
		case 1:
			Object.Instantiate<GameObject>(starFx02Prefabs[currentStarFx]);
			starFxController.myStarFxController.ea = currentLevel;
			break;
		case 2:
			Object.Instantiate<GameObject>(starFx03Prefabs[currentStarFx]);
			starFxController.myStarFxController.ea = currentLevel;
			break;
		case 3:
			Object.Instantiate<GameObject>(starFx04Prefabs[currentStarFx]);
			starFxController.myStarFxController.ea = currentLevel;
			break;
		case 4:
			Object.Instantiate<GameObject>(starFx05Prefabs[currentStarFx]);
			starFxController.myStarFxController.ea = currentLevel;
			break;
		}
	}
}
