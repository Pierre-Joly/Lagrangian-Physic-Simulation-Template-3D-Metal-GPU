import CoreGraphics
import GameController
import simd

protocol Camera: Transformable {
    var projectionMatrix: float4x4 { get }
    var viewMatrix: float4x4 { get }
    mutating func update(size: CGSize)
    mutating func update(deltaTime: Float)
}

struct ArcballCamera: Camera {
    var transform = Transform()

    // View
    let minDistance: Float = 1.0
    let maxDistance: Float = 10000
    var target: float3 = [0, 0, 0]
    var distance: Float = 10

    var viewMatrix: float4x4 {
        let up = normalize(orientation.act(float3(0, 1, 0)))

        let matrix = float4x4(eye: position, center: target, up: up)
        return matrix
    }
    
    // Projection
    var aspect: Float = 1.0
    var fov = Float(70).degreesToRadians
    var near: Float = 0.1
    var far: Float = 10000
    
    var projectionMatrix: float4x4 {
        float4x4(
        projectionFov: fov,
        near: near,
        far: far,
        aspect: aspect)
    }

    // Update
    mutating func update(size: CGSize) {
        aspect = Float(size.width / size.height)
    }
    
    mutating func update(deltaTime: Float) {         
        // Get the transformation from input
        let CameraDelta = updateInput(deltaTime: deltaTime)

        // Orientation
        orientation = simd_normalize(orientation * CameraDelta.deltaOrientation)

        // Distance
        distance += CameraDelta.deltaDistance
        distance = min(maxDistance, distance)
        distance = max(minDistance, distance)

        // Position
        let forward = normalize(orientation.act(float3(0, 0, 1)))
        position = target - forward*distance
        
        // Update current transform
        self.transform.orientation = orientation
        self.transform.position = position
    }
}

extension ArcballCamera: Movement { }
