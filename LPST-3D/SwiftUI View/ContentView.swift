import SwiftUI

struct ContentView: View {
    @State private var particleSize: Float = 0.005
    @State private var particleCount: Int = 50000
    @State private var isRunning: Bool = true
    @State private var restartToken: Int = 0
    @State private var dtValue: Float = 1e-5
    @State private var substeps: Int = 1

    var body: some View {
        GeometryReader { proxy in
            let isCompact = proxy.size.width < 980
            ZStack {
                BackgroundView()
                Group {
                    if isCompact {
                        VStack(spacing: 20) {
                            ControlPanel(
                                particleSize: $particleSize,
                                particleCount: $particleCount,
                                isRunning: $isRunning,
                                restartToken: $restartToken,
                                dtValue: $dtValue,
                                substeps: $substeps,
                            )
                            SimulationSurface(
                                containerSize: proxy.size,
                                particleSize: $particleSize,
                                particleCount: $particleCount,
                                isRunning: $isRunning,
                                restartToken: $restartToken,
                                dtValue: $dtValue,
                                substeps: $substeps,
                            )
                        }
                    } else {
                        HStack(spacing: 24) {
                            ControlPanel(
                                particleSize: $particleSize,
                                particleCount: $particleCount,
                                isRunning: $isRunning,
                                restartToken: $restartToken,
                                dtValue: $dtValue,
                                substeps: $substeps,
                            )
                            SimulationSurface(
                                containerSize: proxy.size,
                                particleSize: $particleSize,
                                particleCount: $particleCount,
                                isRunning: $isRunning,
                                restartToken: $restartToken,
                                dtValue: $dtValue,
                                substeps: $substeps,
                            )
                        }
                    }
                }
                .padding(28)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
