//
//  Created by Vaibhav Choudhary on 16/05/26.
//


import SwiftUI

@main
struct RickAndMortyApp: App {
    @State private var dependencies = AppDependencies()

    var body: some Scene {
        WindowGroup {
            RootView(dependencies: dependencies)
        }
    }
}
