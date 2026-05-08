import SwiftUI

@main
struct NAZOMIRUApp: App {
    @State private var userStore = UserStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(userStore)
        }
    }
}
