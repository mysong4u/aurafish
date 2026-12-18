import SwiftUI
import AVFoundation

@main
struct AuraFishiOSApp: App {
    var body: some Scene {
        WindowGroup {
            iOSAquariumMainView()
                .preferredColorScheme(.dark)
        }
    }
}

struct SwimmingFish: Identifiable {
    let id = UUID()
    var position: CGPoint
    var color: Color
    var size: CGFloat
    var speed: CGFloat
    var isFacingRight: Bool
}

struct FoodBubble: Identifiable {
    let id = UUID()
    var position: CGPoint
}

struct iOSAquariumMainView: View {
    @State private var fishes: [SwimmingFish] = [
        SwimmingFish(position: CGPoint(x: 120, y: 220), color: .orange, size: 44, speed: 2.2, isFacingRight: true),
        SwimmingFish(position: CGPoint(x: 280, y: 360), color: .yellow, size: 36, speed: 2.8, isFacingRight: false),
        SwimmingFish(position: CGPoint(x: 160, y: 500), color: .pink, size: 48, speed: 1.8, isFacingRight: true),
        SwimmingFish(position: CGPoint(x: 320, y: 180), color: .cyan, size: 40, speed: 2.5, isFacingRight: false),
        SwimmingFish(position: CGPoint(x: 220, y: 640), color: .mint, size: 38, speed: 2.0, isFacingRight: true)
    ]
    
    @State private var foodBubbles: [FoodBubble] = []
    @State private var feedCount: Int = 0
    @State private var timer: Timer? = nil
    
    // Pre-calculated safe ambient bubble positions (0.0 ... 1.0 ratio)
    private let ambientBubbles: [(x: CGFloat, y: CGFloat, size: CGFloat)] = [
        (0.12, 0.20, 10), (0.28, 0.45, 14), (0.75, 0.15, 8),
        (0.85, 0.60, 12), (0.40, 0.75, 16), (0.60, 0.35, 10),
        (0.20, 0.85, 8),  (0.90, 0.80, 14), (0.50, 0.12, 12),
        (0.35, 0.55, 9),  (0.68, 0.70, 15), (0.15, 0.40, 11)
    ]
    
    var body: some View {
        GeometryReader { geo in
            let safeWidth = max(geo.size.width, 320)
            let safeHeight = max(geo.size.height, 480)
            
            ZStack {
                // 1. Deep Ocean Vibrant Background
                LinearGradient(
                    colors: [
                        Color(red: 0.02, green: 0.10, blue: 0.26),
                        Color(red: 0.01, green: 0.04, blue: 0.14),
                        Color(red: 0.01, green: 0.02, blue: 0.08)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                // 2. Safe Ambient Floating Bubbles
                ForEach(0..<ambientBubbles.count, id: \.self) { i in
                    let b = ambientBubbles[i]
                    Circle()
                        .fill(Color.white.opacity(0.12))
                        .frame(width: b.size, height: b.size)
                        .position(x: safeWidth * b.x, y: safeHeight * b.y)
                }
                
                // 3. Falling Food Flakes (Identifiable, Crash-Proof!)
                ForEach(foodBubbles) { food in
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.yellow, Color.orange],
                                center: .center,
                                startRadius: 2,
                                endRadius: 7
                            )
                        )
                        .frame(width: 14, height: 14)
                        .shadow(color: .yellow.opacity(0.8), radius: 6)
                        .position(food.position)
                }
                
                // 4. Swimming Tropical Fishes
                ForEach(fishes) { fish in
                    HStack(spacing: 0) {
                        Image(systemName: "fish.fill")
                            .font(.system(size: fish.size))
                            .foregroundColor(fish.color)
                            .shadow(color: fish.color.opacity(0.7), radius: 10)
                            .scaleEffect(x: fish.isFacingRight ? 1 : -1, y: 1)
                    }
                    .position(fish.position)
                    .animation(.linear(duration: 0.05), value: fish.position)
                }
                
                // 5. Interactive Touch Detection Layer
                Color.clear
                    .contentShape(Rectangle())
                    .gesture(
                        SpatialTapGesture()
                            .onEnded { value in
                                dropFood(at: value.location, screenHeight: safeHeight)
                            }
                    )
                
                // 6. Top & Bottom HUD Controls
                VStack {
                    // Top Bar
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 8) {
                                Image(systemName: "fish.circle.fill")
                                    .font(.system(size: 26))
                                    .foregroundColor(.cyan)
                                Text("AuraFish Studio")
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                            }
                            
                            Text("Touch water to feed • Total Feeds: \(feedCount)")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.cyan.opacity(0.85))
                        }
                        
                        Spacer()
                        
                        Button(action: {
                            addFish(safeWidth: safeWidth, safeHeight: safeHeight)
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "plus.circle.fill")
                                Text("Add Fish")
                            }
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(.black)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(Color.cyan)
                            .cornerRadius(18)
                            .shadow(color: Color.cyan.opacity(0.4), radius: 8)
                        }
                    }
                    .padding()
                    .background(Color.black.opacity(0.45))
                    .cornerRadius(22)
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    Spacer()
                    
                    // Bottom Quick Action Feed Button
                    Button(action: {
                        let randomPt = CGPoint(
                            x: CGFloat.random(in: 60...(safeWidth - 60)),
                            y: CGFloat.random(in: 120...240)
                        )
                        dropFood(at: randomPt, screenHeight: safeHeight)
                    }) {
                        HStack(spacing: 10) {
                            Image(systemName: "hand.tap.fill")
                                .font(.system(size: 22))
                            Text("Feed Fishes (물고기 밥주기)")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(
                            LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(20)
                        .shadow(color: .cyan.opacity(0.45), radius: 12, y: 4)
                    }
                    .padding(.horizontal, 28)
                    .padding(.bottom, 36)
                }
            }
            .onAppear {
                startFishAnimation(width: safeWidth, height: safeHeight)
            }
            .onDisappear {
                timer?.invalidate()
                timer = nil
            }
        }
    }
    
    private func dropFood(at location: CGPoint, screenHeight: CGFloat) {
        let newFood = FoodBubble(position: location)
        foodBubbles.append(newFood)
        feedCount += 1
        AudioServicesPlaySystemSound(1104) // Water tap feedback
    }
    
    private func addFish(safeWidth: CGFloat, safeHeight: CGFloat) {
        let colors: [Color] = [.orange, .yellow, .pink, .cyan, .purple, .mint, .green]
        let newFish = SwimmingFish(
            position: CGPoint(
                x: CGFloat.random(in: 60...(safeWidth - 60)),
                y: CGFloat.random(in: 160...(safeHeight - 160))
            ),
            color: colors.randomElement() ?? .cyan,
            size: CGFloat.random(in: 34...50),
            speed: CGFloat.random(in: 2.0...3.5),
            isFacingRight: Bool.random()
        )
        fishes.append(newFish)
    }
    
    private func startFishAnimation(width: CGFloat, height: CGFloat) {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            DispatchQueue.main.async {
                updateSimulation(width: width, height: height)
            }
        }
    }
    
    private func updateSimulation(width: CGFloat, height: CGFloat) {
        // 1. Move food down slowly
        var remainingFood: [FoodBubble] = []
        for var food in foodBubbles {
            food.position.y += 0.8
            if food.position.y < height - 80 {
                remainingFood.append(food)
            }
        }
        
        // 2. Move fishes towards food or wander
        for i in 0..<fishes.count {
            var fish = fishes[i]
            
            if let nearestIndex = remainingFood.indices.first {
                let target = remainingFood[nearestIndex].position
                
                if fish.position.x < target.x {
                    fish.position.x += fish.speed
                    fish.isFacingRight = true
                } else {
                    fish.position.x -= fish.speed
                    fish.isFacingRight = false
                }
                
                if fish.position.y < target.y {
                    fish.position.y += min(fish.speed, abs(target.y - fish.position.y))
                } else {
                    fish.position.y -= min(fish.speed, abs(target.y - fish.position.y))
                }
                
                // Eat food
                if abs(fish.position.x - target.x) < 24 && abs(fish.position.y - target.y) < 24 {
                    remainingFood.remove(at: nearestIndex)
                }
            } else {
                // Free swim
                if fish.isFacingRight {
                    fish.position.x += fish.speed
                    if fish.position.x >= width - 40 {
                        fish.isFacingRight = false
                    }
                } else {
                    fish.position.x -= fish.speed
                    if fish.position.x <= 40 {
                        fish.isFacingRight = true
                    }
                }
                
                // Gentle vertical wave
                fish.position.y += sin(CGFloat(i) + fish.position.x * 0.02) * 0.8
                fish.position.y = max(120, min(height - 120, fish.position.y))
            }
            fishes[i] = fish
        }
        
        self.foodBubbles = remainingFood
    }
}
