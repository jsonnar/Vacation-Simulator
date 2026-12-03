// Upgrade NOTE: replaced 'glstate_matrix_projection' with 'UNITY_MATRIX_P'

Shader "Hidden/OwlchemyVR/Environment/ToonSpriteClouds" {
    Properties {
        _MainTex ("Texture", 2D) = "white" {}
    }
    SubShader {
        Tags {
            "QUEUE"="Transparent"
            "RenderType"="Background"
        }
        LOD 100
        Pass {
            Name ""
            LOD 100
            Blend One OneMinusSrcAlpha
            ZWrite Off
            Cull Off
            Offset -1, -1
            Tags {
                "QUEUE"="Transparent"
                "RenderType"="Background"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float4 _MainTex_ST;
            float4 _RotationParams;
            float4x4 _SkyViewMatrix;
            sampler2D _MainTex;
            struct appdata
            {
                float4 vertex : POSITION;
                float3 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                tmp0.x = _RotationParams.x - _RotationParams.y;
                tmp0.x = 1.0 / tmp0.x;
                tmp0.y = v.texcoord.z - _RotationParams.y;
                tmp0.x = saturate(tmp0.x * tmp0.y);
                tmp0.y = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.x = tmp0.x * _RotationParams.w + _RotationParams.z;
                tmp0.x = tmp0.x * _Time.y;
                tmp0.x = sin(tmp0.x);
                tmp1.x = cos(tmp0.x);
                tmp2.x = -tmp0.x;
                tmp2.y = tmp1.x;
                tmp2.z = tmp0.x;
                tmp0.x = dot(tmp2.zy, v.vertex.xz);
                tmp0.y = dot(tmp2.yx, v.vertex.xz);
                tmp1 = v.vertex.yyyy * _SkyViewMatrix._m01_m11_m21_m31;
                tmp1 = _SkyViewMatrix._m00_m10_m20_m30 * tmp0.yyyy + tmp1;
                tmp1 = _SkyViewMatrix._m02_m12_m22_m32 * tmp0.xxxx + tmp1;
                tmp1 = tmp1 + _SkyViewMatrix._m03_m13_m23_m33;
                tmp2 = tmp1.yyyy * UNITY_MATRIX_P._m01_m11_m21_m31;
                tmp2 = UNITY_MATRIX_P._m00_m10_m20_m30 * tmp1.xxxx + tmp2;
                tmp2 = UNITY_MATRIX_P._m02_m12_m22_m32 * tmp1.zzzz + tmp2;
                o.position = UNITY_MATRIX_P._m03_m13_m23_m33 * tmp1.wwww + tmp2;
                o.texcoord.xy = v.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
                tmp1 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp1 = unity_ObjectToWorld._m00_m10_m20_m30 * tmp0.yyyy + tmp1;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * tmp0.xxxx + tmp1;
                o.texcoord1 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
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
                tmp0 = tex2D(_MainTex, inp.texcoord.xy);
                o.sv_target.xyz = tmp0.www * tmp0.xyz;
                o.sv_target.w = tmp0.w;
                return o;
            }
            
            ENDCG
        }
    }
}


