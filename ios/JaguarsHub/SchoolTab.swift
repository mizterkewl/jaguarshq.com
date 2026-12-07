// School Advisory tab: quick facts, 4-year roadmap and a personal checklist. Works offline.
import SwiftUI

struct SchoolTab: View {
    var body: some View {
        Screen(title: "School Advisory") {
            SectionHeader(kicker: "School Advisory", title: "Every Jaguar is headed to college", color: Brand.purple)
            StatStrip(stats: Content.schoolStats, colors: [Brand.green, Brand.orange, Brand.blue, Brand.pink])
            ChecklistCard()
            SectionHeader(kicker: "Quick facts", title: "What every Jaguar needs to know", color: Brand.purple)
            HStack(alignment: .top, spacing: 16) {
                TipList(title: "School", icon: "book.fill", color: Brand.orange, tips: Content.school)
                TipList(title: "College & recruiting", icon: "graduationcap.fill", color: Brand.blue, tips: Content.college)
            }
            SectionHeader(kicker: "The roadmap", title: "Four years to college", color: Brand.pink)
            Timeline(steps: Content.roadmap, colors: [Brand.orange, Brand.blue, Brand.purple, Brand.green])
            HStack(spacing: 12) {
                Link(destination: Links.ncaa) { Label("NCAA Eligibility Center", systemImage: "arrow.up.right.square") }
                    .buttonStyle(.borderedProminent).tint(Brand.blue)
                Link(destination: Links.fafsa) { Label("FAFSA at studentaid.gov", systemImage: "arrow.up.right.square") }
                    .buttonStyle(.bordered)
            }
            Text("NCAA rules and aid dates can change. Always confirm on eligibilitycenter.org, studentaid.gov and with your school counselor.")
                .font(.footnote).foregroundStyle(Brand.mute)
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
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("My college checklist", systemImage: "checklist").font(.title2.weight(.bold))
                Spacer()
                Text("\(done) of \(items.count) done").foregroundStyle(done == items.count ? Brand.green : Brand.mute)
            }
            Picker("Grade", selection: $grade) {
                ForEach(grades, id: \.self) { Text($0).tag($0) }
            }
            .pickerStyle(.segmented)
            ForEach(items, id: \.self) { item in
                Button { toggle(item) } label: {
                    HStack(spacing: 12) {
                        Image(systemName: checked.contains(item) ? "checkmark.circle.fill" : "circle")
                            .font(.title2).foregroundStyle(checked.contains(item) ? Brand.green : Brand.mute)
                        Text(item).foregroundStyle(.white).multilineTextAlignment(.leading)
                            .strikethrough(checked.contains(item), color: Brand.mute)
                        Spacer()
                    }
                }
                .buttonStyle(.plain)
            }
            Text("Saved on this iPad only.").font(.footnote).foregroundStyle(Brand.mute)
        }
        .padding(20).frame(maxWidth: .infinity, alignment: .leading)
        .background(Brand.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Brand.purple.opacity(0.4)))
    }
}
