Shader "Beautify/Beautify" {
	Properties {
		_MainTex ("Base (RGB)", 2D) = "white" {}
		_OverlayTex ("Overlay (RGB)", 2D) = "black" {}
		_ScreenLum ("Screen Luminance", 2D) = "white" {}
		_BloomTex ("Bloom Luminance", 2D) = "black" {}
		_DoFTex ("Blur (RGB)", 2D) = "black" {}
		_Sharpen ("Sharpen Data", Vector) = (2.5,0.035,0.5,1)
		_ColorBoost ("Color Boost Data", Vector) = (1.1,1.1,0.08,0)
		_Dither ("Dither Data", Vector) = (5,0,0,1)
		_FXColor ("FXColor Color", Vector) = (1,1,1,0)
		_Vignetting ("Vignetting", Vector) = (0.3,0.3,0.3,0.05)
		_VignettingAspectRatio ("Vignetting Aspect Ratio", Float) = 1
		_Frame ("Frame Data", Vector) = (50,50,50,0)
		_Outline ("Outline", Vector) = (0,0,0,0.8)
		_Dirt ("Dirt Data", Vector) = (0.5,0.5,0.5,0.5)
		_Bloom ("Bloom Data", Vector) = (0.5,0,0,1)
		_BloomWeights ("Bloom Weights", Vector) = (0.35,0.55,0.7,0.8)
		_BloomWeights2 ("Bloom Weights 2", Vector) = (0.35,0.55,0.7,0.8)
		_CompareParams ("Compare Params", Vector) = (0.7853982,0.001,0,0)
		_AFTint ("Anamorphic Flares Tint", Vector) = (1,1,1,0.5)
		_BokehData ("Bokeh Data", Vector) = (10,1,0,1)
		_BokehData2 ("Bokeh Data 2", Vector) = (1000,4,0,0)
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