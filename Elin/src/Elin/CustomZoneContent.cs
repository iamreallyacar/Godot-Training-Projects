using Newtonsoft.Json;
using UnityEngine;

[JsonObject(/*Could not decode attribute arguments.*/)]
public class CustomZoneContent : CustomSourceContent
{
	public string parent;

	public bool autoSpawn;

	public override string SourceType => "SourceZone";

	public static CustomZoneContent CreateFromRow(SourceZone.Row r, ModPackage owner = null)
	{
		if (owner == null)
		{
			owner = ModUtil.FindSourceRowPackage(r);
		}
		CustomZoneContent customZoneContent = new CustomZoneContent
		{
			ContentId = "Zone/" + r.id,
			SourceId = r.id,
			Owner = (EMod)(object)owner
		};
		string[] tag = r.tag;
		for (int i = 0; i < tag.Length; i++)
		{
			var (text, str, _) = CustomSourceContent.GetParams(tag[i]);
			if (text == "addMap")
			{
				customZoneContent.parent = str.IsEmpty(r.parent.IsEmpty("ntyris"));
				customZoneContent.autoSpawn = true;
			}
		}
		return customZoneContent;
	}

	public override void OnGameLoad(GameIOContext context)
	{
		if (!autoSpawn || parent == null)
		{
			return;
		}
		Debug.Log((object)$"#mod-content loading {this}");
		if (EClass.game.spatials.Find(SourceId) != null)
		{
			Debug.Log((object)("#mod-content skipping existing custom zone " + SourceId));
			return;
		}
		Zone zone = ModUtil.FindZoneByFullName(parent);
		if (zone != null)
		{
			Spatial spatial = SpatialGen.Create(SourceId, zone, register: true);
			EClass.game.world.region.elomap.SetZone(spatial.x, spatial.y, spatial as Zone);
			Debug.Log((object)$"#mod-content spawned custom zone {spatial}");
			return;
		}
		ModUtil.LogModError("source zone row '" + SourceId + "' has invalid addMap parent '" + parent + "'", (BaseModPackage)(object)Owner);
	}

	public override string ToString()
	{
		return ContentId + "/" + parent;
	}
}
