//
//  LanguageViewModel.swift
//  PolyGloss
//

import Foundation
import SwiftUI

class LanguageViewModel: ObservableObject {
    @Published var availableLanguages: [Language] = []
    @Published var selectedLanguage: Language?
    @Published var lessons: [Lesson] = []
    @Published var isLoading = false
    
    private let dataService = DataService.shared
    private let progressService = UserProgressService.shared
    
    init() {
        loadLanguages()
    }
    
    func loadLanguages() {
        availableLanguages = Language.availableLanguages
        updateLanguagesWithProgress()
    }
    
    func updateLanguagesWithProgress() {
        for i in 0..<availableLanguages.count {
            let language = availableLanguages[i]
            if let savedLanguage = progressService.selectedLanguages.first(where: { $0.id == language.id }) {
                availableLanguages[i] = savedLanguage
            }
        }
    }
    
    func selectLanguage(_ language: Language) {
        selectedLanguage = language
        loadLessons(for: language.code)
    }
    
    func loadLessons(for languageCode: String) {
        isLoading = true
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let allLessons = self?.dataService.getLessonsForLanguage(languageCode) ?? []
            
            DispatchQueue.main.async {
                self?.lessons = allLessons
                self?.updateLessonsWithProgress()
                self?.isLoading = false
            }
        }
    }
    
    func updateLessonsWithProgress() {
        for i in 0..<lessons.count {
            let lesson = lessons[i]
            if let savedLesson = progressService.completedLessons[lesson.id] {
                lessons[i] = savedLesson
            }
        }
    }
    
    func getLessonsForLevel(_ level: Int) -> [Lesson] {
        return lessons.filter { $0.level == level }
    }
    
    func getProgressPercentage(for language: Language) -> Double {
        return language.progress
    }
    
    func addLanguageToLearning(_ language: Language) {
        progressService.selectLanguage(language)
        updateLanguagesWithProgress()
    }
    
    func removeLanguageFromLearning(_ language: Language) {
        progressService.deselectLanguage(language)
        updateLanguagesWithProgress()
    }
}

