import SwiftUI
import WidgetKit

private let group = "group.com.soloquestapp.soloquest"
private let ink = Color(red: 0.09, green: 0.125, blue: 0.247)
private let sky = Color(red: 0.75, green: 0.894, blue: 1)
private let yellow = Color(red: 1, green: 0.827, blue: 0.353)
private let water = Color(red: 0.29, green: 0.66, blue: 0.94)

/// The app writes finished strings; the timeline only picks what is current.
struct Snapshot: TimelineEntry {
    struct Prayer: Decodable { let n: String; let c: String; let t: Double }
    let date: Date
    private let d = UserDefaults(suiteName: group)

    init(date: Date) { self.date = date }

    func text(_ k: String, _ fallback: String = "Solo Quest") -> String { d?.string(forKey: k) ?? fallback }
    func int(_ k: String) -> Int { d?.integer(forKey: k) ?? 0 }
    var rtl: Bool { d?.bool(forKey: "rtl") ?? false }
    private func list<T: Decodable>(_ k: String, _: T.Type) -> [T] {
        (try? JSONDecoder().decode([T].self, from: Data(text(k, "[]").utf8))) ?? []
    }
    var prayers: [Prayer] { list("prayers", Prayer.self) }
    var next: Prayer? { prayers.first { $0.t / 1000 > date.timeIntervalSince1970 } }
    var items: [String] { sameDay ? list("items", String.self) : [] }
    var sameDay: Bool {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date) == text("day", "")
    }
    func pose(_ k: String) -> UIImage? {
        guard let p = d?.string(forKey: k), let i = UIImage(contentsOfFile: p) else { return nil }
        return i.preparingThumbnail(of: CGSize(width: 224, height: 224))
    }
}

struct Provider: TimelineProvider {
    func placeholder(in _: Context) -> Snapshot { Snapshot(date: .now) }
    func getSnapshot(in _: Context, completion: @escaping (Snapshot) -> Void) { completion(Snapshot(date: .now)) }
    func getTimeline(in _: Context, completion: @escaping (Timeline<Snapshot>) -> Void) {
        let now = Date.now
        let midnight = Calendar.current.startOfDay(for: now.addingTimeInterval(86400 + 7200))
        let prayers = Snapshot(date: now).prayers.map { Date(timeIntervalSince1970: $0.t / 1000 + 1) }
        let dates = [now] + ([midnight] + prayers).filter { $0 > now }.sorted().prefix(12)
        completion(Timeline(entries: dates.map(Snapshot.init), policy: .atEnd))
    }
}

private struct Pose: View {
    let image: UIImage?
    var body: some View {
        if let image { Image(uiImage: image).resizable().scaledToFit().accessibilityHidden(true) }
    }
}

private extension View {
    @ViewBuilder func card(_ e: Snapshot, _ route: String, _ color: Color = .white) -> some View {
        let v = foregroundColor(ink)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .environment(\.layoutDirection, e.rtl ? .rightToLeft : .leftToRight)
            .widgetURL(URL(string: "soloquest://\(route)"))
        if #available(iOS 17, *) { v.containerBackground(color, for: .widget) } else { v.padding().background(color) }
    }
}

struct PrayerView: View {
    let e: Snapshot
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(e.text("prayerLabel", "Next prayer")).font(.caption.weight(.semibold))
            Text(e.next?.n ?? e.text("prayerEmpty")).font(.system(.title3, design: .rounded).bold())
            Text(e.next?.c ?? "").font(.system(.largeTitle, design: .rounded).bold())
        }
        .minimumScaleFactor(0.6).frame(maxWidth: .infinity, alignment: .leading).card(e, "prayer", sky)
    }
}

struct StreakView: View {
    let e: Snapshot
    var body: some View {
        VStack { Pose(image: e.pose("poseStreak")); Text(e.text("streakText")).font(.system(.headline, design: .rounded)) }
            .minimumScaleFactor(0.6).card(e, "home")
    }
}

struct TodayView: View {
    let e: Snapshot
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(e.text(e.sameDay ? "todayText" : "newDayText")).font(.system(.headline, design: .rounded))
                ForEach(Array(e.items.prefix(3).enumerated()), id: \.offset) { Text("○  \($0.element)").font(.subheadline).lineLimit(1) }
            }
            Spacer(minLength: 4)
            Pose(image: e.pose("poseToday")).frame(maxWidth: 90)
        }.card(e, "quests")
    }
}

struct WaterView: View {
    let e: Snapshot
    var body: some View {
        HStack(spacing: 10) {
            Pose(image: e.pose("poseWater")).frame(maxWidth: 80)
            VStack(alignment: .leading) {
                Text(e.text(e.sameDay ? "waterText" : "waterZero")).font(.system(.headline, design: .rounded))
                ProgressView(value: e.sameDay ? Double(e.int("waterPct")) : 0, total: 100).tint(water)
            }
            // Opens the app, which then adds the glass exactly once.
            Link(destination: URL(string: "soloquest://water?add=\(max(e.int("glass"), 1))")!) {
                Text("+").font(.title.bold()).frame(width: 48, height: 48)
                    .background(Circle().fill(yellow)).overlay(Circle().stroke(ink, lineWidth: 2))
            }.accessibilityLabel(e.text("addLabel", "Add water"))
        }.card(e, "water")
    }
}

private func config<V: View>(_ kind: String, _ name: LocalizedStringKey, _ f: [WidgetFamily], @ViewBuilder _ v: @escaping (Snapshot) -> V) -> some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: Provider(), content: v).configurationDisplayName(name).supportedFamilies(f)
}

struct NextPrayerWidget: Widget { var body: some WidgetConfiguration { config("NextPrayerWidget", "Next prayer", [.systemSmall]) { PrayerView(e: $0) } } }
struct StreakWidget: Widget { var body: some WidgetConfiguration { config("StreakWidget", "Streak", [.systemSmall]) { StreakView(e: $0) } } }
struct TodayWidget: Widget { var body: some WidgetConfiguration { config("TodayWidget", "Today", [.systemMedium]) { TodayView(e: $0) } } }
struct WaterWidget: Widget { var body: some WidgetConfiguration { config("WaterWidget", "Water", [.systemMedium]) { WaterView(e: $0) } } }

@main
struct QuestWidgets: WidgetBundle {
    var body: some Widget { NextPrayerWidget(); StreakWidget(); TodayWidget(); WaterWidget() }
}
