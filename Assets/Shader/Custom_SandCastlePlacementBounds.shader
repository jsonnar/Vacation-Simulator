Shader "Custom/SandCastlePlacementBounds" {
    Properties {
        [TCP2HeaderHelp(BASE, Base Properties)] _Color ("Color", Color) = (1, 1, 1, 1)
        _MainTex ("Main Texture", 2D) = "white" {}
        [TCP2Separator] [TCP2Header(RAMP SETTINGS)] _RampThreshold ("Ramp Threshold", Range(0, 1)) = 0.2
        _RampSmooth ("Ramp Smoothing", Range(0.001, 1)) = 0.8
        [TCP2Separator] [Header(Masks)] [NoScaleOffset] _Mask2 ("Mask 2 (Emission)", 2D) = "white" {}
        [TCP2Separator] [TCP2HeaderHelp(EMISSION, Emission)] [HDR] _EmissionColor ("Emission Color", Color) = (1, 1, 1, 1)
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
            Cull Off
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
            float4 _WaterTint;
            float4 _EnvironmentFogParams;
            float3 _LocalizedFogCenter;
            float3 _LocalizedFogExtents;
            float _WaterGlobalAlpha;
            float4 _EmissionColor;
            float4 _HColor;
            float4 _SColor;
            float _RampThreshold;
            float _RampSmooth;
            float4 _Color;
            sampler2D _TintTexture;
            sampler2D _MainTex;
            sampler2D _Mask2;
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
                float2 texcoord : TEXCOORD;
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
            
            fout frag(v2f inp, float facing : VFACE)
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
                tmp0.x = facing > 0 ? 1.0 : -1.0;
                tmp0.yzw = _WorldSpaceCameraPos - inp.texcoord2.xyz;
                tmp1.x = dot(tmp0.yzw, tmp0.yzw);
                tmp1.x = rsqrt(tmp1.x);
                tmp1.yzw = tmp0.yzw * tmp1.xxx;
                tmp2.xyz = inp.texcoord3.xyz - _WorldSpaceCameraPos;
                tmp2.x = dot(tmp2.xyz, tmp2.xyz);
                tmp2.x = sqrt(tmp2.x);
                tmp2.y = _EnvironmentFogParams.y - _EnvironmentFogParams.x;
                tmp2.x = tmp2.x - _EnvironmentFogParams.x;
                tmp2.y = 1.0 / tmp2.y;
                tmp2.x = saturate(tmp2.y * tmp2.x);
                tmp2.y = tmp2.x * -2.0 + 3.0;
                tmp2.x = tmp2.x * tmp2.x;
                tmp2.x = tmp2.x * tmp2.y;
                tmp2.yzw = inp.texcoord3.xyz - _LocalizedFogCenter;
                tmp2.yzw = abs(tmp2.yzw) - _LocalizedFogExtents;
                tmp3.xyz = max(tmp2.yzw, float3(0.0, 0.0, 0.0));
                tmp3.x = dot(tmp3.xyz, tmp3.xyz);
                tmp3.x = sqrt(tmp3.x);
                tmp2.z = max(tmp2.w, tmp2.z);
                tmp2.y = max(tmp2.z, tmp2.y);
                tmp2.y = min(tmp2.y, 0.0);
                tmp2.y = tmp2.y + tmp3.x;
                tmp2.z = _LocalizedFogCenter.y + _LocalizedFogExtents.y;
                tmp2.y = tmp2.y <= 0.000001;
                tmp2.y = uint1(tmp2.y) & uint1(1);
                tmp2.z = inp.texcoord3.y - tmp2.z;
                tmp2.z = tmp2.y * tmp2.z;
                tmp2.w = tmp2.x * -_EnvironmentFogParams.w;
                tmp2.z = min(tmp2.w, tmp2.z);
                tmp2.y = tmp2.y * tmp2.z;
                tmp2.z = 1.0 / _EnvironmentFogParams.z;
                tmp2.x = saturate(tmp2.z * tmp2.x);
                tmp2.z = tmp2.x * -2.0 + 3.0;
                tmp2.x = tmp2.x * tmp2.x;
                tmp2.x = tmp2.x * tmp2.z;
                tmp2.z = saturate(tmp2.y * -999.9999);
                tmp2.w = tmp2.z * -2.0 + 3.0;
                tmp2.z = tmp2.z * tmp2.z;
                tmp2.z = tmp2.z * tmp2.w;
                tmp2.x = min(tmp2.z, tmp2.x);
                tmp2.z = tmp2.x > 0.0;
                if (tmp2.z) {
                    tmp2.z = 1.0 / -_EnvironmentFogParams.w;
                    tmp2.y = saturate(tmp2.z * tmp2.y);
                    tmp2.z = tmp2.y * -2.0 + 3.0;
                    tmp2.y = tmp2.y * tmp2.y;
                    tmp3.x = tmp2.y * tmp2.z;
                    tmp3.y = 0.0;
                    tmp3 = tex2D(_TintTexture, tmp3.xy);
                    tmp3 = tmp3 * _WaterTint;
                } else {
                    tmp3 = float4(0.0, 0.0, 0.0, 0.0);
                }
                tmp2.x = tmp2.x * tmp3.w;
                tmp4 = tex2D(_MainTex, inp.texcoord.xy);
                tmp5 = tex2D(_Mask2, inp.texcoord.xy);
                tmp2.yzw = tmp4.xyz * _Color.xyz;
                o.sv_target.w = tmp4.w * _Color.w;
                tmp3.w = tmp5.x * _EmissionColor.w;
                tmp4.x = unity_ProbeVolumeParams.x == 1.0;
                if (tmp4.x) {
                    tmp4.y = unity_ProbeVolumeParams.y == 1.0;
                    tmp5.xyz = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp5.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp5.xyz;
                    tmp5.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp5.xyz;
                    tmp5.xyz = tmp5.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp4.yzw = tmp4.yyy ? tmp5.xyz : inp.texcoord2.xyz;
                    tmp4.yzw = tmp4.yzw - unity_ProbeVolumeMin;
                    tmp5.yzw = tmp4.yzw * unity_ProbeVolumeSizeInv;
                    tmp4.y = tmp5.y * 0.25 + 0.75;
                    tmp4.z = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp5.x = max(tmp4.z, tmp4.y);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp5.xzw);
                } else {
                    tmp5 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp4.y = saturate(dot(tmp5, unity_OcclusionMaskSelector));
                tmp5.xyz = tmp4.yyy * _LightColor0.xyz;
                if (tmp4.x) {
                    tmp4.x = unity_ProbeVolumeParams.y == 1.0;
                    tmp6.xyz = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp6.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp6.xyz;
                    tmp6.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp6.xyz;
                    tmp6.xyz = tmp6.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp4.xzw = tmp4.xxx ? tmp6.xyz : inp.texcoord2.xyz;
                    tmp4.xzw = tmp4.xzw - unity_ProbeVolumeMin;
                    tmp6.yzw = tmp4.xzw * unity_ProbeVolumeSizeInv;
                    tmp4.x = tmp6.y * 0.25;
                    tmp4.z = unity_ProbeVolumeParams.z * 0.5;
                    tmp4.w = -unity_ProbeVolumeParams.z * 0.5 + 0.25;
                    tmp4.x = max(tmp4.z, tmp4.x);
                    tmp6.x = min(tmp4.w, tmp4.x);
                    tmp7 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp6.xzw);
                    tmp4.xzw = tmp6.xzw + float3(0.25, 0.0, 0.0);
                    tmp8 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp4.xzw);
                    tmp4.xzw = tmp6.xzw + float3(0.5, 0.0, 0.0);
                    tmp6 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp4.xzw);
                    tmp9.xyz = inp.texcoord1.xyz;
                    tmp9.w = 1.0;
                    tmp7.x = dot(tmp7, tmp9);
                    tmp7.y = dot(tmp8, tmp9);
                    tmp7.z = dot(tmp6, tmp9);
                } else {
                    tmp6.xyz = inp.texcoord1.xyz;
                    tmp6.w = 1.0;
                    tmp7.x = dot(unity_SHAr, tmp6);
                    tmp7.y = dot(unity_SHAg, tmp6);
                    tmp7.z = dot(unity_SHAb, tmp6);
                }
                tmp4.xzw = tmp7.xyz + inp.texcoord4.xyz;
                tmp4.xzw = max(tmp4.xzw, float3(0.0, 0.0, 0.0));
                tmp5.w = dot(inp.texcoord1.xyz, inp.texcoord1.xyz);
                tmp5.w = rsqrt(tmp5.w);
                tmp6.xyz = tmp5.www * inp.texcoord1.xyz;
                tmp6.w = tmp0.x * tmp6.z;
                tmp0.x = dot(tmp6.xyw, _WorldSpaceLightPos0.xyz);
                tmp0.x = max(tmp0.x, 0.0);
                tmp5.w = -_RampSmooth * 0.5 + _RampThreshold;
                tmp6.z = _RampSmooth * 0.5 + _RampThreshold;
                tmp6.z = tmp6.z - tmp5.w;
                tmp0.x = tmp0.x - tmp5.w;
                tmp5.w = 1.0 / tmp6.z;
                tmp0.x = saturate(tmp0.x * tmp5.w);
                tmp5.w = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp5.w;
                tmp0.x = tmp4.y * tmp0.x;
                tmp7.xyz = _SColor.xyz - _HColor.xyz;
                tmp7.xyz = _SColor.www * tmp7.xyz + _HColor.xyz;
                tmp8.xyz = _HColor.xyz - tmp7.xyz;
                tmp7.xyz = tmp0.xxx * tmp8.xyz + tmp7.xyz;
                tmp8.xyz = tmp2.yzw * _LightColor0.xyz;
                tmp8.xyz = tmp7.xyz * tmp8.xyz;
                tmp0.xyz = tmp0.yzw * tmp1.xxx + _WorldSpaceLightPos0.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = max(tmp0.w, 0.001);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp0.w = dot(tmp6.xyw, tmp1.yzw);
                tmp1.x = tmp0.w < 0.0;
                tmp0.w = 0.00001 - tmp0.w;
                tmp9.xyz = tmp1.yzw * tmp0.www + tmp6.xyw;
                tmp6.xyz = tmp1.xxx ? tmp9.xyz : tmp6.xyw;
                tmp0.w = saturate(dot(tmp6.xyz, tmp1.yzw));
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
                tmp0.xyz = tmp0.xxx * tmp5.xyz;
                tmp0.xyz = tmp4.xzw * tmp7.xyz + tmp0.xyz;
                tmp1.xyz = tmp2.yzw * tmp4.xzw;
                tmp0.xyz = tmp8.xyz * tmp0.xyz + tmp1.xyz;
                tmp0.w = tmp2.x * _WaterGlobalAlpha;
                tmp1.xyz = tmp3.xyz - tmp0.xyz;
                tmp0.xyz = tmp0.www * tmp1.xyz + tmp0.xyz;
                o.sv_target.xyz = tmp3.www * _EmissionColor.xyz + tmp0.xyz;
                return o;
            }
            
            #else
            float4 _MainTex_ST;
            float4 _WaterTint;
            float4 _WaterParams;
            float4 _EnvironmentFogParams;
            float _WaterGlobalAlpha;
            float4 _EmissionColor;
            float4 _HColor;
            float4 _SColor;
            float _RampThreshold;
            float _RampSmooth;
            float4x4 _WorldToMapspace;
            float4 _Color;
            sampler2D _TintTexture;
            sampler2D _MainTex;
            sampler2D _Mask2;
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
                float2 texcoord : TEXCOORD;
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
            
            fout frag(v2f inp, float facing : VFACE)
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
                tmp0.x = facing > 0 ? 1.0 : -1.0;
                tmp0.yzw = _WorldSpaceCameraPos - inp.texcoord2.xyz;
                tmp1.x = dot(tmp0.yzw, tmp0.yzw);
                tmp1.x = rsqrt(tmp1.x);
                tmp1.yzw = tmp0.yzw * tmp1.xxx;
                tmp2.xyz = inp.texcoord3.xyz - _WorldSpaceCameraPos;
                tmp2.x = dot(tmp2.xyz, tmp2.xyz);
                tmp2.x = sqrt(tmp2.x);
                tmp2.y = _EnvironmentFogParams.y - _EnvironmentFogParams.x;
                tmp2.x = tmp2.x - _EnvironmentFogParams.x;
                tmp2.y = 1.0 / tmp2.y;
                tmp2.x = saturate(tmp2.y * tmp2.x);
                tmp2.y = tmp2.x * -2.0 + 3.0;
                tmp2.x = tmp2.x * tmp2.x;
                tmp2.x = tmp2.x * tmp2.y;
                tmp2.yz = inp.texcoord3.yy * _WorldToMapspace._m01_m21;
                tmp2.yz = _WorldToMapspace._m00_m20 * inp.texcoord3.xx + tmp2.yz;
                tmp2.yz = _WorldToMapspace._m02_m22 * inp.texcoord3.zz + tmp2.yz;
                tmp2.yz = tmp2.yz + _WorldToMapspace._m03_m23;
                tmp2.w = _Time.x * 36.5;
                tmp2.yz = tmp2.yz * _WaterParams.zz + tmp2.ww;
                tmp2.y = sin(tmp2.y);
                tmp2.z = cos(tmp2.z);
                tmp2.z = tmp2.z - tmp2.y;
                tmp2.y = tmp2.z * 0.5 + tmp2.y;
                tmp2.y = tmp2.y * 0.5 + 0.5;
                tmp2.y = tmp2.y * 0.5;
                tmp2.y = tmp2.y * _WaterParams.y + _WaterParams.x;
                tmp2.z = inp.texcoord3.y - tmp2.y;
                tmp2.y = inp.texcoord3.y < tmp2.y;
                tmp2.w = tmp2.x * -_EnvironmentFogParams.w;
                tmp2.y = tmp2.y ? tmp2.w : 99999.0;
                tmp2.y = min(tmp2.y, tmp2.z);
                tmp2.z = 1.0 / _EnvironmentFogParams.z;
                tmp2.x = saturate(tmp2.z * tmp2.x);
                tmp2.z = tmp2.x * -2.0 + 3.0;
                tmp2.x = tmp2.x * tmp2.x;
                tmp2.x = tmp2.x * tmp2.z;
                tmp2.z = saturate(tmp2.y * -999.9999);
                tmp2.w = tmp2.z * -2.0 + 3.0;
                tmp2.z = tmp2.z * tmp2.z;
                tmp2.z = tmp2.z * tmp2.w;
                tmp2.x = min(tmp2.z, tmp2.x);
                tmp2.z = tmp2.x > 0.0;
                if (tmp2.z) {
                    tmp2.z = 1.0 / -_EnvironmentFogParams.w;
                    tmp2.y = saturate(tmp2.z * tmp2.y);
                    tmp2.z = tmp2.y * -2.0 + 3.0;
                    tmp2.y = tmp2.y * tmp2.y;
                    tmp3.x = tmp2.y * tmp2.z;
                    tmp3.y = 0.0;
                    tmp3 = tex2D(_TintTexture, tmp3.xy);
                    tmp3 = tmp3 * _WaterTint;
                } else {
                    tmp3 = float4(0.0, 0.0, 0.0, 0.0);
                }
                tmp2.x = tmp2.x * tmp3.w;
                tmp4 = tex2D(_MainTex, inp.texcoord.xy);
                tmp5 = tex2D(_Mask2, inp.texcoord.xy);
                tmp2.yzw = tmp4.xyz * _Color.xyz;
                o.sv_target.w = tmp4.w * _Color.w;
                tmp3.w = tmp5.x * _EmissionColor.w;
                tmp4.x = unity_ProbeVolumeParams.x == 1.0;
                if (tmp4.x) {
                    tmp4.y = unity_ProbeVolumeParams.y == 1.0;
                    tmp5.xyz = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp5.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp5.xyz;
                    tmp5.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp5.xyz;
                    tmp5.xyz = tmp5.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp4.yzw = tmp4.yyy ? tmp5.xyz : inp.texcoord2.xyz;
                    tmp4.yzw = tmp4.yzw - unity_ProbeVolumeMin;
                    tmp5.yzw = tmp4.yzw * unity_ProbeVolumeSizeInv;
                    tmp4.y = tmp5.y * 0.25 + 0.75;
                    tmp4.z = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp5.x = max(tmp4.z, tmp4.y);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp5.xzw);
                } else {
                    tmp5 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp4.y = saturate(dot(tmp5, unity_OcclusionMaskSelector));
                tmp5.xyz = tmp4.yyy * _LightColor0.xyz;
                if (tmp4.x) {
                    tmp4.x = unity_ProbeVolumeParams.y == 1.0;
                    tmp6.xyz = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp6.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp6.xyz;
                    tmp6.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp6.xyz;
                    tmp6.xyz = tmp6.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp4.xzw = tmp4.xxx ? tmp6.xyz : inp.texcoord2.xyz;
                    tmp4.xzw = tmp4.xzw - unity_ProbeVolumeMin;
                    tmp6.yzw = tmp4.xzw * unity_ProbeVolumeSizeInv;
                    tmp4.x = tmp6.y * 0.25;
                    tmp4.z = unity_ProbeVolumeParams.z * 0.5;
                    tmp4.w = -unity_ProbeVolumeParams.z * 0.5 + 0.25;
                    tmp4.x = max(tmp4.z, tmp4.x);
                    tmp6.x = min(tmp4.w, tmp4.x);
                    tmp7 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp6.xzw);
                    tmp4.xzw = tmp6.xzw + float3(0.25, 0.0, 0.0);
                    tmp8 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp4.xzw);
                    tmp4.xzw = tmp6.xzw + float3(0.5, 0.0, 0.0);
                    tmp6 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp4.xzw);
                    tmp9.xyz = inp.texcoord1.xyz;
                    tmp9.w = 1.0;
                    tmp7.x = dot(tmp7, tmp9);
                    tmp7.y = dot(tmp8, tmp9);
                    tmp7.z = dot(tmp6, tmp9);
                } else {
                    tmp6.xyz = inp.texcoord1.xyz;
                    tmp6.w = 1.0;
                    tmp7.x = dot(unity_SHAr, tmp6);
                    tmp7.y = dot(unity_SHAg, tmp6);
                    tmp7.z = dot(unity_SHAb, tmp6);
                }
                tmp4.xzw = tmp7.xyz + inp.texcoord4.xyz;
                tmp4.xzw = max(tmp4.xzw, float3(0.0, 0.0, 0.0));
                tmp5.w = dot(inp.texcoord1.xyz, inp.texcoord1.xyz);
                tmp5.w = rsqrt(tmp5.w);
                tmp6.xyz = tmp5.www * inp.texcoord1.xyz;
                tmp6.w = tmp0.x * tmp6.z;
                tmp0.x = dot(tmp6.xyw, _WorldSpaceLightPos0.xyz);
                tmp0.x = max(tmp0.x, 0.0);
                tmp5.w = -_RampSmooth * 0.5 + _RampThreshold;
                tmp6.z = _RampSmooth * 0.5 + _RampThreshold;
                tmp6.z = tmp6.z - tmp5.w;
                tmp0.x = tmp0.x - tmp5.w;
                tmp5.w = 1.0 / tmp6.z;
                tmp0.x = saturate(tmp0.x * tmp5.w);
                tmp5.w = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp5.w;
                tmp0.x = tmp4.y * tmp0.x;
                tmp7.xyz = _SColor.xyz - _HColor.xyz;
                tmp7.xyz = _SColor.www * tmp7.xyz + _HColor.xyz;
                tmp8.xyz = _HColor.xyz - tmp7.xyz;
                tmp7.xyz = tmp0.xxx * tmp8.xyz + tmp7.xyz;
                tmp8.xyz = tmp2.yzw * _LightColor0.xyz;
                tmp8.xyz = tmp7.xyz * tmp8.xyz;
                tmp0.xyz = tmp0.yzw * tmp1.xxx + _WorldSpaceLightPos0.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = max(tmp0.w, 0.001);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp0.w = dot(tmp6.xyw, tmp1.yzw);
                tmp1.x = tmp0.w < 0.0;
                tmp0.w = 0.00001 - tmp0.w;
                tmp9.xyz = tmp1.yzw * tmp0.www + tmp6.xyw;
                tmp6.xyz = tmp1.xxx ? tmp9.xyz : tmp6.xyw;
                tmp0.w = saturate(dot(tmp6.xyz, tmp1.yzw));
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
                tmp0.xyz = tmp0.xxx * tmp5.xyz;
                tmp0.xyz = tmp4.xzw * tmp7.xyz + tmp0.xyz;
                tmp1.xyz = tmp2.yzw * tmp4.xzw;
                tmp0.xyz = tmp8.xyz * tmp0.xyz + tmp1.xyz;
                tmp0.w = tmp2.x * _WaterGlobalAlpha;
                tmp1.xyz = tmp3.xyz - tmp0.xyz;
                tmp0.xyz = tmp0.www * tmp1.xyz + tmp0.xyz;
                o.sv_target.xyz = tmp3.www * _EmissionColor.xyz + tmp0.xyz;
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
            Cull Off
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
            float4x4 unity_WorldToLight;
            float4 _HColor;
            float _RampThreshold;
            float _RampSmooth;
            float4 _Color;
            sampler2D _MainTex;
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
                float2 texcoord : TEXCOORD;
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
            
            fout frag(v2f inp, float facing : VFACE)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                float4 tmp4;
                float4 tmp5;
                float4 tmp6;
                tmp0.x = facing > 0 ? 1.0 : -1.0;
                tmp0.yzw = _WorldSpaceLightPos0.xyz - inp.texcoord2.xyz;
                tmp1.x = dot(tmp0.yzw, tmp0.yzw);
                tmp1.x = rsqrt(tmp1.x);
                tmp1.yzw = tmp0.yzw * tmp1.xxx;
                tmp2.xyz = _WorldSpaceCameraPos - inp.texcoord2.xyz;
                tmp2.w = dot(tmp2.xyz, tmp2.xyz);
                tmp2.w = rsqrt(tmp2.w);
                tmp2.xyz = tmp2.www * tmp2.xyz;
                tmp3 = tex2D(_MainTex, inp.texcoord.xy);
                tmp3.xyz = tmp3.xyz * _Color.xyz;
                o.sv_target.w = tmp3.w * _Color.w;
                tmp4.xyz = inp.texcoord2.yyy * unity_WorldToLight._m01_m11_m21;
                tmp4.xyz = unity_WorldToLight._m00_m10_m20 * inp.texcoord2.xxx + tmp4.xyz;
                tmp4.xyz = unity_WorldToLight._m02_m12_m22 * inp.texcoord2.zzz + tmp4.xyz;
                tmp4.xyz = tmp4.xyz + unity_WorldToLight._m03_m13_m23;
                tmp2.w = unity_ProbeVolumeParams.x == 1.0;
                if (tmp2.w) {
                    tmp2.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp5.xyz = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp5.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp5.xyz;
                    tmp5.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp5.xyz;
                    tmp5.xyz = tmp5.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp5.xyz = tmp2.www ? tmp5.xyz : inp.texcoord2.xyz;
                    tmp5.xyz = tmp5.xyz - unity_ProbeVolumeMin;
                    tmp5.yzw = tmp5.xyz * unity_ProbeVolumeSizeInv;
                    tmp2.w = tmp5.y * 0.25 + 0.75;
                    tmp3.w = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp5.x = max(tmp2.w, tmp3.w);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp5.xzw);
                } else {
                    tmp5 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp2.w = saturate(dot(tmp5, unity_OcclusionMaskSelector));
                tmp3.w = dot(tmp4.xyz, tmp4.xyz);
                tmp4 = tex2D(_LightTexture0, tmp3.ww);
                tmp2.w = tmp2.w * tmp4.x;
                tmp4.xyz = tmp2.www * _LightColor0.xyz;
                tmp2.w = dot(inp.texcoord1.xyz, inp.texcoord1.xyz);
                tmp2.w = rsqrt(tmp2.w);
                tmp5.xyz = tmp2.www * inp.texcoord1.xyz;
                tmp5.w = tmp0.x * tmp5.z;
                tmp0.x = dot(tmp5.xyw, tmp1.yzw);
                tmp0.x = max(tmp0.x, 0.0);
                tmp2.w = -_RampSmooth * 0.5 + _RampThreshold;
                tmp3.w = _RampSmooth * 0.5 + _RampThreshold;
                tmp3.w = tmp3.w - tmp2.w;
                tmp0.x = tmp0.x - tmp2.w;
                tmp2.w = 1.0 / tmp3.w;
                tmp0.x = saturate(tmp0.x * tmp2.w);
                tmp2.w = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp2.w;
                tmp6.xyz = tmp0.xxx * _HColor.xyz;
                tmp3.xyz = tmp3.xyz * tmp4.xyz;
                tmp3.xyz = tmp6.xyz * tmp3.xyz;
                tmp0.xyz = tmp0.yzw * tmp1.xxx + tmp2.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = max(tmp0.w, 0.001);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp0.w = dot(tmp5.xyw, tmp2.xyz);
                tmp1.x = tmp0.w < 0.0;
                tmp0.w = 0.00001 - tmp0.w;
                tmp6.xyz = tmp2.xyz * tmp0.www + tmp5.xyw;
                tmp5.xyz = tmp1.xxx ? tmp6.xyz : tmp5.xyw;
                tmp0.w = saturate(dot(tmp5.xyz, tmp2.xyz));
                tmp1.x = saturate(dot(tmp5.xyz, tmp1.yzw));
                tmp0.x = saturate(dot(tmp1.yzw, tmp0.xyz));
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
                o.sv_target.xyz = tmp0.xyz * tmp3.xyz;
                return o;
            }
            
            ENDCG
        }
    }
    Fallback "Diffuse"
}


