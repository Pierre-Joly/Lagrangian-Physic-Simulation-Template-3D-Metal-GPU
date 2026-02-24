#include <metal_stdlib>
using namespace metal;

#include "Common.h"
#include "ShaderDefs.h"

vertex VertexOut vertex_main(constant Uniforms& uniforms [[buffer(UniformsBuffer)]],
                             constant VertexIn* vertexArray [[buffer(VertexBuffer)]],
                             constant const float3* positions [[buffer(PositionsBuffer)]],
                             constant const float3* velocities [[buffer(VelocitiesBuffer)]],
                             constant float &particleSize [[buffer(ParticleSizeBuffer)]],
                             uint vertexId [[vertex_id]],
                             uint instanceId [[instance_id]])
{
    // Access the vertex data
    VertexIn vtx = vertexArray[vertexId];

    // Get the position of the particle
    float3 particlePosition = positions[instanceId];
    float3 particleVelocity = velocities[instanceId];
    
    // Compute world position
    float4 center = uniforms.viewMatrix * float4(particlePosition, 1.0);
    center.xy += vtx.position * particleSize;
    float4 clip = uniforms.projectionMatrix * center;

    // Compute texture coordinates
    float2 texCoord = vtx.position + 0.5;
    
    // Compute color
    float3 colorSlow = float3(0.0, 0.0, 1.0);
    float3 colorMedium = float3(0.0, 1.0, 0.0);
    float3 colorFast = float3(1.0, 0.0, 0.0);
    float speed = length(particleVelocity);
    float t = clamp(speed / 100, 0.0, 1.0);
    float3 color = (t < 0.5) ? mix(colorSlow, colorMedium, t * 2.0) : mix(colorMedium, colorFast, (t - 0.5) * 2.0);

    // Prepare the output
    VertexOut out;
    out.position = clip;
    out.texCoord = texCoord;
    out.color = color;
    return out;
}
