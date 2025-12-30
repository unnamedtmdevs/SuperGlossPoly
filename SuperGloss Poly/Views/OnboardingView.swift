//
//  OnboardingView.swift
//  PolyGloss
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color(hex: "F0F1F3")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Progress indicator
                HStack(spacing: 8) {
                    ForEach(0..<3) { index in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(index <= viewModel.currentStep.rawValue ? Color(hex: "E70104") : Color.gray.opacity(0.3))
                            .frame(height: 4)
                    }
                }
                .padding(.horizontal, 40)
                .padding(.top, 20)
                
                // Content
                TabView(selection: $viewModel.currentStep) {
                    WelcomeStepView()
                        .tag(OnboardingStep.welcome)
                    
                    LanguageSelectionStepView(viewModel: viewModel)
                        .tag(OnboardingStep.languageSelection)
                    
                    GoalsStepView(viewModel: viewModel)
                        .tag(OnboardingStep.goals)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Navigation buttons
                HStack(spacing: 16) {
                    if viewModel.currentStep.rawValue > 0 && viewModel.currentStep != .complete {
                        Button(action: { viewModel.previousStep() }) {
                            Text("Back")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(Color(hex: "E70104"))
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(Color.white)
                                .cornerRadius(12)
                        }
                    }
                    
                    Button(action: {
                        if viewModel.currentStep == .goals {
                            viewModel.completeOnboarding()
                            hasCompletedOnboarding = true
                        } else {
                            viewModel.nextStep()
                        }
                    }) {
                        Text(viewModel.currentStep == .goals ? "Get Started" : "Continue")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(viewModel.canProceed ? Color(hex: "E70104") : Color.gray)
                            .cornerRadius(12)
                    }
                    .disabled(!viewModel.canProceed)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 30)
            }
        }
    }
}

// MARK: - Welcome Step

struct WelcomeStepView: View {
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Text("📚")
                .font(.system(size: 80))
            
            Text("Welcome to PolyGloss")
                .font(.system(size: 32, weight: .bold))
                .multilineTextAlignment(.center)
            
            Text("Learn languages in a playful and friendly way")
                .font(.system(size: 17))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            VStack(alignment: .leading, spacing: 16) {
                FeatureRow(icon: "star.fill", title: "Interactive Lessons", description: "Engaging sessions that adapt to your level")
                FeatureRow(icon: "trophy.fill", title: "Daily Challenges", description: "Stay motivated with daily tasks")
                FeatureRow(icon: "chart.line.uptrend.xyaxis", title: "Track Progress", description: "Visualize your learning journey")
            }
            .padding(.horizontal, 32)
            .padding(.top, 20)
            
            Spacer()
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(Color(hex: "E70104"))
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
        }
    }
}

// MARK: - Language Selection Step

struct LanguageSelectionStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 12) {
                Text("Choose Your Languages")
                    .font(.system(size: 28, weight: .bold))
                
                Text("Select one or more languages you want to learn")
                    .font(.system(size: 15))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 40)
            
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                    ForEach(viewModel.availableLanguages) { language in
                        LanguageCard(
                            language: language,
                            isSelected: viewModel.isLanguageSelected(language)
                        ) {
                            viewModel.toggleLanguageSelection(language)
                        }
                    }
                }
                .padding(.horizontal, 24)
            }
        }
    }
}

struct LanguageCard: View {
    let language: Language
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Text(language.flagEmoji)
                    .font(.system(size: 48))
                
                Text(language.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                
                Text(language.nativeName)
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 140)
            .background(Color.white)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color(hex: "E70104") : Color.clear, lineWidth: 3)
            )
            .shadow(color: isSelected ? Color(hex: "E70104").opacity(0.3) : Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
        }
    }
}

// MARK: - Goals Step

struct GoalsStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 12) {
                Text("Set Your Goals")
                    .font(.system(size: 28, weight: .bold))
                
                Text("Why do you want to learn a new language?")
                    .font(.system(size: 15))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 40)
            
            VStack(spacing: 12) {
                ForEach(LearningGoal.allCases, id: \.self) { goal in
                    GoalButton(
                        goal: goal,
                        isSelected: viewModel.selectedGoal == goal
                    ) {
                        viewModel.selectedGoal = goal
                    }
                }
            }
            .padding(.horizontal, 24)
            
            Divider()
                .padding(.vertical, 8)
            
            VStack(alignment: .leading, spacing: 16) {
                Text("Daily Goal")
                    .font(.system(size: 20, weight: .semibold))
                
                Text("How many minutes per day?")
                    .font(.system(size: 15))
                    .foregroundColor(.gray)
                
                HStack(spacing: 12) {
                    ForEach(viewModel.dailyGoalOptions, id: \.self) { minutes in
                        Button(action: {
                            viewModel.dailyGoalMinutes = minutes
                        }) {
                            Text("\(minutes)")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(viewModel.dailyGoalMinutes == minutes ? .white : Color(hex: "E70104"))
                                .frame(width: 60, height: 50)
                                .background(viewModel.dailyGoalMinutes == minutes ? Color(hex: "E70104") : Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color(hex: "E70104"), lineWidth: 2)
                                )
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            
            Spacer()
        }
    }
}

struct GoalButton: View {
    let goal: LearningGoal
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: goal.icon)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? .white : Color(hex: "E70104"))
                    .frame(width: 40)
                
                Text(goal.rawValue)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(isSelected ? .white : .black)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal, 20)
            .frame(height: 60)
            .background(isSelected ? Color(hex: "E70104") : Color.white)
            .cornerRadius(12)
        }
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        _ = scanner.scanString("#")
        
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        
        let r = Double((rgb >> 16) & 0xFF) / 255.0
        let g = Double((rgb >> 8) & 0xFF) / 255.0
        let b = Double(rgb & 0xFF) / 255.0
        
        self.init(red: r, green: g, blue: b)
    }
}

#Preview {
    OnboardingView()
}

