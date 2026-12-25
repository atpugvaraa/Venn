//
//  OnboardingView.swift
//  Venn
//

import SwiftUI

/// Teaches by doing: the user adds a real task and watches its dot move with each answer.
struct OnboardingView: View {
    /// The first task, or `nil` if the user skipped.
    let onFinish: (TaskItem?) -> Void

    @State private var draft: TaskItem?
    @State private var finished: TaskItem?

    var body: some View {
        // The keyboard slides over the screen, so the diagram keeps its size while typing.
        GeometryReader { screen in
            // Smaller while typing is possible; larger once there is nothing left to type.
            content(diagramHeight: screen.size.height * (finished == nil ? 0.31 : 0.5))
        }
        .ignoresSafeArea(.keyboard)
        .foregroundStyle(Color.ink)
        .background(WaterView().ignoresSafeArea())
    }

    private func content(diagramHeight: CGFloat) -> some View {
        VStack(spacing: 12) {
            VStack(spacing: 6) {
                Text(finished == nil ? "What's on your mind?" : "That's your first task")
                    .font(.title2.bold())
                Text(finished == nil
                     ? "Name one thing, press done, then watch where your four answers put it."
                     : "Tap a dot when it's done. Swipe up to add more.")
                    .font(.subheadline)
            }
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.center)
            .padding([.horizontal, .top])

            preview
                .frame(height: diagramHeight)

            if let finished {
                Text(finished.summary)
                    .font(.headline)

                Spacer(minLength: 0)

                Button {
                    onFinish(finished)
                } label: {
                    Text("Start")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(Color.petalInk)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .contentShape(Capsule())
                        .glassControl(.petal, in: Capsule())
                }
                .buttonStyle(.plain)
                .padding()
            } else {
                AddTaskSheet(asksAfterTyping: true, onDraft: { draft = $0 }) { task in
                    draft = task
                    finished = task
                }
                // Only as tall as its content, so the diagram gets the rest.
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .animation(.smooth, value: draft)
        .animation(.smooth, value: finished)
        .frame(maxHeight: .infinity, alignment: .top)
        .overlay(alignment: .topTrailing) {
            // Up top, where the keyboard can't cover it.
            if finished == nil {
                Button("Skip") {
                    onFinish(nil)
                }
                .padding(.horizontal)
            }
        }
    }

    /// The labelled diagram, scaled to its share of the screen.
    private var preview: some View {
        GeometryReader { geo in
            let scale = min(1, geo.size.width / 370, geo.size.height / 450)

            VennDiagram(tasks: draft.map { [$0] } ?? [], showsLabels: true, yesMask: draft?.regionMask ?? 0)
                .frame(width: 370, height: 450)
                .scaleEffect(scale)
                .position(x: geo.size.width / 2, y: geo.size.height / 2)
                .allowsHitTesting(false)
        }
    }
}

#Preview {
    OnboardingView { _ in }
}
