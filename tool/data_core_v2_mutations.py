"""Bespoke, non-templated mutations for all 50 curated discoveries in pack_core_v2.

Every discovery has 3 distinct, handcrafted mutations tailored to its concept,
spanning all 7 MutationAxis values with zero boilerplate prefixes or repeats.
"""

from __future__ import annotations


def m(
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


# Keyed by Discovery title (all 50 curated Tier-1 discoveries in pack_core_v2).
BESPOKE_MUTATIONS: dict[str, list[dict]] = {
    "Organic Displays": [
        m("smaller", "Shrink to one cue", "Desk Tide Vial", "A palm-sized glass vial whose faint glow reflects inbox calm without showing a single unread count.", "Reduces bio-display hardware to one quiet ambient glance on a desk.", ["Desk Object", "Hardware Study"], ["hardware", "calm"]),
        m("game", "Make it playable", "Algae Weather Terrarium", "Tend a glowing micro-colony whose shimmer responds to real local air quality and rainfall.", "Living care turns passive environmental telemetry into emotional attachment.", ["Connected Terrarium", "Ambient Game"], ["bio", "climate"]),
        m("withoutAi", "Strip out electronics", "Thermal Status Glass", "Zero chips or code—thermochromic glass shifts hue softly as room warmth and daylight move.", "Eliminates batteries and screens so the artifact ages like blown glass.", ["Physical Object", "Design Study"], ["analog", "calm"]),
    ],
    "Ghost Network": [
        m("smaller", "One-minute window", "Midnight Porch Channel", "A single short-range voice frequency that opens only between 11 PM and 1 AM within 500 meters.", "Time-boxing keeps broadcasts intimate and prevents empty dead air.", ["Mobile Radio Toy", "Night App"], ["audio", "night"]),
        m("physical", "Make it tangible", "Walkie-Talkie Bench", "A neighborhood park bench fitted with an analog handset wired to another bench two blocks away.", "Physical proximity creates spontaneous warmth without installing an app.", ["Public Furniture", "Civic Installation"], ["city", "hardware"]),
        m("stranger", "Push into the uncanny", "Static Confessional", "Voices arrive slightly weathered by local wind speed so strangers sound like distant lighthouse keepers.", "Acoustic imperfection lowers self-consciousness and deepens emotional honesty.", ["Sound Art", "Experimental App"], ["audio", "experimental"]),
    ],
    "Sleep Auction": [
        m("social", "Make it cooperative", "Quiet Hours Escrow", "Small teams pool quiet tokens each week to buy teammates guaranteed zero-meeting mornings.", "Reframes uninterrupted focus as a shared team gift rather than selfish isolation.", ["Team Ritual", "Calendar Add-on"], ["work", "calm"]),
        m("game", "Turn into a game", "Rest Futures Market", "Friends playfully wager points on whether everyone shuts screens off before midnight all week.", "Lighthearted stakes beat guilt-driven sleep trackers.", ["Friend Circle Game", "Mobile Toy"], ["game", "health"]),
        m("soloBuildable", "Weekend build", "Bounty Do-Not-Disturb", "A tiny status page where friends can sponsor your 2-hour offline sprint with a coffee pledge.", "Shippable in one weekend using a simple timer and payment link.", ["Web Micro-App", "Indie Tool"], ["minimal", "focus"]),
    ],
    "Memory Anchors": [
        m("smaller", "Narrow the medium", "Chalk Voice Pins", "Drop a 6-second whispered note on a street corner that fades completely after the next rain.", "Tying decay to real weather gives digital notes poetic physical stakes.", ["Geo Audio Toy", "Walking App"], ["geo", "weather"]),
        m("game", "Add playful discovery", "Vanishing Scavenger Atlas", "Players plant clues along morning walks that dissolve after three strangers find them.", "Limited discovery slots reward wandering off familiar routes.", ["Location Game", "Civic Toy"], ["game", "exploration"]),
        m("physical", "Bring into space", "Dissolving Sidewalk Tags", "Water-soluble chalk stencils carrying tiny NFC threads that wash out naturally by Sunday.", "Leaves zero physical litter while turning neighborhoods into temporary galleries.", ["Street Art Kit", "NFC Artifact"], ["physical", "art"]),
    ],
    "The Hive Mind Protocol": [
        m("smaller", "Drop the neural rig", "Pulse Sync Timer", "Skip EEG headsets—four remote makers share a silent 25-minute desk-lamp pulse while working.", "Captures the emotional solidarity of shared flow using ordinary screens or LEDs.", ["Co-working Toy", "Desktop Bar App"], ["focus", "coop"]),
        m("game", "Make it a puzzle", "Blind Signal Orchestra", "Players steer one shared abstract creature using only rhythmic taps without voice chat.", "Constraining communication sparks hilarious emergent group intuition.", ["Multiplayer Toy", "Festival Game"], ["game", "collective"]),
        m("withoutAi", "Purely human ritual", "Silent Studio Bell", "A shared acoustic bell rung whenever anyone in a physical workshop reaches a breakthrough.", "Celebrates group momentum with zero sensors or data collection.", ["Studio Object", "Team Ritual"], ["analog", "community"]),
    ],
    "Ritual of Disconnection": [
        m("soloBuildable", "Software-only edition", "Mechanical Crank Lock", "A phone lock mode that only unlocks after slowly rotating an on-screen brass dial thirty times.", "Deliberate physical friction breaks reflexive unlocking without needing hardware.", ["iOS Lock Toy", "Calm Utility"], ["minimal", "focus"]),
        m("social", "Shared household act", "Dinner Bell Box", "A wooden table cradle that starts a warm candlelight timer only when every guest's phone rests inside.", "Turns putting phones away into an inviting host ritual instead of a lecture.", ["Dining Object", "Hardware Product"], ["social", "hardware"]),
        m("stranger", "Make it mythic", "Hourglass Faraday Jar", "A blown-glass jar lined with fine copper mesh where sand buries your phone for forty-five minutes.", "Makes disconnection visually unmistakable and oddly ceremonial.", ["Sculptural Object", "Art Edition"], ["art", "offline"]),
    ],
    "Nomadic Tax": [
        m("smaller", "Start with one cafe", "Third-Place Tip Jar", "Remote workers tap once on leaving a local cafe to split a tiny monthly grant for neighborhood libraries.", "Works organically at coffee-shop scale with zero municipal legislation.", ["QR Civic Widget", "Local App"], ["city", "economics"]),
        m("game", "Make it collectible", "Neighborhood Patron Stamps", "Each city you work from grants an illustrated local stamp as your micro-contributions fund street trees.", "Visual gratitude replaces bureaucratic tax language with genuine civic pride.", ["Travel Passport App", "Civic Toy"], ["maps", "community"]),
        m("social", "Neighborhood match", "Laptop-for-Hours Swap", "Visiting makers trade two hours of mentoring a local student in exchange for coworking passes.", "Direct human exchange builds deeper local roots than money alone.", ["Local Exchange", "Community Program"], ["social", "education"]),
    ],
    "Algorithmic Heirloom": [
        m("withoutAi", "Zero machine learning", "Generational Pattern Loom", "Encode family birthdays, cities, and letter lengths into deterministic woven tapestries.", "Rule-based craft lasts centuries without depending on brittle model weights.", ["Woven Print", "Generative Craft"], ["craft", "legacy"]),
        m("physical", "Make it an object", "Brass Voice Locket", "A pocket heirloom storing five generations of 10-second greetings triggered by thumb warmth.", "Physical permanence fits family memory far better than cloud subscriptions.", ["Hardware Keepsake", "Jewelry Tech"], ["hardware", "memory"]),
        m("smaller", "Start this Sunday", "Sunday Letter Quilt", "Families drop one photo and one sentence every Sunday; yearly posters render the season's palette.", "Simple cadence anyone can actually keep alive across ages.", ["Family App", "Print Service"], ["family", "print"]),
    ],
    "Vocal Territory": [
        m("smaller", "Single-room toy", "Whisper Lamp", "A bedside lamp whose warmth shifts purely by the softness or pitch of a brief hum.", "Zero wake words—expressive voice texture replaces robotic command syntax.", ["Smart Lamp Firmware", "Voice Toy"], ["voice", "calm"]),
        m("game", "Make it competitive", "Echo Turf", "A living-room party game where players hum hidden harmonic zones to claim invisible corners of the room.", "Turns spatial acoustics into immediate physical laughter.", ["Party Game", "Audio Toy"], ["game", "audio"]),
        m("stranger", "Acoustic graffiti", "Room Memory Chorus", "Rooms quietly replay faint harmonic echoes of the last three people who sang inside them.", "Treats interior air like an acoustic sponge holding recent presence.", ["Sound Installation", "Gallery Piece"], ["art", "voice"]),
    ],
    "Brutalist UI": [
        m("soloBuildable", "Ship in a day", "Plaintext Phone Launcher", "A monochrome launcher displaying only five pinned verbs and current daylight remaining.", "Immediate relief from icon clutter buildable as a lightweight mobile shell.", ["Mobile Launcher", "Focus Tool"], ["minimal", "focus"]),
        m("physical", "Tactile slab", "Concrete Pomodoro Slab", "A raw cast-concrete desk block with one recessed switch and a single stark e-ink digit.", "Architectural weight turns time management into a quiet sculpture.", ["Desk Hardware", "Industrial Design"], ["hardware", "architecture"]),
        m("stranger", "Hyper-honest friction", "Countdown Browser Curtain", "Every website gradually strips CSS away minute by minute until only raw black-and-white HTML remains.", "Visual decay signals time spent without nagging pop-up timers.", ["Browser Extension", "Design Critique"], ["web", "experimental"]),
    ],
    "Echo Chamber Escape": [
        m("smaller", "Five-minute puzzle", "Two-Headline Mirror", "Read one 3-line event through two opposing diaries and spot the single omitted fact.", "Compact daily puzzle teaches framing literacy without preachiness.", ["Daily Web Puzzle", "Editorial Game"], ["media", "minimal"]),
        m("social", "Multiplayer party mode", "Rashomon Table", "Four players read different witness cards of one absurd mishap and debate what actually happened.", "Face-to-face disagreement sparks empathy faster than solitary feeds.", ["Tabletop Card Game", "Classroom Kit"], ["tabletop", "social"]),
        m("stranger", "Surreal perspective shift", "Object Witness Fiction", "Every chapter narrates the same argument from the viewpoint of a teacup, hallway mirror, or stray cat.", "Playful estrangement dissolves ideological defenses immediately.", ["Interactive Book", "Indie Narrative"], ["story", "experimental"]),
    ],
    "Weather Tipping": [
        m("smaller", "Personal habit trigger", "Rainy-Day Coffee Pool", "Every time local rainfall exceeds 10mm, $2 automatically flows to your favorite indie bookstore or courier fund.", "Weather becomes a warm, effortless cue for micro-generosity.", ["Fintech Rule", "Mobile Widget"], ["climate", "finance"]),
        m("social", "Neighborhood collective", "Heatwave Shade Fund", "Neighbors opt in so extreme heat days automatically unlock free cold drinks at participating corner shops.", "Visible neighborhood solidarity beats distant abstract charity.", ["Civic Wallet", "Local Coalition"], ["community", "city"]),
        m("game", "Make it a visual atlas", "Storm Bloom Map", "Each weather-triggered gift sprouts a tiny wildflower pin across a live city rainfall map.", "Visual bloom celebrates generosity without leaderboards or status flexing.", ["Civic Visualization", "Web Map"], ["maps", "charity"]),
    ],
    "The Shadow Exchange": [
        m("smaller", "Apartment-building scale", "Hallway Favor Board", "Neighbors post anonymous micro-favors—watering ferns, lending a drill—redeemed with numbered brass tags.", "Pseudonymous simplicity removes awkward social debt inside apartment buildings.", ["Local Board", "Building Ritual"], ["community", "privacy"]),
        m("game", "Mystery board game", "Midnight Courier Guild", "Players trade secret favors across a noir city map while deducing who holds which key.", "Noir trust mechanics shine naturally as a 30-minute deduction game.", ["Board Game", "Async Mobile Game"], ["game", "noir"]),
        m("withoutAi", "Offline paper kit", "Cipher Postcard Club", "Members mail hand-stamped favor vouchers through physical drop boxes in local cafes.", "Tactile paper tokens bring mystery back to neighborhood exchange.", ["Print Kit", "Social Club"], ["analog", "city"]),
    ],
    "Clockwork Economy": [
        m("smaller", "Interactive toy widget", "Pocket Gear Calculator", "Drag three physical brass gears on screen to feel how small daily habits compound over ten years.", "Kinesthetic torque teaches compounding better than any spreadsheet chart.", ["Interactive Widget", "Web Toy"], ["finance", "visual"]),
        m("physical", "Classroom sculpture", "Hand-Crank Compounding Box", "A wooden crank mechanism where turning the first wheel gently accelerates four downstream dials.", "Children grasp exponential growth in ten seconds by feeling mechanical resistance.", ["Educational Object", "Museum Exhibit"], ["hardware", "education"]),
        m("game", "Cozy strategy loop", "Watchmaker's Ledger", "Balance delicate interlocking town gears where over-speeding one market shakes the whole clocktower.", "Turns systemic fragility into an engrossing tactile puzzle.", ["Indie Strategy Game", "Simulation Toy"], ["game", "systems"]),
    ],
    "Silent Signaling": [
        m("smaller", "Conference icebreaker", "Quiet Radar Badge", "Two attendees' badges glow softly only when they share a niche obsession like fountain pens or mycology.", "Sparks instant genuine conversation without loud networking pitches.", ["Event Wearable", "BLE Mobile App"], ["events", "social"]),
        m("withoutAi", "Zero-tech analog", "Lapel Color Code", "Small enamel pins encoding subtle open-to-chat cues—book clubs, sketching walks, silent co-working.", "Zero batteries, zero privacy leaks, instant human legibility.", ["Physical Pin Set", "Community Norm"], ["analog", "community"]),
        m("stranger", "Poetic urban drift", "Tuning-Fork Strangers", "Phones emit a barely audible harmonic chord when two people who saved the same obscure poem pass within ten meters.", "Turns anonymous sidewalks into rare moments of unforced kinship.", ["Proximity Sound App", "Urban Art"], ["audio", "serendipity"]),
    ],
    "Pay It Forward Protocol": [
        m("smaller", "One-circle book club", "Gift-Key Essay Pass", "Every essay you finish unlocks exactly two gift keys you can hand to friends with a handwritten margin note.", "Scarcity restores care to sharing links online.", ["Reading App", "Publishing Tool"], ["reading", "generosity"]),
        m("physical", "Coffee-shop artifact", "Suspended Receipt Wall", "Wooden pegs holding hand-illustrated drink vouchers strangers leave for 'someone having a rough Tuesday.'", "Visible generosity invites warm participation without accounts.", ["Cafe Kit", "Civic Ritual"], ["physical", "community"]),
        m("game", "Chain-reaction toy", "Kindness Domino Atlas", "Watch anonymous micro-gifts ripple across cities as glowing arcs—never showing names, only momentum.", "Celebrates collective ripple effects without personal clout chasing.", ["Web Visualization", "Social Toy"], ["maps", "social"]),
    ],
    "Geometry of Noise": [
        m("smaller", "Pocket wallpaper toy", "Walk-Score Tile Maker", "Record 10 seconds of any street corner to weave one minimalist geometric tile for your travel journal.", "Turns everyday errands into a collectible acoustic pattern album.", ["Mobile Camera/Audio Toy", "Journal Feature"], ["audio", "art"]),
        m("physical", "Architectural craft", "Sound-Carved Coasters", "Laser-etch the acoustic tessellation of a favorite cafe or concert night onto cork or slate tiles.", "Transforms ephemeral atmosphere into a durable tabletop keepsake.", ["Physical Print", "Craft Studio"], ["print", "craft"]),
        m("game", "Acoustic puzzle", "Harmonic Mosaic", "Hunt down quiet parks, rainstorms, and subway rumbles to unlock rare geometric symmetries.", "Encourages attentive listening across ordinary urban spaces.", ["Listening Game", "Audio App"], ["game", "city"]),
    ],
    "The Ephemeral Self": [
        m("smaller", "Daily sketch avatar", "Dawn Mask Chat", "Each morning assigns a fresh abstract ink mask and 3-word mood tag that vanishes cleanly at midnight.", "Zero follower history frees quiet people to joke and wonder aloud.", ["Small-Group Chat", "Daily Toy"], ["social", "ephemeral"]),
        m("game", "Improvisational party", "24-Hour Persona Salon", "Friends draw a playful daily archetype—'Victorian Botanist' or 'Calm Astronaut'—for one day's group thread.", "Playful masks lower social awkwardness and spark unexpected banter.", ["Friend App", "Party Ritual"], ["play", "social"]),
        m("stranger", "Artistic archive", "Shed-Skin Gallery", "At midnight your discarded daily persona turns into a silent pressed-leaf silhouette in a private sketchbook.", "Honors how identity evolves without locking you into past posts.", ["Visual Diary", "Art App"], ["art", "psychology"]),
    ],
    "Data Strike": [
        m("smaller", "Individual transparency", "Signal Receipt", "A clean browser bar showing the estimated dollar value of attention you gave sites today—no preaching, just clarity.", "Personal awareness is the simplest first step before collective action.", ["Browser Extension", "Minimal Tool"], ["privacy", "minimal"]),
        m("social", "Community cooperative", "Neighborhood Sensor Co-op", "Residents pool local air and noise measurements and license clean open data to urban planners.", "Turns passive data extraction into visible local stewardship.", ["Civic Co-op", "Open Data Kit"], ["community", "civic"]),
        m("game", "Simulation strategy", "Quorum: Bargaining Sim", "A tabletop and web strategy game where citizen unions test timing and solidarity against giant platforms.", "Playable systems thinking illuminates collective leverage far better than essays.", ["Strategy Game", "Educational Toy"], ["game", "economics"]),
    ],
    "Sleep Empire": [
        m("social", "Make it cooperative", "Sleep Alliance", "Pair with three friends to protect a shared archipelago—everyone's rest fortifies the lantern coast.", "Gentle cooperative care beats guilt-inducing solo streaks.", ["Co-op Mobile Game", "Friend Circle App"], ["coop", "health"]),
        m("physical", "Keep phones away", "E-Ink Bedside Atlas", "A silent bedside e-ink frame whose hand-drawn coastline expands only at sunrise.", "Keeps glowing screens out of the bedroom while rewarding rest visually.", ["Bedside Hardware", "E-Ink Frame"], ["hardware", "sleep"]),
        m("stranger", "Add dream folklore", "Dream Cartographer", "Uncharted islands sprout mythic names seeded from a five-second groggy morning voice murmur.", "Turns half-remembered dreams into a surreal personal atlas.", ["Voice Journal Game", "Art Toy"], ["voice", "maps"]),
    ],
    "Pheromone City": [
        m("smaller", "Single-park pilot", "Bench Lingering Heatmap", "A gentle botanical garden map highlighting benches where visitors paused longest to sketch or read.", "Starts small in one beloved park with zero invasive tracking.", ["Park Guide", "Walking Widget"], ["geo", "calm"]),
        m("game", "Foraging twist", "Scent-Trail Explorers", "Walkers earn rare botanical stamps for discovering quiet backstreets no one has visited in fourteen days.", "Rewards dispersing crowds into overlooked corners of a city.", ["Walking Game", "Civic Toy"], ["game", "exploration"]),
        m("stranger", "Nocturnal edition", "Firefly Footpaths", "Trails glow only after dusk, revealing the hidden night ecology of bakers, joggers, and late buses.", "Reframes familiar daytime streets as a secret nocturnal ecosystem.", ["Night Walk App", "Urban Art"], ["night", "geo"]),
    ],
    "Whispering Canopy": [
        m("smaller", "One-plant companion", "Fern Chime Clip", "A single tiny soil-and-leaf clip that plays one soft wooden marimba note when your plant needs water.", "Replaces nagging push alerts with one gentle musical cue.", ["Plant Sensor", "Home Object"], ["nature", "hardware"]),
        m("soloBuildable", "App-only proxy", "Botanical Weather Synth", "Use local humidity, sunlight angle, and wind data to compose a live indoor plant soundscape with zero hardware.", "Delivers calming botanical presence today using phone APIs alone.", ["Ambient Audio App", "Focus Toy"], ["audio", "minimal"]),
        m("physical", "Gallery installation", "Greenhouse Choir", "Twenty potted ferns wired to small brass bells create a slowly shifting polyrhythmic room.", "Makes ecological interdependence physically audible to every visitor.", ["Sound Installation", "Museum Piece"], ["art", "nature"]),
    ],
    "Tide-Pool Inbox": [
        m("smaller", "Seven-item shelf", "High-Tide Reading Tray", "Your read-later list holds at most seven stones; new saves nudge the oldest forgotten one back to sea.", "Visual scarcity cures bookmark guilt on day one.", ["Reading App", "Minimal Extension"], ["calm", "reading"]),
        m("game", "Beachcomber loop", "Low-Tide Rescue", "Every Sunday evening, items about to wash away glow softly so you can rescue one treasure for good.", "Turns weekly cleanup into a playful five-minute ritual.", ["Knowledge Toy", "Weekly App"], ["game", "ephemeral"]),
        m("social", "Shared shoreline", "Driftwood Exchange", "Links you let wash away anonymously float onto another curious reader's morning beach.", "One person's skipped tab becomes another person's unexpected spark.", ["Serendipity Network", "Web Toy"], ["serendipity", "social"]),
    ],
    "One-Turn Chronicle": [
        m("smaller", "Two-person letters", "Dusk Postcard Duel", "Two friends exchange one illustrated story card every sunset—120 words max, one secret dice roll.", "Fits effortlessly into busy adult friendships across time zones.", ["Async Story App", "Two-Player Toy"], ["story", "calm"]),
        m("physical", "Analog mailbox edition", "Brass-Clip Story Folio", "A pocket notebook passed physically between coworkers, one handwritten paragraph per day.", "Shared handwriting brings warmth no chat app can replicate.", ["Paper Artifact", "Studio Ritual"], ["analog", "writing"]),
        m("stranger", "World-clock pacing", "Moon-Phase Campaign", "Game chapters advance strictly with real lunar phases—new moons open mysteries, full moons resolve them.", "Astronomical cadence turns a campaign into a year-long companion.", ["Calendar RPG", "Slow Game"], ["game", "time"]),
    ],
    "Mycelium Mesh": [
        m("smaller", "Festival/campus scale", "Campfire Note Relay", "Phones at a music festival or campus swap offline maps and lost-and-found notes over Bluetooth mesh.", "Immediate real-world utility wherever cell towers choke.", ["Offline Event App", "Local Tool"], ["offline", "network"]),
        m("game", "Spore spreading toy", "Digital Spore Walk", "Carry tiny pixel botanical drawings in your pocket that cross-pollinate whenever two players pass offline.", "Revives classic handheld StreetPass magic for creative makers.", ["Proximity Art Game", "Mobile Toy"], ["game", "art"]),
        m("physical", "Neighborhood node", "Solar Mailbox Beacon", "A tiny solar-powered LoRa node mounted inside a little free library relaying community bulletin notes.", "Resilient civic infrastructure powered purely by afternoon sun.", ["Civic Hardware", "LoRa Kit"], ["hardware", "community"]),
    ],
    "Shadow Desk": [
        m("soloBuildable", "Phone-flashlight version", "Glass-Cup Shadow Prompt", "Place a water glass over your phone flashlight to cast shifting caustic light outlines onto paper for 3-minute sketches.", "Zero custom manufacturing—pure kitchen-table optics anyone can try tonight.", ["Creative Ritual", "Zine Guide"], ["analog", "creativity"]),
        m("game", "Multiplayer drawing", "Cloud Silhouette Relay", "One player traces a passing sky shadow for 20 seconds; the next invents a creature or invention inside it.", "Playful constraints unlock bizarre concepts teams never reach via sticky notes.", ["Workshop Game", "iPad Toy"], ["game", "play"]),
        m("physical", "Desktop studio piece", "Brass Pinhole Hood", "A foldable anodized desk lens casting crisp upside-down street views onto a sketchbook page.", "Turns any sunny cafe window into a live analog drawing companion.", ["Industrial Product", "Artist Tool"], ["hardware", "light"]),
    ],
    "Haptic Compass": [
        m("soloBuildable", "Phone-in-pocket mode", "Blind-Pocket Stroll", "Drop your phone in your coat pocket; gentle left/right vibration taps steer you toward unvisited coffee shops.", "Requires zero custom hardware—just standard iOS haptics and GPS.", ["iOS Walking App", "Serendipity Toy"], ["tactile", "minimal"]),
        m("game", "Hot-and-cold treasure", "Pulse Forager", "Feel a soft heartbeat quicken in your palm as you near hidden public murals or historic plaques.", "Turns ordinary errands into quiet urban treasure hunts.", ["Walking Game", "Watch App"], ["game", "geo"]),
        m("social", "Two-person drift", "Tethered Pebbles", "Two paired stones buzz warmly only when two exploring friends wander back within the same neighborhood block.", "Lets friends explore freely and reunite by serendipity instead of texting coordinates.", ["Paired Hardware", "Travel Toy"], ["social", "hardware"]),
    ],
    "E-Ink Daily Broadsheet": [
        m("smaller", "Lock-screen edition", "Sunrise Folio Widget", "A stark paper-toned phone widget that prints three unexpected cross-domain sparks at 7 AM and stays still all day.", "Delivers calm broadsheet pacing without buying dedicated hardware.", ["iOS Widget", "Calm App"], ["calm", "minimal"]),
        m("social", "Family kitchen board", "Kitchen Morning Gazette", "Grandparents and distant siblings send one photo or note that prints together onto a wall e-ink frame each dawn.", "Creates calm family presence with zero notification buzz.", ["Family Frame", "Connected Display"], ["family", "hardware"]),
        m("withoutAi", "Hand-curated zine", "Sunday Broadsheet Press", "Human editors typeset one single-page broadsheet each Sunday drawn purely from museum and library archives.", "Editorial human taste becomes a luxury antidote to infinite feeds.", ["Editorial Subscription", "Print + E-Ink"], ["editorial", "media"]),
    ],
    "Acoustic Postcards": [
        m("smaller", "One-tap sound stamp", "Rain-Window Capsule", "Hold a single button for 8 seconds to seal the sound of today's storm onto a dated audio stamp.", "Zero editing sliders keeps capturing as effortless as taking a breath.", ["Minimal Audio App", "Memory Toy"], ["audio", "minimal"]),
        m("physical", "Playable paper card", "QR Vinyl Postcard", "Mail a thick letterpress postcard whose tactile grooves or printed code unlock a real 15-second neighborhood recording.", "Combines physical mail intimacy with living ambient sound.", ["Print Product", "Gift Card"], ["print", "memory"]),
        m("social", "Shared sound quilt", "City Dusk Chorus", "Strangers across twelve time zones contribute 10 seconds of twilight to weave one continuous 24-hour planet soundscape.", "Quiet global kinship experienced purely through listening.", ["Collaborative Audio Map", "Web Art"], ["social", "audio"]),
    ],
    "Liminal Station Radio": [
        m("smaller", "Offline generative loop", "Subway Pulse Synth", "Accelerometer data alone modulates a warm ambient chord progression whenever your train brakes or glides.", "Works deep underground with zero signal or server calls.", ["Offline Audio Toy", "Commute App"], ["offline", "audio"]),
        m("game", "Transit listening quest", "Window-Seat Soundtrack", "Unlock subtle new instrument layers by riding unfamiliar bus lines, ferries, or late-night trams.", "Turns routine transit into quiet sonic exploration.", ["Commute Game", "Audio App"], ["game", "transit"]),
        m("stranger", "Architectural ghosting", "Tunnel Choir", "Every subway tunnel remembers resonant frequencies of trains past, blending real motion with imagined cathedral reverb.", "Transforms harsh steel screeches into meditative cinema.", ["Sound Art", "Experimental App"], ["experimental", "city"]),
    ],
    "One-Button Orchestra": [
        m("physical", "Tactile table buttons", "Arcade-Switch Jam Box", "Four chunky mechanical keyboard switches wired to a pocket synth so dinner guests jam immediately.", "Tactile click satisfaction beats glass screens for shared play.", ["Pocket Hardware", "Party Synth"], ["hardware", "music"]),
        m("smaller", "Solo micro-toy", "Spacebar Ensemble", "Tap a single key in shifting rhythms while three companion voices harmonize automatically around your pauses.", "Zero music theory required—silence becomes your main instrument.", ["Web Toy", "Mobile Micro-App"], ["minimal", "play"]),
        m("stranger", "Absurd foley edition", "Kitchen-Sink Symphony", "Every player triggers absurd household sounds—teakettle, Velcro, cat purr—quantized into tight funk grooves.", "Guaranteed laughter within ten seconds for non-musicians.", ["Party Mobile Game", "Sound Toy"], ["humor", "audio"]),
    ],
    "Wabi-Sabi Notebook": [
        m("smaller", "Marginalia focus", "Folded-Corner Reader", "A minimalist markdown reader where paragraphs you reread gently gain warm sepia paper patina.", "Surfaces your true obsessions visually without manual tagging.", ["Reading App", "Personal Tool"], ["reading", "calm"]),
        m("social", "Shared worn books", "Secondhand Margin Cloud", "Share an essay and optionally see faint pencil underlines left by the three friends who read it before you.", "Recreates the intimacy of borrowing a beloved paperback.", ["Social Reader", "Small Circle App"], ["social", "writing"]),
        m("stranger", "Living paper decay", "Compost Drafts", "Unopened drafts slowly fade into botanical ink smudges after 90 days unless you copy their best line forward.", "Encourages fearless messy drafting without digital hoarding.", ["Writing Toy", "Experimental Editor"], ["ephemeral", "writing"]),
    ],
    "Night Market of Micro-Skills": [
        m("smaller", "One-evening pop-up", "20-Minute Table Fair", "Six folding tables in a neighborhood courtyard—each host teaches one tiny craft in 20 minutes for a paper token.", "Zero app required to validate the magic in a single Friday night.", ["Community Event Kit", "Local Pop-up"], ["community", "city"]),
        m("soloBuildable", "Lightweight bulletin", "Lantern Skill Board", "A simple weekly map listing only tonight's open 20-minute neighbor swaps—automatically clears at midnight.", "Scarcity keeps listings fresh and prevents ghosted marketplaces.", ["Local Web App", "Civic Tool"], ["minimal", "economics"]),
        m("game", "Guild progression", "Craft Stamp Lantern", "Collect hand-carved stamps from neighbors across ten tiny disciplines—darning, espresso dialing, origami, bike brakes.", "Celebrates playful curiosity across hands-on skills.", ["Neighborhood Passport", "Social Toy"], ["craft", "game"]),
    ],
    "Blindfolded Co-op Walk": [
        m("smaller", "Tabletop warm-up", "Tap-Map Tabletop", "One player draws a maze; the other traces it eyes-closed guided only by gentle taps on the table edge.", "Instant five-minute icebreaker with zero devices needed.", ["Tabletop Activity", "Workshop Game"], ["tabletop", "tactile"]),
        m("physical", "Festival edition", "Dual-Wrist Rope Beacons", "Paired vibrating wristbands let museum visitors lead each other through dark architectural sound rooms.", "Heightens spatial perception and interpersonal trust immediately.", ["Exhibition Hardware", "Festival Piece"], ["hardware", "coop"]),
        m("stranger", "Remote city link", "Cross-City Shadow Walk", "Someone in Seoul guides a walker in Lisbon through haptic wrist cues while both listen to each other's street audio.", "Fuses two distant neighborhoods into one uncanny shared stroll.", ["Global Audio Game", "Art Project"], ["experimental", "geo"]),
    ],
    "Riso Zine Generator": [
        m("smaller", "One-sheet pocket book", "Eight-Fold Pocket Zine", "Auto-impose eight saved HEUREKA discoveries onto a single printable A4 sheet you fold into a tiny booklet.", "Home-printer friendly—anyone can hold their week's ideas in two minutes.", ["Print Export Tool", "Web Utility"], ["print", "minimal"]),
        m("social", "Club swap box", "Postal Zine Roulette", "Twenty subscribers each print 20 two-color sheets; a quarterly swap mails every member a complete anthology box.", "Sustains joyful physical making inside tiny creative circles.", ["Creator Club", "Print Collective"], ["community", "craft"]),
        m("withoutAi", "Pure typographic rules", "Duotone Stamp Press", "Strict two-ink grid templates and halftone textures turn plain notes into bold studio posters automatically.", "Opinionated print constraints make every page look art-directed.", ["Design Tool", "Desktop App"], ["design", "print"]),
    ],
    "Orbital Habits": [
        m("smaller", "Single-widget sky", "Three-Moon Lock Screen", "Track at most three personal rituals as tiny moons orbiting a quiet horizon on your lock screen.", "Limits ambition so calm habits actually stick.", ["iOS Widget", "Minimal App"], ["calm", "minimal"]),
        m("game", "Gravitational toy", "Constellation Orrery", "Keeping two complementary rituals steady brings their moons into resonance, unlocking quiet starlight arcs.", "Rewards gentle rhythm rather than punitive perfection.", ["Ambient Toy", "Habit App"], ["game", "physics"]),
        m("physical", "Kinetic desk piece", "Magnetic Orbit Dial", "A matte ceramic dish where sliding brass beads inward each day visually maps your weekly balance.", "Offline tactile satisfaction that never buzzes your wrist.", ["Desk Sculpture", "Analog Tracker"], ["hardware", "analog"]),
    ],
    "Abyssal Voice Jar": [
        m("smaller", "Ten-second bottle", "Night-Drop Audio Pebble", "Speak one honest sentence before bed; watch a tiny glowing plankton drift into your private deep-sea jar.", "Lowers journaling bar to ten seconds with zero typing.", ["Voice Toy", "Bedtime App"], ["voice", "minimal"]),
        m("game", "Living ecosystem", "Mood Trench Aquarium", "Different vocal tempos hatch distinct bioluminescent species—calm hums grow jellyfish, fast rants spawn lanternfish.", "Turns raw emotional weather into a strangely tender living world.", ["Ambient Game", "Voice App"], ["game", "bio"]),
        m("social", "Anonymous ocean drift", "Bottled Current", "Once a week, one anonymized luminescent creature swims silently past another listener's trench before vanishing.", "Shared emotional presence without comments, likes, or advice.", ["Quiet Social Toy", "Art App"], ["social", "emotion"]),
    ],
    "Palace of Forgotten Tabs": [
        m("smaller", "Three-room weekly room", "Sunday Study Shelf", "Automatically sweeps the week's open tabs into three illustrated wooden bookshelves—Keep, Ponder, Let Go.", "Clean visual closure every Sunday without complex folder trees.", ["Browser Extension", "Calm Utility"], ["minimal", "knowledge"]),
        m("game", "Spatial walkthrough", "Isometric Link Villa", "Stroll a tiny pixel avatar through rooms built from your saved articles; related ideas open secret doors.", "Spatial memory makes revisiting old research genuinely fun.", ["Spatial Browser", "Cozy Game"], ["game", "spatial"]),
        m("physical", "Paper desk index", "Room-Key Index Cards", "Prints one weekly index card per thematic room so your favorite ideas migrate onto your physical desk.", "Bridges digital hoarding back into calm tabletop thinking.", ["Print Workflow", "Knowledge Kit"], ["analog", "print"]),
    ],
    "Third-Place Radar": [
        m("smaller", "Personal field notes", "Quiet Bench Log", "A private pocket map for logging only places where you felt unexpectedly peaceful—light, breeze, sound level.", "Starts as an immediately useful solo journal before needing a crowd.", ["Personal Map App", "Field Journal"], ["calm", "geo"]),
        m("social", "Trust-only circles", "Friend-Vouched Corners", "See only quiet cafes and reading benches vouched for by up to fifteen friends—never exposed to mass viral crowds.", "Protects peaceful spots from getting ruined by algorithmic popularity.", ["Small-Circle Map", "Mobile App"], ["social", "city"]),
        m("withoutAi", "Printed pocket guide", "Neighborhood Quiet Zine", "A seasonal risograph pocket map of ten sunlit benches and quiet tea rooms curated by local walkers.", "Tactile, offline, and deeply rooted in one real district.", ["Pocket Map Zine", "Local Print"], ["print", "places"]),
    ],
    "Shadow Theater Storyteller": [
        m("physical", "Bedside lamp projector", "Cardboard Shadow Kit", "Cut-out paper puppets plus a phone-torch stand projecting giant animated folklore across bedroom ceilings.", "Turns screen time back into luminous real-room theater.", ["Family Craft Kit", "Physical Toy"], ["physical", "family"]),
        m("game", "Two-hand puppetry", "Silhouette Improv Stage", "Two players control opposite hands on an iPad screen as real-time shadows react to narrative prompts.", "Turns bedtime or rainy afternoons into hilarious collaborative theater.", ["iPad Co-op Toy", "Story Game"], ["game", "story"]),
        m("stranger", "Folklore remix", "Shadow Bestiary", "Draw any crooked hand shadow and the stage weaves a quiet three-sentence folktale starring your silhouette.", "Celebrates accidental shapes and playful imagination.", ["Interactive Art Toy", "Narrative App"], ["art", "play"]),
    ],
    "Forager's Daily Prompt": [
        m("smaller", "One-photo spark", "Color-Swatch Walk", "Snap one surprising color pairing on a ten-minute walk to generate a tiny creative constraint for tonight.", "Ultra-light ritual that breaks desk tunnel vision immediately.", ["Camera Prompt Toy", "Minimal App"], ["creativity", "minimal"]),
        m("social", "Walking club swap", "Found-Object Relay", "Four friends each log one street texture before noon; everyone makes a 5-minute sketch or prototype from the shared trio.", "Shared raw ingredients yield wildly divergent creative results.", ["Creative Club App", "Weekly Ritual"], ["social", "creativity"]),
        m("physical", "Pocket deck", "Field Forager Deck", "Thirty-six waxed pocket cards with outdoor gathering prompts you pull before stepping out the door.", "Zero phone distractions while wandering outside.", ["Pocket Card Deck", "Analog Tool"], ["analog", "walk"]),
    ],
    "Gift-Only Micro-Press": [
        m("smaller", "One-essay pass", "Chain-Letter Essay", "An essay that only lives as long as each reader passes their single copy onward within 72 hours.", "Creates thrilling living circulation for indie writing.", ["Web Publishing Toy", "Indie Press"], ["reading", "ephemeral"]),
        m("physical", "Bookshop shelf", "Hand-Stamped Gift Books", "Tiny chapbooks sold only in pairs—one for yourself, one stamped 'must be given away within a week.'", "Turns indie bookstores into engines of personal recommendation.", ["Chapbook Print", "Bookstore Model"], ["print", "generosity"]),
        m("game", "Provenance map", "Book-Hop Lineage", "Each gifted digital zine records only the cities and short one-line dedications from everyone who passed it along.", "Turns every reader into a co-author of the work's journey.", ["Reading Artifact", "Social Map"], ["social", "maps"]),
    ],
    "Pocket Decision Coin": [
        m("soloBuildable", "Phone-tilt coin", "Gravity Flip Widget", "Flick your phone wrist once to spin a weighted virtual brass coin calibrated to your three preset tie-breakers.", "Zero hardware cost—instant relief for minor evening indecision.", ["Minimal Mobile Toy", "Widget"], ["minimal", "focus"]),
        m("game", "Playful chaos coin", "Side-Quest Die", "A twelve-sided pocket brass die whose faces trigger tiny spontaneous detours—'walk one stop early', 'order the unfamiliar tea.'", "Replaces choice paralysis with miniature daily adventure.", ["Pocket Object", "Play Toy"], ["game", "serendipity"]),
        m("withoutAi", "Pure wooden talisman", "Two-Word Cedar Token", "A hand-sanded cedar coin engraved simply with 'BEGIN' and 'REST' to break evening overthinking.", "Zero electronics—pure tactile clarity in your pocket.", ["Craft Object", "Minimal Hardware"], ["analog", "calm"]),
    ],
    "Kinetic Poetry Wall": [
        m("smaller", "Cafe window strip", "E-Ink Doorway Haiku", "A narrow e-ink ticker over a shop door shifting one syllable softly whenever the door chime rings.", "Affordable single-shop scale that delights regulars every morning.", ["Shop Display", "E-Ink Sign"], ["typography", "city"]),
        m("soloBuildable", "Webcam desktop toy", "Breathing Type Mirror", "A desktop screen saver whose poetic lines gently lean and scatter in response to laptop tilt or cursor breeze.", "Playable immediately with zero public installation permits.", ["Web/Desktop Art Toy", "Screensaver"], ["typography", "minimal"]),
        m("game", "Sidewalk co-op", "Word-Herding Plaza", "Two pedestrians walking in opposite directions accidentally herd floating projected letters into surprise verses.", "Sparks spontaneous smiles between passing strangers.", ["Public Installation", "Playable Art"], ["game", "city"]),
    ],
    "Map of Unbuilt Cities": [
        m("smaller", "Solo sketchbook toy", "One-Block Myth Maker", "Place five hand-inked architectural stamps—bridge, observatory, tea stair—to sketch one impossible city block a day.", "Inviting bite-sized canvas prevents blank-map overwhelm.", ["iPad Drawing Toy", "Daily Worldbuilder"], ["maps", "minimal"]),
        m("physical", "Tabletop map game", "Ink-Stamp Atlas Game", "Friends take turns stamping wooden map blocks onto butcher paper while naming impossible local customs.", "Physical rubber stamps make collaborative worldbuilding irresistibly tactile.", ["Tabletop Game", "Craft Kit"], ["tabletop", "art"]),
        m("stranger", "Living cartographic drift", "Eroding Paper Atlas", "Neighborhoods no one visits for a month slowly turn into sketched sea monsters and fog until rediscovered.", "Makes neglected corners feel mysterious rather than abandoned.", ["Collaborative Web Atlas", "Slow Game"], ["worldbuilding", "ephemeral"]),
    ],
    "Sun-Powered Field Synth": [
        m("soloBuildable", "Phone light-sensor toy", "Window-Light Synth", "Use your phone's ambient light sensor so passing clouds and window blinds play living harmonic drones.", "Immediate software prototype of solar-modulated sound with zero soldering.", ["Mobile Synth Toy", "Audio Experiment"], ["audio", "minimal"]),
        m("game", "Outdoor sound hunt", "Sunbeam Jammer", "Walk through dappled park trees to chop sunlight into rhythmic arpeggios and record 15-second loops.", "Turns tree canopies and afternoon light into physical musical instruments.", ["Outdoor Audio Game", "Mobile/Hardware Toy"], ["game", "music"]),
        m("social", "Picnic chorus", "Solar Choir Stones", "Four palm-sized solar beepers placed on a park blanket harmonize whenever people cast playful shadows over them.", "Instant screenless outdoor music toy for friends and kids.", ["Hardware Set", "Picnic Toy"], ["social", "hardware"]),
    ],
    "Craft Apprenticeship Ledger": [
        m("smaller", "Solo 100-hour log", "Slow-Hours Studio Card", "A quiet visual punch-card celebrating every focused hour of woodcraft, code, or pottery—zero streaks, just cumulative craft.", "Honors lifelong practice without gamified pressure.", ["Craft Journal", "Minimal App"], ["craft", "calm"]),
        m("physical", "Workshop passport", "Wax-Stamped Guild Book", "A pocket linen booklet where independent workshops stamp completed skill hours in real ink.", "Physical provenance carries pride no LinkedIn badge matches.", ["Print Booklet", "Guild Program"], ["analog", "community"]),
        m("game", "Skill-tree tapestry", "Living Craft Constellation", "Visualize a town's shared skills as glowing stars connecting mentors, apprentices, and borrowed tools.", "Reveals hidden neighborhood abundance at a single glance.", ["Civic Map", "Community Platform"], ["maps", "economics"]),
    ],
    "Dusk Threshold Journal": [
        m("smaller", "One-word twilight check", "Golden-Hour Word", "Unlocks for twenty minutes at sunset to capture one single word and the current sky gradient.", "Minimalism turns twilight reflection into a cherished breath.", ["Calm Journal", "Sky Widget"], ["calm", "minimal"]),
        m("social", "Silent twilight room", "Shared Horizon Line", "See tiny anonymous dots of people watching the exact same sunset longitude quietly writing beside you.", "Poetic planetary solidarity with zero feeds or chat noise.", ["Ambient Social App", "Poetic Utility"], ["social", "time"]),
        m("physical", "Solar desk clock", "Twilight Chime Dial", "A matte desk dial that softly chimes once at local civil twilight as a cue to close your laptop.", "Reclaims evening transition with one graceful analog signal.", ["Desk Clock", "Calm Hardware"], ["hardware", "calm"]),
    ],
    "Curiosity Trails": [
        m("smaller", "Three-card micro-trail", "Morning Rabbit-Hole Trio", "Deliver three linked 40-word cards—a marine biology fact, an ancient tool, and a design question—spaced across one day.", "Satisfies intellectual hunger in ninety seconds total without doomscrolling.", ["Daily Mobile Toy", "Micro-Digest"], ["discovery", "minimal"]),
        m("game", "Mystery deduction", "Six-Degree Trailhead", "Connect two seemingly unrelated concepts in four hops through real curated clues to unlock a rare atom.", "Playful lateral thinking strengthens creative pattern recognition.", ["Daily Logic Toy", "Knowledge Game"], ["game", "discovery"]),
        m("social", "Two-friend trail swap", "Send a Rabbit Hole", "Bundle three intriguing fragments from your week into a slow-reveal trail a friend opens one clue per day.", "Thoughtful asynchronous gift for curious friends.", ["Gift Trail App", "Social Toy"], ["social", "serendipity"]),
    ],
    "No-Feed Patron Room": [
        m("smaller", "One-table monthly letter", "Studio Workbench Postcard", "Supporters receive one clean visual tabletop snapshot of works-in-progress once a month—zero comments, just gratitude notes.", "Protects makers' focus while keeping patrons genuinely close to the craft.", ["Creator Letter", "Minimal Web Room"], ["creator", "calm"]),
        m("physical", "Quarterly studio box", "Tabletop Scraps Envelope", "Mail 50 patrons a quarterly envelope of real test prints, fabric swatches, and handwritten process notes.", "Physical studio artifacts create lifelong patron loyalty.", ["Mail Club", "Physical Subscription"], ["print", "craft"]),
        m("game", "Co-curated studio wall", "Patron Pinboard Salon", "Once a season, patrons place one quiet star on a shared sketch wall to help pick which wild prototype ships next.", "Playful, low-noise collaboration without noisy polls or comment wars.", ["Creator Studio", "Community Toy"], ["community", "play"]),
    ],
}
