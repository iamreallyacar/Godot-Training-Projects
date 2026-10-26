using System.Collections.Generic;
using System.IO;
using System.Linq;
using UnityEngine;
using UnityEngine.UI;

public class ContentGallery : EContent
{
	public class Page : UIBook.Page
	{
		public class Item
		{
			public int id;
		}

		public List<string> ids = new List<string>();

		public override void BuildNote(UINote n, string idTopic)
		{
			//IL_0117: Unknown result type (might be due to invalid IL or missing references)
			//IL_0126: Unknown result type (might be due to invalid IL or missing references)
			foreach (string id in ids)
			{
				int idx = id.ToInt();
				string path = GalleryFlattenAndRename.root + "/" + EClass.core.refs.dictSketches2[idx];
				if (!File.Exists(path))
				{
					EClass.ui.Say("Full Image not found: " + path);
					continue;
				}
				if (!File.Exists(path + "_t"))
				{
					EClass.ui.Say("Thumbnail not found: " + path);
					continue;
				}
				UIItem uIItem = n.AddItem("ItemGallery");
				Sprite val = sprites.TryGetValue(idx);
				if (!Object.op_Implicit((Object)(object)val))
				{
					Texture2D val2 = IO.LoadPNG(path + "_t", (FilterMode)0);
					val = Sprite.Create(val2, new Rect(0f, 0f, (float)((Texture)val2).width, (float)((Texture)val2).height), new Vector2(0.5f, 0.5f));
					sprites[idx] = val;
				}
				uIItem.image1.sprite = val;
				((Text)uIItem.text1).text = "#" + id;
				((Button)(object)uIItem.button1).SetOnClick(() =>
				{
					//IL_0055: Unknown result type (might be due to invalid IL or missing references)
					//IL_0064: Unknown result type (might be due to invalid IL or missing references)
					Debug.Log((object)path);
					SE.Play("click_recipe");
					Sprite val3 = spritesFull.TryGetValue(idx);
					if (!Object.op_Implicit((Object)(object)val3))
					{
						Texture2D val4 = IO.LoadPNG(path, (FilterMode)2);
						val3 = Sprite.Create(val4, new Rect(0f, 0f, (float)((Texture)val4).width, (float)((Texture)val4).height), new Vector2(0.5f, 0.5f));
						spritesFull[idx] = val3;
					}
					EClass.ui.AddLayer<LayerImage>().SetImage(val3);
				});
			}
		}
	}

	public static int lastPage;

	public static bool listMode;

	public static Dictionary<int, Sprite> sprites = new Dictionary<int, Sprite>();

	public static Dictionary<int, Sprite> spritesFull = new Dictionary<int, Sprite>();

	public Transform transBig;

	public Image imageBig;

	public UIBook book;

	public UIText textCollected;

	public GridLayoutGroup[] grids;

	public Vector2[] gridSize;

	private bool first = true;

	public override void OnSwitchContent(int idTab)
	{
		if (!first)
		{
			return;
		}
		if (EClass.debug.allArt)
		{
			EClass.player.sketches.Clear();
			foreach (int key in EClass.core.refs.dictSketches2.Keys)
			{
				EClass.player.sketches.Add(key);
			}
		}
		Refresh();
		first = false;
	}

	public void Refresh()
	{
		//IL_002f: Unknown result type (might be due to invalid IL or missing references)
		book.pages.Clear();
		GridLayoutGroup[] array = grids;
		for (int i = 0; i < array.Length; i++)
		{
			array[i].cellSize = gridSize[listMode ? 1 : 0];
		}
		Page page = new Page();
		List<int> list = EClass.player.sketches.ToList();
		list.Sort((int a, int b) => a - b);
		foreach (int item in list)
		{
			page.ids.Add(item.ToString() ?? "");
			if (page.ids.Count >= (listMode ? 8 : 2))
			{
				book.AddPage(page);
				page = new Page();
			}
		}
		if (page.ids.Count > 0)
		{
			book.AddPage(page);
		}
		book.currentPage = lastPage;
		book.Show();
		textCollected.SetText("sketch_collected".lang((list.Count * 100 / EClass.core.refs.dictSketches2.Count()).ToString() ?? ""));
	}

	public void OnClickHelp()
	{
		LayerHelp.Toggle("other", "gallery");
	}

	public void ToggleMode()
	{
		listMode = !listMode;
		lastPage = (listMode ? (book.currentPage / 4) : (book.currentPage * 4));
		SE.Tab();
		Refresh();
	}

	private void OnDestroy()
	{
		lastPage = book.currentPage;
		foreach (Sprite item in sprites.Values.Concat(spritesFull.Values))
		{
			Object.Destroy((Object)(object)item.texture);
			Object.Destroy((Object)(object)item);
		}
		sprites.Clear();
		spritesFull.Clear();
	}
}
