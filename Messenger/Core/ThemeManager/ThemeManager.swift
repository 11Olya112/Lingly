import SwiftUI

class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    
    @Published var colorScheme: ColorScheme? = nil {
        didSet {
            saveThemeToDefaults()
        }
    }
    
    private let themeKey = "selectedTheme"

    private init() {
        loadThemeFromDefaults()
    }
    
    func toggleTheme() {
        switch colorScheme {
        case .light:
            colorScheme = .dark
        case .dark:
            colorScheme = .light
        case .none:
            colorScheme = .dark
        @unknown default:
            colorScheme = .light
        }
    }
    
    func setTheme(_ theme: ColorScheme?) {
        colorScheme = theme
    }
    
    private func saveThemeToDefaults() {
        guard let colorScheme = colorScheme else {
            UserDefaults.standard.removeObject(forKey: themeKey)
            return
        }
        
        let value = (colorScheme == .light) ? "light" : "dark"
        UserDefaults.standard.set(value, forKey: themeKey)
    }
    
    private func loadThemeFromDefaults() {
        guard let value = UserDefaults.standard.string(forKey: themeKey) else { return }
        
        if value == "light" {
            colorScheme = .light
        } else if value == "dark" {
            colorScheme = .dark
        }
    }
}
