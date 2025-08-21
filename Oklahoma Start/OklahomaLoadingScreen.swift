import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Расширенная структура загрузки

struct OklahomaLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var pulse = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Фон: logo + затемнение
                Image("logo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .overlay(Color.black.opacity(0.45))

                VStack {
                    Spacer()
                    // Пульсирующий логотип
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: geo.size.width * 0.38)
                        .scaleEffect(pulse ? 1.02 : 0.82)
                        .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
                        .animation(
                            Animation.easeInOut(duration: 1.1).repeatForever(autoreverses: true),
                            value: pulse
                        )
                        .onAppear { pulse = true }
                        .padding(.bottom, 36)
                    // Прогрессбар и проценты
                    VStack(spacing: 14) {
                        Text("Loading \(progressPercentage)%")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                            .shadow(radius: 1)
                        OklahomaProgressBar(value: progress)
                            .frame(width: geo.size.width * 0.52, height: 10)
                    }
                    .padding(14)
                    .background(Color.black.opacity(0.22))
                    .cornerRadius(14)
                    .padding(.bottom, geo.size.height * 0.18)
                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
    }
}

// MARK: - Фоновые представления

struct OklahomaBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        Image("background")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Индикатор прогресса с анимацией

struct OklahomaProgressBar: View {
    let value: Double
    @State private var dustOffset: CGFloat = 0
    @State private var roadPulse: CGFloat = 1.0
    @State private var dustParticles: [DustParticle] = []
    @State private var roadStripes: [RoadStripe] = []

    var body: some View {
        GeometryReader { geometry in
            progressContainer(in: geometry)
                .onAppear {
                    startDustAnimation()
                    startRoadPulse()
                    generateDustParticles(width: geometry.size.width)
                    generateRoadStripes(width: geometry.size.width)
                }
        }
    }

    private func progressContainer(in geometry: GeometryProxy) -> some View {
        ZStack(alignment: .leading) {
            backgroundDesert(height: geometry.size.height)
            oklahomaRoad(in: geometry)
            dustStormOverlay(in: geometry)
            oilPumpEffect(in: geometry)
        }
    }

    private func backgroundDesert(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: height / 2)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "#8B4513"),  // Коричневый песок
                        Color(hex: "#CD853F"),  // Песчаник
                        Color(hex: "#D2691E"),  // Шоколадный
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: height)
            .overlay(
                RoundedRectangle(cornerRadius: height / 2)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "#DAA520").opacity(0.6),  // Золотистый
                                Color(hex: "#B8860B").opacity(0.4),  // Темно-золотистый
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 1.5
                    )
            )
            .shadow(color: Color(hex: "#8B4513").opacity(0.3), radius: 6, y: 3)
    }

    private func oklahomaRoad(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack {
            // Основная дорога - асфальт
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#2F4F4F"),  // Темный сланец
                            Color(hex: "#696969"),  // Серый асфальт
                            Color(hex: "#808080"),  // Светлый асфальт
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: width, height: height)
                .scaleEffect(roadPulse)
                .shadow(color: Color.black.opacity(0.4), radius: 8, y: 2)

            // Желтая разметка по центру
            RoundedRectangle(cornerRadius: 1)
                .fill(Color(hex: "#FFD700"))  // Золотисто-желтый
                .frame(width: width, height: height * 0.15)
                .overlay(
                    // Пунктирная линия
                    HStack(spacing: width * 0.05) {
                        ForEach(roadStripes.indices, id: \.self) { index in
                            if roadStripes[index].x <= width {
                                Rectangle()
                                    .fill(Color(hex: "#FFFF00"))
                                    .frame(width: width * 0.08, height: height * 0.1)
                                    .position(x: roadStripes[index].x, y: height * 0.075)
                                    .opacity(roadStripes[index].opacity)
                            }
                        }
                    }
                )

            // Эффект нефтяного блеска
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.clear,
                            Color(hex: "#000000").opacity(0.3),  // Черный нефтяной
                            Color(hex: "#1C1C1C").opacity(0.2),  // Темно-серый
                            Color.clear,
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: width * 0.4, height: height)
                .offset(x: dustOffset * width * 0.8)
                .clipped()
                .frame(width: width, height: height)
        }
        .animation(.easeInOut(duration: 0.4), value: value)
    }

    private func dustStormOverlay(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width

        return ZStack {
            ForEach(dustParticles.indices, id: \.self) { index in
                if dustParticles[index].x <= width + 20 {
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color(hex: "#DEB887").opacity(dustParticles[index].opacity),  // Burlywood
                                    Color(hex: "#D2691E").opacity(
                                        dustParticles[index].opacity * 0.5),  // Chocolate
                                    Color.clear,
                                ]),
                                center: .center,
                                startRadius: 0,
                                endRadius: dustParticles[index].size
                            )
                        )
                        .frame(
                            width: dustParticles[index].size * 2,
                            height: dustParticles[index].size * 2
                        )
                        .position(
                            x: dustParticles[index].x + dustOffset * 30, y: dustParticles[index].y
                        )
                        .opacity(dustParticles[index].opacity)
                }
            }
        }
    }

    private func oilPumpEffect(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack {
            // Нефтяные капли на конце прогресса
            if value > 0.1 {
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "#000000"),  // Черная нефть
                                Color(hex: "#2F2F2F"),  // Темно-серый
                                Color.clear,
                            ]),
                            center: .center,
                            startRadius: 0,
                            endRadius: height * 0.3
                        )
                    )
                    .frame(width: height * 0.6, height: height * 0.6)
                    .position(x: width, y: height * 0.5)
                    .scaleEffect(roadPulse)
                    .shadow(color: Color.black.opacity(0.6), radius: 4, x: 2, y: 2)
            }
        }
    }

    private func startDustAnimation() {
        withAnimation(Animation.linear(duration: 3.0).repeatForever(autoreverses: false)) {
            dustOffset = 1.0
        }
    }

    private func startRoadPulse() {
        withAnimation(Animation.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
            roadPulse = 1.03
        }
    }

    private func generateDustParticles(width: CGFloat) {
        dustParticles = (0..<25).map { _ in
            DustParticle(
                x: CGFloat.random(in: -10...width + 10),
                y: CGFloat.random(in: 1...9),
                size: CGFloat.random(in: 1.5...4.0),
                opacity: Double.random(in: 0.2...0.7)
            )
        }
    }

    private func generateRoadStripes(width: CGFloat) {
        let stripeCount = Int(width / 30) + 2
        roadStripes = (0..<stripeCount).map { index in
            RoadStripe(
                x: CGFloat(index) * 30,
                opacity: Double.random(in: 0.7...1.0)
            )
        }
    }
}

private struct DustParticle {
    let x: CGFloat
    let y: CGFloat
    let size: CGFloat
    let opacity: Double
}

private struct RoadStripe {
    let x: CGFloat
    let opacity: Double
}

// MARK: - Превью

#Preview("Vertical") {
    OklahomaLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    OklahomaLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}
