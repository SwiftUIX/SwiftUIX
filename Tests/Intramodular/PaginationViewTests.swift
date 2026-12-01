//
// Copyright (c) Vatsal Manot
//

#if (os(iOS) && canImport(CoreTelephony)) || os(tvOS) || targetEnvironment(macCatalyst)

import SwiftUI
import UIKit
import XCTest
@testable import SwiftUIX

final class PaginationViewTests: XCTestCase {
    @MainActor
    func testCyclingUsesDistinctNeighboringPagesAsContentChanges() throws {
        let controller = UIHostingPageViewController<Text>(
            transitionStyle: .scroll, navigationOrientation: .horizontal, options: nil
        )
        controller.cyclesPages = true

        for count in [3, 2, 1, 3] {
            let pages = AnyForEach(0..<count, id: \.self) { Text(verbatim: String($0)) }
            controller.content = pages

            let first = try XCTUnwrap(controller.viewController(for: pages.data.startIndex))
            let last = try XCTUnwrap(controller.viewController(for: pages.data.index(before: pages.data.endIndex)))

            if count < 3 {
                XCTAssertNil(controller.viewController(before: first))
                XCTAssertNil(controller.viewController(after: last))
            } else {
                XCTAssertTrue(controller.viewController(before: first) === last)
                XCTAssertTrue(controller.viewController(after: last) === first)
            }

            if count == 2 {
                XCTAssertTrue(controller.viewController(after: first) === last)
                XCTAssertTrue(controller.viewController(before: last) === first)
            }
        }
    }
}

#endif
