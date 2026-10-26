Shader "Custom/Sky" {
	Properties {
		_Stencil ("Stencil ID", Float) = -1
		_StencilCompOp ("StencilCompOp", Float) = 0
		_MainTex ("Day Texture", 2D) = "white" {}
		_NightTex ("Night Texture", 2D) = "white" {}
		_SurfaceTex ("Surface Texture", 2D) = "white" {}
		_Blend ("Texture Blend", Range(0, 1)) = 0
		_SurfaceParama ("Surface Param", Vector) = (0,0,0,0)
		_CloudTex ("Cloud", 2D) = "white" {}
		_CloudAlpha ("CloudAlpha", Vector) = (0.07,0.08,0,0)
		_CloudAnime ("CloudAnime", Vector) = (10,10,0,0)
		_CloudAnime2 ("CloudAnime", Vector) = (10,10,0,0)
		_Color (" Color", Vector) = (0,0,0,0)
		[MaterialToggle] SURFACE ("Surface", Float) = 0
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
			float4 _Color;

			struct Fragment_Stage_Input
			{
				float2 uv : TEXCOORD0;
			};

			float4 frag(Fragment_Stage_Input input) : SV_TARGET
			{
				return _MainTex.Sample(sampler_MainTex, input.uv.xy) * _Color;
			}

			ENDHLSL
		}
	}
}