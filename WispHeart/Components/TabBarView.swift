import SwiftUI

struct TabBarView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        HStack(spacing: 0) {
            ForEach(TabItem.allCases, id: \.rawValue) { item in
                Button {
                    state.tab = item
                    if state.screen != .dashboard &&
                       state.screen != .history &&
                       state.screen != .scan {
                        state.navigate(to: .dashboard)
                    }
                } label: {
                    VStack(spacing: 5) {
                        tabIcon(for: item)
                            .frame(width: 22, height: 22)
                        Text(item.label)
                            .font(.monoBody(9, weight: .semibold))
                            .tracking(0.5)
                    }
                    .foregroundStyle(state.tab == item ? Color.wsAccent : Color.wsMuted)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                    .padding(.bottom, 24)
                }
            }
        }
        .background(Color.wsBG.ignoresSafeArea())
        .overlay(alignment: .top) {
            Color.wsLine.frame(height: 1)
        }
    }

    @ViewBuilder
    func tabIcon(for item: TabItem) -> some View {
        switch item {
        case .home:
            Image(systemName: "house")
                .imageScale(.medium)
        case .history:
            Image(systemName: "clock.arrow.circlepath")
                .imageScale(.medium)
        case .network:
            Image(systemName: "person.2")
                .imageScale(.medium)
        case .scan:
            Image(systemName: "dot.radiowaves.right")
                .imageScale(.medium)
        case .profile:
            Image(systemName: "person.circle")
                .imageScale(.medium)
        }
    }
}

#Preview {
    TabBarView().environmentObject(AppState())
        .background(Color.wsBG)
}
