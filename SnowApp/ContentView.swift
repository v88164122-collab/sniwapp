import SwiftUI
import Combine

// Модель снежинки
struct Snowflake: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var speed: CGFloat
    var drift: CGFloat
    var opacity: Double
}

// Режимы скорости
enum SnowIntensity: String, CaseIterable {
    case light = "Лёгкий"
    case normal = "Обычный"
    case blizzard = "Метель"
    
    var spawnRate: Int {
        switch self {
        case .light: return 1
        case .normal: return 3
        case .blizzard: return 7
        }
    }
    
    var speedMultiplier: CGFloat {
        switch self {
        case .light: return 0.6
        case .normal: return 1.0
        case .blizzard: return 2.2
        }
    }
    
    var driftAccumulation: CGFloat {
        switch self {
        case .light: return 0.015
        case .normal: return 0.04
        case .blizzard: return 0.12
        }
    }
}

struct ContentView: View {
    // Настройки с вашего скриншота
    @State private var isSnowing = true
    @State private var intensity: SnowIntensity = .normal
    @State private var showDrifts = true
    @State private var showGarland = true
    @State private var showSnowplow = true
    @State private var showSnowman = true
    
    // Состояние анимаций
    @State private var snowflakes: [Snowflake] = []
    @State private var driftHeight: CGFloat = 6.0
    @State private var plowX: CGFloat = -60
    @State private var isPlowing = false
    @State private var snowmanParts: Int = 3 // 1 - ком, 2 - два, 3 - полный снеговик
    @State private var garlandTick = false
    
    let timer = Timer.publish(every: 0.03, on: .main, in: .common).autoconnect()
    let garlandTimer = Timer.publish(every: 0.6, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Тёмный фон iOS
                Color.black.ignoresSafeArea()
                
                // 1. Слой снежинок на фоне
                ForEach(snowflakes) { flake in
                    Circle()
                        .fill(Color.white.opacity(flake.opacity))
                        .frame(width: flake.size, height: flake.size)
                        .position(x: flake.x, y: flake.y)
                }
                
                // Основной интерфейс настроек
                VStack(spacing: 16) {
                    // 2. Гирлянда сверху
                    if showGarland {
                        GarlandView(tick: garlandTick)
                            .frame(height: 24)
                            .padding(.top, 4)
                    } else {
                        Spacer().frame(height: 24)
                    }
                    
                    Text("Снег")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    // Верхняя карточка с описанием
                    VStack(alignment: .leading, spacing: 10) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(LinearGradient(colors: [.blue, .cyan], startPoint: .top, endPoint: .bottom))
                                .frame(width: 48, height: 48)
                            Image(systemName: "snowflake")
                                .font(.title2.bold())
                                .foregroundColor(.white)
                        }
                        
                        Text("Снег")
                            .font(.title3.bold())
                            .foregroundColor(.white)
                        
                        Text("Снегопад поверх экрана: снег ложится на карточки, а из снежных комьев можно слепить снеговика.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(UIColor.systemGray6).opacity(0.18))
                    .cornerRadius(16)
                    .overlay(alignment: .top) {
                        if showDrifts {
                            SnowCapShape()
                                .fill(Color.white)
                                .frame(height: min(driftHeight * 0.7, 14))
                                .offset(y: -4)
                        }
                    }
                    
                    // Переключатель "Снегопад"
                    Toggle("Снегопад", isOn: $isSnowing)
                        .tint(.green)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color(UIColor.systemGray6).opacity(0.18))
                        .cornerRadius(14)
                        .overlay(alignment: .top) {
                            if showDrifts {
                                SnowCapShape()
                                    .fill(Color.white)
                                    .frame(height: min(driftHeight * 0.5, 10))
                                    .offset(y: -3)
                            }
                        }
                    
                    // Выбор скорости: Лёгкий / Обычный / Метель
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Сила снегопада")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .padding(.leading, 4)
                        
                        Picker("Сила снегопада", selection: $intensity) {
                            ForEach(SnowIntensity.allCases, id: \.self) { level in
                                Text(level.rawValue).tag(level)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    
                    // Блок "Эффекты"
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Эффекты")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .padding(.leading, 4)
                        
                        VStack(spacing: 0) {
                            Toggle("Сугробы", isOn: $showDrifts)
                                .padding()
                            Divider().background(Color.gray.opacity(0.3))
                            Toggle("Гирлянда", isOn: $showGarland)
                                .padding()
                            Divider().background(Color.gray.opacity(0.3))
                            Toggle("Снегоуборщик", isOn: $showSnowplow)
                                .padding()
                            Divider().background(Color.gray.opacity(0.3))
                            Toggle("Снеговик", isOn: $showSnowman)
                                .padding()
                        }
                        .tint(.green)
                        .foregroundColor(.white)
                        .background(Color(UIColor.systemGray6).opacity(0.18))
                        .cornerRadius(14)
                        .overlay(alignment: .top) {
                            if showDrifts {
                                SnowCapShape()
                                    .fill(Color.white)
                                    .frame(height: min(driftHeight * 0.6, 12))
                                    .offset(y: -3)
                            }
                        }
                    }
                    
                    Text("Сугробы растут на карточках и внизу экрана, пока идёт снег. Чем сильнее снегопад, тем быстрее их заметает.")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .padding(.horizontal, 4)
                    
                    Spacer()
                }
                .padding(.horizontal)
                
                // 3. Нижний сугроб, Снеговик и Снегоуборщик
                VStack {
                    Spacer()
                    ZStack(alignment: .bottom) {
                        // Нижний сугроб
                        if showDrifts {
                            BottomDriftShape()
                                .fill(Color.white)
                                .frame(height: driftHeight)
                                .animation(.linear(duration: 0.1), value: driftHeight)
                        }
                        
                        // Интерактивный снеговик
                        if showSnowman {
                            SnowmanView(parts: snowmanParts)
                                .offset(x: 0, y: -(showDrifts ? driftHeight - 4 : 4))
                                .onTapGesture {
                                    withAnimation(.spring()) {
                                        snowmanParts = snowmanParts < 3 ? snowmanParts + 1 : 1
                                    }
                                }
                        }
                        
                        // Снегоуборщик
                        if showSnowplow && isPlowing {
                            SnowplowIcon()
                                .position(x: plowX, y: 20)
                        }
                    }
                    .frame(height: 60)
                }
                .ignoresSafeArea(edges: .bottom)
            }
            .onReceive(timer) { _ in
                updatePhysics(width: geo.size.width, height: geo.size.height)
            }
            .onReceive(garlandTimer) { _ in
                garlandTick.toggle()
            }
        }
        .preferredColorScheme(.dark)
    }
    
    // Физика падения снега, роста сугробов и движения снегоуборщика
    private func updatePhysics(width: CGFloat, height: CGFloat) {
        if isSnowing {
            for _ in 0..<intensity.spawnRate {
                let flake = Snowflake(
                    x: CGFloat.random(in: 0...width),
                    y: -10,
                    size: CGFloat.random(in: 2.5...6.0),
                    speed: CGFloat.random(in: 2.0...4.5) * intensity.speedMultiplier,
                    drift: CGFloat.random(in: -0.8...0.8),
                    opacity: Double.random(in: 0.4...0.95)
                )
                snowflakes.append(flake)
            }
            
            // Рост сугробов
            if showDrifts && driftHeight < 38 {
                driftHeight += intensity.driftAccumulation
            }
        }
        
        // Движение снежинок
        for i in snowflakes.indices.reversed() {
            snowflakes[i].y += snowflakes[i].speed
            snowflakes[i].x += snowflakes[i].drift
            if snowflakes[i].y > height + 10 {
                snowflakes.remove(at: i)
            }
        }
        
        // Запуск снегоуборщика, если сугроб вырос > 24pt
        if showSnowplow && showDrifts && driftHeight >= 24 && !isPlowing {
            isPlowing = true
            plowX = width + 40
        }
        
        if isPlowing {
            plowX -= 3.5
            // Расчищаем снег по мере проезда
            if plowX < width * 0.7 && driftHeight > 6 {
                driftHeight = max(6, driftHeight - 0.35)
            }
            if plowX < -60 {
                isPlowing = false
            }
        }
    }
}

// Шапка сугроба на карточках
struct SnowCapShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 12, y: rect.height))
        path.addQuadCurve(to: CGPoint(x: rect.width * 0.35, y: 0), control: CGPoint(x: rect.width * 0.15, y: 0))
        path.addQuadCurve(to: CGPoint(x: rect.width * 0.7, y: rect.height * 0.3), control: CGPoint(x: rect.width * 0.5, y: 0))
        path.addQuadCurve(to: CGPoint(x: rect.width - 12, y: rect.height), control: CGPoint(x: rect.width * 0.88, y: 0))
        path.closeSubpath()
        return path
    }
}

// Нижний волнистый сугроб
struct BottomDriftShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height * 0.4))
        path.addQuadCurve(to: CGPoint(x: rect.width * 0.5, y: rect.height * 0.2), control: CGPoint(x: rect.width * 0.25, y: 0))
        path.addQuadCurve(to: CGPoint(x: rect.width, y: rect.height * 0.4), control: CGPoint(x: rect.width * 0.75, y: rect.height * 0.5))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.closeSubpath()
        return path
    }
}

// Гирлянда
struct GarlandView: View {
    let tick: Bool
    let colors: [Color] = [.red, .yellow, .green, .blue, .orange, .pink]
    
    var body: some View {
        HStack(spacing: 16) {
            ForEach(0..<14, id: \.self) { index in
                Circle()
                    .fill(colors[index % colors.count])
                    .frame(width: 7, height: 9)
                    .opacity((index % 2 == 0) == tick ? 1.0 : 0.35)
                    .shadow(color: colors[index % colors.count], radius: 4)
                    .offset(y: index % 2 == 0 ? 2 : -2)
            }
        }
    }
}

// Снеговик
struct SnowmanView: View {
    let parts: Int
    var body: some View {
        VStack(spacing: -3) {
            if parts >= 3 {
                Circle().fill(.white).frame(width: 14, height: 14)
                    .overlay(Text("• •").font(.system(size: 6)).foregroundColor(.black))
            }
            if parts >= 2 {
                Circle().fill(.white).frame(width: 20, height: 20)
            }
            Circle().fill(.white).frame(width: 26, height: 26)
        }
        .shadow(radius: 2)
    }
}

// Оранжевый снегоуборщик
struct SnowplowIcon: View {
    var body: some View {
        HStack(spacing: 1) {
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.yellow)
                .frame(width: 6, height: 14)
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.orange)
                .frame(width: 26, height: 16)
        }
    }
}
