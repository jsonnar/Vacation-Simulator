Shader "Custom/Toon Customizer Icon" {
    Properties {
        [TCP2HeaderHelp(BASE, Base Properties)] _Color ("Face Color", Color) = (1, 1, 1, 1)
        _Color2 ("Hair Color", Color) = (1, 1, 1, 1)
        _MainTex ("Main Texture", 2D) = "white" {}
        [TCP2Separator] [TCP2Header(RAMP SETTINGS)] _RampThreshold ("Ramp Threshold", Range(0, 1)) = 0.2
        _RampSmooth ("Ramp Smoothing", Range(0.001, 1)) = 0.8
        [TCP2Separator] [Enum(UnityEngine.Rendering.CullMode)] _Cull ("Cull", Float) = 2
        [Header(Stencil)] _Stencil ("Stencil ID [0;255]", Float) = 0
        [Enum(UnityEngine.Rendering.CompareFunction)] _StencilComp ("Stencil Comparison", Float) = 3
        [Enum(UnityEngine.Rendering.StencilOp)] _StencilOp ("Stencil Operation", Float) = 0
        [Enum(Off,0,On,1)] _ZWrite ("ZWrite", Float) = 1
        [Enum(UnityEngine.Rendering.CompareFunction)] _ZTest ("ZTest", Float) = 4
        [HideInInspector] __dummy__ ("unused", Float) = 0
    }
    SubShader {
        Tags {
            "QUEUE"="Transparent"
            "RenderType"="Transparent"
        }
        Pass {
            Name "FORWARD"
            Blend SrcAlpha OneMinusSrcAlpha
            ZTest [_ZTest]
            ZWrite [_ZWrite]
            Cull [_Cull]
            Stencil {
                Ref [_Stencil]
                Comp [_StencilComp]
                Pass [_StencilOp]
                Fail Keep
                ZFail Keep
            }
            Tags {
                "LIGHTMODE"="FORWARDBASE"
                "QUEUE"="Transparent"
                "RenderType"="Transparent"
                "SHADOWSUPPORT"="true"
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
            float4 _HColor;
            float4 _SColor;
            float _LightmapShadowOffset;
            float _RampThreshold;
            float _RampSmooth;
            float4 _Color;
            float4 _Color2;
            sampler2D _TintTexture;
            sampler2D _MainTex;
            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float4 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
                float4 tangent : TANGENT;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float4 texcoord3 : TEXCOORD3;
                float3 texcoord4 : TEXCOORD4;
                float4 texcoord6 : TEXCOORD6;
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
                o.texcoord6 = float4(0.0, 0.0, 0.0, 0.0);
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
                tmp4 = _Color2 - _Color;
                tmp4 = tmp3.xxxx * tmp4 + _Color;
                o.sv_target.w = tmp3.w * tmp4.w;
                tmp2.w = unity_ProbeVolumeParams.x == 1.0;
                if (tmp2.w) {
                    tmp3.x = unity_ProbeVolumeParams.y == 1.0;
                    tmp3.yzw = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp3.yzw = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp3.yzw;
                    tmp3.yzw = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp3.yzw;
                    tmp3.yzw = tmp3.yzw + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp3.xyz = tmp3.xxx ? tmp3.yzw : inp.texcoord2.xyz;
                    tmp3.xyz = tmp3.xyz - unity_ProbeVolumeMin;
                    tmp3.yzw = tmp3.xyz * unity_ProbeVolumeSizeInv;
                    tmp3.y = tmp3.y * 0.25 + 0.75;
                    tmp4.w = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp3.x = max(tmp3.y, tmp4.w);
                    tmp3 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp3.xzw);
                } else {
                    tmp3 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp3.x = saturate(dot(tmp3, unity_OcclusionMaskSelector));
                if (tmp2.w) {
                    tmp3.y = unity_ProbeVolumeParams.y == 1.0;
                    tmp5.xyz = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp5.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp5.xyz;
                    tmp5.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp5.xyz;
                    tmp5.xyz = tmp5.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp3.yzw = tmp3.yyy ? tmp5.xyz : inp.texcoord2.xyz;
                    tmp3.yzw = tmp3.yzw - unity_ProbeVolumeMin;
                    tmp5.yzw = tmp3.yzw * unity_ProbeVolumeSizeInv;
                    tmp3.y = tmp5.y * 0.25;
                    tmp3.z = unity_ProbeVolumeParams.z * 0.5;
                    tmp3.w = -unity_ProbeVolumeParams.z * 0.5 + 0.25;
                    tmp3.y = max(tmp3.z, tmp3.y);
                    tmp5.x = min(tmp3.w, tmp3.y);
                    tmp6 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp5.xzw);
                    tmp3.yzw = tmp5.xzw + float3(0.25, 0.0, 0.0);
                    tmp7 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp3.yzw);
                    tmp3.yzw = tmp5.xzw + float3(0.5, 0.0, 0.0);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp3.yzw);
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
                tmp3.yzw = tmp6.xyz + inp.texcoord4.xyz;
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
                    tmp4.w = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp5.x = max(tmp2.w, tmp4.w);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp5.xzw);
                } else {
                    tmp5 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp2.w = saturate(dot(tmp5, unity_OcclusionMaskSelector));
                tmp2.w = saturate(tmp2.w + _LightmapShadowOffset);
                tmp5.xyz = saturate(_LightColor0.xyz * tmp3.xxx + _LightmapShadowOffset.xxx);
                tmp3.x = dot(inp.texcoord1.xyz, inp.texcoord1.xyz);
                tmp3.x = rsqrt(tmp3.x);
                tmp6.xyz = tmp3.xxx * inp.texcoord1.xyz;
                tmp3.x = dot(tmp6.xyz, _WorldSpaceLightPos0.xyz);
                tmp3 = max(tmp3, float4(0.0, 0.0, 0.0, 0.0));
                tmp4.w = -_RampSmooth * 0.5 + _RampThreshold;
                tmp5.w = _RampSmooth * 0.5 + _RampThreshold;
                tmp5.w = tmp5.w - tmp4.w;
                tmp3.x = tmp3.x - tmp4.w;
                tmp4.w = 1.0 / tmp5.w;
                tmp3.x = saturate(tmp3.x * tmp4.w);
                tmp4.w = tmp3.x * -2.0 + 3.0;
                tmp3.x = tmp3.x * tmp3.x;
                tmp3.x = tmp3.x * tmp4.w;
                tmp2.w = tmp2.w * tmp3.x;
                tmp7.xyz = _SColor.xyz - _HColor.xyz;
                tmp7.xyz = _SColor.www * tmp7.xyz + _HColor.xyz;
                tmp8.xyz = _HColor.xyz - tmp7.xyz;
                tmp7.xyz = tmp2.www * tmp8.xyz + tmp7.xyz;
                tmp8.xyz = tmp4.xyz * _LightColor0.xyz;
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
                tmp0.xyz = tmp0.xxx * tmp5.xyz;
                tmp0.xyz = tmp3.yzw * tmp7.xyz + tmp0.xyz;
                tmp1.xyz = tmp3.yzw * tmp4.xyz;
                tmp0.xyz = tmp8.xyz * tmp0.xyz + tmp1.xyz;
                tmp0.w = tmp1.w * _WaterGlobalAlpha;
                tmp1.xyz = tmp2.xyz - tmp0.xyz;
                o.sv_target.xyz = tmp0.www * tmp1.xyz + tmp0.xyz;
                return o;
            }
            
            #else
            float4 _MainTex_ST;
            float4 _WaterTint;
            float4 _WaterParams;
            float4 _EnvironmentFogParams;
            float _WaterGlobalAlpha;
            float4 _HColor;
            float4 _SColor;
            float _LightmapShadowOffset;
            float _RampThreshold;
            float _RampSmooth;
            float4x4 _WorldToMapspace;
            float4 _Color;
            float4 _Color2;
            sampler2D _TintTexture;
            sampler2D _MainTex;
            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float4 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
                float4 tangent : TANGENT;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float4 texcoord3 : TEXCOORD3;
                float3 texcoord4 : TEXCOORD4;
                float4 texcoord6 : TEXCOORD6;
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
                o.texcoord6 = float4(0.0, 0.0, 0.0, 0.0);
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
                tmp4 = _Color2 - _Color;
                tmp4 = tmp3.xxxx * tmp4 + _Color;
                o.sv_target.w = tmp3.w * tmp4.w;
                tmp2.w = unity_ProbeVolumeParams.x == 1.0;
                if (tmp2.w) {
                    tmp3.x = unity_ProbeVolumeParams.y == 1.0;
                    tmp3.yzw = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp3.yzw = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp3.yzw;
                    tmp3.yzw = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp3.yzw;
                    tmp3.yzw = tmp3.yzw + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp3.xyz = tmp3.xxx ? tmp3.yzw : inp.texcoord2.xyz;
                    tmp3.xyz = tmp3.xyz - unity_ProbeVolumeMin;
                    tmp3.yzw = tmp3.xyz * unity_ProbeVolumeSizeInv;
                    tmp3.y = tmp3.y * 0.25 + 0.75;
                    tmp4.w = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp3.x = max(tmp3.y, tmp4.w);
                    tmp3 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp3.xzw);
                } else {
                    tmp3 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp3.x = saturate(dot(tmp3, unity_OcclusionMaskSelector));
                if (tmp2.w) {
                    tmp3.y = unity_ProbeVolumeParams.y == 1.0;
                    tmp5.xyz = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp5.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp5.xyz;
                    tmp5.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp5.xyz;
                    tmp5.xyz = tmp5.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp3.yzw = tmp3.yyy ? tmp5.xyz : inp.texcoord2.xyz;
                    tmp3.yzw = tmp3.yzw - unity_ProbeVolumeMin;
                    tmp5.yzw = tmp3.yzw * unity_ProbeVolumeSizeInv;
                    tmp3.y = tmp5.y * 0.25;
                    tmp3.z = unity_ProbeVolumeParams.z * 0.5;
                    tmp3.w = -unity_ProbeVolumeParams.z * 0.5 + 0.25;
                    tmp3.y = max(tmp3.z, tmp3.y);
                    tmp5.x = min(tmp3.w, tmp3.y);
                    tmp6 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp5.xzw);
                    tmp3.yzw = tmp5.xzw + float3(0.25, 0.0, 0.0);
                    tmp7 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp3.yzw);
                    tmp3.yzw = tmp5.xzw + float3(0.5, 0.0, 0.0);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp3.yzw);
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
                tmp3.yzw = tmp6.xyz + inp.texcoord4.xyz;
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
                    tmp4.w = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp5.x = max(tmp2.w, tmp4.w);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp5.xzw);
                } else {
                    tmp5 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp2.w = saturate(dot(tmp5, unity_OcclusionMaskSelector));
                tmp2.w = saturate(tmp2.w + _LightmapShadowOffset);
                tmp5.xyz = saturate(_LightColor0.xyz * tmp3.xxx + _LightmapShadowOffset.xxx);
                tmp3.x = dot(inp.texcoord1.xyz, inp.texcoord1.xyz);
                tmp3.x = rsqrt(tmp3.x);
                tmp6.xyz = tmp3.xxx * inp.texcoord1.xyz;
                tmp3.x = dot(tmp6.xyz, _WorldSpaceLightPos0.xyz);
                tmp3 = max(tmp3, float4(0.0, 0.0, 0.0, 0.0));
                tmp4.w = -_RampSmooth * 0.5 + _RampThreshold;
                tmp5.w = _RampSmooth * 0.5 + _RampThreshold;
                tmp5.w = tmp5.w - tmp4.w;
                tmp3.x = tmp3.x - tmp4.w;
                tmp4.w = 1.0 / tmp5.w;
                tmp3.x = saturate(tmp3.x * tmp4.w);
                tmp4.w = tmp3.x * -2.0 + 3.0;
                tmp3.x = tmp3.x * tmp3.x;
                tmp3.x = tmp3.x * tmp4.w;
                tmp2.w = tmp2.w * tmp3.x;
                tmp7.xyz = _SColor.xyz - _HColor.xyz;
                tmp7.xyz = _SColor.www * tmp7.xyz + _HColor.xyz;
                tmp8.xyz = _HColor.xyz - tmp7.xyz;
                tmp7.xyz = tmp2.www * tmp8.xyz + tmp7.xyz;
                tmp8.xyz = tmp4.xyz * _LightColor0.xyz;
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
                tmp0.xyz = tmp0.xxx * tmp5.xyz;
                tmp0.xyz = tmp3.yzw * tmp7.xyz + tmp0.xyz;
                tmp1.xyz = tmp3.yzw * tmp4.xyz;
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
            Blend One One
            ZTest [_ZTest]
            ZWrite Off
            Cull [_Cull]
            Stencil {
                Ref [_Stencil]
                Comp [_StencilComp]
                Pass [_StencilOp]
                Fail Keep
                ZFail Keep
            }
            Tags {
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
            float4 _Color2;
            sampler2D _MainTex;
            sampler2D _LightTexture0;
            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float4 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
                float4 tangent : TANGENT;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float4 texcoord3 : TEXCOORD3;
                float3 texcoord4 : TEXCOORD4;
                float4 texcoord5 : TEXCOORD5;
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
                o.texcoord5 = float4(0.0, 0.0, 0.0, 0.0);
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
                tmp4 = _Color2 - _Color;
                tmp4 = tmp3.xxxx * tmp4 + _Color;
                o.sv_target.w = tmp3.w * tmp4.w;
                tmp3.xyz = inp.texcoord2.yyy * unity_WorldToLight._m01_m11_m21;
                tmp3.xyz = unity_WorldToLight._m00_m10_m20 * inp.texcoord2.xxx + tmp3.xyz;
                tmp3.xyz = unity_WorldToLight._m02_m12_m22 * inp.texcoord2.zzz + tmp3.xyz;
                tmp3.xyz = tmp3.xyz + unity_WorldToLight._m03_m13_m23;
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
                tmp2.w = dot(tmp3.xyz, tmp3.xyz);
                tmp3 = tex2D(_LightTexture0, tmp2.ww);
                tmp1.w = tmp1.w * tmp3.x;
                tmp3.xyz = tmp1.www * _LightColor0.xyz;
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
                tmp4.xyz = tmp3.xyz * tmp4.xyz;
                tmp4.xyz = tmp6.xyz * tmp4.xyz;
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
                tmp0.xyz = tmp0.xxx * tmp3.xyz;
                o.sv_target.xyz = tmp0.xyz * tmp4.xyz;
                return o;
            }
            
            ENDCG
        }
        Pass {
            Name "ShadowCaster"
            LOD 80
            Blend SrcAlpha OneMinusSrcAlpha
            ZTest [_ZTest]
            ZWrite [_ZWrite]
            Cull [_Cull]
            Stencil {
                Ref [_Stencil]
                Comp [_StencilComp]
                Pass [_StencilOp]
                Fail Keep
                ZFail Keep
            }
            Tags {
                "LIGHTMODE"="SHADOWCASTER"
                "QUEUE"="Transparent"
                "RenderType"="Transparent"
                "SHADOWSUPPORT"="true"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float4 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                tmp0.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp0.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp0.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp1 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp1 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp1;
                tmp1 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp1;
                tmp1 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp1;
                tmp2.xyz = -tmp1.xyz * _WorldSpaceLightPos0.www + _WorldSpaceLightPos0.xyz;
                tmp0.w = dot(tmp2.xyz, tmp2.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp2.xyz = tmp0.www * tmp2.xyz;
                tmp0.w = dot(tmp0.xyz, tmp2.xyz);
                tmp0.w = -tmp0.w * tmp0.w + 1.0;
                tmp0.w = sqrt(tmp0.w);
                tmp0.w = tmp0.w * unity_LightShadowBias.z;
                tmp0.xyz = -tmp0.xyz * tmp0.www + tmp1.xyz;
                tmp0.w = unity_LightShadowBias.z != 0.0;
                tmp0.xyz = tmp0.www ? tmp0.xyz : tmp1.xyz;
                tmp2 = tmp0.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp2 = unity_MatrixVP._m00_m10_m20_m30 * tmp0.xxxx + tmp2;
                tmp0 = unity_MatrixVP._m02_m12_m22_m32 * tmp0.zzzz + tmp2;
                tmp0 = unity_MatrixVP._m03_m13_m23_m33 * tmp1.wwww + tmp0;
                tmp1.x = unity_LightShadowBias.x / tmp0.w;
                tmp1.x = min(tmp1.x, 0.0);
                tmp1.x = max(tmp1.x, -1.0);
                tmp0.z = tmp0.z + tmp1.x;
                tmp1.x = min(tmp0.w, tmp0.z);
                o.position.xyw = tmp0.xyw;
                tmp0.x = tmp1.x - tmp0.z;
                o.position.z = unity_LightShadowBias.y * tmp0.x + tmp0.z;
                return o;
            }
            
            struct fout
            {
                float4 sv_target : SV_Target;
            };
            
            fout frag(v2f inp)
            {
                fout o;
                o.sv_target = float4(0.0, 0.0, 0.0, 0.0);
                return o;
            }
            
            ENDCG
        }
    }
    Fallback "Diffuse"
}


