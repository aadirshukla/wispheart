import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var state: AppState
    @State private var showFloorPlan = false

    var isAlert: Bool { state.vitals.hrStatus == "CRITICAL" || state.vitals.hrStatus == "LOW" }

    var statusTitle: String {
        if isAlert { return "⚠ Alert detected" }
        return "All clear"
    }

    var statusSub: String {
        let name = state.profile.displayName
        let room = "Living room"
        let activity = "resting"
        return "\(name) · \(activity) · \(room)"
    }

    var statusBorderColor: Color { isAlert ? Color.wsRed.opacity(0.5) : Color.wsGreen.opacity(0.35) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {

                // Nav bar
                navBar

                // Alert banner
                if state.showBanner {
                    AlertBanner(title: state.bannerTitle, subtitle: state.bannerSub)
                        .padding(.horizontal, 12)
                        .padding(.top, 8)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                VStack(spacing: 0) {

                    // Status row
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(statusTitle)
                                .font(.system(size: 22, weight: .semibold))
                                .foregroundStyle(Color.wsText)
                            Text(statusSub)
                                .font(.system(size: 13))
                                .foregroundStyle(Color.wsMuted)
                        }
                        Spacer()
                        BlinkDot(color: .wsGreen, label: "LIVE")
                    }
                    .padding(.vertical, 16)
                    .overlay(alignment: .top) { Color(statusBorderColor).frame(height: 1) }
                    .overlay(alignment: .bottom) { Color.wsLine.frame(height: 1) }

                    // Heart rate
                    VStack(alignment: .leading, spacing: 0) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("HEART RATE")
                                    .font(.monoBody(11, weight: .semibold))
                                    .foregroundStyle(Color.wsMuted)
                                    .tracking(1.5)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("DERIVED · MCG")
                                    .font(.monoBody(11))
                                    .foregroundStyle(Color.wsDim)
                            }
                        }

                        HStack(alignment: .lastTextBaseline, spacing: 0) {
                            Text("\(state.vitals.hr)")
                                .font(.system(size: 52, weight: .semibold, design: .monospaced))
                                .foregroundStyle(state.vitals.hrColor)
                            Text(" bpm")
                                .font(.system(size: 15))
                                .foregroundStyle(Color.wsMuted)
                            Spacer()
                            Text(state.vitals.hrStatus)
                                .font(.monoBody(13))
                                .foregroundStyle(state.vitals.hrColor)
                        }
                        .padding(.top, 4)

                        ECGView(alertMode: isAlert)
                            .frame(height: 64)
                            .padding(.top, 12)
                            .padding(.bottom, 2)
                    }
                    .padding(.vertical, 20)
                    .overlay(alignment: .bottom) { Color.wsLine.frame(height: 1) }

                    // Stats grid
                    HStack(spacing: 0) {
                        VitalStatView(
                            label: "BREATHING",
                            value: "\(state.vitals.resp)",
                            unit: "/min"
                        )
                        .overlay(alignment: .trailing) { Color.wsLine.frame(width: 1) }

                        VitalStatView(
                            label: "SpO₂",
                            value: "\(state.vitals.spo2)",
                            unit: "%",
                            valueColor: state.vitals.spo2 < 92 ? .wsRed : .wsText
                        )
                        .overlay(alignment: .trailing) { Color.wsLine.frame(width: 1) }

                        VitalStatView(
                            label: "SNR",
                            value: "\(state.vitals.snr)",
                            unit: "%",
                            valueColor: .wsAccent
                        )
                    }
                    .overlay(alignment: .bottom) { Color.wsLine.frame(height: 1) }

                    // Movement
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            MonoLabel(text: "MOVEMENT · 1H")
                            Spacer()
                            Text("CALM")
                                .font(.monoBody(12))
                                .foregroundStyle(Color.wsGreen)
                        }
                        MovementBarsView(bars: state.vitals.movement)
                            .frame(height: 48)
                    }
                    .padding(.vertical, 20)
                    .overlay(alignment: .bottom) { Color.wsLine.frame(height: 1) }

                    // Live floor plan card
                    Button {
                        showFloorPlan.toggle()
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 8) {
                                    MonoLabel(text: "LIVE FLOOR PLAN")
                                    Spacer()
                                    BlinkDot(color: .wsGreen, label: "ACTIVE")
                                }
                                Text("1 person detected · Living room")
                                    .font(.system(size: 12))
                                    .foregroundStyle(Color.wsMuted)
                            }
                        }
                        .padding(14)
                        .background(Color.wsCard)
                        .cornerRadius(12)
                        .overlay(RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.wsGreen.opacity(0.3), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 20)
                    .overlay(alignment: .bottom) { Color.wsLine.frame(height: 1).padding(.top, 20) }

                    // Event stream
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            MonoLabel(text: "EVENT STREAM")
                            Spacer()
                            Text("vital_trend")
                                .font(.monoBody(12))
                                .foregroundStyle(Color.wsAccent)
                        }
                        VStack(spacing: 10) {
                            eventRow("0001", label: "normal_sinus", color: .wsGreen)
                            eventRow("0002", label: "breathing_regular", color: .wsGreen)
                            eventRow("0003", label: "movement_low", color: .wsBlue)
                            eventRow("0004", label: "spo2_nominal", color: .wsGreen)
                        }
                    }
                    .padding(.vertical, 20)

                    // Dev tools
                    VStack(spacing: 10) {
                        Button("SIMULATE CARDIAC EVENT") {
                            state.triggerEmergency(.cardiac)
                        }
                        .buttonStyle(OutlineButtonStyle(color: .wsAccent))

                        Button("SIMULATE OVERDOSE") {
                            state.triggerEmergency(.overdose)
                        }
                        .buttonStyle(OutlineButtonStyle(color: .wsMuted))

                        Button("RESET DEMO") { state.resetDemo() }
                            .font(.monoBody(12, weight: .semibold))
                            .foregroundStyle(Color.wsDim)
                            .tracking(1)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .overlay(RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.white.opacity(0.14), lineWidth: 1))
                    }
                    .padding(.top, 4)
                    .padding(.bottom, 110)
                }
                .padding(.horizontal, 24)
            }
        }
        .background(Color.wsBG.ignoresSafeArea())
    }

    var navBar: some View {
        HStack {
            HStack(spacing: 6) {
                Rectangle()
                    .fill(Color.wsAccent)
                    .frame(width: 11, height: 11)
                Text("WISPHEART")
                    .font(.monoBody(12, weight: .semibold))
                    .foregroundStyle(Color.wsText)
                    .tracking(3)
            }
            Spacer()
            Text(state.profile.initials.isEmpty ? "?" : state.profile.initials)
                .font(.monoBody(13, weight: .semibold))
                .foregroundStyle(Color(red: 189/255, green: 189/255, blue: 189/255))
                .frame(width: 34, height: 34)
                .background(Color.clear)
                .overlay(RoundedRectangle(cornerRadius: 7)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1))
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 14)
    }

    func eventRow(_ code: String, label: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Text(code)
                .font(.monoBody(12.5))
                .foregroundStyle(Color.wsDim)
            Text(label)
                .font(.monoBody(12.5))
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, alignment: .leading)
            Rectangle()
                .fill(color)
                .frame(width: 5, height: 5)
        }
    }
}

struct BlinkDot: View {
    var color: Color
    var label: String
    @State private var visible = true

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
                .opacity(visible ? 1 : 0.2)
                .onAppear {
                    withAnimation(.easeInOut(duration: 1).repeatForever()) {
                        visible = false
                    }
                }
            Text(label)
                .font(.monoBody(12, weight: .semibold))
                .foregroundStyle(color)
                .tracking(1)
        }
    }
}

struct AlertBanner: View {
    var title: String
    var subtitle: String

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.wsRed.opacity(0.16))
                    .frame(width: 38, height: 38)
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(Color.wsRed)
                    .imageScale(.medium)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundStyle(Color.wsText)
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.wsText.opacity(0.62))
            }
            Spacer()
        }
        .padding(12)
        .background(Color(red: 30/255, green: 14/255, blue: 14/255).opacity(0.92))
        .cornerRadius(20)
        .overlay(RoundedRectangle(cornerRadius: 20)
            .stroke(Color.wsRed.opacity(0.4), lineWidth: 1))
    }
}

#Preview {
    DashboardView().environmentObject(AppState())
}
