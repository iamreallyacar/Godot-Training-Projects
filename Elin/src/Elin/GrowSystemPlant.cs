public class GrowSystemPlant : GrowSystem
{
	public bool Bud => stage.idx == 0;

	public bool Young => stage.idx == 1;

	public bool Grown => stage.idx == 2;

	public bool Mature => stage.idx == 3;

	public bool Withered => stage.idx == 4;

	public override void OnMineObj(Chara c = null)
	{
		TryPick(GrowSystem.cell, "grass", EClass.sources.materials.alias["grass"].id, EClass.rnd(2));
		base.OnMineObj(c);
	}
}
