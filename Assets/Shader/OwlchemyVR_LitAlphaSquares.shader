Shader "OwlchemyVR/LitAlphaSquares" {
    Properties {
        [TCP2HeaderHelp(BASE, Base Properties)] _Color ("Color", Color) = (1, 1, 1, 1)
        _MainTex ("Main Texture", 2D) = "white" {}
        _GridTex ("Grid Texture (RGBA)", 2D) = "white" {}
        [TCP2Separator] [TCP2Header(RAMP SETTINGS)] _RampThreshold ("Ramp Threshold", Range(0, 1)) = 0.5
        _RampSmooth ("Ramp Smoothing", Range(0.001, 1)) = 0.1
        [TCP2Separator] [TCP2HeaderHelp(SPECULAR, Specular)] _SpecColor ("Specular Color", Color) = (0.5, 0.5, 0.5, 1)
        _Shininess ("Shininess", Range(0, 2)) = 0.1
        [TCP2Separator] [HideInInspector] __dummy__ ("unused", Float) = 0
    }
    SubShader {
        Tags {
            "RenderType"="Opaque"
        }
        Pass {
            Name "FORWARD"
            Tags {
                "LIGHTMODE"="FORWARDBASE"
                "RenderType"="Opaque"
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
            float4 _GridTex_ST;
            float4 _WaterTint;
            float4 _EnvironmentFogParams;
            float3 _LocalizedFogCenter;
            float3 _LocalizedFogExtents;
            float _WaterGlobalAlpha;
            float _Shininess;
            float4 _HColor;
            float4 _SColor;
            float _RampThreshold;
            float _RampSmooth;
            float4 _Color;
            sampler2D _TintTexture;
            sampler2D _GridTex;
            sampler2D _MainTex;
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
                o.texcoord.zw = v.texcoord.xy * _GridTex_ST.xy + _GridTex_ST.zw;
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
                tmp0.xyz = _WorldSpaceCameraPos - inp.texcoord2.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp1.xyz = inp.texcoord3.xyz - _WorldSpaceCameraPos;
                tmp1.x = dot(tmp1.xyz, tmp1.xyz);
                tmp1.x = sqrt(tmp1.x);
                tmp1.y = _EnvironmentFogParams.y - _EnvironmentFogParams.x;
                tmp1.x = tmp1.x - _EnvironmentFogParams.x;
                tmp1.y = 1.0 / tmp1.y;
                tmp1.x = saturate(tmp1.y * tmp1.x);
                tmp1.y = tmp1.x * -2.0 + 3.0;
                tmp1.x = tmp1.x * tmp1.x;
                tmp1.x = tmp1.x * tmp1.y;
                tmp1.yzw = inp.texcoord3.xyz - _LocalizedFogCenter;
                tmp1.yzw = abs(tmp1.yzw) - _LocalizedFogExtents;
                tmp2.xyz = max(tmp1.yzw, float3(0.0, 0.0, 0.0));
                tmp2.x = dot(tmp2.xyz, tmp2.xyz);
                tmp2.x = sqrt(tmp2.x);
                tmp1.z = max(tmp1.w, tmp1.z);
                tmp1.y = max(tmp1.z, tmp1.y);
                tmp1.y = min(tmp1.y, 0.0);
                tmp1.y = tmp1.y + tmp2.x;
                tmp1.z = _LocalizedFogCenter.y + _LocalizedFogExtents.y;
                tmp1.y = tmp1.y <= 0.000001;
                tmp1.y = uint1(tmp1.y) & uint1(1);
                tmp1.z = inp.texcoord3.y - tmp1.z;
                tmp1.z = tmp1.y * tmp1.z;
                tmp1.w = tmp1.x * -_EnvironmentFogParams.w;
                tmp1.z = min(tmp1.w, tmp1.z);
                tmp1.y = tmp1.y * tmp1.z;
                tmp1.z = 1.0 / _EnvironmentFogParams.z;
                tmp1.x = saturate(tmp1.z * tmp1.x);
                tmp1.z = tmp1.x * -2.0 + 3.0;
                tmp1.x = tmp1.x * tmp1.x;
                tmp1.x = tmp1.x * tmp1.z;
                tmp1.z = saturate(tmp1.y * -999.9999);
                tmp1.w = tmp1.z * -2.0 + 3.0;
                tmp1.z = tmp1.z * tmp1.z;
                tmp1.z = tmp1.z * tmp1.w;
                tmp1.x = min(tmp1.z, tmp1.x);
                tmp1.z = tmp1.x > 0.0;
                if (tmp1.z) {
                    tmp1.z = 1.0 / -_EnvironmentFogParams.w;
                    tmp1.y = saturate(tmp1.z * tmp1.y);
                    tmp1.z = tmp1.y * -2.0 + 3.0;
                    tmp1.y = tmp1.y * tmp1.y;
                    tmp2.x = tmp1.y * tmp1.z;
                    tmp2.y = 0.0;
                    tmp2 = tex2D(_TintTexture, tmp2.xy);
                    tmp2 = tmp2 * _WaterTint;
                } else {
                    tmp2 = float4(0.0, 0.0, 0.0, 0.0);
                }
                tmp1.x = tmp1.x * tmp2.w;
                tmp3 = tex2D(_GridTex, inp.texcoord.zw);
                tmp4 = tex2D(_MainTex, inp.texcoord.xy);
                tmp1.y = tmp4.w * _Color.w;
                tmp4.xyz = tmp4.xyz * _Color.xyz + -tmp3.xyz;
                tmp1.yzw = tmp1.yyy * tmp4.xyz + tmp3.xyz;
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
                    tmp4.x = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp3.x = max(tmp3.y, tmp4.x);
                    tmp3 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp3.xzw);
                } else {
                    tmp3 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp3.x = saturate(dot(tmp3, unity_OcclusionMaskSelector));
                if (tmp2.w) {
                    tmp2.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp3.yzw = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp3.yzw = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp3.yzw;
                    tmp3.yzw = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp3.yzw;
                    tmp3.yzw = tmp3.yzw + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp3.yzw = tmp2.www ? tmp3.yzw : inp.texcoord2.xyz;
                    tmp3.yzw = tmp3.yzw - unity_ProbeVolumeMin;
                    tmp4.yzw = tmp3.yzw * unity_ProbeVolumeSizeInv;
                    tmp2.w = tmp4.y * 0.25;
                    tmp3.y = unity_ProbeVolumeParams.z * 0.5;
                    tmp3.z = -unity_ProbeVolumeParams.z * 0.5 + 0.25;
                    tmp2.w = max(tmp2.w, tmp3.y);
                    tmp4.x = min(tmp3.z, tmp2.w);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp4.xzw);
                    tmp3.yzw = tmp4.xzw + float3(0.25, 0.0, 0.0);
                    tmp6 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp3.yzw);
                    tmp3.yzw = tmp4.xzw + float3(0.5, 0.0, 0.0);
                    tmp4 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp3.yzw);
                    tmp7.xyz = inp.texcoord1.xyz;
                    tmp7.w = 1.0;
                    tmp5.x = dot(tmp5, tmp7);
                    tmp5.y = dot(tmp6, tmp7);
                    tmp5.z = dot(tmp4, tmp7);
                } else {
                    tmp4.xyz = inp.texcoord1.xyz;
                    tmp4.w = 1.0;
                    tmp5.x = dot(unity_SHAr, tmp4);
                    tmp5.y = dot(unity_SHAg, tmp4);
                    tmp5.z = dot(unity_SHAb, tmp4);
                }
                tmp3.yzw = tmp5.xyz + inp.texcoord4.xyz;
                tmp3.yzw = max(tmp3.yzw, float3(0.0, 0.0, 0.0));
                tmp2.w = dot(inp.texcoord1.xyz, inp.texcoord1.xyz);
                tmp2.w = rsqrt(tmp2.w);
                tmp4.xyz = tmp2.www * inp.texcoord1.xyz;
                tmp2.w = dot(tmp4.xyz, _WorldSpaceLightPos0.xyz);
                tmp2.w = max(tmp2.w, 0.0);
                tmp4.w = -_RampSmooth * 0.5 + _RampThreshold;
                tmp5.x = _RampSmooth * 0.5 + _RampThreshold;
                tmp5.x = tmp5.x - tmp4.w;
                tmp2.w = tmp2.w - tmp4.w;
                tmp4.w = 1.0 / tmp5.x;
                tmp2.w = saturate(tmp2.w * tmp4.w);
                tmp4.w = tmp2.w * -2.0 + 3.0;
                tmp2.w = tmp2.w * tmp2.w;
                tmp2.w = tmp2.w * tmp4.w;
                tmp2.w = tmp3.x * tmp2.w;
                tmp5.xyz = _SColor.xyz - _HColor.xyz;
                tmp5.xyz = _SColor.www * tmp5.xyz + _HColor.xyz;
                tmp6.xyz = _HColor.xyz - tmp5.xyz;
                tmp5.xyz = tmp2.www * tmp6.xyz + tmp5.xyz;
                tmp0.xyz = tmp0.xyz * tmp0.www + _WorldSpaceLightPos0.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp0.x = dot(tmp4.xyz, tmp0.xyz);
                tmp0.x = max(tmp0.x, 0.0);
                tmp0.y = _Shininess * 128.0;
                tmp0.x = log(tmp0.x);
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.x = pow(2.0, tmp0.x);
                tmp0.x = tmp0.x + tmp0.x;
                tmp0.x = tmp3.x * tmp0.x;
                tmp0.yzw = tmp1.yzw * _LightColor0.xyz;
                tmp4.xyz = _LightColor0.xyz * _SpecColor.xyz;
                tmp4.xyz = tmp0.xxx * tmp4.xyz;
                tmp0.xyz = tmp0.yzw * tmp5.xyz + tmp4.xyz;
                tmp0.xyz = tmp1.yzw * tmp3.yzw + tmp0.xyz;
                tmp0.w = tmp1.x * _WaterGlobalAlpha;
                tmp1.xyz = tmp2.xyz - tmp0.xyz;
                o.sv_target.xyz = tmp0.www * tmp1.xyz + tmp0.xyz;
                o.sv_target.w = 1.0;
                return o;
            }
            
            #else
            float4 _MainTex_ST;
            float4 _GridTex_ST;
            float4 _WaterTint;
            float4 _WaterParams;
            float4 _EnvironmentFogParams;
            float _WaterGlobalAlpha;
            float _Shininess;
            float4 _HColor;
            float4 _SColor;
            float _RampThreshold;
            float _RampSmooth;
            float4x4 _WorldToMapspace;
            float4 _Color;
            sampler2D _TintTexture;
            sampler2D _GridTex;
            sampler2D _MainTex;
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
                o.texcoord.zw = v.texcoord.xy * _GridTex_ST.xy + _GridTex_ST.zw;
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
                tmp0.xyz = _WorldSpaceCameraPos - inp.texcoord2.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp1.xyz = inp.texcoord3.xyz - _WorldSpaceCameraPos;
                tmp1.x = dot(tmp1.xyz, tmp1.xyz);
                tmp1.x = sqrt(tmp1.x);
                tmp1.y = _EnvironmentFogParams.y - _EnvironmentFogParams.x;
                tmp1.x = tmp1.x - _EnvironmentFogParams.x;
                tmp1.y = 1.0 / tmp1.y;
                tmp1.x = saturate(tmp1.y * tmp1.x);
                tmp1.y = tmp1.x * -2.0 + 3.0;
                tmp1.x = tmp1.x * tmp1.x;
                tmp1.x = tmp1.x * tmp1.y;
                tmp1.yz = inp.texcoord3.yy * _WorldToMapspace._m01_m21;
                tmp1.yz = _WorldToMapspace._m00_m20 * inp.texcoord3.xx + tmp1.yz;
                tmp1.yz = _WorldToMapspace._m02_m22 * inp.texcoord3.zz + tmp1.yz;
                tmp1.yz = tmp1.yz + _WorldToMapspace._m03_m23;
                tmp1.w = _Time.x * 36.5;
                tmp1.yz = tmp1.yz * _WaterParams.zz + tmp1.ww;
                tmp1.y = sin(tmp1.y);
                tmp1.z = cos(tmp1.z);
                tmp1.z = tmp1.z - tmp1.y;
                tmp1.y = tmp1.z * 0.5 + tmp1.y;
                tmp1.y = tmp1.y * 0.5 + 0.5;
                tmp1.y = tmp1.y * 0.5;
                tmp1.y = tmp1.y * _WaterParams.y + _WaterParams.x;
                tmp1.z = inp.texcoord3.y - tmp1.y;
                tmp1.y = inp.texcoord3.y < tmp1.y;
                tmp1.w = tmp1.x * -_EnvironmentFogParams.w;
                tmp1.y = tmp1.y ? tmp1.w : 99999.0;
                tmp1.y = min(tmp1.y, tmp1.z);
                tmp1.z = 1.0 / _EnvironmentFogParams.z;
                tmp1.x = saturate(tmp1.z * tmp1.x);
                tmp1.z = tmp1.x * -2.0 + 3.0;
                tmp1.x = tmp1.x * tmp1.x;
                tmp1.x = tmp1.x * tmp1.z;
                tmp1.z = saturate(tmp1.y * -999.9999);
                tmp1.w = tmp1.z * -2.0 + 3.0;
                tmp1.z = tmp1.z * tmp1.z;
                tmp1.z = tmp1.z * tmp1.w;
                tmp1.x = min(tmp1.z, tmp1.x);
                tmp1.z = tmp1.x > 0.0;
                if (tmp1.z) {
                    tmp1.z = 1.0 / -_EnvironmentFogParams.w;
                    tmp1.y = saturate(tmp1.z * tmp1.y);
                    tmp1.z = tmp1.y * -2.0 + 3.0;
                    tmp1.y = tmp1.y * tmp1.y;
                    tmp2.x = tmp1.y * tmp1.z;
                    tmp2.y = 0.0;
                    tmp2 = tex2D(_TintTexture, tmp2.xy);
                    tmp2 = tmp2 * _WaterTint;
                } else {
                    tmp2 = float4(0.0, 0.0, 0.0, 0.0);
                }
                tmp1.x = tmp1.x * tmp2.w;
                tmp3 = tex2D(_GridTex, inp.texcoord.zw);
                tmp4 = tex2D(_MainTex, inp.texcoord.xy);
                tmp1.y = tmp4.w * _Color.w;
                tmp4.xyz = tmp4.xyz * _Color.xyz + -tmp3.xyz;
                tmp1.yzw = tmp1.yyy * tmp4.xyz + tmp3.xyz;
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
                    tmp4.x = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp3.x = max(tmp3.y, tmp4.x);
                    tmp3 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp3.xzw);
                } else {
                    tmp3 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp3.x = saturate(dot(tmp3, unity_OcclusionMaskSelector));
                if (tmp2.w) {
                    tmp2.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp3.yzw = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp3.yzw = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp3.yzw;
                    tmp3.yzw = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp3.yzw;
                    tmp3.yzw = tmp3.yzw + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp3.yzw = tmp2.www ? tmp3.yzw : inp.texcoord2.xyz;
                    tmp3.yzw = tmp3.yzw - unity_ProbeVolumeMin;
                    tmp4.yzw = tmp3.yzw * unity_ProbeVolumeSizeInv;
                    tmp2.w = tmp4.y * 0.25;
                    tmp3.y = unity_ProbeVolumeParams.z * 0.5;
                    tmp3.z = -unity_ProbeVolumeParams.z * 0.5 + 0.25;
                    tmp2.w = max(tmp2.w, tmp3.y);
                    tmp4.x = min(tmp3.z, tmp2.w);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp4.xzw);
                    tmp3.yzw = tmp4.xzw + float3(0.25, 0.0, 0.0);
                    tmp6 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp3.yzw);
                    tmp3.yzw = tmp4.xzw + float3(0.5, 0.0, 0.0);
                    tmp4 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp3.yzw);
                    tmp7.xyz = inp.texcoord1.xyz;
                    tmp7.w = 1.0;
                    tmp5.x = dot(tmp5, tmp7);
                    tmp5.y = dot(tmp6, tmp7);
                    tmp5.z = dot(tmp4, tmp7);
                } else {
                    tmp4.xyz = inp.texcoord1.xyz;
                    tmp4.w = 1.0;
                    tmp5.x = dot(unity_SHAr, tmp4);
                    tmp5.y = dot(unity_SHAg, tmp4);
                    tmp5.z = dot(unity_SHAb, tmp4);
                }
                tmp3.yzw = tmp5.xyz + inp.texcoord4.xyz;
                tmp3.yzw = max(tmp3.yzw, float3(0.0, 0.0, 0.0));
                tmp2.w = dot(inp.texcoord1.xyz, inp.texcoord1.xyz);
                tmp2.w = rsqrt(tmp2.w);
                tmp4.xyz = tmp2.www * inp.texcoord1.xyz;
                tmp2.w = dot(tmp4.xyz, _WorldSpaceLightPos0.xyz);
                tmp2.w = max(tmp2.w, 0.0);
                tmp4.w = -_RampSmooth * 0.5 + _RampThreshold;
                tmp5.x = _RampSmooth * 0.5 + _RampThreshold;
                tmp5.x = tmp5.x - tmp4.w;
                tmp2.w = tmp2.w - tmp4.w;
                tmp4.w = 1.0 / tmp5.x;
                tmp2.w = saturate(tmp2.w * tmp4.w);
                tmp4.w = tmp2.w * -2.0 + 3.0;
                tmp2.w = tmp2.w * tmp2.w;
                tmp2.w = tmp2.w * tmp4.w;
                tmp2.w = tmp3.x * tmp2.w;
                tmp5.xyz = _SColor.xyz - _HColor.xyz;
                tmp5.xyz = _SColor.www * tmp5.xyz + _HColor.xyz;
                tmp6.xyz = _HColor.xyz - tmp5.xyz;
                tmp5.xyz = tmp2.www * tmp6.xyz + tmp5.xyz;
                tmp0.xyz = tmp0.xyz * tmp0.www + _WorldSpaceLightPos0.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp0.x = dot(tmp4.xyz, tmp0.xyz);
                tmp0.x = max(tmp0.x, 0.0);
                tmp0.y = _Shininess * 128.0;
                tmp0.x = log(tmp0.x);
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.x = pow(2.0, tmp0.x);
                tmp0.x = tmp0.x + tmp0.x;
                tmp0.x = tmp3.x * tmp0.x;
                tmp0.yzw = tmp1.yzw * _LightColor0.xyz;
                tmp4.xyz = _LightColor0.xyz * _SpecColor.xyz;
                tmp4.xyz = tmp0.xxx * tmp4.xyz;
                tmp0.xyz = tmp0.yzw * tmp5.xyz + tmp4.xyz;
                tmp0.xyz = tmp1.yzw * tmp3.yzw + tmp0.xyz;
                tmp0.w = tmp1.x * _WaterGlobalAlpha;
                tmp1.xyz = tmp2.xyz - tmp0.xyz;
                o.sv_target.xyz = tmp0.www * tmp1.xyz + tmp0.xyz;
                o.sv_target.w = 1.0;
                return o;
            }
            
            #endif
            ENDCG
        }
        Pass {
            Name "FORWARD"
            Blend One One
            ZWrite Off
            Tags {
                "LIGHTMODE"="FORWARDADD"
                "RenderType"="Opaque"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            #include "Lighting.cginc"
            float4 _MainTex_ST;
            float4 _GridTex_ST;
            float4x4 unity_WorldToLight;
            float _Shininess;
            float4 _HColor;
            float _RampThreshold;
            float _RampSmooth;
            float4 _Color;
            sampler2D _GridTex;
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
                float4 texcoord : TEXCOORD;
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
                o.texcoord.zw = v.texcoord.xy * _GridTex_ST.xy + _GridTex_ST.zw;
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
                tmp0.xyz = _WorldSpaceLightPos0.xyz - inp.texcoord2.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp1.xyz = _WorldSpaceCameraPos - inp.texcoord2.xyz;
                tmp0.w = dot(tmp1.xyz, tmp1.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp2 = tex2D(_GridTex, inp.texcoord.zw);
                tmp3 = tex2D(_MainTex, inp.texcoord.xy);
                tmp1.w = tmp3.w * _Color.w;
                tmp3.xyz = tmp3.xyz * _Color.xyz + -tmp2.xyz;
                tmp2.xyz = tmp1.www * tmp3.xyz + tmp2.xyz;
                tmp3.xyz = inp.texcoord2.yyy * unity_WorldToLight._m01_m11_m21;
                tmp3.xyz = unity_WorldToLight._m00_m10_m20 * inp.texcoord2.xxx + tmp3.xyz;
                tmp3.xyz = unity_WorldToLight._m02_m12_m22 * inp.texcoord2.zzz + tmp3.xyz;
                tmp3.xyz = tmp3.xyz + unity_WorldToLight._m03_m13_m23;
                tmp1.w = unity_ProbeVolumeParams.x == 1.0;
                if (tmp1.w) {
                    tmp1.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp4.xyz = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp4.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp4.xyz;
                    tmp4.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp4.xyz;
                    tmp4.xyz = tmp4.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp4.xyz = tmp1.www ? tmp4.xyz : inp.texcoord2.xyz;
                    tmp4.xyz = tmp4.xyz - unity_ProbeVolumeMin;
                    tmp4.yzw = tmp4.xyz * unity_ProbeVolumeSizeInv;
                    tmp1.w = tmp4.y * 0.25 + 0.75;
                    tmp2.w = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp4.x = max(tmp1.w, tmp2.w);
                    tmp4 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp4.xzw);
                } else {
                    tmp4 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp1.w = saturate(dot(tmp4, unity_OcclusionMaskSelector));
                tmp2.w = dot(tmp3.xyz, tmp3.xyz);
                tmp3 = tex2D(_LightTexture0, tmp2.ww);
                tmp1.w = tmp1.w * tmp3.x;
                tmp3.xyz = tmp1.www * _LightColor0.xyz;
                tmp1.w = dot(inp.texcoord1.xyz, inp.texcoord1.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp4.xyz = tmp1.www * inp.texcoord1.xyz;
                tmp1.w = dot(tmp4.xyz, tmp0.xyz);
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
                tmp5.xyz = tmp1.www * _HColor.xyz;
                tmp0.xyz = tmp1.xyz * tmp0.www + tmp0.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp0.x = dot(tmp4.xyz, tmp0.xyz);
                tmp0.x = max(tmp0.x, 0.0);
                tmp0.y = _Shininess * 128.0;
                tmp0.x = log(tmp0.x);
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.x = pow(2.0, tmp0.x);
                tmp0.x = tmp0.x + tmp0.x;
                tmp0.yzw = tmp2.xyz * tmp3.xyz;
                tmp1.xyz = tmp3.xyz * _SpecColor.xyz;
                tmp1.xyz = tmp0.xxx * tmp1.xyz;
                o.sv_target.xyz = tmp0.yzw * tmp5.xyz + tmp1.xyz;
                o.sv_target.w = 1.0;
                return o;
            }
            
            ENDCG
        }
    }
    Fallback "Diffuse"
}


