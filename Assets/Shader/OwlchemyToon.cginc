// Owlchemy toon lighting (Toony Colors Pro 2 style), rebuilt from the game's compiled D3D11 shaders
// (decompiled with UnityShaderDecompiler). Feature switches are #defines set by each shader:
//   TOON_DISNEY        diffuse scatter term + _LightmapShadowOffset (the non-specular Toon variants)
//   TOON_SPECULAR      smoothed Blinn-Phong highlight (_SpecColor, _Shininess, _SpecSmooth); TOON_SPEC_MASK: _Mask1.r
//   TOON_RIM           rim light (_RimColor, _RimMin, _RimMax), masked by _Mask1.r when TOON_SPEC_MASK
//   TOON_EMISSION      _EmissionColor (* _Mask2 when TOON_EMISSION_MASK)
//   TOON_VCOLOR        vertex colour blended under the texture
#ifndef OWLCHEMY_TOON_INCLUDED
#define OWLCHEMY_TOON_INCLUDED

#include "UnityCG.cginc"
#include "Lighting.cginc"
#include "UnityPBSLighting.cginc"

sampler2D _MainTex;
fixed4 _Color;
half _RampThreshold;
half _RampSmooth;
#if defined(TOON_SPEC_MASK) || defined(TOON_RIM_MASK)
sampler2D _Mask1;
#endif
#ifdef TOON_EMISSION_MASK
sampler2D _Mask2;
#endif
#ifdef TOON_EMISSION
half4 _EmissionColor;
#endif
#ifdef TOON_SPECULAR
half _Shininess;
half _SpecSmooth;
#endif
#ifdef TOON_RIM
fixed4 _RimColor;
half _RimMin;
half _RimMax;
#endif

// Globals set by GlobalShaderPropertyManager / EnvironmentFog.
fixed4 _HColor;
fixed4 _SColor;
half _LightmapShadowOffset;
float4 _WaterTint;
float4 _WaterParams;
float4 _EnvironmentFogParams;
float _WaterGlobalAlpha;
float4x4 _WorldToMapspace;
sampler2D _TintTexture;
float3 _LocalizedFogCenter;
float3 _LocalizedFogExtents;

struct Input
{
    float2 uv_MainTex;
    float3 worldPos;
    float3 viewDir;
#ifdef TOON_VCOLOR
    float4 color : COLOR;
#endif
};

inline half ToonSmooth01(half x) { return x * x * (3.0 - 2.0 * x); }

inline half4 LightingOwlToon(SurfaceOutput s, half3 viewDir, UnityGI gi)
{
    half3 N = normalize(s.Normal);
    half3 L = gi.light.dir;
    half3 lc = _LightColor0.rgb;
    // gi.light.color is _LightColor0 * attenuation (shadows, shadowmask, point/spot falloff).
    half lcMax = max(max(lc.r, lc.g), lc.b);
    half atten = lcMax > 1e-4 ? saturate(max(max(gi.light.color.r, gi.light.color.g), gi.light.color.b) / lcMax) : 0;

    half ndl = max(0, dot(N, L));
    half ramp = smoothstep(_RampThreshold - _RampSmooth * 0.5, _RampThreshold + _RampSmooth * 0.5, ndl);
#if defined(TOON_DISNEY) && !defined(UNITY_PASS_FORWARDADD)
    half shadow = saturate(atten + _LightmapShadowOffset);
    half3 lightAtten = saturate(lc * atten + _LightmapShadowOffset);
#else
    half shadow = atten;
    half3 lightAtten = lc * atten;
#endif

    half3 c;
#ifdef UNITY_PASS_FORWARDADD
    c = s.Albedo * lightAtten * (ramp * _HColor.rgb);
#else
    ramp *= shadow;
    half3 sColor = lerp(_HColor.rgb, _SColor.rgb, _SColor.a);
    c = s.Albedo * lc * lerp(sColor, _HColor.rgb, ramp);
#endif

#ifdef TOON_DISNEY
    half3 H = normalize(L + viewDir);
    half nl = saturate(dot(N, L));
    half nv = saturate(dot(N, viewDir));
    half lh = saturate(dot(L, H));
    half f = 2.0 * lh * lh - 0.5;
    half ln = 1.0 - nl, vn = 1.0 - nv;
    half scatter = (1.0 + f * ln * ln * ln * ln * ln) * (1.0 + f * vn * vn * vn * vn * vn);
    c *= scatter * nl * lightAtten;
#endif

#ifdef TOON_SPECULAR
    half3 Hs = normalize(viewDir + L);
    half spec = pow(max(0, dot(N, Hs)), _Shininess * 128.0) * 2.0 * s.Gloss;
    spec = smoothstep(0.5 - _SpecSmooth * 0.5, 0.5 + _SpecSmooth * 0.5, spec) * shadow;
    c += lc * _SpecColor.rgb * spec;
#endif

#ifdef UNITY_LIGHT_FUNCTION_APPLY_INDIRECT
    c += s.Albedo * gi.indirect.diffuse;
#endif
    return half4(c, s.Alpha);
}

inline void LightingOwlToon_GI(SurfaceOutput s, UnityGIInput data, inout UnityGI gi)
{
    gi = UnityGlobalIllumination(data, 1.0, s.Normal);
}

void ToonSurf(Input IN, inout SurfaceOutput o)
{
    fixed4 tex = tex2D(_MainTex, IN.uv_MainTex);
    fixed3 albedo = tex.rgb * _Color.rgb;
#ifdef TOON_VCOLOR
    albedo = lerp(IN.color.rgb, albedo * IN.color.rgb, tex.a * IN.color.a);
#endif
    o.Albedo = albedo;
    o.Alpha = tex.a * _Color.a;
    o.Gloss = 1;
#if defined(TOON_SPEC_MASK) || defined(TOON_RIM_MASK)
    fixed mask1 = tex2D(_Mask1, IN.uv_MainTex).r;
  #ifdef TOON_SPEC_MASK
    o.Gloss = mask1;
  #endif
#else
    fixed mask1 = 1;
#endif
    half3 emission = 0;
#ifdef TOON_RIM
    half rim = smoothstep(_RimMin, _RimMax, 1.0 - saturate(dot(normalize(IN.viewDir), o.Normal)));
    emission += rim * mask1 * _RimColor.rgb * _RimColor.a;
#endif
#ifdef TOON_EMISSION
  #ifdef TOON_EMISSION_MASK
    emission += tex2D(_Mask2, IN.uv_MainTex).rgb * _EmissionColor.a * _EmissionColor.rgb;
  #else
    emission += _EmissionColor.a * _EmissionColor.rgb;
  #endif
#endif
    o.Emission = emission;
}

// Underwater / environment tint (base pass only).
void ToonFinal(Input IN, SurfaceOutput o, inout fixed4 color)
{
#ifndef UNITY_PASS_FORWARDADD
    float3 wp = IN.worldPos;
    float range = _EnvironmentFogParams.y - _EnvironmentFogParams.x;
    if (_WaterGlobalAlpha <= 0 || range == 0) return;
    float f = ToonSmooth01(saturate((distance(wp, _WorldSpaceCameraPos) - _EnvironmentFogParams.x) / range));
    float2 map = mul(_WorldToMapspace, float4(wp, 1)).xz;
    float2 w = map * _WaterParams.z + _Time.x * 36.5;
    float wave = (sin(w.x) + cos(w.y)) * 0.25 + 0.5;
    float waterHeight = wave * _WaterParams.y * 0.5 + _WaterParams.x;
#ifdef OCEAN_REGION_LOCAL
    // localized fog (e.g. a hot tub): only inside the box, with depth measured from its top
    float3 boxOut = abs(wp - _LocalizedFogCenter) - _LocalizedFogExtents;
    float boxDist = length(max(boxOut, 0)) + min(max(boxOut.x, max(boxOut.y, boxOut.z)), 0);
    float inside = boxDist <= 0.000001 ? 1.0 : 0.0;
    float depth = inside * min(f * -_EnvironmentFogParams.w, wp.y - (_LocalizedFogCenter.y + _LocalizedFogExtents.y));
#else
    float depth = min(wp.y < waterHeight ? f * -_EnvironmentFogParams.w : 99999.0, wp.y - waterHeight);
#endif
    float maskF = _EnvironmentFogParams.z > 0 ? saturate(f / _EnvironmentFogParams.z) : (f > 0 ? 1.0 : 0.0);
    float amount = min(ToonSmooth01(maskF), ToonSmooth01(saturate(depth * -999.9999)));
    if (amount <= 0) return;
    float tintU = _EnvironmentFogParams.w != 0 ? saturate(depth / -_EnvironmentFogParams.w) : 1.0;
    float4 tint = tex2D(_TintTexture, float2(ToonSmooth01(tintU), 0)) * _WaterTint;
    color.rgb = lerp(color.rgb, tint.rgb, amount * tint.a * _WaterGlobalAlpha);
#endif
}

#endif
