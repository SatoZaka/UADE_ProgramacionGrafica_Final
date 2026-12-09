// Made with Amplify Shader Editor
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "Water"
{
	Properties
	{
		_MinFresnel("Min Fresnel", Range( 0 , 1)) = 0.2
		_FoamAlbedo("Foam Albedo", Color) = (1,1,1,1)
		_MaxFresnel("Max Fresnel", Range( 0 , 1)) = 1
		_WaterAlbedo("Water Albedo", Color) = (0,0,1,1)
		_FresnelPower("Fresnel Power", Float) = 3
		_TrailFrequency("Trail Frequency", Float) = 1
		_EdgeLength ( "Edge length", Range( 2, 50 ) ) = 2
		_BoatDirection("Boat Direction", Vector) = (1,0,0,0)
		_TrailWidth("Trail Width", Float) = 0
		_TrailLength("Trail Length", Float) = 0
		_FoamStep1("Foam Step 1", Range( 0 , 1)) = 0.7
		_Float1("Float 1", Range( 0 , 1)) = 0.7
		_Float0("Float 0", Range( 0 , 1)) = 0.7
		_FoamRandom("Foam Random", Range( 0 , 1)) = 0
		_TailPosition("Tail Position", Vector) = (0,0,0,0)
		_Reflection("Reflection", Range( 0 , 1)) = 0.2
		_WaveScale("Wave Scale", Float) = 4
		_TextureSample0("Texture Sample 0", 2D) = "white" {}
		[HideInInspector] _texcoord( "", 2D ) = "white" {}
		[HideInInspector] __dirty( "", Int ) = 1
	}

	SubShader
	{
		Tags{ "RenderType" = "Transparent"  "Queue" = "Transparent+0" "IgnoreProjector" = "True" "IsEmissive" = "true"  }
		Cull Back
		Stencil
		{
			Ref 1
			Comp NotEqual
			Pass Keep
		}
		CGINCLUDE
		#include "UnityShaderVariables.cginc"
		#include "Tessellation.cginc"
		#include "UnityPBSLighting.cginc"
		#include "Lighting.cginc"
		#pragma target 4.6
		struct Input
		{
			float3 worldPos;
			float2 uv_texcoord;
			float3 worldNormal;
		};

		uniform float _TrailWidth;
		uniform float3 _BoatDirection;
		uniform float3 _TailPosition;
		uniform float _TrailLength;
		uniform float _TrailFrequency;
		uniform float _WaveScale;
		uniform sampler2D _TextureSample0;
		uniform float4 _TextureSample0_ST;
		uniform float4 _WaterAlbedo;
		uniform float4 _FoamAlbedo;
		uniform float _FoamStep1;
		uniform float _FoamRandom;
		uniform float _Float1;
		uniform float _Float0;
		uniform float _FresnelPower;
		uniform float _MinFresnel;
		uniform float _MaxFresnel;
		uniform float _Reflection;
		uniform float _EdgeLength;


		float2 voronoihash7( float2 p )
		{
			
			p = float2( dot( p, float2( 127.1, 311.7 ) ), dot( p, float2( 269.5, 183.3 ) ) );
			return frac( sin( p ) *43758.5453);
		}


		float voronoi7( float2 v, float time, inout float2 id, inout float2 mr, float smoothness )
		{
			float2 n = floor( v );
			float2 f = frac( v );
			float F1 = 8.0;
			float F2 = 8.0; float2 mg = 0;
			for ( int j = -1; j <= 1; j++ )
			{
				for ( int i = -1; i <= 1; i++ )
			 	{
			 		float2 g = float2( i, j );
			 		float2 o = voronoihash7( n + g );
					o = ( sin( time + o * 6.2831 ) * 0.5 + 0.5 ); float2 r = f - g - o;
					float d = 0.5 * dot( r, r );
			 		if( d<F1 ) {
			 			F2 = F1;
			 			F1 = d; mg = g; mr = r; id = o;
			 		} else if( d<F2 ) {
			 			F2 = d;
			 		}
			 	}
			}
			return F1;
		}


		float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }

		float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }

		float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }

		float snoise( float2 v )
		{
			const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
			float2 i = floor( v + dot( v, C.yy ) );
			float2 x0 = v - i + dot( i, C.xx );
			float2 i1;
			i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
			float4 x12 = x0.xyxy + C.xxzz;
			x12.xy -= i1;
			i = mod2D289( i );
			float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
			float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
			m = m * m;
			m = m * m;
			float3 x = 2.0 * frac( p * C.www ) - 1.0;
			float3 h = abs( x ) - 0.5;
			float3 ox = floor( x + 0.5 );
			float3 a0 = x - ox;
			m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
			float3 g;
			g.x = a0.x * x0.x + h.x * x0.y;
			g.yz = a0.yz * x12.xz + h.yz * x12.yw;
			return 130.0 * dot( m, g );
		}


		float4 tessFunction( appdata_full v0, appdata_full v1, appdata_full v2 )
		{
			return UnityEdgeLengthBasedTess (v0.vertex, v1.vertex, v2.vertex, _EdgeLength);
		}

		void vertexDataFunc( inout appdata_full v )
		{
			float2 normalizeResult69 = normalize( (( _BoatDirection * float3( -1,-1,-1 ) )).xz );
			float2 break78 = normalizeResult69;
			float2 appendResult75 = (float2(( break78.y * -1.0 ) , break78.x));
			float3 ase_worldPos = mul( unity_ObjectToWorld, v.vertex );
			float2 TrailPoint80 = (( ase_worldPos - _TailPosition )).xz;
			float dotResult81 = dot( appendResult75 , TrailPoint80 );
			float smoothstepResult83 = smoothstep( 0.0 , _TrailWidth , abs( dotResult81 ));
			float dotResult59 = dot( normalizeResult69 , TrailPoint80 );
			float smoothstepResult86 = smoothstep( 0.0 , _TrailLength , dotResult59);
			float time7 = _Time.y;
			float2 coords7 = v.texcoord.xy * _WaveScale;
			float2 id7 = 0;
			float2 uv7 = 0;
			float voroi7 = voronoi7( coords7, time7, id7, uv7, 0 );
			float2 uv_TextureSample0 = v.texcoord * _TextureSample0_ST.xy + _TextureSample0_ST.zw;
			float temp_output_90_0 = ( (0.0 + (( ( 1.0 - smoothstepResult83 ) * ( 1.0 - smoothstepResult86 ) * ( cos( ( dotResult59 * _TrailFrequency ) ) * -1.0 ) ) - -1.0) * (1.0 - 0.0) / (1.0 - -1.0)) + voroi7 + ( tex2Dlod( _TextureSample0, float4( uv_TextureSample0, 0, 0.0) ).r * 0.3 ) + -0.1 );
			float3 appendResult11 = (float3(0.0 , temp_output_90_0 , 0.0));
			v.vertex.xyz += appendResult11;
			v.vertex.w = 1;
		}

		void surf( Input i , inout SurfaceOutputStandard o )
		{
			float3 ase_worldPos = i.worldPos;
			float simplePerlin2D103 = snoise( (ase_worldPos).xz );
			simplePerlin2D103 = simplePerlin2D103*0.5 + 0.5;
			float2 normalizeResult69 = normalize( (( _BoatDirection * float3( -1,-1,-1 ) )).xz );
			float2 break78 = normalizeResult69;
			float2 appendResult75 = (float2(( break78.y * -1.0 ) , break78.x));
			float2 TrailPoint80 = (( ase_worldPos - _TailPosition )).xz;
			float dotResult81 = dot( appendResult75 , TrailPoint80 );
			float smoothstepResult83 = smoothstep( 0.0 , _TrailWidth , abs( dotResult81 ));
			float dotResult59 = dot( normalizeResult69 , TrailPoint80 );
			float smoothstepResult86 = smoothstep( 0.0 , _TrailLength , dotResult59);
			float time7 = _Time.y;
			float2 coords7 = i.uv_texcoord * _WaveScale;
			float2 id7 = 0;
			float2 uv7 = 0;
			float voroi7 = voronoi7( coords7, time7, id7, uv7, 0 );
			float2 uv_TextureSample0 = i.uv_texcoord * _TextureSample0_ST.xy + _TextureSample0_ST.zw;
			float temp_output_90_0 = ( (0.0 + (( ( 1.0 - smoothstepResult83 ) * ( 1.0 - smoothstepResult86 ) * ( cos( ( dotResult59 * _TrailFrequency ) ) * -1.0 ) ) - -1.0) * (1.0 - 0.0) / (1.0 - -1.0)) + voroi7 + ( tex2D( _TextureSample0, uv_TextureSample0 ).r * 0.3 ) + -0.1 );
			float temp_output_109_0 = ( ( ( simplePerlin2D103 - 0.5 ) * _FoamRandom ) + saturate( temp_output_90_0 ) );
			float4 lerpResult13 = lerp( _WaterAlbedo , _FoamAlbedo , ( ( step( _FoamStep1 , temp_output_109_0 ) + step( _Float1 , temp_output_109_0 ) + step( _Float0 , temp_output_109_0 ) ) / 3.0 ));
			o.Albedo = lerpResult13.rgb;
			float3 ase_worldViewDir = normalize( UnityWorldSpaceViewDir( ase_worldPos ) );
			float3 ase_worldNormal = i.worldNormal;
			float fresnelNdotV1 = dot( ase_worldNormal, ase_worldViewDir );
			float fresnelNode1 = ( 0.0 + 1.0 * pow( 1.0 - fresnelNdotV1, _FresnelPower ) );
			float temp_output_4_0 = (_MinFresnel + (saturate( ( fresnelNode1 + 0.0 ) ) - 0.0) * (_MaxFresnel - _MinFresnel) / (1.0 - 0.0));
			float3 temp_cast_1 = ((( _MinFresnel * _Reflection ) + (temp_output_4_0 - _MinFresnel) * (( _MaxFresnel * _Reflection ) - ( _MinFresnel * _Reflection )) / (_MaxFresnel - _MinFresnel))).xxx;
			o.Emission = temp_cast_1;
			o.Alpha = temp_output_4_0;
		}

		ENDCG
		CGPROGRAM
		#pragma surface surf Standard alpha:fade keepalpha fullforwardshadows vertex:vertexDataFunc tessellate:tessFunction 

		ENDCG
		Pass
		{
			Name "ShadowCaster"
			Tags{ "LightMode" = "ShadowCaster" }
			ZWrite On
			CGPROGRAM
			#pragma vertex vert
			#pragma fragment frag
			#pragma target 4.6
			#pragma multi_compile_shadowcaster
			#pragma multi_compile UNITY_PASS_SHADOWCASTER
			#pragma skip_variants FOG_LINEAR FOG_EXP FOG_EXP2
			#include "HLSLSupport.cginc"
			#if ( SHADER_API_D3D11 || SHADER_API_GLCORE || SHADER_API_GLES || SHADER_API_GLES3 || SHADER_API_METAL || SHADER_API_VULKAN )
				#define CAN_SKIP_VPOS
			#endif
			#include "UnityCG.cginc"
			#include "Lighting.cginc"
			#include "UnityPBSLighting.cginc"
			sampler3D _DitherMaskLOD;
			struct v2f
			{
				V2F_SHADOW_CASTER;
				float2 customPack1 : TEXCOORD1;
				float3 worldPos : TEXCOORD2;
				float3 worldNormal : TEXCOORD3;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};
			v2f vert( appdata_full v )
			{
				v2f o;
				UNITY_SETUP_INSTANCE_ID( v );
				UNITY_INITIALIZE_OUTPUT( v2f, o );
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO( o );
				UNITY_TRANSFER_INSTANCE_ID( v, o );
				Input customInputData;
				vertexDataFunc( v );
				float3 worldPos = mul( unity_ObjectToWorld, v.vertex ).xyz;
				half3 worldNormal = UnityObjectToWorldNormal( v.normal );
				o.worldNormal = worldNormal;
				o.customPack1.xy = customInputData.uv_texcoord;
				o.customPack1.xy = v.texcoord;
				o.worldPos = worldPos;
				TRANSFER_SHADOW_CASTER_NORMALOFFSET( o )
				return o;
			}
			half4 frag( v2f IN
			#if !defined( CAN_SKIP_VPOS )
			, UNITY_VPOS_TYPE vpos : VPOS
			#endif
			) : SV_Target
			{
				UNITY_SETUP_INSTANCE_ID( IN );
				Input surfIN;
				UNITY_INITIALIZE_OUTPUT( Input, surfIN );
				surfIN.uv_texcoord = IN.customPack1.xy;
				float3 worldPos = IN.worldPos;
				half3 worldViewDir = normalize( UnityWorldSpaceViewDir( worldPos ) );
				surfIN.worldPos = worldPos;
				surfIN.worldNormal = IN.worldNormal;
				SurfaceOutputStandard o;
				UNITY_INITIALIZE_OUTPUT( SurfaceOutputStandard, o )
				surf( surfIN, o );
				#if defined( CAN_SKIP_VPOS )
				float2 vpos = IN.pos;
				#endif
				half alphaRef = tex3D( _DitherMaskLOD, float3( vpos.xy * 0.25, o.Alpha * 0.9375 ) ).a;
				clip( alphaRef - 0.01 );
				SHADOW_CASTER_FRAGMENT( IN )
			}
			ENDCG
		}
	}
	Fallback "Diffuse"
	CustomEditor "ASEMaterialInspector"
}
/*ASEBEGIN
Version=18900
375;73;1141;535;2801.874;-250.8642;1.3;True;False
Node;AmplifyShaderEditor.Vector3Node;60;-4114.862,308.8196;Inherit;False;Property;_BoatDirection;Boat Direction;11;0;Create;True;0;0;0;False;0;False;1,0,0;-0.5,0,-0.5;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;70;-3917.863,350.8197;Inherit;False;2;2;0;FLOAT3;0,0,0;False;1;FLOAT3;-1,-1,-1;False;1;FLOAT3;0
Node;AmplifyShaderEditor.Vector3Node;56;-4271.97,637.1743;Inherit;False;Property;_TailPosition;Tail Position;18;0;Create;True;0;0;0;False;0;False;0,0,0;1.73,0,2;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.WorldPosInputsNode;55;-4282.97,477.1747;Inherit;False;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.ComponentMaskNode;61;-3770.863,399.8197;Inherit;False;True;False;True;True;1;0;FLOAT3;0,0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;57;-4051.971,564.1744;Inherit;False;2;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.NormalizeNode;69;-3516.863,441.8197;Inherit;False;False;1;0;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.ComponentMaskNode;58;-3857.971,559.1744;Inherit;False;True;False;True;True;1;0;FLOAT3;0,0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.BreakToComponentsNode;78;-3453.718,100.2634;Inherit;False;FLOAT2;1;0;FLOAT2;0,0;False;16;FLOAT;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4;FLOAT;5;FLOAT;6;FLOAT;7;FLOAT;8;FLOAT;9;FLOAT;10;FLOAT;11;FLOAT;12;FLOAT;13;FLOAT;14;FLOAT;15
Node;AmplifyShaderEditor.RegisterLocalVarNode;80;-3590.258,552.5883;Inherit;True;TrailPoint;-1;True;1;0;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;79;-3299.014,45.48965;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;-1;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;82;-3035.014,217.4897;Inherit;False;80;TrailPoint;1;0;OBJECT;;False;1;FLOAT2;0
Node;AmplifyShaderEditor.DynamicAppendNode;75;-3120.718,103.2634;Inherit;False;FLOAT2;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.DotProductOpNode;59;-3296.737,445.6894;Inherit;False;2;0;FLOAT2;0,0;False;1;FLOAT2;0,0;False;1;FLOAT;0
Node;AmplifyShaderEditor.DotProductOpNode;81;-2826.014,96.48973;Inherit;False;2;0;FLOAT2;0,0;False;1;FLOAT2;0,0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;63;-3294.029,564.1919;Inherit;False;Property;_TrailFrequency;Trail Frequency;5;0;Create;True;0;0;0;False;0;False;1;1;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.AbsOpNode;84;-2691.014,88.48974;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;85;-2672.014,190.4897;Inherit;False;Property;_TrailWidth;Trail Width;12;0;Create;True;0;0;0;False;0;False;0;1;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;87;-2914.39,441.2333;Inherit;False;Property;_TrailLength;Trail Length;13;0;Create;True;0;0;0;False;0;False;0;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;64;-3076.029,471.1922;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SmoothstepOpNode;86;-2727.39,347.2331;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.SmoothstepOpNode;83;-2485.014,96.48973;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.CosOpNode;91;-2772.148,535.58;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.WorldPosInputsNode;104;-2466.522,-354.9702;Inherit;False;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.SimpleSubtractOpNode;73;-2326.418,78.06345;Inherit;False;2;0;FLOAT;1;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;92;-2595.148,568.58;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;-1;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;88;-2568.795,328.8069;Inherit;False;2;0;FLOAT;1;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.ComponentMaskNode;105;-2248.424,-356.5239;Inherit;False;True;False;True;True;1;0;FLOAT3;0,0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleTimeNode;9;-2316.232,576.4594;Inherit;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;110;-2111.455,781.8101;Inherit;True;Property;_TextureSample0;Texture Sample 0;21;0;Create;True;0;0;0;False;0;False;-1;None;e28dc97a9541e3642a48c0e3886688c5;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;8;-2299.198,690.1741;Inherit;False;Property;_WaveScale;Wave Scale;20;0;Create;True;0;0;0;False;0;False;4;4;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;72;-2094.685,331.0526;Inherit;False;3;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;111;-1814.945,653.6381;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0.3;False;1;FLOAT;0
Node;AmplifyShaderEditor.TFHCRemapNode;71;-1918.473,338.4737;Inherit;False;5;0;FLOAT;0;False;1;FLOAT;-1;False;2;FLOAT;1;False;3;FLOAT;0;False;4;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.NoiseGeneratorNode;103;-2015.749,-361.4358;Inherit;True;Simplex2D;True;False;2;0;FLOAT2;0,0;False;1;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.VoronoiNode;7;-2007.868,513.4503;Inherit;True;0;0;1;0;1;False;1;False;False;4;0;FLOAT2;0,0;False;1;FLOAT;0;False;2;FLOAT;1;False;3;FLOAT;0;False;3;FLOAT;0;FLOAT2;1;FLOAT2;2
Node;AmplifyShaderEditor.RangedFloatNode;112;-1733.274,820.2642;Inherit;False;Constant;_Float2;Float 2;18;0;Create;True;0;0;0;False;0;False;-0.1;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;108;-1870.928,-124.2567;Inherit;False;Property;_FoamRandom;Foam Random;17;0;Create;True;0;0;0;False;0;False;0;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;106;-1765.89,-228.3394;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0.5;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;90;-1651.738,430.6473;Inherit;False;4;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SaturateNode;37;-1614.208,-16.6704;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;107;-1605.215,-202.8544;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;22;-1362.62,245.9888;Inherit;False;Property;_FresnelPower;Fresnel Power;4;0;Create;True;0;0;0;False;0;False;3;3;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;98;-1172.277,49.58039;Inherit;False;Property;_Float0;Float 0;16;0;Create;True;0;0;0;False;0;False;0.7;0.9;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.FresnelNode;1;-1136.834,187.4645;Inherit;False;Standard;WorldNormal;ViewDir;False;False;5;0;FLOAT3;0,0,1;False;4;FLOAT3;0,0,0;False;1;FLOAT;0;False;2;FLOAT;1;False;3;FLOAT;4;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;109;-1407.032,-40.61625;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;94;-1184.357,-149.1851;Inherit;False;Property;_FoamStep1;Foam Step 1;14;0;Create;True;0;0;0;False;0;False;0.7;0.6;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;96;-1170.277,-39.41961;Inherit;False;Property;_Float1;Float 1;15;0;Create;True;0;0;0;False;0;False;0.7;0.8;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;27;-840.4481,225.4974;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.StepOpNode;93;-898.3206,-132.9289;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.StepOpNode;97;-888.2771,51.58039;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.StepOpNode;95;-886.277,-37.41961;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;101;-725.277,-78.41961;Inherit;False;3;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;6;-903.4489,416.4628;Inherit;False;Property;_MaxFresnel;Max Fresnel;2;0;Create;True;0;0;0;False;0;False;1;1;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;18;-874.0115,517.52;Inherit;False;Property;_Reflection;Reflection;19;0;Create;True;0;0;0;False;0;False;0.2;0.146;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.SaturateNode;28;-712.2994,226.8608;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;5;-908.2774,336.6361;Inherit;False;Property;_MinFresnel;Min Fresnel;0;0;Create;True;0;0;0;False;0;False;0.2;0.7;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;12;-462.0615,-261.1251;Inherit;False;Property;_FoamAlbedo;Foam Albedo;1;0;Create;True;0;0;0;False;0;False;1,1,1,1;0.740566,0.740566,1,1;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.WireNode;21;-558.1348,410.2831;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;3;-429.2336,-440.4704;Inherit;False;Property;_WaterAlbedo;Water Albedo;3;0;Create;True;0;0;0;False;0;False;0,0,1,1;0,0,1,1;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;19;-517.0483,442.2486;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.TFHCRemapNode;4;-551.8405,206.6332;Inherit;False;5;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;3;FLOAT;0;False;4;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;20;-514.7678,539.1874;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleDivideOpNode;102;-591.277,-129.4196;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;3;False;1;FLOAT;0
Node;AmplifyShaderEditor.LerpOp;13;-168.6243,-151.9258;Inherit;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.DynamicAppendNode;11;-451.4179,692.4904;Inherit;False;FLOAT3;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.TFHCRemapNode;14;-317.9857,334.2619;Inherit;False;5;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;3;FLOAT;0;False;4;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.AbsOpNode;89;-2936.129,323.2765;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.StandardSurfaceOutputNode;0;86.60762,136.0977;Float;False;True;-1;6;ASEMaterialInspector;0;0;Standard;Water;False;False;False;False;False;False;False;False;False;False;False;False;False;False;True;False;False;False;False;False;False;Back;0;False;-1;0;False;-1;False;0;False;-1;0;False;-1;False;0;Transparent;0.5;True;True;0;False;Transparent;;Transparent;All;14;all;True;True;True;True;0;False;-1;True;1;False;-1;255;False;-1;255;False;-1;6;False;-1;1;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;True;2;2;10;25;False;0.5;True;2;5;False;-1;10;False;-1;0;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;0;0,0,0,0;VertexOffset;True;False;Cylindrical;False;Relative;0;;-1;-1;-1;6;0;False;0;0;False;-1;-1;0;False;-1;0;0;0;False;0.1;False;-1;0;False;-1;False;16;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;2;FLOAT3;0,0,0;False;3;FLOAT;0;False;4;FLOAT;0;False;5;FLOAT;0;False;6;FLOAT3;0,0,0;False;7;FLOAT3;0,0,0;False;8;FLOAT;0;False;9;FLOAT;0;False;10;FLOAT;0;False;13;FLOAT3;0,0,0;False;11;FLOAT3;0,0,0;False;12;FLOAT3;0,0,0;False;14;FLOAT4;0,0,0,0;False;15;FLOAT3;0,0,0;False;0
WireConnection;70;0;60;0
WireConnection;61;0;70;0
WireConnection;57;0;55;0
WireConnection;57;1;56;0
WireConnection;69;0;61;0
WireConnection;58;0;57;0
WireConnection;78;0;69;0
WireConnection;80;0;58;0
WireConnection;79;0;78;1
WireConnection;75;0;79;0
WireConnection;75;1;78;0
WireConnection;59;0;69;0
WireConnection;59;1;80;0
WireConnection;81;0;75;0
WireConnection;81;1;82;0
WireConnection;84;0;81;0
WireConnection;64;0;59;0
WireConnection;64;1;63;0
WireConnection;86;0;59;0
WireConnection;86;2;87;0
WireConnection;83;0;84;0
WireConnection;83;2;85;0
WireConnection;91;0;64;0
WireConnection;73;1;83;0
WireConnection;92;0;91;0
WireConnection;88;1;86;0
WireConnection;105;0;104;0
WireConnection;72;0;73;0
WireConnection;72;1;88;0
WireConnection;72;2;92;0
WireConnection;111;0;110;1
WireConnection;71;0;72;0
WireConnection;103;0;105;0
WireConnection;7;1;9;0
WireConnection;7;2;8;0
WireConnection;106;0;103;0
WireConnection;90;0;71;0
WireConnection;90;1;7;0
WireConnection;90;2;111;0
WireConnection;90;3;112;0
WireConnection;37;0;90;0
WireConnection;107;0;106;0
WireConnection;107;1;108;0
WireConnection;1;3;22;0
WireConnection;109;0;107;0
WireConnection;109;1;37;0
WireConnection;27;0;1;0
WireConnection;93;0;94;0
WireConnection;93;1;109;0
WireConnection;97;0;98;0
WireConnection;97;1;109;0
WireConnection;95;0;96;0
WireConnection;95;1;109;0
WireConnection;101;0;93;0
WireConnection;101;1;95;0
WireConnection;101;2;97;0
WireConnection;28;0;27;0
WireConnection;21;0;6;0
WireConnection;19;0;5;0
WireConnection;19;1;18;0
WireConnection;4;0;28;0
WireConnection;4;3;5;0
WireConnection;4;4;6;0
WireConnection;20;0;6;0
WireConnection;20;1;18;0
WireConnection;102;0;101;0
WireConnection;13;0;3;0
WireConnection;13;1;12;0
WireConnection;13;2;102;0
WireConnection;11;1;90;0
WireConnection;14;0;4;0
WireConnection;14;1;5;0
WireConnection;14;2;21;0
WireConnection;14;3;19;0
WireConnection;14;4;20;0
WireConnection;89;0;59;0
WireConnection;0;0;13;0
WireConnection;0;2;14;0
WireConnection;0;9;4;0
WireConnection;0;11;11;0
ASEEND*/
//CHKSM=267D0D720D39F73EF4F5201E3109A7F8A62E9E7D