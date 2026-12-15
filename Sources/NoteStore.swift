import SwiftUI

struct PaperNote: Identifiable, Codable, Equatable {
    var id = UUID()
    var text: String
    var sender: String
    var date = Date()
    var color: Int
    var font: Int
    var favorite = false
    var archived = false
    static let palette: [UInt32] = [0xF3A0A5,0xF6C18D,0xF6E39A,0xB5D6A7,0xA3D5ED,0xA9B2E5,0xD3B4E5]
    var tint: Color {
        let v = Self.palette[color % 7]
        return Color(red: Double(v >> 16)/255, green: Double((v >> 8)&255)/255, blue: Double(v&255)/255)
    }
    var handwriting: String { ["Noteworthy-Light","BradleyHandITCTT-Bold","ChalkboardSE-Regular"][font % 3] }
}

@MainActor final class NoteStore: ObservableObject {
    @Published var notes: [PaperNote] = [] { didSet { save() } }
    private let key = "tarro.local.notes.v1"
    init() {
        if let data = UserDefaults.standard.data(forKey: key), let saved = try? JSONDecoder().decode([PaperNote].self, from: data) { notes = saved }
        else {
            let samples = ["Hoy me he acordado de ti.", "Gracias por estar ahí.", "Disfruta de las pequeñas cosas.", "Que tengas un día precioso.", "Hay palabras que merece la pena guardar."]
            notes = (0..<20).map { PaperNote(text: samples[$0 % samples.count], sender: "Demostración", color: $0 % 7, font: $0 % 3) }
            save()
        }
    }
    var unread: [PaperNote] { notes.filter { !$0.archived } }
    func archive(_ id: UUID) { if let i = notes.firstIndex(where: {$0.id == id}) { notes[i].archived = true } }
    func favorite(_ id: UUID) { if let i = notes.firstIndex(where: {$0.id == id}) { notes[i].favorite.toggle() } }
    func add(_ text: String, color: Int) { notes.append(PaperNote(text: String(text.prefix(500)), sender: "Yo", color: color, font: Int.random(in: 0..<3))) }
    private func save() { if let data = try? JSONEncoder().encode(notes) { UserDefaults.standard.set(data, forKey: key) } }
}
