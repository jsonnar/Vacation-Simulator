Shader "OwlchemyVR/ToonRadialDisplacement_NoShadowCaster" {
	Properties {
		[TCP2HeaderHelp(BASE, Base Properties)] _SmokeColor1 ("Smoke Color 1", Color) = (1,1,1,1)
		_SmokeColor2 ("Smoke Color 2", Color) = (1,1,1,1)
		_SmokeThreshold ("Smoke Threshold", Range(-1, 1)) = 0.5
		_SmokeSmooth ("Smoke Smooth", Range(0.0001, 1)) = 0.5
		[Space] _RimColor2 ("Rim Color", Color) = (1,1,1,1)
		_RimThreshold ("Rim Threshold", Range(-1, 1)) = 0.5
		_RimSmooth ("Rim Smooth", Range(0.0001, 1)) = 0.5
		[Space] _FireColor1 ("Fire Color 1", Color) = (1,1,1,1)
		_FireColor2 ("Fire Color 2", Color) = (1,1,1,1)
		_FireThreshold ("Fire Threshold", Range(-2, 1)) = 0.5
		_FireSmooth ("Fire Smooth", Range(0.0001, 2)) = 0.5
		_FireY ("Fire Y", Float) = -1
		_FireRange ("Fire Range", Float) = 2
		_MainTex ("Main Texture", 2D) = "white" {}
		[TCP2Separator] _MasterRadius ("Master Radius", Float) = 1
		_BaseRadius ("Base Radius", Range(0, 1)) = 0.5
		_ExpandRadius ("Expand Radius", Range(0, 1)) = 0
		[Space] [Space] _Frequency1 ("Frequency 1", Float) = 1
		_Amplitude1 ("Amplitude 1", Float) = 1
		_Speed1 ("Speed 1", Vector) = (1,1,0,0)
		[Space] [Space] _Frequency2 ("Frequency 2", Float) = 2
		_Amplitude2 ("Amplitude 2", Float) = 1
		_Speed2 ("Speed 2", Vector) = (1,1,0,0)
		[Space] [Space] _Mix ("Mix", Range(0, 1)) = 0
		_TimeScale ("Time Scale", Range(0, 0.1)) = 0.1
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
        #define TOON_DISNEY
        #include "Assets/Shader/OwlchemyToon.cginc"
        ENDCG
    }
    Fallback Off
}
