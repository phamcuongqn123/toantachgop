import SwiftUI

struct SplitLessonView: View {
    @StateObject private var viewModel: SplitLessonViewModel
    var onBack: (() -> Void)?
    var onFinish: ((Int) -> Void)?

    init(
        viewModel: SplitLessonViewModel = SplitLessonViewModel(),
        onBack: (() -> Void)? = nil,
        onFinish: ((Int) -> Void)? = nil
    ) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.onBack = onBack
        self.onFinish = onFinish
    }

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let safeTop = geometry.safeAreaInsets.top
            let safeBottom = geometry.safeAreaInsets.bottom
            let isCompact = size.height < 740
            let horizontalPadding = max(16, min(size.width * 0.05, 24))

            ZStack {
                Image("bg_home")
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .clipped()
                    .ignoresSafeArea()

                Color.white.opacity(0.28)
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: isCompact ? 12 : 16) {
                        HeaderView(
                            starCount: viewModel.starCount,
                            onBack: onBack
                        )

                        ProgressDotsView(
                            currentIndex: viewModel.currentQuestionIndex,
                            totalQuestions: viewModel.totalQuestionCount
                        )

                        QuestionCardView(
                            question: viewModel.currentQuestion,
                            selectedAnswer: viewModel.selectedAnswer,
                            maxWidth: size.width - horizontalPadding * 2
                        )

                        AnswerChoicesView(
                            choices: viewModel.currentQuestion.choices,
                            selectedAnswer: viewModel.selectedAnswer,
                            onSelect: viewModel.selectAnswer
                        )

                        if viewModel.showHint || (!viewModel.showResult && !viewModel.message.isEmpty) {
                            Text(viewModel.message)
                                .font(.system(size: 17, weight: .bold, design: .rounded))
                                .foregroundStyle(Color(red: 0.12, green: 0.28, blue: 0.58))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .frame(maxWidth: .infinity)
                                .background(.white.opacity(0.88), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
                        }

                        ActionButtonsView(
                            onHint: viewModel.showHintMessage,
                            onCheck: viewModel.checkAnswer
                        )
                    }
                    .padding(.horizontal, horizontalPadding)
                    .padding(.top, safeTop + 12)
                    .padding(.bottom, safeBottom + 22)
                    .frame(minHeight: size.height, alignment: .top)
                }

                if viewModel.showResult {
                    Color.black.opacity(0.22)
                        .ignoresSafeArea()
                        .transition(.opacity)

                    ResultPopupView(
                        isCorrect: viewModel.isCorrect,
                        message: viewModel.message,
                        buttonTitle: viewModel.isCorrect ? "Câu tiếp theo" : "Thử lại",
                        action: handlePopupAction
                    )
                    .padding(.horizontal, 26)
                    .transition(.scale(scale: 0.82).combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.28, dampingFraction: 0.72), value: viewModel.showResult)
        }
        .ignoresSafeArea(.all)
    }

    private func handlePopupAction() {
        if viewModel.isCorrect {
            let isLastQuestion = viewModel.currentQuestionIndex + 1 >= viewModel.questions.count
            let finalStars = viewModel.starCount
            viewModel.nextQuestion()

            if isLastQuestion {
                onFinish?(finalStars)
            }
        } else {
            viewModel.retryQuestion()
        }
    }
}

private struct HeaderView: View {
    let starCount: Int
    let onBack: (() -> Void)?

    var body: some View {
        HStack {
            Button {
                onBack?()
            } label: {
                Image("btn_back")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 48, height: 48)
            }
            .buttonStyle(ScalePressButtonStyle())

            Spacer()

            HStack(spacing: 7) {
                Image("icon_star")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 28, height: 28)

                Text("\(starCount)")
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color(red: 0.18, green: 0.31, blue: 0.58))
                    .monospacedDigit()
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
            .background(.white.opacity(0.86), in: Capsule())
            .overlay(Capsule().stroke(.white.opacity(0.95), lineWidth: 2))
            .shadow(color: .black.opacity(0.10), radius: 6, x: 0, y: 3)
        }
    }
}

private struct ProgressDotsView: View {
    let currentIndex: Int
    let totalQuestions: Int

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Cấp độ 1")
                    .font(.system(size: 21, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color(red: 0.07, green: 0.30, blue: 0.63))

                Spacer()

                Text("Câu \(min(currentIndex + 1, totalQuestions))/\(totalQuestions)")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(red: 0.10, green: 0.42, blue: 0.84))
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(.white.opacity(0.72))

                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.27, green: 0.74, blue: 1.00),
                                    Color(red: 0.21, green: 0.90, blue: 0.36)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * progress)
                }
            }
            .frame(height: 14)
            .overlay(Capsule().stroke(.white.opacity(0.9), lineWidth: 2))
        }
        .padding(14)
        .background(.white.opacity(0.62), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var progress: CGFloat {
        guard totalQuestions > 0 else { return 0 }
        return CGFloat(min(currentIndex + 1, totalQuestions)) / CGFloat(totalQuestions)
    }
}

private struct QuestionCardView: View {
    let question: SplitQuestion
    let selectedAnswer: Int?
    let maxWidth: CGFloat

    var body: some View {
        VStack(spacing: 16) {
            Text("Tách \(question.total) quả táo thành 2 nhóm")
                .font(.system(size: titleSize, weight: .heavy, design: .rounded))
                .foregroundStyle(Color(red: 0.14, green: 0.31, blue: 0.62))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.78)
                .lineLimit(2)

            AppleWrapView(count: question.total, appleSize: 34, maxWidth: maxWidth - 44)

            BasketGroupView(
                leftPart: question.leftPart,
                rightPart: selectedAnswer,
                total: question.total,
                maxWidth: maxWidth - 44
            )
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity)
        .background(.white.opacity(0.95), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white, lineWidth: 3)
        )
        .shadow(color: .black.opacity(0.14), radius: 12, x: 0, y: 7)
    }

    private var titleSize: CGFloat {
        maxWidth < 360 ? 22 : 24
    }
}

private struct AppleWrapView: View {
    let count: Int
    let appleSize: CGFloat
    let maxWidth: CGFloat

    var body: some View {
        let columns = max(1, Int(maxWidth / (appleSize + 8)))

        LazyVGrid(
            columns: Array(repeating: GridItem(.fixed(appleSize), spacing: 8), count: min(count, columns)),
            spacing: 8
        ) {
            ForEach(0..<count, id: \.self) { _ in
                Image("prop_apple")
                    .resizable()
                    .scaledToFit()
                    .frame(width: appleSize, height: appleSize)
            }
        }
        .frame(maxWidth: CGFloat(min(count, columns)) * appleSize + CGFloat(max(0, min(count, columns) - 1)) * 8)
        .padding(.vertical, 4)
    }
}

private struct BasketGroupView: View {
    let leftPart: Int
    let rightPart: Int?
    let total: Int
    let maxWidth: CGFloat

    var body: some View {
        let basketWidth = min(maxWidth * 0.27, 98)
        let equationFont = maxWidth < 330 ? 24.0 : 30.0

        HStack(alignment: .center, spacing: maxWidth < 330 ? 8 : 12) {
            BasketView(count: leftPart, label: "\(leftPart)", basketWidth: basketWidth)

            Text("+")
                .font(.system(size: equationFont, weight: .heavy, design: .rounded))
                .foregroundStyle(Color(red: 0.20, green: 0.47, blue: 0.84))

            BasketView(
                count: rightPart ?? 0,
                label: rightPart.map(String.init) ?? "?",
                basketWidth: basketWidth
            )

            Text("=")
                .font(.system(size: equationFont, weight: .heavy, design: .rounded))
                .foregroundStyle(Color(red: 0.20, green: 0.47, blue: 0.84))

            Text("\(total)")
                .font(.system(size: equationFont, weight: .black, design: .rounded))
                .foregroundStyle(Color(red: 1.00, green: 0.39, blue: 0.18))
                .frame(minWidth: 30)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 2)
    }
}

private struct BasketView: View {
    let count: Int
    let label: String
    let basketWidth: CGFloat

    var body: some View {
        VStack(spacing: 2) {
            AppleMiniPileView(count: count)
                .frame(width: basketWidth, height: 48)

            ZStack {
                Image("prop_basket")
                    .resizable()
                    .scaledToFit()
                    .frame(width: basketWidth, height: basketWidth * 0.76)

                Text(label)
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.25), radius: 2, x: 0, y: 1)
                    .offset(y: basketWidth * 0.06)
            }
        }
        .frame(width: basketWidth, height: basketWidth + 52)
    }
}

private struct AppleMiniPileView: View {
    let count: Int

    var body: some View {
        ZStack {
            ForEach(0..<count, id: \.self) { index in
                Image("prop_apple")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .offset(offset(for: index))
            }
        }
    }

    private func offset(for index: Int) -> CGSize {
        let positions: [CGSize] = [
            CGSize(width: 0, height: 12),
            CGSize(width: -16, height: 5),
            CGSize(width: 16, height: 5),
            CGSize(width: -8, height: -8),
            CGSize(width: 8, height: -8),
            CGSize(width: -24, height: 16),
            CGSize(width: 24, height: 16),
            CGSize(width: 0, height: -21),
            CGSize(width: -18, height: -18),
            CGSize(width: 18, height: -18)
        ]

        return positions[index % positions.count]
    }
}

private struct AnswerChoicesView: View {
    let choices: [Int]
    let selectedAnswer: Int?
    let onSelect: (Int) -> Void

    var body: some View {
        HStack(spacing: 12) {
            ForEach(choices, id: \.self) { choice in
                AnswerButton(
                    answer: choice,
                    isSelected: selectedAnswer == choice
                ) {
                    onSelect(choice)
                }
            }
        }
    }
}

private struct AnswerButton: View {
    let answer: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("\(answer)")
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundStyle(isSelected ? .white : Color(red: 0.12, green: 0.32, blue: 0.66))
                .frame(maxWidth: .infinity)
                .frame(height: 62)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(isSelected ? Color(red: 0.16, green: 0.55, blue: 1.00) : .white)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(isSelected ? Color(red: 0.06, green: 0.33, blue: 0.84) : Color.white, lineWidth: 3)
                )
                .shadow(color: .black.opacity(isSelected ? 0.18 : 0.10), radius: 7, x: 0, y: 4)
        }
        .buttonStyle(ScalePressButtonStyle())
        .animation(.spring(response: 0.24, dampingFraction: 0.62), value: isSelected)
    }
}

private struct ActionButtonsView: View {
    let onHint: () -> Void
    let onCheck: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            ActionButton(
                title: "💡 Gợi ý",
                colors: [
                    Color(red: 1.00, green: 0.82, blue: 0.18),
                    Color(red: 1.00, green: 0.55, blue: 0.06)
                ],
                action: onHint
            )

            ActionButton(
                title: "✅ Kiểm tra",
                colors: [
                    Color(red: 0.31, green: 0.86, blue: 0.34),
                    Color(red: 0.08, green: 0.63, blue: 0.20)
                ],
                action: onCheck
            )
        }
    }
}

private struct ActionButton: View {
    let title: String
    let colors: [Color]
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 17, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 52)
                .padding(.horizontal, 8)
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(.white.opacity(0.70), lineWidth: 2)
                )
                .shadow(color: .black.opacity(0.16), radius: 7, x: 0, y: 4)
        }
        .buttonStyle(ScalePressButtonStyle())
    }
}

private struct ResultPopupView: View {
    let isCorrect: Bool
    let message: String
    let buttonTitle: String
    let action: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Text(isCorrect ? "😊" : "🙂")
                .font(.system(size: 58))

            Text(isCorrect ? "Tuyệt vời!" : "Con thử lại nhé!")
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundStyle(isCorrect ? Color(red: 0.04, green: 0.46, blue: 0.22) : Color(red: 0.72, green: 0.31, blue: 0.03))
                .multilineTextAlignment(.center)

            Text(message)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(Color(red: 0.18, green: 0.27, blue: 0.44))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Button(action: action) {
                Text(buttonTitle)
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 54)
                    .background(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(isCorrect ? Color(red: 0.16, green: 0.69, blue: 0.28) : Color(red: 1.00, green: 0.48, blue: 0.13))
                    )
                    .shadow(color: .black.opacity(0.15), radius: 7, x: 0, y: 4)
            }
            .buttonStyle(ScalePressButtonStyle())
            .padding(.top, 4)
        }
        .padding(24)
        .frame(maxWidth: 340)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(isCorrect ? Color(red: 0.82, green: 1.00, blue: 0.84) : Color(red: 1.00, green: 0.88, blue: 0.70))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(.white, lineWidth: 4)
        )
        .shadow(color: .black.opacity(0.22), radius: 18, x: 0, y: 10)
    }
}

private struct ScalePressButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.spring(response: 0.18, dampingFraction: 0.58), value: configuration.isPressed)
    }
}

#Preview {
    SplitLessonView()
}
