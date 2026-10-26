using System;
using System.Collections.Generic;
using System.Linq;
using Newtonsoft.Json;
using UnityEngine;

[JsonObject(/*Could not decode attribute arguments.*/)]
public class CustomMerchantStock : CustomFileContent
{
	public List<CustomThingContent> items = new List<CustomThingContent>();

	public List<Thing> Generate(Card owner)
	{
		Load();
		List<Thing> list = new List<Thing>();
		int createLv = owner?.trait?.ShopLv ?? (-1);
		foreach (CustomThingContent item in items)
		{
			try
			{
				Thing thing = item.Create(createLv);
				if (thing != null)
				{
					list.Add(thing);
					continue;
				}
				ModUtil.LogModError("can't create stock item '" + item.id + "' in '" + ContentId + "'", (BaseModPackage)(object)Owner);
			}
			catch (Exception ex)
			{
				ModUtil.LogModError("can't create stock item '" + item.id + "' in '" + ContentId + "'\n" + ex.Message, (BaseModPackage)(object)Owner);
				Debug.LogException(ex);
			}
		}
		return list;
	}

	public static CustomMerchantStock CreateFromId(string stockId, ModPackage owner = null)
	{
		var (fileInfo, val) = PackageIterator.GetFilesEx("Data/stock_" + stockId + ".json", true).LastOrDefault();
		if (fileInfo == null)
		{
			return null;
		}
		if (owner == null)
		{
			owner = val as ModPackage;
		}
		return new CustomMerchantStock
		{
			ContentId = "MerchantStock/" + stockId,
			Owner = (EMod)(object)owner,
			File = fileInfo
		};
	}

	protected override void LoadContent()
	{
		CustomMerchantStock customMerchantStock = IO.LoadFile<CustomMerchantStock>(File.FullName);
		items = customMerchantStock.items;
	}

	public override string ToString()
	{
		return $"{ContentId}/items({items.Count})";
	}
}
