import SwiftUI
import Combine

enum AppScreen: Equatable {
    case welcome, profile, dashboard, emergency, neighbors, history, scan
}

enum AlertType { case cardiac, overdose }

enum TabItem: Int, CaseIterable {
    case home, history, network, scan, profile
    var label: String {
        switch self {
        case .home: "HOME"
        case .history: "HISTORY"
        case .network: "NET"
        case .scan: "SCAN"
        case .profile: "PROFILE"
        }
    }
}

class AppState: ObservableObject {
    @Published var screen: AppScreen = .welcome
    @Published var profile = UserProfile()
    @Published var vitals = VitalsData()
    @Published var tab: TabItem = .home
    @Published var alertType: AlertType = .cardiac
    @Published var countdown: Int = 60
    @Published var showBanner = false
    @Published var bannerTitle = ""
    @Published var bannerSub = ""
    @Published var emailSent = false
    @Published var intruderAlert = false

    private var countdownTimer: AnyCancellable?
    private var vitalsTimer: AnyCancellable?

    init() { startVitals() }

    func startVitals() {
        vitalsTimer = Timer.publish(every: 1.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.vitals.tick() }
    }

    func navigate(to s: AppScreen) {
        withAnimation(.easeInOut(duration: 0.25)) { screen = s }
    }

    func triggerEmergency(_ type: AlertType = .cardiac) {
        alertType = type
        showBanner = true
        if type == .cardiac {
            vitals.simulateCardiac()
            bannerTitle = "Cardiac Alert"
            bannerSub   = "Irregular rhythm detected"
        } else {
            vitals.simulateOverdose()
            bannerTitle = "Overdose Risk"
            bannerSub   = "Breathing suppression detected"
        }
        countdown = 60
        navigate(to: .emergency)
        startCountdown()
    }

    func startCountdown() {
        countdownTimer?.cancel()
        countdownTimer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                if self.countdown <= 1 {
                    self.countdownTimer?.cancel()
                    self.emailSent = true
                    self.navigate(to: .neighbors)
                } else {
                    self.countdown -= 1
                }
            }
    }

    func dismissEmergency() {
        countdownTimer?.cancel()
        showBanner = false
        emailSent = false
        intruderAlert = false
        countdown = 60
        vitals.reset()
        navigate(to: .dashboard)
    }

    func resetDemo() {
        dismissEmergency()
        withAnimation { screen = .welcome }
    }
}
