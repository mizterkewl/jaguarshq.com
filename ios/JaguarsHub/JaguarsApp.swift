// Jaguars Academy Elite Inc. for iPad
import SwiftUI
import UserNotifications

enum Brand {
    static let pink = Color(red: 1.00, green: 0.18, blue: 0.58)
    static let blue = Color(red: 0.12, green: 0.71, blue: 1.00)
    static let green = Color(red: 0.24, green: 1.00, blue: 0.43)
    static let orange = Color(red: 1.00, green: 0.70, blue: 0.13)
    static let purple = Color(red: 0.69, green: 0.42, blue: 1.00)
    static let cyan = Color(red: 0.31, green: 0.95, blue: 1.00)
    static let bg = Color(red: 0.04, green: 0.05, blue: 0.08)
    static let card = Color.white.opacity(0.06)
    static let mute = Color(red: 0.67, green: 0.69, blue: 0.78)
}

enum Links {
    static let teamApp = URL(string: "https://claude.ai/artifact/JoZ21Ru4hfBoZrgiMs53CT")!
    static let website = URL(string: "https://jaguarshq.com/")!
    static let donate = URL(string: "https://jaguarshq.com/#support")!
    static let store = URL(string: "https://jaguarshq.com/#store")!
    static let privacy = URL(string: "https://github.com/mizterkewl/jaguarshq.com/blob/main/ios/PRIVACY.md")!
    static let instagram = URL(string: "https://www.instagram.com/thejaeinc/")!
    static let threads = URL(string: "https://www.threads.com/@thejaeinc")!
    static let youtube = URL(string: "https://www.youtube.com/@thejaeinc")!
    static let whatsapp = URL(string: "https://wa.me/16466305481")!
    static let email = URL(string: "mailto:thejaeinc@gmail.com")!
    static let ncaa = URL(string: "https://web3.ncaa.org/ecwr3/")!
    static let fafsa = URL(string: "https://studentaid.gov/h/apply-for-aid/fafsa")!
}

@main
struct JaguarsApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.dark)
                .tint(Brand.pink)
        }
    }
}

struct RootView: View {
    @State private var tab: Int = {
        // For App Store screenshots: -JAEStartTab 0...3
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "-JAEStartTab"), i + 1 < args.count, let n = Int(args[i + 1]) { return n }
        return 0
    }()

    var body: some View {
        TabView(selection: $tab) {
            TeamTab()
                .tabItem { Label("Team", systemImage: "person.3.fill") }.tag(0)
            TrainTab()
                .tabItem { Label("Train & Fuel", systemImage: "dumbbell.fill") }.tag(1)
            SchoolTab()
                .tabItem { Label("School Advisory", systemImage: "graduationcap.fill") }.tag(2)
            MoreTab()
                .tabItem { Label("More", systemImage: "ellipsis.circle.fill") }.tag(3)
        }
        .background(Brand.bg.ignoresSafeArea())
    }
}

// MARK: Shared building blocks

struct SectionHeader: View {
    let kicker: String
    let title: String
    var color: Color = Brand.pink
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(kicker.uppercased())
                .font(.caption.weight(.bold)).tracking(2).foregroundStyle(color)
                .shadow(color: color.opacity(0.8), radius: 6)
            Text(title).font(.system(.title, design: .rounded).weight(.heavy)).foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct StatStrip: View {
    let stats: [Stat]
    let colors: [Color]
    var body: some View {
        HStack(spacing: 12) {
            ForEach(Array(stats.enumerated()), id: \.element.id) { i, s in
                VStack(alignment: .leading, spacing: 4) {
                    Text(s.value).font(.system(.title, design: .rounded).weight(.black))
                        .foregroundStyle(colors[i % colors.count])
                        .shadow(color: colors[i % colors.count].opacity(0.6), radius: 8)
                        .minimumScaleFactor(0.6).lineLimit(1)
                    Text(s.label).font(.footnote).foregroundStyle(Brand.mute)
                }
                .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                .background(Brand.card, in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(colors[i % colors.count].opacity(0.35)))
            }
        }
    }
}

struct TipList: View {
    let title: String
    let icon: String
    let color: Color
    let tips: [Tip]
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Label(title, systemImage: icon).font(.title2.weight(.bold)).foregroundStyle(.white)
                .padding(.bottom, 10)
            ForEach(Array(tips.enumerated()), id: \.element.id) { i, t in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(i + 1)").font(.footnote.weight(.bold)).foregroundStyle(Brand.bg)
                        .frame(width: 28, height: 28).background(color, in: Circle())
                        .shadow(color: color.opacity(0.7), radius: 6)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(t.title).font(.headline).foregroundStyle(.white)
                        Text(t.detail).font(.subheadline).foregroundStyle(Brand.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.vertical, 10)
                if i < tips.count - 1 { Divider().overlay(Color.white.opacity(0.08)) }
            }
        }
        .padding(18).frame(maxWidth: .infinity, alignment: .leading)
        .background(Brand.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(color.opacity(0.4)))
    }
}

struct Timeline: View {
    let steps: [Step]
    let colors: [Color]
    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 200), spacing: 12)], spacing: 12) {
            ForEach(Array(steps.enumerated()), id: \.element.id) { i, s in
                VStack(alignment: .leading, spacing: 6) {
                    Circle().fill(colors[i % colors.count]).frame(width: 16, height: 16)
                        .shadow(color: colors[i % colors.count], radius: 8)
                    Text(s.when).font(.caption.weight(.bold)).foregroundStyle(colors[i % colors.count])
                    Text(s.title).font(.headline).foregroundStyle(.white)
                    Text(s.detail).font(.subheadline).foregroundStyle(Brand.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(16).frame(maxWidth: .infinity, minHeight: 170, alignment: .topLeading)
                .background(Brand.card, in: RoundedRectangle(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(colors[i % colors.count].opacity(0.4)))
            }
        }
    }
}

struct Screen<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) { content }
                    .padding(24).frame(maxWidth: 1100).frame(maxWidth: .infinity)
            }
            .background(Brand.bg.ignoresSafeArea())
            .navigationTitle(title)
        }
    }
}
