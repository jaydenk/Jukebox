//
//  CornerResize.swift
//  Jukebox
//
//  Pure geometry for the floating window's corner resize grips. Foundation + CoreGraphics only, so
//  scripts/verify-corner-resize.swift can compile and check it without AppKit/SwiftUI.
//

import Foundation
import CoreGraphics

enum WindowCorner: CaseIterable {
    case topLeft, topRight, bottomLeft, bottomRight
}

enum CornerResize {

    /// The window frame for a square resize dragged from `corner`.
    ///
    /// AppKit screen coordinates (origin bottom-left, y up). `delta` is the current mouse
    /// location minus the mouse location at the press. The corner opposite `corner` stays
    /// fixed and the side length is clamped to `minSide...maxSide`.
    ///
    /// When both axes move the same way (both outward or both inward) the side follows
    /// whichever moved further, so jitter on the other axis can't hold a resize back. When
    /// they oppose each other the movements cancel, so dragging across the diagonal passes
    /// smoothly through "no change" instead of jumping from a grow to a shrink.
    ///
    /// `bounds`, when given (the screen's visible frame), limits growth so the window does
    /// not extend past it, e.g. under the menu bar. It never forces a window that already
    /// overhangs the bounds to shrink.
    static func frame(start: CGRect, corner: WindowCorner, delta: CGVector,
                      minSide: CGFloat, maxSide: CGFloat, within bounds: CGRect? = nil) -> CGRect {
        let sx: CGFloat = (corner == .topRight || corner == .bottomRight) ? 1 : -1   // outward x
        let sy: CGFloat = (corner == .topLeft || corner == .topRight) ? 1 : -1       // outward y
        let gx = sx * delta.dx
        let gy = sy * delta.dy
        let sameDirection = gx * gy >= 0
        let grow = sameDirection ? (abs(gx) >= abs(gy) ? gx : gy) : gx + gy
        var limit = maxSide
        if let bounds {
            let roomX = sx > 0 ? bounds.maxX - start.minX : start.maxX - bounds.minX
            let roomY = sy > 0 ? bounds.maxY - start.minY : start.maxY - bounds.minY
            limit = min(maxSide, max(min(roomX, roomY), start.width))
        }
        let side = min(max(start.width + grow, minSide), max(limit, minSide))
        let x = sx > 0 ? start.minX : start.maxX - side
        let y = sy > 0 ? start.minY : start.maxY - side
        return CGRect(x: x, y: y, width: side, height: side)
    }

    /// The corner within `radius` of `point`, if any (the nearest one wins).
    ///
    /// SwiftUI view coordinates (origin top-left, y down), Euclidean distance.
    static func corner(near point: CGPoint, in size: CGSize, within radius: CGFloat) -> WindowCorner? {
        let corners: [(WindowCorner, CGPoint)] = [
            (.topLeft, CGPoint(x: 0, y: 0)),
            (.topRight, CGPoint(x: size.width, y: 0)),
            (.bottomLeft, CGPoint(x: 0, y: size.height)),
            (.bottomRight, CGPoint(x: size.width, y: size.height)),
        ]
        let nearest = corners
            .map { ($0.0, hypot(point.x - $0.1.x, point.y - $0.1.y)) }
            .min { $0.1 < $1.1 }
        guard let nearest, nearest.1 <= radius else { return nil }
        return nearest.0
    }
}
