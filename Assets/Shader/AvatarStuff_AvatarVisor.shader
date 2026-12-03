Shader "AvatarStuff/AvatarVisor" {
	Properties {
		[TCP2HeaderHelp(BASE, Base Properties)] _MainColor ("Main Color", Vector) = (1,1,1,1)
		_EyeColor ("Eye Color", Vector) = (1,1,1,1)
		_PupilColor ("Pupil Color", Vector) = (1,1,1,1)
		_RimColor ("Rim Color", Vector) = (0.5,0.5,0.5,1)
		_EyeEdgeBlur ("Eye Edge Blur Amount", Range(0, 1)) = 0.005
		[TCP2Separator] _EyeLeftPositionX ("Eye Left Position X", Range(0, 1)) = 0.23
		_EyeLeftPositionY ("Eye Left Position Y", Range(0, 1)) = 0.5
		_EyeLeftSize ("Eye Left Size", Float) = 0.2
		_PupilLeftPositionX ("Pupil Left Position X", Range(-1, 1)) = 0.04
		_PupilLeftPositionY ("Pupil Left Position Y", Range(-1, 1)) = 0
		_PupilLeftSize ("Pupil Left Size", Float) = 0.12
		[TCP2Separator] _EyeRightPositionX ("Eye Right Position X", Range(0, 1)) = 0.77
		_EyeRightPositionY ("Eye Right Position Y", Range(0, 1)) = 0.5
		_EyeRightSize ("Eye Right Size", Float) = 0.2
		_PupilRightPositionX ("Pupil Right Position X", Range(-1, 1)) = -0.04
		_PupilRightPositionY ("Pupil Right Position Y", Range(-1, 1)) = 0
		_PupilRightSize ("Pupil Right Size", Float) = 0.12
		[TCP2Separator] _LidLeftUpper ("Lid Left Upper", Range(0, 1)) = 0.7
		_LidLeftUpperSlope ("Lid Left Upper Slope", Range(-3, 3)) = 0
		_LidLeftLower ("Lid Left Lower", Range(0, 1)) = 0.3
		_LidLeftLowerSlope ("Lid Left Lower Slope", Range(-3, 3)) = 0
		[TCP2Separator] _LidRightUpper ("Lid Right Upper", Range(0, 1)) = 0.7
		_LidRightUpperSlope ("Lid Right Upper Slope", Range(-3, 3)) = 0
		_LidRightLower ("Lid Right Lower", Range(0, 1)) = 0.3
		_LidRightLowerSlope ("Lid Right Lower Slope", Range(-3, 3)) = 0
		[TCP2Separator] _Scroll ("Scanline Scroll Speed", Float) = 0.5
		_ScanLineAmount ("Scanline Intensity", Float) = 1
		_ScanTex ("Scanline Texture", 2D) = "white" {}
		[TCP2Separator] [HideInInspector] __dummy__ ("unused", Float) = 0
	}
	//DummyShaderTextExporter
	SubShader{
		Tags { "RenderType" = "Opaque" }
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

			float4 frag(Vertex_Stage_Output input) : SV_TARGET
			{
				return float4(1.0, 1.0, 1.0, 1.0); // RGBA
			}

			ENDHLSL
		}
	}
	Fallback "Diffuse"
	//CustomEditor "TCP2_MaterialInspector_SG"
}