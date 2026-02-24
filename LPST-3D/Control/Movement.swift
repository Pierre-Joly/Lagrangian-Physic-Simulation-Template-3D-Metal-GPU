import GameController
import simd

enum Settings {
static var rotationSpeed: Float { .pi/2 }
static var translationSpeed: Float { 3.0 }
static var mouseScrollSensitivity: Float { 10.0 }
static var mousePanSensitivity: Float { 0.008 }
}

enum Axes {
    static let worldX = float3(1, 0, 0)
    static let worldY = float3(0, 1, 0)
    static let worldZ = float3(0, 0, 1)
}

struct CameraDelta {
    var deltaOrientation: quat = quat(angle: 0, axis: float3(1,0,0))
    var deltaDistance: Float = 0
}

protocol Movement where Self: Transformable {
    func updateInput(deltaTime: Float) -> CameraDelta
    var forwardVector: float3 { get }
    var rightVector: float3 { get }
}

extension Movement {

    func updateInput(deltaTime: Float) -> CameraDelta {
        var cameraDelta = CameraDelta()
        let input = InputController.shared
        
            // Rotation
        // Keyboard
        let rotationAmount: Float = deltaTime * Settings.rotationSpeed
        var dThetaX: Float = 0
        var dThetaY: Float = 0
        // Rotation y
        if input.keysPressed.contains(.leftArrow) {
            dThetaY -= rotationAmount
        }
        if input.keysPressed.contains(.rightArrow) {
            dThetaY += rotationAmount
        }
        // Rotation x
        if input.keysPressed.contains(.upArrow) {
            dThetaX += rotationAmount
        }
        if input.keysPressed.contains(.downArrow) {
            dThetaX -= rotationAmount
        }
        // Mouse
        if input.leftMouseDown {
            let sensitivity = Settings.mousePanSensitivity
            dThetaX += input.mouseDelta.y * sensitivity
            dThetaY += input.mouseDelta.x * sensitivity
            input.mouseDelta = .zero
        }

        let dqX = quat(angle: dThetaX, axis: Axes.worldX)
        let dqY = quat(angle: dThetaY, axis: Axes.worldY)

        let orientation = simd_normalize(dqX * dqY)
        cameraDelta.deltaOrientation = orientation
        
            // Distance
        let distanceAmount = deltaTime * Settings.translationSpeed
        var deltaDistance: Float = 0
        if input.keysPressed.contains(.keyW) {
            deltaDistance += 10
        }
        if input.keysPressed.contains(.keyS) {
            deltaDistance -= 10
        }
        deltaDistance -= input.mouseScroll.y * Settings.mouseScrollSensitivity

        cameraDelta.deltaDistance += deltaDistance * distanceAmount
        
        return cameraDelta
    }
    
    var forwardVector: float3 {
        simd_normalize(orientation.act(Axes.worldZ))
    }
    
    var rightVector: float3 {
        simd_normalize(orientation.act(Axes.worldX))
    }
}
