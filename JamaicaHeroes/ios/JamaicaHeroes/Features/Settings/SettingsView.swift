import HeroesCore
import SwiftUI

/// Grown-up settings — 1:1 port of Android SettingsScreen:
/// Story language (English / Jamaican Patois), Sound (Narration,
/// Words on screen, Sound effects), Progress (completed count + Start Over),
/// About. Back button in the header returns to the hero list.
public struct SettingsView: View {
    @Environment(HeroRepository.self) private var repository
    @Environment(AppRouter.self) private var router
    @State private var showResetAlert = false

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header

                // Story language
                SectionHeaderView(emoji: "🗣️", title: "Story language")
                VStack(spacing: 10) {
                    languageOption(label: "English", language: .english)
                    languageOption(label: "Jamaican Patois", language: .patois)
                }
                .padding(16)
                .frame(maxWidth: .infinity)
                .background(Color.themeSurface)
                .clipShape(RoundedRectangle(cornerRadius: 20))

                // Sound
                SectionHeaderView(emoji: "🔊", title: "Sound")
                VStack(spacing: 0) {
                    ToggleRow(
                        title: "Narration",
                        subtitle: "Read stories aloud",
                        value: Binding(
                            get: { repository.narrationEnabled },
                            set: { repository.setNarrationEnabled($0) }
                        )
                    )
                    ToggleRow(
                        title: "Words on screen",
                        subtitle: "Show read-along captions",
                        value: Binding(
                            get: { repository.captionsEnabled },
                            set: { repository.setCaptionsEnabled($0) }
                        )
                    )
                    ToggleRow(
                        title: "Sound effects",
                        subtitle: "Celebration sounds",
                        value: Binding(
                            get: { repository.soundEffectsEnabled },
                            set: { repository.setSoundEffectsEnabled($0) }
                        )
                    )
                }
                .padding(8)
                .frame(maxWidth: .infinity)
                .background(Color.themeSurface)
                .clipShape(RoundedRectangle(cornerRadius: 20))

                // Progress
                SectionHeaderView(emoji: "🏅", title: "Progress")
                VStack(alignment: .leading, spacing: 14) {
                    Text("\(repository.progress.completedCount) of \(repository.progress.totalCount) hero stories completed")
                        .font(.heroBodyLarge)
                        .foregroundStyle(Color.themeOnSurface)
                    KidOutlinedButton(text: "Start Over", emoji: "🔄") { showResetAlert = true }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.themeSurface)
                .clipShape(RoundedRectangle(cornerRadius: 20))

                // About
                SectionHeaderView(emoji: "ℹ️", title: "About")
                VStack(alignment: .leading, spacing: 10) {
                    Text("Heroes of Jamaica teaches children ages 4-6 about the seven National Heroes and Heroine of Jamaica.")
                        .font(.heroBodyMedium)
                        .foregroundStyle(Color.themeOnSurfaceVariant)
                    Text("No ads. No tracking. No internet needed. All progress stays on this device.")
                        .font(.heroBodyMedium.weight(.bold))
                        .foregroundStyle(Color.heroGreen)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.themeSurface)
                .clipShape(RoundedRectangle(cornerRadius: 20))

                Spacer(minLength: 24)
            }
            .padding(20)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .background(Color.themeBackground)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .alert("Start over?", isPresented: $showResetAlert) {
            Button("Keep badges", role: .cancel) {}
            Button("Yes, clear", role: .destructive) { repository.resetProgress() }
        } message: {
            Text("This will clear every badge your child has earned.")
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Button { router.pop() } label: {
                Text("←")
                    .font(.system(size: 26, weight: .bold))
                    .frame(width: 52, height: 52)
                    .background(Color.themeSurfaceVariant)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")

            Text("Grown-Up Settings")
                .font(.heroHeadlineMedium.weight(.black))
                .foregroundStyle(Color.themeOnBackground)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.top, 16)
    }

    private func languageOption(label: String, language: StoryLanguage) -> some View {
        let selected = repository.language == language
        return Button { repository.setLanguage(language) } label: {
            HStack(spacing: 12) {
                Text(selected ? "✅" : "⭕")
                    .font(.system(size: 20))
                Text(label)
                    .font(.heroTitleMedium.weight(.bold))
                    .foregroundStyle(selected ? Color.white : Color.themeOnSurfaceVariant)
                Spacer()
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(selected ? Color.heroGreen : Color.themeSurfaceVariant)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityValue(selected ? "Selected" : "")
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }

    private func ToggleRow(title: String, subtitle: String, value: Binding<Bool>) -> some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.heroTitleMedium)
                    .foregroundStyle(Color.themeOnSurface)
                Text(subtitle)
                    .font(.heroBodyMedium)
                    .foregroundStyle(Color.themeOnSurfaceVariant)
            }
            Spacer()
            Toggle(title, isOn: value)
                .tint(Color.heroGreen)
                .labelsHidden()
                .accessibilityLabel(title)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 10)
    }
}
