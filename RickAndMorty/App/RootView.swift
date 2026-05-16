//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import SwiftUI

struct RootView: View {
    let dependencies: AppDependencies

    var body: some View {
        CharacterListView(
            viewModel: dependencies.makeCharacterListViewModel(),
            detailFactory: { character in
                CharacterDetailView(
                    viewModel: dependencies.makeCharacterDetailViewModel(character: character)
                )
            }
        )
    }
}
