import SwiftUI
import UIKit

struct HomeView: View {
    @EnvironmentObject var store: NoteStore
    @State private var selected: PaperNote?
    @State private var compose = false
    @State private var archive = false
    @State private var favorites = false
    @State private var draft = ""
    @State private var color = 0
    var body: some View {
        VStack(spacing: 16) {
            Text("Mi tarro").font(.system(.largeTitle, design: .serif))
            JarView(notes: Array(store.unread.prefix(60))) { id in
                selected = store.unread.first { $0.id == id }
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            }
            .accessibilityLabel("Tarro de mensajes")
            Text("\(store.unread.count) sorpresas por descubrir").font(.footnote).foregroundStyle(.secondary)
            HStack(spacing: 38) {
                Button { compose = true } label: { Label("Escribir", systemImage: "square.and.pencil") }
                Button { selected = store.unread.randomElement() } label: { Label("Al azar", systemImage: "shuffle") }.disabled(store.unread.isEmpty)
            }.labelStyle(.iconOnly).font(.title2)
            HStack(spacing: 32) {
                Button { favorites = false; archive = true } label: { Label("Archivo", systemImage: "archivebox") }
                Button { favorites = true; archive = true } label: { Label("Favoritos", systemImage: "heart") }
            }.font(.caption)
        }
        .padding()
        .background(Color(uiColor: .systemGroupedBackground))
        .sheet(item: $selected, onDismiss: {}) { note in
            NoteReader(note: note).environmentObject(store)
        }
        .sheet(isPresented: $compose) {
            NavigationStack {
                Form {
                    Text("Prototipo local · mensaje para ti")
                    TextEditor(text: $draft).frame(minHeight: 150).onChange(of: draft) { _, value in if value.count > 500 { draft = String(value.prefix(500)) } }
                    Text("\(draft.count)/500").font(.caption)
                    Picker("Color", selection: $color) { ForEach(0..<7) { i in Text(["Rojo","Naranja","Amarillo","Verde","Azul","Añil","Violeta"][i]).tag(i) } }
                    Button("Guardar en mi tarro") { store.add(draft, color: color); draft = ""; compose = false }.disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }.navigationTitle("Escribir")
            }
        }
        .sheet(isPresented: $archive) {
            NavigationStack {
                List(store.notes.filter { $0.archived && (!favorites || $0.favorite) }) { note in
                    NavigationLink { NoteReader(note: note).environmentObject(store) } label: {
                        VStack(alignment: .leading) { Text(note.text).lineLimit(2); Text(note.date, style: .date).font(.caption) }
                    }
                }.navigationTitle(favorites ? "Favoritos" : "Archivo")
            }
        }
    }
}

struct NoteReader: View {
    @EnvironmentObject var store: NoteStore
    @Environment(\.dismiss) var dismiss
    let note: PaperNote
    @State private var stage = 0
    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 24) {
                if stage == 2 {
                    Text(note.text).font(.custom(note.handwriting, size: 25)).foregroundStyle(.black.opacity(0.8))
                    Text(note.sender).font(.caption).foregroundStyle(.black.opacity(0.7))
                    Text(note.date, style: .date).font(.caption2).foregroundStyle(.black.opacity(0.6))
                }
            }.padding(24).frame(maxWidth: 340).frame(height: stage == 0 ? 100 : stage == 1 ? 180 : 380)
                .background(note.tint).shadow(radius: 5)
                .rotationEffect(.degrees(stage == 0 ? -8 : 0))
            if stage < 2 { Button("Desdoblar") { withAnimation(.spring()) { stage += 1 } } }
            else {
                Button { store.favorite(note.id) } label: { Image(systemName: store.notes.first(where: {$0.id == note.id})?.favorite == true ? "heart.fill" : "heart") }
                Button("Cerrar") { dismiss() }
            }
        }.padding().onDisappear { if stage == 2 { store.archive(note.id) } }
    }
}
