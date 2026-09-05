import Foundation

class UserProfile: ObservableObject {
    @Published var name: String = ""
    @Published var age: String = ""
    @Published var dob: String = ""
    @Published var hasHeartHistory: Bool = false
    @Published var hasStrokeHistory: Bool = false

    var initials: String {
        let parts = name.split(separator: " ")
        let f = parts.first?.first.map(String.init) ?? "?"
        let l = parts.dropFirst().first?.first.map(String.init) ?? ""
        return (f + l).uppercased()
    }

    var displayName: String { name.isEmpty ? "User" : name }
    var displayAge: String { age.isEmpty ? "—" : age }
}
