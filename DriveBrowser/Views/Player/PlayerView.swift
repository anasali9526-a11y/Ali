import SwiftUI
import AVKit
import UniformTypeIdentifiers

struct PlayerView: View {
    @EnvironmentObject private var media: MediaPlayerService
    @EnvironmentObject private var purchaseManager: PurchaseManager
    @State private var streamURLText = ""
    @State private var showImporter = false
    @State private var volume: Double = 1
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    BrandMark(compact: true)

                    Text("player.title")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(AutomotiveTheme.textPrimary)

                    playerSurface
                    scrubber
                    controls
                    trackPickers

                    Text("player.openStream")
                        .font(.headline)
                        .foregroundStyle(AutomotiveTheme.textPrimary)

                    HStack {
                        TextField("https://…/video.m3u8", text: $streamURLText)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .keyboardType(.URL)
                            .padding(12)
                            .glassCard(cornerRadius: 14)
                        Button("Go") { openStream() }
                            .buttonStyle(.borderedProminent)
                            .tint(AutomotiveTheme.accent)
                    }

                    HStack(spacing: 12) {
                        Button { showImporter = true } label: {
                            Label("player.localFile", systemImage: "folder")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)

                        Button { openAuthorizedPlaylist() } label: {
                            Label("player.iptv", systemImage: "dot.radiowaves.left.and.right")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }

                    if !media.playlist.isEmpty {
                        Text("player.playlist")
                            .font(.headline)
                            .foregroundStyle(AutomotiveTheme.textPrimary)
                        ForEach(media.playlist) { entry in
                            Button {
                                media.playPlaylistEntry(entry)
                            } label: {
                                HStack {
                                    Image(systemName: "play.circle")
                                    VStack(alignment: .leading) {
                                        Text(entry.title).foregroundStyle(AutomotiveTheme.textPrimary)
                                        Text(entry.url.host ?? "")
                                            .font(.caption)
                                            .foregroundStyle(AutomotiveTheme.textSecondary)
                                    }
                                    Spacer()
                                }
                                .padding(12)
                                .glassCard(cornerRadius: 14)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Text("player.iptvDisclaimer")
                        .font(.caption)
                        .foregroundStyle(AutomotiveTheme.textSecondary)

                    if let status = media.statusMessage {
                        Text(status)
                            .font(.footnote)
                            .foregroundStyle(AutomotiveTheme.danger)
                    }
                }
                .padding(20)
            }
            .automotiveBackground()
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.movie, .mpeg4Movie, .audiovisualContent, UTType(filenameExtension: "m3u8") ?? .data, UTType(filenameExtension: "m3u") ?? .data],
                allowsMultipleSelection: false
            ) { result in
                if case .success(let urls) = result, let url = urls.first {
                    let accessed = url.startAccessingSecurityScopedResource()
                    media.load(url: url, title: url.lastPathComponent)
                    if accessed { url.stopAccessingSecurityScopedResource() }
                }
            }
            .sheet(isPresented: $showPaywall) { PaywallView() }
            .onReceive(NotificationCenter.default.publisher(for: .driveBrowserPlayMedia)) { note in
                if let url = note.userInfo?["url"] as? URL {
                    media.load(url: url)
                }
            }
        }
    }

    private var playerSurface: some View {
        Group {
            if let player = media.player {
                VideoPlayer(player: player)
                    .frame(minHeight: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(AutomotiveTheme.glassStroke, lineWidth: 1)
                    )
            } else {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .frame(height: 220)
                    .overlay {
                        VStack(spacing: 8) {
                            Image(systemName: "play.rectangle")
                                .font(.largeTitle)
                            Text("player.empty")
                                .foregroundStyle(AutomotiveTheme.textSecondary)
                        }
                    }
            }
        }
    }

    private var scrubber: some View {
        VStack(spacing: 6) {
            Slider(
                value: Binding(
                    get: { media.currentTime },
                    set: { media.seek(to: $0) }
                ),
                in: 0...max(media.duration, 0.1)
            )
            HStack {
                Text(format(media.currentTime)).font(.caption.monospacedDigit())
                Spacer()
                Text(format(media.duration)).font(.caption.monospacedDigit())
            }
            .foregroundStyle(AutomotiveTheme.textSecondary)
        }
        .padding(.horizontal, 4)
    }

    private var controls: some View {
        VStack(spacing: 12) {
            HStack(spacing: 20) {
                Button { media.toggle() } label: {
                    Image(systemName: media.isPlaying ? "pause.fill" : "play.fill")
                        .font(.title2)
                }
                Button { media.stop() } label: {
                    Image(systemName: "stop.fill")
                        .font(.title2)
                }
                Toggle(isOn: $media.allowsExternalPlayback) {
                    Label("AirPlay", systemImage: "airplayvideo")
                }
                .toggleStyle(.button)
            }
            .foregroundStyle(AutomotiveTheme.textPrimary)

            HStack {
                Image(systemName: "speaker.fill")
                Slider(value: $volume, in: 0...1) { _ in
                    media.setVolume(Float(volume))
                }
                Image(systemName: "speaker.wave.3.fill")
            }
            .foregroundStyle(AutomotiveTheme.textSecondary)
        }
        .padding(14)
        .glassCard(cornerRadius: 18)
    }

    private var trackPickers: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !media.subtitleOptions.isEmpty {
                Text("player.subtitles").font(.subheadline.weight(.semibold)).foregroundStyle(AutomotiveTheme.textPrimary)
                Picker("player.subtitles", selection: Binding(
                    get: { media.selectedSubtitleID ?? "off" },
                    set: { media.selectSubtitle(id: $0 == "off" ? nil : $0) }
                )) {
                    Text("Off").tag("off")
                    ForEach(media.subtitleOptions) { option in
                        Text(option.displayName).tag(option.id)
                    }
                }
                .pickerStyle(.menu)
            }
            if !media.audioOptions.isEmpty {
                Text("player.audio").font(.subheadline.weight(.semibold)).foregroundStyle(AutomotiveTheme.textPrimary)
                Picker("player.audio", selection: Binding(
                    get: { media.selectedAudioID ?? media.audioOptions.first?.id ?? "" },
                    set: { media.selectAudio(id: $0) }
                )) {
                    ForEach(media.audioOptions) { option in
                        Text(option.displayName).tag(option.id)
                    }
                }
                .pickerStyle(.menu)
            }
        }
        .padding(14)
        .glassCard(cornerRadius: 18)
    }

    private func openStream() {
        guard let url = URLRouter.resolve(input: streamURLText, searchEngine: .google) else { return }
        media.load(url: url)
    }

    private func openAuthorizedPlaylist() {
        guard FeatureGate.canUseIPTV(isPro: purchaseManager.isPro) else {
            showPaywall = true
            return
        }
        guard let url = URL(string: streamURLText.trimmingCharacters(in: .whitespacesAndNewlines)),
              url.scheme == "http" || url.scheme == "https" else {
            media.statusMessage = String(localized: "player.playlistNeedURL")
            return
        }
        Task { await media.loadAuthorizedIPTVPlaylist(from: url) }
    }

    private func format(_ seconds: Double) -> String {
        guard seconds.isFinite else { return "0:00" }
        let total = Int(seconds)
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
