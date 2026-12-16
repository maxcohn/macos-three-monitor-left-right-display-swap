#!/usr/bin/env swift
// Swaps the leftmost and rightmost external displays.
// Middle remains untouched.
// Built on 2026-12-16 for a setup for three monitors, all aligned vertically.
//
// Example:
// [1] [2] [3]
//
// Example after run:
// [3] [2] [1]
//
// Usage: swap-displays.swift [--list]
import CoreGraphics
import Foundation

var count: UInt32 = 0
CGGetActiveDisplayList(0, nil, &count)
var ids = [CGDirectDisplayID](repeating: 0, count: Int(count))
CGGetActiveDisplayList(count, &ids, &count)

if CommandLine.arguments.contains("--list") {
    for id in ids {
        let b = CGDisplayBounds(id)
        print("id=\(id) builtin=\(CGDisplayIsBuiltin(id) != 0) main=\(CGDisplayIsMain(id) != 0) "
            + "origin=(\(Int(b.minX)), \(Int(b.minY))) size=\(Int(b.width))x\(Int(b.height))")
    }
    exit(0)
}

let externals = ids
    .filter { CGDisplayIsBuiltin($0) == 0 }
    .sorted { CGDisplayBounds($0).minX < CGDisplayBounds($1).minX }

guard externals.count == 3 else {
    fputs("Expected 3 external displays, found \(externals.count).\n", stderr)
    exit(1)
}

let (left, middle, right) = (externals[0], externals[1], externals[2])
let l = CGDisplayBounds(left), m = CGDisplayBounds(middle), r = CGDisplayBounds(right)

// Butt each display against the middle one, so different widths don't overlap or leave gaps.
var config: CGDisplayConfigRef?
CGBeginDisplayConfiguration(&config)
CGConfigureDisplayOrigin(config, right, Int32(m.minX - r.width), Int32(r.minY))
CGConfigureDisplayOrigin(config, left, Int32(m.maxX), Int32(l.minY))
let err = CGCompleteDisplayConfiguration(config, .permanently)

if err != .success {
    fputs("Display configuration failed: \(err.rawValue)\n", stderr)
    exit(1)
}
