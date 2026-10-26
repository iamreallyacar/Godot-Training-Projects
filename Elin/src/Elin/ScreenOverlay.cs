using UnityEngine;

public class ScreenOverlay : EMono
{
	public Vector2 speed;

	public Vector2 cameraSpeed;

	public Vector2 heightSpeed;

	public Vector3 cameraAngle;

	public MeshRenderer _renderer;

	private Vector2 offsetAnime;

	private void Update()
	{
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
		//IL_0008: Unknown result type (might be due to invalid IL or missing references)
		//IL_0012: Unknown result type (might be due to invalid IL or missing references)
		//IL_0017: Unknown result type (might be due to invalid IL or missing references)
		//IL_001c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0026: Unknown result type (might be due to invalid IL or missing references)
		//IL_0030: Unknown result type (might be due to invalid IL or missing references)
		//IL_0035: Unknown result type (might be due to invalid IL or missing references)
		//IL_003f: Unknown result type (might be due to invalid IL or missing references)
		//IL_005c: Unknown result type (might be due to invalid IL or missing references)
		//IL_007d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0082: Unknown result type (might be due to invalid IL or missing references)
		//IL_0087: Unknown result type (might be due to invalid IL or missing references)
		//IL_0088: Unknown result type (might be due to invalid IL or missing references)
		//IL_008d: Unknown result type (might be due to invalid IL or missing references)
		//IL_009a: Unknown result type (might be due to invalid IL or missing references)
		//IL_009f: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c3: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c8: Unknown result type (might be due to invalid IL or missing references)
		offsetAnime += speed * Core.gameDelta;
		Vector3 val = EMono.screen.position * -1f;
		val.x += val.z * heightSpeed.x;
		val.y += val.z * heightSpeed.y;
		val.z = 0f;
		Vector3 val2 = Quaternion.Euler(cameraAngle) * val;
		((Renderer)_renderer).sharedMaterial.mainTextureOffset = offsetAnime + new Vector2(val2.x * cameraSpeed.x, val2.y * cameraSpeed.y);
	}
}
