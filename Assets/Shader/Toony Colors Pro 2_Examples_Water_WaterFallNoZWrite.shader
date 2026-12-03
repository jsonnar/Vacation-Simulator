Shader "Toony Colors Pro 2/Examples/Water/WaterFallNoZWrite" {
    Properties {
        [TCP2HelpBox(Warning,Make sure that the Camera renders the depth texture for this material to work properly.    You can use the script __TCP2_CameraDepth__ for this.)] _LowPerfHeightShadeRange ("Low Perf Height Shade Range", Vector) = (1, 2, 0, 0)
        [Toggle(LOW_PERFORMANCE_ON)] _LowPerformanceOn ("Low Performance On", Float) = 0
        [TCP2HeaderHelp(BASE, Base Properties)] _Color2 ("Color", Color) = (1, 1, 1, 1)
        _HColor ("Highlight Color", Color) = (0.6, 0.6, 0.6, 1)
        _SColor ("Shadow Color", Color) = (0.3, 0.3, 0.3, 1)
        _MainTex ("Main Texture (RGB)", 2D) = "white" {}
        _Xscroll ("X UV Scroll", Float) = 0
        _Yscroll ("Y UV Scroll", Float) = 0
        [TCP2Separator] _RampThreshold ("Ramp Threshold", Range(0, 1)) = 0.5
        _RampSmooth ("Ramp Smoothing", Range(0.001, 1)) = 0.1
        [TCP2Separator] [TCP2HeaderHelp(WATER)] _Color ("Water Color (RGB) Opacity (A)", Color) = (0.5, 0.5, 0.5, 1)
        [Header(Depth Color)] _DepthColor ("Depth Color", Color) = (0.5, 0.5, 0.5, 1)
        [PowerSlider(5.0)] _DepthDistance ("Depth Distance", Range(0.01, 3)) = 0.5
        [Header(Foam)] _FoamScaleX ("Foam UV Scale X", Float) = 1
        _FoamScaleY ("Foam UV Scale Y", Float) = 1
        _FoamSpread ("Foam Spread", Range(0.01, 20)) = 2
        _FoamStrength ("Foam Strength", Range(0.01, 1)) = 0.8
        _FoamColor ("Foam Color (RGB) Opacity (A)", Color) = (0.9, 0.9, 0.9, 1)
        [NoScaleOffset] _FoamTex ("Foam (RGB)", 2D) = "white" {}
        _FoamSmooth ("Foam Smoothness", Range(0, 0.5)) = 0.02
        _FoamSpeed ("Foam Speed", Vector) = (2, 2, 2, 2)
        [Header(UV Waves Animation)] _UVWaveSpeed ("Speed", Float) = 1
        _UVWaveAmplitude ("Amplitude", Range(0.001, 0.5)) = 0.05
        _UVWaveFrequency ("Frequency", Range(0, 10)) = 1
        [TCP2Separator] [TCP2HeaderHelp(RIM, Rim)] _RimColor ("Rim Color", Color) = (0.8, 0.8, 0.8, 0.6)
        _RimMin ("Rim Min", Range(0, 1)) = 0.5
        _RimMax ("Rim Max", Range(0, 1)) = 1
        [TCP2Separator] [TCP2HeaderHelp(TRANSPARENCY)] [Enum(UnityEngine.Rendering.BlendMode)] _SrcBlendTCP2 ("Blending Source", Float) = 5
        [Enum(UnityEngine.Rendering.BlendMode)] _DstBlendTCP2 ("Blending Dest", Float) = 10
        [TCP2Separator] [Enum(Off,0,Front,1,Back,2)] _CullSetting ("Cull", Float) = 2
        _ClipHeight ("Clip Below Height", Float) = -1000
        [HideInInspector] __dummy__ ("unused", Range(-20, 20)) = 0
    }
    SubShader {
        Tags {
            "IGNOREPROJECTOR"="true"
            "QUEUE"="Transparent"
            "RenderType"="Transparent"
        }
        Pass {
            Name "FORWARD"
            Blend [_SrcBlendTCP2] [_DstBlendTCP2]
            ZWrite Off
            Cull [_CullSetting]
            Tags {
                "IGNOREPROJECTOR"="true"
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
            float4 _MainTex_ST;
            float _UVWaveFrequency;
            float _UVWaveSpeed;
            float4 _Color;
            float4 _Color2;
            float4 _DepthColor;
            float _DepthDistance;
            float4 _FoamSpeed;
            float _FoamSpread;
            float _FoamScaleX;
            float _FoamScaleY;
            float _FoamStrength;
            float4 _FoamColor;
            float _FoamSmooth;
            float _UVWaveAmplitude;
            float _Xscroll;
            float _Yscroll;
            float4 _RimColor;
            float _RimMin;
            float _RimMax;
            float _ClipHeight;
            float4 _HColor;
            float4 _SColor;
            float _RampThreshold;
            float _RampSmooth;
            sampler2D _MainTex;
            sampler2D _FoamTex;
            sampler2D _CameraDepthTexture;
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
                float4 color : COLOR;
                float4 texcoord2 : TEXCOORD2;
                float4 texcoord3 : TEXCOORD3;
                float3 texcoord4 : TEXCOORD4;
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
                o.texcoord1.xyz = unity_ObjectToWorld._m03_m13_m23 * v.vertex.www + tmp0.xyz;
                tmp0 = tmp1.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp0 = unity_MatrixVP._m00_m10_m20_m30 * tmp1.xxxx + tmp0;
                tmp0 = unity_MatrixVP._m02_m12_m22_m32 * tmp1.zzzz + tmp0;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp1.wwww + tmp0;
                tmp0.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp0.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp0.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                o.texcoord.xyz = tmp0.xyz;
                o.color = v.color;
                tmp2.xy = v.vertex.yz + v.vertex.xy;
                tmp0.w = _UVWaveSpeed * _Time.y;
                o.texcoord2.zw = tmp2.xy * _UVWaveFrequency.xx + tmp0.ww;
                o.texcoord2.xy = v.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
                tmp0.w = tmp1.y * unity_MatrixV._m21;
                tmp0.w = unity_MatrixV._m20 * tmp1.x + tmp0.w;
                tmp0.w = unity_MatrixV._m22 * tmp1.z + tmp0.w;
                tmp0.w = unity_MatrixV._m23 * tmp1.w + tmp0.w;
                o.texcoord3.z = -tmp0.w;
                tmp2.xyz = tmp1.yyy * unity_MatrixVP._m01_m11_m31;
                tmp2.xyz = unity_MatrixVP._m00_m10_m30 * tmp1.xxx + tmp2.xyz;
                tmp1.xyz = unity_MatrixVP._m02_m12_m32 * tmp1.zzz + tmp2.xyz;
                tmp1.xyz = unity_MatrixVP._m03_m13_m33 * tmp1.www + tmp1.xyz;
                tmp2.xz = tmp1.xz * float2(0.5, 0.5);
                tmp0.w = tmp1.y * _ProjectionParams.x;
                o.texcoord3.w = tmp1.z;
                tmp2.w = tmp0.w * 0.5;
                o.texcoord3.xy = tmp2.zz + tmp2.xw;
                tmp0.w = tmp0.y * tmp0.y;
                tmp0.w = tmp0.x * tmp0.x + -tmp0.w;
                tmp1 = tmp0.yzzx * tmp0.xyzz;
                tmp0.x = dot(unity_SHBr, tmp1);
                tmp0.y = dot(unity_SHBg, tmp1);
                tmp0.z = dot(unity_SHBb, tmp1);
                o.texcoord4.xyz = unity_SHC.xyz * tmp0.www + tmp0.xyz;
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
                tmp0.xyz = _WorldSpaceCameraPos - inp.texcoord1.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp0.w = inp.texcoord1.y >= _ClipHeight;
                tmp0.w = tmp0.w ? 1.1 : 0.1;
                tmp0.w = tmp0.w - inp.color.y;
                tmp0.w = tmp0.w < 0.0;
                if (tmp0.w) {
                    discard;
                }
                tmp1.xy = float2(_Xscroll.x, _Yscroll.x) * _Time.xx;
                tmp1.zw = inp.texcoord2.zw * float2(0.9, 0.9);
                tmp1.zw = sin(tmp1.zw);
                tmp2.xy = inp.texcoord2.zw * float2(1.33, 1.33) + float2(3.14, 3.14);
                tmp2.xy = sin(tmp2.xy);
                tmp1.zw = tmp1.zw + tmp2.xy;
                tmp2.xy = inp.texcoord2.zw * float2(2.4, 2.4) + float2(5.3, 5.3);
                tmp2.xy = sin(tmp2.xy);
                tmp1.zw = tmp1.zw + tmp2.xy;
                tmp1 = tmp1 * float4(20.0, 20.0, 0.3333333, 0.3333333);
                tmp1.xy = tmp1.zw * _UVWaveAmplitude.xx + tmp1.xy;
                tmp1.xy = tmp1.xy + inp.texcoord2.xy;
                tmp0.x = dot(tmp0.xyz, inp.texcoord.xyz);
                tmp0.x = min(abs(tmp0.x), 1.0);
                tmp2 = tex2D(_MainTex, tmp1.xy);
                tmp3 = _FoamSpeed * _Time;
                tmp0.yz = tmp3.xy * float2(0.05, 0.05);
                tmp0.yz = tmp1.xy * float2(_FoamScaleX.x, _FoamScaleY.x) + tmp0.yz;
                tmp1 = tex2D(_FoamTex, tmp0.yz);
                tmp0.yz = tmp3.zw * float2(0.05, 0.05) + tmp0.yz;
                tmp3 = tex2D(_FoamTex, tmp0.yz);
                tmp0.y = tmp1.x + tmp3.x;
                tmp0.zw = inp.texcoord3.xy / inp.texcoord3.ww;
                tmp1 = tex2D(_CameraDepthTexture, tmp0.zw);
                tmp0.z = unity_OrthoParams.w > 0.0;
                tmp0.w = 1.0 - tmp1.x;
                tmp0.w = tmp0.w * _ProjectionParams.z + _ProjectionParams.y;
                tmp1.x = _ZBufferParams.z * tmp1.x + _ZBufferParams.w;
                tmp1.x = 1.0 / tmp1.x;
                tmp0.z = tmp0.z ? tmp0.w : tmp1.x;
                tmp0.z = tmp0.z - inp.texcoord3.z;
                tmp0.w = tmp0.x + tmp0.x;
                tmp0.z = tmp0.w * tmp0.z;
                tmp0.w = saturate(tmp0.z * _FoamSpread);
                tmp1.x = tmp0.y * 0.5 + -_FoamSmooth;
                tmp0.y = tmp0.y * 0.5 + _FoamSmooth;
                tmp1.y = saturate(_FoamStrength - tmp0.w);
                tmp0.y = tmp0.y - tmp1.x;
                tmp1.y = tmp1.y - tmp1.x;
                tmp0.y = 1.0 / tmp0.y;
                tmp1.y = saturate(tmp0.y * tmp1.y);
                tmp1.z = tmp1.y * -2.0 + 3.0;
                tmp1.y = tmp1.y * tmp1.y;
                tmp1.y = tmp1.y * tmp1.z;
                tmp0.w = 1.0 - tmp0.w;
                tmp1.x = inp.color.z - tmp1.x;
                tmp0.y = saturate(tmp0.y * tmp1.x);
                tmp1.x = tmp0.y * -2.0 + 3.0;
                tmp0.y = tmp0.y * tmp0.y;
                tmp0.y = tmp0.y * tmp1.x;
                tmp0.y = tmp1.y * tmp0.w + tmp0.y;
                tmp0.y = min(tmp0.y, 1.0);
                tmp0.y = tmp0.y * _FoamColor.w;
                tmp0.z = saturate(tmp0.z * _DepthDistance);
                tmp1.xyz = tmp2.xyz - _DepthColor.xyz;
                tmp1.xyz = tmp0.zzz * tmp1.xyz + _DepthColor.xyz;
                tmp0.z = 1.0 - _Color2.w;
                tmp0.z = max(tmp0.z, tmp2.w);
                tmp0.z = min(tmp0.z, 1.0);
                tmp2 = _Color - _Color2;
                tmp2 = tmp0.zzzz * tmp2 + _Color2;
                tmp3.xyz = tmp1.xyz * tmp2.xyz;
                tmp1.xyz = -tmp1.xyz * tmp2.xyz + _FoamColor.xyz;
                tmp1.xyz = tmp0.yyy * tmp1.xyz + tmp3.xyz;
                tmp0.z = _FoamColor.w - tmp2.w;
                o.sv_target.w = tmp0.y * tmp0.z + tmp2.w;
                tmp0.x = 1.0 - tmp0.x;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = -tmp0.x * tmp0.x + 1.0;
                tmp0.y = _RimMin - _RimMax;
                tmp0.x = tmp0.x - _RimMax;
                tmp0.y = 1.0 / tmp0.y;
                tmp0.x = saturate(tmp0.y * tmp0.x);
                tmp0.y = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.xyz = tmp0.xxx * _RimColor.xyz;
                tmp0.w = unity_ProbeVolumeParams.x == 1.0;
                if (tmp0.w) {
                    tmp1.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp2.xyz = inp.texcoord1.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp2.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord1.xxx + tmp2.xyz;
                    tmp2.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord1.zzz + tmp2.xyz;
                    tmp2.xyz = tmp2.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp2.xyz = tmp1.www ? tmp2.xyz : inp.texcoord1.xyz;
                    tmp2.xyz = tmp2.xyz - unity_ProbeVolumeMin;
                    tmp2.yzw = tmp2.xyz * unity_ProbeVolumeSizeInv;
                    tmp1.w = tmp2.y * 0.25 + 0.75;
                    tmp2.y = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp2.x = max(tmp1.w, tmp2.y);
                    tmp2 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp2.xzw);
                } else {
                    tmp2 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp1.w = saturate(dot(tmp2, unity_OcclusionMaskSelector));
                if (tmp0.w) {
                    tmp0.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp2.xyz = inp.texcoord1.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp2.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord1.xxx + tmp2.xyz;
                    tmp2.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord1.zzz + tmp2.xyz;
                    tmp2.xyz = tmp2.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp2.xyz = tmp0.www ? tmp2.xyz : inp.texcoord1.xyz;
                    tmp2.xyz = tmp2.xyz - unity_ProbeVolumeMin;
                    tmp2.yzw = tmp2.xyz * unity_ProbeVolumeSizeInv;
                    tmp0.w = tmp2.y * 0.25;
                    tmp2.y = unity_ProbeVolumeParams.z * 0.5;
                    tmp3.x = -unity_ProbeVolumeParams.z * 0.5 + 0.25;
                    tmp0.w = max(tmp0.w, tmp2.y);
                    tmp2.x = min(tmp3.x, tmp0.w);
                    tmp3 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp2.xzw);
                    tmp4.xyz = tmp2.xzw + float3(0.25, 0.0, 0.0);
                    tmp4 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp4.xyz);
                    tmp2.xyz = tmp2.xzw + float3(0.5, 0.0, 0.0);
                    tmp2 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp2.xyz);
                    tmp5.xyz = inp.texcoord.xyz;
                    tmp5.w = 1.0;
                    tmp3.x = dot(tmp3, tmp5);
                    tmp3.y = dot(tmp4, tmp5);
                    tmp3.z = dot(tmp2, tmp5);
                } else {
                    tmp2.xyz = inp.texcoord.xyz;
                    tmp2.w = 1.0;
                    tmp3.x = dot(unity_SHAr, tmp2);
                    tmp3.y = dot(unity_SHAg, tmp2);
                    tmp3.z = dot(unity_SHAb, tmp2);
                }
                tmp2.xyz = tmp3.xyz + inp.texcoord4.xyz;
                tmp2.xyz = max(tmp2.xyz, float3(0.0, 0.0, 0.0));
                tmp0.w = dot(inp.texcoord.xyz, inp.texcoord.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp3.xyz = tmp0.www * inp.texcoord.xyz;
                tmp0.w = dot(tmp3.xyz, _WorldSpaceLightPos0.xyz);
                tmp0.w = max(tmp0.w, 0.0);
                tmp2.w = -_RampSmooth * 0.5 + _RampThreshold;
                tmp3.x = _RampSmooth * 0.5 + _RampThreshold;
                tmp3.x = tmp3.x - tmp2.w;
                tmp0.w = tmp0.w - tmp2.w;
                tmp2.w = 1.0 / tmp3.x;
                tmp0.w = saturate(tmp0.w * tmp2.w);
                tmp2.w = tmp0.w * -2.0 + 3.0;
                tmp0.w = tmp0.w * tmp0.w;
                tmp0.w = tmp0.w * tmp2.w;
                tmp0.w = tmp1.w * tmp0.w;
                tmp3.xyz = _SColor.xyz - _HColor.xyz;
                tmp3.xyz = _SColor.www * tmp3.xyz + _HColor.xyz;
                tmp4.xyz = _HColor.xyz - tmp3.xyz;
                tmp3.xyz = tmp0.www * tmp4.xyz + tmp3.xyz;
                tmp4.xyz = tmp1.xyz * _LightColor0.xyz;
                tmp1.xyz = tmp1.xyz * tmp2.xyz;
                tmp1.xyz = tmp4.xyz * tmp3.xyz + tmp1.xyz;
                o.sv_target.xyz = tmp0.xyz * _RimColor.www + tmp1.xyz;
                return o;
            }
            
            ENDCG
        }
        Pass {
            Name "FORWARD"
            Blend One One
            ZWrite Off
            Cull [_CullSetting]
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
            float _UVWaveFrequency;
            float _UVWaveSpeed;
            float4x4 unity_WorldToLight;
            float4 _Color;
            float4 _Color2;
            float4 _DepthColor;
            float _DepthDistance;
            float4 _FoamSpeed;
            float _FoamSpread;
            float _FoamScaleX;
            float _FoamScaleY;
            float _FoamStrength;
            float4 _FoamColor;
            float _FoamSmooth;
            float _UVWaveAmplitude;
            float _Xscroll;
            float _Yscroll;
            float _ClipHeight;
            float4 _HColor;
            float _RampThreshold;
            float _RampSmooth;
            sampler2D _MainTex;
            sampler2D _FoamTex;
            sampler2D _CameraDepthTexture;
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
                float4 color : COLOR;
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
                tmp2 = tmp1.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp2 = unity_MatrixVP._m00_m10_m20_m30 * tmp1.xxxx + tmp2;
                tmp2 = unity_MatrixVP._m02_m12_m22_m32 * tmp1.zzzz + tmp2;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp1.wwww + tmp2;
                tmp2.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp2.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp2.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp2.w = dot(tmp2.xyz, tmp2.xyz);
                tmp2.w = rsqrt(tmp2.w);
                o.texcoord.xyz = tmp2.www * tmp2.xyz;
                o.texcoord1.xyz = unity_ObjectToWorld._m03_m13_m23 * v.vertex.www + tmp0.xyz;
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp0;
                o.color = v.color;
                tmp2.xy = v.vertex.yz + v.vertex.xy;
                tmp2.z = _UVWaveSpeed * _Time.y;
                o.texcoord2.zw = tmp2.xy * _UVWaveFrequency.xx + tmp2.zz;
                o.texcoord2.xy = v.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
                tmp2.x = tmp1.y * unity_MatrixV._m21;
                tmp2.x = unity_MatrixV._m20 * tmp1.x + tmp2.x;
                tmp2.x = unity_MatrixV._m22 * tmp1.z + tmp2.x;
                tmp2.x = unity_MatrixV._m23 * tmp1.w + tmp2.x;
                o.texcoord3.z = -tmp2.x;
                tmp2.xyz = tmp1.yyy * unity_MatrixVP._m01_m11_m31;
                tmp2.xyz = unity_MatrixVP._m00_m10_m30 * tmp1.xxx + tmp2.xyz;
                tmp1.xyz = unity_MatrixVP._m02_m12_m32 * tmp1.zzz + tmp2.xyz;
                tmp1.xyz = unity_MatrixVP._m03_m13_m33 * tmp1.www + tmp1.xyz;
                tmp2.xz = tmp1.xz * float2(0.5, 0.5);
                tmp1.x = tmp1.y * _ProjectionParams.x;
                o.texcoord3.w = tmp1.z;
                tmp2.w = tmp1.x * 0.5;
                o.texcoord3.xy = tmp2.zz + tmp2.xw;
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
                tmp0.xyz = _WorldSpaceLightPos0.xyz - inp.texcoord1.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp1.xyz = _WorldSpaceCameraPos - inp.texcoord1.xyz;
                tmp0.w = dot(tmp1.xyz, tmp1.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp1.xyz = tmp0.www * tmp1.xyz;
                tmp0.w = inp.texcoord1.y >= _ClipHeight;
                tmp0.w = tmp0.w ? 1.1 : 0.1;
                tmp0.w = tmp0.w - inp.color.y;
                tmp0.w = tmp0.w < 0.0;
                if (tmp0.w) {
                    discard;
                }
                tmp2.xy = float2(_Xscroll.x, _Yscroll.x) * _Time.xx;
                tmp2.zw = inp.texcoord2.zw * float2(0.9, 0.9);
                tmp2.zw = sin(tmp2.zw);
                tmp3.xy = inp.texcoord2.zw * float2(1.33, 1.33) + float2(3.14, 3.14);
                tmp3.xy = sin(tmp3.xy);
                tmp2.zw = tmp2.zw + tmp3.xy;
                tmp3.xy = inp.texcoord2.zw * float2(2.4, 2.4) + float2(5.3, 5.3);
                tmp3.xy = sin(tmp3.xy);
                tmp2.zw = tmp2.zw + tmp3.xy;
                tmp2 = tmp2 * float4(20.0, 20.0, 0.3333333, 0.3333333);
                tmp2.xy = tmp2.zw * _UVWaveAmplitude.xx + tmp2.xy;
                tmp2.xy = tmp2.xy + inp.texcoord2.xy;
                tmp0.w = dot(tmp1.xyz, inp.texcoord.xyz);
                tmp0.w = min(abs(tmp0.w), 1.0);
                tmp1 = tex2D(_MainTex, tmp2.xy);
                tmp3 = _FoamSpeed * _Time;
                tmp2.zw = tmp3.xy * float2(0.05, 0.05);
                tmp2.xy = tmp2.xy * float2(_FoamScaleX.x, _FoamScaleY.x) + tmp2.zw;
                tmp4 = tex2D(_FoamTex, tmp2.xy);
                tmp2.xy = tmp3.zw * float2(0.05, 0.05) + tmp2.xy;
                tmp2 = tex2D(_FoamTex, tmp2.xy);
                tmp2.x = tmp2.x + tmp4.x;
                tmp2.yz = inp.texcoord3.xy / inp.texcoord3.ww;
                tmp3 = tex2D(_CameraDepthTexture, tmp2.yz);
                tmp2.y = unity_OrthoParams.w > 0.0;
                tmp2.z = 1.0 - tmp3.x;
                tmp2.z = tmp2.z * _ProjectionParams.z + _ProjectionParams.y;
                tmp2.w = _ZBufferParams.z * tmp3.x + _ZBufferParams.w;
                tmp2.w = 1.0 / tmp2.w;
                tmp2.y = tmp2.y ? tmp2.z : tmp2.w;
                tmp2.y = tmp2.y - inp.texcoord3.z;
                tmp0.w = tmp0.w + tmp0.w;
                tmp0.w = tmp0.w * tmp2.y;
                tmp2.y = saturate(tmp0.w * _FoamSpread);
                tmp2.z = tmp2.x * 0.5 + -_FoamSmooth;
                tmp2.x = tmp2.x * 0.5 + _FoamSmooth;
                tmp2.w = saturate(_FoamStrength - tmp2.y);
                tmp2.x = tmp2.x - tmp2.z;
                tmp2.w = tmp2.w - tmp2.z;
                tmp2.x = 1.0 / tmp2.x;
                tmp2.w = saturate(tmp2.x * tmp2.w);
                tmp3.x = tmp2.w * -2.0 + 3.0;
                tmp2.w = tmp2.w * tmp2.w;
                tmp2.w = tmp2.w * tmp3.x;
                tmp2.y = 1.0 - tmp2.y;
                tmp2.z = inp.color.z - tmp2.z;
                tmp2.x = saturate(tmp2.x * tmp2.z);
                tmp2.z = tmp2.x * -2.0 + 3.0;
                tmp2.x = tmp2.x * tmp2.x;
                tmp2.x = tmp2.x * tmp2.z;
                tmp2.x = tmp2.w * tmp2.y + tmp2.x;
                tmp2.x = min(tmp2.x, 1.0);
                tmp2.x = tmp2.x * _FoamColor.w;
                tmp0.w = saturate(tmp0.w * _DepthDistance);
                tmp1.xyz = tmp1.xyz - _DepthColor.xyz;
                tmp1.xyz = tmp0.www * tmp1.xyz + _DepthColor.xyz;
                tmp0.w = 1.0 - _Color2.w;
                tmp0.w = max(tmp0.w, tmp1.w);
                tmp0.w = min(tmp0.w, 1.0);
                tmp3 = _Color - _Color2;
                tmp3 = tmp0.wwww * tmp3 + _Color2;
                tmp2.yzw = tmp1.xyz * tmp3.xyz;
                tmp1.xyz = -tmp1.xyz * tmp3.xyz + _FoamColor.xyz;
                tmp1.xyz = tmp2.xxx * tmp1.xyz + tmp2.yzw;
                tmp0.w = _FoamColor.w - tmp3.w;
                o.sv_target.w = tmp2.x * tmp0.w + tmp3.w;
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
                tmp1.xyz = tmp1.xyz * tmp2.xyz;
                o.sv_target.xyz = tmp0.xyz * tmp1.xyz;
                return o;
            }
            
            ENDCG
        }
    }
}


