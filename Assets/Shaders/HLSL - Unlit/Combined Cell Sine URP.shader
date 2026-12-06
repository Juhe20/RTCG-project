
Shader "Custom/URP/Combined Cel Displacement"
{
    Properties
    {
        [Header(Vertex Displacement)]
        _Frequency("Frequency", Float) = 20
        _Speed("Speed", Float) = 0.02
        _Amplitude("Amplitude", Float) = 0.1
        _Axis("Axis", Vector) = (0.1, 1, 0.1, 0)

        [Header(Cel Shading)]
        _MainColor("Main Color", Color) = (1,1,1,1)
        _AmbientLight("Ambient Light", Color) = (0,0.075,0.15,1)
        _LightStepFalloff("Light Step Falloff", Range(0,1)) = 0.1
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
                float _Frequency;
                float _Speed;
                float _Amplitude;
                float4 _Axis;
                float4 _MainColor;
                float4 _AmbientLight;
                float _LightStepFalloff;
                float _Gloss;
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
                float3 positionWS : TEXCOORD0;
                float3 normalWS : TEXCOORD1;
            };

            Varyings vert(Attributes v)
            {
                Varyings o;

                float time = _Speed * _Time.y * 200;

                float4 sineWave =
                    sin(time + v.positionOS * _Frequency) * _Amplitude;

                float3 displacement = float3(
                    sineWave.x * _Axis.x,
                    sineWave.y * _Axis.y,
                    sineWave.z * _Axis.z
                );

                float3 modifiedPosition = v.positionOS.xyz + displacement;

                o.positionCS = TransformObjectToHClip(modifiedPosition);
                o.positionWS = TransformObjectToWorld(modifiedPosition);
                o.normalWS = TransformObjectToWorldNormal(v.normalOS);

                return o;
            }

            half4 frag(Varyings i) : SV_Target
            {
                float3 normal = normalize(i.normalWS);
                float3 viewDirection =
                    normalize(GetWorldSpaceViewDir(i.positionWS));

                Light mainLight = GetMainLight();
                float3 lightDirection = normalize(mainLight.direction);
                
                float lightFalloff =
                    max(0, dot(lightDirection, normal));

                lightFalloff =
                    step(_LightStepFalloff, lightFalloff);

                float3 directDiffuseLight =
                    mainLight.color * lightFalloff;

                float3 viewReflect =
                    reflect(-viewDirection, normal);

                float specularFalloff =
                    max(0, dot(viewReflect, lightDirection));

                specularFalloff =
                    pow(specularFalloff, _Gloss);

                specularFalloff =
                    step(_GlossStepFalloff, specularFalloff);

                float3 directSpecularLight =
                    specularFalloff * mainLight.color;

                float3 diffuseLight =
                    _AmbientLight.rgb + directDiffuseLight;

                float3 result =
                    diffuseLight * _MainColor.rgb
                    + directSpecularLight;

                return half4(result, 1);
            }

            ENDHLSL
        }
    }
}
