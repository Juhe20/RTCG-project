
Shader "Custom/URP/Specular Cell Shade"
{
    Properties
    {
        _MainColor("Color", Color) = (1,1,1,1)
        _LightStepFalloff("Light Step Falloff", Range(0,1)) = 0.1
        _AmbientLight("Ambient Light", Color) = (0,0.075,0.15,1)
        _Gloss("Gloss", Float) = 1
        _GlossStepFalloff("Gloss Step Falloff", Range(0,1)) = 0.1
    }

    SubShader
    {
        Tags
        {
            "RenderPipeline"="UniversalPipeline"
            "RenderType"="Opaque"
            "Queue"="Geometry"
        }

        Pass
        {
            Tags { "LightMode"="UniversalForward" }

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            CBUFFER_START(UnityPerMaterial)
                float4 _MainColor;
                float4 _AmbientLight;
                float _Gloss;
                float _LightStepFalloff;
                float _GlossStepFalloff;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float3 normalWS : TEXCOORD0;
                float3 positionWS : TEXCOORD1;
            };

            Varyings vert(Attributes v)
            {
                Varyings o;
                VertexPositionInputs pos = GetVertexPositionInputs(v.positionOS.xyz);
                o.positionCS = pos.positionCS;
                o.positionWS = pos.positionWS;
                o.normalWS = TransformObjectToWorldNormal(v.normalOS);
                return o;
            }

            half4 frag(Varyings i) : SV_Target
            {
                float3 normal = normalize(i.normalWS);
                float3 viewDirection = normalize(GetWorldSpaceViewDir(i.positionWS));

                Light mainLight = GetMainLight();

                float3 lightDirection = normalize(mainLight.direction);

                float lightFalloff = max(0, dot(lightDirection, normal));
                lightFalloff = step(_LightStepFalloff, lightFalloff);

                float3 directDiffuseLight = mainLight.color * lightFalloff;

                float3 viewReflect = reflect(-viewDirection, normal);
                float specularFalloff = max(0, dot(viewReflect, lightDirection));
                specularFalloff = pow(specularFalloff, _Gloss);
                specularFalloff = step(_GlossStepFalloff, specularFalloff);

                float3 directSpecularLight = specularFalloff * mainLight.color;

                float3 diffuseLight = _AmbientLight.rgb + directDiffuseLight;
                float3 result = diffuseLight * _MainColor.rgb + directSpecularLight;

                return half4(result, 1);
            }
            ENDHLSL
        }
    }
}
