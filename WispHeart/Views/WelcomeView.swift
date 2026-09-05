import SwiftUI

struct WelcomeView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {

                // Logo row
                HStack(spacing: 8) {
                    Rectangle()
                        .fill(Color.wsAccent)
                        .frame(width: 13, height: 13)
                    Text("WISPHEART")
                        .font(.monoBody(12, weight: .semibold))
                        .foregroundStyle(Color.wsText)
                        .tracking(3)
                }
                .padding(.top, 40)

                // Tagline
                Text("Your heartbeat,\nread from the room.")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(Color.wsText)
                    .lineSpacing(4)
                    .padding(.top, 20)

                // Description
                Group {
                    Text("Wispheart runs the ")
                    + Text("vital_trend")
                        .font(.monoBody(15))
                        .foregroundColor(.wsAccent)
                    + Text(" edge app on the live sensor stream — heart rate and breathing, derived from the room's wireless signature.")
                }
                .font(.system(size: 15))
                .foregroundStyle(Color.wsMuted)
                .lineSpacing(5)
                .padding(.top, 16)

                // ECG Canvas
                ECGView(color: .wsAccent, lineWidth: 1.5)
                    .frame(height: 72)
                    .padding(.top, 30)
                    .overlay(alignment: .top)  { Color.wsLine.frame(height: 1) }
                    .overlay(alignment: .bottom) { Color.wsLine.frame(height: 1) }

                // Stats table
                VStack(spacing: 0) {
                    statRow("SENSOR", value: "NV magnetometer")
                    statRow("STREAM", value: "44 MagFrames", valueColor: .wsText)
                    statRow("WITNESS", value: "SHA-256 verified", valueColor: .wsAccent, last: true)
                }
                .font(.monoBody(13))
                .padding(.top, 30)

                // CTA
                Button {
                    state.navigate(to: .profile)
                } label: {
                    Text("Get started")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color(red: 26/255, green: 15/255, blue: 0))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 17)
                        .background(Color.wsAccent)
                        .cornerRadius(8)
                }
                .padding(.top, 30)

                // Demo controls
                VStack(spacing: 10) {
                    Button("INJECT CARDIAC EVENT") {
                        state.navigate(to: .dashboard)
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            state.triggerEmergency(.cardiac)
                        }
                    }
                    .buttonStyle(OutlineButtonStyle(color: .wsAccent))

                    Button("INJECT OVERDOSE EVENT") {
                        state.navigate(to: .dashboard)
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            state.triggerEmergency(.overdose)
                        }
                    }
                    .buttonStyle(OutlineButtonStyle(color: .wsMuted))
                }
                .padding(.top, 12)

                Text("DEMO · sensor stream simulated")
                    .font(.monoBody(11))
                    .foregroundStyle(Color.wsDim)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                    .padding(.bottom, 40)
            }
            .padding(.horizontal, 24)
        }
        .background(Color.wsBG.ignoresSafeArea())
    }

    private func statRow(_ key: String, value: String, valueColor: Color = .wsText, last: Bool = false) -> some View {
        HStack {
            Text(key)
                .foregroundStyle(Color.wsMuted)
                .tracking(0.5)
            Spacer()
            Text(value)
                .foregroundStyle(valueColor)
        }
        .padding(.vertical, 13)
        .overlay(alignment: .bottom) {
            if !last { Color.wsLine.frame(height: 1) }
        }
    }
}

struct OutlineButtonStyle: ButtonStyle {
    var color: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.monoBody(13, weight: .semibold))
            .foregroundStyle(color)
            .tracking(1)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(Color.clear)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(color.opacity(0.35), lineWidth: 1)
            )
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

#Preview {
    WelcomeView().environmentObject(AppState())
}
