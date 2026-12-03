Shader "Custom/Toon Shiny Tiled Batched_NoShadowCaster" {
	Properties {
		[TCP2HeaderHelp(BASE, Base Properties)] _Color ("Color", Color) = (1,1,1,1)
		_HColor ("Highlight Color", Color) = (0.785,0.785,0.785,1)
		_SColor ("Shadow Color", Color) = (0.195,0.195,0.195,1)
		_Rows ("Number of Rows", Float) = 1
		_Columns ("Number of Columns", Float) = 1
		[PerRendererData] _RowIndex ("Row Index", Float) = 1
		[PerRendererData] _ColumnIndex ("Column Index", Float) = 1
		_MainTex ("Main Texture", 2D) = "white" {}
		[TCP2Separator] [TCP2Header(RAMP SETTINGS)] _RampThreshold ("Ramp Threshold", Range(0, 1)) = 0.2
		_RampSmooth ("Ramp Smoothing", Range(0.001, 1)) = 0.8
		[TCP2Separator] [Header(Masks)] [NoScaleOffset] _Mask1 ("Mask 1 (Specular)", 2D) = "white" {}
		[NoScaleOffset] _Mask2 ("Mask 2 (Emission)", 2D) = "black" {}
		[TCP2Separator] [TCP2HeaderHelp(EMISSION, Emission)] _EmissionColor ("Emission Color", Color) = (1,1,1,1)
		[TCP2Separator] [TCP2HeaderHelp(SPECULAR, Specular)] _SpecColor ("Specular Color", Color) = (0.5,0.5,0.5,1)
		_Shininess ("Shininess", Range(0, 2)) = 0.1
		_SpecSmooth ("Smoothness", Range(0, 1)) = 0.05
		[TCP2Separator] [TCP2HeaderHelp(RIM, Rim)] _RimColor ("Rim Color", Color) = (0.8,0.8,0.8,0.6)
		_RimMin ("Rim Min", Range(0, 1)) = 0.5
		_RimMax ("Rim Max", Range(0, 1)) = 1
		[TCP2Separator] [HideInInspector] __dummy__ ("unused", Float) = 0
	}
    // Rebuilt from the game's compiled shader (UnityShaderDecompiler output); lighting in Assets/Shader/OwlchemyToon.cginc
    SubShader {
        Tags { "RenderType"="Opaque" }
        LOD 200
        CGPROGRAM
        #pragma surface ToonSurf OwlToon finalcolor:ToonFinal exclude_path:deferred exclude_path:prepass
        #pragma target 3.0
        #pragma multi_compile __ OCEAN_REGION_LOCAL
        #define TOON_SPECULAR
        #define TOON_SPEC_MASK
        #define TOON_RIM
        #define TOON_EMISSION
        #define TOON_EMISSION_MASK
        #include "Assets/Shader/OwlchemyToon.cginc"
        ENDCG
    }
    Fallback Off
}
