import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel: HomeViewModel
    @State private var didAppear = false
    @State private var pulsingButtonIndex = 0

    init(viewModel: HomeViewModel = HomeViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let safeTop = geometry.safeAreaInsets.top
            let safeBottom = geometry.safeAreaInsets.bottom
            let isCompact = size.height < 760
            let titleScale = min(size.width / 390, 1.04)
            let buttonWidth = min(size.width * 0.43, 176)
            let secondaryButtonWidth = min(size.width * 0.42, 168)

            ZStack {
                Color(red: 0.50, green: 0.86, blue: 0.12)
                    .ignoresSafeArea()

                Image("bg_home")
                    .resizable()
                    .scaledToFit()
                    .frame(width: size.width, height: size.height)
                    .ignoresSafeArea()

                LinearGradient(
                    colors: [
                        Color.white.opacity(0.06),
                        Color.clear,
                        Color.green.opacity(0.08)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: isCompact ? 8 : 10) {
                    TitleLogoView()
                        .frame(width: min(size.width * 0.74, 300))
                        .scaleEffect(didAppear ? titleScale : 0.76)
                        .opacity(didAppear ? 1 : 0)
                        .animation(.spring(response: 0.62, dampingFraction: 0.70), value: didAppear)
                        .padding(.top, max(safeTop + 70, size.height * 0.085))

                    Text("Học mà chơi - Chơi mà giỏi")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color(red: 0.07, green: 0.22, blue: 0.48))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .shadow(color: .white.opacity(0.95), radius: 2, x: 0, y: 1)
                        .padding(.top, isCompact ? 0 : 2)

                    Spacer(minLength: 0)
                }
                .frame(width: size.width, height: size.height, alignment: .top)

                CloudFloatingView(
                    width: size.width,
                    yPosition: size.height * 0.435,
                    imageWidth: min(size.width * 0.28, 120),
                    duration: 15,
                    opacity: 0.70
                )
                .allowsHitTesting(false)
                .zIndex(1)

                VStack(spacing: isCompact ? 24 : 30) {
                    CartoonMenuButton(
                        title: "BẮT ĐẦU",
                        systemName: nil,
                        gradient: [
                            Color(red: 0.62, green: 0.94, blue: 0.08),
                            Color(red: 0.18, green: 0.67, blue: 0.02)
                        ],
                        borderColor: Color(red: 0.08, green: 0.42, blue: 0.02),
                        width: buttonWidth,
                        isPulsing: pulsingButtonIndex == 0,
                        action: viewModel.startGame
                    )

                    CartoonMenuButton(
                        title: "PHỤ HUYNH",
                        systemName: nil,
                        gradient: [
                            Color(red: 1.00, green: 0.74, blue: 0.10),
                            Color(red: 0.96, green: 0.43, blue: 0.02)
                        ],
                        borderColor: Color(red: 0.65, green: 0.28, blue: 0.02),
                        width: secondaryButtonWidth,
                        isPulsing: pulsingButtonIndex == 1,
                        action: viewModel.openParentGate
                    )

                    CartoonMenuButton(
                        title: "CÀI ĐẶT",
                        systemName: "gearshape.fill",
                        gradient: [
                            Color(red: 0.24, green: 0.73, blue: 1.00),
                            Color(red: 0.02, green: 0.34, blue: 0.87)
                        ],
                        borderColor: Color(red: 0.01, green: 0.22, blue: 0.62),
                        width: secondaryButtonWidth,
                        isPulsing: pulsingButtonIndex == 2,
                        action: viewModel.openSettings
                    )
                }
                .position(x: size.width * 0.50, y: size.height * 0.575)
                .zIndex(3)

                StarCounterView(starCount: viewModel.starCount, compact: true)
                    .position(x: size.width - 58, y: max(safeTop + 74, size.height * 0.09))
                    .zIndex(5)

                HStack(spacing: 10) {
                    RoundSymbolButton(
                        systemName: "music.note",
                        color: Color(red: 0.98, green: 0.20, blue: 0.55),
                        isOn: viewModel.isMusicOn,
                        action: viewModel.toggleMusic
                    )

                    RoundSymbolButton(
                        systemName: "speaker.wave.2.fill",
                        color: Color(red: 0.23, green: 0.62, blue: 0.98),
                        isOn: viewModel.isSoundOn,
                        action: viewModel.toggleSound
                    )
                }
                .position(x: size.width - 70, y: size.height - max(safeBottom + 40, 54))
                .zIndex(5)

                if viewModel.isShowingTopicSelection {
                    TopicSelectionOverlay(
                        topics: LearningTopic.allCases,
                        starCount: viewModel.starCount,
                        onSelect: viewModel.selectTopic,
                        onClose: viewModel.closeTopicSelection
                    )
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.86).combined(with: .opacity),
                        removal: .scale(scale: 0.92).combined(with: .opacity)
                    ))
                    .zIndex(20)
                }
            }
            .frame(width: size.width, height: size.height)
            .ignoresSafeArea(.all)
            .animation(.spring(response: 0.34, dampingFraction: 0.72), value: viewModel.isShowingTopicSelection)
            .onAppear {
                didAppear = true
                startMenuPulseLoop()
            }
        }
        .ignoresSafeArea(.all)
    }

    private func startMenuPulseLoop() {
        Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(850))
                withAnimation(.spring(response: 0.28, dampingFraction: 0.48)) {
                    pulsingButtonIndex = (pulsingButtonIndex + 1) % 3
                }
            }
        }
    }
}

struct TopicSelectionOverlay: View {
    let topics: [LearningTopic]
    let starCount: Int
    let onSelect: (LearningTopic) -> Void
    let onClose: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let safeTop = geometry.safeAreaInsets.top
            let buttonWidth = min(size.width * 0.80, 306)
            let topBarTop = max(safeTop + 34, 58)
            let titleTop = topBarTop + 17
            let listDrop = min(max(size.height * 0.16, 126), 168)
            let listTop = max(safeTop + 104, 122) + listDrop

            ZStack {
                Color(red: 0.60, green: 0.88, blue: 1.00)
                    .ignoresSafeArea()

                Image("bgstart")
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .clipped()
                    .ignoresSafeArea()

                LinearGradient(
                    colors: [
                        Color.white.opacity(0.10),
                        Color.clear,
                        Color.black.opacity(0.06)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack {
                    HStack {
                        Button(action: onClose) {
                            Image(systemName: "arrow.left")
                                .font(.system(size: 17, weight: .heavy))
                                .foregroundStyle(Color(red: 0.10, green: 0.42, blue: 0.84))
                                .frame(width: 34, height: 34)
                                .background(
                                    Circle()
                                        .fill(.white.opacity(0.92))
                                        .overlay(Circle().stroke(Color(red: 0.72, green: 0.88, blue: 1.00), lineWidth: 2))
                                )
                                .shadow(color: .black.opacity(0.12), radius: 4, x: 0, y: 2)
                        }
                        .buttonStyle(PressableScaleButtonStyle())

                        Spacer()

                        StarCounterView(starCount: starCount, compact: true)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, topBarTop)

                    Spacer()
                }

                Text("Chọn chủ đề")
                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color(red: 0.10, green: 0.14, blue: 0.22))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .shadow(color: .white.opacity(0.80), radius: 2, x: 0, y: 1)
                    .position(x: size.width * 0.50, y: titleTop)

                VStack(spacing: 14) {
                    VStack(spacing: 12) {
                        ForEach(topics) { topic in
                            TopicOptionButton(topic: topic, width: buttonWidth) {
                                onSelect(topic)
                            }
                        }
                    }
                }
                .padding(.top, listTop)
                .frame(width: size.width, height: size.height, alignment: .top)
            }
            .frame(width: size.width, height: size.height)
            .ignoresSafeArea(.all)
        }
        .ignoresSafeArea(.all)
    }
}

struct TopicOptionButton: View {
    let topic: LearningTopic
    let width: CGFloat
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                topicIcon
                    .frame(width: 60, height: 60)

                VStack(alignment: .leading, spacing: 3) {
                    Text(topic.title)
                        .font(.system(size: 19, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)

                    Text(topic.subtitle)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.94))
                        .lineLimit(2)
                        .minimumScaleFactor(0.78)
                }

                Spacer()
            }
            .padding(.leading, 13)
            .padding(.trailing, 16)
            .frame(width: width)
            .frame(height: 74)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(LinearGradient(colors: topic.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
            )
            .overlay(alignment: .top) {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(.white.opacity(0.18))
                    .frame(height: 22)
                    .padding(.horizontal, 4)
                    .padding(.top, 4)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(.white.opacity(0.58), lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.18), radius: 5, x: 0, y: 3)
        }
        .buttonStyle(PressableScaleButtonStyle())
    }

    @ViewBuilder
    private var topicIcon: some View {
        if let text = topic.leadingText {
            if topic == .splitNumber {
                VStack(spacing: -2) {
                    Image(systemName: topic.iconName)
                        .font(.system(size: 18, weight: .heavy))
                    Text(text)
                        .font(.system(size: 24, weight: .heavy, design: .rounded))
                }
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.12), radius: 2, x: 0, y: 1)
            } else {
                Text(text)
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color(red: 0.08, green: 0.12, blue: 0.22))
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(.white)
                            .shadow(color: .black.opacity(0.15), radius: 3, x: 0, y: 2)
                    )
            }
        } else {
            Image(systemName: topic.iconName)
                .font(.system(size: 34, weight: .heavy))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.12), radius: 2, x: 0, y: 1)
        }
    }
}

private struct HomePosterView: View {
    @ObservedObject var viewModel: HomeViewModel
    let didAppear: Bool
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        ZStack {
            Image("bg_home")
                .resizable()
                .scaledToFill()
                .frame(width: width, height: height)
                .clipped()

            LinearGradient(
                colors: [
                    Color.white.opacity(0.08),
                    Color.clear,
                    Color.green.opacity(0.08)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Text("PHẦN MỀM HỌC TOÁN")
                .font(.system(size: width * 0.035, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, width * 0.05)
                .padding(.vertical, height * 0.006)
                .background(Color(red: 0.12, green: 0.48, blue: 0.82), in: Capsule())
                .position(x: width * 0.50, y: height * 0.015)

            CloudFloatingView(
                width: width,
                yPosition: height * 0.18,
                imageWidth: width * 0.22,
                duration: 18,
                opacity: 0.70
            )
            .allowsHitTesting(false)

            TitleLogoView()
                .frame(width: width * 0.74)
                .scaleEffect(didAppear ? width / 390 : 0.75)
                .opacity(didAppear ? 1 : 0)
                .position(x: width * 0.50, y: height * 0.19)
                .animation(.spring(response: 0.62, dampingFraction: 0.70), value: didAppear)

            Text("Học mà chơi - Chơi mà giỏi")
                .font(.system(size: width * 0.043, weight: .semibold, design: .rounded))
                .foregroundStyle(Color(red: 0.07, green: 0.22, blue: 0.48))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .shadow(color: .white.opacity(0.85), radius: 2, x: 0, y: 1)
                .position(x: width * 0.50, y: height * 0.405)

            Image("char_bunny")
                .resizable()
                .scaledToFit()
                .frame(height: height * 0.36)
                .shadow(color: .black.opacity(0.22), radius: 5, x: 0, y: 4)
                .position(
                    x: didAppear ? width * 0.21 : -width * 0.20,
                    y: height * 0.705
                )
                .animation(.spring(response: 0.72, dampingFraction: 0.74).delay(0.08), value: didAppear)

            Image("char_bear")
                .resizable()
                .scaledToFit()
                .frame(height: height * 0.31)
                .shadow(color: .black.opacity(0.22), radius: 5, x: 0, y: 4)
                .position(
                    x: didAppear ? width * 0.79 : width * 1.18,
                    y: height * 0.705
                )
                .animation(.spring(response: 0.72, dampingFraction: 0.74).delay(0.12), value: didAppear)

            VStack(spacing: height * 0.018) {
                PressableImageButton(
                    imageName: "btn_start",
                    width: width * 0.42,
                    pulse: true,
                    action: viewModel.startGame
                )

                ParentImageButton(
                    width: width * 0.40,
                    action: viewModel.openParentGate
                )

                PressableImageButton(
                    imageName: "btn_setting",
                    width: width * 0.40,
                    action: viewModel.openSettings
                )
            }
            .position(x: width * 0.50, y: height * 0.635)
            .zIndex(3)

            StarCounterView(starCount: viewModel.starCount, compact: true)
                .position(x: width * 0.86, y: height * 0.075)
                .zIndex(4)

            HStack(spacing: width * 0.022) {
                ToggleIconButton(
                    imageName: "icon_music",
                    isOn: viewModel.isMusicOn,
                    size: width * 0.14,
                    action: viewModel.toggleMusic
                )

                ToggleIconButton(
                    imageName: "icon_sound",
                    isOn: viewModel.isSoundOn,
                    size: width * 0.14,
                    action: viewModel.toggleSound
                )
            }
            .position(x: width * 0.83, y: height * 0.925)
            .zIndex(4)
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: width * 0.055, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: width * 0.055, style: .continuous)
                .stroke(.white.opacity(0.75), lineWidth: 1)
        )
    }
}

struct PressableImageButton: View {
    let imageName: String
    let width: CGFloat
    var croppedHeightRatio: CGFloat? = nil
    var pulse: Bool = false
    let action: () -> Void

    @State private var isPulsing = false

    var body: some View {
        Button(action: action) {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(width: width)
                .frame(width: width, height: croppedHeightRatio.map { width * $0 })
                .clipped()
                .scaleEffect(pulse && isPulsing ? 1.045 : 1)
                .shadow(color: .black.opacity(0.18), radius: 7, x: 0, y: 5)
        }
        .buttonStyle(PressableScaleButtonStyle())
        .onAppear {
            guard pulse else { return }
            withAnimation(.easeInOut(duration: 0.82).repeatForever(autoreverses: true)) {
                isPulsing = true
            }
        }
    }
}

struct CartoonMenuButton: View {
    let title: String
    let systemName: String?
    let gradient: [Color]
    let borderColor: Color
    let width: CGFloat
    var isPulsing: Bool = false
    let action: () -> Void

    private var height: CGFloat {
        width * 0.32
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: width * 0.05) {
                if let systemName {
                    Image(systemName: systemName)
                        .font(.system(size: width * 0.16, weight: .heavy))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.25), radius: 1, x: 0, y: 2)
                }

                Text(title)
                    .font(.system(size: width * 0.145, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
                    .shadow(color: .black.opacity(0.28), radius: 1, x: 0, y: 3)
            }
            .frame(width: width, height: height)
            .background(
                ZStack(alignment: .top) {
                    Capsule()
                        .fill(LinearGradient(colors: gradient, startPoint: .top, endPoint: .bottom))

                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [.white.opacity(0.58), .white.opacity(0.04)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(height: height * 0.42)
                        .padding(.horizontal, width * 0.06)
                        .padding(.top, height * 0.08)
                }
            )
            .overlay(
                Capsule()
                    .stroke(borderColor, lineWidth: max(3, width * 0.025))
            )
            .overlay(
                Capsule()
                    .stroke(.white.opacity(0.28), lineWidth: 2)
                    .padding(4)
            )
            .scaleEffect(isPulsing ? 1.055 : 1)
            .shadow(color: .black.opacity(0.22), radius: 7, x: 0, y: 5)
        }
        .buttonStyle(PressableScaleButtonStyle())
        .animation(.spring(response: 0.28, dampingFraction: 0.48), value: isPulsing)
    }
}

struct ParentImageButton: View {
    let width: CGFloat
    var croppedHeightRatio: CGFloat? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image("btn_parent")
                .resizable()
                .scaledToFit()
                .frame(width: width)
                .frame(width: width, height: croppedHeightRatio.map { width * $0 })
                .clipped()
            .shadow(color: .black.opacity(0.18), radius: 7, x: 0, y: 5)
        }
        .buttonStyle(PressableScaleButtonStyle())
    }
}

struct StarCounterView: View {
    let starCount: Int
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 6) {
            Image("icon_star")
                .resizable()
                .scaledToFit()
                .frame(width: compact ? 22 : 34, height: compact ? 22 : 34)

            Text("\(starCount)")
                .font(.system(size: compact ? 15 : 21, weight: .heavy, design: .rounded))
                .foregroundStyle(Color(red: 0.92, green: 0.46, blue: 0.05))
                .monospacedDigit()
                .shadow(color: .white.opacity(0.8), radius: 1, x: 0, y: 1)
        }
        .padding(.leading, compact ? 7 : 10)
        .padding(.trailing, compact ? 10 : 14)
        .padding(.vertical, compact ? 4 : 7)
        .background(.white.opacity(0.78), in: Capsule())
        .shadow(color: .black.opacity(0.14), radius: 7, x: 0, y: 4)
    }
}

struct TitleLogoView: View {
    @State private var isBobbing = false

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 5) {
                colorfulLetter("T", color: Color(red: 0.05, green: 0.61, blue: 0.86))
                colorfulLetter("O", color: Color(red: 1.00, green: 0.30, blue: 0.58))
                colorfulLetter("Á", color: Color(red: 1.00, green: 0.58, blue: 0.10))
                colorfulLetter("N", color: Color(red: 0.20, green: 0.70, blue: 0.25))
            }

            outlinedText(
                "TÁCH GỘP",
                size: 43,
                color: Color(red: 0.53, green: 0.24, blue: 0.86)
            )

            Text("CHO BÉ")
                .font(.system(size: 25, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 20)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(Color(red: 1.00, green: 0.32, blue: 0.58))
                        .shadow(color: .white.opacity(0.95), radius: 0, x: 0, y: 2)
                )
                .shadow(color: .black.opacity(0.12), radius: 4, x: 0, y: 3)
        }
        .offset(y: isBobbing ? -3 : 3)
        .animation(.easeInOut(duration: 1.35).repeatForever(autoreverses: true), value: isBobbing)
        .onAppear {
            isBobbing = true
        }
    }

    private func colorfulLetter(_ letter: String, color: Color) -> some View {
        outlinedText(letter, size: 48, color: color)
    }

    private func outlinedText(_ text: String, size: CGFloat, color: Color) -> some View {
        Text(text)
            .font(.system(size: size, weight: .heavy, design: .rounded))
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.72)
            .shadow(color: .white, radius: 0, x: 2, y: 0)
            .shadow(color: .white, radius: 0, x: -2, y: 0)
            .shadow(color: .white, radius: 0, x: 0, y: 2)
            .shadow(color: .white, radius: 0, x: 0, y: -2)
            .shadow(color: .white.opacity(0.85), radius: 4, x: 0, y: 2)
    }
}

struct ToggleIconButton: View {
    let imageName: String
    let isOn: Bool
    var size: CGFloat = 52
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .opacity(isOn ? 1 : 0.45)
                .background(
                    Circle()
                        .fill(.white.opacity(0.34))
                        .shadow(color: .black.opacity(0.12), radius: 5, x: 0, y: 4)
                )
        }
        .buttonStyle(PressableScaleButtonStyle())
        .animation(.spring(response: 0.28, dampingFraction: 0.62), value: isOn)
    }
}

struct RoundSymbolButton: View {
    let systemName: String
    let color: Color
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 22, weight: .heavy))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(
                    Circle()
                        .fill(color.gradient)
                        .overlay(
                            Circle()
                                .stroke(.white.opacity(0.72), lineWidth: 2)
                        )
                )
                .opacity(isOn ? 1 : 0.45)
                .shadow(color: .black.opacity(0.20), radius: 6, x: 0, y: 4)
        }
        .buttonStyle(PressableScaleButtonStyle())
        .animation(.spring(response: 0.28, dampingFraction: 0.62), value: isOn)
    }
}

struct CloudFloatingView: View {
    let width: CGFloat
    let yPosition: CGFloat
    let imageWidth: CGFloat
    var duration: Double = 18
    var delay: Double = 0
    var opacity: Double = 0.88

    @State private var isMoving = false

    var body: some View {
        Image("prop_cloud")
            .resizable()
            .scaledToFit()
            .frame(width: imageWidth)
            .opacity(opacity)
            .offset(x: isMoving ? width * 0.68 : -width * 0.68, y: yPosition - 34)
            .animation(
                .linear(duration: duration)
                .delay(delay)
                .repeatForever(autoreverses: false),
                value: isMoving
            )
            .onAppear {
                isMoving = true
            }
    }
}

private struct DecorativeGroundProps: View {
    let width: CGFloat
    let height: CGFloat
    let safeBottom: CGFloat
    let didAppear: Bool

    var body: some View {
        ZStack {
            Image("prop_flower")
                .resizable()
                .scaledToFit()
                .frame(width: min(width * 0.13, 54))
                .offset(x: -width * 0.40, y: height * 0.39)

            Image("prop_flower")
                .resizable()
                .scaledToFit()
                .frame(width: min(width * 0.10, 42))
                .rotationEffect(.degrees(-8))
                .offset(x: width * 0.40, y: height * 0.38)

            Image("prop_basket")
                .resizable()
                .scaledToFit()
                .frame(width: min(width * 0.39, 150))
                .scaleEffect(didAppear ? 1 : 0.64)
                .shadow(color: .black.opacity(0.18), radius: 8, x: 0, y: 6)
                .offset(y: height * 0.39)
                .animation(.spring(response: 0.58, dampingFraction: 0.58).delay(0.28), value: didAppear)

            Image("prop_apple")
                .resizable()
                .scaledToFit()
                .frame(width: 45)
                .rotationEffect(.degrees(-10))
                .offset(x: width * 0.19, y: height * 0.42)
                .scaleEffect(didAppear ? 1 : 0.5)
                .animation(.spring(response: 0.52, dampingFraction: 0.56).delay(0.38), value: didAppear)
        }
        .frame(width: width, height: height)
        .padding(.bottom, safeBottom)
    }
}

private struct PressableScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(response: 0.22, dampingFraction: 0.60), value: configuration.isPressed)
    }
}

#Preview {
    HomeView()
}
