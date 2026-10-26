using System.Collections.Generic;
using System.IO;

public class CustomGunEffectSetting : CustomFileContent
{
	public Dictionary<string, CustomGunEffectData> items = new Dictionary<string, CustomGunEffectData>();

	public static CustomGunEffectSetting CreateFromFile(FileInfo file, ModPackage owner = null)
	{
		if (owner == null)
		{
			owner = ModUtil.FindFileProviderPackage(file);
		}
		return new CustomGunEffectSetting
		{
			ContentId = "GunEffect/" + ((BaseModPackage)(object)owner).id,
			Owner = (EMod)(object)owner,
			File = file
		};
	}

	protected override void LoadContent()
	{
		Dictionary<string, CustomGunEffectData> dictionary = IO.LoadFile<Dictionary<string, CustomGunEffectData>>(File.FullName, compress: false, CustomGunEffectData.JsonSettings);
		items = dictionary ?? new Dictionary<string, CustomGunEffectData>();
	}

	public override string ToString()
	{
		return $"{ContentId}/items({items.Count})";
	}
}
