//
//  UserProgressService.swift
//  PolyGloss
//

import Foundation

class UserProgressService: ObservableObject {
    static let shared = UserProgressService()
    
    @Published var selectedLanguages: [Language] = []
    @Published var completedLessons: [UUID: Lesson] = [:]
    @Published var achievements: [Achievement] = []
    @Published var dailyChallenges: [DailyChallenge] = []
    @Published var totalPoints: Int = 0
    @Published var currentStreak: Int = 0
    @Published var longestStreak: Int = 0
    @Published var lastStudyDate: Date?
    
    private let selectedLanguagesKey = "selectedLanguages"
    private let completedLessonsKey = "completedLessons"
    private let achievementsKey = "achievements"
    private let dailyChallengesKey = "dailyChallenges"
    private let totalPointsKey = "totalPoints"
    private let currentStreakKey = "currentStreak"
    private let longestStreakKey = "longestStreak"
    private let lastStudyDateKey = "lastStudyDate"
    
    private init() {
        loadData()
        initializeAchievements()
        checkStreak()
    }
    
    // MARK: - Data Persistence
    
    private func loadData() {
        // Load selected languages
        if let data = UserDefaults.standard.data(forKey: selectedLanguagesKey),
           let languages = try? JSONDecoder().decode([Language].self, from: data) {
            selectedLanguages = languages
        }
        
        // Load completed lessons
        if let data = UserDefaults.standard.data(forKey: completedLessonsKey),
           let lessons = try? JSONDecoder().decode([UUID: Lesson].self, from: data) {
            completedLessons = lessons
        }
        
        // Load achievements
        if let data = UserDefaults.standard.data(forKey: achievementsKey),
           let loaded = try? JSONDecoder().decode([Achievement].self, from: data) {
            achievements = loaded
        }
        
        // Load daily challenges
        if let data = UserDefaults.standard.data(forKey: dailyChallengesKey),
           let loaded = try? JSONDecoder().decode([DailyChallenge].self, from: data) {
            dailyChallenges = loaded
        }
        
        // Load stats
        totalPoints = UserDefaults.standard.integer(forKey: totalPointsKey)
        currentStreak = UserDefaults.standard.integer(forKey: currentStreakKey)
        longestStreak = UserDefaults.standard.integer(forKey: longestStreakKey)
        
        if let lastDate = UserDefaults.standard.object(forKey: lastStudyDateKey) as? Date {
            lastStudyDate = lastDate
        }
    }
    
    private func saveData() {
        // Save selected languages
        if let data = try? JSONEncoder().encode(selectedLanguages) {
            UserDefaults.standard.set(data, forKey: selectedLanguagesKey)
        }
        
        // Save completed lessons
        if let data = try? JSONEncoder().encode(completedLessons) {
            UserDefaults.standard.set(data, forKey: completedLessonsKey)
        }
        
        // Save achievements
        if let data = try? JSONEncoder().encode(achievements) {
            UserDefaults.standard.set(data, forKey: achievementsKey)
        }
        
        // Save daily challenges
        if let data = try? JSONEncoder().encode(dailyChallenges) {
            UserDefaults.standard.set(data, forKey: dailyChallengesKey)
        }
        
        // Save stats
        UserDefaults.standard.set(totalPoints, forKey: totalPointsKey)
        UserDefaults.standard.set(currentStreak, forKey: currentStreakKey)
        UserDefaults.standard.set(longestStreak, forKey: longestStreakKey)
        
        if let lastDate = lastStudyDate {
            UserDefaults.standard.set(lastDate, forKey: lastStudyDateKey)
        }
    }
    
    // MARK: - Language Management
    
    func selectLanguage(_ language: Language) {
        var updatedLanguage = language
        updatedLanguage.isSelected = true
        
        if let index = selectedLanguages.firstIndex(where: { $0.id == language.id }) {
            selectedLanguages[index] = updatedLanguage
        } else {
            selectedLanguages.append(updatedLanguage)
        }
        saveData()
    }
    
    func deselectLanguage(_ language: Language) {
        selectedLanguages.removeAll { $0.id == language.id }
        saveData()
    }
    
    func updateLanguageProgress(_ language: Language, completedLessons: Int) {
        if let index = selectedLanguages.firstIndex(where: { $0.id == language.id }) {
            selectedLanguages[index].completedLessons = completedLessons
            saveData()
        }
    }
    
    // MARK: - Lesson Progress
    
    func completeLesson(_ lesson: Lesson, score: Double) {
        var updatedLesson = lesson
        updatedLesson.isCompleted = true
        updatedLesson.score = score
        completedLessons[lesson.id] = updatedLesson
        
        // Award points
        let points = Int(score * 100)
        totalPoints += points
        
        // Update language progress
        if let languageIndex = selectedLanguages.firstIndex(where: { $0.code == lesson.languageCode }) {
            selectedLanguages[languageIndex].completedLessons += 1
        }
        
        // Update streak
        updateStreak()
        
        // Check achievements
        checkAchievements()
        
        saveData()
    }
    
    func isLessonCompleted(_ lessonId: UUID) -> Bool {
        return completedLessons[lessonId] != nil
    }
    
    func getLessonScore(_ lessonId: UUID) -> Double? {
        return completedLessons[lessonId]?.score
    }
    
    // MARK: - Daily Challenges
    
    func completeDailyChallenge(_ challenge: DailyChallenge, score: Double) {
        var updatedChallenge = challenge
        updatedChallenge.isCompleted = true
        updatedChallenge.score = score
        
        if let index = dailyChallenges.firstIndex(where: { $0.id == challenge.id }) {
            dailyChallenges[index] = updatedChallenge
        } else {
            dailyChallenges.append(updatedChallenge)
        }
        
        // Bonus points for daily challenge
        totalPoints += Int(score * 50)
        updateStreak()
        checkAchievements()
        saveData()
    }
    
    func getTodayChallenge(for languageCode: String) -> DailyChallenge? {
        let today = Calendar.current.startOfDay(for: Date())
        return dailyChallenges.first { challenge in
            Calendar.current.isDate(challenge.date, inSameDayAs: today) &&
            challenge.languageCode == languageCode
        }
    }
    
    // MARK: - Streaks
    
    private func checkStreak() {
        guard let lastDate = lastStudyDate else { return }
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let lastStudy = calendar.startOfDay(for: lastDate)
        
        let daysBetween = calendar.dateComponents([.day], from: lastStudy, to: today).day ?? 0
        
        if daysBetween > 1 {
            currentStreak = 0
            saveData()
        }
    }
    
    private func updateStreak() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        if let lastDate = lastStudyDate {
            let lastStudy = calendar.startOfDay(for: lastDate)
            let daysBetween = calendar.dateComponents([.day], from: lastStudy, to: today).day ?? 0
            
            if daysBetween == 1 {
                currentStreak += 1
            } else if daysBetween == 0 {
                // Same day, don't increment
            } else {
                currentStreak = 1
            }
        } else {
            currentStreak = 1
        }
        
        lastStudyDate = Date()
        
        if currentStreak > longestStreak {
            longestStreak = currentStreak
        }
    }
    
    // MARK: - Achievements
    
    private func initializeAchievements() {
        if achievements.isEmpty {
            achievements = [
                Achievement(title: "First Steps", description: "Complete your first lesson", icon: "star.fill", requirement: 1),
                Achievement(title: "Dedicated Learner", description: "Complete 10 lessons", icon: "star.circle.fill", requirement: 10),
                Achievement(title: "Language Master", description: "Complete 50 lessons", icon: "crown.fill", requirement: 50),
                Achievement(title: "Week Warrior", description: "Maintain a 7-day streak", icon: "flame.fill", requirement: 7),
                Achievement(title: "Challenge Champion", description: "Complete 10 daily challenges", icon: "trophy.fill", requirement: 10),
                Achievement(title: "Polyglot", description: "Learn 3 different languages", icon: "globe", requirement: 3),
                Achievement(title: "Point Collector", description: "Earn 1000 points", icon: "sparkles", requirement: 1000)
            ]
            saveData()
        }
    }
    
    private func checkAchievements() {
        var updated = false
        
        for i in 0..<achievements.count {
            if achievements[i].isUnlocked { continue }
            
            switch achievements[i].title {
            case "First Steps":
                achievements[i].currentProgress = completedLessons.count
            case "Dedicated Learner":
                achievements[i].currentProgress = completedLessons.count
            case "Language Master":
                achievements[i].currentProgress = completedLessons.count
            case "Week Warrior":
                achievements[i].currentProgress = currentStreak
            case "Challenge Champion":
                achievements[i].currentProgress = dailyChallenges.filter { $0.isCompleted }.count
            case "Polyglot":
                achievements[i].currentProgress = selectedLanguages.count
            case "Point Collector":
                achievements[i].currentProgress = totalPoints
            default:
                break
            }
            
            if achievements[i].currentProgress >= achievements[i].requirement {
                achievements[i].isUnlocked = true
                updated = true
            }
        }
        
        if updated {
            saveData()
        }
    }
    
    // MARK: - Reset Progress
    
    func resetAllProgress() {
        selectedLanguages = []
        completedLessons = [:]
        dailyChallenges = []
        totalPoints = 0
        currentStreak = 0
        longestStreak = 0
        lastStudyDate = nil
        initializeAchievements()
        saveData()
    }
}

