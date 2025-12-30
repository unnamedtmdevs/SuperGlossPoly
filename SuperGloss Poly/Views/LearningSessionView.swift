//
//  LearningSessionView.swift
//  PolyGloss
//

import SwiftUI

struct LearningSessionView: View {
    let lesson: Lesson
    @StateObject private var viewModel: SessionViewModel
    @Environment(\.dismiss) private var dismiss
    
    init(lesson: Lesson) {
        self.lesson = lesson
        self._viewModel = StateObject(wrappedValue: SessionViewModel(lesson: lesson))
    }
    
    var body: some View {
        ZStack {
            Color(hex: "F0F1F3")
                .ignoresSafeArea()
            
            if viewModel.sessionCompleted {
                SessionCompletedView(
                    score: viewModel.getScorePercentage(),
                    correctAnswers: viewModel.score / 10,
                    totalQuestions: viewModel.totalQuestions,
                    message: viewModel.getScoreMessage()
                ) {
                    dismiss()
                }
            } else {
                VStack(spacing: 0) {
                    // Header
                    SessionHeaderView(
                        progress: viewModel.progressPercentage,
                        currentQuestion: viewModel.currentQuestionIndex + 1,
                        totalQuestions: viewModel.totalQuestions,
                        score: viewModel.score
                    )
                    
                    // Question Content
                    if let question = viewModel.currentQuestion {
                        ScrollView {
                            VStack(spacing: 24) {
                                QuestionView(
                                    question: question,
                                    selectedAnswer: $viewModel.selectedAnswer,
                                    userAnswer: $viewModel.userAnswer,
                                    isAnswerCorrect: viewModel.isAnswerCorrect,
                                    showExplanation: viewModel.showExplanation
                                )
                                .padding(.horizontal, 24)
                                .padding(.top, 20)
                            }
                        }
                        
                        // Action Buttons
                        VStack(spacing: 12) {
                            if viewModel.showExplanation {
                                Button(action: {
                                    viewModel.nextQuestion()
                                }) {
                                    Text(viewModel.currentQuestionIndex < viewModel.totalQuestions - 1 ? "Next Question" : "Complete")
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 52)
                                        .background(Color(hex: "E70104"))
                                        .cornerRadius(12)
                                }
                            } else {
                                Button(action: {
                                    viewModel.submitAnswer()
                                }) {
                                    Text("Submit Answer")
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 52)
                                        .background(viewModel.canSubmitAnswer ? Color(hex: "E70104") : Color.gray)
                                        .cornerRadius(12)
                                }
                                .disabled(!viewModel.canSubmitAnswer)
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 30)
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
    }
}

struct SessionHeaderView: View {
    let progress: Double
    let currentQuestion: Int
    let totalQuestions: Int
    let score: Int
    
    var body: some View {
        VStack(spacing: 12) {
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 6)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(hex: "E70104"))
                        .frame(width: geometry.size.width * progress, height: 6)
                }
            }
            .frame(height: 6)
            .padding(.horizontal, 24)
            
            HStack {
                Text("Question \(currentQuestion) of \(totalQuestions)")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.gray)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(Color(hex: "E70104"))
                    Text("\(score)")
                        .font(.system(size: 15, weight: .semibold))
                }
            }
            .padding(.horizontal, 24)
        }
        .padding(.top, 16)
        .padding(.bottom, 8)
        .background(Color.white)
    }
}

struct QuestionView: View {
    let question: Question
    @Binding var selectedAnswer: String?
    @Binding var userAnswer: String
    let isAnswerCorrect: Bool?
    let showExplanation: Bool
    
    var body: some View {
        VStack(spacing: 24) {
            // Question prompt
            Text(question.prompt)
                .font(.system(size: 24, weight: .bold))
                .multilineTextAlignment(.center)
                .padding(.top, 20)
            
            // Answer input based on question type
            switch question.type {
            case .multipleChoice, .matching, .listening:
                MultipleChoiceAnswers(
                    options: question.options,
                    selectedAnswer: $selectedAnswer,
                    correctAnswer: question.correctAnswer,
                    isAnswerCorrect: isAnswerCorrect,
                    showExplanation: showExplanation
                )
                
            case .fillInBlank, .translation:
                TextInputAnswer(
                    userAnswer: $userAnswer,
                    correctAnswer: question.correctAnswer,
                    isAnswerCorrect: isAnswerCorrect,
                    showExplanation: showExplanation
                )
            }
            
            // Explanation
            if showExplanation {
                ExplanationView(
                    explanation: question.explanation,
                    isCorrect: isAnswerCorrect ?? false
                )
            }
        }
    }
}

struct MultipleChoiceAnswers: View {
    let options: [String]
    @Binding var selectedAnswer: String?
    let correctAnswer: String
    let isAnswerCorrect: Bool?
    let showExplanation: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            ForEach(options, id: \.self) { option in
                AnswerOptionButton(
                    text: option,
                    isSelected: selectedAnswer == option,
                    isCorrect: showExplanation && option == correctAnswer,
                    isWrong: showExplanation && selectedAnswer == option && option != correctAnswer,
                    isDisabled: showExplanation
                ) {
                    if !showExplanation {
                        selectedAnswer = option
                    }
                }
            }
        }
    }
}

struct AnswerOptionButton: View {
    let text: String
    let isSelected: Bool
    let isCorrect: Bool
    let isWrong: Bool
    let isDisabled: Bool
    let action: () -> Void
    
    var backgroundColor: Color {
        if isCorrect {
            return Color.green.opacity(0.2)
        } else if isWrong {
            return Color.red.opacity(0.2)
        } else if isSelected {
            return Color(hex: "E70104").opacity(0.1)
        } else {
            return Color.white
        }
    }
    
    var borderColor: Color {
        if isCorrect {
            return Color.green
        } else if isWrong {
            return Color.red
        } else if isSelected {
            return Color(hex: "E70104")
        } else {
            return Color.gray.opacity(0.3)
        }
    }
    
    var icon: String? {
        if isCorrect {
            return "checkmark.circle.fill"
        } else if isWrong {
            return "xmark.circle.fill"
        } else {
            return nil
        }
    }
    
    var iconColor: Color {
        if isCorrect {
            return .green
        } else if isWrong {
            return .red
        } else {
            return Color(hex: "E70104")
        }
    }
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(text)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.leading)
                
                Spacer()
                
                if let icon = icon {
                    Image(systemName: icon)
                        .foregroundColor(iconColor)
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(backgroundColor)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(borderColor, lineWidth: 2)
            )
        }
        .disabled(isDisabled)
    }
}

struct TextInputAnswer: View {
    @Binding var userAnswer: String
    let correctAnswer: String
    let isAnswerCorrect: Bool?
    let showExplanation: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            TextField("Type your answer here...", text: $userAnswer)
                .font(.system(size: 17))
                .padding(20)
                .background(Color.white)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(borderColor, lineWidth: 2)
                )
                .disabled(showExplanation)
            
            if showExplanation && isAnswerCorrect == false {
                HStack {
                    Text("Correct answer:")
                        .font(.system(size: 15))
                        .foregroundColor(.gray)
                    
                    Text(correctAnswer)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.green)
                }
                .padding(.horizontal, 4)
            }
        }
    }
    
    var borderColor: Color {
        if showExplanation {
            return isAnswerCorrect == true ? Color.green : Color.red
        } else {
            return Color.gray.opacity(0.3)
        }
    }
}

struct ExplanationView: View {
    let explanation: String
    let isCorrect: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: isCorrect ? "checkmark.circle.fill" : "info.circle.fill")
                .font(.system(size: 24))
                .foregroundColor(isCorrect ? .green : Color(hex: "E70104"))
            
            VStack(alignment: .leading, spacing: 8) {
                Text(isCorrect ? "Correct! 🎉" : "Not quite!")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(isCorrect ? .green : Color(hex: "E70104"))
                
                Text(explanation)
                    .font(.system(size: 15))
                    .foregroundColor(.black)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(isCorrect ? Color.green.opacity(0.1) : Color.orange.opacity(0.1))
        .cornerRadius(12)
    }
}

struct SessionCompletedView: View {
    let score: Double
    let correctAnswers: Int
    let totalQuestions: Int
    let message: String
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Trophy
            Text("🏆")
                .font(.system(size: 100))
            
            // Message
            Text(message)
                .font(.system(size: 32, weight: .bold))
            
            // Score
            VStack(spacing: 8) {
                Text("\(Int(score * 100))%")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(Color(hex: "E70104"))
                
                Text("\(Int(correctAnswers)) out of \(totalQuestions) correct")
                    .font(.system(size: 17))
                    .foregroundColor(.gray)
            }
            
            // Stats
            HStack(spacing: 40) {
                StatCard(icon: "checkmark.circle.fill", value: "\(Int(correctAnswers))", label: "Correct", color: .green)
                StatCard(icon: "xmark.circle.fill", value: "\(totalQuestions - Int(correctAnswers))", label: "Wrong", color: .red)
                StatCard(icon: "star.fill", value: "\(Int(score * 100))", label: "Points", color: Color(hex: "E70104"))
            }
            .padding(.horizontal, 24)
            
            Spacer()
            
            // Action Button
            Button(action: onDismiss) {
                Text("Continue")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(Color(hex: "E70104"))
                    .cornerRadius(12)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 30)
        }
    }
}

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 24, weight: .bold))
            
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color.white)
        .cornerRadius(12)
    }
}

// MARK: - Daily Challenge View

struct DailyChallengeView: View {
    let challenge: DailyChallenge
    @StateObject private var viewModel: SessionViewModel
    @Environment(\.dismiss) private var dismiss
    
    init(challenge: DailyChallenge) {
        self.challenge = challenge
        self._viewModel = StateObject(wrappedValue: SessionViewModel(challenge: challenge))
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "F0F1F3")
                    .ignoresSafeArea()
                
                if viewModel.sessionCompleted {
                    SessionCompletedView(
                        score: viewModel.getScorePercentage(),
                        correctAnswers: viewModel.score / 10,
                        totalQuestions: viewModel.totalQuestions,
                        message: viewModel.getScoreMessage()
                    ) {
                        dismiss()
                    }
                } else {
                    VStack(spacing: 0) {
                        SessionHeaderView(
                            progress: viewModel.progressPercentage,
                            currentQuestion: viewModel.currentQuestionIndex + 1,
                            totalQuestions: viewModel.totalQuestions,
                            score: viewModel.score
                        )
                        
                        if let question = viewModel.currentQuestion {
                            ScrollView {
                                VStack(spacing: 24) {
                                    QuestionView(
                                        question: question,
                                        selectedAnswer: $viewModel.selectedAnswer,
                                        userAnswer: $viewModel.userAnswer,
                                        isAnswerCorrect: viewModel.isAnswerCorrect,
                                        showExplanation: viewModel.showExplanation
                                    )
                                    .padding(.horizontal, 24)
                                    .padding(.top, 20)
                                }
                            }
                            
                            VStack(spacing: 12) {
                                if viewModel.showExplanation {
                                    Button(action: {
                                        viewModel.nextQuestion()
                                    }) {
                                        Text(viewModel.currentQuestionIndex < viewModel.totalQuestions - 1 ? "Next Question" : "Complete")
                                            .font(.system(size: 17, weight: .semibold))
                                            .foregroundColor(.white)
                                            .frame(maxWidth: .infinity)
                                            .frame(height: 52)
                                            .background(Color(hex: "E70104"))
                                            .cornerRadius(12)
                                    }
                                } else {
                                    Button(action: {
                                        viewModel.submitAnswer()
                                    }) {
                                        Text("Submit Answer")
                                            .font(.system(size: 17, weight: .semibold))
                                            .foregroundColor(.white)
                                            .frame(maxWidth: .infinity)
                                            .frame(height: 52)
                                            .background(viewModel.canSubmitAnswer ? Color(hex: "E70104") : Color.gray)
                                            .cornerRadius(12)
                                    }
                                    .disabled(!viewModel.canSubmitAnswer)
                                }
                            }
                            .padding(.horizontal, 24)
                            .padding(.bottom, 30)
                        }
                    }
                }
            }
            .navigationTitle("Daily Challenge")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }
        }
    }
}

#Preview {
    let sampleLesson = Lesson(
        languageCode: "es",
        title: "Basic Greetings",
        description: "Learn essential Spanish greetings",
        type: .conversation,
        level: 1,
        questions: [
            Question(
                type: .multipleChoice,
                prompt: "How do you say 'Hello' in Spanish?",
                options: ["Adiós", "Hola", "Gracias", "Por favor"],
                correctAnswer: "Hola",
                explanation: "'Hola' is the most common way to say hello in Spanish."
            )
        ]
    )
    
    return LearningSessionView(lesson: sampleLesson)
}

