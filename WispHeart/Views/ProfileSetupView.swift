import SwiftUI

struct ProfileSetupView: View {
    @EnvironmentObject var state: AppState
    @FocusState private var focused: Field?

    enum Field: Hashable { case name, age, dob }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {

                // Back button
                Button {
                    state.navigate(to: .welcome)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "chevron.left")
                            .imageScale(.small)
                        Text("Back")
                    }
                    .font(.system(size: 14))
                    .foregroundStyle(Color.wsMuted)
                }
                .padding(.top, 20)

                // Step label
                Text("STEP 1 / 1")
                    .font(.monoBody(12, weight: .semibold))
                    .foregroundStyle(Color.wsAccent)
                    .tracking(2)
                    .padding(.top, 20)

                Text("Who are we caring for?")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(Color.wsText)
                    .padding(.top, 10)

                Text("We tune detection to their baseline and history.")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.wsMuted)
                    .lineSpacing(4)
                    .padding(.top, 8)

                // Form
                VStack(spacing: 22) {
                    formField("FULL NAME", placeholder: "Eleanor Hart",
                              text: $state.profile.name, field: .name)

                    HStack(spacing: 16) {
                        formField("AGE", placeholder: "74",
                                  text: $state.profile.age, field: .age,
                                  keyboard: .numberPad)
                        formField("DATE OF BIRTH", placeholder: "14 / 03 / 1951",
                                  text: $state.profile.dob, field: .dob)
                    }

                    // Medical history chips
                    VStack(alignment: .leading, spacing: 10) {
                        Text("MEDICAL HISTORY")
                            .font(.monoBody(12, weight: .semibold))
                            .foregroundStyle(Color.wsMuted)
                            .tracking(1)

                        HStack(spacing: 10) {
                            ChipToggle(title: "Heart condition", isOn: $state.profile.hasHeartHistory)
                            ChipToggle(title: "Prior stroke", isOn: $state.profile.hasStrokeHistory)
                        }
                    }
                }
                .padding(.top, 28)

                Button {
                    state.navigate(to: .dashboard)
                } label: {
                    Text("Continue")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color(red: 26/255, green: 15/255, blue: 0))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 17)
                        .background(Color.wsAccent)
                        .cornerRadius(8)
                }
                .padding(.top, 36)
                .padding(.bottom, 50)
            }
            .padding(.horizontal, 24)
        }
        .background(Color.wsBG.ignoresSafeArea())
        .focused($focused, equals: nil)
        .onTapGesture { focused = nil }
    }

    @ViewBuilder
    func formField(_ label: String,
                   placeholder: String,
                   text: Binding<String>,
                   field: Field,
                   keyboard: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(label)
                .font(.monoBody(12, weight: .semibold))
                .foregroundStyle(Color.wsMuted)
                .tracking(1)

            TextField(placeholder, text: text)
                .keyboardType(keyboard)
                .font(.system(size: 17))
                .foregroundStyle(Color.wsAccent)
                .focused($focused, equals: field)
                .tint(.wsAccent)

            Color.wsLine
                .frame(height: 1)
                .overlay(alignment: .center) {
                    if focused == field {
                        Color.wsAccent.frame(height: 1)
                    }
                }
        }
    }
}

struct ChipToggle: View {
    var title: String
    @Binding var isOn: Bool

    var body: some View {
        Button { isOn.toggle() } label: {
            HStack(spacing: 6) {
                Circle()
                    .fill(isOn ? Color.wsAccent : Color.clear)
                    .overlay(Circle().stroke(isOn ? Color.wsAccent : Color.wsMuted, lineWidth: 1.5))
                    .frame(width: 14, height: 14)
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(isOn ? Color.wsText : Color.wsMuted)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(isOn ? Color.wsAccent.opacity(0.12) : Color.wsCard)
            .cornerRadius(20)
            .overlay(RoundedRectangle(cornerRadius: 20)
                .stroke(isOn ? Color.wsAccent.opacity(0.5) : Color.wsLine, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ProfileSetupView().environmentObject(AppState())
}
