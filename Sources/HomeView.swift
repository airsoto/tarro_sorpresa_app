import SwiftUI
import UIKit

struct HomeView: View {
    @EnvironmentObject var store: NoteStore
    @State private var selected: PaperNote?
    @State private var requested: UUID?
    @State private var compose = false
    @State private var archive = false
    @State private var favorites = false
    @State private var draft = ""
    @State private var color = 0
    var body: some View {
        VStack(spacing: 16) {
            Text("Mi tarro").font(.system(.largeTitle, design: .serif))
            JarView(notes: store.unread, requested: requested) { id in
                requested = nil
                selected = store.unread.first { $0.id == id }
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            }
            .accessibilityLabel("Tarro de mensajes")
            Text(store.unread.isEmpty ? "Tu tarro está vacío. Escribe tu primera nota." : "\(store.unread.count) sorpresas por descubrir").font(.footnote).foregroundStyle(.secondary)
            HStack(spacing: 38) {
                Button { compose = true } label: { Label("Escribir", systemImage: "square.and.pencil") }
                Button { requested = store.unread.randomElement()?.id } label: { Label("Al azar", systemImage: "shuffle") }.disabled(store.unread.isEmpty)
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
                    Text("Mensaje para ti")
                    TextEditor(text: $draft).frame(minHeight: 150).onChange(of: draft) { _, value in if value.count > 500 { draft = String(value.prefix(500)) } }
                    Text("\(draft.count)/500").font(.caption)
                    Picker("Color", selection: $color) { ForEach(0..<7) { i in Text(["Rojo","Naranja","Amarillo","Verde","Azul","Añil","Violeta"][i]).tag(i) } }
                    Button("Guardar en mi tarro") { store.add(draft, color: color); draft = ""; compose = false }.disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }.navigationTitle("Escribir")
            }
        }
        .sheet(isPresented: $archive) {
            NavigationStack {
                List(store.notes.filter { favorites ? $0.favorite : $0.archived }) { note in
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
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    let note: PaperNote
    @State private var first = false
    @State private var second = false
    @State private var revealed = false
    var body: some View {
        GeometryReader { geo in
            let w = min(geo.size.width - 40, 340)
            let h = min(geo.size.height * 0.65, 420)
            VStack(spacing: 24) {
                Spacer()
                ZStack {
                    Rectangle().fill(note.tint)
                    VStack(spacing: 12) {
                        ScrollView {
                            Text(note.text).font(.custom(note.handwriting, size: 25))
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        if !note.sender.isEmpty { Text(note.sender).font(.caption) }
                        Text(note.date, style: .date).font(.caption2)
                    }.padding(24).foregroundStyle(.black.opacity(0.8)).opacity(revealed ? 1 : 0)
                    VStack(spacing: 0) {
                        Rectangle().fill(note.tint.opacity(0.8))
                            .overlay(alignment: .bottom) { Rectangle().fill(.black.opacity(0.12)).frame(height: 1) }
                            .rotation3DEffect(.degrees(second ? -180 : 0), axis: (x: 1, y: 0, z: 0), anchor: .bottom, perspective: 0.5)
                            .opacity(second ? 0 : 1)
                        Rectangle().fill(note.tint).opacity(revealed ? 0 : 1)
                    }
                    HStack(spacing: 0) {
                        Rectangle().fill(note.tint)
                        Rectangle().fill(note.tint.opacity(0.9))
                            .rotation3DEffect(.degrees(first ? 180 : 0), axis: (x: 0, y: 1, z: 0), anchor: .leading, perspective: 0.5)
                    }.opacity(first ? 0 : 1)
                }
                .frame(width: first ? w : w/2, height: second ? h : h/2)
                .shadow(color: .black.opacity(0.2), radius: 12, y: 8)
                .rotationEffect(.degrees(first ? 0 : -7))
                Spacer()
                if revealed {
                    Button { store.favorite(note.id) } label: {
                        Image(systemName: store.notes.first(where: {$0.id == note.id})?.favorite == true ? "heart.fill" : "heart").font(.title2)
                    }
                    Button("Cerrar") { dismiss() }
                }
            }.frame(maxWidth: .infinity, maxHeight: .infinity)
        }.padding().task {
            if reduceMotion { first = true; second = true; revealed = true; return }
            do {
                try await Task.sleep(for: .milliseconds(300))
                withAnimation(.easeInOut(duration: 0.65)) { first = true }
                try await Task.sleep(for: .milliseconds(700))
                withAnimation(.easeInOut(duration: 0.7)) { second = true }
                try await Task.sleep(for: .milliseconds(650))
                withAnimation(.easeIn(duration: 0.25)) { revealed = true }
            } catch {}
        }.onDisappear { if revealed { store.archive(note.id) } }
    }
}
