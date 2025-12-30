//
//  OnboardingViewModel.swift
//  PolyGloss
//

import Foundation
import SwiftUI

enum OnboardingStep: Int {
    case welcome = 0
    case languageSelection = 1
    case goals = 2
    case complete = 3
}

enum LearningGoal: String, CaseIterable, Codable {
    case travel = "Travel & Tourism"
    case career = "Career & Business"
    case education = "Education"
    case personal = "Personal Interest"
    case culture = "Culture & Entertainment"
    
    var icon: String {
        switch self {
        case .travel: return "airplane"
        case .career: return "briefcase.fill"
        case .education: return "book.fill"
        case .personal: return "heart.fill"
        case .culture: return "theatermasks.fill"
        }
    }
}

class OnboardingViewModel: ObservableObject {
    @Published var currentStep: OnboardingStep = .welcome
    @Published var selectedLanguages: [Language] = []
    @Published var selectedGoal: LearningGoal?
    @Published var dailyGoalMinutes: Int = 10
    
    let availableLanguages = Language.availableLanguages
    let dailyGoalOptions = [5, 10, 15, 20, 30]
    
    var canProceed: Bool {
        switch currentStep {
        case .welcome:
            return true
        case .languageSelection:
            return !selectedLanguages.isEmpty
        case .goals:
            return selectedGoal != nil
        case .complete:
            return true
        }
    }
    
    func nextStep() {
        guard canProceed else { return }
        
        if let nextValue = OnboardingStep(rawValue: currentStep.rawValue + 1) {
            withAnimation {
                currentStep = nextValue
            }
        }
    }
    
    func previousStep() {
        if let previousValue = OnboardingStep(rawValue: currentStep.rawValue - 1) {
            withAnimation {
                currentStep = previousValue
            }
        }
    }
    
    func toggleLanguageSelection(_ language: Language) {
        if let index = selectedLanguages.firstIndex(where: { $0.id == language.id }) {
            selectedLanguages.remove(at: index)
        } else {
            selectedLanguages.append(language)
        }
    }
    
    func isLanguageSelected(_ language: Language) -> Bool {
        selectedLanguages.contains(where: { $0.id == language.id })
    }
    
    func completeOnboarding() {
        // Save selected languages to UserProgressService
        for language in selectedLanguages {
            UserProgressService.shared.selectLanguage(language)
        }
    }
}

