import SwiftUI
import SwiftData

/// À placer dans le WindowGroup de RaChord à la place de RootView().
struct RaChordLaunchView: View {
    @State private var showsSplash = true
    @State private var showsProfile = false

    var body: some View {
        if showsSplash {
            RaChordSplashView()
                .task {
                    do {
                        try await Task.sleep(for: .milliseconds(750))
                        showsSplash = false
                    } catch {
                        // La vue a disparu avant la fin du splash.
                    }
                }
        } else {
            RaChordOnboardingGate {
                showsProfile = true
            } content: {
                if showsProfile {
                    NavigationStack {
                        ProfilView()
                            .toolbar {
                                ToolbarItem(placement: .confirmationAction) {
                                    Button("Continuer") {
                                        showsProfile = false
                                    }
                                    .tint(.purpleChord)
                                }
                            }
                    }
                } else {
                    RootView()
                }
            }
        }
    }
}

private struct RaChordSplashView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "music.note")
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(.purpleChord)
                .frame(width: 104, height: 104)
                .background(.yellowChord, in: Circle())
                .accessibilityHidden(true)

            Text("RaChord")
                .font(.custom("Outfit-Bold", size: 48, relativeTo: .largeTitle))
                .foregroundStyle(.primary)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(28)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Image("RaBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .accessibilityHidden(true)
        }
    }
}

#Preview("Splash RaChord") {
    RaChordSplashView()
}

#Preview("Lancement RaChord") {
    RaChordLaunchView()
        .modelContainer(for: [LibraryModel.self, Music.self, Artist.self, SongComment.self], inMemory: true)
}
