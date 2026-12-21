import SwiftUI

/// The status header's one action, prominent when it's the thing to do next.
struct StatusHeaderButton: View {
    let action: StatusHeader.Action

    var body: some View {
        if action.prominent {
            Button(action.title, action: action.perform)
                .buttonStyle(.borderedProminent)
        } else {
            Button(action.title, action: action.perform)
        }
    }
}
