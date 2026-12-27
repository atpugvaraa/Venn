<p align="center">
  <img src="docs/icon.png" width="128" alt="Venn app icon: a pink lotus on blue water">
</p>

<h1 align="center">Venn</h1>

<p align="center">See which of your tasks are actually worth doing first.<br>An iPhone app in SwiftUI. App Store release coming soon.</p>

<p align="center">
  <img src="docs/screenshots/1-diagram.jpg" width="24%" alt="Tasks as dots on a lotus made of four overlapping circles">
  <img src="docs/screenshots/2-list.jpg" width="24%" alt="The task list under the diagram">
  <img src="docs/screenshots/3-questions.jpg" width="24%" alt="Adding a task and answering a question about it">
  <img src="docs/screenshots/4-night.jpg" width="24%" alt="The diagram in dark mode">
</p>

## How it works

Write down a task and answer four yes or no questions:

- Would you earn money from it?
- Are you passionate about it?
- Do you have the resources for it?
- Does it help you or others?

Each question is a circle. Your task lands where its "yes" circles overlap, so the closer it is to the middle, the more it has going for it.

- **Swipe up** to add a task, and again to see the list.
- **Tap a dot**, or tick the task in the list, when it's done.
- **Edit or delete** tasks from the list.
- **Your first task is the tutorial.** You add it during onboarding and watch its dot move with every answer.

Tasks are saved only on your phone, with no accounts, ads or tracking. See the [privacy policy](docs/privacy.md).

## How it's built

SwiftUI, for iPhone on iOS 17 and later, in three layers:

| Folder | What's in it |
| --- | --- |
| [`Venn/Domain`](Venn/Domain) | Tasks, the four questions, and one use case each for adding, updating and removing |
| [`Venn/Data`](Venn/Data) | Saves the list as a JSON file on the device |
| [`Venn/Presentation`](Venn/Presentation) | Screens, the diagram, colours and the water |

A few parts worth a look:

- **A task's place is a 4-bit number.** Each "yes" sets one bit, which gives 16 combinations. [`VennGeometry`](Venn/Presentation/Board/VennGeometry.swift) turns that number into a spot on the diagram.
- **Four equal circles can't show all 16.** Opposite circles never overlap without a third, so those two pairs are drawn as a ring instead of a dot.
- **The lotus is the Venn diagram.** Its petals are where neighbouring circles overlap, and a [test](VennTests/VennTests.swift) checks the drawn shape against the circles.
- **The water is a [Metal shader](Venn/Presentation/Style/Water.metal).** It runs at 30 fps, and holds still when Reduce Motion is on.
- **Liquid Glass buttons.** iOS 26 and later use Apple's own; iOS 17 and 18 use LiquidGlassKit.

## Build it

You need a version of Xcode with the iOS 26 SDK or later. LiquidGlassKit's source isn't in this repo: Venn links to the copy in [cisum](https://github.com/cisumapp/cisum), so clone both into the same folder:

```bash
git clone https://github.com/cisumapp/cisum.git
git clone https://github.com/atpugvaraa/Venn.git
open Venn/Venn.xcodeproj
```

Run the `Venn` scheme on a simulator, or press <kbd>⌘U</kbd> for the tests. To run it on your own iPhone, choose your team under Signing & Capabilities.

## Credits

- The water is ported from Figma's "Water caustic" shader.
- Glass on iOS 17 and 18 is [LiquidGlassKit](https://github.com/DnV1eX/LiquidGlassKit) by Alexey Demin.

## License

Venn is free software under the [GNU General Public License v3.0](LICENSE). Copyright © 2026 Aarav Gupta.

That covers Venn's own code. LiquidGlassKit and Figma's shader belong to their authors, and neither came with a licence.

Found a bug or have an idea? [Open an issue](https://github.com/atpugvaraa/Venn/issues).

Made by [Aarav Gupta](https://github.com/atpugvaraa).
