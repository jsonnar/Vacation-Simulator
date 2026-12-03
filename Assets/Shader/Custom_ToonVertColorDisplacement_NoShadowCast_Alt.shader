Shader "Custom/ToonVertColorDisplacement_NoShadowCast_Alt" {
	Properties {
		[TCP2HeaderHelp(BASE, Base Properties)] _Color ("Color", Color) = (1,1,1,1)
		_MainTex ("Main Texture", 2D) = "white" {}
		[TCP2Separator] _DisplaceIntensity ("Displacement Intensity", Float) = 0
		_BendDirection ("Bend Direction", Float) = 1
		_BendIntensity ("Bend Intensity", Range(0, 1)) = 0
		[TCP2Separator] [TCP2Header(RAMP SETTINGS)] _RampThreshold ("Ramp Threshold", Range(0, 1)) = 0.2
		_RampSmooth ("Ramp Smoothing", Range(0.001, 1)) = 0.8
		[TCP2Separator] [Header(Masks)] [NoScaleOffset] _Mask2 ("Mask 2 (Emission)", 2D) = "white" {}
		[TCP2Separator] [TCP2HeaderHelp(EMISSION, Emission)] [HDR] _EmissionColor ("Emission Color", Color) = (1,1,1,1)
		[TCP2Separator] [TCP2Header(WIND SETTINGS)] _WindDirection ("Wind Direction (XYZ)", Vector) = (1,1,1,0)
		_WindWorldWaves ("Wind Waves (XYZ)", Vector) = (8,13,8,0)
		_WindSpeed ("Wind Speed", Float) = 1.3
		_WindStrength ("Wind Strength", Float) = 1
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
        #define TOON_EMISSION
        #define TOON_EMISSION_MASK
        #define TOON_VCOLOR
        #include "Assets/Shader/OwlchemyToon.cginc"
        ENDCG
    }
    Fallback Off
}
