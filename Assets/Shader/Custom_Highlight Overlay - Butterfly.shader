Shader "Custom/Highlight Overlay - Butterfly" {
	Properties {
		_Color ("Color", Vector) = (1,1,1,0.75)
		_FlapTime ("Flap Time", Float) = 0
		_FlapAngleRange ("Flap Angle Range", Vector) = (-60,30,0,0)
		_Axis ("Flap Axis", Vector) = (0,0,1,0)
		_VertColorScale ("Vert Color Scale", Float) = 0.1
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
}