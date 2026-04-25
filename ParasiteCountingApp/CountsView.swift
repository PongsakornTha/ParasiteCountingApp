import SwiftUI

struct CountsView: View {
    @EnvironmentObject private var viewModel: AppViewModel

    var body: some View {
        List {
            Section("Saved Sessions") {
                ForEach(viewModel.sessions) { session in
                    NavigationLink(value: session) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Count: \(session.count)")
                                .font(.headline)
                            HStack {
                                Text(session.date, style: .date)
                                Text(session.date, style: .time)
                            }
                            .font(.caption)
                            .foregroundStyle(.secondary)

                            if let note = session.note, !note.isEmpty {
                                Text(note)
                                    .font(.subheadline)
                            }
                        }
                    }
                }
                .onDelete(perform: viewModel.deleteSessions)
            }
        }
        .navigationTitle("Counts")
        .toolbar { EditButton() }
        .navigationDestination(for: CountSession.self) { session in
            SessionDetailView(session: session)
        }
    }
}

#Preview {
    NavigationStack {
        CountsView()
            .environmentObject(AppViewModel())
    }
}
