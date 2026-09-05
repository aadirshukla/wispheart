import SwiftUI

struct ScanView: View {
    @EnvironmentObject var state: AppState
    @State private var outerScale: CGFloat = 1.0
    @State private var innerScale: CGFloat = 1.0
    @State private var personAppear = false

    var body: some View {
        ZStack {
            // Deep space background
            LinearGradient(
                colors: [
                    Color(red: 8/255,  green: 8/255,  blue: 24/255),
                    Color(red: 12/255, green: 6/255,  blue: 20/255),
                    Color(red: 4/255,  green: 4/255,  blue: 16/255),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Animated orbit rings
            ZStack {
                ForEach(0..<5, id: \.self) { i in
                    Ellipse()
                        .stroke(Color(red: 100/255, green: 80/255, blue: 200/255).opacity(0.12 + Double(i) * 0.02),
                                lineWidth: 1)
                        .frame(width: CGFloat(140 + i * 50), height: CGFloat(50 + i * 18))
                        .scaleEffect(outerScale)
                        .animation(
                            .easeInOut(duration: 3 + Double(i) * 0.5).repeatForever(autoreverses: true)
                                .delay(Double(i) * 0.3),
                            value: outerScale
                        )
                }
            }
            .offset(y: 80)

            // Person silhouette
            Image(systemName: "figure.stand")
                .resizable()
                .scaledToFit()
                .frame(height: 80)
                .foregroundStyle(Color(red: 180/255, green: 160/255, blue: 255/255).opacity(0.8))
                .offset(y: 60)
                .opacity(personAppear ? 1 : 0)
                .scaleEffect(personAppear ? 1 : 0.8)

            // Center pulse dot
            ZStack {
                Circle()
                    .fill(Color(red: 100/255, green: 80/255, blue: 200/255).opacity(0.2))
                    .frame(width: 16, height: 16)
                    .scaleEffect(innerScale)
                Circle()
                    .fill(Color(red: 120/255, green: 100/255, blue: 220/255))
                    .frame(width: 6, height: 6)
            }
            .offset(y: 60)

            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 8) {
                            Rectangle().fill(Color.wsAccent).frame(width: 10, height: 10)
                            Text("WISPHEART")
                                .font(.monoBody(11, weight: .semibold))
                                .foregroundStyle(Color.wsText)
                                .tracking(3)
                            Text("·")
                                .foregroundStyle(Color.wsMuted)
                            Text("SENSING FIELD")
                                .font(.monoBody(11, weight: .semibold))
                                .foregroundStyle(Color.wsMuted)
                                .tracking(2)
                        }
                    }
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)

                Spacer()

                // Bottom panels
                HStack(alignment: .bottom, spacing: 12) {

                    // Vital signs card
                    VStack(alignment: .leading, spacing: 0) {
                        Text("VITAL SIGNS")
                            .font(.monoBody(11, weight: .semibold))
                            .foregroundStyle(Color.wsText)
                            .tracking(1)
                            .padding(.bottom, 12)

                        vitalRow(icon: "heart.fill", color: .wsRed, label: "HEART RATE",
                                 value: "\(state.vitals.hr)", unit: "BPM")
                        vitalRow(icon: "lungs.fill", color: .wsGreen, label: "RESPIRATION",
                                 value: "\(state.vitals.resp)", unit: "RPM")
                        vitalRow(icon: "waveform", color: .wsAccent, label: "CONFIDENCE",
                                 value: "\(state.vitals.snr)", unit: "%")
                    }
                    .padding(14)
                    .background(Color.wsBG.opacity(0.88))
                    .cornerRadius(16)
                    .overlay(RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1))

                    // WiFi signal card
                    VStack(alignment: .leading, spacing: 8) {
                        Text("WIFI SIGNAL")
                            .font(.monoBody(11, weight: .semibold))
                            .foregroundStyle(Color.wsMuted)
                            .tracking(1)

                        signalRow("RSSI", value: "-41", unit: "dBm", color: .wsRed)
                        signalRow("Variance", value: "0.403", color: .wsGreen)
                        signalRow("Motion", value: "0.0311", color: .wsGreen)
                        signalRow("Persons", value: "1", color: .wsText)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("PRESENCE")
                                .font(.monoBody(10, weight: .semibold))
                                .foregroundStyle(Color.wsMuted)
                                .tracking(1)
                            Text("DETECTED")
                                .font(.monoBody(12, weight: .bold))
                                .foregroundStyle(Color.wsBG)
                                .tracking(1)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.wsGreen)
                                .cornerRadius(6)
                        }
                        .padding(.top, 4)
                    }
                    .padding(14)
                    .background(Color.wsBG.opacity(0.88))
                    .cornerRadius(16)
                    .overlay(RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1))
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 100)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                outerScale = 1.12
            }
            withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                innerScale = 1.8
            }
            withAnimation(.easeOut(duration: 0.8)) {
                personAppear = true
            }
        }
    }

    private func vitalRow(icon: String, color: Color, label: String, value: String, unit: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .imageScale(.small)
                .frame(width: 16)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.monoBody(9, weight: .semibold))
                    .foregroundStyle(Color.wsMuted)
                    .tracking(0.5)
                HStack(alignment: .lastTextBaseline, spacing: 3) {
                    Text(value)
                        .font(.monoBody(22, weight: .semibold))
                        .foregroundStyle(color)
                    Text(unit)
                        .font(.monoBody(9, weight: .semibold))
                        .foregroundStyle(color.opacity(0.7))
                }
            }
        }
        .padding(.vertical, 6)
    }

    private func signalRow(_ label: String, value: String, unit: String = "", color: Color = .wsText) -> some View {
        HStack(spacing: 0) {
            Text(label)
                .font(.monoBody(11))
                .foregroundStyle(Color.wsMuted)
                .frame(minWidth: 60, alignment: .leading)
            Text(value + (unit.isEmpty ? "" : " \(unit)"))
                .font(.monoBody(11, weight: .semibold))
                .foregroundStyle(color)
        }
    }
}

#Preview {
    ScanView().environmentObject(AppState())
}
