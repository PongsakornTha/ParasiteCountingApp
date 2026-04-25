import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var viewModel: AppViewModel

    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 8) {
                Text("Parasite Counter")
                    .font(.largeTitle).bold()
                    .accessibilityAddTraits(.isHeader)
                Text("Start a new counting session by capturing or importing an image.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top)

            if viewModel.isAnalyzing {
                ProgressView("Analyzing image…")
                    .progressViewStyle(.circular)
            }

            VStack(spacing: 12) {
                Button {
                    Task { await viewModel.analyzeImageAndCreateSession() }
                } label: {
                    Label("Start New Session", systemImage: "camera.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(viewModel.isAnalyzing)

                Button {
                    Task { await viewModel.analyzeImageAndCreateSession() }
                } label: {
                    Label("Import Image", systemImage: "photo.on.rectangle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .disabled(viewModel.isAnalyzing)
            }

            Spacer()

            if !viewModel.sessions.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Recent Sessions")
                        .font(.headline)
                    ForEach(viewModel.sessions.prefix(3)) { session in
                        NavigationLink(value: session) {
                            SessionRow(session: session)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        .navigationDestination(for: CountSession.self) { session in
            SessionDetailView(session: session)
        }
    }
}

private struct SessionRow: View {
    let session: CountSession
    var body: some View {
        HStack {
            Image(systemName: "chart.bar.fill")
                .foregroundStyle(.tint)
            VStack(alignment: .leading) {
                Text("Count: \(session.count)")
                    .font(.headline)
                Text(session.date, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(12)
        .background(.thinMaterial, in: .rect(cornerRadius: 12))
    }
}

#Preview {
    NavigationStack {
        HomeView()
            .environmentObject(AppViewModel())
    }
}
