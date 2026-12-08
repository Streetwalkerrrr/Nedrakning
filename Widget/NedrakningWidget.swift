import AppIntents
import SwiftUI
import WidgetKit

struct Widgetinstallning: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Nedräkning"
    static let description = IntentDescription("Klistra in en händelsekod från appen Nedräkning.")

    @Parameter(title: "Händelsekod")
    var handelsekod: String?

    static var parameterSummary: some ParameterSummary {
        Summary("Händelsekod: \(\.$handelsekod)")
    }
}

struct Nedrakningspost: TimelineEntry {
    let date: Date
    let handelse: Handelse?
}

struct Nedrakningsleverantor: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> Nedrakningspost {
        let nu = Date.now
        return Nedrakningspost(date: nu, handelse: Handelse(namn: "Semester", datum: nu.addingTimeInterval(14_400)))
    }

    func snapshot(for configuration: Widgetinstallning, in context: Context) async -> Nedrakningspost {
        if context.isPreview && configuration.handelsekod == nil { return placeholder(in: context) }
        return post(for: configuration, vid: .now)
    }

    func timeline(for configuration: Widgetinstallning, in context: Context) async -> Timeline<Nedrakningspost> {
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

    private func post(for configuration: Widgetinstallning, vid datum: Date) -> Nedrakningspost {
        let handelse = configuration.handelsekod.flatMap { Handelse(widgetkod: $0) }
        return Nedrakningspost(date: datum, handelse: handelse)
    }
}

struct Nedrakningsvy: View {
    @Environment(\.widgetFamily) private var familj
    let entry: Nedrakningspost

    var body: some View {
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
        .containerBackground(for: .widget) {
            Color.indigo.opacity(0.12)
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
        AppIntentConfiguration(kind: "NedrakningWidget", intent: Widgetinstallning.self, provider: Nedrakningsleverantor()) {
            Nedrakningsvy(entry: $0)
        }
        .configurationDisplayName("Nedräkning")
        .description("Visa hur lång tid det är kvar till en händelse.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}
