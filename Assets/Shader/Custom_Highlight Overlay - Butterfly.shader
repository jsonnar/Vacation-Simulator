Shader "Custom/Highlight Overlay - Butterfly" {
    Properties {
        _Color ("Color", Color) = (1, 1, 1, 0.75)
        _FlapTime ("Flap Time", Float) = 0
        _FlapAngleRange ("Flap Angle Range", Vector) = (-60, 30, 0, 0)
        _Axis ("Flap Axis", Vector) = (0, 0, 1, 0)
        _VertColorScale ("Vert Color Scale", Float) = 0.1
    }
    SubShader {
        Tags {
            "QUEUE"="Transparent+100"
            "RenderType"="Transparent"
        }
        Pass {
            Name ""
            Blend SrcAlpha OneMinusSrcAlpha
            Offset -1, -100
            Tags {
                "QUEUE"="Transparent+100"
                "RenderType"="Transparent"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float _VertColorScale;
            float _FlapTime;
            float2 _FlapAngleRange;
            float3 _Axis;
            float4 _Color;
            struct appdata
            {
                float4 vertex : POSITION;
                float4 color : COLOR;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float4 color : COLOR;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                float4 tmp4;
                float4 tmp5;
                float4 tmp6;
                tmp0.x = sin(_FlapTime);
                tmp0.x = tmp0.x * 0.5 + 0.5;
                tmp0.y = _FlapAngleRange.y - _FlapAngleRange.x;
                tmp0.x = tmp0.x * tmp0.y + _FlapAngleRange.x;
                tmp0.x = tmp0.x * 0.01744444;
                tmp1 = v.color.wxyz - float4(0.5, 0.5, 0.5, 0.5);
                tmp0.x = dot(tmp1.xx, tmp0.xx);
                tmp0.x = sin(tmp0.x);
                tmp1.x = cos(tmp0.x);
                tmp0.y = 1.0 - tmp1.x;
                tmp2 = tmp0.yyyy * _Axis.xxzy;
                tmp3.w = tmp2.z * _Axis.z + tmp1.x;
                tmp0.xyz = tmp0.xxx * _Axis;
                tmp4.xy = tmp2.xw * _Axis.xy + tmp1.xx;
                tmp3.z = tmp2.w * _Axis.z + -tmp0.y;
                tmp3.xy = tmp2.zy * _Axis.xy + tmp0.zx;
                tmp5.xyz = -tmp1.yzw * _VertColorScale.xxx + v.vertex.xyz;
                tmp6.z = dot(tmp5.xyz, tmp3.xzw);
                tmp4.z = tmp3.y;
                tmp3.z = tmp2.w * _Axis.z + tmp0.y;
                tmp3.xy = tmp2.yz * _Axis.yx + -tmp0.xz;
                tmp3.w = tmp4.y;
                tmp6.y = dot(tmp5.xzy, tmp3.xzw);
                tmp4.w = tmp3.y;
                tmp6.x = dot(tmp5.xyz, tmp4.xzw);
                tmp0.xyz = tmp1.yzw * _VertColorScale.xxx + tmp6.xyz;
                tmp1 = tmp0.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp1 = unity_ObjectToWorld._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                tmp0 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp1 = tmp0.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp1 = unity_MatrixVP._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp1 = unity_MatrixVP._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                o.color = _Color;
                return o;
            }
            
            struct fout
            {
                float4 sv_target : SV_Target;
            };
            
            fout frag(v2f inp)
            {
                fout o;
                o.sv_target = inp.color;
                return o;
            }
            
            ENDCG
        }
    }
}


