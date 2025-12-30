//
//  DataService.swift
//  PolyGloss
//

import Foundation

class DataService {
    static let shared = DataService()
    
    private init() {}
    
    // MARK: - Lesson Data
    
    func getLessonsForLanguage(_ languageCode: String) -> [Lesson] {
        switch languageCode {
        case "es": return generateSpanishLessons()
        case "fr": return generateFrenchLessons()
        case "de": return generateGermanLessons()
        case "it": return generateItalianLessons()
        case "pt": return generatePortugueseLessons()
        case "ja": return generateJapaneseLessons()
        case "ko": return generateKoreanLessons()
        case "zh": return generateChineseLessons()
        case "ru": return generateRussianLessons()
        case "ar": return generateArabicLessons()
        default: return []
        }
    }
    
    // MARK: - Spanish Lessons
    
    private func generateSpanishLessons() -> [Lesson] {
        return [
            Lesson(
                languageCode: "es",
                title: "Basic Greetings",
                description: "Learn essential Spanish greetings and introductions",
                type: .conversation,
                level: 1,
                questions: [
                    Question(
                        type: .multipleChoice,
                        prompt: "How do you say 'Hello' in Spanish?",
                        options: ["Adiós", "Hola", "Gracias", "Por favor"],
                        correctAnswer: "Hola",
                        explanation: "'Hola' is the most common way to say hello in Spanish."
                    ),
                    Question(
                        type: .multipleChoice,
                        prompt: "What does '¿Cómo estás?' mean?",
                        options: ["What's your name?", "How are you?", "Where are you?", "How old are you?"],
                        correctAnswer: "How are you?",
                        explanation: "'¿Cómo estás?' is used to ask 'How are you?' in an informal context."
                    ),
                    Question(
                        type: .translation,
                        prompt: "Translate to Spanish: 'Good morning'",
                        options: ["Buenos días", "Buenas tardes", "Buenas noches", "Hasta luego"],
                        correctAnswer: "Buenos días",
                        explanation: "'Buenos días' is used to greet someone in the morning."
                    )
                ]
            ),
            Lesson(
                languageCode: "es",
                title: "Numbers 1-10",
                description: "Master counting from one to ten in Spanish",
                type: .vocabulary,
                level: 1,
                questions: [
                    Question(
                        type: .multipleChoice,
                        prompt: "What is 'cinco' in English?",
                        options: ["Three", "Four", "Five", "Six"],
                        correctAnswer: "Five",
                        explanation: "'Cinco' means five in Spanish."
                    ),
                    Question(
                        type: .fillInBlank,
                        prompt: "Complete the sequence: uno, dos, tres, ___, cinco",
                        options: ["cuatro", "seis", "siete", "ocho"],
                        correctAnswer: "cuatro",
                        explanation: "The sequence is 1, 2, 3, 4 (cuatro), 5."
                    )
                ]
            ),
            Lesson(
                languageCode: "es",
                title: "Common Verbs",
                description: "Learn frequently used Spanish verbs",
                type: .grammar,
                level: 2,
                questions: [
                    Question(
                        type: .multipleChoice,
                        prompt: "What does 'hablar' mean?",
                        options: ["to eat", "to speak", "to run", "to write"],
                        correctAnswer: "to speak",
                        explanation: "'Hablar' means 'to speak' or 'to talk' in Spanish."
                    ),
                    Question(
                        type: .multipleChoice,
                        prompt: "Choose the correct conjugation: Yo ___ español",
                        options: ["hablas", "hablo", "habla", "hablan"],
                        correctAnswer: "hablo",
                        explanation: "For 'yo' (I), we use 'hablo': I speak Spanish."
                    )
                ]
            )
        ]
    }
    
    // MARK: - French Lessons
    
    private func generateFrenchLessons() -> [Lesson] {
        return [
            Lesson(
                languageCode: "fr",
                title: "French Greetings",
                description: "Essential French greetings and polite expressions",
                type: .conversation,
                level: 1,
                questions: [
                    Question(
                        type: .multipleChoice,
                        prompt: "How do you say 'Hello' in French?",
                        options: ["Au revoir", "Bonjour", "Merci", "S'il vous plaît"],
                        correctAnswer: "Bonjour",
                        explanation: "'Bonjour' is the standard greeting in French."
                    ),
                    Question(
                        type: .multipleChoice,
                        prompt: "What does 'Comment allez-vous?' mean?",
                        options: ["What's your name?", "How are you?", "Where are you from?", "Nice to meet you"],
                        correctAnswer: "How are you?",
                        explanation: "'Comment allez-vous?' is the formal way to ask 'How are you?'"
                    )
                ]
            ),
            Lesson(
                languageCode: "fr",
                title: "French Numbers",
                description: "Learn to count in French",
                type: .vocabulary,
                level: 1,
                questions: [
                    Question(
                        type: .multipleChoice,
                        prompt: "What is 'trois' in English?",
                        options: ["One", "Two", "Three", "Four"],
                        correctAnswer: "Three",
                        explanation: "'Trois' means three in French."
                    )
                ]
            )
        ]
    }
    
    // MARK: - Other Languages (abbreviated for brevity)
    
    private func generateGermanLessons() -> [Lesson] {
        return [
            Lesson(
                languageCode: "de",
                title: "German Basics",
                description: "Introduction to German greetings",
                type: .conversation,
                level: 1,
                questions: [
                    Question(
                        type: .multipleChoice,
                        prompt: "How do you say 'Hello' in German?",
                        options: ["Tschüss", "Hallo", "Danke", "Bitte"],
                        correctAnswer: "Hallo",
                        explanation: "'Hallo' is a common greeting in German."
                    )
                ]
            )
        ]
    }
    
    private func generateItalianLessons() -> [Lesson] {
        return [
            Lesson(
                languageCode: "it",
                title: "Italian Greetings",
                description: "Learn basic Italian greetings",
                type: .conversation,
                level: 1,
                questions: [
                    Question(
                        type: .multipleChoice,
                        prompt: "How do you say 'Hello' in Italian?",
                        options: ["Arrivederci", "Ciao", "Grazie", "Prego"],
                        correctAnswer: "Ciao",
                        explanation: "'Ciao' can mean both hello and goodbye in Italian."
                    )
                ]
            )
        ]
    }
    
    private func generatePortugueseLessons() -> [Lesson] {
        return [
            Lesson(
                languageCode: "pt",
                title: "Portuguese Basics",
                description: "Essential Portuguese phrases",
                type: .conversation,
                level: 1,
                questions: [
                    Question(
                        type: .multipleChoice,
                        prompt: "How do you say 'Hello' in Portuguese?",
                        options: ["Tchau", "Olá", "Obrigado", "Por favor"],
                        correctAnswer: "Olá",
                        explanation: "'Olá' is a common greeting in Portuguese."
                    )
                ]
            )
        ]
    }
    
    private func generateJapaneseLessons() -> [Lesson] {
        return [
            Lesson(
                languageCode: "ja",
                title: "Japanese Greetings",
                description: "Learn essential Japanese greetings",
                type: .conversation,
                level: 1,
                questions: [
                    Question(
                        type: .multipleChoice,
                        prompt: "How do you say 'Hello' in Japanese?",
                        options: ["Sayonara", "Konnichiwa", "Arigato", "Sumimasen"],
                        correctAnswer: "Konnichiwa",
                        explanation: "'Konnichiwa' (こんにちは) is used to greet someone during the day."
                    )
                ]
            )
        ]
    }
    
    private func generateKoreanLessons() -> [Lesson] {
        return [
            Lesson(
                languageCode: "ko",
                title: "Korean Basics",
                description: "Introduction to Korean greetings",
                type: .conversation,
                level: 1,
                questions: [
                    Question(
                        type: .multipleChoice,
                        prompt: "How do you say 'Hello' in Korean?",
                        options: ["Annyeong", "Kamsahamnida", "Mianhae", "Joesonghamnida"],
                        correctAnswer: "Annyeong",
                        explanation: "'Annyeong' (안녕) is an informal greeting in Korean."
                    )
                ]
            )
        ]
    }
    
    private func generateChineseLessons() -> [Lesson] {
        return [
            Lesson(
                languageCode: "zh",
                title: "Chinese Greetings",
                description: "Basic Mandarin Chinese greetings",
                type: .conversation,
                level: 1,
                questions: [
                    Question(
                        type: .multipleChoice,
                        prompt: "How do you say 'Hello' in Chinese?",
                        options: ["Zaijian", "Nǐ hǎo", "Xièxiè", "Duìbuqǐ"],
                        correctAnswer: "Nǐ hǎo",
                        explanation: "'Nǐ hǎo' (你好) is the standard greeting in Mandarin Chinese."
                    )
                ]
            )
        ]
    }
    
    private func generateRussianLessons() -> [Lesson] {
        return [
            Lesson(
                languageCode: "ru",
                title: "Russian Basics",
                description: "Essential Russian greetings and phrases",
                type: .conversation,
                level: 1,
                questions: [
                    Question(
                        type: .multipleChoice,
                        prompt: "How do you say 'Hello' in Russian?",
                        options: ["Do svidaniya", "Zdravstvuyte", "Spasibo", "Pozhaluysta"],
                        correctAnswer: "Zdravstvuyte",
                        explanation: "'Zdravstvuyte' (Здравствуйте) is a formal greeting in Russian."
                    )
                ]
            )
        ]
    }
    
    private func generateArabicLessons() -> [Lesson] {
        return [
            Lesson(
                languageCode: "ar",
                title: "Arabic Greetings",
                description: "Learn basic Arabic greetings",
                type: .conversation,
                level: 1,
                questions: [
                    Question(
                        type: .multipleChoice,
                        prompt: "How do you say 'Hello' in Arabic?",
                        options: ["Ma'a salama", "As-salamu alaykum", "Shukran", "Afwan"],
                        correctAnswer: "As-salamu alaykum",
                        explanation: "'As-salamu alaykum' (السلام عليكم) means 'Peace be upon you' and is a common greeting."
                    )
                ]
            )
        ]
    }
    
    // MARK: - Daily Challenge
    
    func getTodayChallenge(for languageCode: String) -> DailyChallenge {
        let lessons = getLessonsForLanguage(languageCode)
        guard let randomLesson = lessons.randomElement() else {
            return createDefaultChallenge(for: languageCode)
        }
        
        let challengeQuestions = randomLesson.questions.prefix(3).map { $0 }
        
        return DailyChallenge(
            date: Date(),
            languageCode: languageCode,
            title: "Daily Challenge: \(randomLesson.title)",
            questions: Array(challengeQuestions)
        )
    }
    
    private func createDefaultChallenge(for languageCode: String) -> DailyChallenge {
        return DailyChallenge(
            date: Date(),
            languageCode: languageCode,
            title: "Daily Challenge",
            questions: []
        )
    }
}

