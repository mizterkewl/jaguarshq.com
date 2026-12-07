// Jaguars Academy Elite Inc. for iPad
// Mirrors the Jaguar web app: same neon look, same menu (with the Roster, Train & Fuel and
// School Advisory submenus), same pages. Web pages load inside the app; Train & Fuel and
// School Advisory main pages are native and add offline tools.
import SwiftUI

enum Brand {
    static let pink = Color(red: 1.00, green: 0.18, blue: 0.58)      // #ff2e93
    static let blue = Color(red: 0.12, green: 0.71, blue: 1.00)      // #1fb6ff
    static let green = Color(red: 0.24, green: 1.00, blue: 0.43)     // #3dff6e
    static let orange = Color(red: 1.00, green: 0.70, blue: 0.13)    // #ffb320
    static let ember = Color(red: 1.00, green: 0.48, blue: 0.10)     // #ff7a1a
    static let purple = Color(red: 0.69, green: 0.42, blue: 1.00)    // #b06bff
    static let cyan = Color(red: 0.31, green: 0.95, blue: 1.00)      // #4ff3ff
    static let cash = Color(red: 0.00, green: 0.84, blue: 0.20)      // #00d632
    static let bg = Color(red: 0.027, green: 0.031, blue: 0.047)     // #07080c
    static let panel = Color(red: 0.059, green: 0.071, blue: 0.106)  // #0f121b
    static let card = Color.white.opacity(0.05)
    static let line = Color.white.opacity(0.12)
    static let mute = Color(red: 0.67, green: 0.69, blue: 0.78)      // #aab1c8
}

extension Font {
    static func bungee(_ size: CGFloat) -> Font { .custom("Bungee-Regular", size: size) }
    static func orbitron(_ size: CGFloat, bold: Bool = true) -> Font { .custom(bold ? "Orbitron-Bold" : "Orbitron-Medium", size: size) }
    static func rubik(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .custom(weight == .bold || weight == .heavy || weight == .black ? "Rubik-Bold"
                : weight == .medium || weight == .semibold ? "Rubik-Medium" : "Rubik-Regular", size: size)
    }
}

enum Links {
    static let teamApp = URL(string: "https://claude.ai/artifact/JoZ21Ru4hfBoZrgiMs53CT")!
    static let website = URL(string: "https://jaguarshq.com/")!
    static let privacy = URL(string: "https://github.com/mizterkewl/jaguarshq.com/blob/main/ios/PRIVACY.md")!
    static let ncaa = URL(string: "https://web3.ncaa.org/ecwr3/")!
    static let fafsa = URL(string: "https://studentaid.gov/h/apply-for-aid/fafsa")!
}

/// Every page in the web app's menu. `trainHome` and `schoolHome` are native; the rest load in the team app.
enum Route: String, Hashable, CaseIterable, Identifiable {
    case home, schedule
    case roster, stats, travel, reports
    case boxscores, gallery, shotlab
    case trainHome, strength, nutrition
    case schoolHome, highschool, college, colleges, finder
    case store, donate, contact, account

    var id: String { rawValue }
    var isNative: Bool { self == .trainHome || self == .schoolHome }
    /// The web app's #hash for this page.
    var hash: String { self == .trainHome ? "train" : self == .schoolHome ? "advisory" : rawValue }

    static func from(hash: String) -> Route? {
        switch hash {
        case "train": return .trainHome
        case "advisory": return .schoolHome
        case "", "highlights": return .home
        case "orders": return .store
        default: return Route(rawValue: hash)
        }
    }

    var title: String {
        switch self {
        case .home: return "Home"
        case .schedule: return "Schedule"
        case .roster: return "Full Roster"
        case .stats: return "Player Stats"
        case .travel: return "Travel"
        case .reports: return "Report Cards"
        case .boxscores: return "Box Scores"
        case .gallery: return "Gallery"
        case .shotlab: return "Shot Lab"
        case .trainHome: return "Overview"
        case .strength: return "Strength & Conditioning"
        case .nutrition: return "Nutrition"
        case .schoolHome: return "Overview"
        case .highschool: return "High School"
        case .college: return "College Hub"
        case .colleges: return "College Directory"
        case .finder: return "College Finder"
        case .store: return "Store & Orders"
        case .donate: return "Donate"
        case .contact: return "Contact"
        case .account: return "Sign In / Account"
        }
    }

    var icon: String {
        switch self {
        case .home: return "house"
        case .schedule: return "calendar"
        case .roster: return "person.3"
        case .stats: return "chart.bar"
        case .travel: return "bus"
        case .reports: return "doc.text"
        case .boxscores: return "tablecells"
        case .gallery: return "photo.on.rectangle"
        case .shotlab: return "basketball"
        case .trainHome: return "sparkles"
        case .strength: return "dumbbell"
        case .nutrition: return "fork.knife"
        case .schoolHome: return "sparkles"
        case .highschool: return "building.columns"
        case .college: return "graduationcap"
        case .colleges: return "list.bullet.rectangle"
        case .finder: return "magnifyingglass"
        case .store: return "bag"
        case .donate: return "heart.circle"
        case .contact: return "bubble.left"
        case .account: return "person.crop.circle"
        }
    }

    var color: Color {
        switch self {
        case .home, .store: return Brand.pink
        case .schedule: return Brand.blue
        case .roster, .stats, .travel, .reports: return Brand.orange
        case .boxscores: return Brand.green
        case .gallery: return Brand.cyan
        case .shotlab: return Brand.ember
        case .trainHome, .strength, .nutrition: return Brand.green
        case .schoolHome, .highschool, .college, .colleges, .finder: return Brand.purple
        case .donate: return Brand.cash
        case .contact: return Brand.green
        case .account: return Brand.mute
        }
    }
}

@main
struct JaguarsApp: App {
    init() {
        UINavigationBar.appearance().largeTitleTextAttributes = [.font: UIFont(name: "Bungee-Regular", size: 30) ?? .boldSystemFont(ofSize: 30), .foregroundColor: UIColor.white]
        UINavigationBar.appearance().titleTextAttributes = [.font: UIFont(name: "Orbitron-Bold", size: 16) ?? .boldSystemFont(ofSize: 16), .foregroundColor: UIColor.white]
    }
    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.dark)
                .tint(Brand.pink)
        }
    }
}

struct RootView: View {
    @StateObject private var team = TeamWebModel()
    @State private var route: Route? = {
        // For App Store screenshots: -JAEStartRoute <route>
        let a = ProcessInfo.processInfo.arguments
        if let i = a.firstIndex(of: "-JAEStartRoute"), i + 1 < a.count, let r = Route(rawValue: a[i + 1]) { return r }
        return .home
    }()
    @State private var columns: NavigationSplitViewVisibility = .all

    var body: some View {
        NavigationSplitView(columnVisibility: $columns) {
            Sidebar(selection: $route)
                .navigationSplitViewColumnWidth(min: 260, ideal: 290, max: 320)
        } detail: {
            ZStack {
                Brand.bg.ignoresSafeArea()
                TeamPage(model: team)
                    .opacity((route ?? .home).isNative ? 0 : 1)
                if route == .trainHome { TrainHome(go: { route = $0 }) }
                if route == .schoolHome { SchoolHome(go: { route = $0 }) }
            }
        }
        .navigationSplitViewStyle(.balanced)
        .onChange(of: route) { r in
            if let r = r, !r.isNative { team.go(r) }
        }
        .onReceive(team.$webRoute) { hash in
            guard let hash = hash, let r = Route.from(hash: hash), r != route else { return }
            route = r
        }
        .onAppear { if let r = route, !r.isNative { team.pending = r } }
    }
}

// MARK: Sidebar (the web app's menu)

struct Sidebar: View {
    @Binding var selection: Route?
    @State private var rosterOpen = true
    @State private var trainOpen = true
    @State private var schoolOpen = true

    var body: some View {
        List(selection: $selection) {
            BrandHeader()
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 8, leading: 8, bottom: 14, trailing: 8))
            Section {
                row(.home)
                row(.schedule)
                DisclosureGroup(isExpanded: $rosterOpen) {
                    row(.roster); row(.stats); row(.travel); row(.reports)
                } label: { groupLabel("Roster", "person.3.fill", Brand.orange) }
                row(.boxscores)
                row(.gallery)
                row(.shotlab)
                DisclosureGroup(isExpanded: $trainOpen) {
                    row(.trainHome); row(.strength); row(.nutrition)
                } label: { groupLabel("Train & Fuel", "dumbbell.fill", Brand.green) }
                DisclosureGroup(isExpanded: $schoolOpen) {
                    row(.schoolHome); row(.highschool); row(.college); row(.colleges); row(.finder)
                } label: { groupLabel("School Advisory", "graduationcap.fill", Brand.purple) }
                row(.store)
                row(.donate)
                row(.contact)
                row(.account)
            }
            Section {
                ShareLink(item: Links.website) { Label("Share the Jaguars", systemImage: "square.and.arrow.up") }
                    .font(.rubik(15))
                Link(destination: Links.privacy) { Label("Privacy policy", systemImage: "hand.raised") }
                    .font(.rubik(15))
                Text("© 2026-2027 Jaguars Academy Elite Inc.\nCo-op City, Bronx · since 2012")
                    .font(.rubik(12)).foregroundStyle(Brand.mute)
            }
        }
        .listStyle(.sidebar)
        .scrollContentBackground(.hidden)
        .background(SidebarBackground())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func row(_ r: Route) -> some View {
        Label {
            Text(r.title).font(.rubik(15, .medium)).foregroundStyle(.white)
        } icon: {
            Image(systemName: r.icon).foregroundStyle(r.color)
        }
        .tag(r)
        .listRowBackground(
            RoundedRectangle(cornerRadius: 14)
                .fill(LinearGradient(colors: selection == r ? [Brand.pink.opacity(0.35), Brand.blue.opacity(0.2)] : [.clear, .clear],
                                     startPoint: .leading, endPoint: .trailing))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(selection == r ? Brand.pink.opacity(0.6) : .clear))
                .shadow(color: selection == r ? Brand.pink.opacity(0.35) : .clear, radius: 10)
                .padding(.vertical, 2).padding(.horizontal, 6)
        )
    }

    private func groupLabel(_ t: String, _ icon: String, _ c: Color) -> some View {
        Label {
            Text(t).font(.rubik(15, .bold)).foregroundStyle(.white)
        } icon: {
            Image(systemName: icon).foregroundStyle(c)
        }
    }
}

struct BrandHeader: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let logo = UIImage(named: "jaelogo.jpg") {
                Image(uiImage: logo).resizable().scaledToFill()
                    .frame(width: 76, height: 76).clipShape(Circle())
                    .overlay(Circle().stroke(Brand.pink, lineWidth: 3))
                    .shadow(color: Brand.pink.opacity(0.8), radius: 12)
            }
            Text("JAGUARS\nACADEMY\nELITE INC.").font(.bungee(21)).foregroundStyle(.white)
                .shadow(color: Brand.pink.opacity(0.7), radius: 10)
            Text("CO-OP CITY, BRONX · 501(C)(3) NONPROFIT").font(.orbitron(10, bold: false)).tracking(1.2)
                .foregroundStyle(Brand.cyan)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 10)
    }
}

struct SidebarBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Brand.panel, Color(red: 0.06, green: 0.07, blue: 0.11)], startPoint: .top, endPoint: .bottom)
            Shards().opacity(0.18)
            HStack {
                Spacer()
                LinearGradient(colors: [Brand.pink, Brand.blue, Brand.green], startPoint: .top, endPoint: .bottom).frame(width: 3)
            }
        }
        .ignoresSafeArea()
    }
}

/// The web app's diagonal pink and blue shard pattern.
struct Shards: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            func shard(_ pts: [CGPoint], _ c: Color) {
                var p = Path()
                p.move(to: pts[0])
                for pt in pts.dropFirst() { p.addLine(to: pt) }
                p.closeSubpath()
                ctx.fill(p, with: .color(c))
            }
            shard([CGPoint(x: 0, y: h * 0.55), CGPoint(x: w * 0.75, y: 0), CGPoint(x: w, y: 0), CGPoint(x: 0, y: h * 0.75)], Brand.pink)
            shard([CGPoint(x: w, y: h * 0.25), CGPoint(x: w * 0.15, y: h), CGPoint(x: w * 0.4, y: h), CGPoint(x: w, y: h * 0.45)], Brand.blue)
            shard([CGPoint(x: w * 0.55, y: 0), CGPoint(x: w * 0.62, y: 0), CGPoint(x: 0, y: h * 0.62), CGPoint(x: 0, y: h * 0.56)], Brand.blue)
        }
    }
}
