Shader "OwlchemyVR/WorldspaceGrid_NoShadowCaster" {
	Properties {
		_Color ("Color", Vector) = (1,1,1,1)
		_Color2 ("Color2", Vector) = (0.8,0.8,0.8,1)
		_LineColor ("Line Color", Vector) = (1,0,0,1)
		_Glossiness ("Smoothness", Range(0, 1)) = 0.5
		_Metallic ("Metallic", Range(0, 1)) = 0
		_GridSize ("Grid Size", Float) = 1
		_GridSubDivide ("Grid Sub Divide", Float) = 2
		_LineWidth ("Line Width", Float) = 0.01
		_FilterSize ("Filter Size", Range(0, 3)) = 3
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
}