Shader "Custom/Block" {
	Properties {
		_Stencil ("Stencil ID", Float) = -1
		_StencilCompOp ("StencilCompOp", Float) = 0
		_MainTex ("Texture", 2D) = "white" {}
		_Color ("Color", Float) = 0
		_MatColor ("MatColor", Float) = 0
		_Tiles ("Tiles", Float) = 0
		_Blur ("_Blur", Float) = 0.0001
		_TopColor ("Top colour", Vector) = (1,1,1,1)
		_Tiling ("Tiling", Vector) = (10,10,0,0)
		[MaterialToggle] Lowtile ("Low Tile", Float) = 0
		[MaterialToggle] Liquid ("Liquid", Float) = 0
		[MaterialToggle] Colorlize ("Colorlize", Float) = 1
		[MaterialToggle] AA ("AA", Float) = 0
		[MaterialToggle] SHORE ("SHORE", Float) = 0
		[Enum(UnityEngine.Rendering.CompareFunction)] _ZTest ("ZTest", Float) = 4
		[Enum(Off, 0, On, 1)] _ZWrite ("ZWrite", Float) = 0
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