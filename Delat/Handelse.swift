import Foundation

struct Handelse: Codable, Identifiable {
    var id = UUID()
    var namn: String
    var datum: Date

    var widgetkod: String {
        "\(ISO8601DateFormatter().string(from: datum)) | \(namn)"
    }

    init(namn: String, datum: Date) {
        self.namn = namn
        self.datum = datum
    }

    init?(widgetkod: String) {
        guard let avskiljare = widgetkod.range(of: " | "),
              let datum = ISO8601DateFormatter().date(
                  from: String(widgetkod[..<avskiljare.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
              ) else { return nil }

        let namn = widgetkod[avskiljare.upperBound...].trimmingCharacters(in: .whitespacesAndNewlines)
        guard !namn.isEmpty else { return nil }
        self.init(namn: namn, datum: datum)
    }
}
