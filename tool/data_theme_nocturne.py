"""Curated Theme Pack #1: Nocturne & Quiet Craft (pack_theme_nocturne).

Proves genuine multi-pack extensibility (PackKind.theme, schemaVersion: 2)
with 24 curated atoms, ~58 weighted directional edges, and 16 bespoke discoveries
(48 bespoke mutations, zero boilerplate).
"""

from __future__ import annotations

from data_core_v2_mutations import m

NOCTURNE_ATOMS = [
    # Human Core (6)
    ("night_clarity", "Night Clarity", "emotion", "common", "The calm sharpness that arrives when city noise drops after midnight.", "Chronobiology", ["night", "focus"], 0.34),
    ("unhurried_wonder", "Unhurried Wonder", "desire", "rare", "Lingering with an intriguing puzzle without rushing to optimize it.", "Contemplative Philosophy", ["calm", "curiosity"], 0.62),
    ("insomnia_loop", "Insomnia Loop", "problem", "common", "Racing late-night thoughts amplified by glowing notification screens.", "Sleep Psychology", ["night", "friction"], 0.31),
    ("creative_shyness", "Creative Shyness", "problem", "common", "Hesitating to share early rough sketches in loud public feeds.", "Creative Psychology", ["creativity", "social"], 0.38),
    ("kinship_in_silence", "Quiet Kinship", "desire", "rare", "Feeling warm company with someone working peacefully nearby.", "Social Psychology", ["calm", "social"], 0.66),
    ("material_longing", "Tactile Longing", "emotion", "common", "Craving grain, warmth, and physical weight after hours on smooth glass.", "Industrial Design", ["tactile", "craft"], 0.43),

    # Mechanisms & Constraints & Models (6)
    ("candle_timer", "Candle Timer", "constraint", "rare", "Sessions bounded by a slow organic burn rather than harsh digital alarms.", "Material Culture", ["time", "calm"], 0.68),
    ("night_shift_relay", "Night Relay", "mechanism", "rare", "Passing an unfinished creation westward across time zones as night falls.", "Global Collaboration", ["async", "time"], 0.77),
    ("whisper_auction", "Silent Bid", "mechanism", "common", "Sealed, calm exchange with zero loud countdown timers or bidding wars.", "Mechanism Design", ["economics", "calm"], 0.49),
    ("moonlight_window", "Lunar Window", "constraint", "rare", "Features or worlds that open strictly between local sunset and dawn.", "Slow Computing", ["night", "pacing"], 0.71),
    ("studio_stewardship", "Studio Commons", "businessModel", "rare", "Small circle funding shared physical or digital craft tools together.", "Civic Economics", ["community", "craft"], 0.64),
    ("slow_correspondence", "Slow Letters", "mechanism", "common", "Deliberate multi-hour transit delay built into messages to deepen care.", "Communication History", ["writing", "pacing"], 0.45),

    # Capability & Concepts (4)
    ("starlight_optics", "Low-Light Optics", "technology", "rare", "Capturing luminous detail in near-darkness without blinding flash.", "Optical Engineering", ["light", "night"], 0.74),
    ("bone_conduction", "Bone Conduction", "technology", "rare", "Private intimate sound felt through resonance while ears stay open to the room.", "Acoustic Engineering", ["audio", "tactile"], 0.76),
    ("passive_radiance", "Phosphorescence", "technology", "legendary", "Surfaces that quietly absorb daylight and breathe soft glow all night.", "Materials Science", ["light", "materials"], 0.91),
    ("circadian_sync", "Circadian Rhythm", "concept", "common", "Biological clocks aligning human focus, rest, and imagination with daylight.", "Chronobiology", ["health", "cycles"], 0.48),

    # Aesthetic & Worlds (4)
    ("lantern_alley", "Lantern Alley", "worldview", "common", "Warm paper-lit side streets sheltering late diners, bookshops, and workshops.", "Urban Poetics", ["night", "city"], 0.44),
    ("observatory_dome", "Observatory Dome", "worldview", "rare", "Quiet brass-and-glass sanctuaries built solely for patient sky-watching.", "History of Astronomy", ["space", "architecture"], 0.72),
    ("ink_wash", "Ink Wash", "visualMotif", "rare", "Gradations of water and soot where negative space carries as much voice as ink.", "East Asian Art", ["art", "minimal"], 0.67),
    ("brass_patina", "Brass Patina", "visualMotif", "common", "Warm metallic surfaces that darken gracefully wherever human hands rest.", "Craft Aesthetics", ["craft", "tactile"], 0.52),

    # Media & Forms (4)
    ("night_sketchbook", "Night Sketchbook", "medium", "common", "A dark-paged personal notebook reserved for half-formed nocturnal ideas.", "Studio Practice", ["drawing", "night"], 0.41),
    ("vinyl_loop", "Locked Groove", "medium", "rare", "Short hypnotic acoustic loops etched to repeat peacefully without endings.", "Sound Art", ["audio", "analog"], 0.75),
    ("tea_ceremony", "Tea Ritual", "medium", "common", "Deliberate brewing steps that anchor wandering attention in warmth.", "Cultural Ritual", ["calm", "ritual"], 0.46),
    ("pocket_lantern", "Pocket Lantern", "medium", "rare", "A warm palm-sized light object built for evening walks and quiet desks.", "Object Design", ["light", "hardware"], 0.70),
]

assert len(NOCTURNE_ATOMS) == 24

NOCTURNE_EDGES = [
    ("night_clarity", "night_sketchbook", "enables", 0.88),
    ("night_clarity", "observatory_dome", "resembles", 0.78),
    ("night_clarity", "moonlight_window", "amplifies", 0.84),
    ("night_clarity", "insomnia_loop", "contrasts", 0.81),

    ("unhurried_wonder", "observatory_dome", "amplifies", 0.86),
    ("unhurried_wonder", "tea_ceremony", "reflects", 0.80),
    ("unhurried_wonder", "slow_correspondence", "enables", 0.79),
    ("unhurried_wonder", "ink_wash", "resembles", 0.73),

    ("insomnia_loop", "candle_timer", "solves", 0.83),
    ("insomnia_loop", "circadian_sync", "solves", 0.89),
    ("insomnia_loop", "vinyl_loop", "solves", 0.76),
    ("insomnia_loop", "tea_ceremony", "solves", 0.78),

    ("creative_shyness", "moonlight_window", "solves", 0.82),
    ("creative_shyness", "night_sketchbook", "solves", 0.85),
    ("creative_shyness", "slow_correspondence", "solves", 0.79),
    ("creative_shyness", "studio_stewardship", "solves", 0.74),

    ("kinship_in_silence", "lantern_alley", "resembles", 0.81),
    ("kinship_in_silence", "night_shift_relay", "enables", 0.85),
    ("kinship_in_silence", "tea_ceremony", "amplifies", 0.82),
    ("kinship_in_silence", "pocket_lantern", "enables", 0.77),

    ("material_longing", "brass_patina", "amplifies", 0.88),
    ("material_longing", "pocket_lantern", "solves", 0.84),
    ("material_longing", "ink_wash", "related", 0.75),
    ("material_longing", "vinyl_loop", "related", 0.79),

    ("candle_timer", "tea_ceremony", "enables", 0.86),
    ("candle_timer", "pocket_lantern", "transforms", 0.81),
    ("candle_timer", "circadian_sync", "reflects", 0.77),

    ("night_shift_relay", "slow_correspondence", "related", 0.84),
    ("night_shift_relay", "moonlight_window", "enables", 0.80),
    ("night_shift_relay", "night_sketchbook", "transforms", 0.82),

    ("whisper_auction", "studio_stewardship", "enables", 0.81),
    ("whisper_auction", "brass_patina", "related", 0.67),
    ("whisper_auction", "lantern_alley", "related", 0.72),

    ("moonlight_window", "observatory_dome", "related", 0.83),
    ("moonlight_window", "starlight_optics", "enables", 0.79),

    ("studio_stewardship", "brass_patina", "reflects", 0.74),
    ("studio_stewardship", "lantern_alley", "related", 0.76),

    ("slow_correspondence", "ink_wash", "resembles", 0.72),
    ("slow_correspondence", "lantern_alley", "related", 0.69),

    ("starlight_optics", "observatory_dome", "enables", 0.89),
    ("starlight_optics", "passive_radiance", "related", 0.80),
    ("starlight_optics", "night_sketchbook", "transforms", 0.75),

    ("bone_conduction", "vinyl_loop", "enables", 0.84),
    ("bone_conduction", "kinship_in_silence", "enables", 0.78),
    ("bone_conduction", "insomnia_loop", "solves", 0.74),

    ("passive_radiance", "pocket_lantern", "enables", 0.90),
    ("passive_radiance", "brass_patina", "related", 0.71),
    ("passive_radiance", "circadian_sync", "enables", 0.83),

    ("circadian_sync", "tea_ceremony", "related", 0.75),
    ("circadian_sync", "observatory_dome", "related", 0.68),

    ("lantern_alley", "pocket_lantern", "resembles", 0.84),
    ("lantern_alley", "tea_ceremony", "related", 0.73),

    ("observatory_dome", "ink_wash", "related", 0.66),
    ("ink_wash", "night_sketchbook", "enables", 0.87),
    ("brass_patina", "tea_ceremony", "related", 0.76),
    ("vinyl_loop", "night_sketchbook", "related", 0.71),
    ("pocket_lantern", "night_clarity", "amplifies", 0.80),
    ("night_sketchbook", "unhurried_wonder", "amplifies", 0.81),
    ("night_sketchbook", "material_longing", "solves", 0.78),
    ("tea_ceremony", "night_clarity", "amplifies", 0.77),
    ("tea_ceremony", "slow_correspondence", "related", 0.72),
    ("pocket_lantern", "lantern_alley", "reflects", 0.83),
    ("vinyl_loop", "circadian_sync", "related", 0.73),
    ("lantern_alley", "bone_conduction", "related", 0.78),
    ("kinship_in_silence", "creative_shyness", "solves", 0.80),
]

NOCTURNE_DISCOVERIES = [
    (
        "Westward Sketch Relay",
        ["night_shift_relay", "night_sketchbook"],
        "A nocturnal canvas that unlocks only after dark and travels westward from Seoul to Lisbon by sunrise.",
        "Each creator adds three unhurried minutes of ink during their own quiet night, waking up to see how distant night-owls continued the thought.",
        ["Async Creative App", "Global Sketchbook", "Studio Toy"],
        ["night", "coop", "drawing"],
        0.87, 0.86,
        [
            m("smaller", "Two-city duet", "Twin-Time-Zone Postcard", "Pair with one friend nine hours away so your midnight sketch becomes their morning coffee prompt.", "Intimate two-person rhythm needs zero community moderation.", ["Two-Player App", "Daily Widget"], ["minimal", "drawing"]),
            m("game", "Add story mystery", "Midnight Exquisite Corpse", "Only the bottom centimeter of the previous city's drawing peeks through before you extend it.", "Playful visual surprise turns global time zones into surreal art.", ["Art Game", "Async Toy"], ["game", "art"]),
            m("physical", "Mail-art edition", "Passing Black Notebook", "A thick black-paper sketchbook mailed around twelve studios with one white gel pen.", "Physical travel stamps add real provenance to every page.", ["Mail Art", "Analog Zine"], ["analog", "craft"]),
        ],
    ),
    (
        "Phosphor Dusk Lamp",
        ["passive_radiance", "pocket_lantern"],
        "A pocket glass stone charged solely by afternoon window light that fades in sync with your natural sleep curve.",
        "Zero cables or harsh blue LEDs—natural phosphorescent decay nudges your eyes gently toward rest.",
        ["Bedside Hardware", "Design Object", "Sleep Aid"],
        ["hardware", "light", "sleep"],
        0.84, 0.82,
        [
            m("smaller", "Desk pebble", "Sunset Rest Stone", "A palm-sized ceramic pebble whose gentle glow fades out cleanly 45 minutes after sunset.", "Simple physical wind-down anchor anyone can place beside a book.", ["Desk Object", "Minimal Hardware"], ["calm", "minimal"]),
            m("social", "Shared lamp glow", "Distant Hearth Stones", "Tapping your stone before bed sends one soft warm pulse to a loved one's nightstand across the country.", "Silent emotional warmth without opening a messaging app at night.", ["Paired Hardware", "Family Gift"], ["social", "hardware"]),
            m("withoutAi", "Pure mineral craft", "Sun-Baked Mineral Tile", "Cast strontium-aluminate ceramic tiles inlaid around doorways to light midnight hallways with zero wiring.", "Architectural beauty with zero maintenance for decades.", ["Architecture Tile", "Craft Object"], ["analog", "architecture"]),
        ],
    ),
    (
        "Locked-Groove Lullaby",
        ["insomnia_loop", "vinyl_loop"],
        "Create a warm 12-second analog-textured sound loop that gradually slows down over twenty minutes until silence.",
        "Replacing endless playlists with a gently decelerating groove gives a racing mind something soft to ride down into sleep.",
        ["Sleep Audio App", "Pocket Synth", "Bedside Toy"],
        ["audio", "sleep", "analog"],
        0.79, 0.93,
        [
            m("physical", "Tabletop loop box", "Brass Groove Box", "A palm-sized walnut speaker with one rotary dial that slows a vinyl rain loop down to stillness.", "Keeps smartphones completely outside the bedroom.", ["Audio Hardware", "Calm Object"], ["hardware", "sleep"]),
            m("soloBuildable", "Weekend mobile app", "Slowing Tape Timer", "A minimalist iOS timer that subtly pitches and softens ambient room tone as bedtime approaches.", "Shippable in two days with pure DSP and zero cloud costs.", ["iOS App", "Minimal Utility"], ["minimal", "audio"]),
            m("stranger", "Architectural sound", "Breathing Ceiling Drone", "Subtle room-resonance harmonics tuned to your actual bedroom dimensions gently hush street hum.", "Turns the room itself into a bespoke acoustic instrument.", ["Sound Art", "Experimental App"], ["experimental", "audio"]),
        ],
    ),
    (
        "Ink-Wash Whisper Letters",
        ["creative_shyness", "slow_correspondence"],
        "Share rough half-baked ideas as quiet ink-wash cards that take six hours to arrive with zero public likes.",
        "Built-in transit time and private delivery dissolve stage fright so tentative ideas actually leave your notebook.",
        ["Quiet Letter App", "Creator Salon", "Writing Toy"],
        ["writing", "calm", "social"],
        0.77, 0.92,
        [
            m("smaller", "One-line card", "Draft-in-an-Envelope", "Send one unpolished three-sentence hunch to a trusted mentor—replies unlock only after a 2-hour pause.", "Removes instant-reply pressure from both sender and reader.", ["Minimal Web App", "Email Ritual"], ["minimal", "writing"]),
            m("physical", "Paper kit", "Midnight Wax Folio", "A box of gray cotton cards and water-brush pens designed for sending rough sketches by post.", "Tactile elegance honors unfinished thinking.", ["Stationery Kit", "Print Product"], ["analog", "craft"]),
            m("game", "Anonymous studio swap", "Blind Critique Lantern", "Swap one rough idea anonymously every Sunday night and receive two generous 'what-if' sparks by Monday.", "Constructive surprise lowers ego around early drafts.", ["Creator Exchange", "Weekly Toy"], ["game", "community"]),
        ],
    ),
    (
        "Observatory of Small Hours",
        ["unhurried_wonder", "observatory_dome"],
        "A dome-shaped digital quiet room that opens strictly after local sunset for slow gazing at rare archival fragments.",
        "Treating curiosity like stargazing replaces frantic daytime search with patient nocturnal wonder.",
        ["Night Editorial App", "iPad Experience", "Slow Museum"],
        ["night", "discovery", "calm"],
        0.83, 0.89,
        [
            m("smaller", "One-artifact telescope", "Midnight Specimen Lens", "Open one high-resolution museum artifact each night and pan across its micro-textures by candlelight.", "Deep attention on one object beats skimming fifty thumbnails.", ["iPad Art App", "Minimal Viewer"], ["art", "minimal"]),
            m("social", "Silent dome companions", "Star-Dome Reading Room", "See faint constellation dots of other night readers exploring the same archive—zero chat, only quiet presence.", "Warm shared solitude for late-night thinkers.", ["Ambient Web Room", "Slow App"], ["social", "calm"]),
            m("physical", "Architectural pop-up", "Courtyard Listening Dome", "A lightweight timber pavilion hosting midnight archival projections and hot tea.", "Brings museum depth into neighborhood evening life.", ["Pop-up Pavilion", "Civic Event"], ["city", "art"]),
        ],
    ),
    (
        "Candle-Burn Tea Studio",
        ["candle_timer", "tea_ceremony"],
        "A serene focus ritual paced by steeping temperature and a shrinking wax flame—zero digital digits.",
        "Anchoring creative work sprints to physical warmth and tea aroma makes finishing feel restorative instead of exhausting.",
        ["Focus Ritual App", "Tea + Timer Kit", "Calm Companion"],
        ["calm", "ritual", "focus"],
        0.74, 0.94,
        [
            m("soloBuildable", "Minimal iOS companion", "Wax & Steep", "An understated candle flame that subtly dims as your 35-minute writing sprint settles.", "Zero numbers or red countdowns—just soft peripheral pacing.", ["iOS Focus App", "Widget"], ["minimal", "focus"]),
            m("physical", "Ceramic craft set", "Graduated Beeswax Timer", "Hand-dipped beeswax tapers molded to burn cleanly for exactly 30 minutes alongside a stoneware cup.", "Pure offline craft that makes every deep-work block tangible.", ["Craft Product", "Gift Set"], ["analog", "craft"]),
            m("social", "Shared tea sprint", "Quiet Kettle Hour", "Join four friends for one synchronized 40-minute silent studio sprint bookended by pouring tea together.", "Gentle accountability without performative webcam monitoring.", ["Co-working Ritual", "Small Circle App"], ["social", "calm"]),
        ],
    ),
    (
        "Bone-Conducted Night Walk",
        ["bone_conduction", "lantern_alley"],
        "Evening neighborhood stories whispered gently through bone-conduction audio while your ears stay open to real footsteps and breeze.",
        "Preserving real street awareness makes night audio storytelling safe, eerie, and deeply cinematic.",
        ["Walking Audio App", "Urban Festival Tour", "Sound Story"],
        ["audio", "city", "night"],
        0.86, 0.85,
        [
            m("smaller", "Five-minute corner tale", "Alleyway Micro-Lore", "Two-minute historical whispers triggered only when you stroll past old bakeries and stone bridges at dusk.", "Short chapters fit effortlessly into an evening walk home.", ["Geo Audio Toy", "Walking App"], ["geo", "minimal"]),
            m("game", "Interactive mystery", "Lantern Detective", "Follow subtle harmonic clues heard only through cheek resonance while observing real street signs.", "Blends real urban observation with noir audio drama.", ["Urban Mystery Game", "Audio Tour"], ["game", "noir"]),
            m("stranger", "Binaural daydream", "Memory Resonance Walk", "Local elders record quiet memories of vanished shops that gently surface only on rainy nights.", "Turns rain-slicked alleys into living oral history.", ["Civic Sound Archive", "Art Piece"], ["memory", "audio"]),
        ],
    ),
    (
        "Patina Craft Commons",
        ["studio_stewardship", "brass_patina"],
        "A neighborhood tool library where shared cameras, synths, and woodworking planes carry a digital log of everything they helped build.",
        "Seeing the lineage of past projects turns borrowed tools into cherished community heirlooms.",
        ["Tool Library App", "Civic Co-op", "NFC Provenance Log"],
        ["craft", "community", "economics"],
        0.82, 0.88,
        [
            m("smaller", "Friend-group kit", "Borrow-Shelf Ledger", "Track shared camping gear, lenses, and books among ten friends with one photo memory per borrow.", "Warm memory logging beats awkward spreadsheet reminders.", ["Small-Group App", "NFC Tags"], ["minimal", "social"]),
            m("physical", "Stamped brass tag", "Maker's Brass Tag", "Every shared studio tool wears a small brass plate stamped with symbols of past builds.", "Physical patina makes shared ownership visibly proud.", ["Studio Hardware", "Craft Artifact"], ["craft", "analog"]),
            m("game", "Tool-lineage map", "Wandering Plane Atlas", "Trace how one hand plane traveled through forty garages to shape chairs, shelves, and guitars.", "Celebrates real-world creative ripple effects.", ["Community Visualization", "Web Archive"], ["maps", "craft"]),
        ],
    ),
    (
        "Starlight Field Camera",
        ["starlight_optics", "ink_wash"],
        "A nocturnal camera that renders moonlit streets purely as serene monochrome ink-wash studies.",
        "Embracing low-light grain instead of fighting it with harsh HDR turns midnight walks into meditative sketching.",
        ["Mobile Camera App", "Art Toy", "Photo Zine Tool"],
        ["art", "night", "light"],
        0.81, 0.91,
        [
            m("smaller", "One-shot night roll", "Twelve-Frame Moon Roll", "A camera limited to twelve ink-wash frames per lunar cycle that develop quietly at sunrise.", "Deliberate scarcity restores joy to night photography.", ["Minimal Camera App", "Slow Photography"], ["minimal", "night"]),
            m("physical", "Instant thermal print", "Thermal Ink Pocket Cam", "A tiny monochrome camera printing charcoal-toned night studies onto receipt paper in two seconds.", "Zero screen review—pure playful street capture.", ["Pocket Hardware", "Toy Camera"], ["hardware", "print"]),
            m("social", "Shared moon gallery", "New-Moon Contact Sheet", "Walkers worldwide contribute one unedited low-light frame each new moon to a silent monochrome folio.", "Quiet aesthetic kinship across night cities.", ["Curated Photo Folio", "Web Gallery"], ["social", "art"]),
        ],
    ),
    (
        "Circadian Workbench",
        ["circadian_sync", "night_clarity"],
        "A creative workspace whose tools naturally shift with solar time—gathering sparks by noon, pruning quietly at dusk, dreaming freely at night.",
        "Aligning interface posture with biological energy stops fighting your own brain's natural creative seasons.",
        ["Creative Workspace", "Calm OS Mode", "Maker App"],
        ["focus", "cycles", "calm"],
        0.78, 0.87,
        [
            m("smaller", "Browser theme shift", "Solar Tab Palette", "Your workspace shifts gently from crisp daylight ink to warm amber night paper as local dusk settles.", "Zero workflow disruption—pure environmental alignment.", ["Browser Theme", "Desktop Utility"], ["minimal", "calm"]),
            m("soloBuildable", "One-screen planner", "Three-Season Day Card", "Split your day into Gather (morning), Make (afternoon), and Drift (night)—three cards, zero hourly grid.", "Honors energy rhythms over rigid calendar blocks.", ["Minimal Planner", "Mobile App"], ["focus", "minimal"]),
            m("stranger", "Seasonal interface", "Solstice Studio", "Your app's ambient sky, typography warmth, and sound density evolve subtly across all 365 days of local sunlight.", "Makes software feel anchored to real seasons on Earth.", ["Living UI Study", "Design System"], ["experimental", "design"]),
        ],
    ),
    (
        "Silent-Bid Studio Wall",
        ["whisper_auction", "studio_stewardship"],
        "Independent artists release small studies into a calm 48-hour sealed-bid room with zero public hype or floor-price tickers.",
        "Quiet patronage lets collectors support makers thoughtfully without speculative frenzy.",
        ["Art Patronage App", "Studio Storefront", "Web Platform"],
        ["art", "economics", "calm"],
        0.76, 0.90,
        [
            m("smaller", "Single-piece drop", "Sunday Desk Study", "One maker puts one hand-numbered sketch on a quiet webpage each Sunday; buyers leave a private note with their offer.", "Simple personal patronage buildable in one weekend.", ["Indie Web Shop", "Creator Tool"], ["creator", "minimal"]),
            m("social", "Collector circle", "Shared Wall Syndicate", "Five friends pool small bids to acquire a print together and rotate it across their living rooms every quarter.", "Makes owning original art accessible and deeply social.", ["Art Sharing Club", "Community Model"], ["social", "art"]),
            m("physical", "Gallery envelope box", "Sealed Envelope Salon", "Gallery visitors slip handwritten bids and thank-you notes into a slotted oak box beside each work.", "Brings dignity and quiet reflection back to buying local craft.", ["Gallery Kit", "Physical Ritual"], ["analog", "community"]),
        ],
    ),
    (
        "Moonlight Courtyard Club",
        ["moonlight_window", "kinship_in_silence"],
        "A serene night-only app where makers open tiny glowing lantern icons while reading or sketching quietly together.",
        "Zero feeds, zero status flexing—just the comforting glow of twenty quiet lanterns burning late into the night.",
        ["Ambient Co-presence App", "Night Club", "Minimal Toy"],
        ["night", "calm", "social"],
        0.85, 0.92,
        [
            m("smaller", "Desk lamp sync", "Two-Lantern Window", "Link just your desk and one close friend's—a tiny dot warms softly whenever both of you are up working late.", "Pure quiet reassurance without a single message.", ["Desktop Menu Bar", "Minimal Toy"], ["minimal", "social"]),
            m("physical", "Warm glass lamp", "Nocturne Presence Bulb", "A frosted glass desk lamp that brightens subtly as more friends enter quiet study mode.", "Physical light replaces glowing chat badges.", ["Connected Lamp", "Hardware Study"], ["hardware", "calm"]),
            m("game", "Constellation drift", "Lantern Harbor", "Each night's silent participants form a temporary star map that dissolves gently at sunrise.", "Turns solitary night work into a fleeting shared sky.", ["Ambient Toy", "Web Space"], ["game", "night"]),
        ],
    ),
    (
        "Tactile Ink-Wash Pad",
        ["material_longing", "ink_wash"],
        "An iPad sketching surface whose brushes behave like real wet ink bleeding slowly across textured mulberry paper.",
        "Restores unpredictable physical craft resistance to sterile digital screens.",
        ["iPad Art App", "Creative Tool", "Brush Engine"],
        ["art", "tactile", "craft"],
        0.73, 0.86,
        [
            m("smaller", "Three-stroke daily card", "One-Ink Morning Card", "A single postcard-sized wet paper sheet each morning—three brushstrokes only, then let it dry.", "Extreme constraint invites daily play even for people who 'can't draw.'", ["Daily Art Toy", "Mobile App"], ["minimal", "art"]),
            m("game", "Flow physics toy", "Raindrop Ink Garden", "Tilt the tablet to steer wet pigment around stone barriers into serene botanical patterns.", "Merges tactile liquid physics with meditative play.", ["Fluid Physics Toy", "iPad Game"], ["game", "tactile"]),
            m("physical", "Paper-to-screen hybrid", "Conductive Brush Stylus", "A real bamboo bristle brush tipped with conductive fibers that feels genuinely soft on glass.", "Eliminates hard plastic stylus clatter completely.", ["Artist Hardware", "Craft Tool"], ["hardware", "craft"]),
        ],
    ),
    (
        "Dusk Lantern Trail",
        ["lantern_alley", "slow_correspondence"],
        "Leave unhurried written reflections at glowing neighborhood tea shops that the next evening's visitor unlocks after dusk.",
        "Combines slow neighborhood hospitality with asynchronous storytelling across strangers.",
        ["Local Story App", "Cafe Partnership", "Civic Project"],
        ["city", "writing", "night"],
        0.80, 0.88,
        [
            m("physical", "Real shop ledger", "Tea-Counter Lantern Book", "Every participating night cafe keeps a bound guestbook opened only after 8 PM for honest evening notes.", "Zero battery, timeless neighborhood charm.", ["Physical Guestbook", "Local Ritual"], ["analog", "city"]),
            m("smaller", "Single-bench edition", "Evening Bench Note", "One QR brass plaque on a favorite hill overlook unlocking tonight's quiet reflection from last night's visitor.", "Starts with one magical bench before scaling anywhere.", ["Micro-Installation", "Web Page"], ["minimal", "geo"]),
            m("stranger", "Folklore chain", "Ghost Lantern Chronicle", "Each night's reader may change only three words of the alley's ongoing myth before passing it on.", "Slow collective folklore evolves across seasons.", ["Collaborative Story", "Slow Game"], ["story", "experimental"]),
        ],
    ),
    (
        "Brass Patina Timer",
        ["brass_patina", "candle_timer"],
        "A heavy machined brass desk hourglass that darkens along the exact thumb groove where you flip it every day.",
        "Turns years of quiet creative sessions into a visible, glowing record etched by your own hands.",
        ["Industrial Product", "Desk Artifact", "Focus Object"],
        ["hardware", "craft", "focus"],
        0.79, 0.84,
        [
            m("soloBuildable", "Digital patina study", "Worn-Brass Focus Dial", "A clean focus dial whose subtle metallic sheen deepens across every 10 hours of completed quiet sessions.", "Carries the warmth of aging craft into a pocket app.", ["Minimal Timer App", "Craft UI"], ["minimal", "design"]),
            m("social", "Studio heirloom", "Workshop Relay Glass", "A shared studio brass hourglass signed underneath by every maker who finishes a prototype beside it.", "Builds tangible craft lineage across a workspace.", ["Studio Artifact", "Team Ritual"], ["community", "craft"]),
            m("withoutAi", "Pure sand & brass", "Silent 40-Minute Glass", "Zero Bluetooth, zero companion app—just precision sand flow inside brushed raw brass.", "Endures for fifty years without a single firmware update.", ["Physical Object", "Craft Edition"], ["analog", "hardware"]),
        ],
    ),
    (
        "Resonant Sleep Bell",
        ["bone_conduction", "circadian_sync"],
        "A silent pillow transducer that wakes you gently at the lightest sleep phase through warm wooden-bell vibrations only you feel.",
        "Eliminates jarring morning alarms while letting a sleeping partner rest completely undisturbed.",
        ["Sleep Hardware", "Bedside Product", "Acoustic Design"],
        ["hardware", "sleep", "tactile"],
        0.85, 0.78,
        [
            m("smaller", "Watch tap sequence", "Sunrise Pulse Alarm", "A smartwatch routine using three gradually warming wrist-tap waves synced to local dawn.", "Zero new hardware required—pure gentle haptic choreography.", ["Watch App", "Calm Alarm"], ["tactile", "minimal"]),
            m("social", "Shared dawn bell", "Partner-Safe Morning Tap", "Lets early risers wake calmly with gentle bone resonance while the bedroom stays library-quiet.", "Solves one of the most common household sleep frictions gracefully.", ["Home Hardware", "Couple Product"], ["social", "sleep"]),
            m("stranger", "Acoustic dream cue", "Twilight Tide Hum", "Subtle ultra-low ocean swells beneath your pillow fade out as you drift asleep and swell softly at sunrise.", "Frames the entire night inside one continuous coastal tide.", ["Ambient Hardware", "Sound Art"], ["audio", "calm"]),
        ],
    ),
]

assert len(NOCTURNE_DISCOVERIES) == 16
