import HeroesCore
import SwiftUI

/// Grown-up settings — 1:1 port of Android SettingsScreen.
public struct SettingsView: View {
    @Environment(HeroRepository.self) private var repository
    @State private var showResetAlert = false

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                SectionHeaderView(emoji: "⚙️", title: "Grown-up settings")

                VStack(alignment: .leading, spacing: 16) {
                    Text("Story language").font(.heroTitleMedium).foregroundStyle(Color.themeOnSurface)
                    Picker("Story language", selection: Binding(
                        get: { repository.language },
                        set: { repository.setLanguage($0) }
                    )) {
                        Text("🇬🇧 English").tag(StoryLanguage.english)
                        Text("🇯🇲 Jamaican Patois").tag(StoryLanguage.patois)
                    }
                    .pickerStyle(.segmented)
                    Text("Changes the read-along captions and the narrator's voice.")
                        .font(.heroBodyMedium).foregroundStyle(Color.themeOnSurfaceVariant)
                }
                .padding(20).frame(maxWidth: .infinity)
                .background(Color.themeSurface).clipShape(RoundedRectangle(cornerRadius: 24))

                VStack(spacing: 4) {
                    settingRow(title: "🔊 Read stories aloud", subtitle: "Use the device voice to read each page.",
                               value: Binding(get: { repository.narrationEnabled }, set: { repository.setNarrationEnabled($0) }))
                    Divider()
                    settingRow(title: "💬 Show words on screen", subtitle: "Read-along captions under each picture.",
                               value: Binding(get: { repository.captionsEnabled }, set: { repository.setCaptionsEnabled($0) }))
                    Divider()
                    settingRow(title: "🎵 Sound effects", subtitle: "Friendly sounds while exploring.",
                               value: Binding(get: { repository.soundEffectsEnabled }, set: { repository.setSoundEffectsEnabled($0) }))
                }
                .padding(20).frame(maxWidth: .infinity)
                .background(Color.themeSurface).clipShape(RoundedRectangle(cornerRadius: 24))

                VStack(alignment: .leading, spacing: 12) {
                    Text("Start over").font(.heroTitleMedium).foregroundStyle(Color.themeError)
                    Text("This removes all earned badges. Your language and sound choices stay the same.")
                        .font(.heroBodyMedium).foregroundStyle(Color.themeOnSurfaceVariant)
                    KidOutlinedButton(text: "Reset all badges", emoji: "🗑️") { showResetAlert = true }
                }
                .padding(20).frame(maxWidth: .infinity)
                .background(Color.themeSurface).clipShape(RoundedRectangle(cornerRadius: 24))

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeaderView(emoji: "🇯🇲", title: "About this app")
                    Text("Heroes of Jamaica helps little learners meet Jamaica's seven National Heroes and Heroine through stories, pictures and their voices — in English and Jamaican Patois.")
                        .font(.heroBodyMedium).foregroundStyle(Color.themeOnSurface)
                    Text("Portraits: Jamaica Information Service (JIS). Stories are read on this device — no internet, no ads, and no tracking. Everything stays on this iPad/iPhone.")
                        .font(.heroBodyMedium).foregroundStyle(Color.themeOnSurfaceVariant)
                    Text("Out of many, one people. 🇯🇲")
                        .font(.heroBodyLarge.weight(.bold)).foregroundStyle(Color.themePrimary)
                }
                .padding(20).frame(maxWidth: .infinity)
                .background(Color.themeSurface).clipShape(RoundedRectangle(cornerRadius: 24))
            }
            .padding(20)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .background(Color.themeBackground)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Reset all badges?", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Reset badges", role: .destructive) { repository.resetProgress() }
        } message: {
            Text("All earned badges will be removed. Your settings will stay the same.")
        }
    }

    private func settingRow(title: String, subtitle: String, value: Binding<Bool>) -> some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.heroTitleMedium).foregroundStyle(Color.themeOnSurface)
                Text(subtitle).font(.heroBodyMedium).foregroundStyle(Color.themeOnSurfaceVariant)
            }
            Spacer()
            Toggle("", isOn: value)
                .toggleStyle(.switch)
                .tint(Color.heroGreen)
                .labelsHidden()
                .accessibilityLabel(title)
        }
        .padding(.vertical, 8)
    }
}
