Shader "Custom/AvatarShader_10_All_Hair_Multishader_Transparent" {
	Properties {
		_RimColor ("Rim Color", Vector) = (0.5,0.5,0.5,1)
		_Color ("Color", Vector) = (1,1,1,1)
		_Ambient ("Ambient (Occlusion Color)", Vector) = (0,0,0,1)
		_Occlusion ("Occlusion Map", 2D) = "white" {}
		_Alpha ("Alpha Map", 2D) = "white" {}
		[Toggle(VERT_COLORS)] _VertColors ("Enable Vertex Coloring", Float) = 0
		_Color2 ("Color 2 (Vertex Masked)", Vector) = (1,1,1,1)
		_Mask1 ("Vertex Mask 1 Amount", Range(0, 1)) = 0
		_Mask2 ("Vertex Mask 2 Amount", Range(0, 1)) = 0
		_Mask3 ("Vertex Mask 3 Amount", Range(0, 1)) = 0
		[Toggle(FAKE_TEXT)] _FakeText ("v PICK ONLY ONE OF THESE TWO v", Float) = 0
		[Toggle(HAT_CLIPPING_DEFAULT)] _HatClipping ("Enable Hat Clipping.  Y up (Default)", Float) = 0
		[Toggle(HAT_CLIPPING_NEGZUP)] _HorizontalY ("Enable Hat Clipping. -Z up (OMG so bad)", Float) = 0
		_FlattenHeight ("Flatten Height", Range(0, 0.5)) = 0.5
		_FlattenTilt ("Flatten Tilt", Range(-0.5, 0.5)) = 0
		_PinchAmount ("Pinch Amount", Range(-1, 1)) = 0.5
		_PinchDistance ("Pinch Blend Distance", Range(0, 0.4)) = 0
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