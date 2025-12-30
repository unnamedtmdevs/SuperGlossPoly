//
//  Language.swift
//  PolyGloss
//

import Foundation

struct Language: Identifiable, Codable, Equatable {
    let id: UUID
    let name: String
    let nativeName: String
    let code: String
    let flagEmoji: String
    let totalLessons: Int
    var completedLessons: Int
    var isSelected: Bool
    
    init(id: UUID = UUID(), name: String, nativeName: String, code: String, flagEmoji: String, totalLessons: Int, completedLessons: Int = 0, isSelected: Bool = false) {
        self.id = id
        self.name = name
        self.nativeName = nativeName
        self.code = code
        self.flagEmoji = flagEmoji
        self.totalLessons = totalLessons
        self.completedLessons = completedLessons
        self.isSelected = isSelected
    }
    
    var progress: Double {
        guard totalLessons > 0 else { return 0 }
        return Double(completedLessons) / Double(totalLessons)
    }
    
    static let availableLanguages: [Language] = [
        Language(name: "Spanish", nativeName: "Español", code: "es", flagEmoji: "🇪🇸", totalLessons: 50),
        Language(name: "French", nativeName: "Français", code: "fr", flagEmoji: "🇫🇷", totalLessons: 50),
        Language(name: "German", nativeName: "Deutsch", code: "de", flagEmoji: "🇩🇪", totalLessons: 50),
        Language(name: "Italian", nativeName: "Italiano", code: "it", flagEmoji: "🇮🇹", totalLessons: 50),
        Language(name: "Portuguese", nativeName: "Português", code: "pt", flagEmoji: "🇵🇹", totalLessons: 50),
        Language(name: "Japanese", nativeName: "日本語", code: "ja", flagEmoji: "🇯🇵", totalLessons: 60),
        Language(name: "Korean", nativeName: "한국어", code: "ko", flagEmoji: "🇰🇷", totalLessons: 60),
        Language(name: "Chinese", nativeName: "中文", code: "zh", flagEmoji: "🇨🇳", totalLessons: 60),
        Language(name: "Russian", nativeName: "Русский", code: "ru", flagEmoji: "🇷🇺", totalLessons: 55),
        Language(name: "Arabic", nativeName: "العربية", code: "ar", flagEmoji: "🇸🇦", totalLessons: 55)
    ]
}

