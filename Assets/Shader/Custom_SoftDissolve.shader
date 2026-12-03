Shader "Custom/SoftDissolve" {
	Properties {
		[TCP2HeaderHelp(BASE, Base Properties)] _Color ("Color", Vector) = (1,1,1,1)
		_Albedo ("Albedo Map", 2D) = "white" {}
		_Xscroll ("X UV Scroll", Float) = 0
		_Yscroll ("Y UV Scroll", Float) = 0
		_Xscroll2 ("Diss X UV Scroll", Float) = 0
		_Yscroll2 ("Diss Y UV Scroll", Float) = 0
		_Xscroll3 ("Noise X UV Scroll", Float) = 0
		_Yscroll3 ("Noise Y UV Scroll", Float) = 0
		_DissInfl ("Noise Influence", Float) = 0.25
		_Ramp ("Color Ramp", 2D) = "white" {}
		[TCP2Separator] [TCP2HeaderHelp(DISSOLVE)] _DissWaveWidth ("Dissolve Vertex Color Width", Float) = 1
		_DissSharpness ("Alpha Sharpness", Float) = 1
		_DissolveMap ("Dissolve Map", 2D) = "white" {}
		_MainTex ("Dissolve Noise", 2D) = "black" {}
		[TCP2Separator] [TCP2HeaderHelp(TRANSPARENCY)] _Cutoff ("Alpha cutoff", Range(0, 1)) = 0.5
		[HideInInspector] __dummy__ ("unused", Float) = 0
		[TCP2Separator] [TCP2HeaderHelp(Stencil)] _StencilComp ("Stencil Comparison", Float) = 8
		_Stencil ("Stencil ID", Float) = 0
		_StencilOp ("Stencil Operation", Float) = 0
		_ColorMask ("Color Mask", Float) = 15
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
	Fallback "Transparent/Diffuse"
	//CustomEditor "TCP2_MaterialInspector_SG"
}