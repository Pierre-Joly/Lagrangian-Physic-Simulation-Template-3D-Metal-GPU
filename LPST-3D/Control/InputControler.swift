import GameController
import AppKit

class InputController {
    static let shared = InputController()
    
    var keysPressed: Set<GCKeyCode> = []
    
    struct Point {
        var x: Float
        var y: Float
        static let zero = Point(x: 0, y: 0)
    }
    
    var leftMouseDown = false
    var mouseDelta = Point.zero
    var mouseScroll = Point.zero
    
    private weak var interactionView: NSView?
    private var draggingInInteractionView = false
    
    func setInteractionView(_ view: NSView) {
        interactionView = view
    }
    
    private func isPointerInsideInteractionView() -> Bool {
        guard
            let view = interactionView,
            let window = view.window
        else {
            return false
        }
        
        let screenPoint = NSEvent.mouseLocation
        let windowPoint = window.convertPoint(fromScreen: screenPoint)
        let localPoint = view.convert(windowPoint, from: nil)
        return view.bounds.contains(localPoint)
    }
    
    private init() {
            let center = NotificationCenter.default
            center.addObserver(
            forName: .GCKeyboardDidConnect,
            object: nil,
            queue: nil) { notification in
            let keyboard = notification.object as? GCKeyboard
            keyboard?.keyboardInput?.keyChangedHandler
                = { _, _, keyCode, pressed in
                if pressed {
                    self.keysPressed.insert(keyCode)
                } else {
                    self.keysPressed.remove(keyCode)
                }
            }
        }
        
        NSEvent.addLocalMonitorForEvents(
            matching: [.keyUp, .keyDown]) { _ in nil }
        
        center.addObserver(forName: .GCMouseDidConnect, object: nil,queue: nil)
        { notification in
            let mouse = notification.object as? GCMouse
            
            mouse?.mouseInput?.leftButton.pressedChangedHandler = { _, _, pressed in
                if pressed {
                    self.draggingInInteractionView = self.isPointerInsideInteractionView()
                    self.leftMouseDown = self.draggingInInteractionView
                } else {
                    self.draggingInInteractionView = false
                    self.leftMouseDown = false
                    self.mouseDelta = .zero
                }
            }
            mouse?.mouseInput?.mouseMovedHandler = { _, deltaX, deltaY in
                guard self.draggingInInteractionView else {
                    self.mouseDelta = .zero
                    return
                }
                self.mouseDelta = Point(x: deltaX, y: deltaY)
            }
            mouse?.mouseInput?.scroll.valueChangedHandler = { _, xValue, yValue in
                    guard self.isPointerInsideInteractionView() else {
                        self.mouseScroll = .zero
                        return
                    }
                    self.mouseScroll.x = xValue
                    self.mouseScroll.y = yValue
            }
        }
    }
}
