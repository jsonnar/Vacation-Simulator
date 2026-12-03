Shader "Coconut/Toon Ice" {
    Properties {
        [TCP2HeaderHelp(BASE, Base Properties)] _Color ("Color", Color) = (1, 1, 1, 1)
        _MainTex ("Main Texture", 2D) = "white" {}
        _BumpTex ("Normal Texture", 2D) = "bump" {}
        _Bump ("Normal Strength", Float) = 0.3
        _Refract ("Refract Strength", Float) = 0.1
        _RefractMinDist ("Refract Min Distance", Float) = 0.5
        _RefractFalloffDist ("Refract Falloff Distance", Float) = 2
        [TCP2Separator] [TCP2Header(RAMP SETTINGS)] _RampThreshold ("Ramp Threshold", Range(0, 1)) = 0.2
        _RampSmooth ("Ramp Smoothing", Range(0.001, 1)) = 0.8
        [TCP2Separator] [Header(Masks)] [NoScaleOffset] _Mask1 ("Mask 1 (Specular)", 2D) = "white" {}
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
            "RenderType"="Opaque"
        }
        Pass {
            Name "FORWARD"
            Stencil {
                Ref 15
                Comp Always
                Pass Replace
                Fail Keep
                ZFail Keep
            }
            Tags {
                "LIGHTMODE"="FORWARDBASE"
                "QUEUE"="Transparent"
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
            float4 _WaterTint;
            float4 _EnvironmentFogParams;
            float3 _LocalizedFogCenter;
            float3 _LocalizedFogExtents;
            float _WaterGlobalAlpha;
            float4 _Color;
            float _Bump;
            float _Refract;
            float _RefractMinDist;
            float _RefractFalloffDist;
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
            sampler2D _Mask1;
            sampler2D _BumpTex;
            sampler2D _RefractTex;
            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float4 tangent : TANGENT;
                float4 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
                float4 texcoord3 : TEXCOORD3;
                float4 texcoord4 : TEXCOORD4;
                float4 texcoord5 : TEXCOORD5;
                float3 texcoord6 : TEXCOORD6;
                float4 texcoord8 : TEXCOORD8;
                float4 texcoord9 : TEXCOORD9;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                float4 tmp4;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp1 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp0;
                tmp2 = tmp1.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp2 = unity_MatrixVP._m00_m10_m20_m30 * tmp1.xxxx + tmp2;
                tmp2 = unity_MatrixVP._m02_m12_m22_m32 * tmp1.zzzz + tmp2;
                tmp1 = unity_MatrixVP._m03_m13_m23_m33 * tmp1.wwww + tmp2;
                o.position = tmp1;
                o.texcoord.xy = v.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
                o.texcoord1.w = tmp0.x;
                tmp2.xyz = v.tangent.yyy * unity_ObjectToWorld._m11_m21_m01;
                tmp2.xyz = unity_ObjectToWorld._m10_m20_m00 * v.tangent.xxx + tmp2.xyz;
                tmp2.xyz = unity_ObjectToWorld._m12_m22_m02 * v.tangent.zzz + tmp2.xyz;
                tmp2.w = dot(tmp2.xyz, tmp2.xyz);
                tmp2.w = rsqrt(tmp2.w);
                tmp2.xyz = tmp2.www * tmp2.xyz;
                o.texcoord1.x = tmp2.z;
                tmp3.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp3.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp3.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp2.w = dot(tmp3.xyz, tmp3.xyz);
                tmp2.w = rsqrt(tmp2.w);
                tmp3 = tmp2.wwww * tmp3.xyzz;
                tmp4.xyz = tmp2.xyz * tmp3.wxy;
                tmp4.xyz = tmp3.ywx * tmp2.yzx + -tmp4.xyz;
                tmp2.z = v.tangent.w * unity_WorldTransformParams.w;
                tmp4.xyz = tmp2.zzz * tmp4.xyz;
                o.texcoord1.y = tmp4.x;
                o.texcoord1.z = tmp3.x;
                o.texcoord2.x = tmp2.x;
                o.texcoord3.x = tmp2.y;
                o.texcoord2.w = tmp0.y;
                o.texcoord2.y = tmp4.y;
                o.texcoord3.y = tmp4.z;
                o.texcoord2.z = tmp3.y;
                o.texcoord3.w = tmp0.z;
                o.texcoord4 = tmp0;
                o.texcoord3.z = tmp3.w;
                tmp0.xyz = tmp1.xwy * float3(0.5, 0.5, 0.5 * _ProjectionParams.x); // (was a fixed D3D flip; the XR eye textures need the runtime one)
                o.texcoord5.zw = tmp1.zw;
                o.texcoord5.xy = tmp0.yy + tmp0.xz;
                tmp0.x = tmp3.y * tmp3.y;
                tmp0.x = tmp3.x * tmp3.x + -tmp0.x;
                tmp1 = tmp3.ywzx * tmp3;
                tmp2.x = dot(unity_SHBr, tmp1);
                tmp2.y = dot(unity_SHBg, tmp1);
                tmp2.z = dot(unity_SHBb, tmp1);
                o.texcoord6.xyz = unity_SHC.xyz * tmp0.xxx + tmp2.xyz;
                o.texcoord8 = float4(0.0, 0.0, 0.0, 0.0);
                o.texcoord9 = float4(0.0, 0.0, 0.0, 0.0);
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
                tmp0.y = inp.texcoord1.w;
                tmp0.z = inp.texcoord2.w;
                tmp0.w = inp.texcoord3.w;
                tmp1.xyz = _WorldSpaceCameraPos - tmp0.yzw;
                tmp0.x = dot(tmp1.xyz, tmp1.xyz);
                tmp0.x = rsqrt(tmp0.x);
                tmp2.xyz = tmp0.xxx * tmp1.xyz;
                tmp3.xyz = tmp2.yyy * inp.texcoord2.xyz;
                tmp2.xyw = inp.texcoord1.xyz * tmp2.xxx + tmp3.xyz;
                tmp2.xyz = inp.texcoord3.xyz * tmp2.zzz + tmp2.xyw;
                tmp3.xyz = inp.texcoord4.xyz - _WorldSpaceCameraPos;
                tmp1.w = dot(tmp3.xyz, tmp3.xyz);
                tmp1.w = sqrt(tmp1.w);
                tmp2.w = _EnvironmentFogParams.y - _EnvironmentFogParams.x;
                tmp1.w = tmp1.w - _EnvironmentFogParams.x;
                tmp2.w = 1.0 / tmp2.w;
                tmp1.w = saturate(tmp1.w * tmp2.w);
                tmp2.w = tmp1.w * -2.0 + 3.0;
                tmp1.w = tmp1.w * tmp1.w;
                tmp1.w = tmp1.w * tmp2.w;
                tmp3.xyz = inp.texcoord4.xyz - _LocalizedFogCenter;
                tmp3.xyz = abs(tmp3.xyz) - _LocalizedFogExtents;
                tmp4.xyz = max(tmp3.xyz, float3(0.0, 0.0, 0.0));
                tmp2.w = dot(tmp4.xyz, tmp4.xyz);
                tmp2.w = sqrt(tmp2.w);
                tmp3.y = max(tmp3.z, tmp3.y);
                tmp3.x = max(tmp3.y, tmp3.x);
                tmp3.x = min(tmp3.x, 0.0);
                tmp2.w = tmp2.w + tmp3.x;
                tmp3.x = _LocalizedFogCenter.y + _LocalizedFogExtents.y;
                tmp2.w = tmp2.w <= 0.000001;
                tmp2.w = uint1(tmp2.w) & uint1(1);
                tmp3.x = inp.texcoord4.y - tmp3.x;
                tmp3.x = tmp2.w * tmp3.x;
                tmp3.y = tmp1.w * -_EnvironmentFogParams.w;
                tmp3.x = min(tmp3.y, tmp3.x);
                tmp2.w = tmp2.w * tmp3.x;
                tmp3.x = 1.0 / _EnvironmentFogParams.z;
                tmp1.w = saturate(tmp1.w * tmp3.x);
                tmp3.x = tmp1.w * -2.0 + 3.0;
                tmp1.w = tmp1.w * tmp1.w;
                tmp1.w = tmp1.w * tmp3.x;
                tmp3.x = saturate(tmp2.w * -999.9999);
                tmp3.y = tmp3.x * -2.0 + 3.0;
                tmp3.x = tmp3.x * tmp3.x;
                tmp3.x = tmp3.x * tmp3.y;
                tmp1.w = min(tmp1.w, tmp3.x);
                tmp3.x = tmp1.w > 0.0;
                if (tmp3.x) {
                    tmp3.x = 1.0 / -_EnvironmentFogParams.w;
                    tmp2.w = saturate(tmp2.w * tmp3.x);
                    tmp3.x = tmp2.w * -2.0 + 3.0;
                    tmp2.w = tmp2.w * tmp2.w;
                    tmp3.x = tmp2.w * tmp3.x;
                    tmp3.y = 0.0;
                    tmp3 = tex2D(_TintTexture, tmp3.xy);
                    tmp3 = tmp3 * _WaterTint;
                } else {
                    tmp3 = float4(0.0, 0.0, 0.0, 0.0);
                }
                tmp1.w = tmp1.w * tmp3.w;
                tmp4 = tex2D(_Mask1, inp.texcoord.xy);
                tmp2.w = dot(tmp2.xyz, tmp2.xyz);
                tmp2.w = rsqrt(tmp2.w);
                tmp2.xyz = tmp2.www * tmp2.xyz;
                tmp5 = tex2D(_BumpTex, inp.texcoord.xy);
                tmp5.x = tmp5.w * tmp5.x;
                tmp4.yz = tmp5.xy * float2(2.0, 2.0) + float2(-1.0, -1.0);
                tmp5.xy = tmp4.yz * _Bump.xx;
                tmp2.w = dot(tmp5.xy, tmp5.xy);
                tmp2.w = min(tmp2.w, 1.0);
                tmp2.w = 1.0 - tmp2.w;
                tmp5.z = sqrt(tmp2.w);
                tmp4.yzw = tmp0.yzw - _WorldSpaceCameraPos;
                tmp2.w = _RefractFalloffDist + _RefractMinDist;
                tmp3.w = dot(tmp4.yzw, tmp4.yzw);
                tmp3.w = sqrt(tmp3.w);
                tmp3.w = tmp3.w - _RefractMinDist;
                tmp2.w = saturate(tmp3.w / tmp2.w);
                tmp2.x = dot(tmp2.xyz, tmp5.xyz);
                tmp2.y = 1.0 - abs(tmp2.x);
                tmp2.y = tmp2.w * tmp2.y;
                tmp2.yz = _Refract.xx * tmp2.yy + inp.texcoord5.xy;
                tmp2.yz = tmp2.yz / inp.texcoord5.ww;
                tmp6 = tex2D(_RefractTex, tmp2.yz);
                tmp2.yzw = _Color.xyz - tmp6.xyz;
                tmp2.yzw = _Color.www * tmp2.yzw + tmp6.xyz;
                tmp2.x = saturate(tmp2.x);
                tmp2.x = 1.0 - tmp2.x;
                tmp3.w = _RimMax - _RimMin;
                tmp2.x = tmp2.x - _RimMin;
                tmp3.w = 1.0 / tmp3.w;
                tmp2.x = saturate(tmp2.x * tmp3.w);
                tmp3.w = tmp2.x * -2.0 + 3.0;
                tmp2.x = tmp2.x * tmp2.x;
                tmp2.x = tmp2.x * tmp3.w;
                tmp4.yzw = tmp2.xxx * _RimColor.xyz;
                tmp2.x = unity_ProbeVolumeParams.x == 1.0;
                if (tmp2.x) {
                    tmp3.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp6.xyz = inp.texcoord2.www * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp6.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord1.www + tmp6.xyz;
                    tmp6.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord3.www + tmp6.xyz;
                    tmp6.xyz = tmp6.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp6.xyz = tmp3.www ? tmp6.xyz : tmp0.yzw;
                    tmp6.xyz = tmp6.xyz - unity_ProbeVolumeMin;
                    tmp6.yzw = tmp6.xyz * unity_ProbeVolumeSizeInv;
                    tmp3.w = tmp6.y * 0.25 + 0.75;
                    tmp5.w = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp6.x = max(tmp3.w, tmp5.w);
                    tmp6 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp6.xzw);
                } else {
                    tmp6 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp3.w = saturate(dot(tmp6, unity_OcclusionMaskSelector));
                tmp6.x = dot(inp.texcoord1.xyz, tmp5.xyz);
                tmp6.y = dot(inp.texcoord2.xyz, tmp5.xyz);
                tmp6.z = dot(inp.texcoord3.xyz, tmp5.xyz);
                tmp5.x = dot(tmp6.xyz, tmp6.xyz);
                tmp5.x = rsqrt(tmp5.x);
                tmp5.xyz = tmp5.xxx * tmp6.xyz;
                if (tmp2.x) {
                    tmp2.x = unity_ProbeVolumeParams.y == 1.0;
                    tmp6.xyz = inp.texcoord2.www * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp6.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord1.www + tmp6.xyz;
                    tmp6.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord3.www + tmp6.xyz;
                    tmp6.xyz = tmp6.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp0.yzw = tmp2.xxx ? tmp6.xyz : tmp0.yzw;
                    tmp0.yzw = tmp0.yzw - unity_ProbeVolumeMin;
                    tmp6.yzw = tmp0.yzw * unity_ProbeVolumeSizeInv;
                    tmp0.y = tmp6.y * 0.25;
                    tmp0.z = unity_ProbeVolumeParams.z * 0.5;
                    tmp0.w = -unity_ProbeVolumeParams.z * 0.5 + 0.25;
                    tmp0.y = max(tmp0.z, tmp0.y);
                    tmp6.x = min(tmp0.w, tmp0.y);
                    tmp7 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp6.xzw);
                    tmp0.yzw = tmp6.xzw + float3(0.25, 0.0, 0.0);
                    tmp8 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp0.yzw);
                    tmp0.yzw = tmp6.xzw + float3(0.5, 0.0, 0.0);
                    tmp6 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp0.yzw);
                    tmp5.w = 1.0;
                    tmp7.x = dot(tmp7, tmp5);
                    tmp7.y = dot(tmp8, tmp5);
                    tmp7.z = dot(tmp6, tmp5);
                } else {
                    tmp5.w = 1.0;
                    tmp7.x = dot(unity_SHAr, tmp5);
                    tmp7.y = dot(unity_SHAg, tmp5);
                    tmp7.z = dot(unity_SHAb, tmp5);
                }
                tmp0.yzw = tmp7.xyz + inp.texcoord6.xyz;
                tmp2.x = dot(tmp5.xyz, _WorldSpaceLightPos0.xyz);
                tmp2.x = max(tmp2.x, 0.0);
                tmp5.w = -_RampSmooth * 0.5 + _RampThreshold;
                tmp6.x = _RampSmooth * 0.5 + _RampThreshold;
                tmp6.x = tmp6.x - tmp5.w;
                tmp2.x = tmp2.x - tmp5.w;
                tmp5.w = 1.0 / tmp6.x;
                tmp2.x = saturate(tmp2.x * tmp5.w);
                tmp5.w = tmp2.x * -2.0 + 3.0;
                tmp2.x = tmp2.x * tmp2.x;
                tmp2.x = tmp2.x * tmp5.w;
                tmp2.x = tmp3.w * tmp2.x;
                tmp6.xyz = _SColor.xyz - _HColor.xyz;
                tmp6.xyz = _SColor.www * tmp6.xyz + _HColor.xyz;
                tmp7.xyz = _HColor.xyz - tmp6.xyz;
                tmp6.xyz = tmp2.xxx * tmp7.xyz + tmp6.xyz;
                tmp1.xyz = tmp1.xyz * tmp0.xxx + _WorldSpaceLightPos0.xyz;
                tmp0.x = dot(tmp1.xyz, tmp1.xyz);
                tmp0.x = rsqrt(tmp0.x);
                tmp1.xyz = tmp0.xxx * tmp1.xyz;
                tmp0.x = dot(tmp5.xyz, tmp1.xyz);
                tmp0 = max(tmp0, float4(0.0, 0.0, 0.0, 0.0));
                tmp1.x = _Shininess * 128.0;
                tmp0.x = log(tmp0.x);
                tmp0.x = tmp0.x * tmp1.x;
                tmp0.x = pow(2.0, tmp0.x);
                tmp0.x = dot(tmp0.xx, tmp4.xx);
                tmp1.x = -_SpecSmooth * 0.5 + 0.5;
                tmp1.y = _SpecSmooth * 0.5 + 0.5;
                tmp1.y = tmp1.y - tmp1.x;
                tmp0.x = tmp0.x - tmp1.x;
                tmp1.x = 1.0 / tmp1.y;
                tmp0.x = saturate(tmp0.x * tmp1.x);
                tmp1.x = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp1.x;
                tmp0.x = tmp3.w * tmp0.x;
                tmp1.xyz = tmp2.yzw * _LightColor0.xyz;
                tmp5.xyz = _LightColor0.xyz * _SpecColor.xyz;
                tmp5.xyz = tmp0.xxx * tmp5.xyz;
                tmp1.xyz = tmp1.xyz * tmp6.xyz + tmp5.xyz;
                tmp0.xyz = tmp2.yzw * tmp0.yzw + tmp1.xyz;
                tmp0.w = tmp1.w * _WaterGlobalAlpha;
                tmp1.xyz = tmp3.xyz - tmp0.xyz;
                tmp0.xyz = tmp0.www * tmp1.xyz + tmp0.xyz;
                o.sv_target.xyz = tmp4.yzw * _RimColor.www + tmp0.xyz;
                o.sv_target.w = 1.0;
                return o;
            }
            
            #else
            float4 _MainTex_ST;
            float4 _WaterTint;
            float4 _WaterParams;
            float4 _EnvironmentFogParams;
            float _WaterGlobalAlpha;
            float4 _Color;
            float _Bump;
            float _Refract;
            float _RefractMinDist;
            float _RefractFalloffDist;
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
            sampler2D _Mask1;
            sampler2D _BumpTex;
            sampler2D _RefractTex;
            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float4 tangent : TANGENT;
                float4 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
                float4 texcoord3 : TEXCOORD3;
                float4 texcoord4 : TEXCOORD4;
                float4 texcoord5 : TEXCOORD5;
                float3 texcoord6 : TEXCOORD6;
                float4 texcoord8 : TEXCOORD8;
                float4 texcoord9 : TEXCOORD9;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                float4 tmp4;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp1 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp0;
                tmp2 = tmp1.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp2 = unity_MatrixVP._m00_m10_m20_m30 * tmp1.xxxx + tmp2;
                tmp2 = unity_MatrixVP._m02_m12_m22_m32 * tmp1.zzzz + tmp2;
                tmp1 = unity_MatrixVP._m03_m13_m23_m33 * tmp1.wwww + tmp2;
                o.position = tmp1;
                o.texcoord.xy = v.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
                o.texcoord1.w = tmp0.x;
                tmp2.xyz = v.tangent.yyy * unity_ObjectToWorld._m11_m21_m01;
                tmp2.xyz = unity_ObjectToWorld._m10_m20_m00 * v.tangent.xxx + tmp2.xyz;
                tmp2.xyz = unity_ObjectToWorld._m12_m22_m02 * v.tangent.zzz + tmp2.xyz;
                tmp2.w = dot(tmp2.xyz, tmp2.xyz);
                tmp2.w = rsqrt(tmp2.w);
                tmp2.xyz = tmp2.www * tmp2.xyz;
                o.texcoord1.x = tmp2.z;
                tmp3.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp3.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp3.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp2.w = dot(tmp3.xyz, tmp3.xyz);
                tmp2.w = rsqrt(tmp2.w);
                tmp3 = tmp2.wwww * tmp3.xyzz;
                tmp4.xyz = tmp2.xyz * tmp3.wxy;
                tmp4.xyz = tmp3.ywx * tmp2.yzx + -tmp4.xyz;
                tmp2.z = v.tangent.w * unity_WorldTransformParams.w;
                tmp4.xyz = tmp2.zzz * tmp4.xyz;
                o.texcoord1.y = tmp4.x;
                o.texcoord1.z = tmp3.x;
                o.texcoord2.x = tmp2.x;
                o.texcoord3.x = tmp2.y;
                o.texcoord2.w = tmp0.y;
                o.texcoord2.y = tmp4.y;
                o.texcoord3.y = tmp4.z;
                o.texcoord2.z = tmp3.y;
                o.texcoord3.w = tmp0.z;
                o.texcoord4 = tmp0;
                o.texcoord3.z = tmp3.w;
                tmp0.xyz = tmp1.xwy * float3(0.5, 0.5, 0.5 * _ProjectionParams.x); // (was a fixed D3D flip; the XR eye textures need the runtime one)
                o.texcoord5.zw = tmp1.zw;
                o.texcoord5.xy = tmp0.yy + tmp0.xz;
                tmp0.x = tmp3.y * tmp3.y;
                tmp0.x = tmp3.x * tmp3.x + -tmp0.x;
                tmp1 = tmp3.ywzx * tmp3;
                tmp2.x = dot(unity_SHBr, tmp1);
                tmp2.y = dot(unity_SHBg, tmp1);
                tmp2.z = dot(unity_SHBb, tmp1);
                o.texcoord6.xyz = unity_SHC.xyz * tmp0.xxx + tmp2.xyz;
                o.texcoord8 = float4(0.0, 0.0, 0.0, 0.0);
                o.texcoord9 = float4(0.0, 0.0, 0.0, 0.0);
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
                tmp0.y = inp.texcoord1.w;
                tmp0.z = inp.texcoord2.w;
                tmp0.w = inp.texcoord3.w;
                tmp1.xyz = _WorldSpaceCameraPos - tmp0.yzw;
                tmp0.x = dot(tmp1.xyz, tmp1.xyz);
                tmp0.x = rsqrt(tmp0.x);
                tmp2.xyz = tmp0.xxx * tmp1.xyz;
                tmp3.xyz = tmp2.yyy * inp.texcoord2.xyz;
                tmp2.xyw = inp.texcoord1.xyz * tmp2.xxx + tmp3.xyz;
                tmp2.xyz = inp.texcoord3.xyz * tmp2.zzz + tmp2.xyw;
                tmp3.xyz = inp.texcoord4.xyz - _WorldSpaceCameraPos;
                tmp1.w = dot(tmp3.xyz, tmp3.xyz);
                tmp1.w = sqrt(tmp1.w);
                tmp2.w = _EnvironmentFogParams.y - _EnvironmentFogParams.x;
                tmp1.w = tmp1.w - _EnvironmentFogParams.x;
                tmp2.w = 1.0 / tmp2.w;
                tmp1.w = saturate(tmp1.w * tmp2.w);
                tmp2.w = tmp1.w * -2.0 + 3.0;
                tmp1.w = tmp1.w * tmp1.w;
                tmp1.w = tmp1.w * tmp2.w;
                tmp3.xy = inp.texcoord4.yy * _WorldToMapspace._m01_m21;
                tmp3.xy = _WorldToMapspace._m00_m20 * inp.texcoord4.xx + tmp3.xy;
                tmp3.xy = _WorldToMapspace._m02_m22 * inp.texcoord4.zz + tmp3.xy;
                tmp3.xy = tmp3.xy + _WorldToMapspace._m03_m23;
                tmp2.w = _Time.x * 36.5;
                tmp3.xy = tmp3.xy * _WaterParams.zz + tmp2.ww;
                tmp2.w = sin(tmp3.x);
                tmp3.x = cos(tmp3.y);
                tmp3.x = tmp3.x - tmp2.w;
                tmp2.w = tmp3.x * 0.5 + tmp2.w;
                tmp2.w = tmp2.w * 0.5 + 0.5;
                tmp2.w = tmp2.w * _WaterParams.y;
                tmp2.w = tmp2.w * 0.5 + _WaterParams.x;
                tmp3.x = inp.texcoord4.y - tmp2.w;
                tmp2.w = inp.texcoord4.y < tmp2.w;
                tmp3.y = tmp1.w * -_EnvironmentFogParams.w;
                tmp2.w = tmp2.w ? tmp3.y : 99999.0;
                tmp2.w = min(tmp2.w, tmp3.x);
                tmp3.x = 1.0 / _EnvironmentFogParams.z;
                tmp1.w = saturate(tmp1.w * tmp3.x);
                tmp3.x = tmp1.w * -2.0 + 3.0;
                tmp1.w = tmp1.w * tmp1.w;
                tmp1.w = tmp1.w * tmp3.x;
                tmp3.x = saturate(tmp2.w * -999.9999);
                tmp3.y = tmp3.x * -2.0 + 3.0;
                tmp3.x = tmp3.x * tmp3.x;
                tmp3.x = tmp3.x * tmp3.y;
                tmp1.w = min(tmp1.w, tmp3.x);
                tmp3.x = tmp1.w > 0.0;
                if (tmp3.x) {
                    tmp3.x = 1.0 / -_EnvironmentFogParams.w;
                    tmp2.w = saturate(tmp2.w * tmp3.x);
                    tmp3.x = tmp2.w * -2.0 + 3.0;
                    tmp2.w = tmp2.w * tmp2.w;
                    tmp3.x = tmp2.w * tmp3.x;
                    tmp3.y = 0.0;
                    tmp3 = tex2D(_TintTexture, tmp3.xy);
                    tmp3 = tmp3 * _WaterTint;
                } else {
                    tmp3 = float4(0.0, 0.0, 0.0, 0.0);
                }
                tmp1.w = tmp1.w * tmp3.w;
                tmp4 = tex2D(_Mask1, inp.texcoord.xy);
                tmp2.w = dot(tmp2.xyz, tmp2.xyz);
                tmp2.w = rsqrt(tmp2.w);
                tmp2.xyz = tmp2.www * tmp2.xyz;
                tmp5 = tex2D(_BumpTex, inp.texcoord.xy);
                tmp5.x = tmp5.w * tmp5.x;
                tmp4.yz = tmp5.xy * float2(2.0, 2.0) + float2(-1.0, -1.0);
                tmp5.xy = tmp4.yz * _Bump.xx;
                tmp2.w = dot(tmp5.xy, tmp5.xy);
                tmp2.w = min(tmp2.w, 1.0);
                tmp2.w = 1.0 - tmp2.w;
                tmp5.z = sqrt(tmp2.w);
                tmp4.yzw = tmp0.yzw - _WorldSpaceCameraPos;
                tmp2.w = _RefractFalloffDist + _RefractMinDist;
                tmp3.w = dot(tmp4.yzw, tmp4.yzw);
                tmp3.w = sqrt(tmp3.w);
                tmp3.w = tmp3.w - _RefractMinDist;
                tmp2.w = saturate(tmp3.w / tmp2.w);
                tmp2.x = dot(tmp2.xyz, tmp5.xyz);
                tmp2.y = 1.0 - abs(tmp2.x);
                tmp2.y = tmp2.w * tmp2.y;
                tmp2.yz = _Refract.xx * tmp2.yy + inp.texcoord5.xy;
                tmp2.yz = tmp2.yz / inp.texcoord5.ww;
                tmp6 = tex2D(_RefractTex, tmp2.yz);
                tmp2.yzw = _Color.xyz - tmp6.xyz;
                tmp2.yzw = _Color.www * tmp2.yzw + tmp6.xyz;
                tmp2.x = saturate(tmp2.x);
                tmp2.x = 1.0 - tmp2.x;
                tmp3.w = _RimMax - _RimMin;
                tmp2.x = tmp2.x - _RimMin;
                tmp3.w = 1.0 / tmp3.w;
                tmp2.x = saturate(tmp2.x * tmp3.w);
                tmp3.w = tmp2.x * -2.0 + 3.0;
                tmp2.x = tmp2.x * tmp2.x;
                tmp2.x = tmp2.x * tmp3.w;
                tmp4.yzw = tmp2.xxx * _RimColor.xyz;
                tmp2.x = unity_ProbeVolumeParams.x == 1.0;
                if (tmp2.x) {
                    tmp3.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp6.xyz = inp.texcoord2.www * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp6.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord1.www + tmp6.xyz;
                    tmp6.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord3.www + tmp6.xyz;
                    tmp6.xyz = tmp6.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp6.xyz = tmp3.www ? tmp6.xyz : tmp0.yzw;
                    tmp6.xyz = tmp6.xyz - unity_ProbeVolumeMin;
                    tmp6.yzw = tmp6.xyz * unity_ProbeVolumeSizeInv;
                    tmp3.w = tmp6.y * 0.25 + 0.75;
                    tmp5.w = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp6.x = max(tmp3.w, tmp5.w);
                    tmp6 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp6.xzw);
                } else {
                    tmp6 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp3.w = saturate(dot(tmp6, unity_OcclusionMaskSelector));
                tmp6.x = dot(inp.texcoord1.xyz, tmp5.xyz);
                tmp6.y = dot(inp.texcoord2.xyz, tmp5.xyz);
                tmp6.z = dot(inp.texcoord3.xyz, tmp5.xyz);
                tmp5.x = dot(tmp6.xyz, tmp6.xyz);
                tmp5.x = rsqrt(tmp5.x);
                tmp5.xyz = tmp5.xxx * tmp6.xyz;
                if (tmp2.x) {
                    tmp2.x = unity_ProbeVolumeParams.y == 1.0;
                    tmp6.xyz = inp.texcoord2.www * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp6.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord1.www + tmp6.xyz;
                    tmp6.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord3.www + tmp6.xyz;
                    tmp6.xyz = tmp6.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp0.yzw = tmp2.xxx ? tmp6.xyz : tmp0.yzw;
                    tmp0.yzw = tmp0.yzw - unity_ProbeVolumeMin;
                    tmp6.yzw = tmp0.yzw * unity_ProbeVolumeSizeInv;
                    tmp0.y = tmp6.y * 0.25;
                    tmp0.z = unity_ProbeVolumeParams.z * 0.5;
                    tmp0.w = -unity_ProbeVolumeParams.z * 0.5 + 0.25;
                    tmp0.y = max(tmp0.z, tmp0.y);
                    tmp6.x = min(tmp0.w, tmp0.y);
                    tmp7 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp6.xzw);
                    tmp0.yzw = tmp6.xzw + float3(0.25, 0.0, 0.0);
                    tmp8 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp0.yzw);
                    tmp0.yzw = tmp6.xzw + float3(0.5, 0.0, 0.0);
                    tmp6 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp0.yzw);
                    tmp5.w = 1.0;
                    tmp7.x = dot(tmp7, tmp5);
                    tmp7.y = dot(tmp8, tmp5);
                    tmp7.z = dot(tmp6, tmp5);
                } else {
                    tmp5.w = 1.0;
                    tmp7.x = dot(unity_SHAr, tmp5);
                    tmp7.y = dot(unity_SHAg, tmp5);
                    tmp7.z = dot(unity_SHAb, tmp5);
                }
                tmp0.yzw = tmp7.xyz + inp.texcoord6.xyz;
                tmp2.x = dot(tmp5.xyz, _WorldSpaceLightPos0.xyz);
                tmp2.x = max(tmp2.x, 0.0);
                tmp5.w = -_RampSmooth * 0.5 + _RampThreshold;
                tmp6.x = _RampSmooth * 0.5 + _RampThreshold;
                tmp6.x = tmp6.x - tmp5.w;
                tmp2.x = tmp2.x - tmp5.w;
                tmp5.w = 1.0 / tmp6.x;
                tmp2.x = saturate(tmp2.x * tmp5.w);
                tmp5.w = tmp2.x * -2.0 + 3.0;
                tmp2.x = tmp2.x * tmp2.x;
                tmp2.x = tmp2.x * tmp5.w;
                tmp2.x = tmp3.w * tmp2.x;
                tmp6.xyz = _SColor.xyz - _HColor.xyz;
                tmp6.xyz = _SColor.www * tmp6.xyz + _HColor.xyz;
                tmp7.xyz = _HColor.xyz - tmp6.xyz;
                tmp6.xyz = tmp2.xxx * tmp7.xyz + tmp6.xyz;
                tmp1.xyz = tmp1.xyz * tmp0.xxx + _WorldSpaceLightPos0.xyz;
                tmp0.x = dot(tmp1.xyz, tmp1.xyz);
                tmp0.x = rsqrt(tmp0.x);
                tmp1.xyz = tmp0.xxx * tmp1.xyz;
                tmp0.x = dot(tmp5.xyz, tmp1.xyz);
                tmp0 = max(tmp0, float4(0.0, 0.0, 0.0, 0.0));
                tmp1.x = _Shininess * 128.0;
                tmp0.x = log(tmp0.x);
                tmp0.x = tmp0.x * tmp1.x;
                tmp0.x = pow(2.0, tmp0.x);
                tmp0.x = dot(tmp0.xx, tmp4.xx);
                tmp1.x = -_SpecSmooth * 0.5 + 0.5;
                tmp1.y = _SpecSmooth * 0.5 + 0.5;
                tmp1.y = tmp1.y - tmp1.x;
                tmp0.x = tmp0.x - tmp1.x;
                tmp1.x = 1.0 / tmp1.y;
                tmp0.x = saturate(tmp0.x * tmp1.x);
                tmp1.x = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp1.x;
                tmp0.x = tmp3.w * tmp0.x;
                tmp1.xyz = tmp2.yzw * _LightColor0.xyz;
                tmp5.xyz = _LightColor0.xyz * _SpecColor.xyz;
                tmp5.xyz = tmp0.xxx * tmp5.xyz;
                tmp1.xyz = tmp1.xyz * tmp6.xyz + tmp5.xyz;
                tmp0.xyz = tmp2.yzw * tmp0.yzw + tmp1.xyz;
                tmp0.w = tmp1.w * _WaterGlobalAlpha;
                tmp1.xyz = tmp3.xyz - tmp0.xyz;
                tmp0.xyz = tmp0.www * tmp1.xyz + tmp0.xyz;
                o.sv_target.xyz = tmp4.yzw * _RimColor.www + tmp0.xyz;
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
            Stencil {
                Ref 15
                Comp Always
                Pass Replace
                Fail Keep
                ZFail Keep
            }
            Tags {
                "LIGHTMODE"="FORWARDADD"
                "QUEUE"="Transparent"
                "RenderType"="Opaque"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            #include "Lighting.cginc"
            float4 _MainTex_ST;
            float4x4 unity_WorldToLight;
            float4 _Color;
            float _Bump;
            float _Refract;
            float _RefractMinDist;
            float _RefractFalloffDist;
            float _Shininess;
            float4 _HColor;
            float _RampThreshold;
            float _RampSmooth;
            float _SpecSmooth;
            sampler2D _Mask1;
            sampler2D _BumpTex;
            sampler2D _RefractTex;
            sampler2D _LightTexture0;
            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float4 tangent : TANGENT;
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
                float3 texcoord3 : TEXCOORD3;
                float3 texcoord4 : TEXCOORD4;
                float4 texcoord5 : TEXCOORD5;
                float4 texcoord6 : TEXCOORD6;
                float3 texcoord7 : TEXCOORD7;
                float4 texcoord8 : TEXCOORD8;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                float4 tmp4;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp1 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp0;
                tmp2 = tmp1.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp2 = unity_MatrixVP._m00_m10_m20_m30 * tmp1.xxxx + tmp2;
                tmp2 = unity_MatrixVP._m02_m12_m22_m32 * tmp1.zzzz + tmp2;
                tmp1 = unity_MatrixVP._m03_m13_m23_m33 * tmp1.wwww + tmp2;
                o.position = tmp1;
                o.texcoord.xy = v.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
                tmp2.y = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp2.z = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp2.x = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp2.w = dot(tmp2.xyz, tmp2.xyz);
                tmp2.w = rsqrt(tmp2.w);
                tmp2.xyz = tmp2.www * tmp2.xyz;
                tmp3.xyz = v.tangent.yyy * unity_ObjectToWorld._m11_m21_m01;
                tmp3.xyz = unity_ObjectToWorld._m10_m20_m00 * v.tangent.xxx + tmp3.xyz;
                tmp3.xyz = unity_ObjectToWorld._m12_m22_m02 * v.tangent.zzz + tmp3.xyz;
                tmp2.w = dot(tmp3.xyz, tmp3.xyz);
                tmp2.w = rsqrt(tmp2.w);
                tmp3.xyz = tmp2.www * tmp3.xyz;
                tmp4.xyz = tmp2.xyz * tmp3.xyz;
                tmp4.xyz = tmp2.zxy * tmp3.yzx + -tmp4.xyz;
                tmp2.w = v.tangent.w * unity_WorldTransformParams.w;
                tmp4.xyz = tmp2.www * tmp4.xyz;
                o.texcoord1.y = tmp4.x;
                o.texcoord1.x = tmp3.z;
                o.texcoord1.z = tmp2.y;
                o.texcoord2.x = tmp3.x;
                o.texcoord3.x = tmp3.y;
                o.texcoord2.z = tmp2.z;
                o.texcoord3.z = tmp2.x;
                o.texcoord2.y = tmp4.y;
                o.texcoord3.y = tmp4.z;
                o.texcoord4.xyz = tmp0.xyz;
                o.texcoord5 = tmp0;
                tmp2.xyz = tmp1.xwy * float3(0.5, 0.5, 0.5 * _ProjectionParams.x); // (was a fixed D3D flip; the XR eye textures need the runtime one)
                o.texcoord6.zw = tmp1.zw;
                o.texcoord6.xy = tmp2.yy + tmp2.xz;
                tmp1.xyz = tmp0.yyy * unity_WorldToLight._m01_m11_m21;
                tmp1.xyz = unity_WorldToLight._m00_m10_m20 * tmp0.xxx + tmp1.xyz;
                tmp0.xyz = unity_WorldToLight._m02_m12_m22 * tmp0.zzz + tmp1.xyz;
                o.texcoord7.xyz = unity_WorldToLight._m03_m13_m23 * tmp0.www + tmp0.xyz;
                o.texcoord8 = float4(0.0, 0.0, 0.0, 0.0);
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
                tmp0.xyz = _WorldSpaceLightPos0.xyz - inp.texcoord4.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp1.xyz = tmp0.www * tmp0.xyz;
                tmp2.xyz = _WorldSpaceCameraPos - inp.texcoord4.xyz;
                tmp1.w = dot(tmp2.xyz, tmp2.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp2.xyz = tmp1.www * tmp2.xyz;
                tmp3.xyz = tmp2.yyy * inp.texcoord2.xyz;
                tmp3.xyz = inp.texcoord1.xyz * tmp2.xxx + tmp3.xyz;
                tmp3.xyz = inp.texcoord3.xyz * tmp2.zzz + tmp3.xyz;
                tmp4 = tex2D(_Mask1, inp.texcoord.xy);
                tmp1.w = dot(tmp3.xyz, tmp3.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp3.xyz = tmp1.www * tmp3.xyz;
                tmp5 = tex2D(_BumpTex, inp.texcoord.xy);
                tmp5.x = tmp5.w * tmp5.x;
                tmp4.yz = tmp5.xy * float2(2.0, 2.0) + float2(-1.0, -1.0);
                tmp5.xy = tmp4.yz * _Bump.xx;
                tmp1.w = dot(tmp5.xy, tmp5.xy);
                tmp1.w = min(tmp1.w, 1.0);
                tmp1.w = 1.0 - tmp1.w;
                tmp5.z = sqrt(tmp1.w);
                tmp4.yzw = inp.texcoord4.xyz - _WorldSpaceCameraPos;
                tmp1.w = _RefractFalloffDist + _RefractMinDist;
                tmp2.w = dot(tmp4.yzw, tmp4.yzw);
                tmp2.w = sqrt(tmp2.w);
                tmp2.w = tmp2.w - _RefractMinDist;
                tmp1.w = saturate(tmp2.w / tmp1.w);
                tmp2.w = dot(tmp3.xyz, tmp5.xyz);
                tmp2.w = 1.0 - abs(tmp2.w);
                tmp1.w = tmp1.w * tmp2.w;
                tmp3.xy = _Refract.xx * tmp1.ww + inp.texcoord6.xy;
                tmp3.xy = tmp3.xy / inp.texcoord6.ww;
                tmp3 = tex2D(_RefractTex, tmp3.xy);
                tmp4.yzw = _Color.xyz - tmp3.xyz;
                tmp3.xyz = _Color.www * tmp4.yzw + tmp3.xyz;
                tmp4.yzw = inp.texcoord4.yyy * unity_WorldToLight._m01_m11_m21;
                tmp4.yzw = unity_WorldToLight._m00_m10_m20 * inp.texcoord4.xxx + tmp4.yzw;
                tmp4.yzw = unity_WorldToLight._m02_m12_m22 * inp.texcoord4.zzz + tmp4.yzw;
                tmp4.yzw = tmp4.yzw + unity_WorldToLight._m03_m13_m23;
                tmp1.w = unity_ProbeVolumeParams.x == 1.0;
                if (tmp1.w) {
                    tmp1.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp6.xyz = inp.texcoord4.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp6.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord4.xxx + tmp6.xyz;
                    tmp6.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord4.zzz + tmp6.xyz;
                    tmp6.xyz = tmp6.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp6.xyz = tmp1.www ? tmp6.xyz : inp.texcoord4.xyz;
                    tmp6.xyz = tmp6.xyz - unity_ProbeVolumeMin;
                    tmp6.yzw = tmp6.xyz * unity_ProbeVolumeSizeInv;
                    tmp1.w = tmp6.y * 0.25 + 0.75;
                    tmp2.w = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp6.x = max(tmp1.w, tmp2.w);
                    tmp6 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp6.xzw);
                } else {
                    tmp6 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp1.w = saturate(dot(tmp6, unity_OcclusionMaskSelector));
                tmp2.w = dot(tmp4.yzw, tmp4.yzw);
                tmp6 = tex2D(_LightTexture0, tmp2.ww);
                tmp1.w = tmp1.w * tmp6.x;
                tmp6.x = dot(inp.texcoord1.xyz, tmp5.xyz);
                tmp6.y = dot(inp.texcoord2.xyz, tmp5.xyz);
                tmp6.z = dot(inp.texcoord3.xyz, tmp5.xyz);
                tmp2.w = dot(tmp6.xyz, tmp6.xyz);
                tmp2.w = rsqrt(tmp2.w);
                tmp4.yzw = tmp2.www * tmp6.xyz;
                tmp5.xyz = tmp1.www * _LightColor0.xyz;
                tmp1.x = dot(tmp4.yzw, tmp1.xyz);
                tmp1.x = max(tmp1.x, 0.0);
                tmp1.y = -_RampSmooth * 0.5 + _RampThreshold;
                tmp1.z = _RampSmooth * 0.5 + _RampThreshold;
                tmp1.xz = tmp1.xz - tmp1.yy;
                tmp1.y = 1.0 / tmp1.z;
                tmp1.x = saturate(tmp1.y * tmp1.x);
                tmp1.y = tmp1.x * -2.0 + 3.0;
                tmp1.x = tmp1.x * tmp1.x;
                tmp1.x = tmp1.x * tmp1.y;
                tmp1.xyz = tmp1.xxx * _HColor.xyz;
                tmp0.xyz = tmp0.xyz * tmp0.www + tmp2.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp0.x = dot(tmp4.yzw, tmp0.xyz);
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
                tmp0.yzw = tmp3.xyz * tmp5.xyz;
                tmp2.xyz = tmp5.xyz * _SpecColor.xyz;
                tmp2.xyz = tmp0.xxx * tmp2.xyz;
                o.sv_target.xyz = tmp0.yzw * tmp1.xyz + tmp2.xyz;
                o.sv_target.w = 1.0;
                return o;
            }
            
            ENDCG
        }
    }
    Fallback "Diffuse"
}


