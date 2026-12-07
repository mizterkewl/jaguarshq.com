// More tab: contact, social media, support the team, about.
import SwiftUI

struct MoreTab: View {
    private var version: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(v) (\(b))"
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 16) {
                        Image(systemName: "pawprint.fill").font(.system(size: 34)).foregroundStyle(Brand.pink)
                            .frame(width: 64, height: 64).background(Brand.card, in: RoundedRectangle(cornerRadius: 16))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Jaguars Academy Elite Inc.").font(.headline)
                            Text("Co-op City, Bronx · 501(c)(3) nonprofit · since 2012").font(.subheadline).foregroundStyle(Brand.mute)
                        }
                    }
                    .padding(.vertical, 6)
                }
                Section("Contact") {
                    Link(destination: Links.email) { Label("Email thejaeinc@gmail.com", systemImage: "envelope.fill") }
                    Link(destination: Links.whatsapp) { Label("Message us on WhatsApp", systemImage: "message.fill") }
                }
                Section("Follow the Jaguars") {
                    Link(destination: Links.instagram) { Label("Instagram @thejaeinc", systemImage: "camera.fill") }
                    Link(destination: Links.threads) { Label("Threads @thejaeinc", systemImage: "at") }
                    Link(destination: Links.youtube) { Label("YouTube @thejaeinc", systemImage: "play.rectangle.fill") }
                    Link(destination: Links.website) { Label("jaguarshq.com", systemImage: "globe") }
                }
                Section {
                    Link(destination: Links.donate) { Label("Sponsor or donate on jaguarshq.com", systemImage: "heart.fill") }
                    Link(destination: Links.store) { Label("Team store", systemImage: "bag.fill") }
                } header: { Text("Support the team") } footer: {
                    Text("Opens jaguarshq.com in Safari.")
                }
                Section("About") {
                    ShareLink(item: Links.website) { Label("Share the Jaguars", systemImage: "square.and.arrow.up") }
                    Link(destination: Links.privacy) { Label("Privacy policy", systemImage: "hand.raised.fill") }
                    HStack { Text("Version"); Spacer(); Text(version).foregroundStyle(Brand.mute) }
                    Text("© 2026-2027 Jaguars Academy Elite Inc. All rights reserved.").font(.footnote).foregroundStyle(Brand.mute)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Brand.bg.ignoresSafeArea())
            .navigationTitle("More")
        }
    }
}
