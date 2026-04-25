import SwiftUI

struct ContentView: View {
    @StateObject private var controller = CountingController()
    @State private var showingJumpToField = false
    @State private var jumpToFieldNumber = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Top status with jump button
                    HStack {
                        Text("Field \(controller.currentFieldIndex) of 50")
                            .font(.headline)
                        
                        Button {
                            showingJumpToField = true
                        } label: {
                            Image(systemName: "arrow.right.to.line")
                                .imageScale(.small)
                        }
                        .buttonStyle(.bordered)
                        .buttonBorderShape(.capsule)
                        .tint(Color(red: 1.0, green: 0.50, blue: 0.0))
                        
                        Spacer()
                        Text("Counted: \(controller.countedFields)/50")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    // Liquid Glass container with parasite selector
                    ZStack {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(.ultraThinMaterial)
                            .shadow(color: .black.opacity(0.1), radius: 12, x: 0, y: 8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 24, style: .continuous)
                                    .strokeBorder(.white.opacity(0.2))
                            )
                            .animation(.smooth(duration: 0.35), value: controller.currentFieldIndex)

                        // Make selector scrollable within the glass container
                        ScrollView {
                            ParasiteSelectorView()
                                .environmentObject(controller)
                                .padding()
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 280, maxHeight: 420)
                    .contentTransition(.opacity)

                    // Navigation buttons
                    HStack(spacing: 16) {
                        Button {
                            withAnimation(.smooth) { controller.goPrevious() }
                        } label: {
                            Label("Previous", systemImage: "chevron.left")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .tint(Color(red: 1.0, green: 0.50, blue: 0.0))
                        .disabled(controller.currentFieldIndex == 1)

                        Button {
                            withAnimation(.smooth) { controller.goNext() }
                        } label: {
                            Label("Next", systemImage: "chevron.right")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color(red: 1.0, green: 0.50, blue: 0.0))
                        .disabled(controller.currentFieldIndex == 50)
                    }

                    // Report section
                    GroupBox("Summary") {
                        ReportView()
                            .environmentObject(controller)
                    }
                    .padding(.vertical, 8)
                }
                .padding()
            }
            .background {
                ZStack {
                    // Lemon green background
                    Color(red: 0.75, green: 1.0, blue: 0.0).opacity(0.15)
                    
                    // Parasite image with gradient mask
                    Image("41584_2019_253_Figa_HTML")
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea()
                        .mask {
                            LinearGradient(
                                colors: [
                                    .white,
                                    .white.opacity(0.8),
                                    .white.opacity(0.5),
                                    .white.opacity(0.2),
                                    .clear
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        }
                        .opacity(0.6)
                }
            }
            .navigationTitle("Parasite Counting")
            .alert("Jump to Field", isPresented: $showingJumpToField) {
                TextField("Field number (1-50)", text: $jumpToFieldNumber)
                    .keyboardType(.numberPad)
                Button("Go") {
                    if let fieldNumber = Int(jumpToFieldNumber),
                       fieldNumber >= 1, fieldNumber <= 50 {
                        withAnimation(.smooth) {
                            controller.jumpToField(fieldNumber)
                        }
                    }
                    jumpToFieldNumber = ""
                }
                Button("Cancel", role: .cancel) {
                    jumpToFieldNumber = ""
                }
            } message: {
                Text("Enter a field number between 1 and 50")
            }
        }
    }
}

// MARK: - Parasite Selector
struct ParasiteSelectorView: View {
    @EnvironmentObject private var controller: CountingController
    @State private var showingAddParasite = false
    @State private var editMode = EditMode.inactive

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Select parasites for this field")
                    .font(.headline)
                Spacer()
                Button {
                    withAnimation {
                        editMode = editMode == .active ? .inactive : .active
                    }
                } label: {
                    Text(editMode == .active ? "Done" : "Edit")
                        .font(.subheadline)
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .tint(Color(red: 1.0, green: 0.50, blue: 0.0))
            }

            // Helminths
            GroupBox {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(controller.parasites.filter { $0.type == .helminth }) { p in
                        ParasiteRow(parasite: p, editMode: editMode)
                    }
                    
                    if editMode == .active {
                        Button {
                            showingAddParasite = true
                            controller.setParasiteTypeToAdd(.helminth)
                        } label: {
                            Label("Add Helminth", systemImage: "plus.circle.fill")
                                .font(.subheadline)
                        }
                        .buttonStyle(.borderless)
                        .foregroundStyle(Color(red: 1.0, green: 0.50, blue: 0.0))
                        .padding(.top, 4)
                    }
                }
                .padding(.vertical, 4)
            } label: {
                Label("Helminths", systemImage: "circle.hexagongrid.circle.fill")
                    .symbolEffect(.rotate)
            }

            // Protozoa
            GroupBox {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(controller.parasites.filter { $0.type == .protozoa }) { p in
                        ParasiteRow(parasite: p, editMode: editMode)
                    }
                    
                    if editMode == .active {
                        Button {
                            showingAddParasite = true
                            controller.setParasiteTypeToAdd(.protozoa)
                        } label: {
                            Label("Add Protozoa", systemImage: "plus.circle.fill")
                                .font(.subheadline)
                        }
                        .buttonStyle(.borderless)
                        .foregroundStyle(Color(red: 1.0, green: 0.50, blue: 0.0))
                        .padding(.top, 4)
                    }
                }
                .padding(.vertical, 4)
            } label: {
                Label("Protozoa", systemImage: "circle.hexagonpath")
                    .symbolEffect(.rotate)
            }
        }
        .sheet(isPresented: $showingAddParasite) {
            AddParasiteView()
                .environmentObject(controller)
        }
    }
}

struct ParasiteRow: View {
    @EnvironmentObject private var controller: CountingController
    let parasite: Parasite
    var editMode: EditMode = .inactive

    var body: some View {
        HStack(spacing: 12) {
            if editMode == .active {
                Button {
                    withAnimation {
                        controller.removeParasite(parasite)
                    }
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .foregroundStyle(.red)
                        .imageScale(.medium)
                }
                .buttonStyle(.borderless)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(parasite.name)
                Text(parasite.type == .helminth ? "/coverslip" : "/50HPF")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            
            if editMode == .inactive {
                Stepper(value: Binding(
                    get: { controller.countForCurrentField(parasite) },
                    set: { newVal in
                        let current = controller.countForCurrentField(parasite)
                        let delta = newVal - current
                        if delta > 0 { (0..<delta).forEach { _ in controller.increment(parasite) } }
                        if delta < 0 { (0..<(-delta)).forEach { _ in controller.decrement(parasite) } }
                    }
                ), in: 0...999) {
                    Text("\(controller.countForCurrentField(parasite))")
                        .monospacedDigit()
                        .frame(minWidth: 36)
                }
                .labelsHidden()
            }
        }
        .padding(8)
        .background(.thinMaterial, in: .rect(cornerRadius: 12))
    }
}

// MARK: - Report View
struct ReportView: View {
    @EnvironmentObject private var controller: CountingController

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Report")
                .font(.title3).bold()
            ForEach(controller.reportLines()) { line in
                HStack(alignment: .firstTextBaseline) {
                    Text(line.title)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 12)
                    Text(line.value)
                        .monospaced()
                        .foregroundStyle(.secondary)
                }
                .padding(8)
                .background(.ultraThinMaterial, in: .rect(cornerRadius: 12))
            }
        }
    }
}

// MARK: - Add Parasite View
struct AddParasiteView: View {
    @EnvironmentObject private var controller: CountingController
    @Environment(\.dismiss) private var dismiss
    @State private var parasiteName = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Parasite name", text: $parasiteName)
                        .textInputAutocapitalization(.words)
                } header: {
                    Text("Enter parasite information")
                } footer: {
                    if let type = controller.parasiteTypeToAdd {
                        Text("This will be added to \(type == .helminth ? "Helminths" : "Protozoa")")
                    }
                }
                
                Section {
                    Button("Add Parasite") {
                        controller.addParasite(name: parasiteName)
                        dismiss()
                    }
                    .foregroundStyle(Color(red: 1.0, green: 0.50, blue: 0.0))
                    .disabled(parasiteName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .navigationTitle("Add Parasite")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(Color(red: 1.0, green: 0.50, blue: 0.0))
                }
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview("ContentView") {
    ContentView()
}
