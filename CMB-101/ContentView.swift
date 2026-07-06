import Accelerate
import AVFoundation
import AVKit
import SwiftUI
import WebKit

struct ContentView: View {
    @State private var selectedPageID = CombinedPage.all.first?.id

    var body: some View {
        NavigationSplitView {
            List(CombinedPage.all, selection: $selectedPageID) { page in
                VStack(alignment: .leading, spacing: 4) {
                    Text(page.eyebrow.uppercased())
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.secondaryMutedText)

                    Text(page.title)
                        .font(.headline)
                        .foregroundStyle(.white)
                }
                .padding(.vertical, 6)
                .tag(page.id)
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.backgroundTop)
            .navigationTitle("CMB-101")
        } detail: {
            VStack(spacing: 0) {
                currentPageView
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .id(currentPage.id)
                    .tint(AppTheme.accent)

                HStack {
                    Button("Previous") {
                        selectPreviousPage()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.extraLarge)
                    .font(.title3.weight(.semibold))
                    .padding(.horizontal, 6)
                    .tint(.white)
                    .disabled(previousPage == nil)

                    Spacer()

                    Text("Page \(currentIndex + 1) of \(CombinedPage.all.count)")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(AppTheme.mutedText)

                    Spacer()

                    Button(nextButtonTitle) {
                        selectNextPage()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.extraLarge)
                    .font(.title3.weight(.semibold))
                    .padding(.horizontal, 6)
                    .tint(AppTheme.accent)
                }
                .padding(.horizontal, 36)
                .padding(.vertical, 22)
                .background(AppTheme.backgroundBottom)
            }
            .background(AppTheme.pageBackground.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(currentPage.title)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(AppTheme.accent)
                        .lineLimit(1)
                }
            }
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .navigationSplitViewStyle(.balanced)
        .tint(AppTheme.accent)
    }

    private var currentPage: CombinedPage {
        CombinedPage.all.first { $0.id == selectedPageID } ?? CombinedPage.all[0]
    }

    private var currentIndex: Int {
        CombinedPage.all.firstIndex(of: currentPage) ?? 0
    }

    private var previousPage: CombinedPage? {
        guard CombinedPage.all.indices.contains(currentIndex - 1) else {
            return nil
        }

        return CombinedPage.all[currentIndex - 1]
    }

    private var nextPage: CombinedPage? {
        guard CombinedPage.all.indices.contains(currentIndex + 1) else {
            return nil
        }

        return CombinedPage.all[currentIndex + 1]
    }

    private var nextButtonTitle: String {
        nextPage == nil ? "Back to start" : "Next"
    }

    private func selectPreviousPage() {
        selectedPageID = previousPage?.id
    }

    private func selectNextPage() {
        selectedPageID = nextPage?.id ?? CombinedPage.all.first?.id
    }

    @ViewBuilder
    private var currentPageView: some View {
        switch currentPage.kind {
        case .cmb(let section):
            SectionDetailView(section: section)
        case .sound(let page):
            SoundPageView(page: page)
        }
    }
}

private struct CombinedPage: Identifiable, Hashable {
    enum Kind: Hashable {
        case cmb(CMBSection)
        case sound(SoundDemoPage)
    }

    let id: String
    let eyebrow: String
    let title: String
    let kind: Kind
}

private enum SoundDemoPage: String, CaseIterable, Hashable {
    case pitchVolume
    case microphoneSpectrum
    case cosmicSoundWaves
    case acousticSpikes
    case powerSpectrum
    case realUniverse

    var eyebrow: String {
        switch self {
        case .pitchVolume:
            return "Sound"
        case .microphoneSpectrum:
            return "Sound"
        case .cosmicSoundWaves:
            return "CMB"
        case .acousticSpikes:
            return "CMB"
        case .powerSpectrum:
            return "CMB"
        case .realUniverse:
            return "Data"
        }
    }

    var title: String {
        switch self {
        case .pitchVolume:
            return "Pitch and Volume"
        case .microphoneSpectrum:
            return "Try It Yourself"
        case .cosmicSoundWaves:
            return "Cosmic Sound Waves"
        case .acousticSpikes:
            return "Acoustic Spikes"
        case .powerSpectrum:
            return "CMB Power Spectrum"
        case .realUniverse:
            return "The Real Universe"
        }
    }
}

private extension CombinedPage {
    static let all: [CombinedPage] = {
        let wobblingIndex = CMBSection.all.firstIndex { $0.id == "wobbling-sheet" } ?? CMBSection.all.count

        let leading = CMBSection.all[..<wobblingIndex].map {
            CombinedPage(id: "cmb-\($0.id)", eyebrow: $0.eyebrow, title: $0.title, kind: .cmb($0))
        }
        let sound = SoundDemoPage.allCases.map {
            CombinedPage(id: "sound-\($0.rawValue)", eyebrow: $0.eyebrow, title: $0.title, kind: .sound($0))
        }
        let trailing = CMBSection.all.dropFirst(wobblingIndex).map {
            CombinedPage(id: "cmb-\($0.id)", eyebrow: $0.eyebrow, title: $0.title, kind: .cmb($0))
        }

        return leading + sound + trailing
    }()
}

enum AppTheme {
    static let accent = Color(red: 0.96, green: 0.55, blue: 0.28)
    static let backgroundTop = Color(red: 0.04, green: 0.08, blue: 0.16)
    static let backgroundBottom = Color(red: 0.10, green: 0.14, blue: 0.24)
    static let panelFill = Color.white.opacity(0.08)
    static let panelStroke = Color.white.opacity(0.14)
    static let mutedText = Color.white.opacity(0.78)
    static let secondaryMutedText = Color.white.opacity(0.64)

    static let pageBackground = LinearGradient(
        colors: [backgroundTop, backgroundBottom],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

private struct SoundPageView: View {
    let page: SoundDemoPage

    @ViewBuilder
    var body: some View {
        switch page {
        case .pitchVolume:
            PitchVolumePage()
        case .microphoneSpectrum:
            MicrophoneSpectrumPage()
        case .cosmicSoundWaves:
            CMBVideoPage()
        case .acousticSpikes:
            SpikeAudioPage()
        case .powerSpectrum:
            CMBClsPage()
        case .realUniverse:
            RealData()
        }
    }
}

private struct SectionDetailView: View {
    let section: CMBSection

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    if usesWideLayout(in: geometry.size) {
                        HStack(alignment: .top, spacing: 24) {
                            copyPanel
                                .frame(maxWidth: 420, alignment: .leading)

                            sectionPanel
                                .frame(maxWidth: .infinity)
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 24) {
                            copyPanel
                            sectionPanel
                        }
                    }
                }
                .frame(minHeight: geometry.size.height - 64, alignment: .top)
                .padding(32)
            }
            .background(AppTheme.pageBackground.ignoresSafeArea())
            .foregroundStyle(.white)
        }
    }

    private func usesWideLayout(in size: CGSize) -> Bool {
        size.width >= 1100 && size.width > size.height
    }

    private var copyPanel: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(section.eyebrow)
                .font(.headline)
                .foregroundStyle(AppTheme.accent)

            Text(section.title)
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)

            Text(section.lead)
                .font(.title3)
                .foregroundStyle(.white)

            if let body = section.body {
                Text(body)
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private var sectionPanel: some View {
        switch section.mediaKind {
        case .radiationExplorer:
            RadiationExplorerPanel(section: section)
        default:
            MediaPanel(section: section)
        }
    }
}

private struct MediaPanel: View {
    let section: CMBSection
    @State private var isCompanionAudioEnabled = true

    var body: some View {
        let compactImageSection = section.id == "intro" || section.id == "e-modes" || section.id == "b-modes"
        let companionAudioURL = section.id == "Thanks" ? bundleMediaURL("media1.mp3") : nil

        VStack(alignment: .leading, spacing: 14) {
            Group {
                switch section.mediaKind {
                case .image:
                    BundleImageView(url: section.mediaURL)
                case .video:
                    if let url = section.mediaURL {
                        LoopingVideoView(
                            url: url,
                            isMuted: true,
                            companionAudioURL: companionAudioURL,
                            isCompanionAudioEnabled: isCompanionAudioEnabled
                        )
                    } else {
                        unavailableView("Video unavailable", systemImage: "video.slash")
                    }
                case .audioVideo:
                    if let url = section.mediaURL {
                        LoopingVideoView(url: url, isMuted: false, companionAudioURL: nil, isCompanionAudioEnabled: false)
                    } else {
                        unavailableView("Video unavailable", systemImage: "video.slash")
                    }
                case .gif:
                    if let url = section.mediaURL {
                        GIFView(url: url)
                    } else {
                        unavailableView("Animation unavailable", systemImage: "sparkles.tv")
                    }
                case .radiationExplorer:
                    EmptyView()
                }
            }
            .frame(height: compactImageSection ? 420 : 420)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
            )

            Text(section.caption)
                .font(.body)
                .foregroundStyle(.white.opacity(0.78))
                .fixedSize(horizontal: false, vertical: true)

            if companionAudioURL != nil {
                Button(action: { isCompanionAudioEnabled.toggle() }) {
                    Label(
                        isCompanionAudioEnabled ? "Mute music" : "Play music",
                        systemImage: isCompanionAudioEnabled ? "speaker.slash.fill" : "speaker.wave.2.fill"
                    )
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                }
                .buttonStyle(.bordered)
                .tint(.white)
            }
        }
        .padding(24)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
    }

    private func unavailableView(_ title: String, systemImage: String) -> some View {
        ContentUnavailableView(title, systemImage: systemImage)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.black.opacity(0.2))
    }
}

private struct RadiationExplorerPanel: View {
    let section: CMBSection

    @State private var ordinaryMatterIndex = 1.0
    @State private var darkMatterIndex = 1.0
    @State private var particleIndex = 1.0

    private let ordinaryMatterValues = ["0.00224", "0.0224", "0.8"]
    private let darkMatterValues = ["0.0", "0.12", "0.8"]
    private let particleValues = ["0.046", "3.05", "6.05"]
    private let ordinaryMatterLabels = ["Less", "Typical", "More"]
    private let darkMatterLabels = ["Less", "Typical", "More"]
    private let particleLabels = ["Fewer", "Typical", "More"]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Group {
                if let url = selectedVideoURL {
                    LoopingVideoView(url: url, isMuted: false, companionAudioURL: nil, isCompanionAudioEnabled: false)
                } else {
                    ContentUnavailableView("Video unavailable", systemImage: "video.slash")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.black.opacity(0.2))
                }
            }
            .frame(minHeight: 420)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
            )

            VStack(alignment: .leading, spacing: 18) {
                SliderRow(
                    title: "Amount of ordinary matter",
                    valueLabel: ordinaryMatterLabels[selectedOrdinaryMatterIndex],
                    value: $ordinaryMatterIndex,
                    minLabel: "Less",
                    maxLabel: "More"
                )
                SliderRow(
                    title: "Amount of dark matter",
                    valueLabel: darkMatterLabels[selectedDarkMatterIndex],
                    value: $darkMatterIndex,
                    minLabel: "Less",
                    maxLabel: "More"
                )
                SliderRow(
                    title: "Number of different particles",
                    valueLabel: particleLabels[selectedParticleIndex],
                    value: $particleIndex,
                    minLabel: "Fewer",
                    maxLabel: "More"
                )
            }

            Text(section.caption)
                .font(.body)
                .foregroundStyle(.white.opacity(0.78))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(24)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
    }

    private var selectedOrdinaryMatterIndex: Int { Int(ordinaryMatterIndex.rounded()) }
    private var selectedDarkMatterIndex: Int { Int(darkMatterIndex.rounded()) }
    private var selectedParticleIndex: Int { Int(particleIndex.rounded()) }

    private var selectedVideoName: String {
        "Videos/bao_mass_2d_radiation_\(ordinaryMatterValues[selectedOrdinaryMatterIndex])_\(darkMatterValues[selectedDarkMatterIndex])_\(particleValues[selectedParticleIndex])_1075.0.mp4"
    }

    private var selectedVideoURL: URL? {
        let parts = selectedVideoName.split(separator: "/", omittingEmptySubsequences: true)
        guard let fileName = parts.last else { return nil }
        let nestedPath = parts.dropLast().joined(separator: "/")
        let subdirectory = nestedPath.isEmpty ? "Media" : "Media/\(nestedPath)"
        return Bundle.main.url(forResource: String(fileName), withExtension: nil, subdirectory: subdirectory)
    }
}

private struct SliderRow: View {
    let title: String
    let valueLabel: String
    @Binding var value: Double
    let minLabel: String
    let maxLabel: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.headline)
                Spacer()
                Text(valueLabel)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.accent)
            }

            Slider(value: $value, in: 0...2, step: 1)
                .tint(AppTheme.accent)

            HStack {
                Text(minLabel)
                Spacer()
                Text(maxLabel)
            }
            .font(.caption)
            .foregroundStyle(.white.opacity(0.7))
        }
    }
}

private struct PageContainer<Content: View>: View {
    let title: String
    let subtitle: String?
    @ViewBuilder let content: Content

    init(title: String, subtitle: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.content = content()
    }

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(title)
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)

                        if let subtitle {
                            Text(subtitle)
                                .font(.title3)
                                .foregroundStyle(AppTheme.mutedText)
                        }
                    }

                    content
                }
                .frame(maxWidth: 860, minHeight: geometry.size.height - 48, alignment: .topLeading)
                .padding(24)
                .background(AppTheme.panelFill)
                .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .stroke(AppTheme.panelStroke, lineWidth: 1)
                )
                .padding(.horizontal, 28)
                .padding(.vertical, 24)
            }
            .background(AppTheme.pageBackground.ignoresSafeArea())
            .foregroundStyle(.white)
        }
    }
}

private struct PitchVolumePage: View {
    @StateObject private var toneGenerator = ToneGenerator()
    @State private var pitch = 440.0
    @State private var volume = 0.45
    @State private var pendingPlayback: DispatchWorkItem?

    private var pitchBins: [Double] {
        var bins = Array(repeating: 0.0, count: 18)
        bins[selectedBin] = volume
        return bins
    }

    private var selectedBin: Int {
        let normalized = (pitch - 120) / (1_200 - 120)
        return max(0, min(17, Int(round(normalized * 17))))
    }

    var body: some View {
        PageContainer(
            title: "Pitch and Volume",
            subtitle: "How squeaky and noisy things are!"
        ) {
            VStack(alignment: .leading, spacing: 18) {
                Text("We are all familiar with pitch and volume for sounds around us. Scientifically, pitch is called frequency and volume is amplitude. We use plots of frequency against amplitude to study signals, and those plots are called spectra.")
                    .font(.body)

                SpectrumBarChart(
                    values: pitchBins,
                    barColor: .teal,
                    xAxisLabel: "Pitch / Frequency",
                    yAxisLabel: "Volume / Amplitude",
                    highlightedIndex: selectedBin,
                    minimumBarHeight: 0,
                    maxReferenceValue: 1.0
                )
                .frame(height: 360)

                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Pitch")
                                .font(.headline)
                            Spacer()
                            Text("\(Int(pitch)) Hz")
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                        }
                        Slider(value: $pitch, in: 120...1_200)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Volume")
                                .font(.headline)
                            Spacer()
                            Text("\(Int(volume * 100))%")
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                        }
                        Slider(value: $volume, in: 0.05...1.0)
                    }
                }

                Text("Move either slider to place a bar on the graph and hear a short tone with the matching pitch and loudness.")
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear {
            schedulePreview()
        }
        .onDisappear {
            pendingPlayback?.cancel()
            toneGenerator.stop()
        }
        .onChange(of: pitch) { _, _ in
            schedulePreview()
        }
        .onChange(of: volume) { _, _ in
            schedulePreview()
        }
    }

    private func schedulePreview() {
        pendingPlayback?.cancel()
        let workItem = DispatchWorkItem {
            toneGenerator.playPreview(frequency: pitch, volume: volume)
        }
        pendingPlayback = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05, execute: workItem)
    }
}

private struct MicrophoneSpectrumPage: View {
    @StateObject private var analyzer = MicrophoneSpectrumAnalyzer()
    @State private var showsSpectrogram = false

    private let axisTicks: [SpectrumBarChart.AxisTick] = [
        .init(label: "80", position: 0.0),
        .init(label: "200", position: Self.normalizedLogPosition(for: 200)),
        .init(label: "500", position: Self.normalizedLogPosition(for: 500)),
        .init(label: "1k", position: Self.normalizedLogPosition(for: 1_000)),
        .init(label: "2k", position: Self.normalizedLogPosition(for: 2_000)),
        .init(label: "4k", position: 1.0)
    ]
    private let levelTicks: [SpectrumBarChart.AxisTick] = [
        .init(label: "0", position: 1.0),
        .init(label: "-30", position: 2.0 / 3.0),
        .init(label: "-60", position: 1.0 / 3.0),
        .init(label: "-90", position: 0.0)
    ]
    private let colorBarTicks: [SpectrumBarChart.AxisTick] = [
        .init(label: "0", position: 1.0),
        .init(label: "-30", position: 2.0 / 3.0),
        .init(label: "-60", position: 1.0 / 3.0),
        .init(label: "-90", position: 0.0)
    ]

    var body: some View {
        PageContainer(
            title: "Try It Yourself",
            subtitle: "Speak into the microphone and compare your voice to the spectrum display."
        ) {
            VStack(alignment: .leading, spacing: 18) {
                if showsSpectrogram {
                    SpectrogramView(
                        frames: analyzer.spectrogramFrames,
                        xAxisLabel: "Detected Frequency (Hz)",
                        yAxisLabel: "Time (s)",
                        xAxisTicks: axisTicks,
                        yAxisTicks: spectrogramTimeTicks,
                        colorBarTicks: colorBarTicks
                    )
                    .frame(height: 420)
                } else {
                    SpectrumBarChart(
                        values: analyzer.levels,
                        barColor: .pink,
                        xAxisLabel: "Detected Frequency (Hz)",
                        yAxisLabel: "Measured Volume / Amplitude (dBFS)",
                        minimumBarHeight: 0,
                        maxReferenceValue: 1.0,
                        xAxisTicks: axisTicks,
                        yAxisTicks: levelTicks
                    )
                    .frame(height: 420)
                }

                HStack(spacing: 16) {
                    Button(analyzer.isRunning ? "Stop Listening" : "Start Listening") {
                        analyzer.toggle()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)

                    Text(analyzer.isRunning ? "Live microphone analysis is running." : "The app will request microphone access before it starts.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }

                Button(showsSpectrogram ? "Show Spectrum Bars" : "Show Spectrogram") {
                    showsSpectrogram.toggle()
                }
                .buttonStyle(.bordered)
                .controlSize(.large)

                if let errorMessage = analyzer.errorMessage {
                    Text(errorMessage)
                        .font(.headline)
                        .foregroundStyle(.red)
                }
            }
        }
        .onDisappear {
            analyzer.stop()
        }
    }

    private static func normalizedLogPosition(for frequency: Double) -> Double {
        let minFrequency = log10(80.0)
        let maxFrequency = log10(4_000.0)
        return (log10(frequency) - minFrequency) / (maxFrequency - minFrequency)
    }

    private var spectrogramTimeTicks: [SpectrumBarChart.AxisTick] {
        let totalDuration = max(
            Double(max(analyzer.spectrogramFrames.count - 1, 1)) * analyzer.spectrogramFrameDuration,
            0.1
        )

        return [
            .init(label: "0.0", position: 0.0),
            .init(label: String(format: "%.1f", totalDuration / 3.0), position: 1.0 / 3.0),
            .init(label: String(format: "%.1f", 2.0 * totalDuration / 3.0), position: 2.0 / 3.0),
            .init(label: String(format: "%.1f", totalDuration), position: 1.0)
        ]
    }
}

private struct CMBVideoPage: View {
    private let player: AVPlayer? = {
        guard let url = bundleMediaURL("ManyWaves_0.0224_0.12.mp4") else {
            return nil
        }
        return AVPlayer(url: url)
    }()

    var body: some View {
        PageContainer(
            title: "Cosmic Sound Waves",
            subtitle: "The cosmic microwave background is a cosmic symphony!"
        ) {
            Text("The CMB is comprised of many sounds. These sound waves have moved the same distance but with different amplitudes. The video below shows how combining many sound waves leads to the blobby CMB pattern.")
                .font(.body)

            if let player {
                VideoPlayer(player: player)
                    .frame(maxWidth: .infinity, minHeight: 320)
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(AppTheme.panelStroke, lineWidth: 1)
                    )
                    .onAppear {
                        player.seek(to: .zero)
                        player.play()
                    }
            } else {
                Text("The video resource could not be loaded.")
                    .foregroundStyle(.red)
            }

            Text("While this animation adds waves one by one, in our Universe these are all generated at once.")
                .font(.body)
        }
    }
}

private struct SpikeAudioPage: View {
    @StateObject private var audioLibrary = SpikeAudioLibrary()

    var body: some View {
        PageContainer(
            title: "Power Spectrum Peaks",
            subtitle: "Let's apply our spectrum tool to the CMB"
        ) {
            VStack(alignment: .leading, spacing: 18) {
                Text("Let's plot the amplitude of each frequency of the CMB signal.")
                    .font(.headline)

                if let url = bundleMediaURL("cmb_with_chords.png"), let image = UIImage(contentsOfFile: url.path) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: 260)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .overlay {
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(.quaternary, lineWidth: 1)
                        }
                } else {
                    Text("The spikes image could not be loaded.")
                        .foregroundStyle(.red)
                }

                Text("Unlike previous examples, the CMB is not made of a pure tone but instead contains a broad range of frequencies. Below we build up what this could sound like. First we add in the key chords, then the rest of the frequencies.")
                    .font(.body)

                ForEach(audioLibrary.clips) { clip in
                    Button {
                        audioLibrary.toggle(clip: clip)
                    } label: {
                        HStack {
                            Text(clip.title)
                                .font(.headline)
                                .foregroundStyle(.white)

                            Spacer()

                            if audioLibrary.playingClipID == clip.id {
                                Text("Stop")
                                    .font(.headline.weight(.bold))
                                    .foregroundStyle(AppTheme.accent)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .overlay(
                                        Capsule()
                                            .stroke(AppTheme.accent, lineWidth: 1.5)
                                    )
                            } else {
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 32))
                                    .foregroundStyle(AppTheme.accent)
                            }
                        }
                        .padding()
                        .background(AppTheme.panelFill)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(AppTheme.panelStroke, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

@MainActor
private final class SpikeAudioLibrary: NSObject, ObservableObject, @preconcurrency AVAudioPlayerDelegate {
    struct Clip: Identifiable {
        let id = UUID()
        let title: String
        let filename: String
    }

    let clips: [Clip] = [
        .init(title: "The cosmic chords only", filename: "peaks_only.wav"),
        .init(title: "The full cosmic symphony", filename: "log_spectrum.wav"),
    ]

    @Published private(set) var playingClipID: Clip.ID?
    private var player: AVAudioPlayer?

    func toggle(clip: Clip) {
        if playingClipID == clip.id, player?.isPlaying == true {
            stop()
        } else {
            play(clip: clip)
        }
    }

    private func play(clip: Clip) {
        guard let url = bundleMediaURL(clip.filename) else {
            return
        }

        do {
            player?.stop()
            player = try AVAudioPlayer(contentsOf: url)
            player?.delegate = self
            player?.prepareToPlay()
            player?.play()
            playingClipID = clip.id
        } catch {
            player = nil
            playingClipID = nil
        }
    }

    private func stop() {
        player?.stop()
        player = nil
        playingClipID = nil
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        playingClipID = nil
        self.player = nil
    }
}

private struct CMBClsPage: View {
    private let player: AVPlayer? = {
        guard let url = bundleMediaURL("spectraOnly.mp4") else {
            return nil
        }
        return AVPlayer(url: url)
    }()

    var body: some View {
        PageContainer(
            title: "Identifying the cosmic orchestra",
            subtitle: "From the pitch and volume of the CMB we can identify its composition!"
        ) {
            if let player {
                VideoPlayer(player: player)
                    .frame(maxWidth: .infinity, minHeight: 320)
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(AppTheme.panelStroke, lineWidth: 1)
                    )
                    .onAppear {
                        player.seek(to: .zero)
                        player.play()
                    }
            } else {
                Text("The video resource could not be loaded.")
                    .foregroundStyle(.red)
            }

            Text("Here we see how the cosmic symphony changes as the composition and age of the Universe change. Turning this around, we can use the pitch and volume of the CMB to identify the composition of the Universe.")
                .font(.body)
                .foregroundStyle(.secondary)
        }
    }
}

private struct RealData: View {
    var body: some View {
        PageContainer(
            title: "The real Universe",
            subtitle: "Finally, how do these ideas measure up to the real Universe?"
        ) {
            VStack(alignment: .leading, spacing: 20) {
                Text("The plot below compares the predictions we have been discussing to real data. The data and theory agree beautifully. This comparison tells us that the Universe is 13.8 billion years old and that dark matter is needed in our models of the Universe.")
                    .font(.body)

                if let url = bundleMediaURL("spectraPlanck.gif") {
                    GIFView(url: url)
                        .frame(maxWidth: .infinity, minHeight: 280)
                        .background(AppTheme.panelFill)
                        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 28, style: .continuous)
                                .stroke(AppTheme.panelStroke, lineWidth: 1)
                        )
                } else {
                    Text("Could not load spectraPlanck.gif from the app bundle.")
                        .font(.body)
                        .foregroundStyle(.red)
                }
            }
        }
    }
}

@MainActor
private final class ToneGenerator: ObservableObject {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var isConfigured = false

    init() {
        configureIfNeeded()
    }

    private func configureIfNeeded() {
        guard !isConfigured else { return }
        engine.attach(player)

        let outputFormat = engine.outputNode.outputFormat(forBus: 0)
        let channelCount = max(1, outputFormat.channelCount)
        let playerFormat = AVAudioFormat(
            standardFormatWithSampleRate: outputFormat.sampleRate,
            channels: channelCount
        )

        engine.connect(player, to: engine.mainMixerNode, format: playerFormat)
        isConfigured = true
    }

    func playPreview(frequency: Double, volume: Double, duration: Double = 0.3) {
        guard frequency > 0, volume > 0 else { return }

        configureIfNeeded()

        do {
            if !engine.isRunning {
                try engine.start()
            }
        } catch {
            return
        }

        let outputFormat = player.outputFormat(forBus: 0)
        let sampleRate = outputFormat.sampleRate
        let channelCount = Int(outputFormat.channelCount)
        let frameCount = AVAudioFrameCount(duration * sampleRate)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: outputFormat, frameCapacity: frameCount) else {
            return
        }

        buffer.frameLength = frameCount
        let angularVelocity = 2.0 * Double.pi * frequency / sampleRate

        if let channelData = buffer.floatChannelData {
            for frame in 0..<Int(frameCount) {
                let envelope = 1.0 - (Double(frame) / Double(frameCount))
                let sample = sin(Double(frame) * angularVelocity) * volume * envelope

                for channel in 0..<channelCount {
                    channelData[channel][frame] = Float(sample)
                }
            }
        }

        player.stop()
        player.scheduleBuffer(buffer, at: nil, options: .interrupts)
        player.play()
    }

    func stop() {
        player.stop()
    }
}

@MainActor
private final class MicrophoneSpectrumAnalyzer: NSObject, ObservableObject {
    @Published var levels: [Double] = Array(repeating: 0, count: 80)
    @Published var spectrogramFrames: [[Double]] = []
    @Published var isRunning = false
    @Published var errorMessage: String?

    private let engine = AVAudioEngine()
    private var fftSetup: FFTSetup?
    private let fftSize = 4096
    private let binCount = 80
    private let spectrogramBinCount = 144
    private let minimumFrequency = 80.0
    private let maximumFrequency = 4_000.0
    private let minimumDecibels = -90.0
    private let spectrogramFrameLimit = 72
    private let spectrogramFrameStride = 2
    private let analysisSampleRate = 44_100.0
    private var smoothedLevels: [Double] = Array(repeating: 0, count: 80)
    private var noiseFloorLevels: [Double] = Array(repeating: 0, count: 80)
    private var processedFrameCount = 0

    var spectrogramFrameDuration: Double {
        Double(fftSize * spectrogramFrameStride) / analysisSampleRate
    }

    deinit {
        if let fftSetup {
            vDSP_destroy_fftsetup(fftSetup)
        }
    }

    func toggle() {
        isRunning ? stop() : requestPermissionAndStart()
    }

    func stop() {
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        engine.reset()
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
        isRunning = false
        levels = Array(repeating: 0, count: binCount)
        spectrogramFrames = []
        processedFrameCount = 0
    }

    private func requestPermissionAndStart() {
        AVAudioApplication.requestRecordPermission { [weak self] granted in
            Task { @MainActor in
                guard let self else { return }
                if granted {
                    self.start()
                } else {
                    self.errorMessage = "Microphone access was denied."
                }
            }
        }
    }

    private func start() {
        errorMessage = nil
        stop()

        let session = AVAudioSession.sharedInstance()

        do {
            try session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .allowBluetoothHFP])
            try session.setPreferredSampleRate(44_100)
            try session.setPreferredIOBufferDuration(0.023)
            if let builtInMic = session.availableInputs?.first(where: { $0.portType == .builtInMic }) {
                try session.setPreferredInput(builtInMic)
            }
            try session.setActive(true)
        } catch {
            errorMessage = "Could not configure microphone input: \(error.localizedDescription)"
            isRunning = false
            return
        }

        let input = engine.inputNode
        let inputFormat = input.inputFormat(forBus: 0)
        guard inputFormat.sampleRate > 0, inputFormat.channelCount > 0 else {
            errorMessage = unavailableMessage(session: session, reason: "invalid input format")
            isRunning = false
            return
        }

        input.removeTap(onBus: 0)
        input.installTap(onBus: 0, bufferSize: AVAudioFrameCount(fftSize), format: inputFormat) { [weak self] buffer, _ in
            self?.process(buffer: buffer)
        }

        do {
            engine.prepare()
            try engine.start()
            isRunning = true
        } catch {
            input.removeTap(onBus: 0)
            errorMessage = unavailableMessage(session: session, reason: error.localizedDescription)
            isRunning = false
        }
    }

    private func unavailableMessage(session: AVAudioSession, reason: String) -> String {
        let routeInputs = session.currentRoute.inputs.map(\.portName).joined(separator: ", ")
        let availableInputs = session.availableInputs?.map(\.portName).joined(separator: ", ") ?? "none"
        let activeInputs = routeInputs.isEmpty ? "none" : routeInputs
        return "Microphone input is not available right now (\(reason)). Active input: \(activeInputs). Available inputs: \(availableInputs)."
    }

    private func process(buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData?[0] else { return }
        let frameCount = min(Int(buffer.frameLength), fftSize)
        guard frameCount > 0 else { return }

        if fftSetup == nil {
            fftSetup = vDSP_create_fftsetup(vDSP_Length(log2(Float(fftSize))), FFTRadix(kFFTRadix2))
        }

        var samples = Array(repeating: Float(0), count: fftSize)
        for index in 0..<frameCount {
            samples[index] = channelData[index]
        }

        var window = Array(repeating: Float(0), count: fftSize)
        vDSP_hann_window(&window, vDSP_Length(fftSize), Int32(vDSP_HANN_NORM))

        var windowed = Array(repeating: Float(0), count: fftSize)
        vDSP_vmul(samples, 1, window, 1, &windowed, 1, vDSP_Length(fftSize))

        var real = Array(repeating: Float(0), count: fftSize / 2)
        var imaginary = Array(repeating: Float(0), count: fftSize / 2)

        real.withUnsafeMutableBufferPointer { realBuffer in
            imaginary.withUnsafeMutableBufferPointer { imaginaryBuffer in
                var splitComplex = DSPSplitComplex(realp: realBuffer.baseAddress!, imagp: imaginaryBuffer.baseAddress!)

                windowed.withUnsafeBufferPointer { windowedBuffer in
                    windowedBuffer.baseAddress!.withMemoryRebound(to: DSPComplex.self, capacity: fftSize / 2) { complexBuffer in
                        vDSP_ctoz(complexBuffer, 2, &splitComplex, 1, vDSP_Length(fftSize / 2))
                    }
                }

                if let fftSetup {
                    vDSP_fft_zrip(fftSetup, &splitComplex, 1, vDSP_Length(log2(Float(fftSize))), FFTDirection(FFT_FORWARD))
                }

                var magnitudes = Array(repeating: Float(0), count: fftSize / 2)
                vDSP_zvmags(&splitComplex, 1, &magnitudes, 1, vDSP_Length(fftSize / 2))
                magnitudes[0] = 0

                let sampleRate = buffer.format.sampleRate
                let minIndex = max(1, Int(floor(minimumFrequency * Double(fftSize) / sampleRate)))
                let maxIndex = min(magnitudes.count - 1, Int(ceil(maximumFrequency * Double(fftSize) / sampleRate)))
                let logMin = log10(minimumFrequency)
                let logMax = log10(maximumFrequency)

                let grouped = (0..<binCount).map { index -> Double in
                    let startRatio = Double(index) / Double(binCount)
                    let endRatio = Double(index + 1) / Double(binCount)
                    let startFrequency = pow(10, logMin + (logMax - logMin) * startRatio)
                    let endFrequency = pow(10, logMin + (logMax - logMin) * endRatio)

                    let start = max(minIndex, Int(floor(startFrequency * Double(fftSize) / sampleRate)))
                    let end = min(maxIndex, Int(ceil(endFrequency * Double(fftSize) / sampleRate)))
                    guard start <= end else { return 0 }

                    let slice = magnitudes[start...end]
                    let mean = slice.reduce(0, +) / Float(slice.count)
                    let amplitude = sqrt(Double(mean)) / (Double(fftSize) * 0.5)
                    return amplitude * 2.0
                }

                DispatchQueue.main.async {
                    self.updateDisplayedLevels(with: grouped)
                }
            }
        }
    }

    private func updateDisplayedLevels(with grouped: [Double]) {
        guard grouped.count == binCount else { return }

        if smoothedLevels.count != binCount {
            smoothedLevels = Array(repeating: 0, count: binCount)
        }
        if noiseFloorLevels.count != binCount {
            noiseFloorLevels = Array(repeating: 0, count: binCount)
        }

        for index in grouped.indices {
            let currentValue = grouped[index]
            let floorAttack = currentValue < noiseFloorLevels[index] ? 0.28 : 0.006
            noiseFloorLevels[index] += (currentValue - noiseFloorLevels[index]) * floorAttack

            let reducedValue = max(1e-9, currentValue - noiseFloorLevels[index] * 1.12)
            let smoothing = reducedValue > smoothedLevels[index] ? 0.82 : 0.5
            smoothedLevels[index] += (reducedValue - smoothedLevels[index]) * smoothing
        }

        let normalizedLevels = smoothedLevels.map(normalizedLevel(for:))
        levels = normalizedLevels

        processedFrameCount += 1
        if processedFrameCount.isMultiple(of: spectrogramFrameStride) {
            let spectrogramLevels = resampled(normalizedLevels, to: spectrogramBinCount)
            spectrogramFrames.append(spectrogramLevels)
            if spectrogramFrames.count > spectrogramFrameLimit {
                spectrogramFrames.removeFirst(spectrogramFrames.count - spectrogramFrameLimit)
            }
        }
    }

    private func normalizedLevel(for amplitude: Double) -> Double {
        let decibels = 20.0 * log10(max(amplitude, 1e-9))
        let clamped = min(0.0, max(minimumDecibels, decibels))
        return (clamped - minimumDecibels) / abs(minimumDecibels)
    }

    private func resampled(_ values: [Double], to targetCount: Int) -> [Double] {
        guard !values.isEmpty, targetCount > 0 else { return [] }
        guard values.count != targetCount else { return values }

        let sourceLast = Double(values.count - 1)
        let targetLast = max(Double(targetCount - 1), 1)

        return (0..<targetCount).map { index in
            let position = Double(index) * sourceLast / targetLast
            let lowerIndex = Int(position.rounded(.down))
            let upperIndex = min(lowerIndex + 1, values.count - 1)
            let fraction = position - Double(lowerIndex)
            return values[lowerIndex] * (1 - fraction) + values[upperIndex] * fraction
        }
    }
}

private struct SpectrumBarChart: View {
    struct AxisTick: Identifiable {
        let id = UUID()
        let label: String
        let position: Double
    }

    let values: [Double]
    let barColor: Color
    let xAxisLabel: String
    let yAxisLabel: String
    let highlightedIndex: Int?
    let minimumBarHeight: CGFloat
    let maxReferenceValue: Double?
    let xAxisTicks: [AxisTick]
    let yAxisTicks: [AxisTick]

    init(
        values: [Double],
        barColor: Color = .blue,
        xAxisLabel: String = "Frequency / Pitch",
        yAxisLabel: String = "Amplitude / Volume",
        highlightedIndex: Int? = nil,
        minimumBarHeight: CGFloat = 4,
        maxReferenceValue: Double? = nil,
        xAxisTicks: [AxisTick] = [],
        yAxisTicks: [AxisTick] = []
    ) {
        self.values = values
        self.barColor = barColor
        self.xAxisLabel = xAxisLabel
        self.yAxisLabel = yAxisLabel
        self.highlightedIndex = highlightedIndex
        self.minimumBarHeight = minimumBarHeight
        self.maxReferenceValue = maxReferenceValue
        self.xAxisTicks = xAxisTicks
        self.yAxisTicks = yAxisTicks
    }

    var body: some View {
        GeometryReader { geometry in
            let maxValue = max(maxReferenceValue ?? (values.max() ?? 1.0), 0.01)
            let plotHeight = geometry.size.height - 132
            let xAxisPosition = geometry.size.height - 20
            let yAxisPosition = geometry.size.height / 2
            let plotRect = CGRect(
                x: 60,
                y: 20,
                width: geometry.size.width - 90,
                height: geometry.size.height - 92
            )

            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(AppTheme.panelFill)

                Path { path in
                    path.move(to: CGPoint(x: plotRect.minX, y: plotRect.maxY))
                    path.addLine(to: CGPoint(x: plotRect.maxX, y: plotRect.maxY))
                    path.move(to: CGPoint(x: plotRect.minX, y: plotRect.maxY))
                    path.addLine(to: CGPoint(x: plotRect.minX, y: plotRect.minY))
                }
                .stroke(AppTheme.panelStroke, lineWidth: 2)

                ForEach(yAxisTicks) { tick in
                    let tickY = plotRect.maxY - plotRect.height * tick.position

                    Path { path in
                        path.move(to: CGPoint(x: plotRect.minX - 6, y: tickY))
                        path.addLine(to: CGPoint(x: plotRect.maxX, y: tickY))
                    }
                    .stroke(AppTheme.panelStroke.opacity(0.55), style: StrokeStyle(lineWidth: 1, dash: [5, 5]))

                    Text(tick.label)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryMutedText)
                        .position(x: 34, y: tickY)
                }

                HStack(alignment: .bottom, spacing: 6) {
                    ForEach(Array(values.enumerated()), id: \.offset) { index, value in
                        let normalizedHeight = CGFloat(value / maxValue) * plotHeight
                        barView(
                            height: value > 0 ? max(minimumBarHeight, normalizedHeight) : 0,
                            isHighlighted: index == highlightedIndex
                        )
                    }
                }
                .padding(.leading, 72)
                .padding(.trailing, 26)
                .padding(.top, 24)
                .padding(.bottom, 76)

                ForEach(xAxisTicks) { tick in
                    let tickX = plotRect.minX + plotRect.width * tick.position

                    Path { path in
                        path.move(to: CGPoint(x: tickX, y: plotRect.maxY))
                        path.addLine(to: CGPoint(x: tickX, y: plotRect.maxY + 6))
                    }
                    .stroke(AppTheme.panelStroke, lineWidth: 1)

                    Text(tick.label)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryMutedText)
                        .position(x: tickX, y: plotRect.maxY + 16)
                }

                Text(xAxisLabel)
                    .font(.callout.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryMutedText)
                    .position(x: geometry.size.width / 2, y: xAxisPosition)

                Text(yAxisLabel)
                    .font(.callout.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryMutedText)
                    .rotationEffect(.degrees(-90))
                    .position(x: 18, y: yAxisPosition)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(AppTheme.panelStroke, lineWidth: 1)
            )
        }
        .frame(minHeight: 300)
    }

    @ViewBuilder
    private func barView(height: CGFloat, isHighlighted: Bool) -> some View {
        VStack {
            Spacer()
            if height > 0 {
                RoundedRectangle(cornerRadius: 6)
                    .fill(isHighlighted ? AnyShapeStyle(.orange) : AnyShapeStyle(barColor.gradient))
                    .frame(height: height)
            } else {
                Color.clear
                    .frame(height: 0)
            }
        }
    }
}

private struct SpectrogramView: View {
    let frames: [[Double]]
    let xAxisLabel: String
    let yAxisLabel: String
    let xAxisTicks: [SpectrumBarChart.AxisTick]
    let yAxisTicks: [SpectrumBarChart.AxisTick]
    let colorBarTicks: [SpectrumBarChart.AxisTick]

    init(
        frames: [[Double]],
        xAxisLabel: String = "Detected Frequency (Hz)",
        yAxisLabel: String = "Time (s)",
        xAxisTicks: [SpectrumBarChart.AxisTick] = [],
        yAxisTicks: [SpectrumBarChart.AxisTick] = [],
        colorBarTicks: [SpectrumBarChart.AxisTick] = []
    ) {
        self.frames = frames
        self.xAxisLabel = xAxisLabel
        self.yAxisLabel = yAxisLabel
        self.xAxisTicks = xAxisTicks
        self.yAxisTicks = yAxisTicks
        self.colorBarTicks = colorBarTicks
    }

    var body: some View {
        GeometryReader { geometry in
            let plotRect = CGRect(
                x: 68,
                y: 20,
                width: geometry.size.width - 152,
                height: geometry.size.height - 92
            )
            let colorBarRect = CGRect(
                x: geometry.size.width - 60,
                y: plotRect.minY,
                width: 18,
                height: plotRect.height
            )

            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(AppTheme.panelFill)

                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.black.opacity(0.16))
                    .frame(width: plotRect.width, height: plotRect.height)
                    .position(x: plotRect.midX, y: plotRect.midY)

                Canvas { context, _ in
                    drawSpectrogram(in: plotRect, context: &context)
                }

                Path { path in
                    path.move(to: CGPoint(x: plotRect.minX, y: plotRect.maxY))
                    path.addLine(to: CGPoint(x: plotRect.maxX, y: plotRect.maxY))
                    path.move(to: CGPoint(x: plotRect.minX, y: plotRect.maxY))
                    path.addLine(to: CGPoint(x: plotRect.minX, y: plotRect.minY))
                }
                .stroke(AppTheme.panelStroke, lineWidth: 2)

                ForEach(yAxisTicks) { tick in
                    let tickY = plotRect.maxY - plotRect.height * tick.position

                    Path { path in
                        path.move(to: CGPoint(x: plotRect.minX - 6, y: tickY))
                        path.addLine(to: CGPoint(x: plotRect.maxX, y: tickY))
                    }
                    .stroke(AppTheme.panelStroke.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [5, 5]))

                    Text(tick.label)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryMutedText)
                        .position(x: 36, y: tickY)
                }

                ForEach(xAxisTicks) { tick in
                    let tickX = plotRect.minX + plotRect.width * tick.position

                    Path { path in
                        path.move(to: CGPoint(x: tickX, y: plotRect.maxY))
                        path.addLine(to: CGPoint(x: tickX, y: plotRect.maxY + 6))
                    }
                    .stroke(AppTheme.panelStroke, lineWidth: 1)

                    Text(tick.label)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryMutedText)
                        .position(x: tickX, y: plotRect.maxY + 16)
                }

                colorBar(in: colorBarRect)

                Text(xAxisLabel)
                    .font(.callout.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryMutedText)
                    .position(x: geometry.size.width / 2, y: geometry.size.height - 20)

                Text(yAxisLabel)
                    .font(.callout.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryMutedText)
                    .rotationEffect(.degrees(-90))
                    .position(x: 18, y: geometry.size.height / 2)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(AppTheme.panelStroke, lineWidth: 1)
            )
        }
        .frame(minHeight: 300)
    }

    private func drawSpectrogram(in plotRect: CGRect, context: inout GraphicsContext) {
        let frameCount = max(frames.count, 1)
        let binCount = max(frames.first?.count ?? 0, 1)
        let cellWidth = plotRect.width / CGFloat(binCount)
        let cellHeight = plotRect.height / CGFloat(frameCount)

        for (frameIndex, frame) in frames.enumerated() {
            let nextFrame = frameIndex + 1 < frames.count ? frames[frameIndex + 1] : frame

            for (binIndex, level) in frame.enumerated() {
                let x = plotRect.minX + (CGFloat(binIndex) + 0.5) * cellWidth
                let y = plotRect.minY + (CGFloat(frameIndex) + 0.5) * cellHeight
                let lowerBlend = nextFrame.indices.contains(binIndex) ? nextFrame[binIndex] : level
                let blendedLevel = level * 0.68 + lowerBlend * 0.32
                let rect = CGRect(
                    x: x - cellWidth * 0.5,
                    y: y - cellHeight * 0.5 - 0.25,
                    width: cellWidth + 0.75,
                    height: cellHeight + 1.25
                )
                context.fill(
                    Path(roundedRect: rect, cornerRadius: min(cellWidth, cellHeight) * 0.2),
                    with: .color(color(for: blendedLevel))
                )
            }
        }
    }

    @ViewBuilder
    private func colorBar(in rect: CGRect) -> some View {
        let gradient = LinearGradient(
            colors: stride(from: 1.0, through: 0.0, by: -0.1).map { color(for: $0) },
            startPoint: .top,
            endPoint: .bottom
        )

        RoundedRectangle(cornerRadius: 10)
            .fill(gradient)
            .frame(width: rect.width, height: rect.height)
            .position(x: rect.midX, y: rect.midY)

        RoundedRectangle(cornerRadius: 10)
            .stroke(AppTheme.panelStroke, lineWidth: 1)
            .frame(width: rect.width, height: rect.height)
            .position(x: rect.midX, y: rect.midY)

        ForEach(colorBarTicks) { tick in
            let tickY = rect.maxY - rect.height * tick.position

            Path { path in
                path.move(to: CGPoint(x: rect.maxX + 4, y: tickY))
                path.addLine(to: CGPoint(x: rect.maxX + 10, y: tickY))
            }
            .stroke(AppTheme.panelStroke, lineWidth: 1)

            Text(tick.label)
                .font(.caption2.weight(.medium))
                .foregroundStyle(AppTheme.secondaryMutedText)
                .position(x: rect.maxX + 28, y: tickY)
        }
    }

    private func color(for normalizedLevel: Double) -> Color {
        let clamped = min(max(normalizedLevel, 0), 1)

        if clamped < 0.25 {
            return blend(from: Color(red: 0.02, green: 0.05, blue: 0.18), to: Color(red: 0.07, green: 0.34, blue: 0.63), progress: clamped / 0.25)
        }
        if clamped < 0.5 {
            return blend(from: Color(red: 0.07, green: 0.34, blue: 0.63), to: Color(red: 0.04, green: 0.74, blue: 0.72), progress: (clamped - 0.25) / 0.25)
        }
        if clamped < 0.75 {
            return blend(from: Color(red: 0.04, green: 0.74, blue: 0.72), to: Color(red: 0.98, green: 0.78, blue: 0.23), progress: (clamped - 0.5) / 0.25)
        }

        return blend(from: Color(red: 0.98, green: 0.78, blue: 0.23), to: Color(red: 0.98, green: 0.33, blue: 0.20), progress: (clamped - 0.75) / 0.25)
    }

    private func blend(from start: Color, to end: Color, progress: Double) -> Color {
        let clamped = min(max(progress, 0), 1)
        let startComponents = UIColor(start).cgColor.components ?? [0, 0, 0, 1]
        let endComponents = UIColor(end).cgColor.components ?? [0, 0, 0, 1]

        let sr = startComponents[0]
        let sg = startComponents.count > 2 ? startComponents[1] : startComponents[0]
        let sb = startComponents.count > 2 ? startComponents[2] : startComponents[0]

        let er = endComponents[0]
        let eg = endComponents.count > 2 ? endComponents[1] : endComponents[0]
        let eb = endComponents.count > 2 ? endComponents[2] : endComponents[0]

        return Color(
            red: sr + (er - sr) * clamped,
            green: sg + (eg - sg) * clamped,
            blue: sb + (eb - sb) * clamped
        )
    }
}

private struct GIFView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.backgroundColor = .clear
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        let html = """
        <html>
        <head>
        <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0">
        <style>
        html, body {
            margin: 0;
            padding: 0;
            background: transparent;
            overflow: hidden;
            height: 100%;
        }
        body {
            display: flex;
            align-items: center;
            justify-content: center;
        }
        img {
            max-width: 100%;
            max-height: 100%;
            object-fit: contain;
        }
        </style>
        </head>
        <body>
            <img src="\(url.lastPathComponent)" />
        </body>
        </html>
        """

        webView.loadHTMLString(html, baseURL: url.deletingLastPathComponent())
    }
}

private struct BundleImageView: View {
    let url: URL?

    var body: some View {
        if let url, let uiImage = UIImage(contentsOfFile: url.path) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black.opacity(0.2))
        } else {
            ContentUnavailableView("Image unavailable", systemImage: "photo.badge.exclamationmark")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black.opacity(0.2))
        }
    }
}

private struct LoopingVideoView: UIViewControllerRepresentable {
    let url: URL
    let isMuted: Bool
    let companionAudioURL: URL?
    let isCompanionAudioEnabled: Bool

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let controller = AVPlayerViewController()
        controller.showsPlaybackControls = !isMuted
        controller.videoGravity = .resizeAspect
        controller.player = context.coordinator.player
        context.coordinator.configure(
            url: url,
            isMuted: isMuted,
            companionAudioURL: companionAudioURL,
            isCompanionAudioEnabled: isCompanionAudioEnabled
        )
        return controller
    }

    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {
        context.coordinator.configure(
            url: url,
            isMuted: isMuted,
            companionAudioURL: companionAudioURL,
            isCompanionAudioEnabled: isCompanionAudioEnabled
        )
        uiViewController.showsPlaybackControls = !isMuted
        uiViewController.player = context.coordinator.player
    }

    static func dismantleUIViewController(_ uiViewController: AVPlayerViewController, coordinator: Coordinator) {
        coordinator.stop()
        uiViewController.player = nil
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator {
        let player = AVQueuePlayer()
        private var playerLooper: AVPlayerLooper?
        private var companionAudioPlayer: AVAudioPlayer?
        private var currentURL: URL?
        private var currentMuteState = true
        private var currentCompanionAudioURL: URL?
        private var currentCompanionAudioEnabled = false

        func configure(url: URL, isMuted: Bool, companionAudioURL: URL?, isCompanionAudioEnabled: Bool) {
            player.isMuted = isMuted
            let needsReload = currentURL != url
                || currentMuteState != isMuted
                || currentCompanionAudioURL != companionAudioURL
                || currentCompanionAudioEnabled != isCompanionAudioEnabled

            guard needsReload else { return }
            currentURL = url
            currentMuteState = isMuted
            currentCompanionAudioURL = companionAudioURL
            currentCompanionAudioEnabled = isCompanionAudioEnabled
            player.removeAllItems()
            let item = AVPlayerItem(url: url)
            playerLooper = AVPlayerLooper(player: player, templateItem: item)
            player.play()
            configureCompanionAudio(url: companionAudioURL, isEnabled: isCompanionAudioEnabled)
        }

        private func configureCompanionAudio(url: URL?, isEnabled: Bool) {
            companionAudioPlayer?.stop()
            companionAudioPlayer = nil

            guard isEnabled, let url else { return }

            do {
                let player = try AVAudioPlayer(contentsOf: url)
                player.numberOfLoops = -1
                player.prepareToPlay()
                player.play()
                companionAudioPlayer = player
            } catch {
                companionAudioPlayer = nil
            }
        }

        func stop() {
            player.pause()
            player.removeAllItems()
            companionAudioPlayer?.stop()
            companionAudioPlayer = nil
            playerLooper = nil
            currentURL = nil
            currentCompanionAudioURL = nil
            currentCompanionAudioEnabled = false
        }
    }
}

private func bundleMediaURL(_ name: String) -> URL? {
    Bundle.main.url(forResource: name, withExtension: nil, subdirectory: "Media")
}

#Preview {
    ContentView()
}
