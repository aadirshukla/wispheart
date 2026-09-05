import SwiftUI

struct ContentView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        ZStack {
            Color.wsBG.ignoresSafeArea()

            switch state.screen {
            case .welcome:
                WelcomeView()
                    .transition(.opacity)
            case .profile:
                ProfileSetupView()
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing),
                        removal: .move(edge: .leading)))
            case .dashboard:
                MainTabView()
                    .transition(.opacity)
            case .emergency:
                EmergencyView()
                    .transition(.opacity)
            case .neighbors:
                NeighborsView()
                    .transition(.opacity)
            case .history:
                MainTabView()
                    .transition(.opacity)
            case .scan:
                MainTabView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: state.screen)
    }
}

struct MainTabView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch state.tab {
                case .home:    DashboardView()
                case .history: HistoryView()
                case .network: NeighborsView()
                case .scan:    ScanView()
                case .profile: ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            TabBarView()
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

#Preview {
    ContentView().environmentObject(AppState())
}
