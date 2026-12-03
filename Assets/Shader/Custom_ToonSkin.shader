Shader "Custom/ToonSkin" {
	Properties {
		[TCP2HeaderHelp(BASE, Base Properties)] _Color ("Color", Color) = (1,1,1,1)
		_WrapFactor ("Light Wrapping", Range(-1, 3)) = 1
		_SpecColor ("Spec Ambient Multiplier", Color) = (0.5,0.5,0.5,1)
		_Smoothness ("Smoothness", Range(0, 1)) = 0.385
		_DetailLightDir ("Detail Light Direction", Vector) = (-1.4,0,1,0)
		_MainTex ("Main Texture", 2D) = "white" {}
		_Occlusion ("Occlusion Texture", 2D) = "white" {}
		_OccColor ("Occlusion Color", Color) = (0,0,0,0)
		[TCP2Separator] [TCP2Header(RAMP SETTINGS)] [TCP2Gradient] _Ramp ("Toon Ramp (RGB)", 2D) = "gray" {}
		[TCP2Separator] [Header(Masks)] [NoScaleOffset] _Mask1 ("Mask 1 (Rim)", 2D) = "white" {}
		[NoScaleOffset] _Mask2 ("Mask 2 (Emission)", 2D) = "white" {}
		[TCP2Separator] [TCP2HeaderHelp(EMISSION, Emission)] [HDR] _EmissionColor ("Emission Color", Color) = (1,1,1,1)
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
        #define TOON_DISNEY
        #define TOON_RIM
        #define TOON_RIM_MASK
        #define TOON_EMISSION
        #define TOON_EMISSION_MASK
        #include "Assets/Shader/OwlchemyToon.cginc"
        ENDCG
    }
    Fallback "Diffuse"
}
