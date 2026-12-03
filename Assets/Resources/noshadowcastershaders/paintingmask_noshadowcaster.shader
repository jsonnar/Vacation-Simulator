Shader "Coconut/PaintingMask_NoShadowCaster" {
    Properties {
        [TCP2HeaderHelp(BASE, Base Properties)] _Color ("Color", Color) = (1, 1, 1, 1)
        _MainTex ("Main Texture", 2D) = "white" {}
        [Header(Texture Blending (Texture Map))] _TexBlendMap ("Texture Blending Map", 2D) = "black" {}
        [Space] _BlendTex1 ("Texture 1 (a)", 2D) = "white" {}
        [Toggle] _BlendTex1Rotated180 ("Rotate 180 degrees", Float) = 0
        [TCP2Separator] [TCP2Header(RAMP SETTINGS)] _RampThreshold ("Ramp Threshold", Range(0, 1)) = 0.2
        _RampSmooth ("Ramp Smoothing", Range(0.001, 1)) = 0.8
        [TCP2Separator] [TCP2HeaderHelp(TRANSPARENCY)] [Enum(UnityEngine.Rendering.BlendMode)] _SrcBlendTCP2 ("Blending Source", Float) = 5
        [Enum(UnityEngine.Rendering.BlendMode)] _DstBlendTCP2 ("Blending Dest", Float) = 10
        [HideInInspector] __dummy__ ("unused", Float) = 0
    }
    SubShader {
        Tags {
            "IGNOREPROJECTOR"="true"
            "QUEUE"="Transparent"
            "RenderType"="Transparent"
        }
        Pass {
            Name "FORWARD"
            Blend SrcAlpha OneMinusSrcAlpha
            ColorMask RGB
            ZWrite Off
            Tags {
                "IGNOREPROJECTOR"="true"
                "LIGHTMODE"="FORWARDBASE"
                "QUEUE"="Transparent"
                "RenderType"="Transparent"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            #include "Lighting.cginc"
            #pragma multi_compile __ OCEAN_REGION_LOCAL
            #if defined(OCEAN_REGION_LOCAL)
            float4 _MainTex_ST;
            float4 _TexBlendMap_ST;
            float4 _WaterTint;
            float4 _EnvironmentFogParams;
            float3 _LocalizedFogCenter;
            float3 _LocalizedFogExtents;
            float _WaterGlobalAlpha;
            float4 _BlendTex1_ST;
            float _BlendTex1Rotated180;
            float4 _HColor;
            float4 _SColor;
            float _RampThreshold;
            float _RampSmooth;
            float4 _Color;
            sampler2D _TintTexture;
            sampler2D _MainTex;
            sampler2D _TexBlendMap;
            sampler2D _BlendTex1;
            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float4 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float4 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float4 texcoord3 : TEXCOORD3;
                float3 texcoord4 : TEXCOORD4;
                float4 texcoord7 : TEXCOORD7;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp1 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp0;
                tmp2 = tmp1.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp2 = unity_MatrixVP._m00_m10_m20_m30 * tmp1.xxxx + tmp2;
                tmp2 = unity_MatrixVP._m02_m12_m22_m32 * tmp1.zzzz + tmp2;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp1.wwww + tmp2;
                o.texcoord.xy = v.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
                o.texcoord.zw = v.texcoord.xy * _TexBlendMap_ST.xy + _TexBlendMap_ST.zw;
                tmp1.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp1.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp1.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp1.w = dot(tmp1.xyz, tmp1.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp1.xyz = tmp1.www * tmp1.xyz;
                o.texcoord1.xyz = tmp1.xyz;
                o.texcoord2.xyz = tmp0.xyz;
                o.texcoord3 = tmp0;
                tmp0.x = tmp1.y * tmp1.y;
                tmp0.x = tmp1.x * tmp1.x + -tmp0.x;
                tmp1 = tmp1.yzzx * tmp1.xyzz;
                tmp2.x = dot(unity_SHBr, tmp1);
                tmp2.y = dot(unity_SHBg, tmp1);
                tmp2.z = dot(unity_SHBb, tmp1);
                o.texcoord4.xyz = unity_SHC.xyz * tmp0.xxx + tmp2.xyz;
                o.texcoord7 = float4(0.0, 0.0, 0.0, 0.0);
                return o;
            }
            
            struct fout
            {
                float4 sv_target : SV_Target;
            };
            
            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                float4 tmp4;
                float4 tmp5;
                float4 tmp6;
                float4 tmp7;
                float4 tmp8;
                float4 tmp9;
                tmp0.xyz = _WorldSpaceCameraPos - inp.texcoord2.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp1.xyz = tmp0.www * tmp0.xyz;
                tmp2.xyz = inp.texcoord3.xyz - _WorldSpaceCameraPos;
                tmp1.w = dot(tmp2.xyz, tmp2.xyz);
                tmp1.w = sqrt(tmp1.w);
                tmp2.x = _EnvironmentFogParams.y - _EnvironmentFogParams.x;
                tmp1.w = tmp1.w - _EnvironmentFogParams.x;
                tmp2.x = 1.0 / tmp2.x;
                tmp1.w = saturate(tmp1.w * tmp2.x);
                tmp2.x = tmp1.w * -2.0 + 3.0;
                tmp1.w = tmp1.w * tmp1.w;
                tmp1.w = tmp1.w * tmp2.x;
                tmp2.xyz = inp.texcoord3.xyz - _LocalizedFogCenter;
                tmp2.xyz = abs(tmp2.xyz) - _LocalizedFogExtents;
                tmp3.xyz = max(tmp2.xyz, float3(0.0, 0.0, 0.0));
                tmp2.w = dot(tmp3.xyz, tmp3.xyz);
                tmp2.w = sqrt(tmp2.w);
                tmp2.y = max(tmp2.z, tmp2.y);
                tmp2.x = max(tmp2.y, tmp2.x);
                tmp2.x = min(tmp2.x, 0.0);
                tmp2.x = tmp2.x + tmp2.w;
                tmp2.y = _LocalizedFogCenter.y + _LocalizedFogExtents.y;
                tmp2.x = tmp2.x <= 0.000001;
                tmp2.x = uint1(tmp2.x) & uint1(1);
                tmp2.y = inp.texcoord3.y - tmp2.y;
                tmp2.y = tmp2.x * tmp2.y;
                tmp2.z = tmp1.w * -_EnvironmentFogParams.w;
                tmp2.y = min(tmp2.z, tmp2.y);
                tmp2.x = tmp2.x * tmp2.y;
                tmp2.y = 1.0 / _EnvironmentFogParams.z;
                tmp1.w = saturate(tmp1.w * tmp2.y);
                tmp2.y = tmp1.w * -2.0 + 3.0;
                tmp1.w = tmp1.w * tmp1.w;
                tmp1.w = tmp1.w * tmp2.y;
                tmp2.y = saturate(tmp2.x * -999.9999);
                tmp2.z = tmp2.y * -2.0 + 3.0;
                tmp2.y = tmp2.y * tmp2.y;
                tmp2.y = tmp2.y * tmp2.z;
                tmp1.w = min(tmp1.w, tmp2.y);
                tmp2.y = tmp1.w > 0.0;
                if (tmp2.y) {
                    tmp2.y = 1.0 / -_EnvironmentFogParams.w;
                    tmp2.x = saturate(tmp2.y * tmp2.x);
                    tmp2.y = tmp2.x * -2.0 + 3.0;
                    tmp2.x = tmp2.x * tmp2.x;
                    tmp2.x = tmp2.x * tmp2.y;
                    tmp2.y = 0.0;
                    tmp2 = tex2D(_TintTexture, tmp2.xy);
                    tmp2 = tmp2 * _WaterTint;
                } else {
                    tmp2 = float4(0.0, 0.0, 0.0, 0.0);
                }
                tmp1.w = tmp1.w * tmp2.w;
                tmp3 = tex2D(_MainTex, inp.texcoord.xy);
                tmp2.w = _BlendTex1Rotated180 == 1.0;
                tmp4.xy = float2(1.0, 1.0) - inp.texcoord.xy;
                tmp4.xy = tmp2.ww ? tmp4.xy : inp.texcoord.xy;
                tmp5 = tex2D(_TexBlendMap, inp.texcoord.zw);
                tmp4.zw = tmp4.xy * _BlendTex1_ST.xy + _BlendTex1_ST.zw;
                tmp6 = tex2D(_BlendTex1, tmp4.zw);
                tmp2.w = tmp5.w * tmp6.w;
                tmp6.xyz = tmp6.xyz - tmp3.xyz;
                tmp3.xyz = tmp2.www * tmp6.xyz + tmp3.xyz;
                tmp4.xy = tmp4.xy * float2(128.0, 128.0);
                tmp4.xy = trunc(tmp4.xy);
                tmp4.xy = tmp4.xy * float2(0.0078125, 0.0078125);
                tmp4 = tex2D(_BlendTex1, tmp4.xy);
                tmp4.xyz = tmp4.xyz - tmp3.xyz;
                tmp3.xyz = tmp5.xxx * tmp4.xyz + tmp3.xyz;
                tmp2.w = tmp3.y + tmp3.x;
                tmp2.w = tmp3.z + tmp2.w;
                tmp4.xyz = tmp2.www * float3(0.3333333, 0.3333333, 0.3333333) + -tmp3.xyz;
                tmp3.xyz = tmp5.yyy * tmp4.xyz + tmp3.xyz;
                tmp3.xyz = tmp3.xyz * _Color.xyz;
                o.sv_target.w = tmp3.w * _Color.w;
                tmp2.w = unity_ProbeVolumeParams.x == 1.0;
                if (tmp2.w) {
                    tmp3.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp4.xyz = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp4.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp4.xyz;
                    tmp4.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp4.xyz;
                    tmp4.xyz = tmp4.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp4.xyz = tmp3.www ? tmp4.xyz : inp.texcoord2.xyz;
                    tmp4.xyz = tmp4.xyz - unity_ProbeVolumeMin;
                    tmp4.yzw = tmp4.xyz * unity_ProbeVolumeSizeInv;
                    tmp3.w = tmp4.y * 0.25 + 0.75;
                    tmp4.y = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp4.x = max(tmp3.w, tmp4.y);
                    tmp4 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp4.xzw);
                } else {
                    tmp4 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp3.w = saturate(dot(tmp4, unity_OcclusionMaskSelector));
                tmp4.xyz = tmp3.www * _LightColor0.xyz;
                if (tmp2.w) {
                    tmp2.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp5.xyz = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp5.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp5.xyz;
                    tmp5.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp5.xyz;
                    tmp5.xyz = tmp5.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp5.xyz = tmp2.www ? tmp5.xyz : inp.texcoord2.xyz;
                    tmp5.xyz = tmp5.xyz - unity_ProbeVolumeMin;
                    tmp5.yzw = tmp5.xyz * unity_ProbeVolumeSizeInv;
                    tmp2.w = tmp5.y * 0.25;
                    tmp4.w = unity_ProbeVolumeParams.z * 0.5;
                    tmp5.y = -unity_ProbeVolumeParams.z * 0.5 + 0.25;
                    tmp2.w = max(tmp2.w, tmp4.w);
                    tmp5.x = min(tmp5.y, tmp2.w);
                    tmp6 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp5.xzw);
                    tmp7.xyz = tmp5.xzw + float3(0.25, 0.0, 0.0);
                    tmp7 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp7.xyz);
                    tmp5.xyz = tmp5.xzw + float3(0.5, 0.0, 0.0);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp5.xyz);
                    tmp8.xyz = inp.texcoord1.xyz;
                    tmp8.w = 1.0;
                    tmp6.x = dot(tmp6, tmp8);
                    tmp6.y = dot(tmp7, tmp8);
                    tmp6.z = dot(tmp5, tmp8);
                } else {
                    tmp5.xyz = inp.texcoord1.xyz;
                    tmp5.w = 1.0;
                    tmp6.x = dot(unity_SHAr, tmp5);
                    tmp6.y = dot(unity_SHAg, tmp5);
                    tmp6.z = dot(unity_SHAb, tmp5);
                }
                tmp5.xyz = tmp6.xyz + inp.texcoord4.xyz;
                tmp5.xyz = max(tmp5.xyz, float3(0.0, 0.0, 0.0));
                tmp2.w = dot(inp.texcoord1.xyz, inp.texcoord1.xyz);
                tmp2.w = rsqrt(tmp2.w);
                tmp6.xyz = tmp2.www * inp.texcoord1.xyz;
                tmp2.w = dot(tmp6.xyz, _WorldSpaceLightPos0.xyz);
                tmp2.w = max(tmp2.w, 0.0);
                tmp4.w = -_RampSmooth * 0.5 + _RampThreshold;
                tmp5.w = _RampSmooth * 0.5 + _RampThreshold;
                tmp5.w = tmp5.w - tmp4.w;
                tmp2.w = tmp2.w - tmp4.w;
                tmp4.w = 1.0 / tmp5.w;
                tmp2.w = saturate(tmp2.w * tmp4.w);
                tmp4.w = tmp2.w * -2.0 + 3.0;
                tmp2.w = tmp2.w * tmp2.w;
                tmp2.w = tmp2.w * tmp4.w;
                tmp2.w = tmp3.w * tmp2.w;
                tmp7.xyz = _SColor.xyz - _HColor.xyz;
                tmp7.xyz = _SColor.www * tmp7.xyz + _HColor.xyz;
                tmp8.xyz = _HColor.xyz - tmp7.xyz;
                tmp7.xyz = tmp2.www * tmp8.xyz + tmp7.xyz;
                tmp8.xyz = tmp3.xyz * _LightColor0.xyz;
                tmp8.xyz = tmp7.xyz * tmp8.xyz;
                tmp0.xyz = tmp0.xyz * tmp0.www + _WorldSpaceLightPos0.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = max(tmp0.w, 0.001);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp0.w = dot(tmp6.xyz, tmp1.xyz);
                tmp2.w = tmp0.w < 0.0;
                tmp0.w = 0.00001 - tmp0.w;
                tmp9.xyz = tmp1.xyz * tmp0.www + tmp6.xyz;
                tmp6.xyz = tmp2.www ? tmp9.xyz : tmp6.xyz;
                tmp0.w = saturate(dot(tmp6.xyz, tmp1.xyz));
                tmp1.x = saturate(dot(tmp6.xyz, _WorldSpaceLightPos0.xyz));
                tmp0.x = saturate(dot(_WorldSpaceLightPos0.xyz, tmp0.xyz));
                tmp0.x = dot(tmp0.xx, tmp0.xx);
                tmp0.x = tmp0.x - 0.5;
                tmp0.y = 1.0 - tmp1.x;
                tmp0.z = tmp0.y * tmp0.y;
                tmp0.z = tmp0.z * tmp0.z;
                tmp0.y = tmp0.y * tmp0.z;
                tmp0.y = tmp0.x * tmp0.y + 1.0;
                tmp0.z = 1.0 - tmp0.w;
                tmp0.w = tmp0.z * tmp0.z;
                tmp0.w = tmp0.w * tmp0.w;
                tmp0.z = tmp0.z * tmp0.w;
                tmp0.x = tmp0.x * tmp0.z + 1.0;
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.x = tmp1.x * tmp0.x;
                tmp0.xyz = tmp0.xxx * tmp4.xyz;
                tmp0.xyz = tmp5.xyz * tmp7.xyz + tmp0.xyz;
                tmp1.xyz = tmp3.xyz * tmp5.xyz;
                tmp0.xyz = tmp8.xyz * tmp0.xyz + tmp1.xyz;
                tmp0.w = tmp1.w * _WaterGlobalAlpha;
                tmp1.xyz = tmp2.xyz - tmp0.xyz;
                o.sv_target.xyz = tmp0.www * tmp1.xyz + tmp0.xyz;
                return o;
            }
            
            #else
            float4 _MainTex_ST;
            float4 _TexBlendMap_ST;
            float4 _WaterTint;
            float4 _WaterParams;
            float4 _EnvironmentFogParams;
            float _WaterGlobalAlpha;
            float4 _BlendTex1_ST;
            float _BlendTex1Rotated180;
            float4 _HColor;
            float4 _SColor;
            float _RampThreshold;
            float _RampSmooth;
            float4x4 _WorldToMapspace;
            float4 _Color;
            sampler2D _TintTexture;
            sampler2D _MainTex;
            sampler2D _TexBlendMap;
            sampler2D _BlendTex1;
            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float4 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float4 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float4 texcoord3 : TEXCOORD3;
                float3 texcoord4 : TEXCOORD4;
                float4 texcoord7 : TEXCOORD7;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp1 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp0;
                tmp2 = tmp1.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp2 = unity_MatrixVP._m00_m10_m20_m30 * tmp1.xxxx + tmp2;
                tmp2 = unity_MatrixVP._m02_m12_m22_m32 * tmp1.zzzz + tmp2;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp1.wwww + tmp2;
                o.texcoord.xy = v.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
                o.texcoord.zw = v.texcoord.xy * _TexBlendMap_ST.xy + _TexBlendMap_ST.zw;
                tmp1.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp1.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp1.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp1.w = dot(tmp1.xyz, tmp1.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp1.xyz = tmp1.www * tmp1.xyz;
                o.texcoord1.xyz = tmp1.xyz;
                o.texcoord2.xyz = tmp0.xyz;
                o.texcoord3 = tmp0;
                tmp0.x = tmp1.y * tmp1.y;
                tmp0.x = tmp1.x * tmp1.x + -tmp0.x;
                tmp1 = tmp1.yzzx * tmp1.xyzz;
                tmp2.x = dot(unity_SHBr, tmp1);
                tmp2.y = dot(unity_SHBg, tmp1);
                tmp2.z = dot(unity_SHBb, tmp1);
                o.texcoord4.xyz = unity_SHC.xyz * tmp0.xxx + tmp2.xyz;
                o.texcoord7 = float4(0.0, 0.0, 0.0, 0.0);
                return o;
            }
            
            struct fout
            {
                float4 sv_target : SV_Target;
            };
            
            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                float4 tmp4;
                float4 tmp5;
                float4 tmp6;
                float4 tmp7;
                float4 tmp8;
                float4 tmp9;
                tmp0.xyz = _WorldSpaceCameraPos - inp.texcoord2.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp1.xyz = tmp0.www * tmp0.xyz;
                tmp2.xyz = inp.texcoord3.xyz - _WorldSpaceCameraPos;
                tmp1.w = dot(tmp2.xyz, tmp2.xyz);
                tmp1.w = sqrt(tmp1.w);
                tmp2.x = _EnvironmentFogParams.y - _EnvironmentFogParams.x;
                tmp1.w = tmp1.w - _EnvironmentFogParams.x;
                tmp2.x = 1.0 / tmp2.x;
                tmp1.w = saturate(tmp1.w * tmp2.x);
                tmp2.x = tmp1.w * -2.0 + 3.0;
                tmp1.w = tmp1.w * tmp1.w;
                tmp1.w = tmp1.w * tmp2.x;
                tmp2.xy = inp.texcoord3.yy * _WorldToMapspace._m01_m21;
                tmp2.xy = _WorldToMapspace._m00_m20 * inp.texcoord3.xx + tmp2.xy;
                tmp2.xy = _WorldToMapspace._m02_m22 * inp.texcoord3.zz + tmp2.xy;
                tmp2.xy = tmp2.xy + _WorldToMapspace._m03_m23;
                tmp2.z = _Time.x * 36.5;
                tmp2.xy = tmp2.xy * _WaterParams.zz + tmp2.zz;
                tmp2.x = sin(tmp2.x);
                tmp2.y = cos(tmp2.y);
                tmp2.y = tmp2.y - tmp2.x;
                tmp2.x = tmp2.y * 0.5 + tmp2.x;
                tmp2.x = tmp2.x * 0.5 + 0.5;
                tmp2.x = tmp2.x * _WaterParams.y;
                tmp2.x = tmp2.x * 0.5 + _WaterParams.x;
                tmp2.y = inp.texcoord3.y - tmp2.x;
                tmp2.x = inp.texcoord3.y < tmp2.x;
                tmp2.z = tmp1.w * -_EnvironmentFogParams.w;
                tmp2.x = tmp2.x ? tmp2.z : 99999.0;
                tmp2.x = min(tmp2.x, tmp2.y);
                tmp2.y = 1.0 / _EnvironmentFogParams.z;
                tmp1.w = saturate(tmp1.w * tmp2.y);
                tmp2.y = tmp1.w * -2.0 + 3.0;
                tmp1.w = tmp1.w * tmp1.w;
                tmp1.w = tmp1.w * tmp2.y;
                tmp2.y = saturate(tmp2.x * -999.9999);
                tmp2.z = tmp2.y * -2.0 + 3.0;
                tmp2.y = tmp2.y * tmp2.y;
                tmp2.y = tmp2.y * tmp2.z;
                tmp1.w = min(tmp1.w, tmp2.y);
                tmp2.y = tmp1.w > 0.0;
                if (tmp2.y) {
                    tmp2.y = 1.0 / -_EnvironmentFogParams.w;
                    tmp2.x = saturate(tmp2.y * tmp2.x);
                    tmp2.y = tmp2.x * -2.0 + 3.0;
                    tmp2.x = tmp2.x * tmp2.x;
                    tmp2.x = tmp2.x * tmp2.y;
                    tmp2.y = 0.0;
                    tmp2 = tex2D(_TintTexture, tmp2.xy);
                    tmp2 = tmp2 * _WaterTint;
                } else {
                    tmp2 = float4(0.0, 0.0, 0.0, 0.0);
                }
                tmp1.w = tmp1.w * tmp2.w;
                tmp3 = tex2D(_MainTex, inp.texcoord.xy);
                tmp2.w = _BlendTex1Rotated180 == 1.0;
                tmp4.xy = float2(1.0, 1.0) - inp.texcoord.xy;
                tmp4.xy = tmp2.ww ? tmp4.xy : inp.texcoord.xy;
                tmp5 = tex2D(_TexBlendMap, inp.texcoord.zw);
                tmp4.zw = tmp4.xy * _BlendTex1_ST.xy + _BlendTex1_ST.zw;
                tmp6 = tex2D(_BlendTex1, tmp4.zw);
                tmp2.w = tmp5.w * tmp6.w;
                tmp6.xyz = tmp6.xyz - tmp3.xyz;
                tmp3.xyz = tmp2.www * tmp6.xyz + tmp3.xyz;
                tmp4.xy = tmp4.xy * float2(128.0, 128.0);
                tmp4.xy = trunc(tmp4.xy);
                tmp4.xy = tmp4.xy * float2(0.0078125, 0.0078125);
                tmp4 = tex2D(_BlendTex1, tmp4.xy);
                tmp4.xyz = tmp4.xyz - tmp3.xyz;
                tmp3.xyz = tmp5.xxx * tmp4.xyz + tmp3.xyz;
                tmp2.w = tmp3.y + tmp3.x;
                tmp2.w = tmp3.z + tmp2.w;
                tmp4.xyz = tmp2.www * float3(0.3333333, 0.3333333, 0.3333333) + -tmp3.xyz;
                tmp3.xyz = tmp5.yyy * tmp4.xyz + tmp3.xyz;
                tmp3.xyz = tmp3.xyz * _Color.xyz;
                o.sv_target.w = tmp3.w * _Color.w;
                tmp2.w = unity_ProbeVolumeParams.x == 1.0;
                if (tmp2.w) {
                    tmp3.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp4.xyz = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp4.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp4.xyz;
                    tmp4.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp4.xyz;
                    tmp4.xyz = tmp4.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp4.xyz = tmp3.www ? tmp4.xyz : inp.texcoord2.xyz;
                    tmp4.xyz = tmp4.xyz - unity_ProbeVolumeMin;
                    tmp4.yzw = tmp4.xyz * unity_ProbeVolumeSizeInv;
                    tmp3.w = tmp4.y * 0.25 + 0.75;
                    tmp4.y = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp4.x = max(tmp3.w, tmp4.y);
                    tmp4 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp4.xzw);
                } else {
                    tmp4 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp3.w = saturate(dot(tmp4, unity_OcclusionMaskSelector));
                tmp4.xyz = tmp3.www * _LightColor0.xyz;
                if (tmp2.w) {
                    tmp2.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp5.xyz = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp5.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp5.xyz;
                    tmp5.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp5.xyz;
                    tmp5.xyz = tmp5.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp5.xyz = tmp2.www ? tmp5.xyz : inp.texcoord2.xyz;
                    tmp5.xyz = tmp5.xyz - unity_ProbeVolumeMin;
                    tmp5.yzw = tmp5.xyz * unity_ProbeVolumeSizeInv;
                    tmp2.w = tmp5.y * 0.25;
                    tmp4.w = unity_ProbeVolumeParams.z * 0.5;
                    tmp5.y = -unity_ProbeVolumeParams.z * 0.5 + 0.25;
                    tmp2.w = max(tmp2.w, tmp4.w);
                    tmp5.x = min(tmp5.y, tmp2.w);
                    tmp6 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp5.xzw);
                    tmp7.xyz = tmp5.xzw + float3(0.25, 0.0, 0.0);
                    tmp7 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp7.xyz);
                    tmp5.xyz = tmp5.xzw + float3(0.5, 0.0, 0.0);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp5.xyz);
                    tmp8.xyz = inp.texcoord1.xyz;
                    tmp8.w = 1.0;
                    tmp6.x = dot(tmp6, tmp8);
                    tmp6.y = dot(tmp7, tmp8);
                    tmp6.z = dot(tmp5, tmp8);
                } else {
                    tmp5.xyz = inp.texcoord1.xyz;
                    tmp5.w = 1.0;
                    tmp6.x = dot(unity_SHAr, tmp5);
                    tmp6.y = dot(unity_SHAg, tmp5);
                    tmp6.z = dot(unity_SHAb, tmp5);
                }
                tmp5.xyz = tmp6.xyz + inp.texcoord4.xyz;
                tmp5.xyz = max(tmp5.xyz, float3(0.0, 0.0, 0.0));
                tmp2.w = dot(inp.texcoord1.xyz, inp.texcoord1.xyz);
                tmp2.w = rsqrt(tmp2.w);
                tmp6.xyz = tmp2.www * inp.texcoord1.xyz;
                tmp2.w = dot(tmp6.xyz, _WorldSpaceLightPos0.xyz);
                tmp2.w = max(tmp2.w, 0.0);
                tmp4.w = -_RampSmooth * 0.5 + _RampThreshold;
                tmp5.w = _RampSmooth * 0.5 + _RampThreshold;
                tmp5.w = tmp5.w - tmp4.w;
                tmp2.w = tmp2.w - tmp4.w;
                tmp4.w = 1.0 / tmp5.w;
                tmp2.w = saturate(tmp2.w * tmp4.w);
                tmp4.w = tmp2.w * -2.0 + 3.0;
                tmp2.w = tmp2.w * tmp2.w;
                tmp2.w = tmp2.w * tmp4.w;
                tmp2.w = tmp3.w * tmp2.w;
                tmp7.xyz = _SColor.xyz - _HColor.xyz;
                tmp7.xyz = _SColor.www * tmp7.xyz + _HColor.xyz;
                tmp8.xyz = _HColor.xyz - tmp7.xyz;
                tmp7.xyz = tmp2.www * tmp8.xyz + tmp7.xyz;
                tmp8.xyz = tmp3.xyz * _LightColor0.xyz;
                tmp8.xyz = tmp7.xyz * tmp8.xyz;
                tmp0.xyz = tmp0.xyz * tmp0.www + _WorldSpaceLightPos0.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = max(tmp0.w, 0.001);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp0.w = dot(tmp6.xyz, tmp1.xyz);
                tmp2.w = tmp0.w < 0.0;
                tmp0.w = 0.00001 - tmp0.w;
                tmp9.xyz = tmp1.xyz * tmp0.www + tmp6.xyz;
                tmp6.xyz = tmp2.www ? tmp9.xyz : tmp6.xyz;
                tmp0.w = saturate(dot(tmp6.xyz, tmp1.xyz));
                tmp1.x = saturate(dot(tmp6.xyz, _WorldSpaceLightPos0.xyz));
                tmp0.x = saturate(dot(_WorldSpaceLightPos0.xyz, tmp0.xyz));
                tmp0.x = dot(tmp0.xx, tmp0.xx);
                tmp0.x = tmp0.x - 0.5;
                tmp0.y = 1.0 - tmp1.x;
                tmp0.z = tmp0.y * tmp0.y;
                tmp0.z = tmp0.z * tmp0.z;
                tmp0.y = tmp0.y * tmp0.z;
                tmp0.y = tmp0.x * tmp0.y + 1.0;
                tmp0.z = 1.0 - tmp0.w;
                tmp0.w = tmp0.z * tmp0.z;
                tmp0.w = tmp0.w * tmp0.w;
                tmp0.z = tmp0.z * tmp0.w;
                tmp0.x = tmp0.x * tmp0.z + 1.0;
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.x = tmp1.x * tmp0.x;
                tmp0.xyz = tmp0.xxx * tmp4.xyz;
                tmp0.xyz = tmp5.xyz * tmp7.xyz + tmp0.xyz;
                tmp1.xyz = tmp3.xyz * tmp5.xyz;
                tmp0.xyz = tmp8.xyz * tmp0.xyz + tmp1.xyz;
                tmp0.w = tmp1.w * _WaterGlobalAlpha;
                tmp1.xyz = tmp2.xyz - tmp0.xyz;
                o.sv_target.xyz = tmp0.www * tmp1.xyz + tmp0.xyz;
                return o;
            }
            
            #endif
            ENDCG
        }
        Pass {
            Name "FORWARD"
            Blend SrcAlpha One
            ColorMask RGB
            ZWrite Off
            Tags {
                "IGNOREPROJECTOR"="true"
                "LIGHTMODE"="FORWARDADD"
                "QUEUE"="Transparent"
                "RenderType"="Transparent"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            #include "Lighting.cginc"
            float4 _MainTex_ST;
            float4 _TexBlendMap_ST;
            float4x4 unity_WorldToLight;
            float4 _BlendTex1_ST;
            float _BlendTex1Rotated180;
            float4 _HColor;
            float _RampThreshold;
            float _RampSmooth;
            float4 _Color;
            sampler2D _MainTex;
            sampler2D _TexBlendMap;
            sampler2D _BlendTex1;
            sampler2D _LightTexture0;
            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float4 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float4 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float4 texcoord3 : TEXCOORD3;
                float3 texcoord4 : TEXCOORD4;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp1 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp0;
                tmp2 = tmp1.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp2 = unity_MatrixVP._m00_m10_m20_m30 * tmp1.xxxx + tmp2;
                tmp2 = unity_MatrixVP._m02_m12_m22_m32 * tmp1.zzzz + tmp2;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp1.wwww + tmp2;
                o.texcoord.xy = v.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
                o.texcoord.zw = v.texcoord.xy * _TexBlendMap_ST.xy + _TexBlendMap_ST.zw;
                tmp1.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp1.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp1.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp1.w = dot(tmp1.xyz, tmp1.xyz);
                tmp1.w = rsqrt(tmp1.w);
                o.texcoord1.xyz = tmp1.www * tmp1.xyz;
                o.texcoord2.xyz = tmp0.xyz;
                o.texcoord3 = tmp0;
                tmp1.xyz = tmp0.yyy * unity_WorldToLight._m01_m11_m21;
                tmp1.xyz = unity_WorldToLight._m00_m10_m20 * tmp0.xxx + tmp1.xyz;
                tmp0.xyz = unity_WorldToLight._m02_m12_m22 * tmp0.zzz + tmp1.xyz;
                o.texcoord4.xyz = unity_WorldToLight._m03_m13_m23 * tmp0.www + tmp0.xyz;
                return o;
            }
            
            struct fout
            {
                float4 sv_target : SV_Target;
            };
            
            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                float4 tmp4;
                float4 tmp5;
                float4 tmp6;
                tmp0.xyz = _WorldSpaceLightPos0.xyz - inp.texcoord2.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp1.xyz = tmp0.www * tmp0.xyz;
                tmp2.xyz = _WorldSpaceCameraPos - inp.texcoord2.xyz;
                tmp1.w = dot(tmp2.xyz, tmp2.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp2.xyz = tmp1.www * tmp2.xyz;
                tmp3 = tex2D(_MainTex, inp.texcoord.xy);
                tmp1.w = _BlendTex1Rotated180 == 1.0;
                tmp4.xy = float2(1.0, 1.0) - inp.texcoord.xy;
                tmp4.xy = tmp1.ww ? tmp4.xy : inp.texcoord.xy;
                tmp5 = tex2D(_TexBlendMap, inp.texcoord.zw);
                tmp4.zw = tmp4.xy * _BlendTex1_ST.xy + _BlendTex1_ST.zw;
                tmp6 = tex2D(_BlendTex1, tmp4.zw);
                tmp1.w = tmp5.w * tmp6.w;
                tmp6.xyz = tmp6.xyz - tmp3.xyz;
                tmp3.xyz = tmp1.www * tmp6.xyz + tmp3.xyz;
                tmp4.xy = tmp4.xy * float2(128.0, 128.0);
                tmp4.xy = trunc(tmp4.xy);
                tmp4.xy = tmp4.xy * float2(0.0078125, 0.0078125);
                tmp4 = tex2D(_BlendTex1, tmp4.xy);
                tmp4.xyz = tmp4.xyz - tmp3.xyz;
                tmp3.xyz = tmp5.xxx * tmp4.xyz + tmp3.xyz;
                tmp1.w = tmp3.y + tmp3.x;
                tmp1.w = tmp3.z + tmp1.w;
                tmp4.xyz = tmp1.www * float3(0.3333333, 0.3333333, 0.3333333) + -tmp3.xyz;
                tmp3.xyz = tmp5.yyy * tmp4.xyz + tmp3.xyz;
                tmp3.xyz = tmp3.xyz * _Color.xyz;
                o.sv_target.w = tmp3.w * _Color.w;
                tmp4.xyz = inp.texcoord2.yyy * unity_WorldToLight._m01_m11_m21;
                tmp4.xyz = unity_WorldToLight._m00_m10_m20 * inp.texcoord2.xxx + tmp4.xyz;
                tmp4.xyz = unity_WorldToLight._m02_m12_m22 * inp.texcoord2.zzz + tmp4.xyz;
                tmp4.xyz = tmp4.xyz + unity_WorldToLight._m03_m13_m23;
                tmp1.w = unity_ProbeVolumeParams.x == 1.0;
                if (tmp1.w) {
                    tmp1.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp5.xyz = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp5.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp5.xyz;
                    tmp5.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp5.xyz;
                    tmp5.xyz = tmp5.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp5.xyz = tmp1.www ? tmp5.xyz : inp.texcoord2.xyz;
                    tmp5.xyz = tmp5.xyz - unity_ProbeVolumeMin;
                    tmp5.yzw = tmp5.xyz * unity_ProbeVolumeSizeInv;
                    tmp1.w = tmp5.y * 0.25 + 0.75;
                    tmp2.w = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp5.x = max(tmp1.w, tmp2.w);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp5.xzw);
                } else {
                    tmp5 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp1.w = saturate(dot(tmp5, unity_OcclusionMaskSelector));
                tmp2.w = dot(tmp4.xyz, tmp4.xyz);
                tmp4 = tex2D(_LightTexture0, tmp2.ww);
                tmp1.w = tmp1.w * tmp4.x;
                tmp4.xyz = tmp1.www * _LightColor0.xyz;
                tmp1.w = dot(inp.texcoord1.xyz, inp.texcoord1.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp5.xyz = tmp1.www * inp.texcoord1.xyz;
                tmp1.w = dot(tmp5.xyz, tmp1.xyz);
                tmp1.w = max(tmp1.w, 0.0);
                tmp2.w = -_RampSmooth * 0.5 + _RampThreshold;
                tmp3.w = _RampSmooth * 0.5 + _RampThreshold;
                tmp3.w = tmp3.w - tmp2.w;
                tmp1.w = tmp1.w - tmp2.w;
                tmp2.w = 1.0 / tmp3.w;
                tmp1.w = saturate(tmp1.w * tmp2.w);
                tmp2.w = tmp1.w * -2.0 + 3.0;
                tmp1.w = tmp1.w * tmp1.w;
                tmp1.w = tmp1.w * tmp2.w;
                tmp6.xyz = tmp1.www * _HColor.xyz;
                tmp3.xyz = tmp3.xyz * tmp4.xyz;
                tmp3.xyz = tmp6.xyz * tmp3.xyz;
                tmp0.xyz = tmp0.xyz * tmp0.www + tmp2.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = max(tmp0.w, 0.001);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp0.w = dot(tmp5.xyz, tmp2.xyz);
                tmp1.w = tmp0.w < 0.0;
                tmp0.w = 0.00001 - tmp0.w;
                tmp6.xyz = tmp2.xyz * tmp0.www + tmp5.xyz;
                tmp5.xyz = tmp1.www ? tmp6.xyz : tmp5.xyz;
                tmp0.w = saturate(dot(tmp5.xyz, tmp2.xyz));
                tmp1.w = saturate(dot(tmp5.xyz, tmp1.xyz));
                tmp0.x = saturate(dot(tmp1.xyz, tmp0.xyz));
                tmp0.x = dot(tmp0.xx, tmp0.xx);
                tmp0.x = tmp0.x - 0.5;
                tmp0.y = 1.0 - tmp1.w;
                tmp0.z = tmp0.y * tmp0.y;
                tmp0.z = tmp0.z * tmp0.z;
                tmp0.y = tmp0.y * tmp0.z;
                tmp0.y = tmp0.x * tmp0.y + 1.0;
                tmp0.z = 1.0 - tmp0.w;
                tmp0.w = tmp0.z * tmp0.z;
                tmp0.w = tmp0.w * tmp0.w;
                tmp0.z = tmp0.z * tmp0.w;
                tmp0.x = tmp0.x * tmp0.z + 1.0;
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.x = tmp1.w * tmp0.x;
                tmp0.xyz = tmp0.xxx * tmp4.xyz;
                o.sv_target.xyz = tmp0.xyz * tmp3.xyz;
                return o;
            }
            
            ENDCG
        }
    }
}


