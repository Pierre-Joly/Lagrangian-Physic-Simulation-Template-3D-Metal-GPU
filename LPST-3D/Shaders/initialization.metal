#include <metal_stdlib>
using namespace metal;

#include "Common.h"
#include "random.metal"

float constant R = 10;
float constant H = 1;
float constant omega = 0.1;

kernel void initialization(device float3 *positions [[buffer(PositionsBuffer)]],
                          device float3 *velocities [[buffer(VelocitiesBuffer)]],
                          constant uint &numParticles [[buffer(NumParticlesBuffer)]],
                           constant uint2& seed  [[buffer(SeedBuffer)]],
                          uint id [[thread_position_in_grid]])
{
    if (id >= numParticles) {
        return;
    }
    
    float3 uniform = rng3(seed, id, 0, 0);
    
    float theta = 2 * M_PI_F * uniform.x;
    float r = R * sqrt(uniform.y);
    float h = H * (uniform.z - 0.5f);
    
    float3 position = float3(r * cos(theta), h, r * sin(theta));
    
    // Tangential direction
    float3 tangent = float3(-sin(theta), 0, cos(theta));
    
    // Rigid rotation model
    float speed = omega * r;
    
    float3 velocity = speed * tangent;
    
    positions[id] = position;
    velocities[id] = velocity;
}
