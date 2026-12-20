<p align="center">
  <img src="MeshStudio/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="128" alt="Mesh Studio icon" />
</p>

<h1 align="center">Mesh Studio</h1>

<p align="center">
  Design animated mesh gradients by dragging points on a grid, preview them behind real screens,<br/>
  and export production-ready SwiftUI code.
</p>

<p align="center">
  <a href="https://github.com/ShubhamShrivastava26/mesh-studio/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/ShubhamShrivastava26/mesh-studio/actions/workflows/ci.yml/badge.svg" /></a>
  <img alt="iOS 18+" src="https://img.shields.io/badge/iOS-18%2B-black" />
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138" />
  <img alt="SwiftUI" src="https://img.shields.io/badge/UI-SwiftUI-0A84FF" />
  <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-lightgrey" />
</p>

## Overview

Mesh Studio is a native iOS design tool for developers and designers who build with SwiftUI.
`MeshGradient` arrived in iOS 18, but tuning one means editing arrays of points and colours and
rebuilding. Mesh Studio replaces that loop with direct manipulation: shape the gradient with
your fingers, check it in context, and take the code with you.

The app is fully offline. There are no accounts, no network calls and no third-party packages.

## Features

| Screen | What you can do |
| --- | --- |
| **Gallery** | Saved meshes drift slowly as live tiles. Six starters to remix. Rename, duplicate or delete with a long press. |
| **Editor** | Drag any point to bend the gradient. Tap a point to recolour it, paste a list of hex codes to colour the whole grid, shuffle colours, resize the grid from 2×2 to 4×4, and undo or redo any change. |
| **Animate** | Turn on drift and set how far and how fast points wander. |
| **Preview** | See the mesh behind a lock screen, an onboarding page and everyday controls, in light and dark mode. |
| **Export** | Copy a self-contained SwiftUI view (animated or static), save a wallpaper sized for the device, or copy the hex codes. |

Every change is saved on the device as you go.

## Architecture

```
MeshStudio/
├── App/            App entry point
├── Model/          Pure value types: the mesh, grid geometry, animation maths, starters
├── Services/       Storage, hex palette parsing, SwiftUI code generator, wallpaper renderer
├── Shared/         MeshView and small reusable views
└── Features/       One folder per screen: Gallery, Editor, Animate, Preview, Export
MeshStudioTests/    Swift Testing suites for the model, editor, store and code generator
```

- **Pure model layer.** `MeshDocument` is a plain `Codable` struct with no SwiftUI dependency, so all geometry and animation maths is unit tested without a simulator.
- **Undo as a first-class concept.** `EditorModel` owns one document plus undo and redo stacks. A whole drag or slider gesture is recorded as a single undo step.
- **Debounced persistence.** `MeshStore` keeps the gallery in memory and writes to disk shortly after the last change, so dragging a point never writes a file per frame.
- **Observation over view models.** Views read `@Observable` models directly. There is no view model per row and no global singletons.
- **Strict concurrency.** The project builds under Swift 6 strict concurrency checking.

## Engineering notes

**Keeping edge points on their edges.** If an edge point drifts inwards, the gradient pulls away
from the frame and leaves a gap. Each point carries a *freedom* mask: corners are pinned on both
axes, side points move only vertically, and top and bottom points only horizontally. Interior
points are clamped between their neighbours in the same row and column, so a drag can never
fold the mesh over itself. See [`MeshGrid.swift`](MeshStudio/Model/MeshGrid.swift).

**Resizing without losing the design.** Going from 3×3 to 4×4 does not reset the work. Each new
point samples the old mesh's positions and colours with a bilinear blend, so bends and colour
placement carry over while edge points stay exactly on their edges.

**Animation that matches the export.** Every point traces its own loop from two sine waves per
axis, phased by the golden angle so neighbours never move in step. Drift is scaled to the grid
spacing, so points never collide. The code generator emits the same maths, so the exported view
moves exactly like the preview, and it pauses when Reduce Motion is on. See
[`MeshAnimator.swift`](MeshStudio/Model/MeshAnimator.swift).

**Generated code worth keeping.** Exported code is a named view (a mesh called "grape soda"
becomes `GrapeSodaMesh`), points are laid out one grid row per line, and every colour carries its
hex code as a comment.

## Tech stack

- **SwiftUI**: `MeshGradient`, `TimelineView`, `ImageRenderer`, `ShareLink`, zoom navigation transitions
- **Observation** (`@Observable`) with Swift 6 strict concurrency
- **Swift Testing** for unit tests
- **Codable** JSON in Application Support for storage
- **GitHub Actions** builds the app and runs the tests on every pull request

## Getting started

Requirements: Xcode 16 or later and an iOS 18 simulator or device.

1. Clone the repository and open `MeshStudio.xcodeproj`.
2. To run on a device, choose your team under **Signing & Capabilities** and change the bundle identifier from `com.example.MeshStudio`.
3. Run the **MeshStudio** scheme.

## Testing

Press **⌘U** in Xcode, or from the command line:

```sh
xcodebuild test -project MeshStudio.xcodeproj -scheme MeshStudio \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

The suites cover grid geometry and edge constraints, grid resizing, the animator, hex palette
parsing, the editor's undo and redo behaviour, persistence, and the generated SwiftUI code.

## Accessibility

Every point handle is a VoiceOver element that announces its row, column and colour, with a hint
about whether it can move. Text uses Dynamic Type styles, controls are labelled, and all
animation stops when Reduce Motion is on.

## Roadmap

- Screenshots and a short screen recording in this README
- Import a palette from a photo, bridging to [Palette Lab](https://github.com/ShubhamShrivastava26/palette-lab)
- Per-point animation locks, and smooth colour transitions between two meshes
- Export an app icon directly from a mesh

## Related projects

Mesh Studio is one of three design tools, one per platform:

- **Mesh Studio** (iOS, SwiftUI): mesh gradients
- [**Palette Lab**](https://github.com/ShubhamShrivastava26/palette-lab) (Flutter): colour palettes and contrast checking
- [**Motion Lab**](https://github.com/ShubhamShrivastava26/motion-lab) (Android, Jetpack Compose): spring and tween animation tuning

## License

Released under the MIT License. See [LICENSE](LICENSE). Copyright (c) 2026 Kumar Shubham.
