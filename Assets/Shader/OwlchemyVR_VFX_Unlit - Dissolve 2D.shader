Shader "OwlchemyVR/VFX/Unlit - Dissolve 2D" {
    Properties {
        _MainTex ("Main Texture", 2D) = "white" {}
        _DissolvePanSpeedU ("Dissolve Pan Speed U", Float) = 0
        _DissolvePanSpeedV ("Dissolve Pan Speed V", Float) = 0
        _DissolveMap ("Dissolve Map", 2D) = "white" {}
        [HideInInspector] _texcoord ("", 2D) = "white" {}
    }
    SubShader {
        Tags {
            "QUEUE"="Transparent"
            "RenderType"="Transparent"
        }
        LOD 100
        Pass {
            Name "Unlit"
            LOD 100
            Blend SrcAlpha OneMinusSrcAlpha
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
            float _DissolvePanSpeedU;
            float _DissolvePanSpeedV;
            float4 _DissolveMap_ST;
            sampler2D _MainTex;
            sampler2D _DissolveMap;
            struct appdata
            {
                float4 vertex : POSITION;
                float4 texcoord : TEXCOORD;
                float4 color : COLOR;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float4 texcoord : TEXCOORD;
                float4 color : COLOR;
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
                o.texcoord.xy = v.texcoord.xy;
                o.texcoord.zw = float2(0.0, 0.0);
                o.color = v.color;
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
                tmp0.xy = inp.texcoord.xy * _DissolveMap_ST.xy + _DissolveMap_ST.zw;
                tmp0.xy = _Time.yy * float2(_DissolvePanSpeedU.x, _DissolvePanSpeedV.x) + tmp0.xy;
                tmp0 = tex2D(_DissolveMap, tmp0.xy);
                tmp0.y = inp.color.w * 2.0 + -1.0;
                tmp0.x = saturate(tmp0.x + tmp0.y);
                tmp0.x = round(tmp0.x);
                tmp0.yz = inp.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
                tmp1 = tex2D(_MainTex, tmp0.yz);
                o.sv_target.w = tmp0.x * tmp1.w;
                o.sv_target.xyz = tmp1.xyz * inp.color.xyz;
                return o;
            }
            
            ENDCG
        }
    }
}


