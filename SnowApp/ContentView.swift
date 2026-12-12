import SwiftUI
import Combine

struct Snowflake: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var speed: CGFloat
    var swayPhase: CGFloat
    var swayAmplitude: CGFloat
    var opacity: Double
    var blur: CGFloat
}

enum SnowIntensity: String, CaseIterable {
    case light = "Лёгкий"
    case normal = "Обычный"
    case blizzard = "Метель"
    
    var spawnRate: Int {
        switch self {
        case .light: return 2
        case .normal: return 4
        case .blizzard: return 9
        }
    }
    
    var speedMultiplier: CGFloat {
        switch self {
        case .light: return 0.7
        case .normal: return 1.1
        case .blizzard: return 2.3
        }
    }
    
    var driftAccumulation: CGFloat {
        switch self {
        case .light: return 0.03
        case .normal: return 0.08
        case .blizzard: return 0.2
        }
    }
}

struct ContentView: View {
    @State private var isSnowing = true
    @State private var intensity: SnowIntensity = .normal
    @State private var showDrifts = true
    @State private var showGarland = true
    @State private var showSnowplow = true
    @State private var showSnowman = true
    
    @State private var snowflakes: [Snowflake] = []
    @State private var driftHeight: CGFloat = 18.0
    @State private var plowX: CGFloat = -70
    @State private var isPlowing = false
    @State private var snowmanParts: Int = 3
    @State private var garlandTick = false
    
    let timer = Timer.publish(every: 0.03, on: .main, in: .common).autoconnect()
    let garlandTimer = Timer.publish(every: 0.55, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black.ignoresSafeArea()
                
                // Провисшая гирлянда в самом верху под вырезом экрана
                if showGarland {
                    VStack {
                        GarlandArcView(tick: garlandTick)
                            .frame(height: 36)
                            .padding(.top, 2)
                        Spacer()
                    }
                    .allowsHitTesting(false)
                }
                
                // Основной интерфейс
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        Text("Снег")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.top, showGarland ? 24 : 6)
                        
                        // Верхняя карточка
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 12) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 13)
                                        .fill(
                                            LinearGradient(
                                                colors: [Color(red: 0.15, green: 0.55, blue: 0.98), Color(red: 0.35, green: 0.78, blue: 1.0)],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                        .frame(width: 46, height: 46)
                                    Image(systemName: "snowflake")
                                        .font(.title2.weight(.semibold))
                                        .foregroundColor(.white)
                                }
                                
                                Text("Снег")
                                    .font(.title2.bold())
                                    .foregroundColor(.white)
                            }
                            
                            Text("Снегопад поверх всего экрана: снег ложится на иконки и док, а из снежных комьев можно слепить снеговика.")
                                .font(.subheadline)
                                .foregroundColor(Color(UIColor.lightGray))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(Color(UIColor.systemGray6).opacity(0.22))
                        .cornerRadius(18)
                        .overlay(alignment: .top) {
                            if showDrifts {
                                FluffySnowCap(thickness: min(driftHeight * 0.65, 16))
                                    .offset(y: -5)
                            }
                        }
                        .padding(.top, 6)
                        
                        // Переключатель Снегопад
                        Toggle("Снегопад", isOn: $isSnowing)
                            .tint(.green)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 13)
                            .background(Color(UIColor.systemGray6).opacity(0.22))
                            .cornerRadius(16)
                            .overlay(alignment: .top) {
                                if showDrifts {
                                    FluffySnowCap(thickness: min(driftHeight * 0.55, 13))
                                        .offset(y: -4)
                                }
                            }
                        
                        // Сила снегопада
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Сила снегопада")
                                .font(.footnote)
                                .foregroundColor(.gray)
                                .padding(.leading, 6)
                            
                            Picker("Сила снегопада", selection: $intensity) {
                                ForEach(SnowIntensity.allCases, id: \.self) { level in
                                    Text(level.rawValue).tag(level)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                        
                        // Эффекты
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Эффекты")
                                .font(.footnote)
                                .foregroundColor(.gray)
                                .padding(.leading, 6)
                            
                            VStack(spacing: 0) {
                                Toggle("Сугробы", isOn: $showDrifts)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 11)
                                Divider().background(Color.gray.opacity(0.28)).padding(.leading, 16)
                                Toggle("Гирлянда", isOn: $showGarland)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 11)
                                Divider().background(Color.gray.opacity(0.28)).padding(.leading, 16)
                                Toggle("Снегоуборщик", isOn: $showSnowplow)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 11)
                                Divider().background(Color.gray.opacity(0.28)).padding(.leading, 16)
                                Toggle("Снеговик", isOn: $showSnowman)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 11)
                            }
                            .tint(.green)
                            .foregroundColor(.white)
                            .background(Color(UIColor.systemGray6).opacity(0.22))
                            .cornerRadius(16)
                            .overlay(alignment: .top) {
                                if showDrifts {
                                    FluffySnowCap(thickness: min(driftHeight * 0.6, 14))
                                        .offset(y: -4)
                                }
                            }
                        }
                        
                        Text("Сугробы растут на иконках и доке, пока идёт снег. Чем сильнее снегопад, тем быстрее их заметает.")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, 6)
                        
                        Spacer().frame(height: 95)
                    }
                    .padding(.horizontal, 16)
                }
                
                // Слой падающих снежинок поверх интерфейса
                ForEach(snowflakes) { flake in
                    Circle()
                        .fill(Color.white.opacity(flake.opacity))
                        .frame(width: flake.size, height: flake.size)
                        .blur(radius: flake.blur)
                        .position(x: flake.x, y: flake.y)
                }
                .allowsHitTesting(false)
                
                // Нижний сугроб, снеговик и снегоуборщик
                VStack {
                    Spacer()
                    ZStack(alignment: .bottom) {
                        if showDrifts {
                            ZStack(alignment: .bottom) {
                                BottomDriftShape(waveOffset: 0.2)
                                    .fill(Color.white.opacity(0.85))
                                    .frame(height: driftHeight + 5)
                                BottomDriftShape(waveOffset: 0.65)
                                    .fill(
                                        LinearGradient(
                                            colors: [.white, Color(white: 0.88)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .frame(height: driftHeight)
                            }
                            .animation(.linear(duration: 0.12), value: driftHeight)
                            .allowsHitTesting(false)
                        }
                        
                        if showSnowman {
                            DetailedSnowmanView(parts: snowmanParts)
                                .offset(x: 95, y: -(showDrifts ? driftHeight - 6 : 10))
                                .onTapGesture {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                                        snowmanParts = snowmanParts < 3 ? snowmanParts + 1 : 1
                                    }
                                }
                        }
                        
                        if showSnowplow && isPlowing {
                            DetailedSnowplowView()
                                .position(x: plowX, y: 46)
                                .allowsHitTesting(false)
                        }
                    }
                    .frame(height: 85)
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
    
    private func updatePhysics(width: CGFloat, height: CGFloat) {
        if isSnowing {
            for _ in 0..<intensity.spawnRate {
                let isForeground = Bool.random()
                let flake = Snowflake(
                    x: CGFloat.random(in: -10...(width + 10)),
                    y: -12,
                    size: isForeground ? CGFloat.random(in: 4.5...7.5) : CGFloat.random(in: 2.0...4.0),
                    speed: (isForeground ? CGFloat.random(in: 2.8...5.0) : CGFloat.random(in: 1.4...2.8)) * intensity.speedMultiplier,
                    swayPhase: CGFloat.random(in: 0...(2 * .pi)),
                    swayAmplitude: CGFloat.random(in: 0.4...1.3),
                    opacity: isForeground ? Double.random(in: 0.75...1.0) : Double.random(in: 0.35...0.65),
                    blur: isForeground ? 0.6 : 0.0
                )
                snowflakes.append(flake)
            }
            
            if showDrifts && driftHeight < 42 {
                driftHeight += intensity.driftAccumulation
            }
        }
        
        for i in snowflakes.indices.reversed() {
            snowflakes[i].y += snowflakes[i].speed
            snowflakes[i].swayPhase += 0.05
            snowflakes[i].x += sin(snowflakes[i].swayPhase) * snowflakes[i].swayAmplitude
            if snowflakes[i].y > height + 15 {
                snowflakes.remove(at: i)
            }
        }
        
        if showSnowplow && showDrifts && driftHeight >= 30 && !isPlowing {
            isPlowing = true
            plowX = width + 50
        }
        
        if isPlowing {
            plowX -= 3.2
            if plowX < width * 0.75 && driftHeight > 12 {
                driftHeight = max(12, driftHeight - 0.35)
            }
            if plowX < -70 {
                isPlowing = false
            }
        }
    }
}

// Объёмная снежная шапка на карточках
struct FluffySnowCap: View {
    let thickness: CGFloat
    
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack {
                SnowCapShape()
                    .fill(Color.white.opacity(0.45))
                    .frame(height: thickness + 3)
                    .offset(y: 2)
                SnowCapShape()
                    .fill(
                        LinearGradient(
                            colors: [.white, Color(white: 0.9)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: w, height: thickness)
            }
        }
        .frame(height: thickness + 3)
        .allowsHitTesting(false)
    }
}

struct SnowCapShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let h = rect.height
        let w = rect.width
        path.move(to: CGPoint(x: 10, y: h))
        path.addQuadCurve(to: CGPoint(x: w * 0.22, y: h * 0.15), control: CGPoint(x: w * 0.12, y: 0))
        path.addQuadCurve(to: CGPoint(x: w * 0.48, y: h * 0.35), control: CGPoint(x: w * 0.35, y: 0))
        path.addQuadCurve(to: CGPoint(x: w * 0.78, y: h * 0.12), control: CGPoint(x: w * 0.64, y: 0))
        path.addQuadCurve(to: CGPoint(x: w - 10, y: h), control: CGPoint(x: w * 0.9, y: 0))
        path.addQuadCurve(to: CGPoint(x: w * 0.65, y: h * 0.82), control: CGPoint(x: w * 0.8, y: h * 1.15))
        path.addQuadCurve(to: CGPoint(x: w * 0.32, y: h * 0.85), control: CGPoint(x: w * 0.48, y: h * 0.65))
        path.addQuadCurve(to: CGPoint(x: 10, y: h), control: CGPoint(x: w * 0.18, y: h * 1.1))
        path.closeSubpath()
        return path
    }
}

struct BottomDriftShape: Shape {
    var waveOffset: CGFloat
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height * 0.42))
        path.addQuadCurve(
            to: CGPoint(x: rect.width * waveOffset, y: rect.height * 0.18),
            control: CGPoint(x: rect.width * (waveOffset * 0.5), y: 0)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.width, y: rect.height * 0.38),
            control: CGPoint(x: rect.width * ((1 + waveOffset) * 0.5), y: rect.height * 0.52)
        )
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.closeSubpath()
        return path
    }
}

// Провисшая гирлянда с проводом и огоньками
struct GarlandArcView: View {
    let tick: Bool
    let colors: [Color] = [.red, .yellow, .green, .cyan, .orange, .pink]
    
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack {
                Path { path in
                    path.move(to: CGPoint(x: 0, y: 4))
                    path.addQuadCurve(to: CGPoint(x: w * 0.5, y: 8), control: CGPoint(x: w * 0.25, y: 26))
                    path.addQuadCurve(to: CGPoint(x: w, y: 4), control: CGPoint(x: w * 0.75, y: 26))
                }
                .stroke(Color.gray.opacity(0.45), lineWidth: 1.5)
                
                ForEach(0..<16, id: \.self) { i in
                    let t = CGFloat(i) / 15.0
                    let x = t * w
                    let localT = t < 0.5 ? t * 2 : (t - 0.5) * 2
                    let arcY = 4 + 4 * sin(localT * .pi) + 12 * localT * (1 - localT)
                    let isLit = (i % 2 == 0) == tick
                    let color = colors[i % colors.count]
                    
                    Circle()
                        .fill(color)
                        .frame(width: 7, height: 10)
                        .opacity(isLit ? 1.0 : 0.35)
                        .shadow(color: isLit ? color : .clear, radius: 6)
                        .position(x: x, y: arcY + 4)
                }
            }
        }
    }
}

// Детализированный снеговик
struct DetailedSnowmanView: View {
    let parts: Int
    var body: some View {
        VStack(spacing: -4) {
            if parts >= 3 {
                ZStack {
                    Circle()
                        .fill(RadialGradient(colors: [.white, Color(white: 0.85)], center: .topLeading, startRadius: 2, endRadius: 14))
                        .frame(width: 18, height: 18)
                    // Шапка-ведро
                    Trapezoid()
                        .fill(Color.blue)
                        .frame(width: 12, height: 8)
                        .offset(y: -10)
                    // Глаза и морковка
                    HStack(spacing: 4) {
                        Circle().fill(.black).frame(width: 2.2, height: 2.2)
                        Circle().fill(.black).frame(width: 2.2, height: 2.2)
                    }
                    .offset(y: -2)
                    Circle().fill(.orange).frame(width: 3.5, height: 3.5)
                        .offset(y: 1.5)
                }
            }
            if parts >= 2 {
                ZStack {
                    Circle()
                        .fill(RadialGradient(colors: [.white, Color(white: 0.84)], center: .topLeading, startRadius: 2, endRadius: 18))
                        .frame(width: 24, height: 24)
                    // Шарф
                    Capsule()
                        .fill(Color.red)
                        .frame(width: 18, height: 4)
                        .offset(y: -9)
                    // Пуговицы
                    VStack(spacing: 4) {
                        Circle().fill(.black).frame(width: 2.5, height: 2.5)
                        Circle().fill(.black).frame(width: 2.5, height: 2.5)
                    }
                }
            }
            Circle()
                .fill(RadialGradient(colors: [.white, Color(white: 0.82)], center: .topLeading, startRadius: 3, endRadius: 22))
                .frame(width: 32, height: 32)
        }
        .shadow(color: .black.opacity(0.4), radius: 3, y: 2)
    }
}

struct Trapezoid: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.width * 0.2, y: 0))
        path.addLine(to: CGPoint(x: rect.width * 0.8, y: 0))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()
        return path
    }
}

struct DetailedSnowplowView: View {
    var body: some View {
        HStack(spacing: 1) {
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.yellow)
                .frame(width: 7, height: 16)
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.orange)
                    .frame(width: 30, height: 18)
                HStack(spacing: 10) {
                    Circle().fill(.black).frame(width: 7, height: 7)
                    Circle().fill(.black).frame(width: 7, height: 7)
                }
                .offset(y: 3)
            }
        }
    }
}
