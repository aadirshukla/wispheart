import SwiftUI

struct EmergencyView: View {
    @EnvironmentObject var state: AppState

    var isCardiac: Bool { state.alertType == .cardiac }
    var alertColor: Color { isCardiac ? .wsRed : Color(red: 245/255, green: 158/255, blue: 11/255) }
    var alertLabel: String { isCardiac ? "CARDIAC ALERT" : "OVERDOSE RISK" }
    var alertDesc: String {
        isCardiac
            ? "Irregular cardiac rhythm detected. Auto-dispatch activating."
            : "Breathing suppression detected. Auto-dispatch activating."
    }

    var progress: CGFloat { CGFloat(60 - state.countdown) / 60.0 }

    var body: some View {
        ZStack {
            Color.wsBG.ignoresSafeArea()

            VStack(spacing: 0) {

                // Alert header bar
                HStack {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(alertColor)
                            .frame(width: 9, height: 9)
                        Text(alertLabel)
                            .font(.monoBody(13, weight: .semibold))
                            .foregroundStyle(alertColor)
                            .tracking(1.5)
                    }
                    Spacer()
                    Text(state.profile.displayName.uppercased())
                        .font(.monoBody(12, weight: .semibold))
                        .foregroundStyle(Color.wsMuted)
                        .tracking(1)
                }
                .padding(.horizontal, 24)
                .padding(.top, 56)
                .padding(.bottom, 20)
                .background(alertColor.opacity(0.10))
                .overlay(alignment: .bottom) { Color.wsLine.frame(height: 1) }

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {

                        // Countdown ring
                        ZStack {
                            Circle()
                                .stroke(alertColor.opacity(0.15), lineWidth: 8)
                            Circle()
                                .trim(from: 0, to: progress)
                                .stroke(alertColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                                .animation(.linear(duration: 1), value: progress)

                            VStack(spacing: 4) {
                                Text("\(state.countdown)")
                                    .font(.system(size: 48, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(alertColor)
                                Text("seconds")
                                    .font(.monoBody(12))
                                    .foregroundStyle(Color.wsMuted)
                                    .tracking(1)
                            }
                        }
                        .frame(width: 180, height: 180)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 36)

                        // Alert description
                        Text(alertDesc)
                            .font(.system(size: 15))
                            .foregroundStyle(Color.wsMuted)
                            .lineSpacing(5)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 20)

                        // ECG (alert mode)
                        ECGView(color: alertColor, lineWidth: 2, alertMode: true)
                            .frame(height: 64)
                            .padding(.top, 30)
                            .overlay(alignment: .top) { Color.wsLine.frame(height: 1) }
                            .overlay(alignment: .bottom) { Color.wsLine.frame(height: 1) }

                        // Vitals during emergency
                        HStack(spacing: 0) {
                            emergencyVital("HEART RATE", value: "\(state.vitals.hr)", unit: "bpm",
                                          valueColor: alertColor)
                            Color.wsLine.frame(width: 1)
                            emergencyVital("BREATHING", value: "\(state.vitals.resp)", unit: "/min",
                                          valueColor: alertColor)
                            Color.wsLine.frame(width: 1)
                            emergencyVital("SpO₂", value: "\(state.vitals.spo2)", unit: "%",
                                          valueColor: state.vitals.spo2 < 90 ? .wsRed : .wsText)
                        }
                        .padding(.top, 20)
                        .overlay(alignment: .top) { Color.clear.frame(height: 1) }

                        Divider().overlay(Color.wsLine)
                            .padding(.top, 0)

                        // Auto-dispatch info
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 8) {
                                Image(systemName: "phone.fill")
                                    .foregroundStyle(alertColor)
                                    .imageScale(.small)
                                Text("AUTO-DISPATCH IN \(state.countdown)s")
                                    .font(.monoBody(12, weight: .semibold))
                                    .foregroundStyle(alertColor)
                                    .tracking(1)
                            }
                            Text("Emergency services and trusted contacts will be notified automatically unless you cancel.")
                                .font(.system(size: 13))
                                .foregroundStyle(Color.wsMuted)
                                .lineSpacing(4)
                        }
                        .padding(.top, 24)

                        // Cancel button
                        Button {
                            state.dismissEmergency()
                        } label: {
                            Text("Cancel — I'm OK")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(Color.wsText)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 17)
                                .background(Color.white.opacity(0.08))
                                .cornerRadius(8)
                        }
                        .padding(.top, 24)

                        Button("DISPATCH NOW") {
                            state.countdown = 1
                        }
                        .buttonStyle(OutlineButtonStyle(color: alertColor))
                        .padding(.top, 12)
                        .padding(.bottom, 60)
                    }
                    .padding(.horizontal, 24)
                }
            }
        }
    }

    private func emergencyVital(_ label: String, value: String, unit: String, valueColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.monoBody(10, weight: .semibold))
                .foregroundStyle(Color.wsMuted)
                .tracking(1)
            HStack(alignment: .lastTextBaseline, spacing: 3) {
                Text(value)
                    .font(.monoBody(24, weight: .semibold))
                    .foregroundStyle(valueColor)
                Text(unit)
                    .font(.system(size: 11))
                    .foregroundStyle(Color.wsMuted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
    }
}

#Preview {
    EmergencyView().environmentObject({
        let s = AppState(); s.screen = .emergency; s.countdown = 32
        return s
    }())
}
