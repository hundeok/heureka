"""Museum Night — Blueprint §12 World Event Delta Pack.

12 fresh cultural/artifact/time Idea Atoms, 24 edges (100% reachable),
6 curated discoveries, and 18 bespoke mutations. Designed to layer cleanly
onto `pack_core_v2` via `UniversePackMerger` or run standalone.
"""

from __future__ import annotations

MUSEUM_NIGHT_ATOMS = [
    ("kintsugi_vault", "Kintsugi Vault", "visualMotif", "rare", "Preserving fracture lines in gold so repair becomes the centerpiece of history.", "Japanese Ceramic Craft", ["craft", "repair", "museum"], 0.76),
    ("whispering_gallery", "Whispering Gallery", "worldview", "rare", "Curved dome acoustics that carry a quiet murmur cleanly across an empty hall.", "Architectural Acoustics", ["sound", "architecture", "museum"], 0.72),
    ("cuneiform_ledger", "Cuneiform Ledger", "medium", "common", "Clay tablets where humanity's earliest writing began as humble grain receipts.", "Ancient History", ["writing", "memory", "archive"], 0.58),
    ("camera_obscura", "Camera Obscura", "technology", "common", "A darkened room where a pinhole projects the live outside world upside down.", "Optics History", ["light", "lens", "wonder"], 0.54),
    ("fossil_soundscape", "Fossil Soundscape", "concept", "rare", "Reconstructing extinct landscapes and ancient wingbeats from mineral imprints.", "Paleoacoustics", ["time", "sound", "science"], 0.84),
    ("patina_clock", "Patina Clock", "mechanism", "common", "Measuring elapsed years through gentle oxidation and surface wear instead of digits.", "Material Time", ["time", "craft", "design"], 0.66),
    ("cabinet_of_curios", "Curiosity Cabinet", "medium", "common", "A small tactile room of juxtaposed oddities curated by wonder rather than taxonomy.", "Museum History", ["curation", "play", "discovery"], 0.49),
    ("lantern_curator", "Lantern Curator", "constraint", "common", "Experiencing an exhibition by a single handheld beam instead of bright overhead floodlights.", "Exhibition Design", ["focus", "night", "ritual"], 0.62),
    ("marble_echo", "Marble Echo", "emotion", "common", "The hushed reverence of footsteps ringing inside stone corridors after closing hours.", "Spatial Psychology", ["calm", "emotion", "space"], 0.45),
    ("lost_library", "Lost Library", "desire", "rare", "The haunting pull of vanished manuscripts and unfinished thoughts waiting to be reimagined.", "Cultural Memory", ["archive", "mystery", "history"], 0.79),
    ("sundial_compass", "Sundial Compass", "mechanism", "common", "Navigating both direction and hour from a single slender shadow cast by sunlight.", "Celestial Instruments", ["navigation", "light", "craft"], 0.61),
    ("glass_archive", "Glass Archive", "visualMotif", "rare", "Encasing fragile everyday artifacts inside clear vitrines so the mundane feels sacred.", "Archival Design", ["preservation", "framing", "memory"], 0.68),
]

MUSEUM_NIGHT_EDGES = [
    ("kintsugi_vault", "patina_clock", "resembles", 0.88),
    ("kintsugi_vault", "glass_archive", "amplifies", 0.84),
    ("kintsugi_vault", "lost_library", "reflects", 0.78),
    ("whispering_gallery", "fossil_soundscape", "enables", 0.85),
    ("whispering_gallery", "lantern_curator", "reflects", 0.76),
    ("cuneiform_ledger", "lost_library", "reflects", 0.86),
    ("cuneiform_ledger", "glass_archive", "resembles", 0.79),
    ("cuneiform_ledger", "cabinet_of_curios", "amplifies", 0.72),
    ("camera_obscura", "sundial_compass", "resembles", 0.83),
    ("camera_obscura", "cabinet_of_curios", "amplifies", 0.77),
    ("fossil_soundscape", "patina_clock", "resembles", 0.82),
    ("fossil_soundscape", "lost_library", "amplifies", 0.89),
    ("patina_clock", "sundial_compass", "resembles", 0.84),
    ("patina_clock", "glass_archive", "reflects", 0.74),
    ("cabinet_of_curios", "glass_archive", "amplifies", 0.86),
    ("cabinet_of_curios", "lantern_curator", "enables", 0.81),
    ("lantern_curator", "camera_obscura", "enables", 0.87),
    ("lantern_curator", "marble_echo", "amplifies", 0.88),
    ("lantern_curator", "sundial_compass", "contrasts", 0.71),
    ("marble_echo", "whispering_gallery", "amplifies", 0.91),
    ("marble_echo", "kintsugi_vault", "reflects", 0.73),
    ("lost_library", "camera_obscura", "reflects", 0.84),
    ("lost_library", "marble_echo", "amplifies", 0.79),
    ("sundial_compass", "cuneiform_ledger", "resembles", 0.70),
    ("sundial_compass", "whispering_gallery", "reflects", 0.72),
    ("glass_archive", "fossil_soundscape", "enables", 0.80),
    ("glass_archive", "marble_echo", "amplifies", 0.83),
]

def _m(
    axis: str,
    label: str,
    title: str,
    pitch: str,
    why: str,
    forms: list[str],
    tags: list[str],
) -> dict:
    return {
        "axis": axis,
        "label": label,
        "title": title,
        "pitch": pitch,
        "whyItWorks": why,
        "possibleForms": forms,
        "tags": tags,
    }


MUSEUM_NIGHT_DISCOVERIES = [
    (
        "Scarline Chronicle",
        ["kintsugi_vault", "patina_clock"],
        "A living digital journal that highlights every revised draft and repaired mistake in warm gold lines rather than hiding edit history.",
        "Turning revision scars into visible craft honors the real journey of thought instead of pretending polish arrives instantly.",
        ["Creative tool", "Versioned notebook", "Exhibition display"],
        ["craft", "memory", "museum_night"],
        0.86,
        0.82,
        [
            _m("smaller", "Make it smaller", "Gold-Seam Note Card", "A pocket card app where every edited sentence leaves a faint golden hairline you can tap to revisit prior drafts.", "Lightweight micro-versioning makes revision feel sculptural instead of messy.", ["Pocket note app", "Card widget"], ["micro", "writing"]),
            _m("social", "Make it social", "Fracture Bingo Gallery", "A collaborative studio board where teammates celebrate and gild their most instructive broken prototypes.", "Reframing failed experiments as gallery pieces dissolves perfectionism fast.", ["Team ritual board", "Playful archive"], ["social", "team"]),
            _m("soloBuildable", "Solo-buildable v1", "Living Diff Tapestry", "An interactive spatial timeline that renders code and essay commits as a woven gold-veined fabric.", "Spatializing revision density lets creators feel where the real breakthroughs happened.", ["Interactive web canvas", "Git visualizer"], ["solo", "spatial"]),
        ],
    ),
    (
        "Echoes of Deep Time",
        ["whispering_gallery", "fossil_soundscape"],
        "An acoustic spatial walk where standing near museum stones or city monuments lets you hear reconstructed soundscapes from centuries ago.",
        "Ear-first historical immersion awakens imagination far more vividly than wall plaques ever can.",
        ["Spatial audio walk", "Museum companion", "Ambient installation"],
        ["sound", "history", "museum_night"],
        0.91,
        0.74,
        [
            _m("physical", "Make it physical", "Stone-Tap Whisper", "Tap your phone gently against a wooden desk or windowpane to hear a 15-second acoustic postcard from a distant era.", "Tiny tactile triggers turn everyday surfaces into portals of wonder.", ["Audio postcard", "Haptic toy"], ["physical", "audio"]),
            _m("game", "Turn into a game", "Acoustic Time Hide-and-Seek", "Walk slowly around a quiet room to triangulate hidden prehistoric birdsong and bronze bells floating in 3D space.", "Turning spatial listening into a gentle treasure hunt rewards slow movement.", ["Spatial audio game", "Gallery quest"], ["game", "spatial"]),
            _m("withoutAi", "Without AI", "Generative Era Radio", "A calm ambient dial that crossfades curated field recordings from ancient riverbanks to historic observatories.", "Continuous time-scrubbing creates an unforgettable deep-work acoustic backdrop.", ["Ambient synthesizer", "Audio dial"], ["analog", "ambient"]),
        ],
    ),
    (
        "Pinhole Night Gallery",
        ["camera_obscura", "lantern_curator"],
        "An after-hours viewing mode where your finger moves a warm lantern beam across a dark canvas, revealing hidden annotations only inside the light cone.",
        "Restricting visibility to a deliberate beam restores the thrill of discovery that floodlit feeds erase.",
        ["Interactive exhibition", "Focus reader", "Mobile art app"],
        ["light", "curation", "museum_night"],
        0.84,
        0.88,
        [
            _m("smaller", "Make it smaller", "Keyhole Daily Artifact", "One obscured artifact per evening revealed only by sweeping your thumb across a 3-inch aperture.", "A tiny nightly ritual builds quiet anticipation without feed fatigue.", ["Daily micro-app", "Lock-screen ritual"], ["micro", "daily"]),
            _m("social", "Make it social", "Shadow Detail Sleuth", "Two friends sweep paired lantern beams across the same Renaissance painting to spot hidden symbols together.", "Cooperative spotlighting makes close looking feel like a midnight heist.", ["Co-op art game", "Shared canvas"], ["social", "coop"]),
            _m("soloBuildable", "Solo-buildable v1", "Optical Note Projector", "A calm reading desk that projects marginalia onto soft paper textures using tilt-responsive virtual light.", "Subtle optical feedback gives digital reading the tactile magic of physical optics.", ["Spatial reader", "Shader study"], ["solo", "optics"]),
        ],
    ),
    (
        "Clay Fragment Oracle",
        ["cuneiform_ledger", "lost_library"],
        "An archive of incomplete historical receipts, half-erased letters, and missing chapters paired as prompts to imagine what lived between the gaps.",
        "Human creativity surges when given evocative fragments with deliberate blank spaces to bridge.",
        ["Creative prompt deck", "Storytelling toy", "Micro-museum"],
        ["writing", "mystery", "museum_night"],
        0.88,
        0.85,
        [
            _m("withoutAi", "Without AI", "Three-Word Tablet", "Each morning delivers one three-word ancient fragment—like 'seven jars, late'—to spark a 60-second sketch.", "Radical brevity removes writer's block while firing narrative curiosity.", ["Daily prompt", "Sketch spark"], ["minimal", "writing"]),
            _m("game", "Turn into a game", "Plausible Forgery Club", "Players invent competing endings for a real broken tablet, then vote on which reconstruction feels most true.", "Blending real archaeology with playful bluffing makes history riotously alive.", ["Party game", "Story game"], ["game", "culture"]),
            _m("stranger", "Make it stranger", "Semantic Shard Stitcher", "Drag digitized papyrus and clay fragments near one another to conjure impossible cross-civilization artifacts.", "Spatial juxtaposition uncovers eerie human constants across millennia in seconds.", ["Interactive archive", "Graph canvas"], ["surreal", "graph"]),
        ],
    ),
    (
        "Pocket Vitrine",
        ["cabinet_of_curios", "glass_archive"],
        "A personal digital display case that frames tiny everyday finds—ticket stubs, odd idioms, overheard quotes—with museum-grade captions.",
        "Giving ordinary moments museum framing trains your eye to notice beauty all day long.",
        ["Personal museum app", "Visual journal", "Curated shelf"],
        ["curation", "memory", "museum_night"],
        0.81,
        0.92,
        [
            _m("smaller", "Make it smaller", "One-Object Shelf", "A minimalist shelf holding at most five artifacts at once; adding a sixth asks which memory graduates to the vault.", "Strict curation limits turn hoarding into genuine taste-making.", ["Minimalist widget", "Curated shelf"], ["micro", "curation"]),
            _m("stranger", "Make it stranger", "Absurd Provenance Labeler", "Snap a photo of a paperclip or coffee stain and draft a deadpan 22nd-century museum placard explaining its ritual use.", "Playful re-contextualization turns mundane clutter into instant comedy.", ["Camera toy", "Caption game"], ["surreal", "humor"]),
            _m("physical", "Make it physical", "Shared Neighborhood Vitrine", "A quiet map of tiny street-corner glass boxes where locals leave one poetic physical artifact per block.", "Hyper-local curation reveals the invisible folklore of your own walk home.", ["Local archive", "Street gallery"], ["physical", "community"]),
        ],
    ),
    (
        "After-Hours Walk",
        ["lantern_curator", "marble_echo"],
        "A guided twilight contemplation mode pairing slow drifting ideas with soft stone-hall reverb and minimal nocturnal typography.",
        "Designing for quiet late-evening headspace produces deeper, calmer synthesis than daytime productivity apps.",
        ["Evening ritual mode", "Ambient contemplation app", "Audio guide"],
        ["calm", "night", "museum_night"],
        0.79,
        0.90,
        [
            _m("smaller", "Make it smaller", "Five-Minute Closing Bell", "A gentle evening wind-down where three lingering thoughts drift past before the gallery doors softly close.", "A bounded five-minute ritual replaces doomscrolling with calm closure.", ["Sleep wind-down", "Micro ritual"], ["micro", "calm"]),
            _m("game", "Turn into a game", "Night Guard's Route", "Patrol a sleepy virtual museum where statues swap quiet riddles whenever your lantern beam looks away.", "Whimsical nocturnal mystery keeps late-night curiosity light and enchanted.", ["Exploration vignette", "Cozy game"], ["game", "night"]),
            _m("soloBuildable", "Solo-buildable v1", "Acoustic Breathing Canvas", "A responsive ambient room whose subtle reverb expands and contracts in sync with your touch cadence.", "Closing the sensory loop between gesture and room acoustics creates effortless flow.", ["Generative audio", "Tactile space"], ["solo", "sensory"]),
        ],
    ),
]
