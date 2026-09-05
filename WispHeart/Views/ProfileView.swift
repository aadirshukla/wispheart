import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var state: AppState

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
                    Text("PROFILE")
                        .font(.monoBody(11, weight: .semibold))
                        .foregroundStyle(Color.wsMuted)
                        .tracking(2)
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                .padding(.bottom, 24)

                // Avatar
                HStack(spacing: 18) {
                    ZStack {
                        Circle()
                            .fill(Color.wsAccent.opacity(0.15))
                            .frame(width: 72, height: 72)
                            .overlay(Circle().stroke(Color.wsAccent.opacity(0.4), lineWidth: 1.5))
                        Text(state.profile.initials.isEmpty ? "?" : state.profile.initials)
                            .font(.system(size: 26, weight: .semibold, design: .monospaced))
                            .foregroundStyle(Color.wsAccent)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(state.profile.displayName)
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(Color.wsText)
                        Text("Age \(state.profile.displayAge)")
                            .font(.monoBody(14))
                            .foregroundStyle(Color.wsMuted)
                        if state.profile.hasHeartHistory || state.profile.hasStrokeHistory {
                            HStack(spacing: 8) {
                                if state.profile.hasHeartHistory {
                                    chipBadge("Heart", color: .wsRed)
                                }
                                if state.profile.hasStrokeHistory {
                                    chipBadge("Stroke", color: .wsBlue)
                                }
                            }
                            .padding(.top, 4)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 30)

                // Details
                profileRow("FULL NAME", value: state.profile.name.isEmpty ? "—" : state.profile.name)
                profileRow("DATE OF BIRTH", value: state.profile.dob.isEmpty ? "—" : state.profile.dob)
                profileRow("AGE", value: state.profile.age.isEmpty ? "—" : state.profile.age)

                // Medical
                VStack(alignment: .leading, spacing: 12) {
                    MonoLabel(text: "MEDICAL HISTORY")
                        .padding(.horizontal, 24)
                        .padding(.top, 24)
                        .padding(.bottom, 4)

                    HStack(spacing: 10) {
                        chipBadge("Heart condition", color: state.profile.hasHeartHistory ? .wsRed : .wsDim)
                        chipBadge("Prior stroke", color: state.profile.hasStrokeHistory ? .wsBlue : .wsDim)
                    }
                    .padding(.horizontal, 24)
                }
                .padding(.bottom, 30)
                .overlay(alignment: .bottom) { Color.wsLine.frame(height: 1) }

                // Sensor info
                VStack(alignment: .leading, spacing: 0) {
                    MonoLabel(text: "SENSOR")
                        .padding(.horizontal, 24)
                        .padding(.top, 24)
                        .padding(.bottom, 12)
                    profileRow("TECHNOLOGY", value: "WiFi CSI · NV magnetometer")
                    profileRow("STATUS", value: "Connected · Live", valueColor: .wsGreen)
                    profileRow("ALGORITHM", value: "vital_trend v2.3")
                    profileRow("INTEGRITY", value: "SHA-256 verified", valueColor: .wsAccent)
                }
                .padding(.bottom, 30)

                // Edit
                Button {
                    state.navigate(to: .profile)
                } label: {
                    Text("Edit Profile")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.wsAccent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(Color.wsAccent.opacity(0.1))
                        .cornerRadius(8)
                }
                .padding(.horizontal, 24)

                Button {
                    state.resetDemo()
                } label: {
                    Text("Reset & Start Over")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.wsDim)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 110)
            }
        }
        .background(Color.wsBG.ignoresSafeArea())
    }

    private func profileRow(_ label: String, value: String, valueColor: Color = .wsText) -> some View {
        HStack {
            Text(label)
                .font(.monoBody(12, weight: .semibold))
                .foregroundStyle(Color.wsMuted)
                .tracking(0.5)
            Spacer()
            Text(value)
                .font(.system(size: 14))
                .foregroundStyle(valueColor)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 14)
        .overlay(alignment: .bottom) { Color.wsLine.frame(height: 1).padding(.leading, 24) }
    }

    private func chipBadge(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color.opacity(0.12))
            .cornerRadius(20)
            .overlay(RoundedRectangle(cornerRadius: 20)
                .stroke(color.opacity(0.4), lineWidth: 1))
    }
}

#Preview {
    ProfileView().environmentObject({
        let s = AppState()
        s.profile.name = "Eleanor Hart"
        s.profile.age = "74"
        s.profile.dob = "14/03/1951"
        s.profile.hasHeartHistory = true
        return s
    }())
}
