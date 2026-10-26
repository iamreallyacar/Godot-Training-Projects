public class InspectGroupThing : InspectGroup<Thing>
{
	public override string MultiName => "Thing";

	public override void OnSetActions()
	{
		Thing first = FirstTarget;
		Add("objInfo", "", () =>
		{
			EClass.ui.AddLayer<LayerInfo>().Set(first);
		});
		if (first.trait is TraitQuestBoard)
		{
			Add("quest", "", () =>
			{
				EClass.ui.AddLayer<LayerQuestBoard>();
			}, sound: false, 20, auto: true);
			Add("hire", "", () =>
			{
				EClass.ui.AddLayer<LayerHire>();
			}, sound: false, 20, auto: true);
		}
		if (first.trait is TraitGacha)
		{
			Add("gacha", "", () =>
			{
				EClass.ui.AddLayer<LayerGacha>();
			}, sound: false, 10, auto: true);
		}
		if (first.trait.IsFactory)
		{
			Add("craft", "icon_Inspect", () =>
			{
				EClass.ui.AddLayer<LayerCraft>().SetFactory(first);
			}, sound: false, 100, auto: true);
		}
		if (first.IsInstalled)
		{
			Add("uninstall", "", () =>
			{
				first.SetPlaceState(PlaceState.roaming);
			});
		}
		Add("install", "", () =>
		{
			ActionMode.Inspect.Activate(first);
		});
		if (first.isDeconstructing)
		{
			Add("cancel".lang() + "\n(" + "Deconstruct".lang() + ")", "", (Thing t) =>
			{
				t.SetDeconstruct(deconstruct: false);
			}, sound: true);
		}
		else
		{
			Add("Deconstruct", "", (Thing t) =>
			{
				t.SetDeconstruct(deconstruct: true);
			}, sound: true);
		}
		AM_Picker.Result r = ActionMode.Picker.TestThing(first);
		if (r.IsValid)
		{
			Add("Copy", "", () =>
			{
				ActionMode.Picker.Select(r);
			});
		}
	}
}
