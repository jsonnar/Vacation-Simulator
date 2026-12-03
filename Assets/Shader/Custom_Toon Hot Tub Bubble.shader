Shader "Custom/Toon Hot Tub Bubble" {
    Properties {
        [TCP2HeaderHelp(BASE, Base Properties)] _MainTex ("Main Texture", 2D) = "white" {}
        [TCP2Separator] [TCP2Header(RAMP SETTINGS)] _RampThreshold ("Ramp Threshold", Range(0, 1)) = 0.2
        _RampSmooth ("Ramp Smoothing", Range(0.001, 1)) = 0.8
        [TCP2Separator] [Header(Masks)] [NoScaleOffset] _Mask1 ("Mask 1 (Specular)", 2D) = "white" {}
        [NoScaleOffset] _Mask2 ("Mask 2 (Emission)", 2D) = "white" {}
        [TCP2Separator] [TCP2HeaderHelp(EMISSION, Emission)] _EmissionColor ("Emission Color", Color) = (1, 1, 1, 1)
        [TCP2Separator] [TCP2HeaderHelp(SPECULAR, Specular)] _SpecColor ("Specular Color", Color) = (0.5, 0.5, 0.5, 1)
        _Shininess ("Shininess", Range(0, 2)) = 0.1
        _SpecSmooth ("Smoothness", Range(0, 1)) = 0.05
        [TCP2Separator] [TCP2HeaderHelp(RIM, Rim)] _RimColor ("Rim Color", Color) = (0.8, 0.8, 0.8, 0.6)
        _RimMin ("Rim Min", Range(0, 1)) = 0.5
        _RimMax ("Rim Max", Range(0, 1)) = 1
        [TCP2Separator] [HideInInspector] __dummy__ ("unused", Float) = 0
    }
    SubShader {
        Tags {
            "QUEUE"="Transparent"
            "RenderType"="Transparent"
        }
        Pass {
            Name "FORWARD"
            Blend SrcAlpha OneMinusSrcAlpha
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
            float4 _EmissionColor;
            float _Shininess;
            float4 _RimColor;
            float _RimMin;
            float _RimMax;
            float4 _HColor;
            float4 _SColor;
            float _RampThreshold;
            float _RampSmooth;
            float _SpecSmooth;
            sampler2D _TintTexture;
            sampler2D _MainTex;
            sampler2D _Mask1;
            sampler2D _Mask2;
            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float4 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
                float4 color : COLOR;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float4 color : COLOR;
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
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp0;
                tmp1.x = tmp0.y * 40.0 + _Time.w;
                tmp1.x = sin(tmp1.x);
                tmp0.x = tmp1.x * 0.005 + tmp0.x;
                tmp1.xy = tmp0.yy * float2(5.0, 20.0);
                tmp1.xy = _Time.ww * float2(0.4, 0.3) + tmp1.xy;
                tmp1.xy = sin(tmp1.xy);
                tmp0.x = tmp1.x * 0.04 + tmp0.x;
                tmp1.x = tmp1.y * 0.01 + tmp0.y;
                tmp1 = tmp1.xxxx * unity_WorldToObject._m01_m11_m21_m31;
                tmp1 = unity_WorldToObject._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp0.x = tmp0.y + 0.5;
                tmp0.y = tmp0.x * 35.0 + _Time.w;
                tmp0.x = tmp0.x * 4.0;
                tmp0.y = tmp0.y + 0.5;
                tmp0.y = sin(tmp0.y);
                tmp0.y = tmp0.y * 0.005 + tmp0.z;
                tmp0.z = _Time.w + 0.5;
                tmp0.x = tmp0.z * 0.4 + tmp0.x;
                tmp0.x = sin(tmp0.x);
                tmp0.x = tmp0.x * 0.02 + tmp0.y;
                tmp1 = unity_WorldToObject._m02_m12_m22_m32 * tmp0.xxxx + tmp1;
                tmp0 = unity_WorldToObject._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                tmp1 = tmp0.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp1 = unity_ObjectToWorld._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp1 = unity_ObjectToWorld._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                tmp1 = tmp1 + unity_ObjectToWorld._m03_m13_m23_m33;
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
                o.color = v.color;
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
                tmp4 = tex2D(_Mask1, inp.texcoord.xy);
                tmp5 = tex2D(_Mask2, inp.texcoord.xy);
                tmp1.x = saturate(dot(tmp1.xyz, inp.texcoord1.xyz));
                tmp1.x = 1.0 - tmp1.x;
                tmp1.y = _RimMax - _RimMin;
                tmp1.x = tmp1.x - _RimMin;
                tmp1.y = 1.0 / tmp1.y;
                tmp1.x = saturate(tmp1.y * tmp1.x);
                tmp1.y = tmp1.x * -2.0 + 3.0;
                tmp1.x = tmp1.x * tmp1.x;
                tmp1.x = tmp1.x * tmp1.y;
                tmp1.x = tmp4.x * tmp1.x;
                tmp1.xyz = tmp1.xxx * _RimColor.xyz;
                tmp2.w = tmp5.x * _EmissionColor.w;
                tmp4.yzw = tmp2.www * _EmissionColor.xyz;
                tmp1.xyz = tmp1.xyz * _RimColor.www + tmp4.yzw;
                tmp3 = tmp3 * inp.color;
                tmp2.w = _EmissionColor.w * tmp1.x + tmp3.w;
                o.sv_target.w = tmp2.w * inp.color.w;
                tmp2.w = unity_ProbeVolumeParams.x == 1.0;
                if (tmp2.w) {
                    tmp3.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp4.yzw = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp4.yzw = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp4.yzw;
                    tmp4.yzw = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp4.yzw;
                    tmp4.yzw = tmp4.yzw + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp4.yzw = tmp3.www ? tmp4.yzw : inp.texcoord2.xyz;
                    tmp4.yzw = tmp4.yzw - unity_ProbeVolumeMin;
                    tmp5.yzw = tmp4.yzw * unity_ProbeVolumeSizeInv;
                    tmp3.w = tmp5.y * 0.25 + 0.75;
                    tmp4.y = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp5.x = max(tmp3.w, tmp4.y);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp5.xzw);
                } else {
                    tmp5 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp3.w = saturate(dot(tmp5, unity_OcclusionMaskSelector));
                if (tmp2.w) {
                    tmp2.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp4.yzw = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp4.yzw = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp4.yzw;
                    tmp4.yzw = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp4.yzw;
                    tmp4.yzw = tmp4.yzw + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp4.yzw = tmp2.www ? tmp4.yzw : inp.texcoord2.xyz;
                    tmp4.yzw = tmp4.yzw - unity_ProbeVolumeMin;
                    tmp5.yzw = tmp4.yzw * unity_ProbeVolumeSizeInv;
                    tmp2.w = tmp5.y * 0.25;
                    tmp4.y = unity_ProbeVolumeParams.z * 0.5;
                    tmp4.z = -unity_ProbeVolumeParams.z * 0.5 + 0.25;
                    tmp2.w = max(tmp2.w, tmp4.y);
                    tmp5.x = min(tmp4.z, tmp2.w);
                    tmp6 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp5.xzw);
                    tmp4.yzw = tmp5.xzw + float3(0.25, 0.0, 0.0);
                    tmp7 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp4.yzw);
                    tmp4.yzw = tmp5.xzw + float3(0.5, 0.0, 0.0);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp4.yzw);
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
                tmp4.yzw = tmp6.xyz + inp.texcoord4.xyz;
                tmp4.yzw = max(tmp4.yzw, float3(0.0, 0.0, 0.0));
                tmp2.w = dot(inp.texcoord1.xyz, inp.texcoord1.xyz);
                tmp2.w = rsqrt(tmp2.w);
                tmp5.xyz = tmp2.www * inp.texcoord1.xyz;
                tmp2.w = dot(tmp5.xyz, _WorldSpaceLightPos0.xyz);
                tmp2.w = max(tmp2.w, 0.0);
                tmp5.w = -_RampSmooth * 0.5 + _RampThreshold;
                tmp6.x = _RampSmooth * 0.5 + _RampThreshold;
                tmp6.x = tmp6.x - tmp5.w;
                tmp2.w = tmp2.w - tmp5.w;
                tmp5.w = 1.0 / tmp6.x;
                tmp2.w = saturate(tmp2.w * tmp5.w);
                tmp5.w = tmp2.w * -2.0 + 3.0;
                tmp2.w = tmp2.w * tmp2.w;
                tmp2.w = tmp2.w * tmp5.w;
                tmp2.w = tmp3.w * tmp2.w;
                tmp6.xyz = _SColor.xyz - _HColor.xyz;
                tmp6.xyz = _SColor.www * tmp6.xyz + _HColor.xyz;
                tmp7.xyz = _HColor.xyz - tmp6.xyz;
                tmp6.xyz = tmp2.www * tmp7.xyz + tmp6.xyz;
                tmp0.xyz = tmp0.xyz * tmp0.www + _WorldSpaceLightPos0.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp0.x = dot(tmp5.xyz, tmp0.xyz);
                tmp0.x = max(tmp0.x, 0.0);
                tmp0.y = _Shininess * 128.0;
                tmp0.x = log(tmp0.x);
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.x = pow(2.0, tmp0.x);
                tmp0.x = dot(tmp0.xx, tmp4.xx);
                tmp0.y = -_SpecSmooth * 0.5 + 0.5;
                tmp0.z = _SpecSmooth * 0.5 + 0.5;
                tmp0.xz = tmp0.xz - tmp0.yy;
                tmp0.y = 1.0 / tmp0.z;
                tmp0.x = saturate(tmp0.y * tmp0.x);
                tmp0.y = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.x = tmp3.w * tmp0.x;
                tmp0.yzw = tmp3.xyz * _LightColor0.xyz;
                tmp5.xyz = _LightColor0.xyz * _SpecColor.xyz;
                tmp5.xyz = tmp0.xxx * tmp5.xyz;
                tmp0.xyz = tmp0.yzw * tmp6.xyz + tmp5.xyz;
                tmp0.xyz = tmp3.xyz * tmp4.yzw + tmp0.xyz;
                tmp0.w = tmp1.w * _WaterGlobalAlpha;
                tmp2.xyz = tmp2.xyz - tmp0.xyz;
                tmp0.xyz = tmp0.www * tmp2.xyz + tmp0.xyz;
                o.sv_target.xyz = tmp1.xyz + tmp0.xyz;
                return o;
            }
            
            #else
            float4 _MainTex_ST;
            float4 _WaterTint;
            float4 _WaterParams;
            float4 _EnvironmentFogParams;
            float _WaterGlobalAlpha;
            float4 _EmissionColor;
            float _Shininess;
            float4 _RimColor;
            float _RimMin;
            float _RimMax;
            float4 _HColor;
            float4 _SColor;
            float _RampThreshold;
            float _RampSmooth;
            float _SpecSmooth;
            float4x4 _WorldToMapspace;
            sampler2D _TintTexture;
            sampler2D _MainTex;
            sampler2D _Mask1;
            sampler2D _Mask2;
            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float4 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
                float4 color : COLOR;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float4 color : COLOR;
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
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp0;
                tmp1.x = tmp0.y * 40.0 + _Time.w;
                tmp1.x = sin(tmp1.x);
                tmp0.x = tmp1.x * 0.005 + tmp0.x;
                tmp1.xy = tmp0.yy * float2(5.0, 20.0);
                tmp1.xy = _Time.ww * float2(0.4, 0.3) + tmp1.xy;
                tmp1.xy = sin(tmp1.xy);
                tmp0.x = tmp1.x * 0.04 + tmp0.x;
                tmp1.x = tmp1.y * 0.01 + tmp0.y;
                tmp1 = tmp1.xxxx * unity_WorldToObject._m01_m11_m21_m31;
                tmp1 = unity_WorldToObject._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp0.x = tmp0.y + 0.5;
                tmp0.y = tmp0.x * 35.0 + _Time.w;
                tmp0.x = tmp0.x * 4.0;
                tmp0.y = tmp0.y + 0.5;
                tmp0.y = sin(tmp0.y);
                tmp0.y = tmp0.y * 0.005 + tmp0.z;
                tmp0.z = _Time.w + 0.5;
                tmp0.x = tmp0.z * 0.4 + tmp0.x;
                tmp0.x = sin(tmp0.x);
                tmp0.x = tmp0.x * 0.02 + tmp0.y;
                tmp1 = unity_WorldToObject._m02_m12_m22_m32 * tmp0.xxxx + tmp1;
                tmp0 = unity_WorldToObject._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                tmp1 = tmp0.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp1 = unity_ObjectToWorld._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp1 = unity_ObjectToWorld._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                tmp1 = tmp1 + unity_ObjectToWorld._m03_m13_m23_m33;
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
                o.color = v.color;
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
                tmp4 = tex2D(_Mask1, inp.texcoord.xy);
                tmp5 = tex2D(_Mask2, inp.texcoord.xy);
                tmp1.x = saturate(dot(tmp1.xyz, inp.texcoord1.xyz));
                tmp1.x = 1.0 - tmp1.x;
                tmp1.y = _RimMax - _RimMin;
                tmp1.x = tmp1.x - _RimMin;
                tmp1.y = 1.0 / tmp1.y;
                tmp1.x = saturate(tmp1.y * tmp1.x);
                tmp1.y = tmp1.x * -2.0 + 3.0;
                tmp1.x = tmp1.x * tmp1.x;
                tmp1.x = tmp1.x * tmp1.y;
                tmp1.x = tmp4.x * tmp1.x;
                tmp1.xyz = tmp1.xxx * _RimColor.xyz;
                tmp2.w = tmp5.x * _EmissionColor.w;
                tmp4.yzw = tmp2.www * _EmissionColor.xyz;
                tmp1.xyz = tmp1.xyz * _RimColor.www + tmp4.yzw;
                tmp3 = tmp3 * inp.color;
                tmp2.w = _EmissionColor.w * tmp1.x + tmp3.w;
                o.sv_target.w = tmp2.w * inp.color.w;
                tmp2.w = unity_ProbeVolumeParams.x == 1.0;
                if (tmp2.w) {
                    tmp3.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp4.yzw = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp4.yzw = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp4.yzw;
                    tmp4.yzw = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp4.yzw;
                    tmp4.yzw = tmp4.yzw + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp4.yzw = tmp3.www ? tmp4.yzw : inp.texcoord2.xyz;
                    tmp4.yzw = tmp4.yzw - unity_ProbeVolumeMin;
                    tmp5.yzw = tmp4.yzw * unity_ProbeVolumeSizeInv;
                    tmp3.w = tmp5.y * 0.25 + 0.75;
                    tmp4.y = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp5.x = max(tmp3.w, tmp4.y);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp5.xzw);
                } else {
                    tmp5 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp3.w = saturate(dot(tmp5, unity_OcclusionMaskSelector));
                if (tmp2.w) {
                    tmp2.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp4.yzw = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp4.yzw = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp4.yzw;
                    tmp4.yzw = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp4.yzw;
                    tmp4.yzw = tmp4.yzw + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp4.yzw = tmp2.www ? tmp4.yzw : inp.texcoord2.xyz;
                    tmp4.yzw = tmp4.yzw - unity_ProbeVolumeMin;
                    tmp5.yzw = tmp4.yzw * unity_ProbeVolumeSizeInv;
                    tmp2.w = tmp5.y * 0.25;
                    tmp4.y = unity_ProbeVolumeParams.z * 0.5;
                    tmp4.z = -unity_ProbeVolumeParams.z * 0.5 + 0.25;
                    tmp2.w = max(tmp2.w, tmp4.y);
                    tmp5.x = min(tmp4.z, tmp2.w);
                    tmp6 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp5.xzw);
                    tmp4.yzw = tmp5.xzw + float3(0.25, 0.0, 0.0);
                    tmp7 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp4.yzw);
                    tmp4.yzw = tmp5.xzw + float3(0.5, 0.0, 0.0);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp4.yzw);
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
                tmp4.yzw = tmp6.xyz + inp.texcoord4.xyz;
                tmp4.yzw = max(tmp4.yzw, float3(0.0, 0.0, 0.0));
                tmp2.w = dot(inp.texcoord1.xyz, inp.texcoord1.xyz);
                tmp2.w = rsqrt(tmp2.w);
                tmp5.xyz = tmp2.www * inp.texcoord1.xyz;
                tmp2.w = dot(tmp5.xyz, _WorldSpaceLightPos0.xyz);
                tmp2.w = max(tmp2.w, 0.0);
                tmp5.w = -_RampSmooth * 0.5 + _RampThreshold;
                tmp6.x = _RampSmooth * 0.5 + _RampThreshold;
                tmp6.x = tmp6.x - tmp5.w;
                tmp2.w = tmp2.w - tmp5.w;
                tmp5.w = 1.0 / tmp6.x;
                tmp2.w = saturate(tmp2.w * tmp5.w);
                tmp5.w = tmp2.w * -2.0 + 3.0;
                tmp2.w = tmp2.w * tmp2.w;
                tmp2.w = tmp2.w * tmp5.w;
                tmp2.w = tmp3.w * tmp2.w;
                tmp6.xyz = _SColor.xyz - _HColor.xyz;
                tmp6.xyz = _SColor.www * tmp6.xyz + _HColor.xyz;
                tmp7.xyz = _HColor.xyz - tmp6.xyz;
                tmp6.xyz = tmp2.www * tmp7.xyz + tmp6.xyz;
                tmp0.xyz = tmp0.xyz * tmp0.www + _WorldSpaceLightPos0.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp0.x = dot(tmp5.xyz, tmp0.xyz);
                tmp0.x = max(tmp0.x, 0.0);
                tmp0.y = _Shininess * 128.0;
                tmp0.x = log(tmp0.x);
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.x = pow(2.0, tmp0.x);
                tmp0.x = dot(tmp0.xx, tmp4.xx);
                tmp0.y = -_SpecSmooth * 0.5 + 0.5;
                tmp0.z = _SpecSmooth * 0.5 + 0.5;
                tmp0.xz = tmp0.xz - tmp0.yy;
                tmp0.y = 1.0 / tmp0.z;
                tmp0.x = saturate(tmp0.y * tmp0.x);
                tmp0.y = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.x = tmp3.w * tmp0.x;
                tmp0.yzw = tmp3.xyz * _LightColor0.xyz;
                tmp5.xyz = _LightColor0.xyz * _SpecColor.xyz;
                tmp5.xyz = tmp0.xxx * tmp5.xyz;
                tmp0.xyz = tmp0.yzw * tmp6.xyz + tmp5.xyz;
                tmp0.xyz = tmp3.xyz * tmp4.yzw + tmp0.xyz;
                tmp0.w = tmp1.w * _WaterGlobalAlpha;
                tmp2.xyz = tmp2.xyz - tmp0.xyz;
                tmp0.xyz = tmp0.www * tmp2.xyz + tmp0.xyz;
                o.sv_target.xyz = tmp1.xyz + tmp0.xyz;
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
            float4 _EmissionColor;
            float _Shininess;
            float4 _RimColor;
            float _RimMin;
            float _RimMax;
            float4 _HColor;
            float _RampThreshold;
            float _RampSmooth;
            float _SpecSmooth;
            sampler2D _MainTex;
            sampler2D _Mask1;
            sampler2D _Mask2;
            sampler2D _LightTexture0;
            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float4 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
                float4 color : COLOR;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float4 color : COLOR;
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
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp0;
                tmp1.x = tmp0.y * 40.0 + _Time.w;
                tmp1.x = sin(tmp1.x);
                tmp0.x = tmp1.x * 0.005 + tmp0.x;
                tmp1.xy = tmp0.yy * float2(5.0, 20.0);
                tmp1.xy = _Time.ww * float2(0.4, 0.3) + tmp1.xy;
                tmp1.xy = sin(tmp1.xy);
                tmp0.x = tmp1.x * 0.04 + tmp0.x;
                tmp1.x = tmp1.y * 0.01 + tmp0.y;
                tmp1 = tmp1.xxxx * unity_WorldToObject._m01_m11_m21_m31;
                tmp1 = unity_WorldToObject._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp0.x = tmp0.y + 0.5;
                tmp0.y = tmp0.x * 35.0 + _Time.w;
                tmp0.x = tmp0.x * 4.0;
                tmp0.y = tmp0.y + 0.5;
                tmp0.y = sin(tmp0.y);
                tmp0.y = tmp0.y * 0.005 + tmp0.z;
                tmp0.z = _Time.w + 0.5;
                tmp0.x = tmp0.z * 0.4 + tmp0.x;
                tmp0.x = sin(tmp0.x);
                tmp0.x = tmp0.x * 0.02 + tmp0.y;
                tmp1 = unity_WorldToObject._m02_m12_m22_m32 * tmp0.xxxx + tmp1;
                tmp0 = unity_WorldToObject._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                tmp1 = tmp0.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp1 = unity_ObjectToWorld._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp1 = unity_ObjectToWorld._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                tmp1 = tmp1 + unity_ObjectToWorld._m03_m13_m23_m33;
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
                o.color = v.color;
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
                tmp2 = tex2D(_MainTex, inp.texcoord.xy);
                tmp3 = tex2D(_Mask1, inp.texcoord.xy);
                tmp4 = tex2D(_Mask2, inp.texcoord.xy);
                tmp1.w = saturate(inp.texcoord1.x);
                tmp1.w = 1.0 - tmp1.w;
                tmp3.y = _RimMax - _RimMin;
                tmp1.w = tmp1.w - _RimMin;
                tmp3.y = 1.0 / tmp3.y;
                tmp1.w = saturate(tmp1.w * tmp3.y);
                tmp3.y = tmp1.w * -2.0 + 3.0;
                tmp1.w = tmp1.w * tmp1.w;
                tmp1.w = tmp1.w * tmp3.y;
                tmp1.w = tmp3.x * tmp1.w;
                tmp1.w = tmp1.w * _RimColor.x;
                tmp3.y = tmp4.x * _EmissionColor.w;
                tmp3.y = tmp3.y * _EmissionColor.x;
                tmp1.w = tmp1.w * _RimColor.w + tmp3.y;
                tmp2 = tmp2 * inp.color;
                tmp1.w = _EmissionColor.w * tmp1.w + tmp2.w;
                o.sv_target.w = tmp1.w * inp.color.w;
                tmp3.yzw = inp.texcoord2.yyy * unity_WorldToLight._m01_m11_m21;
                tmp3.yzw = unity_WorldToLight._m00_m10_m20 * inp.texcoord2.xxx + tmp3.yzw;
                tmp3.yzw = unity_WorldToLight._m02_m12_m22 * inp.texcoord2.zzz + tmp3.yzw;
                tmp3.yzw = tmp3.yzw + unity_WorldToLight._m03_m13_m23;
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
                tmp2.w = dot(tmp3.yzw, tmp3.yzw);
                tmp4 = tex2D(_LightTexture0, tmp2.ww);
                tmp1.w = tmp1.w * tmp4.x;
                tmp3.yzw = tmp1.www * _LightColor0.xyz;
                tmp1.w = dot(inp.texcoord1.xyz, inp.texcoord1.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp4.xyz = tmp1.www * inp.texcoord1.xyz;
                tmp1.w = dot(tmp4.xyz, tmp0.xyz);
                tmp1.w = max(tmp1.w, 0.0);
                tmp2.w = -_RampSmooth * 0.5 + _RampThreshold;
                tmp4.w = _RampSmooth * 0.5 + _RampThreshold;
                tmp4.w = tmp4.w - tmp2.w;
                tmp1.w = tmp1.w - tmp2.w;
                tmp2.w = 1.0 / tmp4.w;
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
                tmp0.x = dot(tmp0.xx, tmp3.xx);
                tmp0.y = -_SpecSmooth * 0.5 + 0.5;
                tmp0.z = _SpecSmooth * 0.5 + 0.5;
                tmp0.xz = tmp0.xz - tmp0.yy;
                tmp0.y = 1.0 / tmp0.z;
                tmp0.x = saturate(tmp0.y * tmp0.x);
                tmp0.y = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.yzw = tmp2.xyz * tmp3.yzw;
                tmp1.xyz = tmp3.yzw * _SpecColor.xyz;
                tmp1.xyz = tmp0.xxx * tmp1.xyz;
                o.sv_target.xyz = tmp0.yzw * tmp5.xyz + tmp1.xyz;
                return o;
            }
            
            ENDCG
        }
        Pass {
            Name "ShadowCaster"
            Blend SrcAlpha OneMinusSrcAlpha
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
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
                float4 color : COLOR;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float3 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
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
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp0;
                tmp1.x = tmp0.y * 40.0 + _Time.w;
                tmp1.x = sin(tmp1.x);
                tmp0.x = tmp1.x * 0.005 + tmp0.x;
                tmp1.xy = tmp0.yy * float2(5.0, 20.0);
                tmp1.xy = _Time.ww * float2(0.4, 0.3) + tmp1.xy;
                tmp1.xy = sin(tmp1.xy);
                tmp0.x = tmp1.x * 0.04 + tmp0.x;
                tmp1.x = tmp1.y * 0.01 + tmp0.y;
                tmp1 = tmp1.xxxx * unity_WorldToObject._m01_m11_m21_m31;
                tmp1 = unity_WorldToObject._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp0.x = tmp0.y + 0.5;
                tmp0.y = tmp0.x * 35.0 + _Time.w;
                tmp0.x = tmp0.x * 4.0;
                tmp0.y = tmp0.y + 0.5;
                tmp0.y = sin(tmp0.y);
                tmp0.y = tmp0.y * 0.005 + tmp0.z;
                tmp0.z = _Time.w + 0.5;
                tmp0.x = tmp0.z * 0.4 + tmp0.x;
                tmp0.x = sin(tmp0.x);
                tmp0.x = tmp0.x * 0.02 + tmp0.y;
                tmp1 = unity_WorldToObject._m02_m12_m22_m32 * tmp0.xxxx + tmp1;
                tmp0 = unity_WorldToObject._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                tmp1 = tmp0.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp1 = unity_ObjectToWorld._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp1 = unity_ObjectToWorld._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                tmp1.xyz = -tmp0.xyz * _WorldSpaceLightPos0.www + _WorldSpaceLightPos0.xyz;
                tmp1.w = dot(tmp1.xyz, tmp1.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp1.xyz = tmp1.www * tmp1.xyz;
                tmp2.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp2.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp2.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp1.w = dot(tmp2.xyz, tmp2.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp2.xyz = tmp1.www * tmp2.xyz;
                tmp1.x = dot(tmp2.xyz, tmp1.xyz);
                tmp1.x = -tmp1.x * tmp1.x + 1.0;
                tmp1.x = sqrt(tmp1.x);
                tmp1.x = tmp1.x * unity_LightShadowBias.z;
                tmp1.xyz = -tmp2.xyz * tmp1.xxx + tmp0.xyz;
                tmp1.w = unity_LightShadowBias.z != 0.0;
                tmp1.xyz = tmp1.www ? tmp1.xyz : tmp0.xyz;
                tmp2 = tmp1.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp2 = unity_MatrixVP._m00_m10_m20_m30 * tmp1.xxxx + tmp2;
                tmp1 = unity_MatrixVP._m02_m12_m22_m32 * tmp1.zzzz + tmp2;
                tmp1 = unity_MatrixVP._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                tmp2.x = unity_LightShadowBias.x / tmp1.w;
                tmp2.x = min(tmp2.x, 0.0);
                tmp2.x = max(tmp2.x, -1.0);
                tmp1.z = tmp1.z + tmp2.x;
                tmp2.x = min(tmp1.w, tmp1.z);
                o.position.xyw = tmp1.xyw;
                tmp1.x = tmp2.x - tmp1.z;
                o.position.z = unity_LightShadowBias.y * tmp1.x + tmp1.z;
                o.texcoord1.xyz = tmp0.xyz;
                o.texcoord2 = tmp0;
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


