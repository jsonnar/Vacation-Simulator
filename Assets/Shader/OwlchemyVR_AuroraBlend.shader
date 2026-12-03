Shader "OwlchemyVR/AuroraBlend" {
    Properties {
        _MainTex ("Texture", 2D) = "white" {}
        _TopY ("Top Y", Float) = 500
        _BottomY ("Bottom Y", Float) = 0
        _TopColor ("Top Color", Color) = (1, 1, 1, 1)
        _MidColor ("Middle Color", Color) = (1, 1, 1, 1)
        _BottomColor ("Bottom Color", Color) = (1, 1, 1, 1)
        _Color ("Color", Color) = (1, 1, 1, 1)
    }
    SubShader {
        Tags {
            "QUEUE"="Transparent"
            "RenderType"="Transparent"
        }
        LOD 100
        Pass {
            Name ""
            LOD 100
            Blend One One
            ZTest Always
            ZWrite Off
            Tags {
                "QUEUE"="Transparent"
                "RenderType"="Transparent"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float4 _MainTex_ST;
            float4 _Color;
            float _TopY;
            float _BottomY;
            float4 _TopColor;
            float4 _MidColor;
            float4 _BottomColor;
            sampler2D _MainTex;
            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float2 texcoord : TEXCOORD;
                float4 position : SV_POSITION;
                float4 texcoord1 : TEXCOORD1;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                o.texcoord.xy = v.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp1 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                o.texcoord1 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp0;
                tmp0 = tmp1.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp0 = unity_MatrixVP._m00_m10_m20_m30 * tmp1.xxxx + tmp0;
                tmp0 = unity_MatrixVP._m02_m12_m22_m32 * tmp1.zzzz + tmp0;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp1.wwww + tmp0;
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
                tmp0.x = inp.texcoord1.y - _TopY;
                tmp0.y = _BottomY - _TopY;
                tmp0.x = saturate(tmp0.x / tmp0.y);
                tmp0.y = tmp0.x - 0.5;
                tmp0.x = tmp0.x + tmp0.x;
                tmp0.y = tmp0.y + tmp0.y;
                tmp1 = _MidColor - _TopColor;
                tmp1 = tmp0.xxxx * tmp1 + _TopColor;
                tmp2 = _BottomColor - tmp1;
                tmp0 = tmp0.yyyy * tmp2 + tmp1;
                tmp1 = tex2D(_MainTex, inp.texcoord.xy);
                tmp0 = tmp0 * tmp1;
                o.sv_target = tmp0 * _Color;
                return o;
            }
            
            ENDCG
        }
    }
}


