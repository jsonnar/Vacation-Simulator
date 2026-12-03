Shader "Custom/TV Screen" {
	Properties {
		_MainTex ("Content (RGBA)", 2D) = "white" {}
		_StaticTex ("Static (Grayscale)", 2D) = "white" {}
		_WhiteStaticIntensity ("White Static Intensity", Range(0, 1)) = 0
		_BlackStaticIntensity ("Black Static Intensity", Range(0, 1)) = 0
		_Color ("Color", Vector) = (1,1,1,1)
		_Vignette ("Vignette", Vector) = (0.91,1.54,0,0)
		_ScanLines ("ScanLines", Vector) = (0,0,0,0)
		_Persistence ("Persistence", Vector) = (0,0,0,0)
		_Emission ("Emission", Float) = 0
		_ScanLineRGBTex ("Scanline RGB Mask", 2D) = "white" {}
		[Toggle(PROCEDURAL_SCANLINES)] _ProceduralScanlines ("Use Procedural Scanlines", Float) = 1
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