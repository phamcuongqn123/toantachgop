import SwiftUI
import Combine

final class HomeViewModel: ObservableObject {
    @Published var starCount: Int = 230
    @Published var isMusicOn: Bool = true
    @Published var isSoundOn: Bool = true
    @Published var isShowingTopicSelection: Bool = false

    var onStart: (() -> Void)?
    var onParent: (() -> Void)?
    var onSettings: (() -> Void)?

    init(
        onStart: (() -> Void)? = nil,
        onParent: (() -> Void)? = nil,
        onSettings: (() -> Void)? = nil
    ) {
        self.onStart = onStart
        self.onParent = onParent
        self.onSettings = onSettings
    }

    func startGame() {
        if let onStart {
            onStart()
        } else {
            isShowingTopicSelection = true
            print("Show topic selection")
        }
    }

    func closeTopicSelection() {
        isShowingTopicSelection = false
        print("Close topic selection")
    }

    func selectTopic(_ topic: LearningTopic) {
        isShowingTopicSelection = false
        print("Selected topic: \(topic.title)")
    }

    func openParentGate() {
        if let onParent {
            onParent()
        } else {
            print("Parent gate tapped")
        }
    }

    func openSettings() {
        if let onSettings {
            onSettings()
        } else {
            print("Settings tapped")
        }
    }

    func toggleMusic() {
        isMusicOn.toggle()
        print("Music is \(isMusicOn ? "on" : "off")")
    }

    func toggleSound() {
        isSoundOn.toggle()
        print("Sound is \(isSoundOn ? "on" : "off")")
    }
}

enum LearningTopic: String, CaseIterable, Identifiable {
    case splitNumber
    case combineNumber
    case numberBonds
    case practice

    var id: String { rawValue }

    var title: String {
        switch self {
        case .splitNumber:
            "Tách số"
        case .combineNumber:
            "Gộp số"
        case .numberBonds:
            "Number Bonds"
        case .practice:
            "Luyện tập"
        }
    }

    var subtitle: String {
        switch self {
        case .splitNumber:
            "Tách một số thành\nhai phần"
        case .combineNumber:
            "Gộp hai phần\nthành một số"
        case .numberBonds:
            "Tìm phần còn thiếu\nđể được một số"
        case .practice:
            "Làm bài ngẫu nhiên"
        }
    }

    var leadingText: String? {
        switch self {
        case .splitNumber:
            "1+3"
        case .numberBonds:
            "5"
        case .combineNumber, .practice:
            nil
        }
    }

    var iconName: String {
        switch self {
        case .splitNumber:
            "arrow.triangle.branch"
        case .combineNumber:
            "plus"
        case .numberBonds:
            "circle.fill"
        case .practice:
            "pencil"
        }
    }

    var colors: [Color] {
        switch self {
        case .splitNumber:
            [Color(red: 0.55, green: 0.92, blue: 0.12), Color(red: 0.14, green: 0.62, blue: 0.04)]
        case .combineNumber:
            [Color(red: 0.30, green: 0.82, blue: 1.00), Color(red: 0.03, green: 0.58, blue: 0.78)]
        case .numberBonds:
            [Color(red: 1.00, green: 0.72, blue: 0.11), Color(red: 1.00, green: 0.36, blue: 0.02)]
        case .practice:
            [Color(red: 1.00, green: 0.42, blue: 0.52), Color(red: 0.95, green: 0.18, blue: 0.31)]
        }
    }
}
