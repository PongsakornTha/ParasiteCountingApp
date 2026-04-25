import SwiftUI

struct SessionDetailView: View {
    let session: CountSession

    var body: some View {
        Form {
            Section("Overview") {
                LabeledContent("Estimated Count", value: String(session.count))
                LabeledContent("Date", value: session.date.formatted(date: .abbreviated, time: .shortened))
            }

            if let note = session.note {
                Section("Notes") {
                    Text(note)
                }
            }
        }
        .navigationTitle("Session Detail")
    }
}

#Preview {
    NavigationStack {
        SessionDetailView(session: .init(count: 42, note: "Auto-estimated"))
    }
}
