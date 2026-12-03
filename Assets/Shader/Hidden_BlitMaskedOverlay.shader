Shader "Hidden/BlitMaskedOverlay" {
    Properties {
        _MainTex ("Texture", 2D) = "white" {}
        _MaskTex ("Mask Texture", 2D) = "white" {}
        _OverlayColor ("Overlay Color", Color) = (1, 1, 1, 1)
        _OverlayTex ("Overlay Texture", 2D) = "black" {}
        _OverlayOffset ("Overlay Offset", Vector) = (0, 0, 0, 0)
        _OverlayScale ("Overlay Scale", Float) = 1
    }
    SubShader {
        Pass {
            Name ""
            ZTest Always
            ZWrite Off
            Cull Off
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float4 _OverlayOffset;
            float _OverlayScale;
            float4 _OverlayColor;
            sampler2D _MainTex;
            sampler2D _MaskTex;
            sampler2D _OverlayTex;
            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float2 texcoord : TEXCOORD;
                float4 position : SV_POSITION;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                o.texcoord.xy = v.texcoord.xy;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp0 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp1 = tmp0.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp1 = unity_MatrixVP._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp1 = unity_MatrixVP._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp0.wwww + tmp1;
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
                tmp0.xy = inp.texcoord.xy + _OverlayOffset.xy;
                tmp0.xy = tmp0.xy / _OverlayScale.xx;
                tmp0 = tex2D(_OverlayTex, tmp0.xy);
                tmp0.w = tmp0.w * _OverlayColor.w;
                tmp1 = tex2D(_MaskTex, inp.texcoord.xy);
                tmp0.w = tmp0.w * tmp1.x;
                tmp1 = tex2D(_MainTex, inp.texcoord.xy);
                tmp0.xyz = tmp0.xyz * _OverlayColor.xyz + -tmp1.xyz;
                o.sv_target.xyz = tmp0.www * tmp0.xyz + tmp1.xyz;
                o.sv_target.w = 1.0;
                return o;
            }
            
            ENDCG
        }
    }
}


