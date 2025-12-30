//
//  SessionViewModel.swift
//  PolyGloss
//

import Foundation
import SwiftUI

enum SessionType {
    case lesson(Lesson)
    case dailyChallenge(DailyChallenge)
}

class SessionViewModel: ObservableObject {
    @Published var currentQuestionIndex = 0
    @Published var selectedAnswer: String?
    @Published var userAnswer: String = ""
    @Published var isAnswerCorrect: Bool?
    @Published var showExplanation = false
    @Published var score = 0
    @Published var totalQuestions = 0
    @Published var sessionCompleted = false
    
    private var sessionType: SessionType
    private var questions: [Question] = []
    private var correctAnswers = 0
    
    var currentQuestion: Question? {
        guard currentQuestionIndex < questions.count else { return nil }
        return questions[currentQuestionIndex]
    }
    
    var progressPercentage: Double {
        guard totalQuestions > 0 else { return 0 }
        return Double(currentQuestionIndex) / Double(totalQuestions)
    }
    
    var canSubmitAnswer: Bool {
        guard let question = currentQuestion else { return false }
        
        switch question.type {
        case .fillInBlank, .translation:
            return !userAnswer.trimmingCharacters(in: .whitespaces).isEmpty
        case .multipleChoice, .matching, .listening:
            return selectedAnswer != nil
        }
    }
    
    init(lesson: Lesson) {
        self.sessionType = .lesson(lesson)
        self.questions = lesson.questions
        self.totalQuestions = questions.count
    }
    
    init(challenge: DailyChallenge) {
        self.sessionType = .dailyChallenge(challenge)
        self.questions = challenge.questions
        self.totalQuestions = questions.count
    }
    
    func submitAnswer() {
        guard let question = currentQuestion else { return }
        
        let userResponse: String
        
        switch question.type {
        case .fillInBlank, .translation:
            userResponse = userAnswer.trimmingCharacters(in: .whitespaces)
        case .multipleChoice, .matching, .listening:
            userResponse = selectedAnswer ?? ""
        }
        
        let isCorrect = userResponse.lowercased() == question.correctAnswer.lowercased()
        
        isAnswerCorrect = isCorrect
        showExplanation = true
        
        if isCorrect {
            correctAnswers += 1
            score += 10
        }
    }
    
    func nextQuestion() {
        if currentQuestionIndex < questions.count - 1 {
            currentQuestionIndex += 1
            resetQuestionState()
        } else {
            completeSession()
        }
    }
    
    private func resetQuestionState() {
        selectedAnswer = nil
        userAnswer = ""
        isAnswerCorrect = nil
        showExplanation = false
    }
    
    private func completeSession() {
        let finalScore = Double(correctAnswers) / Double(totalQuestions)
        
        switch sessionType {
        case .lesson(let lesson):
            UserProgressService.shared.completeLesson(lesson, score: finalScore)
        case .dailyChallenge(let challenge):
            UserProgressService.shared.completeDailyChallenge(challenge, score: finalScore)
        }
        
        sessionCompleted = true
    }
    
    func getScorePercentage() -> Double {
        guard totalQuestions > 0 else { return 0 }
        return Double(correctAnswers) / Double(totalQuestions)
    }
    
    func getScoreMessage() -> String {
        let percentage = getScorePercentage()
        
        switch percentage {
        case 0.9...1.0:
            return "Outstanding! 🌟"
        case 0.7..<0.9:
            return "Great Job! 🎉"
        case 0.5..<0.7:
            return "Good Effort! 👍"
        default:
            return "Keep Practicing! 💪"
        }
    }
}

