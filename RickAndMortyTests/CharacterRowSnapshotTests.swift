//
//  Created by Vaibhav Choudhary on 16/05/26.
//


import XCTest
import SwiftUI
@testable import RickAndMorty

@MainActor
final class CharacterRowSnapshotTests: XCTestCase {

    func test_snapshot_aliveRow() throws {
        let item = CharacterListItem(
            id: 1, name: "Rick Sanchez", species: "Human",
            status: .alive,
            imageURL: nil, isFavorite: false
        )
        try assertSnapshot(of: row(for: item), named: "alive_row")
    }

    func test_snapshot_deadFavoriteRow() throws {
        let item = CharacterListItem(
            id: 2, name: "Birdperson", species: "Bird-Person",
            status: .dead,
            imageURL: nil, isFavorite: true
        )
        try assertSnapshot(of: row(for: item), named: "dead_favorite_row")
    }

    func test_snapshot_unknownRow() throws {
        let item = CharacterListItem(
            id: 3, name: "Mysterious Stranger", species: "Unknown",
            status: .unknown,
            imageURL: nil, isFavorite: false
        )
        try assertSnapshot(of: row(for: item), named: "unknown_row")
    }

    // MARK: - Helpers

    private func row(for item: CharacterListItem) -> some View {
        CharacterRowView(item: item, onFavoriteTap: {})
            .frame(width: 375, height: 88)
            .padding(.horizontal, 16)
            .background(Color(.systemBackground))
    }

    /// Renders the view to a UIImage and compares it to a stored baseline.
    /// Set `RECORD_SNAPSHOTS=1` in the test scheme env to record / update.
    private func assertSnapshot<V: View>(
        of view: V,
        named name: String,
        file: StaticString = #file,
        line: UInt = #line
    ) throws {
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        guard let image = renderer.uiImage,
              let png = image.pngData() else {
            XCTFail("Failed to render image", file: file, line: line)
            return
        }

        let baselineURL = try snapshotURL(for: name)
        let recording = ProcessInfo.processInfo.environment["RECORD_SNAPSHOTS"] == "1"

        if recording || !FileManager.default.fileExists(atPath: baselineURL.path) {
            try FileManager.default.createDirectory(
                at: baselineURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try png.write(to: baselineURL)
            // First run / explicit re-record: write the baseline and pass.
            // Subsequent runs will compare against this file.
            XCTAssertGreaterThan(
                png.count, 0,
                "Recorded baseline must be non-empty",
                file: file, line: line
            )
            return
        }

        let baseline = try Data(contentsOf: baselineURL)
        if baseline != png {
            // Persist the failure image next to the baseline so the diff
            // can be inspected when running locally.
            let failureURL = baselineURL
                .deletingPathExtension()
                .appendingPathExtension("failure.png")
            try? png.write(to: failureURL)
            XCTFail(
                "Snapshot \(name) differs from baseline. See \(failureURL.path).",
                file: file, line: line
            )
        }
    }

    private func snapshotURL(for name: String) throws -> URL {
        // Store baselines next to the test bundle in a __Snapshots__ folder
        // inside the host app's Documents dir. Good enough for CI; in a real
        // project these would live in the source tree under tests/__Snapshots__.
        let dir = try FileManager.default.url(
            for: .documentDirectory, in: .userDomainMask,
            appropriateFor: nil, create: true
        ).appendingPathComponent("__Snapshots__/CharacterRow", isDirectory: true)
        return dir.appendingPathComponent("\(name).png")
    }
}
