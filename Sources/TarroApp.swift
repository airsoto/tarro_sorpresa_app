import SwiftUI

@main struct TarroApp: App {
    @StateObject private var store = NoteStore()
    var body: some Scene {
        WindowGroup { HomeView().environmentObject(store) }
    }
}
