import SwiftUI

struct LanguageItem: Identifiable {
    let id: String
    let name: String
    let nativeName: String
}

let commonLanguages: [LanguageItem] = [
    LanguageItem(id: "en", name: "English", nativeName: "English"),
    LanguageItem(id: "ko", name: "Korean", nativeName: "한국어"),
    LanguageItem(id: "ja", name: "Japanese", nativeName: "日本語"),
    LanguageItem(id: "zh", name: "Chinese (Simplified)", nativeName: "简体中文"),
    LanguageItem(id: "fr", name: "French", nativeName: "Français"),
    LanguageItem(id: "de", name: "German", nativeName: "Deutsch"),
    LanguageItem(id: "es", name: "Spanish", nativeName: "Español"),
    LanguageItem(id: "it", name: "Italian", nativeName: "Italiano"),
    LanguageItem(id: "pt", name: "Portuguese", nativeName: "Português"),
    LanguageItem(id: "ru", name: "Russian", nativeName: "Русский"),
    LanguageItem(id: "vi", name: "Vietnamese", nativeName: "Tiếng Việt"),
    LanguageItem(id: "th", name: "Thai", nativeName: "ไทย"),
    LanguageItem(id: "hi", name: "Hindi", nativeName: "हिन्दी"),
    LanguageItem(id: "ar", name: "Arabic", nativeName: "العربية"),
    LanguageItem(id: "tr", name: "Turkish", nativeName: "Türkçe"),
    LanguageItem(id: "nl", name: "Dutch", nativeName: "Nederlands"),
    LanguageItem(id: "sv", name: "Swedish", nativeName: "Svenska")
].sorted { $0.id < $1.id }

struct LanguageManagerView: View {
    @Bindable var project: Project
    @Environment(\.dismiss) private var dismiss
    @State private var newLanguageCode = ""
    
    var filteredCandidates: [LanguageItem] {
        if newLanguageCode.isEmpty {
            return commonLanguages.filter { !project.supportedLanguages.contains($0.id) }
        }
        return commonLanguages.filter { 
            !project.supportedLanguages.contains($0.id) && 
            ($0.id.localizedCaseInsensitiveContains(newLanguageCode) || 
             $0.name.localizedCaseInsensitiveContains(newLanguageCode) || 
             $0.nativeName.localizedCaseInsensitiveContains(newLanguageCode))
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            Text("Manage Project Languages")
                .font(.headline)
                .padding()
            
            List {
                Section("Base Language") {
                    Picker("Base Language", selection: $project.baseLanguage) {
                        ForEach(project.supportedLanguages, id: \.self) { lang in
                            let name = commonLanguages.first(where: { $0.id == lang })?.name ?? lang.uppercased()
                            Text("\(name) (\(lang.uppercased()))").tag(lang)
                        }
                    }
                    .pickerStyle(.menu)
                    Text("This language will be used as a fallback if content is missing for other languages.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Section("Supported Languages") {
                    ForEach(project.supportedLanguages, id: \.self) { lang in
                        let name = commonLanguages.first(where: { $0.id == lang })?.name ?? lang.uppercased()
                        HStack {
                            Text(name)
                            Text("(\(lang.uppercased()))").font(.caption).foregroundColor(.secondary)
                            if project.baseLanguage == lang {
                                Text("Base").font(.caption2.bold()).padding(.horizontal, 4).padding(.vertical, 2).background(Color.blue).foregroundColor(.white).cornerRadius(4)
                            }
                            Spacer()
                            if project.supportedLanguages.count > 1 && project.baseLanguage != lang {
                                Button(role: .destructive) {
                                    deleteLanguage(lang)
                                } label: {
                                    Image(systemName: "trash")
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                
                Section("Add New Language") {
                    TextField("Search by name or code...", text: $newLanguageCode)
                        .textFieldStyle(.roundedBorder)
                        .padding(.vertical, 4)
                    
                    ForEach(filteredCandidates) { item in
                        Button(action: { addLanguage(item.id) }) {
                            HStack {
                                Text(item.name)
                                Spacer()
                                Text(item.id.uppercased()).foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
            
            Divider()
            
            HStack {
                Spacer()
                Button("Done") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
            }
            .padding()
        }
        .frame(width: 400, height: 500)
    }
    
    private func addLanguage(_ code: String) {
        if !project.supportedLanguages.contains(code) {
            project.supportedLanguages.append(code)
            newLanguageCode = ""
        }
    }
    
    private func deleteLanguage(_ code: String) {
        if let index = project.supportedLanguages.firstIndex(of: code) {
            project.supportedLanguages.remove(at: index)
            // If deleted language was selected, fallback to first available
            if project.selectedLanguage == code {
                project.selectedLanguage = project.supportedLanguages.first ?? "en"
            }
        }
    }
}
