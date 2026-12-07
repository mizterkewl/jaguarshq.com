// Train & Fuel tab: native workout timer, water tracker and game-day fuel reminders. Works offline.
import SwiftUI
import AudioToolbox
import UserNotifications

struct TrainTab: View {
    var body: some View {
        Screen(title: "Train & Fuel") {
            SectionHeader(kicker: "Train & Fuel", title: "Build the body. Fuel the game.", color: Brand.green)
            StatStrip(stats: Content.trainStats, colors: [Brand.green, Brand.orange, Brand.cyan, Brand.pink])
            HStack(alignment: .top, spacing: 16) {
                IntervalTimerCard()
                VStack(spacing: 16) {
                    WaterCard()
                    GameDayCard()
                }
            }
            SectionHeader(kicker: "Quick to know", title: "The Jaguar rules", color: Brand.green)
            HStack(alignment: .top, spacing: 16) {
                TipList(title: "Train", icon: "dumbbell.fill", color: Brand.green, tips: Content.train)
                TipList(title: "Fuel", icon: "fork.knife", color: Brand.orange, tips: Content.fuel)
            }
            SectionHeader(kicker: "Game day", title: "Game-day fuel clock", color: Brand.orange)
            Timeline(steps: Content.fuelClock, colors: [Brand.pink, Brand.orange, Brand.cyan, Brand.green])
            Text("General tips for healthy teen athletes. If you have a medical condition, food allergy or injury, follow your doctor's advice first.")
                .font(.footnote).foregroundStyle(Brand.mute)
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
        VStack(spacing: 16) {
            Label("Workout timer", systemImage: "timer").font(.title2.weight(.bold)).frame(maxWidth: .infinity, alignment: .leading)
            ZStack {
                Circle().stroke(Color.white.opacity(0.08), lineWidth: 16)
                Circle().trim(from: 0, to: started ? CGFloat(left) / CGFloat(max(total, 1)) : 1)
                    .stroke(phaseColor, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                    .rotationEffect(.degrees(-90)).shadow(color: phaseColor.opacity(0.7), radius: 10)
                    .animation(.linear(duration: 1), value: left)
                VStack(spacing: 4) {
                    Text(String(format: "%d:%02d", left / 60, left % 60))
                        .font(.system(size: 54, weight: .black, design: .rounded)).monospacedDigit()
                    Text(!started ? "READY" : (resting ? "REST" : "WORK")).font(.headline).foregroundStyle(phaseColor)
                    Text("Round \(round) of \(rounds)").font(.subheadline).foregroundStyle(Brand.mute)
                }
            }
            .frame(width: 240, height: 240)

            if !started {
                Stepper("Work: \(work) sec", value: $work, in: 5...300, step: 5)
                Stepper("Rest: \(rest) sec", value: $rest, in: 5...300, step: 5)
                Stepper("Rounds: \(rounds)", value: $rounds, in: 1...30)
            }
            HStack {
                Button(running ? "Pause" : (started ? "Resume" : "Start")) { toggle() }
                    .buttonStyle(.borderedProminent).tint(running ? Brand.orange : Brand.green)
                Button("Reset") { reset() }.buttonStyle(.bordered)
            }
        }
        .padding(20).frame(maxWidth: .infinity)
        .background(Brand.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Brand.green.opacity(0.4)))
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
        VStack(alignment: .leading, spacing: 12) {
            Label("Water today", systemImage: "drop.fill").font(.title3.weight(.bold))
            HStack(spacing: 6) {
                ForEach(0..<goal, id: \.self) { i in
                    Image(systemName: i < cups ? "drop.fill" : "drop")
                        .font(.title2).foregroundStyle(i < cups ? Brand.cyan : Brand.mute.opacity(0.5))
                }
            }
            Text(cups >= goal ? "Goal hit. Keep sipping at practice." : "\(cups) of \(goal) cups")
                .foregroundStyle(Brand.mute)
            HStack {
                Button { cups += 1 } label: { Label("Add a cup", systemImage: "plus") }
                    .buttonStyle(.borderedProminent).tint(Brand.cyan)
                Button { cups = max(0, cups - 1) } label: { Image(systemName: "minus") }.buttonStyle(.bordered)
                Spacer()
                Stepper("Goal \(goal)", value: $goal, in: 4...16).fixedSize()
            }
            Text("Check your pee: pale yellow means you're drinking enough.").font(.footnote).foregroundStyle(Brand.mute)
        }
        .padding(20).frame(maxWidth: .infinity, alignment: .leading)
        .background(Brand.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Brand.cyan.opacity(0.4)))
        .onAppear { if day != today { day = today; cups = 0 } }
    }
}

// MARK: Game-day fuel reminders

struct GameDayCard: View {
    @State private var tipOff = Calendar.current.date(bySettingHour: 18, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var message = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Game-day reminders", systemImage: "bell.badge.fill").font(.title3.weight(.bold))
            Text("Pick tip-off and we'll remind you when to eat, snack and refuel.").foregroundStyle(Brand.mute)
            DatePicker("Tip-off", selection: $tipOff, in: Date()...)
            Button { schedule() } label: { Label("Set my reminders", systemImage: "alarm") }
                .buttonStyle(.borderedProminent).tint(Brand.orange)
            if !message.isEmpty { Text(message).font(.footnote).foregroundStyle(Brand.green) }
        }
        .padding(20).frame(maxWidth: .infinity, alignment: .leading)
        .background(Brand.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Brand.orange.opacity(0.4)))
    }

    private func schedule() {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            DispatchQueue.main.async {
                guard granted else { message = "Turn on notifications for Jaguars in Settings to get reminders."; return }
                let plan: [(TimeInterval, String, String)] = [
                    (-3.5 * 3600, "Big meal time", "Carbs, lean protein and veggies. Tip-off is in about 3 and a half hours."),
                    (-60 * 60, "Light snack", "Banana, crackers or a granola bar, plus water. Tip-off in 1 hour."),
                    (45 * 60, "Refuel", "Protein plus carbs within the hour after your game. Chocolate milk works.")
                ]
                center.removePendingNotificationRequests(withIdentifiers: ["jae.meal", "jae.snack", "jae.refuel"])
                var count = 0
                for (i, item) in plan.enumerated() {
                    let when = tipOff.addingTimeInterval(item.0)
                    guard when > Date() else { continue }
                    let c = UNMutableNotificationContent(); c.title = item.1; c.body = item.2; c.sound = .default
                    let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: when)
                    let id = ["jae.meal", "jae.snack", "jae.refuel"][i]
                    center.add(UNNotificationRequest(identifier: id, content: c,
                        trigger: UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)))
                    count += 1
                }
                message = count == 0 ? "That tip-off is too soon for reminders." : "Set \(count) reminder\(count == 1 ? "" : "s"). Go get it."
            }
        }
    }
}
