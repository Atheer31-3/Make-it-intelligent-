// Based on the original allergy settings by Atheer Alshareef.
import Foundation

enum LabelSearch {
    static let words = [
        "Milk": ["milk", "حليب", "لبن"],
        "Egg": ["egg", "eggs", "بيض"],
        "Fish": ["fish", "سمك", "أسماك"],
        "Soybean": ["soy", "soya", "soybean", "soybeans", "صويا"],
        "Corn": ["corn", "maize", "ذرة"],
        "Gluten": ["gluten", "غلوتين", "جلوتين"],
        "Peanut": ["peanut", "peanuts", "فول سوداني"],
        "Wheat": ["wheat", "قمح"],
        "Yeast": ["yeast", "خميرة"],
        "Banana": ["banana", "bananas", "موز"],
        "Tomato": ["tomato", "tomatoes", "طماطم"]
    ]

    // Compare complete words so “egg” does not match “eggplant”.
    static func normalize(_ text: String) -> String {
        let clean = text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en"))
        let tokens = clean.split { !$0.isLetter && !$0.isNumber }.map { token in
            token.hasPrefix("ال") ? String(token.dropFirst(2)) : String(token)
        }
        return " " + tokens.joined(separator: " ") + " "
    }

    static func matches(_ text: String, selection: Set<String>) -> [String] {
        let label = normalize(text)
        return selection.sorted().filter { key in
            words[key]?.contains { label.contains(normalize($0)) } == true
        }
    }
}

#if os(iOS)
import SwiftUI

struct ManageScreen: View {
    @Environment(\.dismiss) private var dismiss
    @State var draft: Set<String>
    let save: (Set<String>) -> Void
    @State private var search = ""

    var body: some View {
        NavigationStack {
            List {
                Section("Choose words to highlight") {
                    ForEach(LabelSearch.words.keys.sorted().filter {
                        search.isEmpty || $0.localizedCaseInsensitiveContains(search)
                    }, id: \.self) { key in
                        Button {
                            if draft.contains(key) { draft.remove(key) } else { draft.insert(key) }
                        } label: {
                            HStack {
                                Text(key).foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: draft.contains(key) ? "checkmark.circle.fill" : "circle")
                            }.contentShape(Rectangle())
                        }
                        .accessibilityIdentifier(key)
                        .accessibilityValue(draft.contains(key) ? "Selected" : "Unselected")
                    }
                }
            }
            .navigationTitle("My ingredients")
            .searchable(text: $search, prompt: "Search ingredients")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { save(draft); dismiss() } }
            }
        }
    }
}
#endif
