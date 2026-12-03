Shader "Custom/TV Screen" {
    Properties {
        _MainTex ("Content (RGBA)", 2D) = "white" {}
        _StaticTex ("Static (Grayscale)", 2D) = "white" {}
        _WhiteStaticIntensity ("White Static Intensity", Range(0, 1)) = 0
        _BlackStaticIntensity ("Black Static Intensity", Range(0, 1)) = 0
        _Color ("Color", Color) = (1, 1, 1, 1)
        _Vignette ("Vignette", Vector) = (0.91, 1.54, 0, 0)
        _ScanLines ("ScanLines", Vector) = (0, 0, 0, 0)
        _Persistence ("Persistence", Vector) = (0, 0, 0, 0)
        _Emission ("Emission", Float) = 0
        _ScanLineRGBTex ("Scanline RGB Mask", 2D) = "white" {}
        [Toggle(PROCEDURAL_SCANLINES)] _ProceduralScanlines ("Use Procedural Scanlines", Float) = 1
    }
    SubShader {
        Tags {
            "QUEUE"="Geometry"
            "RenderType"="Opaque"
        }
        LOD 100
        Pass {
            Name ""
            LOD 100
            Tags {
                "QUEUE"="Geometry"
                "RenderType"="Opaque"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float4 _MainTex_ST;
            float _WhiteStaticIntensity;
            float _BlackStaticIntensity;
            float4 _MainTex_TexelSize;
            float2 _Vignette;
            float4 _ScanLines;
            float4 _Persistence;
            float _PreviousBlend;
            float4 _Color;
            float _Emission;
            sampler2D _MainTex;
            sampler2D _StaticTex;
            sampler2D _PreviousTex;
            sampler2D _ScanLineRGBTex;
            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp0 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp1 = tmp0.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp1 = unity_MatrixVP._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp1 = unity_MatrixVP._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                o.texcoord.xy = v.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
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
                tmp0.xy = ddx(inp.texcoord.xy);
                tmp0.zw = ddy(inp.texcoord.xy);
                tmp0.xy = abs(tmp0.zw) + abs(tmp0.xy);
                tmp0.x = dot(tmp0.xy, tmp0.xy);
                tmp0.x = sqrt(tmp0.x);
                tmp0.x = tmp0.x * 100.0;
                tmp0.x = min(tmp0.x, 1.0);
                tmp0.yzw = inp.texcoord.yxy * _MainTex_TexelSize.wzw;
                tmp1 = tex2D(_ScanLineRGBTex, tmp0.zw);
                tmp0.y = _Time.w * _Persistence.x + tmp0.y;
                tmp0.y = tmp0.y / _Persistence.y;
                tmp2.xyz = float3(1.0, 1.0, 1.0) - tmp1.xyz;
                tmp0.xzw = tmp0.xxx * tmp2.xyz + tmp1.xyz;
                tmp1.x = tmp0.y >= -tmp0.y;
                tmp0.y = frac(abs(tmp0.y));
                tmp0.y = tmp1.x ? tmp0.y : -tmp0.y;
                tmp0.y = tmp0.y * _Persistence.y;
                tmp0.y = tmp0.y / _Persistence.y;
                tmp1.x = 1.0 - tmp0.y;
                tmp1.x = tmp1.x + tmp1.x;
                tmp1.y = tmp0.y + tmp0.y;
                tmp0.y = tmp0.y >= 0.5;
                tmp0.y = uint1(tmp0.y) & uint1(1);
                tmp0.y = saturate(tmp0.y + _Persistence.z);
                tmp1.x = min(tmp1.x, tmp1.y);
                tmp1.x = tmp1.x * 30.0;
                tmp1.x = min(tmp1.x, 3.14);
                tmp1.x = sin(tmp1.x);
                tmp1.x = tmp1.x * _Persistence.w;
                tmp1.y = 0.0;
                tmp1.xy = tmp1.xy + inp.texcoord.xy;
                tmp2 = tex2D(_PreviousTex, tmp1.xy);
                tmp1 = tex2D(_MainTex, tmp1.xy);
                tmp3.x = _Time.x * 100.0;
                tmp3.xy = inp.texcoord.xy * float2(0.5, 0.5) + tmp3.xx;
                tmp3 = tex2D(_StaticTex, tmp3.xy);
                tmp3.y = tmp3.x - 1.0;
                tmp3.x = tmp3.x * _WhiteStaticIntensity;
                tmp3.y = _BlackStaticIntensity * tmp3.y + 1.0;
                tmp1 = tmp1 * tmp3.yyyy + tmp3.xxxx;
                tmp2 = tmp2 - tmp1;
                tmp1 = _PreviousBlend.xxxx * tmp2 + tmp1;
                tmp0.xzw = tmp0.xzw * tmp1.xyz;
                tmp0.xyz = tmp0.xzw * tmp0.yyy + -tmp1.xyz;
                tmp0.xyz = _ScanLines.www * tmp0.xyz + tmp1.xyz;
                tmp2.xy = inp.texcoord.xy - float2(0.5, 0.5);
                tmp0.w = dot(tmp2.xy, tmp2.xy);
                tmp0.w = sqrt(tmp0.w);
                tmp0.w = tmp0.w * 2.0 + -_Vignette.y;
                tmp2.x = _Vignette.x - _Vignette.y;
                tmp2.x = 1.0 / tmp2.x;
                tmp0.w = saturate(tmp0.w * tmp2.x);
                tmp2.x = tmp0.w * -2.0 + 3.0;
                tmp0.w = tmp0.w * tmp0.w;
                tmp0.w = tmp0.w * tmp2.x;
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp1.xyz = tmp0.xyz * _Color.xyz;
                o.sv_target = tmp1 * _Emission.xxxx + tmp1;
                return o;
            }
            
            ENDCG
        }
    }
}


