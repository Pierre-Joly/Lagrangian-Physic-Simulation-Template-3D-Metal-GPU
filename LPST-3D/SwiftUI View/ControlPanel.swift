import SwiftUI

struct ControlPanel: View {
    @Binding var particleSize: Float
    @Binding var particleCount: Int
    @Binding var isRunning: Bool
    @Binding var restartToken: Int
    @Binding var dtValue: Float
    @Binding var substeps: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text("LPST-3D Lab")
                    .font(.custom("Avenir Next", size: 28).weight(.semibold))
                    .foregroundStyle(Color.white)
                Text("Lagrangian Physics Simulation Template")
                    .font(.custom("Avenir Next", size: 12).weight(.medium))
                    .foregroundStyle(Color.white.opacity(0.7))
                    .textCase(.uppercase)
                    .tracking(1.6)
            }

            HStack(spacing: 12) {
                InfoPill(title: "Particles", value: "\(particleCount)")
            }

            TransportControls(isRunning: $isRunning, restartToken: $restartToken)

            ScrollView(.vertical, showsIndicators: true) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Controls")
                        .font(.custom("Avenir Next", size: 14).weight(.semibold))
                        .foregroundStyle(Color.white.opacity(0.85))

                    ControlStepper(
                        title: "Particle Count",
                        value: $particleCount,
                        range: 1...100000,
                        step: 1
                    )

                    ControlSlider(
                        title: "Time Step (dt)",
                        value: $dtValue,
                        range: 1e-6...1.0,
                        format: .number.precision(.fractionLength(6))
                    )

                    ControlStepper(
                        title: "Substeps",
                        value: $substeps,
                        range: 1...8,
                        step: 1
                    )

                    ControlSlider(
                        title: "Particle Radius",
                        value: $particleSize,
                        range: 0.001...10.0,
                        format: .number.precision(.fractionLength(3))
                    )

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Notes")
                            .font(.custom("Avenir Next", size: 14).weight(.semibold))
                            .foregroundStyle(Color.white.opacity(0.85))
                        Text("Particle count and particle radius restarts the simulation with new buffers.")
                            .font(.custom("Avenir Next", size: 12))
                            .foregroundStyle(Color.white.opacity(0.7))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.bottom, 8)
            }
        }
        .padding(22)
        .frame(width: 300)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white.opacity(0.08))
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(Color.black.opacity(0.4))
                        .blur(radius: 12)
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.white.opacity(0.15), lineWidth: 1)
        )
    }
}
