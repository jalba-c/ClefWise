//
//  StaffViewLayoutTests.swift
//  ClefWiseTests
//

import CoreGraphics
import Testing
@testable import ClefWise

@MainActor
struct StaffViewLayoutTests {
    @Test(arguments: [
        (CGFloat(100), CGFloat(36), CGFloat(14)),   // narrow: minimum
        (CGFloat(360), CGFloat(36), CGFloat(20)),   // phone width
        (CGFloat(1000), CGFloat(36), CGFloat(36)),  // tablet width: maximum
        (CGFloat(1000), CGFloat(18), CGFloat(18)),  // short screen limit
        (CGFloat(1000), CGFloat(8), CGFloat(14)),   // limit below the minimum
    ])
    func lineSpacing(width: CGFloat, limit: CGFloat, expected: CGFloat) {
        #expect(StaffView.lineSpacing(forWidth: width, limit: limit) == expected)
    }
}
