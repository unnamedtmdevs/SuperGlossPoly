//
//  ContentView.swift
//  PolyGloss
//
//  Created by Simon Bakhanets on 31.12.2025.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject private var progressService = UserProgressService.shared
    @State private var selectedTab = 0
    @State private var showingDailyChallenge = false
    @State private var selectedChallenge: DailyChallenge?
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView(showDailyChallenge: $showingDailyChallenge, selectedChallenge: $selectedChallenge)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
            
            LanguageListView()
                .tabItem {
                    Label("Languages", systemImage: "globe")
                }
                .tag(1)
            
            AchievementsView()
                .tabItem {
                    Label("Achievements", systemImage: "trophy.fill")
                }
                .tag(2)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(3)
        }
        .accentColor(Color(hex: "E70104"))
        .sheet(isPresented: $showingDailyChallenge) {
            if let challenge = selectedChallenge {
                DailyChallengeView(challenge: challenge)
            }
        }
    }
}

// MARK: - Dashboard View

struct DashboardView: View {
    @ObservedObject private var progressService = UserProgressService.shared
    @Binding var showDailyChallenge: Bool
    @Binding var selectedChallenge: DailyChallenge?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "F0F1F3")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        DashboardHeader()
                        
                        // Daily Challenge
                        if !progressService.selectedLanguages.isEmpty {
                            DailyChallengeCard(
                                showDailyChallenge: $showDailyChallenge,
                                selectedChallenge: $selectedChallenge
                            )
                        }
                        
                        // Stats Overview
                        StatsOverview()
                        
                        // Active Languages Quick Access
                        if !progressService.selectedLanguages.isEmpty {
                            ActiveLanguagesSection()
                        } else {
                            EmptyStateView()
                        }
                        
                        // Recent Achievements
                        RecentAchievementsSection()
                    }
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("PolyGloss")
        }
    }
}

struct DashboardHeader: View {
    @ObservedObject private var progressService = UserProgressService.shared
    
    var greetingMessage: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good Morning! ☀️"
        case 12..<17: return "Good Afternoon! 🌤️"
        default: return "Good Evening! 🌙"
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(greetingMessage)
                .font(.system(size: 28, weight: .bold))
            
            if progressService.currentStreak > 0 {
                HStack(spacing: 8) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                    Text("\(progressService.currentStreak) day streak!")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(.gray)
                }
            } else {
                Text("Let's start learning today!")
                    .font(.system(size: 17))
                    .foregroundColor(.gray)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
        .padding(.top, 20)
    }
}

struct DailyChallengeCard: View {
    @ObservedObject private var progressService = UserProgressService.shared
    @Binding var showDailyChallenge: Bool
    @Binding var selectedChallenge: DailyChallenge?
    
    var todayChallenge: DailyChallenge? {
        guard let firstLanguage = progressService.selectedLanguages.first else { return nil }
        
        if let existing = progressService.getTodayChallenge(for: firstLanguage.code) {
            return existing
        } else {
            return DataService.shared.getTodayChallenge(for: firstLanguage.code)
        }
    }
    
    var isChallengeCompleted: Bool {
        guard let challenge = todayChallenge else { return false }
        return challenge.isCompleted
    }
    
    var body: some View {
        Button(action: {
            if let challenge = todayChallenge {
                selectedChallenge = challenge
                showDailyChallenge = true
            }
        }) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color(hex: "E70104").opacity(0.1))
                        .frame(width: 60, height: 60)
                    
                    Text(isChallengeCompleted ? "✅" : "🎯")
                        .font(.system(size: 32))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Daily Challenge")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                    
                    Text(isChallengeCompleted ? "Completed! Come back tomorrow" : "Ready for today's challenge?")
                        .font(.system(size: 15))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                if !isChallengeCompleted {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(Color(hex: "E70104"))
                }
            }
            .padding(20)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
        }
        .padding(.horizontal, 24)
        .disabled(isChallengeCompleted)
    }
}

struct StatsOverview: View {
    @ObservedObject private var progressService = UserProgressService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your Progress")
                .font(.system(size: 20, weight: .bold))
                .padding(.horizontal, 24)
            
            HStack(spacing: 12) {
                StatBox(
                    icon: "book.fill",
                    value: "\(progressService.completedLessons.count)",
                    label: "Lessons",
                    color: Color(hex: "E70104")
                )
                
                StatBox(
                    icon: "star.fill",
                    value: "\(progressService.totalPoints)",
                    label: "Points",
                    color: .orange
                )
                
                StatBox(
                    icon: "flame.fill",
                    value: "\(progressService.longestStreak)",
                    label: "Best Streak",
                    color: .orange
                )
            }
            .padding(.horizontal, 24)
        }
    }
}

struct StatBox: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 20, weight: .bold))
            
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color.white)
        .cornerRadius(12)
    }
}

struct ActiveLanguagesSection: View {
    @ObservedObject private var progressService = UserProgressService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Continue Learning")
                .font(.system(size: 20, weight: .bold))
                .padding(.horizontal, 24)
            
            ForEach(progressService.selectedLanguages.prefix(3)) { language in
                NavigationLink(destination: LessonListView(language: language)) {
                    QuickAccessLanguageCard(language: language)
                }
            }
        }
    }
}

struct QuickAccessLanguageCard: View {
    let language: Language
    
    var body: some View {
        HStack(spacing: 16) {
            Text(language.flagEmoji)
                .font(.system(size: 40))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(language.name)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.black)
                
                ProgressView(value: language.progress)
                    .tint(Color(hex: "E70104"))
            }
            
            Spacer()
            
            Text("\(Int(language.progress * 100))%")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Color(hex: "E70104"))
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .padding(.horizontal, 24)
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("📚")
                .font(.system(size: 80))
            
            Text("Start Your Journey")
                .font(.system(size: 24, weight: .bold))
            
            Text("Add a language to begin your learning adventure")
                .font(.system(size: 15))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            
            NavigationLink(destination: LanguageListView()) {
                Text("Add Language")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 200, height: 50)
                    .background(Color(hex: "E70104"))
                    .cornerRadius(12)
            }
        }
        .padding(.horizontal, 40)
        .padding(.vertical, 60)
    }
}

struct RecentAchievementsSection: View {
    @ObservedObject private var progressService = UserProgressService.shared
    
    var recentAchievements: [Achievement] {
        progressService.achievements.filter { $0.isUnlocked }.suffix(3).reversed()
    }
    
    var body: some View {
        if !recentAchievements.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("Recent Achievements")
                    .font(.system(size: 20, weight: .bold))
                    .padding(.horizontal, 24)
                
                ForEach(recentAchievements) { achievement in
                    AchievementRow(achievement: achievement, isCompact: true)
                }
            }
        }
    }
}

// MARK: - Achievements View

struct AchievementsView: View {
    @ObservedObject private var progressService = UserProgressService.shared
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "F0F1F3")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(progressService.achievements) { achievement in
                            AchievementRow(achievement: achievement, isCompact: false)
                        }
                    }
                    .padding(.vertical, 20)
                }
            }
            .navigationTitle("Achievements")
        }
    }
}

struct AchievementRow: View {
    let achievement: Achievement
    let isCompact: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked ? Color(hex: "E70104").opacity(0.1) : Color.gray.opacity(0.1))
                    .frame(width: isCompact ? 50 : 60, height: isCompact ? 50 : 60)
                
                Image(systemName: achievement.icon)
                    .font(.system(size: isCompact ? 24 : 28))
                    .foregroundColor(achievement.isUnlocked ? Color(hex: "E70104") : .gray)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.title)
                    .font(.system(size: isCompact ? 16 : 17, weight: .semibold))
                    .foregroundColor(.black)
                
                Text(achievement.description)
                    .font(.system(size: isCompact ? 13 : 14))
                    .foregroundColor(.gray)
                    .lineLimit(isCompact ? 1 : 2)
                
                if !achievement.isUnlocked {
                    ProgressView(value: achievement.progress)
                        .tint(Color(hex: "E70104"))
                        .frame(height: 4)
                    
                    Text("\(achievement.currentProgress)/\(achievement.requirement)")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            if achievement.isUnlocked {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                    .font(.system(size: 24))
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .opacity(achievement.isUnlocked ? 1.0 : 0.7)
        .padding(.horizontal, 24)
    }
}

// MARK: - Settings View

struct SettingsView: View {
    @ObservedObject private var progressService = UserProgressService.shared
    @State private var showingResetAlert = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "F0F1F3")
                    .ignoresSafeArea()
                
                List {
                    Section(header: Text("Learning Stats")) {
                        HStack {
                            Text("Total Points")
                            Spacer()
                            Text("\(progressService.totalPoints)")
                                .foregroundColor(.gray)
                        }
                        
                        HStack {
                            Text("Current Streak")
                            Spacer()
                            HStack(spacing: 4) {
                                Image(systemName: "flame.fill")
                                    .foregroundColor(.orange)
                                Text("\(progressService.currentStreak) days")
                                    .foregroundColor(.gray)
                            }
                        }
                        
                        HStack {
                            Text("Lessons Completed")
                            Spacer()
                            Text("\(progressService.completedLessons.count)")
                                .foregroundColor(.gray)
                        }
                        
                        HStack {
                            Text("Active Languages")
                            Spacer()
                            Text("\(progressService.selectedLanguages.count)")
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Section(header: Text("Data")) {
                        Button(action: {
                            showingResetAlert = true
                        }) {
                            HStack {
                                Image(systemName: "trash.fill")
                                    .foregroundColor(.red)
                                Text("Reset Progress")
                                    .foregroundColor(.red)
                            }
                        }
                    }
                    
                    Section(header: Text("About")) {
                        HStack {
                            Text("Version")
                            Spacer()
                            Text("1.0.0")
                                .foregroundColor(.gray)
                        }
                        
                        HStack {
                            Text("App Name")
                            Spacer()
                            Text("PolyGloss")
                                .foregroundColor(.gray)
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .alert("Reset Progress", isPresented: $showingResetAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Reset", role: .destructive) {
                    progressService.resetAllProgress()
                }
            } message: {
                Text("Are you sure you want to reset all your progress? This action cannot be undone.")
            }
        }
    }
}

#Preview {
    ContentView()
}
