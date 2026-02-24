#include <metal_stdlib>
using namespace metal;

#include "Common.h"
#include "Kernel.h"

kernel void force(device const float3 *positions [[buffer(PositionsBuffer)]],
                    device const float3 *velocities [[buffer(VelocitiesBuffer)]],
                    device float3 *forces [[buffer(ForcesBuffer)]],
                    constant uint &numParticles [[buffer(NumParticlesBuffer)]],
                    uint id [[thread_position_in_grid]]){
    if (id >= numParticles) return;
    
    float3 force = 0;
    float3 position = positions[id];
    
    for(uint j=0; j<numParticles; j++)
    {
        float3 position_j = positions[j];
        float3 difference = position - position_j;
        float distance_square = dot(difference, difference);
        float distance_square_safe = max(distance_square, eps);
        float distance_safe = sqrt(distance_square_safe);
        
        force += - difference / (distance_square_safe * distance_safe);
    }
    
    forces[id] = force;
}
