// School Advisory main page: the web app's School Advisory page, plus a personal college
// checklist that works offline.
import SwiftUI

struct SchoolHome: View {
    let go: (Route) -> Void

    var body: some View {
        NativePage {
            HeroSlider(photos: (1...8).map { "school\($0).jpg" }, kicker: "School Advisory", icon: "book.fill",
                       title: "Every Jaguar is headed to college.",
                       text: "High school admissions, NCAA rules, recruiting, college deadlines and paying for school. Basketball opens the door. School keeps it open.",
                       color: Brand.purple,
                       primary: ("High school", { go(.highschool) }),
                       secondary: ("College hub", { go(.college) }))
            StatStrip(stats: Content.schoolStats, colors: [Brand.green, Brand.orange, Brand.blue, Brand.pink])

            SectionTitle(kicker: "Quick facts", title: "What every Jaguar needs to know", color: Brand.purple)
            HStack(alignment: .top, spacing: 16) {
                TipList(title: "School", icon: "book.fill", color: Brand.orange, tips: Content.school)
                TipList(title: "College & recruiting", icon: "graduationcap.fill", color: Brand.blue, tips: Content.college)
            }

            SectionTitle(kicker: "The roadmap", title: "Four years to college", color: Brand.pink)
            Timeline(steps: Content.roadmap, colors: [Brand.orange, Brand.blue, Brand.purple, Brand.green])

            SectionTitle(kicker: "Jaguar tools · works offline", title: "My college checklist", color: Brand.cyan)
            ChecklistCard()

            SectionTitle(kicker: "Go deeper", title: "Pick your next step", color: Brand.purple)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)], spacing: 16) {
                DeeperCard(title: "High School", detail: "Admissions, SHSAT, TACHS, SAT, PSAT, ACT and Regents.",
                           icon: "building.columns.fill", photo: "school1.jpg", color: Brand.orange) { go(.highschool) }
                DeeperCard(title: "College Hub", detail: "Deadlines, paying for college, NCAA rules and camps.",
                           icon: "graduationcap.fill", photo: "school2.jpg", color: Brand.blue) { go(.college) }
                DeeperCard(title: "College Directory", detail: "Every D1, D2, D3, JUCO and HBCU program.",
                           icon: "list.bullet.rectangle.fill", photo: "school3.jpg", color: Brand.purple) { go(.colleges) }
                DeeperCard(title: "College Finder", detail: "Answer a few questions and get schools that fit.",
                           icon: "magnifyingglass", photo: "school4.jpg", color: Brand.green) { go(.finder) }
            }
            HStack(spacing: 12) {
                Link(destination: Links.ncaa) {
                    Text("NCAA Eligibility Center ↗").font(.rubik(15, .bold)).padding(.horizontal, 18).padding(.vertical, 11)
                        .background(Capsule().fill(Brand.blue)).foregroundStyle(.white).shadow(color: Brand.blue.opacity(0.6), radius: 10)
                }
                Link(destination: Links.fafsa) {
                    Text("FAFSA at studentaid.gov ↗").font(.rubik(15, .bold)).padding(.horizontal, 18).padding(.vertical, 11)
                        .background(Capsule().fill(Color.white.opacity(0.06))).overlay(Capsule().stroke(Brand.line)).foregroundStyle(.white)
                }
            }
            Text("NCAA rules and aid dates can change. Always confirm on eligibilitycenter.org, studentaid.gov and with your school counselor.")
                .font(.rubik(13)).foregroundStyle(Brand.mute)
        }
    }
}

struct ChecklistCard: View {
    @AppStorage("jae.grade") private var grade = "9th grade"
    @AppStorage("jae.checked") private var checkedRaw = ""
    private let grades = ["9th grade", "10th grade", "11th grade", "12th grade"]

    private var checked: Set<String> { Set(checkedRaw.split(separator: "|").map(String.init)) }

    private func toggle(_ item: String) {
        var s = checked
        if s.contains(item) { s.remove(item) } else { s.insert(item) }
        checkedRaw = s.sorted().joined(separator: "|")
    }

    var body: some View {
        let items = Content.checklist[grade] ?? []
        let done = items.filter { checked.contains($0) }.count
        Panel(color: Brand.purple) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Label("Grade by grade", systemImage: "checklist").font(.rubik(22, .bold))
                    Spacer()
                    Text("\(done) of \(items.count) done").font(.orbitron(13, bold: false))
                        .foregroundStyle(done == items.count ? Brand.green : Brand.mute)
                }
                HStack(spacing: 8) {
                    ForEach(grades, id: \.self) { g in
                        Button { grade = g } label: {
                            Text(g).font(.rubik(14, .medium)).padding(.horizontal, 14).padding(.vertical, 8)
                                .background(Capsule().fill(grade == g ? Brand.purple.opacity(0.35) : Color.white.opacity(0.05)))
                                .overlay(Capsule().stroke(grade == g ? Brand.purple : Brand.line))
                                .shadow(color: grade == g ? Brand.purple.opacity(0.6) : .clear, radius: 8)
                                .foregroundStyle(.white)
                        }
                        .buttonStyle(.plain)
                    }
                }
                ForEach(items, id: \.self) { item in
                    Button { toggle(item) } label: {
                        HStack(spacing: 12) {
                            Image(systemName: checked.contains(item) ? "checkmark.circle.fill" : "circle")
                                .font(.title2).foregroundStyle(checked.contains(item) ? Brand.green : Brand.mute)
                                .shadow(color: checked.contains(item) ? Brand.green : .clear, radius: 6)
                            Text(item).font(.rubik(16)).foregroundStyle(.white).multilineTextAlignment(.leading)
                                .strikethrough(checked.contains(item), color: Brand.mute)
                            Spacer()
                        }
                    }
                    .buttonStyle(.plain)
                }
                Text("Saved on this iPad only.").font(.rubik(13)).foregroundStyle(Brand.mute)
            }
        }
    }
}
