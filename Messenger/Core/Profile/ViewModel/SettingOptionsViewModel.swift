import SwiftUI

enum SettingOptionsViewModel: Int, CaseIterable, Identifiable {
    case darkMode
    
    var title: String {
        switch self {
        case .darkMode: return "Темний режим"
        }
    }
    
    var imageName: String {
        switch self {
        case .darkMode: return "moon.circle.fill"
        }
    }
    
    var imageBackgroundColor: Color {
        switch self {
        case .darkMode: return .black
        }
    }
    
    var id: Int { return self.rawValue }
}
