//
//  Lesson.swift
//  PolyGloss
//

import Foundation

enum LessonType: String, Codable {
    case vocabulary
    case grammar
    case conversation
    case pronunciation
    case writing
}

enum QuestionType: String, Codable {
    case multipleChoice
    case translation
    case fillInBlank
    case matching
    case listening
}

struct Lesson: Identifiable, Codable {
    let id: UUID
    let languageCode: String
    let title: String
    let description: String
    let type: LessonType
    let level: Int
    let questions: [Question]
    var isCompleted: Bool
    var score: Double?
    
    init(id: UUID = UUID(), languageCode: String, title: String, description: String, type: LessonType, level: Int, questions: [Question], isCompleted: Bool = false, score: Double? = nil) {
        self.id = id
        self.languageCode = languageCode
        self.title = title
        self.description = description
        self.type = type
        self.level = level
        self.questions = questions
        self.isCompleted = isCompleted
        self.score = score
    }
}

struct Question: Identifiable, Codable {
    let id: UUID
    let type: QuestionType
    let prompt: String
    let options: [String]
    let correctAnswer: String
    let explanation: String
    let audioURL: String?
    
    init(id: UUID = UUID(), type: QuestionType, prompt: String, options: [String], correctAnswer: String, explanation: String, audioURL: String? = nil) {
        self.id = id
        self.type = type
        self.prompt = prompt
        self.options = options
        self.correctAnswer = correctAnswer
        self.explanation = explanation
        self.audioURL = audioURL
    }
}

struct DailyChallenge: Identifiable, Codable {
    let id: UUID
    let date: Date
    let languageCode: String
    let title: String
    let questions: [Question]
    var isCompleted: Bool
    var score: Double?
    
    init(id: UUID = UUID(), date: Date = Date(), languageCode: String, title: String, questions: [Question], isCompleted: Bool = false, score: Double? = nil) {
        self.id = id
        self.date = date
        self.languageCode = languageCode
        self.title = title
        self.questions = questions
        self.isCompleted = isCompleted
        self.score = score
    }
}

struct Achievement: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let icon: String
    let requirement: Int
    var currentProgress: Int
    var isUnlocked: Bool
    
    init(id: UUID = UUID(), title: String, description: String, icon: String, requirement: Int, currentProgress: Int = 0, isUnlocked: Bool = false) {
        self.id = id
        self.title = title
        self.description = description
        self.icon = icon
        self.requirement = requirement
        self.currentProgress = currentProgress
        self.isUnlocked = isUnlocked
    }
    
    var progress: Double {
        guard requirement > 0 else { return 1.0 }
        return min(Double(currentProgress) / Double(requirement), 1.0)
    }
}

