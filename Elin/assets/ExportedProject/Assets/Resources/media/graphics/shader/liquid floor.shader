Shader "Custom/Liquid Floor" {
	Properties {
		_Stencil ("Stencil ID", Float) = -1
		_StencilCompOp ("StencilCompOp", Float) = 0
		_MainTex ("Texture", 2D) = "white" {}
		_Brightness ("Brightness", Float) = 1
		_WaveDir ("Wave Dir", Vector) = (-1,1,0,0)
		_Color ("Color", Float) = 0
		_Tiles ("Tiles", Float) = 0
		_Tiling ("Tiling", Vector) = (10,10,0,0)
		_TopColor ("Top colour", Vector) = (1,1,1,1)
		_Scroll ("Scroll", Vector) = (10,10,0,0)
		_SurfaceTex ("Surface", 2D) = "white" {}
		_SurfaceAnime ("Surface Anime", Vector) = (10,10,0,0)
		_WaveTex ("Wave", 2D) = "white" {}
		_WaveTex2 ("Wave2", 2D) = "white" {}
		_WaveParam ("Wave Param", Vector) = (10,10,0,0)
		_WaveAnime ("Wave Anime", Vector) = (10,10,0,0)
		_WaveDistortion ("Wave Distortion", Vector) = (10,10,0,0)
		_WaveParam2 ("Wave Param 2", Vector) = (10,10,0,0)
		_WaveAnime2 ("Wave Anime 2", Vector) = (10,10,0,0)
		_WaveDistortion2 ("Wave Distortion 2", Vector) = (10,10,0,0)
		_WaveDistortion3 ("Wave Distortion 3", Vector) = (10,10,0,0)
		_GrabPos ("Grab Position", Vector) = (10,10,0,0)
		_GrabAnime ("Grab Anime", Vector) = (10,10,0,0)
		_BumpTex ("Normalmap", 2D) = "bump" {}
		_ReflectionTex ("Reflection", 2D) = "white" {}
		_ReflectPos ("Reflection Position", Vector) = (10,10,0,0)
		_OverlayTex ("Overlay Tex", 2D) = "white" {}
		_OverlayParam ("_OverlayTex Param", Vector) = (10,10,0,0)
		_OverlayColor ("_OverlayTex colour", Vector) = (1,1,1,1)
		[MaterialToggle] BLOCK ("BLOCK", Float) = 0
		[MaterialToggle] WAVE ("WAVE", Float) = 0
		[MaterialToggle] REFLECT ("REFLECT", Float) = 0
		[MaterialToggle] _Overlay ("Overlay", Float) = 0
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