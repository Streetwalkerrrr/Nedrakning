import SwiftUI
import UIKit

@main
struct NedrakningApp: App {
    var body: some Scene {
        WindowGroup {
            Handelselista()
                .environment(\.locale, Locale(identifier: "sv_SE"))
        }
    }
}

private struct Handelselista: View {
    @State private var handelser: [Handelse] = []
    @State private var redigering: Handelse?
    @State private var fel: String?
    @State private var kanSpara = false
    @State private var visaKopierad = false
    @State private var raderingsfel = false

    private var lagringsfil: URL {
        URL.documentsDirectory.appendingPathComponent("handelser.json")
    }

    var body: some View {
        NavigationStack {
            Group {
                if handelser.isEmpty {
                    ContentUnavailableView(
                        "Inga händelser", systemImage: "calendar.badge.clock",
                        description: Text("Tryck på plus för att lägga till en nedräkning.")
                    )
                } else {
                    List {
                        ForEach(handelser) { handelse in
                            Button {
                                redigering = handelse
                            } label: {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(handelse.namn).font(.headline)
                                    Text(handelse.datum.formatted(date: .abbreviated, time: .shortened))
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                    TimelineView(.periodic(from: .now, by: 1)) { context in
                                        Text(aterstar(till: handelse.datum, fran: context.date))
                                            .font(.subheadline.monospacedDigit())
                                            .foregroundStyle(Color.accentColor)
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.vertical, 4)
                            }
                            .buttonStyle(.plain)
                            .accessibilityHint("Redigerar händelsen")
                            .swipeActions(edge: .leading, allowsFullSwipe: false) {
                                Button {
                                    kopiera(handelse)
                                } label: {
                                    Label("Widgetkod", systemImage: "doc.on.doc")
                                }
                                .tint(.indigo)
                            }
                            .contextMenu {
                                Button("Kopiera till widget", systemImage: "doc.on.doc") {
                                    kopiera(handelse)
                                }
                            }
                        }
                        .onDelete { index in
                            var andrade = handelser
                            andrade.remove(atOffsets: index)
                            raderingsfel = !spara(andrade)
                        }

                        Text("Håll ned på en händelse och välj Kopiera till widget. Klistra sedan in koden i widgetens inställningar.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .listRowBackground(Color.clear)
                    }
                }
            }
            .navigationTitle("Nedräkning")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Ny händelse", systemImage: "plus") {
                        let omEnTimme = Date.now.addingTimeInterval(3600)
                        redigering = Handelse(namn: "", datum: omEnTimme)
                    }
                    .disabled(!kanSpara)
                }
            }
            .sheet(item: $redigering) { handelse in
                RedigeraHandelse(handelse: handelse) { andrad in
                    var andrade = handelser.filter { $0.id != andrad.id }
                    andrade.append(andrad)
                    return spara(andrade)
                }
            }
            .alert("Widgetkod kopierad", isPresented: $visaKopierad) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Öppna Redigera widget och klistra in koden i fältet Händelsekod.")
            }
            .alert("Händelsen kunde inte raderas", isPresented: $raderingsfel) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Försök radera igen.")
            }
            .alert("Händelser kunde inte läsas", isPresented: Binding(
                get: { fel != nil },
                set: { if !$0 { fel = nil } }
            )) {
                Button("Försök igen") { las() }
                Button("Stäng", role: .cancel) {}
            } message: {
                Text(fel ?? "")
            }
            .task { if !kanSpara { las() } }
        }
    }

    private func kopiera(_ handelse: Handelse) {
        UIPasteboard.general.setItems(
            [["public.utf8-plain-text": handelse.widgetkod]],
            options: [.localOnly: true]
        )
        visaKopierad = true
    }

    private func las() {
        do {
            let data = try Data(contentsOf: lagringsfil)
            handelser = try JSONDecoder().decode([Handelse].self, from: data).sorted { $0.datum < $1.datum }
            kanSpara = true
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile || error.code == .fileNoSuchFile {
            kanSpara = true
        } catch {
            fel = "Försök igen för att läsa den lokala filen."
        }
    }

    private func spara(_ andrade: [Handelse]) -> Bool {
        guard kanSpara else { return false }
        let sorterade = andrade.sorted { $0.datum < $1.datum }
        do {
            try JSONEncoder().encode(sorterade).write(to: lagringsfil, options: .atomic)
            handelser = sorterade
            return true
        } catch {
            return false
        }
    }

    private func aterstar(till datum: Date, fran nu: Date) -> String {
        guard datum > nu else { return "Tiden är inne" }
        let sekunder = Int(datum.timeIntervalSince(nu).rounded(.up))
        let dygn = sekunder / 86_400
        let timmar = (sekunder / 3_600) % 24
        let minuter = (sekunder / 60) % 60
        let rest = sekunder % 60
        return dygn > 0
            ? "\(dygn) d \(timmar) tim \(minuter) min"
            : "\(timmar) tim \(minuter) min \(rest) sek"
    }
}

private struct RedigeraHandelse: View {
    @Environment(\.dismiss) private var stang
    @State var handelse: Handelse
    let spara: (Handelse) -> Bool
    @State private var sparfel = false

    init(handelse: Handelse, spara: @escaping (Handelse) -> Bool) {
        _handelse = State(initialValue: handelse)
        self.spara = spara
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Namn", text: $handelse.namn)
                DatePicker("Datum och tid", selection: $handelse.datum, displayedComponents: [.date, .hourAndMinute])
            }
            .navigationTitle(handelse.namn.isEmpty ? "Ny händelse" : "Händelse")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Avbryt") { stang() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Spara") {
                        var andrad = handelse
                        andrad.namn = rensatNamn
                        andrad.datum = Calendar.current.dateInterval(of: .minute, for: handelse.datum)?.start ?? handelse.datum
                        if spara(andrad) { stang() } else { sparfel = true }
                    }
                    .disabled(rensatNamn.isEmpty)
                }
            }
            .alert("Händelsen kunde inte sparas", isPresented: $sparfel) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Försök spara igen.")
            }
        }
    }

    private var rensatNamn: String {
        handelse.namn.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
