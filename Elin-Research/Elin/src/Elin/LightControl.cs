using UnityEngine;

[ExecuteInEditMode]
public class LightControl : MonoBehaviour
{
	public bool enableLight = true;

	public bool enableHaze = true;

	public float lightRange = 300f;

	public float lightIntensity = 1f;

	[Range(0f, 255f)]
	public float hazeLevel = 120f;

	[HideInInspector]
	public Light particleLight;

	[HideInInspector]
	public GameObject Haze;

	private MainModule partcleMain;

	private LightsModule lightPart;

	private void Start()
	{
	}

	private void OnEnable()
	{
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0011: Unknown result type (might be due to invalid IL or missing references)
		//IL_0031: Unknown result type (might be due to invalid IL or missing references)
		//IL_0036: Unknown result type (might be due to invalid IL or missing references)
		partcleMain = Haze.GetComponent<ParticleSystem>().main;
		lightPart = ((Component)((Component)particleLight).transform.parent).gameObject.GetComponent<ParticleSystem>().lights;
	}

	private void Update()
	{
		//IL_004a: Unknown result type (might be due to invalid IL or missing references)
		//IL_004f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0052: Unknown result type (might be due to invalid IL or missing references)
		//IL_0057: Unknown result type (might be due to invalid IL or missing references)
		//IL_0071: Unknown result type (might be due to invalid IL or missing references)
		//IL_0072: Unknown result type (might be due to invalid IL or missing references)
		Haze.SetActive(enableHaze);
		lightPart.enabled = enableLight;
		particleLight.range = lightRange;
		particleLight.intensity = lightIntensity;
		MinMaxGradient startColor = partcleMain.startColor;
		Color color = startColor.color;
		color.a = hazeLevel / 255f;
		partcleMain.startColor = MinMaxGradient.op_Implicit(color);
	}
}
