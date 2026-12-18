//
//  Theme.swift
//  ClefWise
//

import SwiftUI

/// The few colors and sizes shared across views. Built on semantic SwiftUI styles,
/// so light mode, dark mode and the accent color stay consistent.
enum Theme {
    // MARK: - Staff

    /// Staff lines, ledger lines and the clef.
    static let staffInk = HierarchicalShapeStyle.primary
    /// A note still to play.
    static let upcomingNote = HierarchicalShapeStyle.primary
    /// A note already played correctly.
    static let doneNote = HierarchicalShapeStyle.tertiary
    /// The wrong key's hollow note head.
    static let wrongNote = HierarchicalShapeStyle.primary
    /// Line letters next to the staff.
    static let lineLabel = HierarchicalShapeStyle.secondary
    /// The arrow under the note to play.
    static let currentMarker = TintShapeStyle.tint
    /// Background behind the column of the note to play.
    static var currentColumnTint: some ShapeStyle { .tint.opacity(0.12) }

    /// Dashed outline for the wrong key's note head, scaled to the staff's line spacing.
    static func wrongNoteStroke(lineSpacing: CGFloat) -> StrokeStyle {
        StrokeStyle(
            lineWidth: max(1, lineSpacing * 0.12),
            dash: [lineSpacing * 0.25, lineSpacing * 0.18]
        )
    }

    // MARK: - Surfaces

    /// Corner radius of cards such as the staff card.
    static let cardCornerRadius: CGFloat = 16

    // MARK: - Status

    /// A connected device. Always paired with words such as "Connected".
    static let statusConnected = Color.green
    /// A failure. Always paired with words such as "Failed: …".
    static let statusFailed = Color.red
    /// Something to fix, such as Bluetooth turned off. Always paired with an icon and words.
    static let statusWarning = Color.orange
    /// A state that needs no attention.
    static let statusNeutral = Color.secondary
}
