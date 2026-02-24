import Foundation

struct Transform {
    var position: float3 = [0, 0, 0]
    var orientation: quat = quat(angle: 0, axis: float3(1, 0, 0))
}

extension Transform {
}

protocol Transformable {
    var transform: Transform { get set }
}

extension Transformable {
    var position: float3 {
        get { transform.position }
        set { transform.position = newValue }
    }
    var orientation: quat {
        get { transform.orientation }
        set { transform.orientation = newValue }
    }
}
