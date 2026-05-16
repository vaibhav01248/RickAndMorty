//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import SwiftUI

struct RemoteImageView: View {
    let url: URL?
    var contentMode: ContentMode = .fill

    var body: some View {
        AsyncImage(url: url, transaction: Transaction(animation: .easeInOut(duration: 0.2))) { phase in
            switch phase {
            case .empty:
                placeholder
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            case .failure:
                fallback
            @unknown default:
                placeholder
            }
        }
    }

    private var placeholder: some View {
        Rectangle()
            .fill(AppTheme.Colors.secondaryBackground)
            .shimmering()
    }

    private var fallback: some View {
        ZStack {
            Rectangle().fill(AppTheme.Colors.secondaryBackground)
            Image(systemName: "person.fill")
                .font(.system(size: 24))
                .foregroundStyle(AppTheme.Colors.tertiaryText)
        }
    }
}
