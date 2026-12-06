import Foundation

// Standalone verification of the floating window's corner-resize geometry.
// Compiled together with the real source file (no copies). Run via:
//
//   swiftc Jukebox/Utilities/CornerResize.swift \
//          scripts/verify-corner-resize.swift -o "$TMPDIR/verify-corner-resize" \
//     && "$TMPDIR/verify-corner-resize"

func expect(_ condition: Bool, _ message: String) {
    if !condition {
        FileHandle.standardError.write(Data("FAIL: \(message)\n".utf8))
        exit(1)
    }
}

@main
struct VerifyCornerResize {
    static func main() {
        // frame(start:corner:delta:minSide:maxSide:) — AppKit screen coordinates (y up).
        let start = CGRect(x: 100, y: 100, width: 240, height: 240)
        func frame(_ corner: WindowCorner, _ dx: CGFloat, _ dy: CGFloat) -> CGRect {
            CornerResize.frame(start: start, corner: corner, delta: CGVector(dx: dx, dy: dy),
                               minSide: 200, maxSide: 360)
        }

        var r = frame(.bottomRight, 40, -40)
        expect(r == CGRect(x: 100, y: 60, width: 280, height: 280),
               "bottomRight grows outward with top-left fixed, got \(r)")

        r = frame(.topLeft, -30, 10)
        expect(r == CGRect(x: 70, y: 100, width: 270, height: 270),
               "topLeft grows outward with bottom-right fixed, got \(r)")

        r = frame(.topRight, 500, 500)
        expect(r == CGRect(x: 100, y: 100, width: 360, height: 360),
               "topRight clamps to max with bottom-left fixed, got \(r)")

        r = frame(.bottomLeft, 100, 100)
        expect(r == CGRect(x: 140, y: 140, width: 200, height: 200),
               "bottomLeft clamps to min with top-right fixed, got \(r)")

        r = frame(.bottomRight, -50, -10)
        expect(r == CGRect(x: 100, y: 140, width: 200, height: 200),
               "dominant axis (inward x) wins over outward y jitter, got \(r)")

        for corner in WindowCorner.allCases {
            r = frame(corner, 0, 0)
            expect(r == start, "zero delta at \(corner) leaves the frame unchanged, got \(r)")
        }

        // M1: dragging across the diagonal (one axis outward, the other inward) must not
        // jump. Opposing movements cancel, so the size passes smoothly through "no change".
        let before = frame(.bottomRight, 50, 49)     // dx outward 50, dy 49 up = inward 49
        let after = frame(.bottomRight, 50, 51)      // inward now slightly larger
        expect(abs(before.width - after.width) <= 2,
               "crossing the diagonal changes the size by at most the pointer movement, got \(before.width) -> \(after.width)")
        expect(frame(.bottomRight, 50, 50) == start, "equal outward and inward movement cancels, got \(frame(.bottomRight, 50, 50))")
        r = frame(.bottomRight, 30, -20)
        expect(r.width == 270, "both axes outward: the larger one drives the size, got \(r)")

        // M4: growth is limited to the given bounds (the screen's visible frame), keeping
        // the opposite corner fixed.
        func bounded(_ corner: WindowCorner, _ dx: CGFloat, _ dy: CGFloat, _ b: CGRect, from s: CGRect = start) -> CGRect {
            CornerResize.frame(start: s, corner: corner, delta: CGVector(dx: dx, dy: dy),
                               minSide: 200, maxSide: 360, within: b)
        }
        let screen = CGRect(x: 0, y: 0, width: 1000, height: 400)   // top edge at y = 400
        r = bounded(.topRight, 200, 200, screen)
        expect(r == CGRect(x: 100, y: 100, width: 300, height: 300),
               "topRight growth stops at the top of the bounds, got \(r)")
        r = bounded(.bottomLeft, -200, -200, screen)
        expect(r == CGRect(x: 0, y: 0, width: 340, height: 340),
               "bottomLeft growth stops at the left/bottom of the bounds, got \(r)")
        r = bounded(.bottomRight, -100, 100, screen)
        expect(r == CGRect(x: 100, y: 140, width: 200, height: 200), "bounds do not affect shrinking, got \(r)")
        let overhang = CGRect(x: 100, y: 200, width: 240, height: 240)   // already 40 pt past the top
        r = bounded(.topRight, 0, 0, screen, from: overhang)
        expect(r == overhang, "a window already past the bounds is not shrunk by a zero drag, got \(r)")
        r = bounded(.topRight, 80, 80, screen, from: overhang)
        expect(r == overhang, "a window already past the bounds cannot grow further, got \(r)")

        // corner(near:in:within:) — SwiftUI view coordinates (origin top-left, y down).
        let size = CGSize(width: 240, height: 240)
        func near(_ x: CGFloat, _ y: CGFloat, in s: CGSize = size) -> WindowCorner? {
            CornerResize.corner(near: CGPoint(x: x, y: y), in: s, within: 48)
        }
        expect(near(10, 10) == .topLeft, "(10,10) is near topLeft")
        expect(near(230, 230) == .bottomRight, "(230,230) is near bottomRight")
        expect(near(230, 10) == .topRight, "(230,10) is near topRight")
        expect(near(10, 230) == .bottomLeft, "(10,230) is near bottomLeft")
        expect(near(120, 120) == nil, "centre is near no corner")
        expect(near(40, 40) == nil, "(40,40) is 56.6 pt from the corner, outside 48")
        expect(near(100, 5, in: CGSize(width: 200, height: 200)) == nil,
               "at the 200 pt minimum no reveal zone reaches the middle of an edge")

        print("verify-corner-resize: all checks passed")
    }
}
