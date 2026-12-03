Shader "OwlchemyVR/Container Fluid_NoShadowCaster" {
    Properties {
        _Color ("Color", Color) = (0.75, 0.75, 1, 0.75)
    }
    SubShader {
        Tags {
            "QUEUE"="Transparent-1"
            "RenderType"="Transparent"
        }
        Pass {
            Name ""
            Blend SrcAlpha OneMinusSrcAlpha
            Lighting On
            Tags {
                "QUEUE"="Transparent-1"
                "RenderType"="Transparent"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float4 _Color;
            float3 _SurfaceCenter;
            float3 _SurfaceNormal;
            float _FadeDistance;
            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float4 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float4 color : COLOR;
                float3 texcoord : TEXCOORD;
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
                o.color = _Color;
                o.texcoord.xyz = v.vertex.xyz;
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
                tmp0.xyz = inp.texcoord.xyz - _SurfaceCenter;
                tmp0.x = dot(tmp0.xyz, _SurfaceNormal);
                tmp0.x = 0.0001 - tmp0.x;
                tmp0.x = tmp0.x < 0.0;
                if (tmp0.x) {
                    discard;
                }
                tmp0.x = inp.texcoord.y < 0.0;
                if (tmp0.x) {
                    discard;
                }
                tmp0.x = inp.texcoord.y / _FadeDistance;
                tmp0.x = tmp0.x * inp.color.w;
                tmp0.y = _FadeDistance > 0.0;
                o.sv_target.w = tmp0.y ? tmp0.x : inp.color.w;
                o.sv_target.xyz = inp.color.xyz;
                return o;
            }
            
            ENDCG
        }
    }
}


