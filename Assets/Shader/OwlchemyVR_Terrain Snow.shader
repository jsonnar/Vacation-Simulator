Shader "OwlchemyVR/Terrain Snow" {
    Properties {
        [TCP2HeaderHelp(BASE, Base Properties)] _Color ("Color", Color) = (1, 1, 1, 1)
        _MainTex ("Main Texture", 2D) = "white" {}
        [TCP2Separator] [TCP2Header(RAMP SETTINGS)] _RampThreshold ("Ramp Threshold", Range(0, 1)) = 0.2
        _RampSmooth ("Ramp Smoothing", Range(0.001, 1)) = 0.8
        [TCP2Separator] [Header( Triplanar Mask )] [Space] [TCP2Vector4Floats(Triplanar Parameters,Contrast X,Contrast Y,Contrast Z,Smoothing,1,16,1,16,1,16,0.05,1)] _TriplanarBlendStrength ("Strength (XYZ) Smoothing (W)", Vector) = (2, 8, 2, 0.5)
        [TCP2HeaderHelp(EMISSION, Emission)] _EmissionColor ("Emission Color", Color) = (1, 1, 1, 1)
        [TCP2HeaderHelp(SPECULAR, Specular)] _SpecColor ("Specular Color", Color) = (0.5, 0.5, 0.5, 1)
        _Shininess ("Shininess", Range(0, 2)) = 0.1
        _SpecSmooth ("Smoothness", Range(0, 1)) = 0.05
        [TCP2Separator] [Enum(UnityEngine.Rendering.CullMode)] _Cull ("Cull", Float) = 2
        [HideInInspector] __dummy__ ("unused", Float) = 0
    }
    SubShader {
        Tags {
            "RenderType"="Opaque"
        }
        Pass {
            Name "FORWARD"
            Cull [_Cull]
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
            float4 _WaterTint;
            float4 _EnvironmentFogParams;
            float3 _LocalizedFogCenter;
            float3 _LocalizedFogExtents;
            float _WaterGlobalAlpha;
            float4 _MainTex_ST;
            float4 _TriplanarBlendStrength;
            float4 _EmissionColor;
            float4 _HColor;
            float4 _SColor;
            float _RampThreshold;
            float _RampSmooth;
            float _SpecSmooth;
            float4 _Color;
            sampler2D _TintTexture;
            sampler2D _MainTex;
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
                float3 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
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
                tmp1.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp1.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp1.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp1.w = dot(tmp1.xyz, tmp1.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp1.xyz = tmp1.www * tmp1.xyz;
                o.texcoord.xyz = tmp1.xyz;
                o.texcoord1.xyz = tmp0.xyz;
                o.texcoord2 = tmp0;
                o.texcoord3 = v.color;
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
                tmp0.xyz = inp.texcoord2.xyz - _WorldSpaceCameraPos;
                tmp0.x = dot(tmp0.xyz, tmp0.xyz);
                tmp0.x = sqrt(tmp0.x);
                tmp0.y = _EnvironmentFogParams.y - _EnvironmentFogParams.x;
                tmp0.x = tmp0.x - _EnvironmentFogParams.x;
                tmp0.y = 1.0 / tmp0.y;
                tmp0.x = saturate(tmp0.y * tmp0.x);
                tmp0.y = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.yzw = inp.texcoord2.xyz - _LocalizedFogCenter;
                tmp0.yzw = abs(tmp0.yzw) - _LocalizedFogExtents;
                tmp1.xyz = max(tmp0.yzw, float3(0.0, 0.0, 0.0));
                tmp1.x = dot(tmp1.xyz, tmp1.xyz);
                tmp1.x = sqrt(tmp1.x);
                tmp0.z = max(tmp0.w, tmp0.z);
                tmp0.y = max(tmp0.z, tmp0.y);
                tmp0.y = min(tmp0.y, 0.0);
                tmp0.y = tmp0.y + tmp1.x;
                tmp0.z = _LocalizedFogCenter.y + _LocalizedFogExtents.y;
                tmp0.y = tmp0.y <= 0.000001;
                tmp0.y = uint1(tmp0.y) & uint1(1);
                tmp0.z = inp.texcoord2.y - tmp0.z;
                tmp0.z = tmp0.y * tmp0.z;
                tmp0.w = tmp0.x * -_EnvironmentFogParams.w;
                tmp0.z = min(tmp0.w, tmp0.z);
                tmp0.y = tmp0.y * tmp0.z;
                tmp0.z = 1.0 / _EnvironmentFogParams.z;
                tmp0.x = saturate(tmp0.z * tmp0.x);
                tmp0.z = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp0.z;
                tmp0.z = saturate(tmp0.y * -999.9999);
                tmp0.w = tmp0.z * -2.0 + 3.0;
                tmp0.z = tmp0.z * tmp0.z;
                tmp0.z = tmp0.z * tmp0.w;
                tmp0.x = min(tmp0.z, tmp0.x);
                tmp0.z = tmp0.x > 0.0;
                if (tmp0.z) {
                    tmp0.z = 1.0 / -_EnvironmentFogParams.w;
                    tmp0.y = saturate(tmp0.z * tmp0.y);
                    tmp0.z = tmp0.y * -2.0 + 3.0;
                    tmp0.y = tmp0.y * tmp0.y;
                    tmp1.x = tmp0.y * tmp0.z;
                    tmp1.y = 0.0;
                    tmp1 = tex2D(_TintTexture, tmp1.xy);
                    tmp1 = tmp1 * _WaterTint;
                } else {
                    tmp1 = float4(0.0, 0.0, 0.0, 0.0);
                }
                tmp0.x = tmp0.x * tmp1.w;
                tmp2 = inp.texcoord1.xzxy * _MainTex_ST + _MainTex_ST;
                tmp3 = tex2D(_MainTex, tmp2.xy);
                tmp2 = tex2D(_MainTex, tmp2.zw);
                tmp0.yz = inp.texcoord1.zy * _MainTex_ST.xy + _MainTex_ST.zw;
                tmp4 = tex2D(_MainTex, tmp0.yz);
                tmp0.yzw = _TriplanarBlendStrength.xyz / _TriplanarBlendStrength.www;
                tmp5.xyz = log(abs(inp.texcoord.xyz));
                tmp0.yzw = tmp0.yzw * tmp5.xyz;
                tmp0.yzw = pow(2.0, tmp0.yzw);
                tmp1.w = tmp0.z + tmp0.y;
                tmp1.w = tmp0.w + tmp1.w;
                tmp0.yzw = tmp0.yzw / tmp1.www;
                tmp3.xyz = tmp0.zzz * tmp3.xyz;
                tmp3.xyz = tmp4.xyz * tmp0.yyy + tmp3.xyz;
                tmp0.yzw = tmp2.xyz * tmp0.www + tmp3.xyz;
                tmp2.xyz = inp.texcoord1.xyz - _WorldSpaceCameraPos;
                tmp1.w = dot(tmp2.xyz, tmp2.xyz);
                tmp1.w = sqrt(tmp1.w);
                tmp2.xyz = inp.texcoord3.xyz * _Color.xyz;
                tmp0.yzw = tmp0.yzw * _Color.xyz;
                tmp1.w = tmp1.w - 5.0;
                tmp1.w = saturate(-tmp1.w * 0.01538462 + 1.0);
                tmp0.yzw = tmp0.yzw * inp.texcoord3.xyz + -tmp2.xyz;
                tmp0.yzw = tmp1.www * tmp0.yzw + tmp2.xyz;
                tmp1.w = unity_ProbeVolumeParams.x == 1.0;
                if (tmp1.w) {
                    tmp2.x = unity_ProbeVolumeParams.y == 1.0;
                    tmp2.yzw = inp.texcoord1.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp2.yzw = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord1.xxx + tmp2.yzw;
                    tmp2.yzw = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord1.zzz + tmp2.yzw;
                    tmp2.yzw = tmp2.yzw + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp2.xyz = tmp2.xxx ? tmp2.yzw : inp.texcoord1.xyz;
                    tmp2.xyz = tmp2.xyz - unity_ProbeVolumeMin;
                    tmp2.yzw = tmp2.xyz * unity_ProbeVolumeSizeInv;
                    tmp2.y = tmp2.y * 0.25 + 0.75;
                    tmp3.x = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp2.x = max(tmp2.y, tmp3.x);
                    tmp2 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp2.xzw);
                } else {
                    tmp2 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp2.x = saturate(dot(tmp2, unity_OcclusionMaskSelector));
                if (tmp1.w) {
                    tmp1.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp2.yzw = inp.texcoord1.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp2.yzw = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord1.xxx + tmp2.yzw;
                    tmp2.yzw = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord1.zzz + tmp2.yzw;
                    tmp2.yzw = tmp2.yzw + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp2.yzw = tmp1.www ? tmp2.yzw : inp.texcoord1.xyz;
                    tmp2.yzw = tmp2.yzw - unity_ProbeVolumeMin;
                    tmp3.yzw = tmp2.yzw * unity_ProbeVolumeSizeInv;
                    tmp1.w = tmp3.y * 0.25;
                    tmp2.y = unity_ProbeVolumeParams.z * 0.5;
                    tmp2.z = -unity_ProbeVolumeParams.z * 0.5 + 0.25;
                    tmp1.w = max(tmp1.w, tmp2.y);
                    tmp3.x = min(tmp2.z, tmp1.w);
                    tmp4 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp3.xzw);
                    tmp2.yzw = tmp3.xzw + float3(0.25, 0.0, 0.0);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp2.yzw);
                    tmp2.yzw = tmp3.xzw + float3(0.5, 0.0, 0.0);
                    tmp3 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp2.yzw);
                    tmp6.xyz = inp.texcoord.xyz;
                    tmp6.w = 1.0;
                    tmp4.x = dot(tmp4, tmp6);
                    tmp4.y = dot(tmp5, tmp6);
                    tmp4.z = dot(tmp3, tmp6);
                } else {
                    tmp3.xyz = inp.texcoord.xyz;
                    tmp3.w = 1.0;
                    tmp4.x = dot(unity_SHAr, tmp3);
                    tmp4.y = dot(unity_SHAg, tmp3);
                    tmp4.z = dot(unity_SHAb, tmp3);
                }
                tmp2.yzw = tmp4.xyz + inp.texcoord4.xyz;
                tmp2.yzw = max(tmp2.yzw, float3(0.0, 0.0, 0.0));
                tmp1.w = dot(inp.texcoord.xyz, inp.texcoord.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp3.xyz = tmp1.www * inp.texcoord.xyz;
                tmp1.w = dot(tmp3.xyz, _WorldSpaceLightPos0.xyz);
                tmp1.w = max(tmp1.w, 0.0);
                tmp3.x = -_RampSmooth * 0.5 + _RampThreshold;
                tmp3.y = _RampSmooth * 0.5 + _RampThreshold;
                tmp3.y = tmp3.y - tmp3.x;
                tmp1.w = tmp1.w - tmp3.x;
                tmp3.x = 1.0 / tmp3.y;
                tmp1.w = saturate(tmp1.w * tmp3.x);
                tmp3.x = tmp1.w * -2.0 + 3.0;
                tmp1.w = tmp1.w * tmp1.w;
                tmp1.w = tmp1.w * tmp3.x;
                tmp1.w = tmp2.x * tmp1.w;
                tmp3.xyz = _SColor.xyz - _HColor.xyz;
                tmp3.xyz = _SColor.www * tmp3.xyz + _HColor.xyz;
                tmp4.xyz = _HColor.xyz - tmp3.xyz;
                tmp3.xyz = tmp1.www * tmp4.xyz + tmp3.xyz;
                tmp1.w = -_SpecSmooth * 0.5 + 0.5;
                tmp3.w = _SpecSmooth * 0.5 + 0.5;
                tmp3.w = tmp3.w - tmp1.w;
                tmp3.w = 1.0 / tmp3.w;
                tmp1.w = saturate(-tmp1.w * tmp3.w);
                tmp3.w = tmp1.w * -2.0 + 3.0;
                tmp1.w = tmp1.w * tmp1.w;
                tmp1.w = tmp1.w * tmp3.w;
                tmp1.w = tmp2.x * tmp1.w;
                tmp4.xyz = tmp0.yzw * _LightColor0.xyz;
                tmp5.xyz = _LightColor0.xyz * _SpecColor.xyz;
                tmp5.xyz = tmp1.www * tmp5.xyz;
                tmp3.xyz = tmp4.xyz * tmp3.xyz + tmp5.xyz;
                tmp0.yzw = tmp0.yzw * tmp2.yzw + tmp3.xyz;
                tmp0.x = tmp0.x * _WaterGlobalAlpha;
                tmp1.xyz = tmp1.xyz - tmp0.yzw;
                tmp0.xyz = tmp0.xxx * tmp1.xyz + tmp0.yzw;
                o.sv_target.xyz = _EmissionColor.www * _EmissionColor.xyz + tmp0.xyz;
                o.sv_target.w = 1.0;
                return o;
            }
            
            #else
            float4 _WaterTint;
            float4 _WaterParams;
            float4 _EnvironmentFogParams;
            float _WaterGlobalAlpha;
            float4 _MainTex_ST;
            float4 _TriplanarBlendStrength;
            float4 _EmissionColor;
            float4 _HColor;
            float4 _SColor;
            float _RampThreshold;
            float _RampSmooth;
            float _SpecSmooth;
            float4x4 _WorldToMapspace;
            float4 _Color;
            sampler2D _TintTexture;
            sampler2D _MainTex;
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
                float3 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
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
                tmp1.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp1.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp1.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp1.w = dot(tmp1.xyz, tmp1.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp1.xyz = tmp1.www * tmp1.xyz;
                o.texcoord.xyz = tmp1.xyz;
                o.texcoord1.xyz = tmp0.xyz;
                o.texcoord2 = tmp0;
                o.texcoord3 = v.color;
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
                tmp0.xyz = inp.texcoord2.xyz - _WorldSpaceCameraPos;
                tmp0.x = dot(tmp0.xyz, tmp0.xyz);
                tmp0.x = sqrt(tmp0.x);
                tmp0.y = _EnvironmentFogParams.y - _EnvironmentFogParams.x;
                tmp0.x = tmp0.x - _EnvironmentFogParams.x;
                tmp0.y = 1.0 / tmp0.y;
                tmp0.x = saturate(tmp0.y * tmp0.x);
                tmp0.y = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.yz = inp.texcoord2.yy * _WorldToMapspace._m01_m21;
                tmp0.yz = _WorldToMapspace._m00_m20 * inp.texcoord2.xx + tmp0.yz;
                tmp0.yz = _WorldToMapspace._m02_m22 * inp.texcoord2.zz + tmp0.yz;
                tmp0.yz = tmp0.yz + _WorldToMapspace._m03_m23;
                tmp0.w = _Time.x * 36.5;
                tmp0.yz = tmp0.yz * _WaterParams.zz + tmp0.ww;
                tmp0.y = sin(tmp0.y);
                tmp0.z = cos(tmp0.z);
                tmp0.z = tmp0.z - tmp0.y;
                tmp0.y = tmp0.z * 0.5 + tmp0.y;
                tmp0.y = tmp0.y * 0.5 + 0.5;
                tmp0.y = tmp0.y * _WaterParams.y;
                tmp0.y = tmp0.y * 0.5 + _WaterParams.x;
                tmp0.z = inp.texcoord2.y - tmp0.y;
                tmp0.y = inp.texcoord2.y < tmp0.y;
                tmp0.w = tmp0.x * -_EnvironmentFogParams.w;
                tmp0.y = tmp0.y ? tmp0.w : 99999.0;
                tmp0.y = min(tmp0.y, tmp0.z);
                tmp0.z = 1.0 / _EnvironmentFogParams.z;
                tmp0.x = saturate(tmp0.z * tmp0.x);
                tmp0.z = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp0.z;
                tmp0.z = saturate(tmp0.y * -999.9999);
                tmp0.w = tmp0.z * -2.0 + 3.0;
                tmp0.z = tmp0.z * tmp0.z;
                tmp0.z = tmp0.z * tmp0.w;
                tmp0.x = min(tmp0.z, tmp0.x);
                tmp0.z = tmp0.x > 0.0;
                if (tmp0.z) {
                    tmp0.z = 1.0 / -_EnvironmentFogParams.w;
                    tmp0.y = saturate(tmp0.z * tmp0.y);
                    tmp0.z = tmp0.y * -2.0 + 3.0;
                    tmp0.y = tmp0.y * tmp0.y;
                    tmp1.x = tmp0.y * tmp0.z;
                    tmp1.y = 0.0;
                    tmp1 = tex2D(_TintTexture, tmp1.xy);
                    tmp1 = tmp1 * _WaterTint;
                } else {
                    tmp1 = float4(0.0, 0.0, 0.0, 0.0);
                }
                tmp0.x = tmp0.x * tmp1.w;
                tmp2 = inp.texcoord1.xzxy * _MainTex_ST + _MainTex_ST;
                tmp3 = tex2D(_MainTex, tmp2.xy);
                tmp2 = tex2D(_MainTex, tmp2.zw);
                tmp0.yz = inp.texcoord1.zy * _MainTex_ST.xy + _MainTex_ST.zw;
                tmp4 = tex2D(_MainTex, tmp0.yz);
                tmp0.yzw = _TriplanarBlendStrength.xyz / _TriplanarBlendStrength.www;
                tmp5.xyz = log(abs(inp.texcoord.xyz));
                tmp0.yzw = tmp0.yzw * tmp5.xyz;
                tmp0.yzw = pow(2.0, tmp0.yzw);
                tmp1.w = tmp0.z + tmp0.y;
                tmp1.w = tmp0.w + tmp1.w;
                tmp0.yzw = tmp0.yzw / tmp1.www;
                tmp3.xyz = tmp0.zzz * tmp3.xyz;
                tmp3.xyz = tmp4.xyz * tmp0.yyy + tmp3.xyz;
                tmp0.yzw = tmp2.xyz * tmp0.www + tmp3.xyz;
                tmp2.xyz = inp.texcoord1.xyz - _WorldSpaceCameraPos;
                tmp1.w = dot(tmp2.xyz, tmp2.xyz);
                tmp1.w = sqrt(tmp1.w);
                tmp2.xyz = inp.texcoord3.xyz * _Color.xyz;
                tmp0.yzw = tmp0.yzw * _Color.xyz;
                tmp1.w = tmp1.w - 5.0;
                tmp1.w = saturate(-tmp1.w * 0.01538462 + 1.0);
                tmp0.yzw = tmp0.yzw * inp.texcoord3.xyz + -tmp2.xyz;
                tmp0.yzw = tmp1.www * tmp0.yzw + tmp2.xyz;
                tmp1.w = unity_ProbeVolumeParams.x == 1.0;
                if (tmp1.w) {
                    tmp2.x = unity_ProbeVolumeParams.y == 1.0;
                    tmp2.yzw = inp.texcoord1.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp2.yzw = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord1.xxx + tmp2.yzw;
                    tmp2.yzw = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord1.zzz + tmp2.yzw;
                    tmp2.yzw = tmp2.yzw + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp2.xyz = tmp2.xxx ? tmp2.yzw : inp.texcoord1.xyz;
                    tmp2.xyz = tmp2.xyz - unity_ProbeVolumeMin;
                    tmp2.yzw = tmp2.xyz * unity_ProbeVolumeSizeInv;
                    tmp2.y = tmp2.y * 0.25 + 0.75;
                    tmp3.x = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp2.x = max(tmp2.y, tmp3.x);
                    tmp2 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp2.xzw);
                } else {
                    tmp2 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp2.x = saturate(dot(tmp2, unity_OcclusionMaskSelector));
                if (tmp1.w) {
                    tmp1.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp2.yzw = inp.texcoord1.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp2.yzw = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord1.xxx + tmp2.yzw;
                    tmp2.yzw = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord1.zzz + tmp2.yzw;
                    tmp2.yzw = tmp2.yzw + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp2.yzw = tmp1.www ? tmp2.yzw : inp.texcoord1.xyz;
                    tmp2.yzw = tmp2.yzw - unity_ProbeVolumeMin;
                    tmp3.yzw = tmp2.yzw * unity_ProbeVolumeSizeInv;
                    tmp1.w = tmp3.y * 0.25;
                    tmp2.y = unity_ProbeVolumeParams.z * 0.5;
                    tmp2.z = -unity_ProbeVolumeParams.z * 0.5 + 0.25;
                    tmp1.w = max(tmp1.w, tmp2.y);
                    tmp3.x = min(tmp2.z, tmp1.w);
                    tmp4 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp3.xzw);
                    tmp2.yzw = tmp3.xzw + float3(0.25, 0.0, 0.0);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp2.yzw);
                    tmp2.yzw = tmp3.xzw + float3(0.5, 0.0, 0.0);
                    tmp3 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp2.yzw);
                    tmp6.xyz = inp.texcoord.xyz;
                    tmp6.w = 1.0;
                    tmp4.x = dot(tmp4, tmp6);
                    tmp4.y = dot(tmp5, tmp6);
                    tmp4.z = dot(tmp3, tmp6);
                } else {
                    tmp3.xyz = inp.texcoord.xyz;
                    tmp3.w = 1.0;
                    tmp4.x = dot(unity_SHAr, tmp3);
                    tmp4.y = dot(unity_SHAg, tmp3);
                    tmp4.z = dot(unity_SHAb, tmp3);
                }
                tmp2.yzw = tmp4.xyz + inp.texcoord4.xyz;
                tmp2.yzw = max(tmp2.yzw, float3(0.0, 0.0, 0.0));
                tmp1.w = dot(inp.texcoord.xyz, inp.texcoord.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp3.xyz = tmp1.www * inp.texcoord.xyz;
                tmp1.w = dot(tmp3.xyz, _WorldSpaceLightPos0.xyz);
                tmp1.w = max(tmp1.w, 0.0);
                tmp3.x = -_RampSmooth * 0.5 + _RampThreshold;
                tmp3.y = _RampSmooth * 0.5 + _RampThreshold;
                tmp3.y = tmp3.y - tmp3.x;
                tmp1.w = tmp1.w - tmp3.x;
                tmp3.x = 1.0 / tmp3.y;
                tmp1.w = saturate(tmp1.w * tmp3.x);
                tmp3.x = tmp1.w * -2.0 + 3.0;
                tmp1.w = tmp1.w * tmp1.w;
                tmp1.w = tmp1.w * tmp3.x;
                tmp1.w = tmp2.x * tmp1.w;
                tmp3.xyz = _SColor.xyz - _HColor.xyz;
                tmp3.xyz = _SColor.www * tmp3.xyz + _HColor.xyz;
                tmp4.xyz = _HColor.xyz - tmp3.xyz;
                tmp3.xyz = tmp1.www * tmp4.xyz + tmp3.xyz;
                tmp1.w = -_SpecSmooth * 0.5 + 0.5;
                tmp3.w = _SpecSmooth * 0.5 + 0.5;
                tmp3.w = tmp3.w - tmp1.w;
                tmp3.w = 1.0 / tmp3.w;
                tmp1.w = saturate(-tmp1.w * tmp3.w);
                tmp3.w = tmp1.w * -2.0 + 3.0;
                tmp1.w = tmp1.w * tmp1.w;
                tmp1.w = tmp1.w * tmp3.w;
                tmp1.w = tmp2.x * tmp1.w;
                tmp4.xyz = tmp0.yzw * _LightColor0.xyz;
                tmp5.xyz = _LightColor0.xyz * _SpecColor.xyz;
                tmp5.xyz = tmp1.www * tmp5.xyz;
                tmp3.xyz = tmp4.xyz * tmp3.xyz + tmp5.xyz;
                tmp0.yzw = tmp0.yzw * tmp2.yzw + tmp3.xyz;
                tmp0.x = tmp0.x * _WaterGlobalAlpha;
                tmp1.xyz = tmp1.xyz - tmp0.yzw;
                tmp0.xyz = tmp0.xxx * tmp1.xyz + tmp0.yzw;
                o.sv_target.xyz = _EmissionColor.www * _EmissionColor.xyz + tmp0.xyz;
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
            Cull [_Cull]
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
            float4x4 unity_WorldToLight;
            float4 _MainTex_ST;
            float4 _TriplanarBlendStrength;
            float4 _HColor;
            float _RampThreshold;
            float _RampSmooth;
            float _SpecSmooth;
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
                float4 color : COLOR;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float3 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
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
                tmp1.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp1.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp1.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp1.w = dot(tmp1.xyz, tmp1.xyz);
                tmp1.w = rsqrt(tmp1.w);
                o.texcoord.xyz = tmp1.www * tmp1.xyz;
                o.texcoord1.xyz = tmp0.xyz;
                o.texcoord2 = tmp0;
                o.texcoord3 = v.color;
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
                tmp0.xyz = _WorldSpaceLightPos0.xyz - inp.texcoord1.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp1 = inp.texcoord1.xzxy * _MainTex_ST + _MainTex_ST;
                tmp2 = tex2D(_MainTex, tmp1.xy);
                tmp1 = tex2D(_MainTex, tmp1.zw);
                tmp3.xy = inp.texcoord1.zy * _MainTex_ST.xy + _MainTex_ST.zw;
                tmp3 = tex2D(_MainTex, tmp3.xy);
                tmp4.xyz = _TriplanarBlendStrength.xyz / _TriplanarBlendStrength.www;
                tmp5.xyz = log(abs(inp.texcoord.xyz));
                tmp4.xyz = tmp4.xyz * tmp5.xyz;
                tmp4.xyz = pow(2.0, tmp4.xyz);
                tmp0.w = tmp4.y + tmp4.x;
                tmp0.w = tmp4.z + tmp0.w;
                tmp4.xyz = tmp4.xyz / tmp0.www;
                tmp2.xyz = tmp2.xyz * tmp4.yyy;
                tmp2.xyz = tmp3.xyz * tmp4.xxx + tmp2.xyz;
                tmp1.xyz = tmp1.xyz * tmp4.zzz + tmp2.xyz;
                tmp2.xyz = inp.texcoord1.xyz - _WorldSpaceCameraPos;
                tmp0.w = dot(tmp2.xyz, tmp2.xyz);
                tmp0.w = sqrt(tmp0.w);
                tmp2.xyz = inp.texcoord3.xyz * _Color.xyz;
                tmp1.xyz = tmp1.xyz * _Color.xyz;
                tmp0.w = tmp0.w - 5.0;
                tmp0.w = saturate(-tmp0.w * 0.01538462 + 1.0);
                tmp1.xyz = tmp1.xyz * inp.texcoord3.xyz + -tmp2.xyz;
                tmp1.xyz = tmp0.www * tmp1.xyz + tmp2.xyz;
                tmp2.xyz = inp.texcoord1.yyy * unity_WorldToLight._m01_m11_m21;
                tmp2.xyz = unity_WorldToLight._m00_m10_m20 * inp.texcoord1.xxx + tmp2.xyz;
                tmp2.xyz = unity_WorldToLight._m02_m12_m22 * inp.texcoord1.zzz + tmp2.xyz;
                tmp2.xyz = tmp2.xyz + unity_WorldToLight._m03_m13_m23;
                tmp0.w = unity_ProbeVolumeParams.x == 1.0;
                if (tmp0.w) {
                    tmp0.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp3.xyz = inp.texcoord1.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp3.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord1.xxx + tmp3.xyz;
                    tmp3.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord1.zzz + tmp3.xyz;
                    tmp3.xyz = tmp3.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp3.xyz = tmp0.www ? tmp3.xyz : inp.texcoord1.xyz;
                    tmp3.xyz = tmp3.xyz - unity_ProbeVolumeMin;
                    tmp3.yzw = tmp3.xyz * unity_ProbeVolumeSizeInv;
                    tmp0.w = tmp3.y * 0.25 + 0.75;
                    tmp1.w = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp3.x = max(tmp0.w, tmp1.w);
                    tmp3 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp3.xzw);
                } else {
                    tmp3 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp0.w = saturate(dot(tmp3, unity_OcclusionMaskSelector));
                tmp1.w = dot(tmp2.xyz, tmp2.xyz);
                tmp2 = tex2D(_LightTexture0, tmp1.ww);
                tmp0.w = tmp0.w * tmp2.x;
                tmp2.xyz = tmp0.www * _LightColor0.xyz;
                tmp0.w = dot(inp.texcoord.xyz, inp.texcoord.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp3.xyz = tmp0.www * inp.texcoord.xyz;
                tmp0.x = dot(tmp3.xyz, tmp0.xyz);
                tmp0.x = max(tmp0.x, 0.0);
                tmp0.y = -_RampSmooth * 0.5 + _RampThreshold;
                tmp0.z = _RampSmooth * 0.5 + _RampThreshold;
                tmp0.xz = tmp0.xz - tmp0.yy;
                tmp0.y = 1.0 / tmp0.z;
                tmp0.x = saturate(tmp0.y * tmp0.x);
                tmp0.y = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.xyz = tmp0.xxx * _HColor.xyz;
                tmp0.w = -_SpecSmooth * 0.5 + 0.5;
                tmp1.w = _SpecSmooth * 0.5 + 0.5;
                tmp1.w = tmp1.w - tmp0.w;
                tmp1.w = 1.0 / tmp1.w;
                tmp0.w = saturate(-tmp0.w * tmp1.w);
                tmp1.w = tmp0.w * -2.0 + 3.0;
                tmp0.w = tmp0.w * tmp0.w;
                tmp0.w = tmp0.w * tmp1.w;
                tmp1.xyz = tmp1.xyz * tmp2.xyz;
                tmp2.xyz = tmp2.xyz * _SpecColor.xyz;
                tmp2.xyz = tmp0.www * tmp2.xyz;
                o.sv_target.xyz = tmp1.xyz * tmp0.xyz + tmp2.xyz;
                o.sv_target.w = 1.0;
                return o;
            }
            
            ENDCG
        }
    }
    Fallback "Diffuse"
}


