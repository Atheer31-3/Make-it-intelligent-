import SwiftUI
import VisionKit
import AVFoundation

struct ContentView: View {
    @State private var selection = Set((UserDefaults.standard.stringArray(forKey: "SelectedAllergies") ?? []).map {
        $0 == "Peanut Butter" ? "Peanut" : $0
    })
    @State private var text = ""
    @State private var settings = false
    @State private var scanning = false
    @State private var unavailable = false
    @State private var reviewing = false
    @FocusState private var editing: Bool

    private var hits: [String] { LabelSearch.matches(text, selection: selection) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    HStack {
                        Image(systemName: "leaf.fill")
                        Text("Wiqa").font(.title2.bold())
                        Spacer()
                        Button("My ingredients") { settings = true }
                    }.foregroundColor(Color("green2"))
                    Text("Read a label").font(.largeTitle.bold())
                    Button { settings = true } label: {
                        HStack {
                            Image(systemName: "checklist")
                            Text(selection.isEmpty ? "Choose ingredients" : selection.sorted().joined(separator: " · "))
                            Spacer()
                            Image(systemName: "chevron.right")
                        }.padding().background(Color("green2").opacity(0.10), in: RoundedRectangle(cornerRadius: 16))
                    }
                    Button { Task { await openCamera() } } label: {
                        Label("Scan with camera", systemImage: "text.viewfinder")
                            .font(.headline).frame(maxWidth: .infinity).padding(6)
                    }.buttonStyle(.borderedProminent).controlSize(.large)
                    Text("Label text").font(.headline)
                    TextField("Type or paste the ingredients here", text: $text, axis: .vertical)
                        .lineLimit(4...9).focused($editing).padding()
                        .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
                        .onChange(of: text) { _ in reviewing = false }
                    HStack {
                        Button("Try an example") {
                            text = "Ingredients: oats, milk powder, sugar, cocoa. May contain peanuts."
                            editing = false
                        }
                        Spacer()
                        Button("Clear") { text = ""; reviewing = false }.disabled(text.isEmpty)
                    }
                    Button("Check words") {
                        editing = false
                        reviewing = true
                    }.font(.headline).buttonStyle(.borderedProminent).controlSize(.large)
                        .disabled(selection.isEmpty || LabelSearch.normalize(text).count <= 2)
                    Text("Check the full package yourself. Wiqa can miss words and cannot confirm a product is safe.")
                        .font(.footnote).foregroundStyle(.secondary)
                }.padding(24)
            }
            .scrollDismissesKeyboard(.interactively)
            .toolbar { ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { editing = false }
            }}
            .sheet(isPresented: $settings) {
                ManageScreen(draft: selection) { updated in
                    selection = updated
                    UserDefaults.standard.set(updated.sorted(), forKey: "SelectedAllergies")
                }
            }
            .sheet(isPresented: $reviewing) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        Image(systemName: "doc.text.magnifyingglass").font(.largeTitle)
                        Text(hits.isEmpty ? "No selected words found" : "Words found").font(.largeTitle.bold())
                        ForEach(hits, id: \.self) { word in
                            Label(word, systemImage: "exclamationmark.circle.fill")
                                .font(.title3.bold()).frame(maxWidth: .infinity, alignment: .leading)
                                .padding().background(Color.orange.opacity(0.16), in: RoundedRectangle(cornerRadius: 14))
                        }
                        Text(text)
                        Text("These are text matches only. Check the complete label, including any warnings. Missing words do not establish safety.").foregroundStyle(.secondary)
                        Button("Review label") { reviewing = false }.buttonStyle(.borderedProminent).controlSize(.large)
                    }.padding(28)
                }.presentationDragIndicator(.visible)
            }
            .fullScreenCover(isPresented: $scanning) {
                ZStack(alignment: .bottom) {
                    DataScanner { result in
                        scanning = false
                        if let result { text += (text.isEmpty ? "" : "\n") + result }
                        else { unavailable = true }
                    }.ignoresSafeArea()
                    VStack {
                        Text("Tap a highlighted line to add it.")
                        Button("Cancel") { scanning = false }
                    }.padding().background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
                }
            }
            .alert("Camera unavailable", isPresented: $unavailable) {
                Button("OK", role: .cancel) {}
            } message: { Text("Use a supported iPhone with camera access, or type the label text here.") }
        }
    }

    @MainActor private func openCamera() async {
        editing = false
        guard DataScannerViewController.isSupported,
              await AVCaptureDevice.requestAccess(for: .video),
              DataScannerViewController.isAvailable else {
            unavailable = true
            return
        }
        scanning = true
    }
}
