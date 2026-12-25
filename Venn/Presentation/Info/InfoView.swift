//
//  InfoView.swift
//  Venn
//

import SwiftUI

struct InfoView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("How it works") {
                    Text("Add a task and answer four questions: money, passion, resources and helpfulness.")
                    Text("The task appears where its \"yes\" circles overlap. A ring marks the two pairs that circles can't overlap on their own.")
                    Text("Tap a dot to complete a task. Swipe up to add one, and up again to see the list.")
                }

                Section("Privacy") {
                    Text("Venn collects no data. Your tasks are stored only on this device, and there are no accounts, ads or tracking.")
                    Link("Privacy policy", destination: URL(string: "https://github.com/atpugvaraa/Venn/blob/main/docs/privacy.md")!)
                }

                Section("Support") {
                    Link("Get help or report a problem", destination: URL(string: "https://github.com/atpugvaraa/Venn/issues")!)
                }
            }
            .navigationTitle("About Venn")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("Done") { dismiss() }
            }
        }
    }
}

#Preview {
    InfoView()
}
