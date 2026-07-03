import Foundation
import Combine

final class SplitLessonViewModel: ObservableObject {
    @Published var starCount = 230
    @Published var currentQuestionIndex = 0
    @Published var selectedAnswer: Int?
    @Published var showResult = false
    @Published var isCorrect = false
    @Published var message = ""
    @Published var showHint = false

    let questions: [SplitQuestion] = [
        SplitQuestion(total: 5, leftPart: 2, correctAnswer: 3, choices: [2, 3, 4]),
        SplitQuestion(total: 6, leftPart: 4, correctAnswer: 2, choices: [1, 2, 3]),
        SplitQuestion(total: 7, leftPart: 3, correctAnswer: 4, choices: [3, 4, 5]),
        SplitQuestion(total: 8, leftPart: 5, correctAnswer: 3, choices: [2, 3, 4]),
        SplitQuestion(total: 9, leftPart: 4, correctAnswer: 5, choices: [4, 5, 6]),
        SplitQuestion(total: 10, leftPart: 6, correctAnswer: 4, choices: [3, 4, 5])
    ]

    var currentQuestion: SplitQuestion {
        questions[min(currentQuestionIndex, questions.count - 1)]
    }

    var totalQuestionCount: Int {
        10
    }

    func selectAnswer(_ answer: Int) {
        selectedAnswer = answer
        showHint = false
        message = ""
    }

    func checkAnswer() {
        guard let selectedAnswer else {
            isCorrect = false
            message = "Con hãy chọn một đáp án nhé!"
            showResult = true
            return
        }

        isCorrect = selectedAnswer == currentQuestion.correctAnswer
        if isCorrect {
            message = "Tuyệt vời! Con làm đúng rồi!"
            starCount += 10
        } else {
            message = "Chưa đúng rồi, con thử lại nhé!"
        }

        showHint = false
        showResult = true
    }

    func nextQuestion() {
        showResult = false
        showHint = false
        message = ""
        selectedAnswer = nil

        if currentQuestionIndex + 1 < questions.count {
            currentQuestionIndex += 1
        } else {
            print("Hoàn thành bài tách số")
        }
    }

    func retryQuestion() {
        showResult = false
        showHint = false
        message = ""
        selectedAnswer = nil
    }

    func showHintMessage() {
        showHint = true
        message = "Con hãy đếm số quả còn thiếu ở giỏ bên phải nhé!"
    }

    func resetLesson() {
        starCount = 230
        currentQuestionIndex = 0
        selectedAnswer = nil
        showResult = false
        isCorrect = false
        message = ""
        showHint = false
    }
}
