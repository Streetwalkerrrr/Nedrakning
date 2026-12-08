import Foundation

struct Handelse: Codable, Identifiable {
    var id = UUID()
    var namn: String
    var datum: Date
    // Äldre sparade händelser saknar tidszon och fortsätter ha ett klockslag.
    var heldagstidszon: String?

    var arHeldag: Bool { heldagstidszon != nil }

    var tidszon: TimeZone {
        heldagstidszon.flatMap(TimeZone.init(identifier:)) ?? .current
    }

    var datumtext: String {
        var format = Date.FormatStyle(
            date: .abbreviated,
            time: arHeldag ? .omitted : .shortened
        ).locale(Locale(identifier: "sv_SE"))
        format.timeZone = tidszon
        return datum.formatted(format)
    }

    var widgetkod: String {
        let tidpunkt = ISO8601DateFormatter().string(from: datum)
        if let heldagstidszon {
            return "Heldag \(heldagstidszon) \(tidpunkt) | \(namn)"
        }
        return "\(tidpunkt) | \(namn)"
    }

    init(namn: String, datum: Date, heldagstidszon: String? = nil) {
        self.namn = namn
        self.datum = datum
        self.heldagstidszon = heldagstidszon
    }

    init?(widgetkod: String) {
        guard let avskiljare = widgetkod.range(of: " | ") else { return nil }
        let huvud = widgetkod[..<avskiljare.lowerBound].trimmingCharacters(in: .whitespacesAndNewlines)
        let delar = huvud.split(separator: " ")
        let tidszon: String?
        let tidpunkt: String
        if delar.count == 3 && delar[0] == "Heldag" {
            let identifierare = String(delar[1])
            guard TimeZone(identifier: identifierare) != nil else { return nil }
            tidszon = identifierare
            tidpunkt = String(delar[2])
        } else {
            tidszon = nil
            tidpunkt = huvud
        }

        let namn = widgetkod[avskiljare.upperBound...].trimmingCharacters(in: .whitespacesAndNewlines)
        guard !namn.isEmpty,
              let datum = ISO8601DateFormatter().date(from: tidpunkt) else { return nil }
        self.init(namn: namn, datum: datum, heldagstidszon: tidszon)
    }
}

enum Nedrakningsformat {
    static let dygn: TimeInterval = 86_400

    private static let timme: TimeInterval = 3_600

    static func text(for handelse: Handelse, fran nu: Date) -> String {
        let kvar = handelse.datum.timeIntervalSince(nu)
        guard kvar > 0 else { return "Tiden är inne" }
        if kvar >= dygn {
            let dagar = Int(kvar / dygn)
            let dagtext = dagar == 1 ? "1 dag" : "\(dagar) dagar"
            if handelse.arHeldag { return dagtext }
            let timmar = Int(kvar.truncatingRemainder(dividingBy: dygn) / timme)
            return "\(dagtext) \(timmar) tim"
        }

        let sekunder = Int(kvar)
        return String(format: "%02d:%02d:%02d", sekunder / 3_600, (sekunder / 60) % 60, sekunder % 60)
    }

    static func nastaAndring(for handelse: Handelse, fran nu: Date) -> Date {
        let kvar = handelse.datum.timeIntervalSince(nu)
        let intervall = handelse.arHeldag ? dygn : timme
        let grans = (kvar / intervall).rounded(.down) * intervall
        // Hela enheter minskar när återstående tid har passerat gränsen.
        return handelse.datum.addingTimeInterval(-grans + 1)
    }
}
