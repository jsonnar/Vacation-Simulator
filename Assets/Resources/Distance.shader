Shader "TextMeshPro/Custom/Distance Field" {

Properties {
	_FaceTex			("Face Texture", 2D) = "white" {}
	_FaceUVSpeedX		("Face UV Speed X", Range(-5, 5)) = 0.0
	_FaceUVSpeedY		("Face UV Speed Y", Range(-5, 5)) = 0.0
	[HDR]_FaceColor		("Face Color", Color) = (1,1,1,1)
	_FaceDilate			("Face Dilate", Range(-1,1)) = 0

	[HDR]_OutlineColor	("Outline Color", Color) = (0,0,0,1)
	_OutlineTex			("Outline Texture", 2D) = "white" {}
	_OutlineUVSpeedX	("Outline UV Speed X", Range(-5, 5)) = 0.0
	_OutlineUVSpeedY	("Outline UV Speed Y", Range(-5, 5)) = 0.0
	_OutlineWidth		("Outline Thickness", Range(0, 1)) = 0
	_OutlineSoftness	("Outline Softness", Range(0,1)) = 0

	_Bevel				("Bevel", Range(0,1)) = 0.5
	_BevelOffset		("Bevel Offset", Range(-0.5,0.5)) = 0
	_BevelWidth			("Bevel Width", Range(-.5,0.5)) = 0
	_BevelClamp			("Bevel Clamp", Range(0,1)) = 0
	_BevelRoundness		("Bevel Roundness", Range(0,1)) = 0

	_LightAngle			("Light Angle", Range(0.0, 6.2831853)) = 3.1416
	[HDR]_SpecularColor	("Specular", Color) = (1,1,1,1)
	_SpecularPower		("Specular", Range(0,4)) = 2.0
	_Reflectivity		("Reflectivity", Range(5.0,15.0)) = 10
	_Diffuse			("Diffuse", Range(0,1)) = 0.5
	_Ambient			("Ambient", Range(1,0)) = 0.5

	_BumpMap			("Normal map", 2D) = "bump" {}
	_BumpOutline		("Bump Outline", Range(0,1)) = 0
	_BumpFace			("Bump Face", Range(0,1)) = 0

	_ReflectFaceColor	("Reflection Color", Color) = (0,0,0,1)
	_ReflectOutlineColor("Reflection Color", Color) = (0,0,0,1)
	_Cube				("Reflection Cubemap", Cube) = "black" {}
	_EnvMatrixRotation	("Texture Rotation", vector) = (0, 0, 0, 0)

	[HDR]_UnderlayColor	("Border Color", Color) = (0,0,0, 0.5)
	_UnderlayOffsetX	("Border OffsetX", Range(-1,1)) = 0
	_UnderlayOffsetY	("Border OffsetY", Range(-1,1)) = 0
	_UnderlayDilate		("Border Dilate", Range(-1,1)) = 0
	_UnderlaySoftness	("Border Softness", Range(0,1)) = 0

	[HDR]_GlowColor		("Color", Color) = (0, 1, 0, 0.5)
	_GlowOffset			("Offset", Range(-1,1)) = 0
	_GlowInner			("Inner", Range(0,1)) = 0.05
	_GlowOuter			("Outer", Range(0,1)) = 0.05
	_GlowPower			("Falloff", Range(1, 0)) = 0.75

	_WeightNormal		("Weight Normal", float) = 0
	_WeightBold			("Weight Bold", float) = 0.5

	_ShaderFlags		("Flags", float) = 0
	_ScaleRatioA		("Scale RatioA", float) = 1
	_ScaleRatioB		("Scale RatioB", float) = 1
	_ScaleRatioC		("Scale RatioC", float) = 1

	_MainTex			("Font Atlas", 2D) = "white" {}
	_TextureWidth		("Texture Width", float) = 512
	_TextureHeight		("Texture Height", float) = 512
	_GradientScale		("Gradient Scale", float) = 5.0
	_ScaleX				("Scale X", float) = 1.0
	_ScaleY				("Scale Y", float) = 1.0
	_PerspectiveFilter	("Perspective Correction", Range(0, 1)) = 0.875
	_Sharpness			("Sharpness", Range(-1,1)) = 0

	_VertexOffsetX		("Vertex OffsetX", float) = 0
	_VertexOffsetY		("Vertex OffsetY", float) = 0

	_MaskCoord			("Mask Coordinates", vector) = (0, 0, 32767, 32767)
	_ClipRect			("Clip Rect", vector) = (-32767, -32767, 32767, 32767)
	_MaskSoftnessX		("Mask SoftnessX", float) = 0
	_MaskSoftnessY		("Mask SoftnessY", float) = 0

	_StencilComp		("Stencil Comparison", Float) = 8
	_Stencil			("Stencil ID", Float) = 0
	_StencilOp			("Stencil Operation", Float) = 0
	_StencilWriteMask	("Stencil Write Mask", Float) = 255
	_StencilReadMask	("Stencil Read Mask", Float) = 255

	_CullMode			("Cull Mode", Float) = 0
	_ColorMask			("Color Mask", Float) = 15
}

SubShader {
	Tags { "Queue"="Transparent" "IgnoreProjector"="True" "RenderType"="Transparent" }

	Stencil {
		Ref [_Stencil]
		Comp [_StencilComp]
		Pass [_StencilOp]
		ReadMask [_StencilReadMask]
		WriteMask [_StencilWriteMask]
	}

	Cull [_CullMode]
	ZWrite Off
	Lighting Off
	Fog { Mode Off }
	ZTest [unity_GUIZTestMode]
	Blend One OneMinusSrcAlpha
	ColorMask [_ColorMask]

	Pass {
		CGPROGRAM
		#pragma target 3.0
		#pragma vertex vert
		#pragma fragment frag

		#pragma shader_feature __ BEVEL_ON
		#pragma shader_feature __ UNDERLAY_ON UNDERLAY_INNER
		#pragma shader_feature __ GLOW_ON
		#pragma multi_compile __ UNITY_UI_CLIP_RECT
		#pragma multi_compile __ UNITY_UI_ALPHACLIP

		#include "UnityCG.cginc"
		#include "UnityUI.cginc"

		// face / outline
		sampler2D _FaceTex;   float4 _FaceTex_ST;
		sampler2D _OutlineTex; float4 _OutlineTex_ST;
		float _FaceUVSpeedX, _FaceUVSpeedY, _OutlineUVSpeedX, _OutlineUVSpeedY;
		fixed4 _FaceColor, _OutlineColor;
		float _FaceDilate, _OutlineWidth, _OutlineSoftness;

		// bevel / lighting
		float _Bevel, _BevelOffset, _BevelWidth, _BevelClamp, _BevelRoundness;
		float _LightAngle, _SpecularPower, _Reflectivity, _Diffuse, _Ambient;
		fixed4 _SpecularColor;
		sampler2D _BumpMap;
		float _BumpOutline, _BumpFace;
		fixed4 _ReflectFaceColor, _ReflectOutlineColor;
		samplerCUBE _Cube;
		float4x4 _EnvMatrix;

		// underlay
		fixed4 _UnderlayColor;
		float _UnderlayOffsetX, _UnderlayOffsetY, _UnderlayDilate, _UnderlaySoftness;

		// glow
		fixed4 _GlowColor;
		float _GlowOffset, _GlowInner, _GlowOuter, _GlowPower;

		// font
		float _WeightNormal, _WeightBold, _ShaderFlags;
		float _ScaleRatioA, _ScaleRatioB, _ScaleRatioC;
		sampler2D _MainTex;
		float _TextureWidth, _TextureHeight, _GradientScale;
		float _ScaleX, _ScaleY, _PerspectiveFilter, _Sharpness;
		float _VertexOffsetX, _VertexOffsetY;

		// masking
		float4 _ClipRect;
		float _MaskSoftnessX, _MaskSoftnessY;

		struct appdata {
			UNITY_VERTEX_INPUT_INSTANCE_ID
			float4 vertex    : POSITION;
			float3 normal    : NORMAL;
			fixed4 color     : COLOR;
			float4 texcoord0 : TEXCOORD0; // xy atlas uv, w scale (sign = bold)
			float2 texcoord1 : TEXCOORD1; // face/outline tex uv
		};

		struct v2f {
			UNITY_VERTEX_INPUT_INSTANCE_ID
			UNITY_VERTEX_OUTPUT_STEREO
			float4 pos      : SV_POSITION;
			fixed4 color    : COLOR;
			float2 atlas    : TEXCOORD0;
			float4 param    : TEXCOORD1; // alphaClip, scale, bias, weight
			half4  mask     : TEXCOORD2;
			float3 viewDir  : TEXCOORD3;
			#if (UNDERLAY_ON || UNDERLAY_INNER)
			float4 texcoord2     : TEXCOORD4;
			fixed4 underlayColor : COLOR1;
			#endif
			float4 textures : TEXCOORD5;
		};

		fixed4 GetColor(half d, fixed4 faceColor, fixed4 outlineColor, half outline, half softness) {
			half faceAlpha = 1 - saturate((d - outline * 0.5 + softness * 0.5) / (1.0 + softness));
			half outlineAlpha = saturate(d + outline * 0.5) * sqrt(min(1.0, outline));
			faceColor.rgb *= faceColor.a;
			outlineColor.rgb *= outlineColor.a;
			faceColor = lerp(faceColor, outlineColor, outlineAlpha);
			return faceColor * faceAlpha;
		}

		float3 GetSurfaceNormal(float4 h, float bias) {
			bool raised = step(1, fmod(_ShaderFlags, 2));
			h += bias + _BevelOffset;
			float bw = max(.01, _OutlineWidth + _BevelWidth);
			h -= .5;
			h /= bw;
			h = saturate(h + .5);
			if (raised) h = 1 - abs(h * 2.0 - 1.0);
			h = lerp(h, sin(h * 3.141592 / 2.0), _BevelRoundness);
			h = min(h, 1.0 - _BevelClamp);
			h *= _Bevel * bw * _GradientScale * -2.0;
			float3 va = normalize(float3(1.0, 0.0, h.y - h.x));
			float3 vb = normalize(float3(0.0, -1.0, h.w - h.z));
			return cross(va, vb);
		}

		float3 GetSurfaceNormal(float2 uv, float bias, float3 delta) {
			float4 h = float4(
				tex2D(_MainTex, uv - delta.xz).a,
				tex2D(_MainTex, uv + delta.xz).a,
				tex2D(_MainTex, uv - delta.zy).a,
				tex2D(_MainTex, uv + delta.zy).a);
			return GetSurfaceNormal(h, bias);
		}

		float3 GetSpecular(float3 n, float3 l) {
			float spec = pow(max(0.0, dot(n, l)), _Reflectivity);
			return _SpecularColor.rgb * spec * _SpecularPower;
		}

		float4 GetGlowColor(float d, float scale) {
			float glow = d - (_GlowOffset * _ScaleRatioB) * 0.5 * scale;
			float t = lerp(_GlowInner, _GlowOuter * _ScaleRatioB, step(0.0, glow)) * 0.5 * scale;
			glow = saturate(abs(glow / (1.0 + t)));
			glow = 1.0 - pow(glow, _GlowPower);
			glow *= sqrt(min(1.0, t));
			return float4(_GlowColor.rgb, saturate(_GlowColor.a * glow * 2));
		}

		v2f vert(appdata v) {
			v2f o;
			UNITY_INITIALIZE_OUTPUT(v2f, o);
			UNITY_SETUP_INSTANCE_ID(v);
			UNITY_TRANSFER_INSTANCE_ID(v, o);
			UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);

			float bold = step(v.texcoord0.w, 0);

			float4 vtx = v.vertex;
			vtx.x += _VertexOffsetX;
			vtx.y += _VertexOffsetY;
			float4 vPos = UnityObjectToClipPos(vtx);

			float2 pixelSize = vPos.w;
			pixelSize /= float2(_ScaleX, _ScaleY) * abs(mul((float2x2)UNITY_MATRIX_P, _ScreenParams.xy));
			float scale = rsqrt(dot(pixelSize, pixelSize));
			scale *= abs(v.texcoord0.w) * _GradientScale * (_Sharpness + 1);
			if (UNITY_MATRIX_P[3][3] == 0)
				scale = lerp(abs(scale) * (1 - _PerspectiveFilter), scale,
					abs(dot(UnityObjectToWorldNormal(v.normal), normalize(WorldSpaceViewDir(vtx)))));

			float weight = lerp(_WeightNormal, _WeightBold, bold) / 4.0;
			weight = (weight + _FaceDilate) * _ScaleRatioA * 0.5;

			float bias = (.5 - weight) + (.5 / scale);

			float alphaClip = 1.0 - _OutlineWidth * _ScaleRatioA - _OutlineSoftness * _ScaleRatioA;
			#if GLOW_ON
			alphaClip = min(alphaClip, 1.0 - _GlowOffset * _ScaleRatioB - _GlowOuter * _ScaleRatioB);
			#endif
			alphaClip = alphaClip / 2.0 - (.5 / scale) - weight;

			#if (UNDERLAY_ON || UNDERLAY_INNER)
			float4 uCol = _UnderlayColor;
			uCol.rgb *= uCol.a;
			float bScale = scale;
			bScale /= 1 + ((_UnderlaySoftness * _ScaleRatioC) * bScale);
			float bBias = (0.5 - weight) * bScale - 0.5 - ((_UnderlayDilate * _ScaleRatioC) * 0.5 * bScale);
			float2 bOffset = float2(
				-(_UnderlayOffsetX * _ScaleRatioC) * _GradientScale / _TextureWidth,
				-(_UnderlayOffsetY * _ScaleRatioC) * _GradientScale / _TextureHeight);
			o.texcoord2 = float4(v.texcoord0.xy + bOffset, bScale, bBias);
			o.underlayColor = uCol;
			#endif

			float4 clampedRect = clamp(_ClipRect, -2e10, 2e10);

			o.pos = vPos;
			o.color = v.color;
			o.atlas = v.texcoord0.xy;
			o.param = float4(alphaClip, scale, bias, weight);
			o.mask = half4(vtx.xy * 2 - clampedRect.xy - clampedRect.zw,
				0.25 / (0.25 * half2(_MaskSoftnessX, _MaskSoftnessY) + pixelSize.xy));
			o.viewDir = mul((float3x3)_EnvMatrix, _WorldSpaceCameraPos.xyz - mul(unity_ObjectToWorld, vtx).xyz);
			o.textures = float4(TRANSFORM_TEX(v.texcoord1, _FaceTex), TRANSFORM_TEX(v.texcoord1, _OutlineTex));
			return o;
		}

		fixed4 frag(v2f i) : SV_Target {
			UNITY_SETUP_INSTANCE_ID(i);

			float c = tex2D(_MainTex, i.atlas).a;
			#ifndef UNDERLAY_ON
			clip(c - i.param.x);
			#endif

			float scale  = i.param.y;
			float bias   = i.param.z;
			float weight = i.param.w;
			float sd = (bias - c) * scale;

			float outline  = (_OutlineWidth * _ScaleRatioA) * scale;
			float softness = (_OutlineSoftness * _ScaleRatioA) * scale;

			half4 faceColor = _FaceColor;
			half4 outlineColor = _OutlineColor;
			faceColor.rgb *= i.color.rgb;
			faceColor *= tex2D(_FaceTex, i.textures.xy + float2(_FaceUVSpeedX, _FaceUVSpeedY) * _Time.y);
			outlineColor *= tex2D(_OutlineTex, i.textures.zw + float2(_OutlineUVSpeedX, _OutlineUVSpeedY) * _Time.y);

			faceColor = GetColor(sd, faceColor, outlineColor, outline, softness);

			#if BEVEL_ON
			float3 dxy = float3(0.5 / _TextureWidth, 0.5 / _TextureHeight, 0);
			float3 n = GetSurfaceNormal(i.atlas, weight, dxy);
			float3 bump = UnpackNormal(tex2D(_BumpMap, i.textures.xy + float2(_FaceUVSpeedX, _FaceUVSpeedY) * _Time.y)).xyz;
			bump *= lerp(_BumpFace, _BumpOutline, saturate(sd + outline * 0.5));
			n = normalize(n - bump);
			float3 light = normalize(float3(sin(_LightAngle), cos(_LightAngle), -1.0));
			faceColor.rgb += GetSpecular(n, light) * faceColor.a;
			faceColor.rgb *= 1 - (dot(n, light) * _Diffuse);
			faceColor.rgb *= lerp(_Ambient, 1, n.z * n.z);
			fixed4 refl = texCUBE(_Cube, reflect(i.viewDir, -n));
			faceColor.rgb += refl.rgb * lerp(_ReflectFaceColor.rgb, _ReflectOutlineColor.rgb, saturate(sd + outline * 0.5)) * faceColor.a;
			#endif

			#if UNDERLAY_ON
			float d = tex2D(_MainTex, i.texcoord2.xy).a * i.texcoord2.z;
			faceColor += i.underlayColor * saturate(d - i.texcoord2.w) * (1 - faceColor.a);
			#endif

			#if UNDERLAY_INNER
			float d = tex2D(_MainTex, i.texcoord2.xy).a * i.texcoord2.z;
			faceColor += i.underlayColor * (1 - saturate(d - i.texcoord2.w)) * saturate(1 - sd) * (1 - faceColor.a);
			#endif

			#if GLOW_ON
			float4 glowColor = GetGlowColor(sd, scale);
			faceColor.rgb += glowColor.rgb * glowColor.a;
			#endif

			#if UNITY_UI_CLIP_RECT
			half2 m = saturate((_ClipRect.zw - _ClipRect.xy - abs(i.mask.xy)) * i.mask.zw);
			faceColor *= m.x * m.y;
			#endif

			#if UNITY_UI_ALPHACLIP
			clip(faceColor.a - 0.001);
			#endif

			return faceColor * i.color.a;
		}
		ENDCG
	}
}

Fallback "TextMeshPro/Mobile/Distance Field"
CustomEditor "TMPro.EditorUtilities.TMP_SDFShaderGUI"
}