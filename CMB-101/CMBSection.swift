import Foundation

enum MediaKind {
    case image
    case video
    case audioVideo
    case gif
    case radiationExplorer
}

struct CMBSection: Identifiable, Hashable {
    let id: String
    let eyebrow: String
    let title: String
    let lead: String
    let body: String?
    let mediaKind: MediaKind
    let mediaName: String
    let caption: String

    var mediaURL: URL? {
        let parts = mediaName.split(separator: "/", omittingEmptySubsequences: true)
        guard let fileName = parts.last else { return nil }
        let nestedPath = parts.dropLast().joined(separator: "/")
        let subdirectory = nestedPath.isEmpty ? "Media" : "Media/\(nestedPath)"
        return Bundle.main.url(forResource: String(fileName), withExtension: nil, subdirectory: subdirectory)
    }
}

extension CMBSection {
    static let all: [CMBSection] = [
        CMBSection(
            id: "intro",
            eyebrow: "Sounds sounds everywhere, Nor any ear to hear",
            title: "What causes the CMB pattern?",
            lead: "Modern cosmology exploits the structure hidden in sky signals.",
            body: "In this section we will describe some of the key elements of the CMB signal and how they tell us about properties of the Universe.",
            mediaKind: .image,
            mediaName: "cmb_example.png",
            caption: "Whilst the CMB is random, it is not devoid of information!"
        ),
        CMBSection(
            id: "wave",
            eyebrow: "Warming up",
            title: "A wave spreading out",
            lead: "Consider a stone dropped into a still pond. What will happen? Can we use the process to learn about the pond?",
            body: "In the above case, a wave will propagate outwards into the pond. The speed of the wave depends on the properties of pond and on the properties of the earth. Studying the speed and height of the wave as well as how the wave decays over time tells us about the depth of the pond, the strength of earth's gravity and the viscosity of water.",
            mediaKind: .image,
            mediaName: "PondWave.png",
            caption: "The wave contains a wealth of information: distance, decay, and timing all reveal the system's properties."
        ),
        CMBSection(
            id: "sound-waves",
            eyebrow: "A cosmic analogy",
            title: "Cosmic sound waves",
            lead: "The early Universe was mostly filled with a hot uniform plasma, analogous to our initially still pond.",
            body: "In this plasma there were slightly hotter and colder points. Just like a stone in a pond, a wave would propagate outwards, but here the wave is inside the material, more like sound traveling through air.",
            mediaKind: .audioVideo,
            mediaName: "bao_profiles_1d_simple_0.0224_0.0_3.05_1075.0.mp4",
            caption: "A one dimensional view of the primordial sound wave propagating out. Hear the primordial sound wave! The real signal is far beyond human hearing, we have shifted this up by the equivalent of seven pianos!"
        ),
        CMBSection(
            id: "cooling",
            eyebrow: "And freeze!",
            title: "The cooling Universe",
            lead: "The Universe is expanding and as it does so, it cools.",
            body: "Eventually it cools so much that it can no longer support the plasma. This transition creates the CMB, and the primordial sound wave is frozen into a snapshot of the Universe at that time.",
            mediaKind: .audioVideo,
            mediaName: "bao_mass_2d_radiation_0.0224_0.0_3.05_1075.0.mp4",
            caption: "A slice of the 3D primordial sound wave travelling out and freezing as the Universe cools."
        ),
        CMBSection(
            id: "contents",
            eyebrow: "Revealing the cosmic pie",
            title: "Probing the contents of the Universe",
            lead: "The contents of the Universe dramatically shape the evolution of these primordial sound waves.",
            body: "Our Universe includes normal matter and dark matter. Even though dark matter is mysterious, its effect on cosmic evolution changes the sound wave's pattern in ways we can measure.",
            mediaKind: .audioVideo,
            mediaName: "bao_mass_2d_radiation_0.0224_0.12_3.05_1075.0.mp4",
            caption: "Compare this with the previous animation and notice - adding dark matter here visibly changes the evolution of the cosmos!"
        ),
        CMBSection(
            id: "contents-explorer",
            eyebrow: "Try the ingredients",
            title: "How composition changes the wave",
            lead: "Change the amount of ordinary matter, dark matter, and the number of particle species to hear and see how the primordial sound wave responds.",
            body: "Each slider switches between one of three simulated values. Together they select one of the bundled radiation videos so you can compare how the Universe's contents alter the sound wave pattern.",
            mediaKind: .radiationExplorer,
            mediaName: "Videos/bao_mass_2d_radiation_0.0224_0.12_3.05_1075.0.mp4",
            caption: "The selected simulation updates as you move the sliders."
        ),
        CMBSection(
            id: "many-waves",
            eyebrow: "Many waves make light work",
            title: "A multitude of waves",
            lead: "So far we have discussed one primordial wave. What happens if we have many of them?",
            body: "The early Universe was filled with many perturbations, each sending out a sound wave. Their overlap creates the complex CMB pattern we observe.",
            mediaKind: .video,
            mediaName: "ManyWaves_0.0224_0.0.mp4",
            caption: "The superposition of many sources leads to the CMB pattern."
        ),
        CMBSection(
            id: "signatures",
            eyebrow: "Complicated but not lost",
            title: "Subtle signatures",
            lead: "The resulting composition retains information about the Universe's properties and the primordial process.",
            body: "The pattern looks random, but its subtle structure still encodes the evidence we need to infer cosmological ingredients such as dark matter.",
            mediaKind: .video,
            mediaName: "ManyWaves_0.0224_0.12.mp4",
            caption: "Dark matter leaves a measurable signature inside the mixed pattern."
        ),
        CMBSection(
            id: "unlocking",
            eyebrow: "Reading the noise",
            title: "Unlocking the Universe",
            lead: "Researchers work to undo this mixing to study the Universe's composition and its initial conditions.",
            body: "With the right analysis techniques, maps of the sky can reveal the original wave structure hidden inside apparently random data.",
            mediaKind: .image,
            mediaName: "hot_spots_0.0224.png",
            caption: "Stacking extreme points reveals the original wave structure hidden in the map."
        ),
        CMBSection(
            id: "wobbling-sheet",
            eyebrow: "Feeling the squeeze",
            title: "A wobbling sheet",
            lead: "Imagine drawing a neat grid on a rubber sheet, then stretching it in one direction while squeezing it in the other.",
            body: "A circle drawn on the sheet would briefly become an oval, then later an oval the other way around. That is the basic idea of a gravitational wave: distances within space are changing as the wave passes.",
            mediaKind: .gif,
            mediaName: "gw_animation.gif",
            caption: "A gravitational wave changes distances in space itself, alternately stretching and squeezing in perpendicular directions."
        ),
        CMBSection(
            id: "earliest-tremor",
            eyebrow: "A ripple in spacetime",
            title: "The Universe's earliest tremor",
            lead: "In the very early Universe, space may have expanded extremely rapidly during a period called inflation.",
            body: "Many inflationary models predict that this would have produced tiny ripples in spacetime known as primordial gravitational waves. Those waves would be far too faint to detect directly today, but they could have left a fossil imprint in the cosmic microwave background.",
            mediaKind: .video,
            mediaName: "cmb_scale_zoom_alt_zoom.mp4",
            caption: "If the CMB were the size of the earth... The images on the right illustrate the relative size of different CMB signals. If the 2.725 K CMB monopole were represented by the diameter of the Earth, the characteristic amplitude of temperature anisotropies would be comparable to a mountain, polarized emission to a large building, and B-mode polarization to an object on the scale of a cat. The left-hand panels show the corresponding microwave-sky signals revealed by progressively increasing the contrast."
        ),
        CMBSection(
            id: "basics-of-light",
            eyebrow: "The polarization of light",
            title: "The basics of light",
            lead: "Light is an electromagnetic wave. As it travels forward, its electric field oscillates sideways, perpendicular to the direction of motion.",
            body: "The orientation of that oscillation is called polarization. In the CMB, polarization gives us another way to trace what was happening in the early Universe when this light last scattered.",
            mediaKind: .video,
            mediaName: "polarization_demo_three_phases.mp4",
            caption: "An animation showing two different polarization directions for light."
        ),
        CMBSection(
            id: "e-modes",
            eyebrow: "E-modes",
            title: "The orderly pattern",
            lead: "E-modes are the simpler polarization pattern.",
            body: "In an E-mode pattern, tiny polarization arrows tend to point toward a spot, away from a spot, or around it in neat, symmetric rings. Most of the CMB polarization is in E-modes, and they are produced naturally by ordinary density ripples of the plasma in the early Universe.",
            mediaKind: .image,
            mediaName: "E-mode.png",
            caption: "The E-mode polarization pattern of the CMB, which has already been measured in detail."
        ),
        CMBSection(
            id: "b-modes",
            eyebrow: "B-modes",
            title: "The curly pattern",
            lead: "B-modes are the curl-like polarization pattern. They are much harder to produce than E-modes.",
            body: "Some B-modes are generated when the gravity of galaxies and dark matter distorts E-modes as the CMB travels toward us. A primordial B-mode signal would be especially exciting because it could be evidence of gravitational waves from the Universe's earliest moments.",
            mediaKind: .image,
            mediaName: "B-mode.png",
            caption: "The B-mode polarization pattern that experiments such as the Simons Observatory are searching for."
        ),
        CMBSection(
            id: "Thanks",
            eyebrow: "Thanks!",
            title: "That's all for now!",
            lead: "If you are interested in learning more check out our website: so-on-tour.github.io",
            body: "",
            mediaKind: .video,
            mediaName: "simons.mp4",
            caption: "A drone tour of our site! This is accompanied by a musical interpretation of the first years of the Universe by our talented colleague Dr Darby Kramer"
        )
    ]
}
