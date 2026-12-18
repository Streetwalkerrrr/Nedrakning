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
                    VStack(spacing: 8) {
                        Label("Inga händelser", systemImage: "calendar.badge.clock")
                            .font(.headline)
                        Text("Tryck på plus för att lägga till en nedräkning.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .multilineTextAlignment(.center)
                    .padding()
                } else {
                    List {
                        ForEach(handelser) { handelse in
                            Button {
                                redigering = handelse
                            } label: {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(handelse.namn).font(.headline)
                                    Text(handelse.datumtext)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                    TimelineView(.periodic(from: .now, by: 1)) { context in
                                        Text(Nedrakningsformat.text(for: handelse, fran: context.date))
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
                                Button {
                                    kopiera(handelse)
                                } label: {
                                    Label("Kopiera till widget", systemImage: "doc.on.doc")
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
                    Button {
                        let omEnTimme = Date.now.addingTimeInterval(3600)
                        redigering = Handelse(namn: "", datum: omEnTimme)
                    } label: {
                        Label("Ny händelse", systemImage: "plus")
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

}

private struct RedigeraHandelse: View {
    @Environment(\.dismiss) private var stang
    @State var handelse: Handelse
    @State private var heldag: Bool
    let spara: (Handelse) -> Bool
    private let tidszon: TimeZone
    @State private var sparfel = false

    init(handelse: Handelse, spara: @escaping (Handelse) -> Bool) {
        _handelse = State(initialValue: handelse)
        _heldag = State(initialValue: handelse.arHeldag)
        tidszon = handelse.tidszon
        self.spara = spara
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Namn", text: $handelse.namn)
                Toggle("Heldag", isOn: $heldag)
                DatePicker(
                    heldag ? "Datum" : "Datum och tid",
                    selection: $handelse.datum,
                    displayedComponents: heldag ? [.date] : [.date, .hourAndMinute]
                )
                .environment(\.timeZone, tidszon)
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
                        var kalender = Calendar.current
                        kalender.timeZone = tidszon
                        andrad.heldagstidszon = heldag ? tidszon.identifier : nil
                        if heldag {
                            andrad.datum = kalender.startOfDay(for: handelse.datum)
                        } else {
                            andrad.datum = kalender.dateInterval(of: .minute, for: handelse.datum)?.start ?? handelse.datum
                        }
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
