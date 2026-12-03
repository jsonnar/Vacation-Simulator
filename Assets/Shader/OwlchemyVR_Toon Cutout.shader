Shader "OwlchemyVR/Toon Cutout" {
	Properties {
		[TCP2HeaderHelp(BASE, Base Properties)] _Color ("Color", Color) = (1,1,1,1)
		_MainTex ("Main Texture", 2D) = "white" {}
		[TCP2Separator] [TCP2Header(RAMP SETTINGS)] _RampThreshold ("Ramp Threshold", Range(0, 1)) = 0.2
		_RampSmooth ("Ramp Smoothing", Range(0.001, 1)) = 0.8
		[TCP2Separator] [Header(Masks)] [NoScaleOffset] _Mask2 ("Mask 2 (Emission)", 2D) = "white" {}
		[TCP2Separator] [TCP2HeaderHelp(EMISSION, Emission)] _EmissionColor ("Emission Color", Color) = (1,1,1,1)
		[TCP2Separator] [TCP2HeaderHelp(TRANSPARENCY)] [Enum(UnityEngine.Rendering.BlendMode)] _SrcBlendTCP2 ("Blending Source", Float) = 5
		[Enum(UnityEngine.Rendering.BlendMode)] _DstBlendTCP2 ("Blending Dest", Float) = 10
		_Cutoff ("Alpha cutoff", Range(0, 1)) = 0.5
		[HideInInspector] __dummy__ ("unused", Float) = 0
	}
    // Rebuilt from the game's compiled shader (UnityShaderDecompiler output); lighting in Assets/Shader/OwlchemyToon.cginc
    SubShader {
        Tags { "Queue"="AlphaTest" "RenderType"="TransparentCutout" "IgnoreProjector"="True" }
        LOD 200
        CGPROGRAM
        #pragma surface ToonSurf OwlToon finalcolor:ToonFinal exclude_path:deferred exclude_path:prepass alphatest:_Cutoff addshadow
        #pragma target 3.0
        #pragma multi_compile __ OCEAN_REGION_LOCAL
        #define TOON_DISNEY
        #define TOON_EMISSION
        #define TOON_EMISSION_MASK
        #define TOON_CUTOUT
        #include "Assets/Shader/OwlchemyToon.cginc"
        ENDCG
    }
    Fallback "Legacy Shaders/Transparent/Cutout/VertexLit"
}
