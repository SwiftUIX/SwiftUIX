//
// Copyright (c) Vatsal Manot
//

#if os(iOS) || os(tvOS) || os(visionOS)

import SwiftUI
import UIKit
import XCTest
import SwiftUIX

final class CocoaListTests: XCTestCase {
    private struct Item: Identifiable {
        let id: Int
        let height: CGFloat
    }

    @MainActor
    func testEditingAnItemUpdatesTheDisplayedCellAndItsHeight() throws {
        let original = Item(id: 1, height: 30)
        let edited = Item(id: 1, height: 80)
        func list(_ item: Item) -> some View {
            CocoaList([item]) { Color.clear.frame(height: $0.height) }
        }

        let host = UIHostingController(rootView: list(original))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        window.rootViewController = host
        window.isHidden = false
        defer { window.isHidden = true }

        host.view.layoutIfNeeded()
        let controller = try XCTUnwrap(host.children.first { $0 is UITableViewController } as? UITableViewController)
        let table = try XCTUnwrap(controller.tableView)
        table.layoutIfNeeded()
        let path = IndexPath(row: 0, section: 0)
        let cell = try XCTUnwrap(table.cellForRow(at: path))
        let originalHeight = table.rectForRow(at: path).height
        let originalChildCount = controller.children.count

        host.rootView = list(edited)
        host.view.setNeedsLayout()
        host.view.layoutIfNeeded()
        table.layoutIfNeeded()

        XCTAssertTrue(table.cellForRow(at: path) === cell)
        XCTAssertEqual(table.rectForRow(at: path).height - originalHeight, 50, accuracy: 1)
        XCTAssertEqual(controller.children.count, originalChildCount)
        let hostedView = try XCTUnwrap(cell.contentView.subviews.first)
        XCTAssertEqual(hostedView.intrinsicContentSize.height, edited.height, accuracy: 1)
    }
}

#endif
