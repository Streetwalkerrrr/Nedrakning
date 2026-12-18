import Intents
import SwiftUI
import WidgetKit

struct Nedrakningspost: TimelineEntry {
    let date: Date
    let handelse: Handelse?
}

struct Nedrakningsleverantor: IntentTimelineProvider {
    func placeholder(in context: Context) -> Nedrakningspost {
        let nu = Date.now
        return Nedrakningspost(date: nu, handelse: Handelse(namn: "Semester", datum: nu.addingTimeInterval(14_400)))
    }

    func getSnapshot(for configuration: NedrakningsvalIntent, in context: Context, completion: @escaping (Nedrakningspost) -> Void) {
        if context.isPreview && configuration.handelsekod == nil {
            completion(placeholder(in: context))
        } else {
            completion(post(for: configuration, vid: .now))
        }
    }

    func getTimeline(for configuration: NedrakningsvalIntent, in context: Context, completion: @escaping (Timeline<Nedrakningspost>) -> Void) {
        completion(tidslinje(for: configuration))
    }

    private func tidslinje(for configuration: NedrakningsvalIntent) -> Timeline<Nedrakningspost> {
        let start = post(for: configuration, vid: .now)
        guard let handelse = start.handelse, handelse.datum > start.date else {
            return Timeline(entries: [start], policy: .never)
        }
        var poster = [start]
        var datum = start.date
        // Dagar och timmar växlar via tidslinjen. Under sista dygnet uppdaterar iOS timern.
        while handelse.datum.timeIntervalSince(datum) >= Nedrakningsformat.dygn && poster.count < 32 {
            datum = Nedrakningsformat.nastaAndring(for: handelse, fran: datum)
            poster.append(Nedrakningspost(date: datum, handelse: handelse))
        }
        guard handelse.datum.timeIntervalSince(datum) < Nedrakningsformat.dygn else {
            return Timeline(entries: poster, policy: .atEnd)
        }
        poster.append(Nedrakningspost(date: handelse.datum, handelse: handelse))
        return Timeline(entries: poster, policy: .never)
    }

    private func post(for configuration: NedrakningsvalIntent, vid datum: Date) -> Nedrakningspost {
        let handelse = configuration.handelsekod.flatMap { Handelse(widgetkod: $0) }
        return Nedrakningspost(date: datum, handelse: handelse)
    }
}

struct Nedrakningsvy: View {
    @Environment(\.widgetFamily) private var familj
    let entry: Nedrakningspost

    var body: some View {
        if #available(iOS 17.0, *) {
            innehall.containerBackground(for: .widget) { Color.indigo.opacity(0.12) }
        } else if familj == .accessoryRectangular {
            innehall
        } else {
            innehall
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.indigo.opacity(0.12))
        }
    }

    private var innehall: some View {
        Group {
            if let handelse = entry.handelse {
                VStack(alignment: .leading, spacing: familj == .accessoryRectangular ? 3 : 8) {
                    Text(handelse.namn)
                        .font(.headline)
                        .lineLimit(familj == .accessoryRectangular ? 1 : 2)
                        .widgetAccentable()
                    tid(for: handelse)
                        .font(familj == .accessoryRectangular ? .headline : .title2)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.55)
                    if familj == .systemSmall || familj == .systemMedium {
                        Text(handelse.datumtext)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Label("Nedräkning", systemImage: "hourglass")
                        .font(.headline)
                    Text(familj == .accessoryRectangular ? "Ange händelsekod" : "Klistra in en giltig kod via Redigera widget.")
                        .font(.caption)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func tid(for handelse: Handelse) -> Text {
        let kvar = handelse.datum.timeIntervalSince(entry.date)
        if kvar > 0 && kvar < Nedrakningsformat.dygn {
            return Text(timerInterval: entry.date...handelse.datum, countsDown: true)
        }
        return Text(Nedrakningsformat.text(for: handelse, fran: entry.date))
    }
}

@main
struct NedrakningWidget: Widget {
    var body: some WidgetConfiguration {
        IntentConfiguration(kind: "NedrakningWidget", intent: NedrakningsvalIntent.self, provider: Nedrakningsleverantor()) {
            Nedrakningsvy(entry: $0)
        }
        .configurationDisplayName("Nedräkning")
        .description("Visa hur lång tid det är kvar till en händelse.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}
