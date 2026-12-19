<p align="center">
  <img src="MeshStudio/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="128" alt="Mesh Studio icon" />
</p>

<h1 align="center">Mesh Studio</h1>

<p align="center">
  Design animated mesh gradients by dragging points on a grid, see them behind real screens,<br/>
  and copy ready-to-use SwiftUI code.
</p>

<p align="center">
  <img alt="iOS 18+" src="https://img.shields.io/badge/iOS-18%2B-black" />
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138" />
  <img alt="SwiftUI" src="https://img.shields.io/badge/UI-SwiftUI-0A84FF" />
  <img alt="No dependencies" src="https://img.shields.io/badge/dependencies-none-34C759" />
</p>

---

<!-- Screen recording and screenshots go here once captured on device. -->

## What it does

Mesh Studio is a small design tool for people who build iOS apps. `MeshGradient` arrived in iOS 18, but tuning one means editing arrays of numbers and rebuilding. Here you shape it with your fingers instead, then take the code with you.

| Screen | What you can do |
| --- | --- |
| **Gallery** | Your saved meshes drift slowly as live tiles. Six starters to remix. Rename, duplicate or delete with a long press. |
| **Editor** | Drag any point to bend the gradient. Tap a point to recolour it, paste a list of hex codes to colour the whole grid, shuffle colours, change the grid from 2×2 up to 4×4, undo and redo. |
| **Animate** | A sheet over the editor: turn drift on, then set how far and how fast points wander. |
| **Preview** | The mesh behind a lock screen, an onboarding page and everyday controls, in light and dark mode. |
| **Export** | Copy a self-contained SwiftUI view (with or without animation), save a wallpaper sized for your iPhone, or copy the hex codes. |

Everything is saved on the device as you go. There are no accounts, no network calls and no third-party packages.

## Built with

- **SwiftUI** with `MeshGradient`, `TimelineView`, `ImageRenderer`, `ShareLink` and zoom navigation transitions
- **Observation** (`@Observable`) for state, with Swift 6 strict concurrency
- **Swift Testing** for unit tests
- **Codable** JSON in Application Support for storage

## How it's put together

```
MeshStudio/
├── App/            App entry point
├── Model/          Pure value types: the mesh, grid geometry, animation maths, starters
├── Services/       Storage, hex palette parsing, SwiftUI code generator, wallpaper renderer
├── Shared/         MeshView and small reusable views
└── Features/       One folder per screen: Gallery, Editor, Animate, Preview, Export
MeshStudioTests/    Swift Testing suites for the model, editor, store and code generator
```

- `MeshDocument` is a plain `Codable` struct with no SwiftUI in it, so all the geometry is unit tested without a simulator.
- `EditorModel` owns one document plus undo and redo stacks. A whole drag or slider movement becomes a single undo step.
- `MeshStore` keeps the gallery in memory and writes it to disk shortly after the last change, so dragging a point doesn't write a file on every frame.
- Views read models directly through Observation; there's no view model per row and no global singletons.

## The interesting parts

**Keeping edge points on their edges.** If an edge point drifts inwards, the gradient pulls away from the frame and you see a gap. Each point has a *freedom* mask: corners are pinned on both axes, side points can only move up and down, and top and bottom points only left and right. Interior points are also kept between their neighbours in the same row and column, so a drag can't fold the mesh over itself. See [`MeshGrid.swift`](MeshStudio/Model/MeshGrid.swift).

**Resizing without losing the look.** Going from 3×3 to 4×4 doesn't reset your work. Each new point samples the old mesh's positions and colours with a bilinear blend, so bends and colour placement carry over, and the blend keeps edge points exactly on their edges.

**Smooth animation that matches the export.** Every point traces its own loop from two sine waves per axis, phased by the golden angle so neighbours never move together. Drift is scaled to the grid spacing, so points never reach each other. The code generator writes out exactly the same maths, so the exported view moves like the preview, and it pauses when Reduce Motion is on. See [`MeshAnimator.swift`](MeshStudio/Model/MeshAnimator.swift).

**Generating code people would actually keep.** Exported code is a named view (a mesh called "grape soda" becomes `GrapeSodaMesh`), points are laid out one grid row per line, and every colour has its hex code as a comment.

## Getting started

Requirements: Xcode 16 or later and an iOS 18 simulator or device.

1. Clone the repo and open `MeshStudio.xcodeproj`.
2. To run on a device, choose your team under **Signing & Capabilities** and change the bundle identifier from `com.example.MeshStudio`.
3. Run the **MeshStudio** scheme. Press **⌘U** to run the tests.

## Accessibility

Every point handle is a VoiceOver element with its row, column and colour, plus a hint about whether it can move. Text uses Dynamic Type styles, controls have labels, and all animation stops when Reduce Motion is on.

## Roadmap

- Screen recording and screenshots in this README
- Import a palette from a photo (a bridge to Palette Lab, the Flutter app in this set)
- Per-point animation locks, and smooth colour transitions between two meshes
- An app icon exported straight from a mesh

---

Designed and built by Kumar Shubham.
