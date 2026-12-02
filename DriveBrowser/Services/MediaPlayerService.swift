import Foundation
import AVFoundation
import AVKit
import Combine
import MediaPlayer

struct MediaTrackOption: Identifiable, Hashable {
    let id: String
    let displayName: String
    let mediaCharacteristic: AVMediaCharacteristic
    let index: Int
}

@MainActor
final class MediaPlayerService: ObservableObject {
    static let shared = MediaPlayerService()

    @Published var player: AVPlayer?
    @Published var currentURL: URL?
    @Published var title: String = "Media"
    @Published var isPlaying = false
    @Published var statusMessage: String?
    @Published var allowsExternalPlayback = true
    @Published var playlist: [PlaylistEntry] = []
    @Published var subtitleOptions: [MediaTrackOption] = []
    @Published var audioOptions: [MediaTrackOption] = []
    @Published var selectedSubtitleID: String?
    @Published var selectedAudioID: String?
    @Published var currentTime: Double = 0
    @Published var duration: Double = 0
    @Published var isPictureInPicturePossible = false

    private var endObserver: NSObjectProtocol?
    private var statusCancellable: AnyCancellable?
    private var timeObserver: Any?
    private var pipController: AVPictureInPictureController?

    private init() {
        configureAudioSession()
        setupRemoteCommands()
    }

    func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .moviePlayback, options: [.allowAirPlay, .allowBluetooth])
            try session.setActive(true)
        } catch {
            statusMessage = error.localizedDescription
        }
    }

    func load(url: URL, title: String? = nil) {
        tearDownPlayer()
        self.title = title ?? url.lastPathComponent
        currentURL = url

        let item = AVPlayerItem(url: url)
        let newPlayer = AVPlayer(playerItem: item)
        newPlayer.allowsExternalPlayback = allowsExternalPlayback
        newPlayer.usesExternalPlaybackWhileExternalScreenIsActive = true
        player = newPlayer
        refreshTracks(from: item)
        attachTimeObserver(to: newPlayer)

        statusCancellable = item.publisher(for: \.status)
            .receive(on: RunLoop.main)
            .sink { [weak self] status in
                guard let self else { return }
                switch status {
                case .readyToPlay:
                    self.statusMessage = nil
                    self.duration = item.duration.seconds.isFinite ? item.duration.seconds : 0
                    self.refreshTracks(from: item)
                case .failed:
                    self.statusMessage = item.error?.localizedDescription ?? String(localized: "player.loadFailed")
                default:
                    break
                }
            }

        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.isPlaying = false
                self?.updateNowPlaying(isPlaying: false)
                self?.playNextInPlaylistIfAvailable()
            }
        }

        play()
    }

    func loadAuthorizedIPTVPlaylist(from url: URL) async {
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let text = String(data: data, encoding: .utf8) else {
                statusMessage = String(localized: "player.playlistInvalid")
                return
            }
            let streams = Self.parseM3U(text)
            playlist = streams
            guard let first = streams.first else {
                statusMessage = String(localized: "player.playlistEmpty")
                return
            }
            load(url: first.url, title: first.title)
        } catch {
            statusMessage = error.localizedDescription
        }
    }

    func playPlaylistEntry(_ entry: PlaylistEntry) {
        load(url: entry.url, title: entry.title)
    }

    func play() {
        player?.play()
        isPlaying = true
        updateNowPlaying(isPlaying: true)
    }

    func pause() {
        player?.pause()
        isPlaying = false
        updateNowPlaying(isPlaying: false)
    }

    func toggle() {
        isPlaying ? pause() : play()
    }

    func stop() {
        pause()
        tearDownPlayer()
        currentURL = nil
        clearNowPlaying()
    }

    func seek(to seconds: Double) {
        let time = CMTime(seconds: seconds, preferredTimescale: 600)
        player?.seek(to: time)
    }

    func setVolume(_ value: Float) {
        player?.volume = max(0, min(1, value))
    }

    func selectSubtitle(id: String?) {
        selectedSubtitleID = id
        guard let item = player?.currentItem else { return }
        if id == nil {
            item.asset.mediaSelectionGroup(forMediaCharacteristic: .legible).map {
                item.select(nil, in: $0)
            }
            return
        }
        guard let option = subtitleOptions.first(where: { $0.id == id }) else { return }
        apply(option: option, on: item)
    }

    func selectAudio(id: String) {
        selectedAudioID = id
        guard let item = player?.currentItem,
              let option = audioOptions.first(where: { $0.id == id }) else { return }
        apply(option: option, on: item)
    }

    func startPictureInPicture(playerLayer: AVPlayerLayer) {
        guard AVPictureInPictureController.isPictureInPictureSupported() else {
            statusMessage = String(localized: "player.pipUnsupported")
            return
        }
        pipController = AVPictureInPictureController(playerLayer: playerLayer)
        isPictureInPicturePossible = pipController?.isPictureInPicturePossible ?? false
        pipController?.startPictureInPicture()
    }

    private func apply(option: MediaTrackOption, on item: AVPlayerItem) {
        guard let group = item.asset.mediaSelectionGroup(forMediaCharacteristic: option.mediaCharacteristic),
              option.index < group.options.count else { return }
        item.select(group.options[option.index], in: group)
    }

    private func refreshTracks(from item: AVPlayerItem) {
        let asset = item.asset
        subtitleOptions = Self.trackOptions(asset: asset, characteristic: .legible, prefix: "sub")
        audioOptions = Self.trackOptions(asset: asset, characteristic: .audible, prefix: "aud")
        if selectedSubtitleID == nil {
            selectedSubtitleID = subtitleOptions.first?.id
        }
        if selectedAudioID == nil {
            selectedAudioID = audioOptions.first?.id
        }
    }

    private static func trackOptions(
        asset: AVAsset,
        characteristic: AVMediaCharacteristic,
        prefix: String
    ) -> [MediaTrackOption] {
        guard let group = asset.mediaSelectionGroup(forMediaCharacteristic: characteristic) else { return [] }
        return group.options.enumerated().map { index, option in
            MediaTrackOption(
                id: "\(prefix)-\(index)",
                displayName: option.displayName,
                mediaCharacteristic: characteristic,
                index: index
            )
        }
    }

    private func attachTimeObserver(to player: AVPlayer) {
        let interval = CMTime(seconds: 0.5, preferredTimescale: 600)
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            Task { @MainActor in
                self?.currentTime = time.seconds.isFinite ? time.seconds : 0
                if let duration = player.currentItem?.duration.seconds, duration.isFinite {
                    self?.duration = duration
                }
                self?.updateNowPlaying(isPlaying: self?.isPlaying ?? false)
            }
        }
    }

    private func playNextInPlaylistIfAvailable() {
        guard let currentURL,
              let index = playlist.firstIndex(where: { $0.url == currentURL }),
              index + 1 < playlist.count else { return }
        let next = playlist[index + 1]
        load(url: next.url, title: next.title)
    }

    private func tearDownPlayer() {
        pause()
        if let timeObserver, let player {
            player.removeTimeObserver(timeObserver)
        }
        timeObserver = nil
        if let endObserver {
            NotificationCenter.default.removeObserver(endObserver)
        }
        endObserver = nil
        statusCancellable = nil
        pipController = nil
        player?.replaceCurrentItem(with: nil)
        player = nil
        subtitleOptions = []
        audioOptions = []
        currentTime = 0
        duration = 0
    }

    private func setupRemoteCommands() {
        let center = MPRemoteCommandCenter.shared()
        center.playCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.play() }
            return .success
        }
        center.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.pause() }
            return .success
        }
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.toggle() }
            return .success
        }
        center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let event = event as? MPChangePlaybackPositionCommandEvent else { return .commandFailed }
            Task { @MainActor in self?.seek(to: event.positionTime) }
            return .success
        }
    }

    private func updateNowPlaying(isPlaying: Bool) {
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: title,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPMediaItemPropertyPlaybackDuration: duration
        ]
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    private func clearNowPlaying() {
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }

    struct PlaylistEntry: Identifiable, Hashable {
        let id = UUID()
        let title: String
        let url: URL
    }

    static func parseM3U(_ text: String) -> [PlaylistEntry] {
        var results: [PlaylistEntry] = []
        var pendingTitle = "Stream"
        for rawLine in text.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.hasPrefix("#EXTINF:") {
                if let comma = line.lastIndex(of: ",") {
                    let name = String(line[line.index(after: comma)...]).trimmingCharacters(in: .whitespaces)
                    if !name.isEmpty { pendingTitle = name }
                }
            } else if line.hasPrefix("#") || line.isEmpty {
                continue
            } else if let url = URL(string: line), url.scheme == "http" || url.scheme == "https" {
                results.append(PlaylistEntry(title: pendingTitle, url: url))
                pendingTitle = "Stream"
            }
        }
        return results
    }
}
