import SwiftUI

/// "Screen Recording": hides the pill macOS shows while the screen is being recorded.
struct ScreenRecordingSection: View {
    let model: AppModel

    var body: some View {
        Section {
            Toggle(isOn: Binding(get: { model.hidesRecordingPill }, set: model.setHidesRecordingPill)) {
                FormRowLabel(title: "Hide the screen recording Live Activity",
                             subtitle: "Applies to every app that records the screen.") {
                    IconTile("record.circle", color: .purple)
                }
            }
            .disabled(!model.recordingPillReadable)
        } header: {
            Text("Screen Recording")
        } footer: {
            Text(footer)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var footer: String {
        if !model.recordingPillReadable { return "Disbar can't read this setting on this version of macOS." }
        if model.recordingPillFailed { return "macOS didn't save the change. Try again." }
        return "The Live Activity is also the stop button. While it's hidden, press ⌃⌘Esc to stop a recording made with Screenshot."
    }
}
