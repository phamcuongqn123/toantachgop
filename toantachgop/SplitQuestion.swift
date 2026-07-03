import Foundation

struct SplitQuestion: Identifiable {
    let id = UUID()
    let total: Int
    let leftPart: Int
    let correctAnswer: Int
    let choices: [Int]
}
