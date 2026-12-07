// Train & Fuel main page: the web app's Train & Fuel page, plus native tools that work offline
// (workout timer, water tracker, game-day fuel reminders).
import SwiftUI
import AudioToolbox
import UserNotifications

struct TrainHome: View {
    let go: (Route) -> Void

    var body: some View {
        NativePage {
            HeroSlider(photos: (1...8).map { "train\($0).jpg" }, kicker: "Train & Fuel", icon: "dumbbell.fill",
                       title: "Build the body. Fuel the game.",
                       text: "Strength, speed and conditioning, plus the food, water and sleep that make it all work. Here's what every Jaguar needs to know.",
                       color: Brand.green,
                       primary: ("Start training", { go(.strength) }),
                       secondary: ("Plan my meals", { go(.nutrition) }))
            StatStrip(stats: Content.trainStats, colors: [Brand.green, Brand.ember, Brand.cyan, Brand.pink])

            SectionTitle(kicker: "Quick to know", title: "The Jaguar rules for training and fueling", color: Brand.green)
            HStack(alignment: .top, spacing: 16) {
                TipList(title: "Train", icon: "dumbbell.fill", color: Brand.green, tips: Content.train)
                TipList(title: "Fuel", icon: "fork.knife", color: Brand.ember, tips: Content.fuel)
            }

            SectionTitle(kicker: "Game day", title: "Game-day fuel clock", color: Brand.orange)
            Timeline(steps: Content.fuelClock, colors: [Brand.pink, Brand.orange, Brand.cyan, Brand.green])

            SectionTitle(kicker: "Jaguar tools · works offline", title: "Train right now", color: Brand.cyan)
            HStack(alignment: .top, spacing: 16) {
                IntervalTimerCard()
                VStack(spacing: 16) {
                    WaterCard()
                    GameDayCard()
                }
            }

            SectionTitle(kicker: "Go deeper", title: "Pick your next step", color: Brand.green)
            HStack(alignment: .top, spacing: 16) {
                DeeperCard(title: "Strength & Conditioning", detail: "Lifting plans, speed work and conditioning built for basketball.",
                           icon: "dumbbell.fill", photo: "train1.jpg", color: Brand.green) { go(.strength) }
                DeeperCard(title: "Nutrition", detail: "Meal plans, food log, water and game-day fuel.",
                           icon: "fork.knife", photo: "train2.jpg", color: Brand.ember) { go(.nutrition) }
            }
            Text("General tips for healthy teen athletes. If you have a medical condition, food allergy or injury, follow your doctor's advice first.")
                .font(.rubik(13)).foregroundStyle(Brand.mute)
        }
    }
}

// MARK: Interval timer

struct IntervalTimerCard: View {
    @AppStorage("jae.work") private var work = 30
    @AppStorage("jae.rest") private var rest = 15
    @AppStorage("jae.rounds") private var rounds = 8
    @State private var running = false
    @State private var resting = false
    @State private var round = 1
    @State private var left = 30
    @State private var started = false
    private let tick = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var phaseColor: Color { !started ? Brand.mute : (resting ? Brand.cyan : Brand.green) }
    private var total: Int { resting ? rest : work }

    var body: some View {
        Panel(color: Brand.green) {
            VStack(spacing: 16) {
                Label("Workout timer", systemImage: "timer").font(.rubik(22, .bold)).frame(maxWidth: .infinity, alignment: .leading)
                ZStack {
                    Circle().stroke(Color.white.opacity(0.08), lineWidth: 16)
                    Circle().trim(from: 0, to: started ? CGFloat(left) / CGFloat(max(total, 1)) : 1)
                        .stroke(phaseColor, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                        .rotationEffect(.degrees(-90)).shadow(color: phaseColor.opacity(0.8), radius: 12)
                        .animation(.linear(duration: 1), value: left)
                    VStack(spacing: 4) {
                        Text(String(format: "%d:%02d", left / 60, left % 60)).font(.bungee(52)).monospacedDigit()
                        Text(!started ? "READY" : (resting ? "REST" : "WORK")).font(.orbitron(14)).foregroundStyle(phaseColor)
                        Text("Round \(round) of \(rounds)").font(.rubik(14)).foregroundStyle(Brand.mute)
                    }
                }
                .frame(width: 240, height: 240)
                if !started {
                    Stepper("Work: \(work) sec", value: $work, in: 5...300, step: 5).font(.rubik(16))
                    Stepper("Rest: \(rest) sec", value: $rest, in: 5...300, step: 5).font(.rubik(16))
                    Stepper("Rounds: \(rounds)", value: $rounds, in: 1...30).font(.rubik(16))
                }
                HStack(spacing: 12) {
                    NeonButton(title: running ? "Pause" : (started ? "Resume" : "Start"), color: running ? Brand.orange : Brand.green, filled: true) { toggle() }
                    NeonButton(title: "Reset", filled: false) { reset() }
                }
            }
        }
        .onAppear { if !started { left = work } }
        .onChange(of: work) { v in if !started { left = v } }
        .onReceive(tick) { _ in step() }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private func toggle() {
        if !started { started = true; resting = false; round = 1; left = work }
        running.toggle()
        UIApplication.shared.isIdleTimerDisabled = running
    }

    private func reset() {
        running = false; started = false; resting = false; round = 1; left = work
        UIApplication.shared.isIdleTimerDisabled = false
    }

    private func step() {
        guard running else { return }
        if left > 1 {
            left -= 1
            if left <= 3 { AudioServicesPlaySystemSound(1057) }
            return
        }
        AudioServicesPlaySystemSound(1005)
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        if resting {
            if round >= rounds { reset(); return }
            round += 1; resting = false; left = work
        } else {
            resting = true; left = rest
        }
    }
}

// MARK: Water tracker

struct WaterCard: View {
    @AppStorage("jae.water.day") private var day = ""
    @AppStorage("jae.water.cups") private var cups = 0
    @AppStorage("jae.water.goal") private var goal = 8

    private var today: String {
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"; return f.string(from: Date())
    }

    var body: some View {
        Panel(color: Brand.cyan) {
            VStack(alignment: .leading, spacing: 12) {
                Label("Water today", systemImage: "drop.fill").font(.rubik(20, .bold))
                HStack(spacing: 6) {
                    ForEach(0..<goal, id: \.self) { i in
                        Image(systemName: i < cups ? "drop.fill" : "drop")
                            .font(.title2).foregroundStyle(i < cups ? Brand.cyan : Brand.mute.opacity(0.5))
                            .shadow(color: i < cups ? Brand.cyan : .clear, radius: 6)
                    }
                }
                Text(cups >= goal ? "Goal hit. Keep sipping at practice." : "\(cups) of \(goal) cups")
                    .font(.rubik(15)).foregroundStyle(Brand.mute)
                HStack(spacing: 10) {
                    NeonButton(title: "+ Add a cup", color: Brand.cyan, filled: true) { cups += 1 }
                    NeonButton(title: "−", filled: false) { cups = max(0, cups - 1) }
                    Spacer()
                    Stepper("Goal \(goal)", value: $goal, in: 4...16).font(.rubik(15)).fixedSize()
                }
                Text("Check your pee: pale yellow means you're drinking enough.").font(.rubik(13)).foregroundStyle(Brand.mute)
            }
        }
        .onAppear { if day != today { day = today; cups = 0 } }
    }
}

// MARK: Game-day fuel reminders

struct GameDayCard: View {
    @State private var tipOff = Calendar.current.date(bySettingHour: 18, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var message = ""

    var body: some View {
        Panel(color: Brand.orange) {
            VStack(alignment: .leading, spacing: 12) {
                Label("Game-day reminders", systemImage: "bell.badge.fill").font(.rubik(20, .bold))
                Text("Pick tip-off and we'll remind you when to eat, snack and refuel.").font(.rubik(15)).foregroundStyle(Brand.mute)
                DatePicker("Tip-off", selection: $tipOff, in: Date()...).font(.rubik(16))
                NeonButton(title: "Set my reminders", color: Brand.orange, filled: true) { schedule() }
                if !message.isEmpty { Text(message).font(.rubik(14)).foregroundStyle(Brand.green) }
            }
        }
    }

    private func schedule() {
        let center = UNUserNotificationCenter.current()
        let when0 = tipOff
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            DispatchQueue.main.async {
                guard granted else { message = "Turn on notifications for Jaguars in Settings to get reminders."; return }
                let plan: [(TimeInterval, String, String, String)] = [
                    (-3.5 * 3600, "jae.meal", "Big meal time", "Carbs, lean protein and veggies. Tip-off is in about 3 and a half hours."),
                    (-60 * 60, "jae.snack", "Light snack", "Banana, crackers or a granola bar, plus water. Tip-off in 1 hour."),
                    (45 * 60, "jae.refuel", "Refuel", "Protein plus carbs within the hour after your game. Chocolate milk works.")
                ]
                center.removePendingNotificationRequests(withIdentifiers: plan.map { $0.1 })
                var count = 0
                for item in plan {
                    let when = when0.addingTimeInterval(item.0)
                    guard when > Date() else { continue }
                    let c = UNMutableNotificationContent(); c.title = item.2; c.body = item.3; c.sound = .default
                    let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: when)
                    center.add(UNNotificationRequest(identifier: item.1, content: c,
                                                     trigger: UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)))
                    count += 1
                }
                message = count == 0 ? "That tip-off is too soon for reminders." : "Set \(count) reminder\(count == 1 ? "" : "s"). Go get it."
            }
        }
    }
}
