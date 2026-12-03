Shader "OwlchemyVR/VFX/UnlitDissolve" {
    Properties {
        [TCP2HeaderHelp(BASE, Base Properties)] _Color ("Color", Color) = (1, 1, 1, 0)
        _Albedo ("Albedo Map", 2D) = "white" {}
        _Xscroll ("X UV Scroll", Float) = 0
        _Yscroll ("Y UV Scroll", Float) = 0
        _Xscroll2 ("Diss X UV Scroll", Float) = 0
        _Yscroll2 ("Diss Y UV Scroll", Float) = 0
        _Xscroll3 ("Noise X UV Scroll", Float) = 0
        _Yscroll3 ("Noise Y UV Scroll", Float) = 0
        _DissInfl ("Noise Influence", Float) = 0.25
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
            float4 _DissolveMap_ST;
            float4 _Albedo_ST;
            float4 _Color;
            float _Cutoff;
            float _Xscroll;
            float _Yscroll;
            float _Xscroll2;
            float _Yscroll2;
            float _Xscroll3;
            float _Yscroll3;
            float _DissInfl;
            sampler2D _Albedo;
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
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float4 color : COLOR;
                float3 texcoord3 : TEXCOORD3;
                float4 texcoord5 : TEXCOORD5;
                float4 texcoord6 : TEXCOORD6;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp1 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                o.texcoord2.xyz = unity_ObjectToWorld._m03_m13_m23 * v.vertex.www + tmp0.xyz;
                tmp0 = tmp1.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp0 = unity_MatrixVP._m00_m10_m20_m30 * tmp1.xxxx + tmp0;
                tmp0 = unity_MatrixVP._m02_m12_m22_m32 * tmp1.zzzz + tmp0;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp1.wwww + tmp0;
                o.texcoord.xy = v.texcoord.xy * _DissolveMap_ST.xy + _DissolveMap_ST.zw;
                o.texcoord.zw = v.texcoord.xy * _Albedo_ST.xy + _Albedo_ST.zw;
                tmp0.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp0.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp0.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                o.texcoord1.xyz = tmp0.xyz;
                o.color = v.color;
                tmp0.w = tmp0.y * tmp0.y;
                tmp0.w = tmp0.x * tmp0.x + -tmp0.w;
                tmp1 = tmp0.yzzx * tmp0.xyzz;
                tmp0.x = dot(unity_SHBr, tmp1);
                tmp0.y = dot(unity_SHBg, tmp1);
                tmp0.z = dot(unity_SHBb, tmp1);
                o.texcoord3.xyz = unity_SHC.xyz * tmp0.www + tmp0.xyz;
                o.texcoord5 = float4(0.0, 0.0, 0.0, 0.0);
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
                tmp0.xyz = float3(_Xscroll.x, _Yscroll.x, _Xscroll2.x) * _Time.xxx;
                tmp0.xyz = tmp0.xyz * float3(20.0, 20.0, 20.0);
                tmp1.xyz = float3(_Yscroll2.x, _Xscroll3.x, _Yscroll3.x) * _Time.xxx;
                tmp0.w = tmp1.x * 20.0;
                tmp1.xy = tmp1.yz * float2(20.0, 20.0) + inp.texcoord.xy;
                tmp1 = tex2D(_DissolveMap, tmp1.xy);
                tmp0 = tmp0 + inp.texcoord.zwxy;
                tmp2 = tex2D(_DissolveMap, tmp0.zw);
                tmp0 = tex2D(_Albedo, tmp0.xy);
                tmp0.w = -tmp1.x * _DissInfl + tmp2.x;
                tmp0.w = tmp0.w + inp.color.w;
                tmp0.w = tmp0.w * 0.5 + -_Cutoff;
                tmp1.x = 1.0 - _Color.w;
                tmp0.w = tmp0.w - tmp1.x;
                tmp0.w = tmp0.w < 0.0;
                if (tmp0.w) {
                    discard;
                }
                tmp1.xyz = inp.color.xyz * _Color.xyz;
                o.sv_target.xyz = tmp0.xyz * tmp1.xyz;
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
            float4 _DissolveMap_ST;
            float4 _Albedo_ST;
            float4x4 unity_WorldToLight;
            float4 _Color;
            float _Cutoff;
            float _Xscroll;
            float _Yscroll;
            float _Xscroll2;
            float _Yscroll2;
            float _Xscroll3;
            float _Yscroll3;
            float _DissInfl;
            sampler2D _Albedo;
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
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float4 color : COLOR;
                float3 texcoord3 : TEXCOORD3;
                float4 texcoord4 : TEXCOORD4;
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
                o.texcoord.xy = v.texcoord.xy * _DissolveMap_ST.xy + _DissolveMap_ST.zw;
                o.texcoord.zw = v.texcoord.xy * _Albedo_ST.xy + _Albedo_ST.zw;
                tmp1.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp1.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp1.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp1.w = dot(tmp1.xyz, tmp1.xyz);
                tmp1.w = rsqrt(tmp1.w);
                o.texcoord1.xyz = tmp1.www * tmp1.xyz;
                o.texcoord2.xyz = unity_ObjectToWorld._m03_m13_m23 * v.vertex.www + tmp0.xyz;
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp0;
                o.color = v.color;
                tmp1.xyz = tmp0.yyy * unity_WorldToLight._m01_m11_m21;
                tmp1.xyz = unity_WorldToLight._m00_m10_m20 * tmp0.xxx + tmp1.xyz;
                tmp0.xyz = unity_WorldToLight._m02_m12_m22 * tmp0.zzz + tmp1.xyz;
                o.texcoord3.xyz = unity_WorldToLight._m03_m13_m23 * tmp0.www + tmp0.xyz;
                o.texcoord4 = float4(0.0, 0.0, 0.0, 0.0);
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
                tmp0.xyz = float3(_Xscroll.x, _Yscroll.x, _Xscroll2.x) * _Time.xxx;
                tmp0.xyz = tmp0.xyz * float3(20.0, 20.0, 20.0);
                tmp1.xyz = float3(_Yscroll2.x, _Xscroll3.x, _Yscroll3.x) * _Time.xxx;
                tmp0.w = tmp1.x * 20.0;
                tmp1.xy = tmp1.yz * float2(20.0, 20.0) + inp.texcoord.xy;
                tmp1 = tex2D(_DissolveMap, tmp1.xy);
                tmp0 = tmp0 + inp.texcoord.zwxy;
                tmp2 = tex2D(_DissolveMap, tmp0.zw);
                tmp0 = tex2D(_Albedo, tmp0.xy);
                tmp0.w = -tmp1.x * _DissInfl + tmp2.x;
                tmp0.w = tmp0.w + inp.color.w;
                tmp0.w = tmp0.w * 0.5 + -_Cutoff;
                tmp1.x = 1.0 - _Color.w;
                tmp0.w = tmp0.w - tmp1.x;
                tmp0.w = tmp0.w < 0.0;
                if (tmp0.w) {
                    discard;
                }
                tmp1.xyz = inp.color.xyz * _Color.xyz;
                o.sv_target.xyz = tmp0.xyz * tmp1.xyz;
                o.sv_target.w = 1.0;
                return o;
            }
            
            ENDCG
        }
    }
    Fallback "Diffuse"
}


