Shader "Custom/ScreenGrading" {
	Properties {
		_MainTex ("Base (RGB)", 2D) = "white" {}
		_Light ("Light", Vector) = (0,0,0,0)
		_LutTex ("LUT", 3D) = "white" {}
		_Blend ("LUT Blend", Float) = 1
		_VignetteShape ("Vignette Form", Vector) = (1,1,1,1)
		_VignetteColor ("Vignette Color", Vector) = (0,0,0,1)
		_CloudTex ("Cloud", 2D) = "white" {}
		_ShadowTex ("Shadow", 2D) = "white" {}
		_CloudAnime ("CloudAnime1", Vector) = (10,10,0,0)
		_CloudAnime2 ("CloudAnime2", Vector) = (10,10,0,0)
		_CloudParam ("CloudParam", Vector) = (1,1,1,1)
		_ShadowParam ("ShadowParam", Vector) = (1,1,1,1)
		_OverlayTex ("Overlay Tex", 2D) = "white" {}
		_OverlayColor ("Overlay Color", Vector) = (0,0,0,0)
		_FogSize ("Fog Size", Float) = 2
		_FogSpeed ("Fog Horizontal Speed", Float) = 0.2
		_FogVSpeed ("Fog Vertical Speed", Float) = 0
		_FogDensity ("Fog Density", Float) = 1
		_FogColor ("Fog Color", Vector) = (1,1,1,1)
		_CCShadows ("Shadows (RGB)", Vector) = (1,1,1,1)
		_CCMidtones ("Midtones (RGB)", Vector) = (1,1,1,1)
		_CCHighlights ("Highlights (RGB)", Vector) = (1,1,1,1)
		_CCAmount ("Amount (Float)", Range(0, 1)) = 1
		_SharpenParams ("Strength (X) Clamp (Y) Pixel Size (ZW)", Vector) = (0.6,0.05,1,1)
		[MaterialToggle] Shadow ("Shadow", Float) = 0
		[MaterialToggle] _Overlay ("Overlay", Float) = 0
		[MaterialToggle] _FOG ("FOG", Float) = 0
		[MaterialToggle] Cloud ("Cloud", Float) = 0
		[MaterialToggle] Lut ("Lut", Float) = 0
		[MaterialToggle] Vignette ("Vignette", Float) = 0
		[MaterialToggle] Sharpen ("Sharpen", Float) = 0
	}
	//DummyShaderTextExporter
	SubShader{
		Tags { "RenderType"="Opaque" }
		LOD 200

		Pass
		{
			HLSLPROGRAM
			#pragma vertex vert
			#pragma fragment frag

			float4x4 unity_ObjectToWorld;
			float4x4 unity_MatrixVP;
			float4 _MainTex_ST;

			struct Vertex_Stage_Input
			{
				float4 pos : POSITION;
				float2 uv : TEXCOORD0;
			};

			struct Vertex_Stage_Output
			{
				float2 uv : TEXCOORD0;
				float4 pos : SV_POSITION;
			};

			Vertex_Stage_Output vert(Vertex_Stage_Input input)
			{
				Vertex_Stage_Output output;
				output.uv = (input.uv.xy * _MainTex_ST.xy) + _MainTex_ST.zw;
				output.pos = mul(unity_MatrixVP, mul(unity_ObjectToWorld, input.pos));
				return output;
			}

			Texture2D<float4> _MainTex;
			SamplerState sampler_MainTex;

			struct Fragment_Stage_Input
			{
				float2 uv : TEXCOORD0;
			};

			float4 frag(Fragment_Stage_Input input) : SV_TARGET
			{
				return _MainTex.Sample(sampler_MainTex, input.uv.xy);
			}

			ENDHLSL
		}
	}
}