using UnityEngine;

[ExecuteInEditMode]
public class LightControl2 : MonoBehaviour
{
	public bool enableLight = true;

	public bool enableHaze = true;

	public float lightRange = 300f;

	public float lightIntensity = 1f;

	[Range(0f, 255f)]
	public float hazeLevel = 200f;

	[HideInInspector]
	public Light particleLight;

	private TrailModule partcleTrail;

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
		partcleTrail = ((Component)this).gameObject.GetComponent<ParticleSystem>().trails;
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
		partcleTrail.enabled = enableHaze;
		lightPart.enabled = enableLight;
		particleLight.range = lightRange;
		particleLight.intensity = lightIntensity;
		MinMaxGradient colorOverLifetime = partcleTrail.colorOverLifetime;
		Color color = colorOverLifetime.color;
		color.a = hazeLevel / 255f;
		partcleTrail.colorOverLifetime = MinMaxGradient.op_Implicit(color);
	}
}
