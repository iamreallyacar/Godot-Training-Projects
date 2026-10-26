Shader "Hidden/RippleDiffuse" {
	Properties {
		_MainTex ("Base (RGB)", 2D) = "white" {}
		_WaveCount ("WaveCount", Float) = 1
		_Scale ("Scale", Float) = 1
		_Speed ("Speed", Float) = 1
		_Frequency ("Frequency", Float) = 1
		_ExternalRadio ("ExternalRadio", Float) = 0.1
		_AspectRatio ("AspectRatio", Float) = 1
		_CircleXScale ("CircleXScale", Float) = 1
		_CircleYScale ("CircleYScale", Float) = 1
		_InternalRadio0 ("InternalRadio0", Float) = 0.1
		_InternalRadio1 ("InternalRadio1", Float) = 0.1
		_InternalRadio2 ("InternalRadio2", Float) = 0.1
		_InternalRadio3 ("InternalRadio3", Float) = 0.1
		_InternalRadio4 ("InternalRadio4", Float) = 0.1
		_InternalRadio5 ("InternalRadio5", Float) = 0.1
		_InternalRadio6 ("InternalRadio6", Float) = 0.1
		_InternalRadio7 ("InternalRadio7", Float) = 0.1
		_InternalRadio8 ("InternalRadio8", Float) = 0.1
		_InternalRadio9 ("InternalRadio9", Float) = 0.1
		_TargetPosX0 ("TargetPosX0", Float) = 0.5
		_TargetPosX1 ("TargetPosX1", Float) = 0.5
		_TargetPosX2 ("TargetPosX2", Float) = 0.5
		_TargetPosX3 ("TargetPosX3", Float) = 0.5
		_TargetPosX4 ("TargetPosX4", Float) = 0.5
		_TargetPosX5 ("TargetPosX5", Float) = 0.5
		_TargetPosX6 ("TargetPosX6", Float) = 0.5
		_TargetPosX7 ("TargetPosX7", Float) = 0.5
		_TargetPosX8 ("TargetPosX8", Float) = 0.5
		_TargetPosX9 ("TargetPosX9", Float) = 0.5
		_TargetPosY0 ("TargetPosY0", Float) = 0.5
		_TargetPosY1 ("TargetPosY1", Float) = 0.5
		_TargetPosY2 ("TargetPosY2", Float) = 0.5
		_TargetPosY3 ("TargetPosY3", Float) = 0.5
		_TargetPosY4 ("TargetPosY4", Float) = 0.5
		_TargetPosY5 ("TargetPosY5", Float) = 0.5
		_TargetPosY6 ("TargetPosY6", Float) = 0.5
		_TargetPosY7 ("TargetPosY7", Float) = 0.5
		_TargetPosY8 ("TargetPosY8", Float) = 0.5
		_TargetPosY9 ("TargetPosY9", Float) = 0.5
		_Amplitude0 ("Amplitude0", Float) = 1
		_Amplitude1 ("Amplitude1", Float) = 1
		_Amplitude2 ("Amplitude2", Float) = 1
		_Amplitude3 ("Amplitude3", Float) = 1
		_Amplitude4 ("Amplitude4", Float) = 1
		_Amplitude5 ("Amplitude5", Float) = 1
		_Amplitude6 ("Amplitude6", Float) = 1
		_Amplitude7 ("Amplitude7", Float) = 1
		_Amplitude8 ("Amplitude8", Float) = 1
		_Amplitude9 ("Amplitude9", Float) = 1
		_MaxValue0 ("MaxValue0", Float) = 1
		_MaxValue1 ("MaxValue1", Float) = 1
		_MaxValue2 ("MaxValue2", Float) = 1
		_MaxValue3 ("MaxValue3", Float) = 1
		_MaxValue4 ("MaxValue4", Float) = 1
		_MaxValue5 ("MaxValue5", Float) = 1
		_MaxValue6 ("MaxValue6", Float) = 1
		_MaxValue7 ("MaxValue7", Float) = 1
		_MaxValue8 ("MaxValue8", Float) = 1
		_MaxValue9 ("MaxValue9", Float) = 1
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
	Fallback "Diffuse"
}