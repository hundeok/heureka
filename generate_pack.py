import json
import uuid
import random

random.seed(42)

def create_atom(id, label, cat, rarity, summary, tags, novelty):
    return {
        "id": id,
        "label": label,
        "category": cat,
        "rarity": rarity,
        "summary": summary,
        "sourceName": "HEUREKA Curated",
        "sourceUrl": "",
        "tags": tags,
        "relatedAtomIds": [],
        "novelty": round(novelty, 2)
    }

def create_edge(source, target, type, directionality, weight=0.8):
    return {
        "sourceAtomId": source,
        "targetAtomId": target,
        "type": type,
        "directionality": directionality,
        "weight": round(weight, 2)
    }

def create_discovery(title, atoms, pitch, whyItWorks, forms, tags, novelty, feasibility):
    return {
        "id": str(uuid.uuid4()),
        "atomIds": atoms,
        "title": title,
        "pitch": pitch,
        "whyItWorks": whyItWorks,
        "tags": tags,
        "possibleForms": forms,
        "noveltyScore": round(novelty, 2),
        "feasibilityScore": round(feasibility, 2)
    }

atoms_data = [
    # Human Desires
    ("loneliness", "Loneliness", "emotion", "common", "The profound sense of isolation and yearning for connection.", ["emotion", "human"], 0.2),
    ("status_signaling", "Status Signaling", "desire", "common", "The human drive to communicate social hierarchy.", ["social", "psychology"], 0.3),
    ("legacy", "Legacy", "desire", "rare", "The urge to leave a permanent mark on the world.", ["existential", "future"], 0.6),
    ("belonging", "Belonging", "desire", "common", "The fundamental human need to be an accepted member of a group.", ["social", "community"], 0.1),
    
    # Human Frustrations
    ("sleep_debt", "Sleep Debt", "problem", "common", "The cumulative effect of not getting enough sleep.", ["health", "modern"], 0.4),
    ("urban_noise", "Urban Noise", "problem", "common", "The persistent background din of city life.", ["environment", "city"], 0.2),
    ("fragmented_identity", "Fragmented Identity", "problem", "rare", "The feeling of being split across multiple online personas.", ["digital", "psychology"], 0.7),
    ("information_overload", "Information Overload", "problem", "common", "The state of being overwhelmed by the volume of data.", ["digital", "stress"], 0.3),
    
    # Mechanisms
    ("auction", "Auction", "mechanism", "common", "A process of buying and selling by offering them up for bid.", ["economics", "market"], 0.1),
    ("territory_capture", "Territory Capture", "mechanism", "common", "Gaining control over a specific geographic or conceptual area.", ["strategy", "game"], 0.2),
    ("compound_growth", "Compound Growth", "mechanism", "common", "Growth that accelerates as the base increases.", ["math", "economics"], 0.3),
    ("collective_intelligence", "Collective Intelligence", "mechanism", "rare", "Shared group intelligence emerging from collaboration.", ["society", "network"], 0.8),
    ("anonymous_exchange", "Anonymous Exchange", "mechanism", "common", "Trading or communicating without revealing identities.", ["privacy", "social"], 0.5),
    
    # Technologies
    ("ambient_computing", "Ambient Computing", "technology", "rare", "Technology that is seamlessly integrated into the environment.", ["future", "hardware"], 0.9),
    ("on_device_voice", "On-device Voice", "technology", "rare", "Voice processing that happens entirely on the local hardware.", ["privacy", "ai"], 0.6),
    ("location_memory", "Location Memory", "technology", "common", "Digital records tied to physical coordinates.", ["geo", "data"], 0.5),
    ("bioluminescence", "Bioluminescence", "technology", "legendary", "Light produced by a living organism.", ["nature", "biology"], 0.9),
    ("brain_computer_interface", "Brain-Computer Interface", "technology", "legendary", "Direct communication pathway between a brain and a device.", ["future", "cybernetics"], 1.0),
    
    # Worlds and Metaphors
    ("deep_sea_ecology", "Deep-sea Ecology", "worldview", "rare", "The dark, high-pressure ecosystem of the ocean floor.", ["nature", "extreme"], 0.8),
    ("ancient_maps", "Ancient Maps", "visualMotif", "rare", "Cartography from antiquity, often blending myth and geography.", ["history", "art"], 0.7),
    ("weather_systems", "Weather Systems", "mechanism", "common", "Complex, chaotic patterns in the atmosphere.", ["nature", "chaos"], 0.4),
    ("clockwork_universe", "Clockwork Universe", "worldview", "rare", "The philosophical view of the universe as a mechanical clock.", ["philosophy", "physics"], 0.5),
    ("digital_nomadism", "Digital Nomadism", "worldview", "common", "A lifestyle of working remotely while traveling.", ["lifestyle", "work"], 0.2),
    
    # Visual Motifs
    ("neon_noir", "Neon Noir", "visualMotif", "rare", "Dark, moody atmospheres illuminated by bright neon colors.", ["art", "cinema"], 0.6),
    ("brutalism", "Brutalism", "visualMotif", "rare", "Architectural style emphasizing raw, exposed materials.", ["architecture", "design"], 0.4),
    ("geometric_patterns", "Geometric Patterns", "visualMotif", "common", "Repeating shapes and lines forming structured designs.", ["art", "math"], 0.1),
    
    # Media and Product Forms
    ("private_ritual", "Private Ritual", "medium", "rare", "A personal, repetitive action carrying deep personal meaning.", ["habit", "personal"], 0.7),
    ("interactive_fiction", "Interactive Fiction", "medium", "common", "Stories where the reader makes choices to affect the outcome.", ["story", "game"], 0.4),
    ("generative_art", "Generative Art", "medium", "rare", "Art created in whole or in part through an autonomous system.", ["art", "ai"], 0.8),
    ("hyperlocal_radio", "Hyperlocal Radio", "medium", "common", "Broadcasting restricted to a very small geographic area.", ["audio", "community"], 0.5),
    
    # Constraints
    ("ephemeral", "Ephemeral", "constraint", "rare", "Lasting for a very short time.", ["time", "design"], 0.6),
    ("offline_only", "Offline Only", "constraint", "rare", "Functioning strictly without an internet connection.", ["privacy", "tech"], 0.8),
    ("zero_ui", "Zero UI", "constraint", "rare", "Interfaces that require no visual screens to operate.", ["design", "future"], 0.9),
    
    # Business Models
    ("pay_it_forward", "Pay It Forward", "businessModel", "rare", "Paying for the next person rather than yourself.", ["social", "economics"], 0.7),
    ("data_dividend", "Data Dividend", "businessModel", "rare", "Paying users for the data they generate.", ["privacy", "economics"], 0.8),
    ("micro_tipping", "Micro-tipping", "businessModel", "common", "Giving very small amounts of money to creators continuously.", ["economics", "creator"], 0.4)
]

atoms = []
for id, label, cat, rarity, summary, tags, novelty in atoms_data:
    atoms.append(create_atom(id, label, cat, rarity, summary, tags, novelty))

edges_data = [
    # Core mappings (58 total previously, let's bump it up to >70)
    ("loneliness", "ambient_computing", "solves", 0.7),
    ("loneliness", "hyperlocal_radio", "solves", 0.8),
    ("loneliness", "private_ritual", "amplifies", 0.6),
    ("loneliness", "anonymous_exchange", "related", 0.6),
    ("loneliness", "belonging", "contrasts", 0.9),
    ("loneliness", "digital_nomadism", "amplifies", 0.8),
    ("loneliness", "ephemeral", "reflects", 0.7),
    
    ("status_signaling", "auction", "amplifies", 0.8),
    ("status_signaling", "territory_capture", "related", 0.7),
    ("status_signaling", "ancient_maps", "reflects", 0.5),
    ("status_signaling", "belonging", "related", 0.8),
    ("status_signaling", "digital_nomadism", "reflects", 0.6),
    ("status_signaling", "neon_noir", "contrasts", 0.6),
    
    ("legacy", "location_memory", "enables", 0.8),
    ("legacy", "ancient_maps", "resembles", 0.7),
    ("legacy", "interactive_fiction", "transforms", 0.6),
    ("legacy", "generative_art", "transforms", 0.8),
    ("legacy", "pay_it_forward", "related", 0.5),
    
    ("sleep_debt", "urban_noise", "amplifies", 0.9),
    ("sleep_debt", "private_ritual", "solves", 0.7),
    ("sleep_debt", "ambient_computing", "solves", 0.6),
    ("sleep_debt", "information_overload", "amplifies", 0.8),
    ("sleep_debt", "neon_noir", "resembles", 0.6),
    
    ("urban_noise", "ambient_computing", "transforms", 0.7),
    ("urban_noise", "zero_ui", "contrasts", 0.6),
    ("urban_noise", "hyperlocal_radio", "related", 0.8),
    ("urban_noise", "geometric_patterns", "transforms", 0.7),
    
    ("fragmented_identity", "anonymous_exchange", "amplifies", 0.8),
    ("fragmented_identity", "interactive_fiction", "reflects", 0.7),
    ("fragmented_identity", "digital_nomadism", "related", 0.6),
    ("fragmented_identity", "ephemeral", "amplifies", 0.8),
    
    ("information_overload", "ephemeral", "solves", 0.8),
    ("information_overload", "offline_only", "solves", 0.9),
    ("information_overload", "zero_ui", "related", 0.7),
    ("information_overload", "brutalism", "solves", 0.9),
    
    ("compound_growth", "collective_intelligence", "enables", 0.8),
    ("compound_growth", "weather_systems", "resembles", 0.6),
    ("compound_growth", "micro_tipping", "amplifies", 0.7),
    ("compound_growth", "clockwork_universe", "resembles", 0.8),
    
    ("ambient_computing", "on_device_voice", "enables", 0.9),
    ("ambient_computing", "zero_ui", "related", 0.9),
    ("ambient_computing", "bioluminescence", "resembles", 0.6),
    
    ("bioluminescence", "deep_sea_ecology", "related", 0.9),
    ("bioluminescence", "neon_noir", "resembles", 0.7),
    
    ("deep_sea_ecology", "anonymous_exchange", "resembles", 0.6),
    ("deep_sea_ecology", "offline_only", "resembles", 0.7),
    ("deep_sea_ecology", "ancient_maps", "related", 0.5),
    ("deep_sea_ecology", "weather_systems", "related", 0.6),
    
    ("brain_computer_interface", "zero_ui", "enables", 0.9),
    ("brain_computer_interface", "collective_intelligence", "enables", 0.8),
    ("brain_computer_interface", "fragmented_identity", "amplifies", 0.6),
    ("brain_computer_interface", "generative_art", "enables", 0.7),
    
    ("digital_nomadism", "offline_only", "contrasts", 0.8),
    ("digital_nomadism", "location_memory", "enables", 0.7),
    ("digital_nomadism", "belonging", "contrasts", 0.7),
    ("digital_nomadism", "territory_capture", "contrasts", 0.6),
    
    ("location_memory", "ancient_maps", "transforms", 0.8),
    ("location_memory", "territory_capture", "enables", 0.7),
    ("location_memory", "hyperlocal_radio", "related", 0.6),
    ("location_memory", "ephemeral", "contrasts", 0.8),
    
    ("generative_art", "geometric_patterns", "enables", 0.8),
    ("generative_art", "collective_intelligence", "related", 0.6),
    ("generative_art", "clockwork_universe", "reflects", 0.7),
    
    ("neon_noir", "urban_noise", "related", 0.8),
    ("neon_noir", "anonymous_exchange", "related", 0.7),
    ("neon_noir", "brutalism", "resembles", 0.6),
    
    ("pay_it_forward", "belonging", "amplifies", 0.8),
    ("pay_it_forward", "anonymous_exchange", "enables", 0.7),
    ("pay_it_forward", "micro_tipping", "related", 0.6),
    
    ("data_dividend", "information_overload", "transforms", 0.6),
    ("data_dividend", "status_signaling", "related", 0.5),
    ("data_dividend", "collective_intelligence", "enables", 0.7),
    
    ("interactive_fiction", "clockwork_universe", "reflects", 0.6),
    ("interactive_fiction", "ephemeral", "contrasts", 0.7),
    ("interactive_fiction", "private_ritual", "enables", 0.6),
    
    ("micro_tipping", "hyperlocal_radio", "enables", 0.7),
    ("micro_tipping", "compound_growth", "enables", 0.8),
    ("micro_tipping", "weather_systems", "related", 0.6)
]

edges = []
symmetric_types = {"related", "resembles", "contrasts"}

seen = set()
for source, target, type, weight in edges_data:
    min_id = min(source, target)
    max_id = max(source, target)
    key = f"{min_id}::{max_id}"
    if key in seen:
        continue
    seen.add(key)
    
    w = random.uniform(weight - 0.15, weight + 0.15)
    w = max(0.0, min(1.0, w))
    
    if type in symmetric_types:
        edges.append(create_edge(source, target, type, "bidirectional", w))
    else:
        edges.append(create_edge(source, target, type, "directed", w))

for edge in edges:
    src = edge["sourceAtomId"]
    tgt = edge["targetAtomId"]
    for a in atoms:
        if a["id"] == src and tgt not in a["relatedAtomIds"]:
            a["relatedAtomIds"].append(tgt)
        if a["id"] == tgt and edge["directionality"] == "bidirectional" and src not in a["relatedAtomIds"]:
            a["relatedAtomIds"].append(src)

discoveries_data = [
    (
        "Organic Displays",
        ["ambient_computing", "bioluminescence"],
        "Living interfaces that glow based on data.",
        "By genetically modifying bio-luminescent algae and housing them in micro-fluidic chambers, we can create ambient displays that consume zero electricity and react to environmental data naturally.",
        ["Hardware", "Art Installation", "Architecture"],
        ["hardware", "bio", "future"],
        0.95, 0.4
    ),
    (
        "Ghost Network",
        ["loneliness", "hyperlocal_radio"],
        "Anonymous, localized audio broadcasts for the lonely.",
        "People feel less isolated when they hear a live human voice. A hyper-local, short-range radio network allows anonymous venting and listening within a 1km radius, creating a sense of shared presence without social risk.",
        ["App Feature", "Physical Radio", "Community Project"],
        ["audio", "social", "community"],
        0.75, 0.85
    ),
    (
        "Sleep Auction",
        ["sleep_debt", "auction"],
        "A marketplace for buying and selling undisturbed rest.",
        "In a hyper-connected world, true rest is a premium asset. We create a 'do not disturb' bounty system where coworkers or family members bid to purchase a block of uninterrupted sleep time for someone else.",
        ["Marketplace", "Productivity Tool", "Satirical Campaign"],
        ["economics", "health", "time"],
        0.85, 0.6
    ),
    (
        "Memory Anchors",
        ["location_memory", "ephemeral"],
        "Digital messages tied to physical coordinates that decay over time.",
        "Like digital sandcastles, users leave location-based AR messages. Because they are ephemeral, they encourage immediate presence and reduce data hoarding.",
        ["AR App", "Social Media", "Game"],
        ["geo", "ar", "social"],
        0.65, 0.9
    ),
    (
        "The Hive Mind Protocol",
        ["brain_computer_interface", "collective_intelligence"],
        "Direct neural linking for problem-solving.",
        "By syncing EEG states across a small group of users, we create a 'flow state' network. When one person solves a sub-problem, the emotional reward signal is broadcast to the group, accelerating collective intuition.",
        ["Research Project", "Hardware Prototype", "Game Mechanic"],
        ["neuro", "future", "collaboration"],
        0.99, 0.2
    ),
    (
        "Ritual of Disconnection",
        ["private_ritual", "offline_only"],
        "A physical object that forces devices offline.",
        "A Faraday cage lockbox that requires a daily, deliberate ritual (like winding a spring or solving a puzzle) to open. It transforms 'going offline' from a deprivation into a celebrated act.",
        ["Physical Product", "Art Piece", "Habit Tracker"],
        ["hardware", "mindfulness", "health"],
        0.6, 0.95
    ),
    (
        "Nomadic Tax",
        ["digital_nomadism", "data_dividend"],
        "A micro-tax on remote workers to fund local communities.",
        "Digital nomads often drive up local prices. By routing a small data dividend from their internet usage directly to local infrastructure funds, we align the incentives of global workers and local residents.",
        ["Policy Proposal", "Fintech Feature", "DAO"],
        ["economics", "policy", "social"],
        0.7, 0.7
    ),
    (
        "Algorithmic Heirloom",
        ["legacy", "generative_art"],
        "An AI trained on a family's history to generate continuous art.",
        "Instead of passing down static objects, families pass down an autonomous generative model trained on their letters, photos, and voice memos. The model continuously creates new, relevant art for future generations.",
        ["Software Service", "Digital Asset", "Hardware Frame"],
        ["ai", "family", "art"],
        0.85, 0.75
    ),
    (
        "Vocal Territory",
        ["on_device_voice", "territory_capture"],
        "A game where you claim physical space by speaking to it.",
        "Using on-device voice recognition, users 'paint' a physical room with their voice. The device analyzes vocal unique signatures to grant control of smart home features only to the current 'owner' of the room.",
        ["Game Mechanic", "Smart Home Protocol", "Security Feature"],
        ["voice", "iot", "game"],
        0.75, 0.8
    ),
    (
        "Brutalist UI",
        ["brutalism", "zero_ui"],
        "Digital interfaces stripped of all pleasantries.",
        "An operating system that uses only raw text and high-contrast, unstyled elements. By intentionally removing 'user-friendly' friction-reducing design, it prevents endless scrolling and information overload.",
        ["OS Theme", "App Design", "Browser Extension"],
        ["design", "minimalism", "productivity"],
        0.55, 0.95
    ),
    (
        "Echo Chamber Escape",
        ["fragmented_identity", "interactive_fiction"],
        "A narrative game played across multiple social media accounts.",
        "To progress the story, the player must switch between different personas, experiencing how the same information is framed differently. It teaches media literacy through fragmented identity.",
        ["ARG", "Educational Tool", "Game"],
        ["narrative", "media", "social"],
        0.8, 0.85
    ),
    (
        "Weather Tipping",
        ["weather_systems", "micro_tipping"],
        "Micro-donations triggered by extreme local weather.",
        "When a user's location experiences a severe storm or heatwave, a smart contract automatically micro-tips local relief funds or unhoused support networks.",
        ["Fintech Feature", "Smart Contract", "Charity Platform"],
        ["climate", "finance", "charity"],
        0.7, 0.9
    ),
    (
        "The Shadow Exchange",
        ["anonymous_exchange", "neon_noir"],
        "A secretive, aesthetically dark marketplace for favors.",
        "Inspired by noir tropes, this is a peer-to-peer network where users trade favors rather than currency. Identity is completely obscured, relying entirely on a cryptographic reputation score.",
        ["Marketplace", "Game", "Social Experiment"],
        ["crypto", "social", "dark"],
        0.85, 0.65
    ),
    (
        "Clockwork Economy",
        ["clockwork_universe", "compound_growth"],
        "A highly deterministic, predictable financial simulation.",
        "A game or learning environment where every economic action has a visible, guaranteed, compounding reaction. It demystifies compound growth by presenting it as visible, interlocking physical gears.",
        ["Educational Game", "Visualization Tool", "App"],
        ["finance", "education", "design"],
        0.65, 0.9
    ),
    (
        "Silent Signaling",
        ["status_signaling", "ambient_computing"],
        "Status indicators that are only visible to specific sensors.",
        "Wearables that emit infrared or RF signals indicating professional or social status, readable only by augmented reality glasses or smart environments. It creates an invisible layer of social hierarchy.",
        ["Hardware Concept", "Fashion Tech", "Sci-Fi Pitch"],
        ["wearables", "social", "ar"],
        0.9, 0.5
    ),
    (
        "Pay It Forward Protocol",
        ["pay_it_forward", "belonging"],
        "A social network built entirely on giving gifts.",
        "You cannot post about yourself. You can only post when you are gifting a digital or physical item to someone else in the network. It enforces belonging through continuous generosity.",
        ["Social Network", "Community App", "Movement"],
        ["social", "community", "app"],
        0.75, 0.85
    ),
    (
        "Geometry of Noise",
        ["urban_noise", "geometric_patterns"],
        "Visualizing city soundscapes as generative architecture.",
        "A tool that takes live audio feeds from city intersections and translates the frequency and volume into complex, shifting geometric patterns, turning pollution into art.",
        ["Data Viz", "Public Art", "App"],
        ["art", "data", "city"],
        0.6, 0.9
    ),
    (
        "The Ephemeral Self",
        ["fragmented_identity", "ephemeral"],
        "Social media profiles that delete themselves every 24 hours.",
        "To relieve the pressure of maintaining a permanent digital identity, users create a completely new profile, avatar, and persona every day. Yesterday's identity is permanently erased.",
        ["Social App", "Art Project", "Mental Health Tool"],
        ["social", "psychology", "app"],
        0.8, 0.9
    ),
    (
        "Data Strike",
        ["data_dividend", "collective_intelligence"],
        "A coordinated withholding of user data to negotiate dividends.",
        "A browser extension that pools users together. When a threshold is met, the extension collectively blocks all data sharing with a specific platform until the platform agrees to pay a data dividend.",
        ["Activism Tool", "Browser Extension", "DAO"],
        ["privacy", "tech", "activism"],
        0.95, 0.6
    )
]

discoveries = []
for title, atom_ids, pitch, why, forms, tags, nov, feas in discoveries_data:
    n = random.uniform(nov - 0.1, nov + 0.1)
    f = random.uniform(feas - 0.1, feas + 0.1)
    n = max(0.0, min(1.0, n))
    f = max(0.0, min(1.0, f))
    discoveries.append(create_discovery(title, atom_ids, pitch, why, forms, tags, n, f))

universe_pack = {
    "id": "pack_core_01",
    "name": "Core Human Experience",
    "description": "The foundational set of ideas exploring desires, technologies, and mechanisms.",
    "version": "1.0.0",
    "atoms": atoms,
    "edges": edges,
    "discoveries": discoveries
}

with open("assets/data/universe_pack_v1.json", "w") as f:
    json.dump(universe_pack, f, indent=2)

print(f"Generated {len(atoms)} atoms, {len(edges)} normalized edges, and {len(discoveries)} discoveries.")
