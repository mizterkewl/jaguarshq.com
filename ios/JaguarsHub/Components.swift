// Building blocks that copy the web app's neon page parts: photo slider hero, stat strip,
// numbered rules, timeline and the "Pick your next step" cards.
import SwiftUI

struct Kicker: View {
    let text: String
    var color: Color = Brand.green
    var body: some View {
        Text(text.uppercased()).font(.orbitron(12)).tracking(2.2).foregroundStyle(color)
            .shadow(color: color.opacity(0.9), radius: 6)
    }
}

struct NeonTitle: View {
    let text: String
    var size: CGFloat = 28
    var glow: Color = Brand.pink
    var body: some View {
        Text(text.uppercased()).font(.bungee(size)).foregroundStyle(.white)
            .shadow(color: glow.opacity(0.55), radius: 12)
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct SectionTitle: View {
    let kicker: String
    let title: String
    var color: Color = Brand.green
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Kicker(text: kicker, color: color)
            NeonTitle(text: title, size: 26)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct NeonButton: View {
    let title: String
    var color: Color = Brand.pink
    var filled = true
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title).font(.rubik(16, .bold)).padding(.horizontal, 22).padding(.vertical, 12)
                .foregroundStyle(filled ? Color.white : Color.white)
                .background(Capsule().fill(filled ? color : Color.white.opacity(0.06)))
                .overlay(Capsule().stroke(filled ? .clear : Brand.line))
                .shadow(color: filled ? color.opacity(0.6) : .clear, radius: 12)
        }
        .buttonStyle(.plain)
    }
}

/// Neon card the web app uses everywhere.
struct Panel<Content: View>: View {
    var color: Color = Brand.pink
    @ViewBuilder let content: Content
    var body: some View {
        content
            .padding(20).frame(maxWidth: .infinity, alignment: .topLeading)
            .background(RoundedRectangle(cornerRadius: 22).fill(Color.white.opacity(0.035)))
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(color.opacity(0.45)))
            .shadow(color: color.opacity(0.12), radius: 18)
    }
}

/// The web app's photo slider hero: blurred fill, sharp photo, neon headline, dots, slow zoom.
struct HeroSlider: View {
    let photos: [String]
    let kicker: String
    let icon: String
    let title: String
    let text: String
    let color: Color
    let primary: (String, () -> Void)
    let secondary: (String, () -> Void)
    @State private var index = 0
    @State private var zoom = false
    private let timer = Timer.publish(every: 4.5, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            GeometryReader { geo in
                ZStack {
                    ForEach(Array(photos.enumerated()), id: \.offset) { i, name in
                        if let img = UIImage(named: name) {
                            ZStack {
                                Image(uiImage: img).resizable().scaledToFill()
                                    .frame(width: geo.size.width, height: geo.size.height)
                                    .blur(radius: 26).brightness(-0.25).saturation(1.3).clipped()
                                HStack {
                                    Spacer()
                                    Image(uiImage: img).resizable().scaledToFit()
                                        .frame(maxWidth: geo.size.width * 0.56, maxHeight: geo.size.height)
                                        .shadow(color: .black.opacity(0.8), radius: 30)
                                        .scaleEffect(i == index && zoom ? 1.04 : 1.0)
                                        .padding(.trailing, geo.size.width * 0.04)
                                }
                            }
                            .opacity(i == index ? 1 : 0)
                        }
                    }
                }
            }
            LinearGradient(colors: [.black.opacity(0.05), .black.opacity(0.55), .black.opacity(0.9)], startPoint: .trailing, endPoint: .leading)
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 10) {
                    Image(systemName: icon).font(.system(size: 15, weight: .bold)).foregroundStyle(color)
                        .frame(width: 34, height: 34).background(Circle().fill(Color.black.opacity(0.6)))
                        .overlay(Circle().stroke(color.opacity(0.8))).shadow(color: color, radius: 8)
                    Kicker(text: kicker, color: color)
                }
                Text(title.uppercased()).font(.bungee(44)).foregroundStyle(.white)
                    .shadow(color: color.opacity(0.9), radius: 16).shadow(color: color.opacity(0.5), radius: 34)
                    .fixedSize(horizontal: false, vertical: true)
                Text(text).font(.rubik(18)).foregroundStyle(.white.opacity(0.92)).frame(maxWidth: 560, alignment: .leading)
                HStack(spacing: 12) {
                    NeonButton(title: primary.0, color: Brand.pink, filled: true, action: primary.1)
                    NeonButton(title: secondary.0, filled: false, action: secondary.1)
                }
            }
            .padding(34)
            HStack(spacing: 8) {
                Spacer()
                ForEach(photos.indices, id: \.self) { i in
                    Capsule().fill(i == index ? color : Color.white.opacity(0.35))
                        .frame(width: i == index ? 26 : 10, height: 10)
                        .shadow(color: i == index ? color : .clear, radius: 6)
                        .onTapGesture { withAnimation(.easeInOut(duration: 0.8)) { index = i } }
                }
            }
            .padding(20)
        }
        .frame(height: 520)
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .overlay(RoundedRectangle(cornerRadius: 28).stroke(color.opacity(0.55), lineWidth: 1.5))
        .shadow(color: color.opacity(0.3), radius: 24)
        .onReceive(timer) { _ in
            guard photos.count > 1 else { return }
            zoom = false
            withAnimation(.easeInOut(duration: 1.1)) { index = (index + 1) % photos.count }
            withAnimation(.easeOut(duration: 4.5)) { zoom = true }
        }
        .onAppear { withAnimation(.easeOut(duration: 4.5)) { zoom = true } }
    }
}

struct StatStrip: View {
    let stats: [Stat]
    let colors: [Color]
    var body: some View {
        HStack(spacing: 12) {
            ForEach(Array(stats.enumerated()), id: \.element.id) { i, s in
                let c = colors[i % colors.count]
                VStack(alignment: .leading, spacing: 6) {
                    Text(s.value).font(.bungee(30)).foregroundStyle(c)
                        .shadow(color: c.opacity(0.8), radius: 10).minimumScaleFactor(0.5).lineLimit(1)
                    Text(s.label).font(.rubik(13)).foregroundStyle(Brand.mute)
                }
                .padding(16).frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 18).fill(Color.white.opacity(0.04)))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(c.opacity(0.45)))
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
        Panel(color: color) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 12) {
                    Image(systemName: icon).font(.system(size: 20, weight: .bold)).foregroundStyle(color)
                        .frame(width: 42, height: 42).background(RoundedRectangle(cornerRadius: 12).fill(color.opacity(0.18)))
                    Text(title).font(.rubik(24, .bold)).foregroundStyle(.white)
                }
                .padding(.bottom, 12)
                ForEach(Array(tips.enumerated()), id: \.element.id) { i, t in
                    HStack(alignment: .top, spacing: 12) {
                        Text("\(i + 1)").font(.rubik(13, .bold)).foregroundStyle(Brand.bg)
                            .frame(width: 28, height: 28).background(Circle().fill(color))
                            .shadow(color: color.opacity(0.8), radius: 6)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(t.title).font(.rubik(16, .bold)).foregroundStyle(.white)
                            Text(t.detail).font(.rubik(14)).foregroundStyle(Brand.mute)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.vertical, 11)
                    if i < tips.count - 1 { Rectangle().fill(Color.white.opacity(0.07)).frame(height: 1) }
                }
            }
        }
    }
}

struct Timeline: View {
    let steps: [Step]
    let colors: [Color]
    var body: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing)
                .frame(height: 3).opacity(0.6).padding(.horizontal, 30).padding(.top, 23)
            HStack(alignment: .top, spacing: 12) {
                ForEach(Array(steps.enumerated()), id: \.element.id) { i, s in
                    let c = colors[i % colors.count]
                    VStack(alignment: .leading, spacing: 6) {
                        Circle().fill(c).frame(width: 18, height: 18).shadow(color: c, radius: 8)
                        Text(s.when).font(.orbitron(12, bold: false)).foregroundStyle(c).padding(.top, 8)
                        Text(s.title).font(.rubik(17, .bold)).foregroundStyle(.white)
                        Text(s.detail).font(.rubik(14)).foregroundStyle(Brand.mute).fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(16).frame(maxWidth: .infinity, minHeight: 190, alignment: .topLeading)
                    .background(RoundedRectangle(cornerRadius: 18).fill(Color.white.opacity(0.035)))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(c.opacity(0.45)))
                }
            }
        }
    }
}

/// "Pick your next step" cards with a photo, like the web app's hub cards.
struct DeeperCard: View {
    let title: String
    let detail: String
    let icon: String
    let photo: String?
    let color: Color
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                if let p = photo, let img = UIImage(named: p) {
                    Image(uiImage: img).resizable().scaledToFill().frame(height: 150).frame(maxWidth: .infinity).clipped()
                }
                VStack(alignment: .leading, spacing: 6) {
                    Image(systemName: icon).font(.system(size: 24, weight: .bold)).foregroundStyle(color)
                        .shadow(color: color, radius: 8)
                    Text(title).font(.rubik(18, .bold)).foregroundStyle(.white)
                    Text(detail).font(.rubik(14)).foregroundStyle(Brand.mute).multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Open →").font(.rubik(15, .bold)).foregroundStyle(color).padding(.top, 4)
                }
                .padding(18).frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.04)))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(color.opacity(0.5)))
            .shadow(color: color.opacity(0.18), radius: 14)
        }
        .buttonStyle(.plain)
    }
}

/// Scrollable page body shared by the native pages.
struct NativePage<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) { content }
                .padding(28).frame(maxWidth: 1180).frame(maxWidth: .infinity)
        }
        .background(
            ZStack {
                Brand.bg
                RadialGradient(colors: [Brand.pink.opacity(0.14), .clear], center: .topLeading, startRadius: 10, endRadius: 700)
                RadialGradient(colors: [Brand.blue.opacity(0.12), .clear], center: .bottomTrailing, startRadius: 10, endRadius: 700)
            }
            .ignoresSafeArea()
        )
        .toolbar(.hidden, for: .navigationBar)
    }
}
