import SwiftUI

private struct HistoryEvent: Identifiable {
    let id = UUID()
    let time: String
    let title: String
    let detail: String
    let icon: String
    let color: Color
}

private let historyEvents: [HistoryEvent] = [
    .init(time: "Today 03:12", title: "Cardiac alert", detail: "HR dropped to 42 bpm · Auto-dispatch activated", icon: "heart.fill", color: .wsRed),
    .init(time: "Today 09:41", title: "Normal sinus", detail: "HR 68 bpm · SpO₂ 98%", icon: "checkmark.circle.fill", color: .wsGreen),
    .init(time: "Yesterday 22:18", title: "Movement spike", detail: "High movement detected · 8 min duration", icon: "waveform.path", color: .wsAccent),
    .init(time: "Jun 12 14:05", title: "Breathing low", detail: "Resp 7 /min · 45 sec · Self-resolved", icon: "lungs.fill", color: .wsBlue),
    .init(time: "Jun 11 08:30", title: "Normal activity", detail: "All vitals nominal", icon: "checkmark.circle.fill", color: .wsGreen),
]

private let weeklyHR: [Int] = [67, 71, 69, 74, 42, 68, 70]
private let weekDays: [String] = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

struct HistoryView: View {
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
                    Text("HISTORY")
                        .font(.monoBody(11, weight: .semibold))
                        .foregroundStyle(Color.wsMuted)
                        .tracking(2)
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                .padding(.bottom, 20)

                VStack(alignment: .leading, spacing: 0) {

                    // 7-day trend
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            MonoLabel(text: "7-DAY HEART RATE TREND")
                            Spacer()
                            Text("bpm")
                                .font(.monoBody(11))
                                .foregroundStyle(Color.wsDim)
                        }

                        // Bar chart
                        HStack(alignment: .bottom, spacing: 6) {
                            ForEach(Array(zip(weekDays, weeklyHR)), id: \.0) { day, hr in
                                VStack(spacing: 6) {
                                    Text("\(hr)")
                                        .font(.monoBody(10))
                                        .foregroundStyle(hr < 50 ? Color.wsRed : Color.wsMuted)
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(hr < 50 ? Color.wsRed : Color.wsAccent.opacity(0.7))
                                        .frame(height: CGFloat(hr - 30) * 1.5)
                                        .frame(maxWidth: .infinity)
                                    Text(day)
                                        .font(.monoBody(10))
                                        .foregroundStyle(Color.wsDim)
                                }
                            }
                        }
                        .frame(height: 120)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)
                    .overlay(alignment: .bottom) { Color.wsLine.frame(height: 1) }

                    // Stats summary
                    HStack(spacing: 0) {
                        summaryCell("AVG HR", value: "67", unit: "bpm")
                        Color.wsLine.frame(width: 1)
                        summaryCell("EVENTS", value: "5", unit: "7d")
                        Color.wsLine.frame(width: 1)
                        summaryCell("ALERTS", value: "1", unit: "cardiac", valueColor: .wsRed)
                    }
                    .overlay(alignment: .bottom) { Color.wsLine.frame(height: 1) }

                    // Event timeline
                    VStack(alignment: .leading, spacing: 0) {
                        MonoLabel(text: "EVENT TIMELINE")
                            .padding(.horizontal, 24)
                            .padding(.vertical, 20)

                        ForEach(historyEvents) { event in
                            eventRow(event)
                            Color.wsLine.frame(height: 1)
                                .padding(.leading, 24)
                        }
                    }
                }

                Spacer().frame(height: 110)
            }
        }
        .background(Color.wsBG.ignoresSafeArea())
    }

    private func summaryCell(_ label: String, value: String, unit: String, valueColor: Color = .wsText) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            MonoLabel(text: label)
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

    private func eventRow(_ event: HistoryEvent) -> some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle()
                    .fill(event.color.opacity(0.15))
                    .frame(width: 36, height: 36)
                Image(systemName: event.icon)
                    .foregroundStyle(event.color)
                    .imageScale(.small)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(event.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.wsText)
                    Spacer()
                    Text(event.time)
                        .font(.monoBody(10))
                        .foregroundStyle(Color.wsDim)
                }
                Text(event.detail)
                    .font(.system(size: 12.5))
                    .foregroundStyle(Color.wsMuted)
                    .lineSpacing(3)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
    }
}

#Preview {
    HistoryView().environmentObject(AppState())
}
