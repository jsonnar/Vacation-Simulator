Shader "OwlchemyVR/VFX/Dissolve" {
    Properties {
        [TCP2HeaderHelp(BASE, Base Properties)] _Color ("Color", Color) = (1, 1, 1, 1)
        _Albedo ("Albedo Map", 2D) = "white" {}
        _ColorMask ("Color Mask", 2D) = "white" {}
        _EmissionMask ("Emission Mask", 2D) = "white" {}
        _HColor ("Highlight Color", Color) = (0.785, 0.785, 0.785, 1)
        _SColor ("Shadow Color", Color) = (0.195, 0.195, 0.195, 1)
        _Xscroll ("X UV Scroll", Float) = 0
        _Yscroll ("Y UV Scroll", Float) = 0
        _Xscroll2 ("Diss X UV Scroll", Float) = 0
        _Yscroll2 ("Diss Y UV Scroll", Float) = 0
        _Xscroll3 ("Noise X UV Scroll", Float) = 0
        _Yscroll3 ("Noise Y UV Scroll", Float) = 0
        _DissInfl ("Noise Influence", Float) = 0.25
        [TCP2Separator] [TCP2Header(RAMP SETTINGS)] _RampThreshold ("Ramp Threshold", Range(0, 1)) = 0.5
        _RampSmooth ("Ramp Smoothing", Range(0.001, 1)) = 0.1
        [TCP2Separator] [TCP2HeaderHelp(SPECULAR, Specular)] _SpecColor ("Specular Color", Color) = (0, 0, 0, 1)
        _Shininess ("Shininess", Range(0.01, 2)) = 0.1
        [TCP2Separator] [TCP2HeaderHelp(RIM, Rim)] _RimColor ("Rim Color", Color) = (0, 0, 0, 1)
        _RimMin ("Rim Min", Range(0, 1)) = 0.5
        _RimMax ("Rim Max", Range(0, 1)) = 1
        [TCP2Separator] [TCP2HeaderHelp(DISSOLVE)] _DissolveMap ("Dissolve Map", 2D) = "white" {}
        _MainTex ("Dissolve Noise", 2D) = "black" {}
        [TCP2Separator] [TCP2HeaderHelp(TRANSPARENCY)] _Cutoff ("Alpha cutoff", Range(0, 1)) = 0.5
        [HideInInspector] __dummy__ ("unused", Float) = 0
    }
    SubShader {
        Tags {
            "IGNOREPROJECTOR"="true"
            "QUEUE"="Transparent"
            "RenderType"="TransparentCutout"
        }
        Pass {
            Name "FORWARD"
            Tags {
                "IGNOREPROJECTOR"="true"
                "LIGHTMODE"="FORWARDBASE"
                "QUEUE"="Transparent"
                "RenderType"="TransparentCutout"
                "SHADOWSUPPORT"="true"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            #include "Lighting.cginc"
            float4 _MainTex_ST;
            float4 _DissolveMap_ST;
            float4 _Albedo_ST;
            float4 _Color;
            float _Shininess;
            float4 _RimColor;
            float _RimMin;
            float _RimMax;
            float _Cutoff;
            float _Xscroll;
            float _Yscroll;
            float _Xscroll2;
            float _Yscroll2;
            float _Xscroll3;
            float _Yscroll3;
            float _DissInfl;
            float4 _HColor;
            float4 _SColor;
            float _RampThreshold;
            float _RampSmooth;
            sampler2D _ColorMask;
            sampler2D _Albedo;
            sampler2D _EmissionMask;
            sampler2D _DissolveMap;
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
                float4 texcoord : TEXCOORD;
                float2 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float3 texcoord3 : TEXCOORD3;
                float4 color : COLOR;
                float4 texcoord4 : TEXCOORD4;
                float3 texcoord5 : TEXCOORD5;
                float4 texcoord7 : TEXCOORD7;
                float4 texcoord8 : TEXCOORD8;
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
                o.texcoord.zw = v.texcoord.xy * _DissolveMap_ST.xy + _DissolveMap_ST.zw;
                o.texcoord1.xy = v.texcoord.xy * _Albedo_ST.xy + _Albedo_ST.zw;
                tmp1.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp1.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp1.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp1.w = dot(tmp1.xyz, tmp1.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp1.xyz = tmp1.www * tmp1.xyz;
                o.texcoord2.xyz = tmp1.xyz;
                o.texcoord3.xyz = tmp0.xyz;
                o.texcoord4 = tmp0;
                o.color = v.color;
                tmp0.x = tmp1.y * tmp1.y;
                tmp0.x = tmp1.x * tmp1.x + -tmp0.x;
                tmp1 = tmp1.yzzx * tmp1.xyzz;
                tmp2.x = dot(unity_SHBr, tmp1);
                tmp2.y = dot(unity_SHBg, tmp1);
                tmp2.z = dot(unity_SHBb, tmp1);
                o.texcoord5.xyz = unity_SHC.xyz * tmp0.xxx + tmp2.xyz;
                o.texcoord7 = float4(0.0, 0.0, 0.0, 0.0);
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
                float4 tmp7;
                tmp0.xyz = _WorldSpaceCameraPos - inp.texcoord3.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp1.xyz = tmp0.www * tmp0.xyz;
                tmp2.xyz = float3(_Xscroll.x, _Yscroll.x, _Xscroll2.x) * _Time.xxx;
                tmp2.z = tmp2.z * 20.0;
                tmp2.xy = tmp2.xy * float2(20.0, 20.0) + inp.texcoord1.xy;
                tmp3.xyz = float3(_Yscroll2.x, _Xscroll3.x, _Yscroll3.x) * _Time.xxx;
                tmp2.w = tmp3.x * 20.0;
                tmp2.zw = tmp2.zw + inp.texcoord.zw;
                tmp3.xy = tmp3.yz * float2(20.0, 20.0) + inp.texcoord.zw;
                tmp4 = tex2D(_ColorMask, inp.texcoord.xy);
                tmp5 = _Color - float4(1.0, 1.0, 1.0, 1.0);
                tmp4 = tmp4.xxxx * tmp5 + float4(1.0, 1.0, 1.0, 1.0);
                tmp4.xyz = tmp4.xyz * inp.color.xyz;
                tmp5 = tex2D(_Albedo, tmp2.xy);
                tmp4.xyz = tmp4.xyz * tmp5.xyz;
                tmp1.x = saturate(dot(tmp1.xyz, inp.texcoord2.xyz));
                tmp1.x = 1.0 - tmp1.x;
                tmp1.y = _RimMax - _RimMin;
                tmp1.x = tmp1.x - _RimMin;
                tmp1.y = 1.0 / tmp1.y;
                tmp1.x = saturate(tmp1.y * tmp1.x);
                tmp1.y = tmp1.x * -2.0 + 3.0;
                tmp1.x = tmp1.x * tmp1.x;
                tmp1.x = tmp1.x * tmp1.y;
                tmp5 = tex2D(_EmissionMask, inp.texcoord.xy);
                tmp1.yzw = tmp5.xxx * _RimColor.xyz;
                tmp1.xyz = tmp1.xxx * tmp1.yzw;
                tmp2 = tex2D(_DissolveMap, tmp2.zw);
                tmp3 = tex2D(_DissolveMap, tmp3.xy);
                tmp1.w = -tmp3.x * _DissInfl + tmp2.x;
                tmp1.w = tmp1.w + inp.color.w;
                tmp1.w = tmp1.w * 0.5 + -_Cutoff;
                tmp2.x = 1.0 - tmp4.w;
                tmp1.w = tmp1.w - tmp2.x;
                tmp1.w = tmp1.w < 0.0;
                if (tmp1.w) {
                    discard;
                }
                tmp1.w = unity_ProbeVolumeParams.x == 1.0;
                if (tmp1.w) {
                    tmp2.x = unity_ProbeVolumeParams.y == 1.0;
                    tmp2.yzw = inp.texcoord3.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp2.yzw = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord3.xxx + tmp2.yzw;
                    tmp2.yzw = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord3.zzz + tmp2.yzw;
                    tmp2.yzw = tmp2.yzw + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp2.xyz = tmp2.xxx ? tmp2.yzw : inp.texcoord3.xyz;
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
                    tmp2.yzw = inp.texcoord3.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp2.yzw = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord3.xxx + tmp2.yzw;
                    tmp2.yzw = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord3.zzz + tmp2.yzw;
                    tmp2.yzw = tmp2.yzw + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp2.yzw = tmp1.www ? tmp2.yzw : inp.texcoord3.xyz;
                    tmp2.yzw = tmp2.yzw - unity_ProbeVolumeMin;
                    tmp3.yzw = tmp2.yzw * unity_ProbeVolumeSizeInv;
                    tmp1.w = tmp3.y * 0.25;
                    tmp2.y = unity_ProbeVolumeParams.z * 0.5;
                    tmp2.z = -unity_ProbeVolumeParams.z * 0.5 + 0.25;
                    tmp1.w = max(tmp1.w, tmp2.y);
                    tmp3.x = min(tmp2.z, tmp1.w);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp3.xzw);
                    tmp2.yzw = tmp3.xzw + float3(0.25, 0.0, 0.0);
                    tmp6 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp2.yzw);
                    tmp2.yzw = tmp3.xzw + float3(0.5, 0.0, 0.0);
                    tmp3 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp2.yzw);
                    tmp7.xyz = inp.texcoord2.xyz;
                    tmp7.w = 1.0;
                    tmp5.x = dot(tmp5, tmp7);
                    tmp5.y = dot(tmp6, tmp7);
                    tmp5.z = dot(tmp3, tmp7);
                } else {
                    tmp3.xyz = inp.texcoord2.xyz;
                    tmp3.w = 1.0;
                    tmp5.x = dot(unity_SHAr, tmp3);
                    tmp5.y = dot(unity_SHAg, tmp3);
                    tmp5.z = dot(unity_SHAb, tmp3);
                }
                tmp2.yzw = tmp5.xyz + inp.texcoord5.xyz;
                tmp2.yzw = max(tmp2.yzw, float3(0.0, 0.0, 0.0));
                tmp1.w = dot(inp.texcoord2.xyz, inp.texcoord2.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp3.xyz = tmp1.www * inp.texcoord2.xyz;
                tmp1.w = dot(tmp3.xyz, _WorldSpaceLightPos0.xyz);
                tmp1.w = max(tmp1.w, 0.0);
                tmp3.w = -_RampSmooth * 0.5 + _RampThreshold;
                tmp4.w = _RampSmooth * 0.5 + _RampThreshold;
                tmp4.w = tmp4.w - tmp3.w;
                tmp1.w = tmp1.w - tmp3.w;
                tmp3.w = 1.0 / tmp4.w;
                tmp1.w = saturate(tmp1.w * tmp3.w);
                tmp3.w = tmp1.w * -2.0 + 3.0;
                tmp1.w = tmp1.w * tmp1.w;
                tmp1.w = tmp1.w * tmp3.w;
                tmp1.w = tmp2.x * tmp1.w;
                tmp5.xyz = _SColor.xyz - _HColor.xyz;
                tmp5.xyz = _SColor.www * tmp5.xyz + _HColor.xyz;
                tmp6.xyz = _HColor.xyz - tmp5.xyz;
                tmp5.xyz = tmp1.www * tmp6.xyz + tmp5.xyz;
                tmp0.xyz = tmp0.xyz * tmp0.www + _WorldSpaceLightPos0.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp0.x = dot(tmp3.xyz, tmp0.xyz);
                tmp0.x = max(tmp0.x, 0.0);
                tmp0.y = _Shininess * 128.0;
                tmp0.x = log(tmp0.x);
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.x = pow(2.0, tmp0.x);
                tmp0.x = tmp0.x + tmp0.x;
                tmp0.x = tmp2.x * tmp0.x;
                tmp0.yzw = tmp4.xyz * _LightColor0.xyz;
                tmp3.xyz = _LightColor0.xyz * _SpecColor.xyz;
                tmp3.xyz = tmp0.xxx * tmp3.xyz;
                tmp0.xyz = tmp0.yzw * tmp5.xyz + tmp3.xyz;
                tmp0.xyz = tmp4.xyz * tmp2.yzw + tmp0.xyz;
                o.sv_target.xyz = tmp1.xyz * _RimColor.www + tmp0.xyz;
                o.sv_target.w = 1.0;
                return o;
            }
            
            ENDCG
        }
        Pass {
            Name "FORWARD"
            Blend One One
            ZWrite Off
            Tags {
                "IGNOREPROJECTOR"="true"
                "LIGHTMODE"="FORWARDADD"
                "QUEUE"="Transparent"
                "RenderType"="TransparentCutout"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            #include "Lighting.cginc"
            float4 _MainTex_ST;
            float4 _DissolveMap_ST;
            float4 _Albedo_ST;
            float4x4 unity_WorldToLight;
            float4 _Color;
            float _Shininess;
            float _Cutoff;
            float _Xscroll;
            float _Yscroll;
            float _Xscroll2;
            float _Yscroll2;
            float _Xscroll3;
            float _Yscroll3;
            float _DissInfl;
            float4 _HColor;
            float _RampThreshold;
            float _RampSmooth;
            sampler2D _ColorMask;
            sampler2D _Albedo;
            sampler2D _DissolveMap;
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
                float4 texcoord : TEXCOORD;
                float2 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float3 texcoord3 : TEXCOORD3;
                float4 color : COLOR;
                float4 texcoord4 : TEXCOORD4;
                float3 texcoord5 : TEXCOORD5;
                float4 texcoord6 : TEXCOORD6;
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
                o.texcoord.zw = v.texcoord.xy * _DissolveMap_ST.xy + _DissolveMap_ST.zw;
                o.texcoord1.xy = v.texcoord.xy * _Albedo_ST.xy + _Albedo_ST.zw;
                tmp1.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp1.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp1.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp1.w = dot(tmp1.xyz, tmp1.xyz);
                tmp1.w = rsqrt(tmp1.w);
                o.texcoord2.xyz = tmp1.www * tmp1.xyz;
                o.texcoord3.xyz = tmp0.xyz;
                o.color = v.color;
                o.texcoord4 = tmp0;
                tmp1.xyz = tmp0.yyy * unity_WorldToLight._m01_m11_m21;
                tmp1.xyz = unity_WorldToLight._m00_m10_m20 * tmp0.xxx + tmp1.xyz;
                tmp0.xyz = unity_WorldToLight._m02_m12_m22 * tmp0.zzz + tmp1.xyz;
                o.texcoord5.xyz = unity_WorldToLight._m03_m13_m23 * tmp0.www + tmp0.xyz;
                o.texcoord6 = float4(0.0, 0.0, 0.0, 0.0);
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
                tmp0.xyz = _WorldSpaceLightPos0.xyz - inp.texcoord3.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp1.xyz = _WorldSpaceCameraPos - inp.texcoord3.xyz;
                tmp0.w = dot(tmp1.xyz, tmp1.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp2.xyz = float3(_Xscroll.x, _Yscroll.x, _Xscroll2.x) * _Time.xxx;
                tmp2.z = tmp2.z * 20.0;
                tmp2.xy = tmp2.xy * float2(20.0, 20.0) + inp.texcoord1.xy;
                tmp3.xyz = float3(_Yscroll2.x, _Xscroll3.x, _Yscroll3.x) * _Time.xxx;
                tmp2.w = tmp3.x * 20.0;
                tmp2.zw = tmp2.zw + inp.texcoord.zw;
                tmp3.xy = tmp3.yz * float2(20.0, 20.0) + inp.texcoord.zw;
                tmp4 = tex2D(_ColorMask, inp.texcoord.xy);
                tmp5 = _Color - float4(1.0, 1.0, 1.0, 1.0);
                tmp4 = tmp4.xxxx * tmp5 + float4(1.0, 1.0, 1.0, 1.0);
                tmp4.xyz = tmp4.xyz * inp.color.xyz;
                tmp5 = tex2D(_Albedo, tmp2.xy);
                tmp4.xyz = tmp4.xyz * tmp5.xyz;
                tmp2 = tex2D(_DissolveMap, tmp2.zw);
                tmp3 = tex2D(_DissolveMap, tmp3.xy);
                tmp1.w = -tmp3.x * _DissInfl + tmp2.x;
                tmp1.w = tmp1.w + inp.color.w;
                tmp1.w = tmp1.w * 0.5 + -_Cutoff;
                tmp2.x = 1.0 - tmp4.w;
                tmp1.w = tmp1.w - tmp2.x;
                tmp1.w = tmp1.w < 0.0;
                if (tmp1.w) {
                    discard;
                }
                tmp2.xyz = inp.texcoord3.yyy * unity_WorldToLight._m01_m11_m21;
                tmp2.xyz = unity_WorldToLight._m00_m10_m20 * inp.texcoord3.xxx + tmp2.xyz;
                tmp2.xyz = unity_WorldToLight._m02_m12_m22 * inp.texcoord3.zzz + tmp2.xyz;
                tmp2.xyz = tmp2.xyz + unity_WorldToLight._m03_m13_m23;
                tmp1.w = unity_ProbeVolumeParams.x == 1.0;
                if (tmp1.w) {
                    tmp1.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp3.xyz = inp.texcoord3.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp3.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord3.xxx + tmp3.xyz;
                    tmp3.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord3.zzz + tmp3.xyz;
                    tmp3.xyz = tmp3.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp3.xyz = tmp1.www ? tmp3.xyz : inp.texcoord3.xyz;
                    tmp3.xyz = tmp3.xyz - unity_ProbeVolumeMin;
                    tmp3.yzw = tmp3.xyz * unity_ProbeVolumeSizeInv;
                    tmp1.w = tmp3.y * 0.25 + 0.75;
                    tmp2.w = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp3.x = max(tmp1.w, tmp2.w);
                    tmp3 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp3.xzw);
                } else {
                    tmp3 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp1.w = saturate(dot(tmp3, unity_OcclusionMaskSelector));
                tmp2.x = dot(tmp2.xyz, tmp2.xyz);
                tmp2 = tex2D(_LightTexture0, tmp2.xx);
                tmp1.w = tmp1.w * tmp2.x;
                tmp2.xyz = tmp1.www * _LightColor0.xyz;
                tmp1.w = dot(inp.texcoord2.xyz, inp.texcoord2.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp3.xyz = tmp1.www * inp.texcoord2.xyz;
                tmp1.w = dot(tmp3.xyz, tmp0.xyz);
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
                tmp0.x = dot(tmp3.xyz, tmp0.xyz);
                tmp0.x = max(tmp0.x, 0.0);
                tmp0.y = _Shininess * 128.0;
                tmp0.x = log(tmp0.x);
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.x = pow(2.0, tmp0.x);
                tmp0.x = tmp0.x + tmp0.x;
                tmp0.yzw = tmp2.xyz * tmp4.xyz;
                tmp1.xyz = tmp2.xyz * _SpecColor.xyz;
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


