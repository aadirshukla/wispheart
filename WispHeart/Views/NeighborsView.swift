import SwiftUI

private struct Responder: Identifiable {
    let id = UUID()
    let name: String
    let distance: String
    let eta: String
    let status: String
    let color: Color
}

private let responders: [Responder] = [
    .init(name: "James Wu", distance: "0.3 mi", eta: "2 min", status: "RESPONDING", color: .wsGreen),
    .init(name: "Maria Santos", distance: "0.6 mi", eta: "4 min", status: "RESPONDING", color: .wsGreen),
    .init(name: "Dr. K. Patel", distance: "1.1 mi", eta: "8 min", status: "NOTIFIED", color: .wsAccent),
]

private let events = [
    ("16:23:01", "911 dispatched", Color.wsRed),
    ("16:23:04", "Alert email sent", Color.wsAccent),
    ("16:23:06", "James Wu responded", Color.wsGreen),
    ("16:23:09", "Maria Santos responded", Color.wsGreen),
    ("16:23:12", "Dr. Patel notified", Color.wsAccent),
]

struct NeighborsView: View {
    @EnvironmentObject var state: AppState
    @State private var mapPulse = false
    var isFromEmergency: Bool { state.screen == .neighbors }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {

                // Header
                HStack {
                    HStack(spacing: 8) {
                        Rectangle().fill(Color.wsAccent).frame(width: 11, height: 11)
                        Text("WISPHEART")
                            .font(.monoBody(12, weight: .semibold))
                            .foregroundStyle(Color.wsText)
                            .tracking(3)
                    }
                    Spacer()
                    if isFromEmergency {
                        Button { state.dismissEmergency() } label: {
                            Image(systemName: "xmark")
                                .foregroundStyle(Color.wsMuted)
                                .imageScale(.small)
                                .padding(8)
                                .background(Color.white.opacity(0.06))
                                .clipShape(Circle())
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                .padding(.bottom, 16)

                VStack(alignment: .leading, spacing: 0) {

                    if isFromEmergency {
                        // Dispatch confirmed
                        HStack(spacing: 8) {
                            BlinkDot(color: .wsAccent, label: "RESPONDERS NOTIFIED")
                        }
                        .padding(.vertical, 12)
                        .overlay(alignment: .bottom) { Color.wsLine.frame(height: 1) }

                        Text("Help is on the way")
                            .font(.system(size: 26, weight: .semibold))
                            .foregroundStyle(Color.wsText)
                            .padding(.top, 12)

                        Text("911 dispatched and trusted neighbors pinged. \(responders.filter { $0.status == "RESPONDING" }.count) are responding.")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.wsMuted)
                            .lineSpacing(4)
                            .padding(.top, 8)
                    } else {
                        Text("Neighbor Network")
                            .font(.system(size: 26, weight: .semibold))
                            .foregroundStyle(Color.wsText)

                        Text("Trusted contacts who receive alerts and can respond in emergencies.")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.wsMuted)
                            .lineSpacing(4)
                            .padding(.top, 8)
                    }

                    // Map placeholder
                    mapCard
                        .padding(.top, 24)

                    // 911 card
                    emergencyServicesCard
                        .padding(.top, 20)

                    // Responders
                    VStack(spacing: 12) {
                        ForEach(responders) { r in
                            responderCard(r)
                        }
                    }
                    .padding(.top, 20)

                    if isFromEmergency {
                        // Event log
                        VStack(alignment: .leading, spacing: 14) {
                            MonoLabel(text: "DISPATCH LOG")
                                .padding(.top, 24)
                            VStack(spacing: 8) {
                                ForEach(events, id: \.0) { ts, label, color in
                                    HStack(spacing: 12) {
                                        Text(ts)
                                            .font(.monoBody(11))
                                            .foregroundStyle(Color.wsDim)
                                        Text(label)
                                            .font(.monoBody(12))
                                            .foregroundStyle(color)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        Circle().fill(color).frame(width: 6, height: 6)
                                    }
                                }
                            }
                        }

                        // All-clear
                        Button {
                            state.dismissEmergency()
                        } label: {
                            Text("All clear — False alarm")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(Color.wsText)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 17)
                                .background(Color.white.opacity(0.08))
                                .cornerRadius(8)
                        }
                        .padding(.top, 28)
                    } else {
                        Button {
                            // Add contact
                        } label: {
                            Label("Add Trusted Contact", systemImage: "plus.circle")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(Color.wsAccent)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 17)
                                .background(Color.wsAccent.opacity(0.1))
                                .cornerRadius(8)
                        }
                        .padding(.top, 24)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 110)
            }
        }
        .background(Color.wsBG.ignoresSafeArea())
    }

    var mapCard: some View {
        ZStack {
            Color.wsCard
            // Pulse rings
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .stroke(Color.wsGreen.opacity(0.15 - Double(i) * 0.04), lineWidth: 1)
                    .frame(width: CGFloat(60 + i * 40), height: CGFloat(60 + i * 40))
                    .scaleEffect(mapPulse ? 1.15 : 1.0)
                    .animation(.easeInOut(duration: 2).repeatForever().delay(Double(i) * 0.4), value: mapPulse)
            }
            // Person dots
            Circle().fill(Color.wsGreen).frame(width: 10, height: 10)
                .offset(x: 30, y: 20)
            Circle().fill(Color.wsGreen).frame(width: 10, height: 10)
                .offset(x: -40, y: 30)
            // You dot
            ZStack {
                Circle().fill(Color.wsAccent.opacity(0.25)).frame(width: 20, height: 20)
                Circle().fill(Color.wsAccent).frame(width: 8, height: 8)
            }

            VStack {
                Spacer()
                HStack {
                    Text("LIVE · 0.3mi radius")
                        .font(.monoBody(10, weight: .semibold))
                        .foregroundStyle(Color.wsGreen)
                        .tracking(1)
                        .padding(8)
                    Spacer()
                }
            }
        }
        .frame(height: 160)
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12)
            .stroke(Color.wsLine, lineWidth: 1))
        .onAppear { mapPulse = true }
    }

    var emergencyServicesCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.wsRed.opacity(0.15))
                    .frame(width: 44, height: 44)
                Text("911")
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.wsRed)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text("Emergency services")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.wsText)
                Text(isFromEmergency ? "Ambulance · ETA 6 min" : "Auto-dispatched on cardiac alert")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.wsMuted)
            }
            Spacer()
            if isFromEmergency {
                Text("EN ROUTE")
                    .font(.monoBody(11, weight: .semibold))
                    .foregroundStyle(Color.wsRed)
                    .tracking(1)
            }
        }
        .padding(16)
        .background(Color.wsCard)
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12)
            .stroke(Color.wsRed.opacity(0.25), lineWidth: 1))
    }

    private func responderCard(_ r: Responder) -> some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(r.color.opacity(0.15))
                    .frame(width: 40, height: 40)
                Text(String(r.name.prefix(1)))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(r.color)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(r.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.wsText)
                Text("\(r.distance) · ETA \(r.eta)")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.wsMuted)
            }
            Spacer()
            Text(r.status)
                .font(.monoBody(10, weight: .semibold))
                .foregroundStyle(r.color)
                .tracking(1)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(r.color.opacity(0.12))
                .cornerRadius(4)
        }
        .padding(14)
        .background(Color.wsCard)
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12)
            .stroke(Color.wsLine, lineWidth: 1))
    }
}

#Preview {
    NeighborsView().environmentObject({
        let s = AppState(); s.screen = .neighbors; return s
    }())
}
