//
//  LanguageListView.swift
//  PolyGloss
//

import SwiftUI

struct LanguageListView: View {
    @StateObject private var viewModel = LanguageViewModel()
    @ObservedObject private var progressService = UserProgressService.shared
    @State private var showingAddLanguage = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "F0F1F3")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Active Languages
                        if !progressService.selectedLanguages.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Your Languages")
                                    .font(.system(size: 24, weight: .bold))
                                    .padding(.horizontal, 24)
                                
                                ForEach(progressService.selectedLanguages) { language in
                                    NavigationLink(destination: LessonListView(language: language)) {
                                        ActiveLanguageCard(language: language)
                                    }
                                }
                            }
                            .padding(.top, 20)
                        }
                        
                        // Add Language Button
                        Button(action: {
                            showingAddLanguage = true
                        }) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 24))
                                
                                Text("Add New Language")
                                    .font(.system(size: 17, weight: .semibold))
                                
                                Spacer()
                            }
                            .foregroundColor(Color(hex: "E70104"))
                            .padding(20)
                            .background(Color.white)
                            .cornerRadius(16)
                            .padding(.horizontal, 24)
                        }
                        
                        // Available Languages
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Discover More Languages")
                                .font(.system(size: 20, weight: .bold))
                                .padding(.horizontal, 24)
                            
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                                ForEach(viewModel.availableLanguages.filter { lang in
                                    !progressService.selectedLanguages.contains(where: { $0.id == lang.id })
                                }) { language in
                                    DiscoverLanguageCard(language: language) {
                                        viewModel.addLanguageToLearning(language)
                                    }
                                }
                            }
                            .padding(.horizontal, 24)
                        }
                        .padding(.top, 20)
                    }
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("Languages")
            .sheet(isPresented: $showingAddLanguage) {
                AddLanguageSheet(viewModel: viewModel)
            }
        }
    }
}

struct ActiveLanguageCard: View {
    let language: Language
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(language.flagEmoji)
                    .font(.system(size: 48))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(language.name)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                    
                    Text(language.nativeName)
                        .font(.system(size: 15))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Progress")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    Text("\(language.completedLessons)/\(language.totalLessons) lessons")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "E70104"))
                }
                
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 8)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(hex: "E70104"))
                            .frame(width: geometry.size.width * language.progress, height: 8)
                    }
                }
                .frame(height: 8)
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
        .padding(.horizontal, 24)
    }
}

struct DiscoverLanguageCard: View {
    let language: Language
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
                
                HStack(spacing: 4) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 12))
                    Text("Add")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundColor(Color(hex: "E70104"))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 160)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
    }
}

struct AddLanguageSheet: View {
    @ObservedObject var viewModel: LanguageViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "F0F1F3")
                    .ignoresSafeArea()
                
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        ForEach(viewModel.availableLanguages) { language in
                            Button(action: {
                                viewModel.addLanguageToLearning(language)
                                dismiss()
                            }) {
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
                            }
                        }
                    }
                    .padding(24)
                }
            }
            .navigationTitle("Add Language")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct LessonListView: View {
    let language: Language
    @StateObject private var viewModel = LanguageViewModel()
    
    var body: some View {
        ZStack {
            Color(hex: "F0F1F3")
                .ignoresSafeArea()
            
            if viewModel.isLoading {
                ProgressView()
            } else {
                ScrollView {
                    VStack(spacing: 20) {
                        // Language Header
                        VStack(spacing: 12) {
                            Text(language.flagEmoji)
                                .font(.system(size: 60))
                            
                            Text(language.name)
                                .font(.system(size: 28, weight: .bold))
                            
                            ProgressBar(progress: language.progress)
                                .frame(height: 8)
                                .padding(.horizontal, 40)
                        }
                        .padding(.top, 20)
                        
                        // Lessons by Level
                        ForEach(1...5, id: \.self) { level in
                            let lessonsForLevel = viewModel.getLessonsForLevel(level)
                            if !lessonsForLevel.isEmpty {
                                LessonLevelSection(level: level, lessons: lessonsForLevel)
                            }
                        }
                    }
                    .padding(.bottom, 30)
                }
            }
        }
        .navigationTitle(language.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.selectLanguage(language)
        }
    }
}

struct LessonLevelSection: View {
    let level: Int
    let lessons: [Lesson]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Level \(level)")
                .font(.system(size: 20, weight: .bold))
                .padding(.horizontal, 24)
            
            ForEach(lessons) { lesson in
                NavigationLink(destination: LearningSessionView(lesson: lesson)) {
                    LessonRow(lesson: lesson)
                }
            }
        }
    }
}

struct LessonRow: View {
    let lesson: Lesson
    @ObservedObject private var progressService = UserProgressService.shared
    
    var isCompleted: Bool {
        progressService.isLessonCompleted(lesson.id)
    }
    
    var score: Double? {
        progressService.getLessonScore(lesson.id)
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(isCompleted ? Color(hex: "E70104").opacity(0.1) : Color.gray.opacity(0.1))
                    .frame(width: 50, height: 50)
                
                Image(systemName: lessonTypeIcon)
                    .font(.system(size: 24))
                    .foregroundColor(isCompleted ? Color(hex: "E70104") : .gray)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(lesson.title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.black)
                
                Text(lesson.description)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .lineLimit(2)
            }
            
            Spacer()
            
            // Status
            if isCompleted, let score = score {
                VStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    Text("\(Int(score * 100))%")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.gray)
                }
            } else {
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .padding(.horizontal, 24)
    }
    
    var lessonTypeIcon: String {
        switch lesson.type {
        case .vocabulary: return "book.fill"
        case .grammar: return "text.book.closed.fill"
        case .conversation: return "bubble.left.and.bubble.right.fill"
        case .pronunciation: return "waveform"
        case .writing: return "pencil"
        }
    }
}

struct ProgressBar: View {
    let progress: Double
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.2))
                
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(hex: "E70104"))
                    .frame(width: geometry.size.width * progress)
            }
        }
    }
}

#Preview {
    LanguageListView()
}

