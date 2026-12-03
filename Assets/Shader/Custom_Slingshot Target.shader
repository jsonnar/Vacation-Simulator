Shader "Custom/Slingshot Target" {
	Properties {
		[TCP2HeaderHelp(BASE, Base Properties)] _Color ("Color", Vector) = (1,1,1,1)
		_Color2 ("Color 2", Vector) = (1,1,1,1)
		_MaskTex ("Mask (R)", 2D) = "white" {}
		_Cutoff ("Cutoff", Float) = 0.1
		[TCP2Separator] [TCP2Header(RAMP SETTINGS)] _RampThreshold ("Ramp Threshold", Range(0, 1)) = 0.2
		_RampSmooth ("Ramp Smoothing", Range(0.001, 1)) = 0.8
		[TCP2Separator] [Header(Masks)] [NoScaleOffset] _Mask2 ("Mask 2 (Emission)", 2D) = "white" {}
		[TCP2Separator] [TCP2HeaderHelp(EMISSION, Emission)] [HDR] _EmissionColor ("Emission Color", Vector) = (1,1,1,1)
		[TCP2Separator] [Enum(UnityEngine.Rendering.CullMode)] _Cull ("Cull", Float) = 2
		[HideInInspector] __dummy__ ("unused", Float) = 0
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

			struct Vertex_Stage_Input
			{
				float4 pos : POSITION;
			};

			struct Vertex_Stage_Output
			{
				float4 pos : SV_POSITION;
			};

			Vertex_Stage_Output vert(Vertex_Stage_Input input)
			{
				Vertex_Stage_Output output;
				output.pos = mul(unity_MatrixVP, mul(unity_ObjectToWorld, input.pos));
				return output;
			}

			float4 _Color;

			float4 frag(Vertex_Stage_Output input) : SV_TARGET
			{
				return _Color; // RGBA
			}

			ENDHLSL
		}
	}
	Fallback "Diffuse"
	//CustomEditor "TCP2_MaterialInspector_SG"
}