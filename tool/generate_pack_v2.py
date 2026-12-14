"""Deterministic generator for HEUREKA Universe Pack v2 and Pack Manifest.

Preserves assets/data/universe_pack_v1.json untouched and emits:
  - assets/data/universe_pack_v2.json (schemaVersion: 2)
  - assets/data/pack_manifest.json (manifestVersion: 1)
"""

from __future__ import annotations

import hashlib
import json
import random
from pathlib import Path

from data_core_v2_mutations import BESPOKE_MUTATIONS
from data_event_museum_night import (
    MUSEUM_NIGHT_ATOMS,
    MUSEUM_NIGHT_DISCOVERIES,
    MUSEUM_NIGHT_EDGES,
)
from data_theme_nocturne import (
    NOCTURNE_ATOMS,
    NOCTURNE_DISCOVERIES,
    NOCTURNE_EDGES,
)

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "assets" / "data"

RNG = random.Random(20260808)


def stable_id(prefix: str, key: str) -> str:
    digest = hashlib.sha256(key.encode("utf-8")).hexdigest()[:12]
    return f"{prefix}_{digest}"


def make_atom(
    atom_id: str,
    label: str,
    category: str,
    rarity: str,
    summary: str,
    source_name: str,
    tags: list[str],
    novelty: float,
) -> dict:
    return {
        "id": atom_id,
        "label": label,
        "category": category,
        "rarity": rarity,
        "summary": summary,
        "sourceName": source_name,
        "sourceUrl": "",
        "tags": tags,
        "relatedAtomIds": [],
        "novelty": round(novelty, 2),
    }


def make_mutation(
    axis: str,
    label: str,
    title: str,
    pitch: str,
    why_it_works: str,
    possible_forms: list[str],
    tags: list[str],
) -> dict:
    return {
        "axis": axis,
        "label": label,
        "title": title,
        "pitch": pitch,
        "whyItWorks": why_it_works,
        "possibleForms": possible_forms,
        "tags": tags,
    }


# 80 curated Idea Atoms across all 11 IdeaCategory values.
# Retains all 36 original v1 atom IDs + adds 44 fresh, vivid cross-domain atoms.
ATOMS_SPEC = [
    # --- Human Desires & Emotions (12) ---
    ("loneliness", "Loneliness", "emotion", "common", "The quiet ache of isolation and unspoken longing for human presence.", "Social Psychology", ["emotion", "human"], 0.22),
    ("status_signaling", "Status Signaling", "desire", "common", "The subtle drive to communicate taste, belonging, or rank.", "Behavioral Economics", ["social", "psychology"], 0.31),
    ("legacy", "Legacy", "desire", "rare", "The urge to leave an enduring trace that outlives the moment.", "Existential Philosophy", ["existential", "future"], 0.62),
    ("belonging", "Belonging", "desire", "common", "The fundamental human need to feel held inside a shared circle.", "Social Anthropology", ["social", "community"], 0.14),
    ("nostalgia", "Nostalgia", "emotion", "common", "Bittersweet longing for a remembered place, texture, or season.", "Memory Studies", ["memory", "emotion"], 0.28),
    ("awe", "Awe", "emotion", "rare", "The humbling expansion felt when encountering something vast or mysterious.", "Cognitive Science", ["wonder", "emotion"], 0.68),
    ("playful_mischief", "Playful Mischief", "desire", "common", "The delight of harmless surprise, bending rules, and shared winks.", "Game Design", ["play", "humor"], 0.44),
    ("mastery", "Craft Mastery", "desire", "common", "Deep satisfaction from slow skill growth and tactile precision.", "Craft Studies", ["skill", "craft"], 0.35),
    ("serendipity", "Serendipity", "concept", "rare", "The art of stumbling onto valuable connections you never searched for.", "Information Theory", ["discovery", "chance"], 0.72),
    ("solitude", "Chosen Solitude", "emotion", "common", "Restorative aloneness sought freely rather than endured.", "Contemplative Studies", ["calm", "emotion"], 0.39),
    ("curiosity", "Curiosity", "desire", "common", "The itch to poke at an unknown boundary just to see what moves.", "Cognitive Psychology", ["exploration", "play"], 0.25),
    ("quiet_pride", "Quiet Pride", "emotion", "rare", "Private satisfaction in making something cared for, even unseen.", "Behavioral Psychology", ["craft", "emotion"], 0.56),

    # --- Human Frustrations & Problems (9) ---
    ("sleep_debt", "Sleep Debt", "problem", "common", "The compounding fog of chronically short, fragmented rest.", "Sleep Medicine", ["health", "modern"], 0.38),
    ("urban_noise", "Urban Noise", "problem", "common", "The relentless mechanical hum saturating modern city streets.", "Acoustic Ecology", ["environment", "city"], 0.26),
    ("fragmented_identity", "Fragmented Identity", "problem", "rare", "Feeling split into incompatible personas across apps and feeds.", "Digital Sociology", ["digital", "psychology"], 0.69),
    ("information_overload", "Info Overload", "problem", "common", "Mental paralysis caused by consuming far more signals than one can digest.", "Media Ecology", ["digital", "stress"], 0.33),
    ("creative_block", "Creative Block", "problem", "common", "Freezing in front of a blank canvas with no first spark to pull on.", "Creative Process", ["creativity", "friction"], 0.34),
    ("decision_fatigue", "Decision Fatigue", "problem", "common", "Eroding judgment after making hundreds of tiny daily choices.", "Behavioral Psychology", ["focus", "friction"], 0.36),
    ("digital_clutter", "Digital Clutter", "problem", "common", "Thousands of forgotten screenshots, tabs, and notes gathering dust.", "Personal Knowledge", ["digital", "memory"], 0.29),
    ("passive_scrolling", "Passive Scrolling", "problem", "common", "Losing evenings to algorithmic feeds that leave no lasting spark.", "Attention Economics", ["attention", "digital"], 0.32),
    ("commute_limbo", "Commute Limbo", "problem", "common", "The dead transit minutes spent suspended between home and work.", "Urban Sociology", ["transit", "city"], 0.24),

    # --- Mechanisms (12) ---
    ("auction", "Auction", "mechanism", "common", "Price and attention discovery through competitive bidding rounds.", "Mechanism Design", ["economics", "market"], 0.19),
    ("territory_capture", "Territory Capture", "mechanism", "common", "Claiming and defending contested spatial or conceptual regions.", "Strategy Games", ["strategy", "game"], 0.27),
    ("compound_growth", "Compound Growth", "mechanism", "common", "Small repeated gains feeding back on themselves into exponential curves.", "Systems Dynamics", ["math", "economics"], 0.37),
    ("collective_intelligence", "Collective Intelligence", "mechanism", "rare", "Group insight emerging from lightweight, decentralized signals.", "Complexity Science", ["society", "network"], 0.78),
    ("anonymous_exchange", "Anonymous Exchange", "mechanism", "common", "Trading thoughts, help, or gifts without exposing personal identity.", "Privacy Engineering", ["privacy", "social"], 0.51),
    ("weather_systems", "Weather Systems", "mechanism", "common", "Shifting atmospheric patterns where tiny changes reshape local climate.", "Meteorology", ["nature", "chaos"], 0.43),
    ("asymmetrical_coop", "Asymmetric Co-op", "mechanism", "rare", "Two players with completely different senses or tools solving one goal.", "Game Design", ["coop", "game"], 0.74),
    ("pheromone_trails", "Pheromone Trails", "mechanism", "rare", "Indirect coordination where past visitors leave fading paths for others.", "Entomology", ["swarm", "navigation"], 0.79),
    ("foraging_loop", "Foraging Loop", "mechanism", "common", "Wandering an abundant landscape to gather rare fragments by curiosity.", "Behavioral Ecology", ["exploration", "collection"], 0.48),
    ("slow_reveal", "Slow Reveal", "mechanism", "rare", "Information that unfolds gradually over hours or days instead of instantly.", "Interaction Design", ["pacing", "anticipation"], 0.63),
    ("gift_economy", "Gift Economy", "mechanism", "rare", "Circulating value through unpriced generosity and mutual trust.", "Economic Anthropology", ["social", "generosity"], 0.67),
    ("memory_palace", "Memory Palace", "concept", "rare", "Anchoring abstract knowledge onto familiar imagined spatial landmarks.", "Classical Rhetoric", ["spatial", "memory"], 0.64),

    # --- Technologies (12) ---
    ("ambient_computing", "Ambient Computing", "technology", "rare", "Computation woven quietly into rooms and objects without demanding gaze.", "Calm Technology", ["future", "hardware"], 0.87),
    ("on_device_voice", "On-device Voice", "technology", "rare", "Private speech understanding running entirely on local silicon.", "Edge AI", ["privacy", "voice"], 0.61),
    ("location_memory", "Location Memory", "technology", "common", "Digital traces anchored to real-world coordinates and neighborhoods.", "Geospatial Computing", ["geo", "data"], 0.52),
    ("bioluminescence", "Bioluminescence", "technology", "legendary", "Cold, living light emitted chemically by organisms without electricity.", "Marine Biology", ["nature", "biology"], 0.92),
    ("brain_computer_interface", "Brain-Computer Interface", "technology", "legendary", "Direct neural sensing linking subtle cognitive states to interfaces.", "Neuroengineering", ["future", "cybernetics"], 0.98),
    ("spatial_audio", "Spatial Audio", "technology", "common", "Directional soundscapes placed seamlessly around a listener's head.", "Audio Engineering", ["audio", "immersive"], 0.54),
    ("e_ink_surfaces", "E-Ink Surfaces", "technology", "rare", "Paper-like reflective displays that hold images using zero idle power.", "Display Engineering", ["hardware", "calm"], 0.66),
    ("mesh_networks", "Mesh Networks", "technology", "rare", "Peer-to-peer local networking that operates without cell towers or servers.", "Distributed Systems", ["offline", "network"], 0.77),
    ("haptic_language", "Haptic Language", "technology", "rare", "Nuanced tactile pulses conveying status and emotion without a screen.", "Human-Computer Interaction", ["tactile", "interface"], 0.73),
    ("plant_bioacoustics", "Plant Bioacoustics", "technology", "legendary", "Detecting ultrasonic stress clicks and micro-signals emitted by plants.", "Botanical Biophysics", ["nature", "sensors"], 0.94),
    ("camera_obscura", "Optical Projection", "concept", "rare", "Bending real daylight and shadows directly onto walls as living imagery.", "Optical Physics", ["light", "analog"], 0.71),
    ("micro_sensors", "Micro Sensors", "technology", "common", "Tiny low-power sensors measuring air pressure, tilt, light, and motion.", "Embedded Systems", ["iot", "sensing"], 0.46),

    # --- Worlds, Nature & Metaphors (10) ---
    ("deep_sea_ecology", "Deep-sea Ecology", "worldview", "rare", "High-pressure abyssal ecosystems lit only by rare living sparks.", "Marine Biology", ["nature", "extreme"], 0.82),
    ("clockwork_universe", "Clockwork Universe", "worldview", "rare", "A cosmos understood as interlocking brass gears and precise rhythms.", "History of Science", ["philosophy", "physics"], 0.55),
    ("digital_nomadism", "Digital Nomadism", "worldview", "common", "Living lightly across cities while carrying work inside a backpack.", "Modern Culture", ["lifestyle", "work"], 0.23),
    ("mycelium_networks", "Mycelium Web", "worldview", "rare", "Underground fungal threads trading nutrients and warnings across forests.", "Mycology", ["nature", "network"], 0.84),
    ("orbital_mechanics", "Orbital Mechanics", "concept", "rare", "Bodies held in graceful balance through gravity, distance, and momentum.", "Astrophysics", ["space", "physics"], 0.76),
    ("liminal_spaces", "Liminal Spaces", "worldview", "rare", "Quiet transitional thresholds—empty stations, dusk hallways, waiting rooms.", "Architectural Theory", ["atmosphere", "place"], 0.75),
    ("wabi_sabi", "Wabi-Sabi", "worldview", "rare", "Finding quiet beauty in patina, impermanence, and gentle imperfection.", "Japanese Aesthetics", ["aesthetics", "calm"], 0.65),
    ("third_places", "Third Places", "concept", "common", "Informal neighborhood hangouts that are neither home nor workplace.", "Urban Sociology", ["community", "city"], 0.45),
    ("tide_pools", "Tide Pools", "worldview", "rare", "Miniature worlds that refill and reset with every rising and falling tide.", "Coastal Ecology", ["nature", "cycles"], 0.70),
    ("night_market", "Night Market", "worldview", "common", "Lively after-dark street commons filled with craft stalls and chance encounters.", "Cultural Geography", ["city", "social"], 0.47),

    # --- Visual Motifs (7) ---
    ("ancient_maps", "Ancient Maps", "visualMotif", "rare", "Hand-inked cartography blending real coastlines with imagined sea monsters.", "History of Cartography", ["history", "art"], 0.68),
    ("neon_noir", "Neon Noir", "visualMotif", "rare", "Rain-slicked midnight shadows pierced by vivid electric reflections.", "Cinema Studies", ["art", "cinema"], 0.59),
    ("brutalism", "Brutalism", "visualMotif", "rare", "Honest raw concrete geometry stripped of ornament or soft disguise.", "Architecture", ["architecture", "design"], 0.42),
    ("geometric_patterns", "Geometric Patterns", "visualMotif", "common", "Mathematical tessellations and rhythmic symmetry across surfaces.", "Islamic & Modern Art", ["art", "math"], 0.18),
    ("shadow_puppetry", "Shadow Puppetry", "visualMotif", "rare", "Expressive silhouettes animated behind backlit translucent screens.", "Performing Arts", ["theater", "light"], 0.77),
    ("risograph_print", "Risograph Print", "visualMotif", "rare", "Tactile soy-ink layering with slight misregistration and warm grain.", "Printmaking", ["art", "print"], 0.66),
    ("kinetic_typography", "Kinetic Type", "visualMotif", "common", "Letterforms that breathe, stretch, and carry emotion through motion.", "Graphic Design", ["typography", "motion"], 0.49),

    # --- Media & Product Forms (8) ---
    ("private_ritual", "Private Ritual", "medium", "rare", "A small repeated personal ceremony that marks time with intention.", "Ritual Studies", ["habit", "personal"], 0.67),
    ("interactive_fiction", "Interactive Fiction", "medium", "common", "Branching narrative worlds shaped by subtle reader choices.", "Narrative Design", ["story", "game"], 0.41),
    ("generative_art", "Generative Art", "medium", "rare", "Living artwork co-authored with autonomous rules and chance.", "Computational Art", ["art", "generative"], 0.81),
    ("hyperlocal_radio", "Hyperlocal Radio", "medium", "common", "Intimate neighborhood audio broadcasts reachable only a few blocks away.", "Community Media", ["audio", "community"], 0.53),
    ("field_recording", "Field Recording", "medium", "common", "Capturing real ambient textures—rain, trains, birds, footsteps—as archives.", "Sound Art", ["audio", "archive"], 0.50),
    ("tabletop_rpg", "Tabletop RPG", "medium", "common", "Collaborative storytelling driven by prompts, dice, and shared imagination.", "Game Design", ["story", "social"], 0.44),
    ("pocket_hardware", "Pocket Hardware", "medium", "rare", "A single-purpose palm-sized gadget built for one tactile delight.", "Industrial Design", ["hardware", "object"], 0.76),
    ("walking_tour", "Walking Tour", "medium", "common", "Storytelling experienced at foot speed across real city blocks.", "Urban Design", ["geo", "story"], 0.37),

    # --- Constraints (5) ---
    ("ephemeral", "Ephemeral", "constraint", "rare", "Built to dissolve gracefully after hours or a single season.", "Interaction Design", ["time", "design"], 0.61),
    ("offline_only", "Offline Only", "constraint", "rare", "Works completely disconnected from the cloud, feeds, and trackers.", "Local-First Software", ["privacy", "local"], 0.79),
    ("zero_ui", "Zero UI", "constraint", "rare", "Interfaces operated through voice, gesture, or space without visual chrome.", "Interface Design", ["design", "future"], 0.88),
    ("once_a_day", "Once a Day", "constraint", "common", "Limited deliberately to a single meaningful turn every 24 hours.", "Calm Design", ["pacing", "calm"], 0.46),
    ("one_button_only", "One-Button Only", "constraint", "rare", "Every interaction expressed through timing and rhythm on a single input.", "Minimalist Game Design", ["minimal", "hardware"], 0.72),

    # --- Business Models (5) ---
    ("pay_it_forward", "Pay It Forward", "businessModel", "rare", "Each participant quietly funds the entry of the next stranger.", "Civic Economics", ["social", "economics"], 0.69),
    ("data_dividend", "Data Dividend", "businessModel", "rare", "Returning measurable economic value to the people who generate data.", "Digital Economics", ["privacy", "economics"], 0.78),
    ("micro_tipping", "Micro-tipping", "businessModel", "common", "Frictionless tiny expressions of gratitude flowing directly to makers.", "Creator Economy", ["economics", "creator"], 0.40),
    ("patronage_circle", "Patronage Circle", "businessModel", "common", "Small groups sustaining an independent artist or studio together.", "Cultural Economics", ["community", "creator"], 0.47),
    ("time_banking", "Time Banking", "businessModel", "rare", "Exchanging hours of craft and care on equal terms instead of cash.", "Alternative Economics", ["community", "economics"], 0.71),
]

assert len(ATOMS_SPEC) == 80, f"Expected 80 atoms, got {len(ATOMS_SPEC)}"

# Curated semantic edges (~185 normalized edges).
# Preserves key v1 strengths (loneliness -> belonging 0.92, digital_nomadism 0.86)
# and guarantees every single atom has >= 3 meaningful connections.
EDGES_SPEC = [
    # --- Core v1 edges preserved & refined ---
    ("loneliness", "belonging", "contrasts", 0.92),
    ("loneliness", "digital_nomadism", "amplifies", 0.86),
    ("loneliness", "hyperlocal_radio", "solves", 0.80),
    ("loneliness", "ambient_computing", "solves", 0.71),
    ("loneliness", "private_ritual", "amplifies", 0.63),
    ("loneliness", "anonymous_exchange", "related", 0.61),
    ("loneliness", "ephemeral", "reflects", 0.68),
    ("loneliness", "solitude", "contrasts", 0.84),
    ("loneliness", "third_places", "solves", 0.82),

    ("status_signaling", "auction", "amplifies", 0.81),
    ("status_signaling", "territory_capture", "related", 0.72),
    ("status_signaling", "ancient_maps", "reflects", 0.52),
    ("status_signaling", "belonging", "related", 0.79),
    ("status_signaling", "digital_nomadism", "reflects", 0.59),
    ("status_signaling", "neon_noir", "contrasts", 0.60),
    ("status_signaling", "quiet_pride", "contrasts", 0.83),

    ("legacy", "location_memory", "enables", 0.82),
    ("legacy", "ancient_maps", "resembles", 0.73),
    ("legacy", "interactive_fiction", "transforms", 0.64),
    ("legacy", "generative_art", "transforms", 0.83),
    ("legacy", "pay_it_forward", "related", 0.57),
    ("legacy", "wabi_sabi", "contrasts", 0.71),

    ("sleep_debt", "urban_noise", "amplifies", 0.89),
    ("sleep_debt", "private_ritual", "solves", 0.76),
    ("sleep_debt", "ambient_computing", "solves", 0.65),
    ("sleep_debt", "information_overload", "amplifies", 0.81),
    ("sleep_debt", "neon_noir", "resembles", 0.58),
    ("sleep_debt", "once_a_day", "solves", 0.72),
    ("sleep_debt", "e_ink_surfaces", "solves", 0.74),

    ("urban_noise", "ambient_computing", "transforms", 0.71),
    ("urban_noise", "zero_ui", "contrasts", 0.62),
    ("urban_noise", "hyperlocal_radio", "related", 0.78),
    ("urban_noise", "geometric_patterns", "transforms", 0.69),
    ("urban_noise", "field_recording", "transforms", 0.87),
    ("urban_noise", "spatial_audio", "transforms", 0.80),

    ("fragmented_identity", "anonymous_exchange", "amplifies", 0.79),
    ("fragmented_identity", "interactive_fiction", "reflects", 0.74),
    ("fragmented_identity", "digital_nomadism", "related", 0.61),
    ("fragmented_identity", "ephemeral", "amplifies", 0.82),
    ("fragmented_identity", "shadow_puppetry", "resembles", 0.70),

    ("information_overload", "ephemeral", "solves", 0.81),
    ("information_overload", "offline_only", "solves", 0.90),
    ("information_overload", "zero_ui", "related", 0.73),
    ("information_overload", "brutalism", "solves", 0.85),
    ("information_overload", "decision_fatigue", "amplifies", 0.86),
    ("information_overload", "passive_scrolling", "amplifies", 0.88),
    ("information_overload", "digital_clutter", "amplifies", 0.84),

    ("compound_growth", "collective_intelligence", "enables", 0.79),
    ("compound_growth", "weather_systems", "resembles", 0.62),
    ("compound_growth", "micro_tipping", "amplifies", 0.73),
    ("compound_growth", "clockwork_universe", "resembles", 0.81),
    ("compound_growth", "mastery", "enables", 0.78),

    ("ambient_computing", "on_device_voice", "enables", 0.89),
    ("ambient_computing", "zero_ui", "related", 0.91),
    ("ambient_computing", "bioluminescence", "resembles", 0.66),
    ("ambient_computing", "e_ink_surfaces", "enables", 0.83),
    ("ambient_computing", "micro_sensors", "enables", 0.85),

    ("bioluminescence", "deep_sea_ecology", "related", 0.91),
    ("bioluminescence", "neon_noir", "resembles", 0.70),
    ("bioluminescence", "plant_bioacoustics", "resembles", 0.76),
    ("bioluminescence", "camera_obscura", "related", 0.64),

    ("deep_sea_ecology", "anonymous_exchange", "resembles", 0.61),
    ("deep_sea_ecology", "offline_only", "resembles", 0.71),
    ("deep_sea_ecology", "ancient_maps", "related", 0.55),
    ("deep_sea_ecology", "weather_systems", "related", 0.60),
    ("deep_sea_ecology", "tide_pools", "related", 0.77),
    ("deep_sea_ecology", "awe", "amplifies", 0.84),

    ("brain_computer_interface", "zero_ui", "enables", 0.88),
    ("brain_computer_interface", "collective_intelligence", "enables", 0.82),
    ("brain_computer_interface", "fragmented_identity", "amplifies", 0.63),
    ("brain_computer_interface", "generative_art", "enables", 0.74),
    ("brain_computer_interface", "haptic_language", "related", 0.67),

    ("digital_nomadism", "offline_only", "contrasts", 0.77),
    ("digital_nomadism", "location_memory", "enables", 0.73),
    ("digital_nomadism", "belonging", "contrasts", 0.75),
    ("digital_nomadism", "territory_capture", "contrasts", 0.61),
    ("digital_nomadism", "third_places", "related", 0.78),

    ("location_memory", "ancient_maps", "transforms", 0.83),
    ("location_memory", "territory_capture", "enables", 0.74),
    ("location_memory", "hyperlocal_radio", "related", 0.66),
    ("location_memory", "ephemeral", "contrasts", 0.79),
    ("location_memory", "walking_tour", "enables", 0.86),
    ("location_memory", "pheromone_trails", "resembles", 0.81),

    ("generative_art", "geometric_patterns", "enables", 0.81),
    ("generative_art", "collective_intelligence", "related", 0.64),
    ("generative_art", "clockwork_universe", "reflects", 0.72),
    ("generative_art", "risograph_print", "transforms", 0.78),
    ("generative_art", "kinetic_typography", "enables", 0.75),

    ("neon_noir", "urban_noise", "related", 0.78),
    ("neon_noir", "anonymous_exchange", "related", 0.71),
    ("neon_noir", "brutalism", "resembles", 0.63),
    ("neon_noir", "night_market", "related", 0.76),
    ("neon_noir", "liminal_spaces", "resembles", 0.72),

    ("pay_it_forward", "belonging", "amplifies", 0.81),
    ("pay_it_forward", "anonymous_exchange", "enables", 0.73),
    ("pay_it_forward", "micro_tipping", "related", 0.64),
    ("pay_it_forward", "gift_economy", "related", 0.88),

    ("data_dividend", "information_overload", "transforms", 0.63),
    ("data_dividend", "status_signaling", "related", 0.54),
    ("data_dividend", "collective_intelligence", "enables", 0.74),
    ("data_dividend", "time_banking", "related", 0.66),

    ("interactive_fiction", "clockwork_universe", "reflects", 0.62),
    ("interactive_fiction", "ephemeral", "contrasts", 0.71),
    ("interactive_fiction", "private_ritual", "enables", 0.64),
    ("interactive_fiction", "tabletop_rpg", "related", 0.87),

    ("micro_tipping", "hyperlocal_radio", "enables", 0.71),
    ("micro_tipping", "weather_systems", "related", 0.60),
    ("micro_tipping", "patronage_circle", "related", 0.80),

    # --- New v2 rich cross-domain edges ---
    ("nostalgia", "ancient_maps", "amplifies", 0.77),
    ("nostalgia", "field_recording", "amplifies", 0.84),
    ("nostalgia", "liminal_spaces", "reflects", 0.81),
    ("nostalgia", "risograph_print", "resembles", 0.69),
    ("nostalgia", "memory_palace", "enables", 0.76),

    ("awe", "orbital_mechanics", "amplifies", 0.85),
    ("awe", "camera_obscura", "amplifies", 0.75),
    ("awe", "plant_bioacoustics", "amplifies", 0.79),
    ("awe", "mycelium_networks", "amplifies", 0.81),

    ("playful_mischief", "asymmetrical_coop", "amplifies", 0.82),
    ("playful_mischief", "one_button_only", "enables", 0.74),
    ("playful_mischief", "night_market", "related", 0.68),
    ("playful_mischief", "shadow_puppetry", "related", 0.71),
    ("playful_mischief", "curiosity", "amplifies", 0.79),

    ("mastery", "wabi_sabi", "reflects", 0.75),
    ("mastery", "quiet_pride", "amplifies", 0.86),
    ("mastery", "pocket_hardware", "related", 0.67),
    ("mastery", "tabletop_rpg", "related", 0.58),

    ("serendipity", "foraging_loop", "enables", 0.87),
    ("serendipity", "pheromone_trails", "enables", 0.80),
    ("serendipity", "night_market", "resembles", 0.78),
    ("serendipity", "creative_block", "solves", 0.89),
    ("serendipity", "curiosity", "amplifies", 0.85),

    ("solitude", "private_ritual", "amplifies", 0.82),
    ("solitude", "wabi_sabi", "reflects", 0.79),
    ("solitude", "offline_only", "enables", 0.77),
    ("solitude", "field_recording", "related", 0.68),

    ("curiosity", "foraging_loop", "enables", 0.84),
    ("curiosity", "tide_pools", "amplifies", 0.76),
    ("curiosity", "walking_tour", "amplifies", 0.74),
    ("curiosity", "slow_reveal", "amplifies", 0.81),

    ("quiet_pride", "wabi_sabi", "resembles", 0.73),
    ("quiet_pride", "patronage_circle", "related", 0.68),
    ("quiet_pride", "risograph_print", "related", 0.64),

    ("creative_block", "one_button_only", "solves", 0.76),
    ("creative_block", "tabletop_rpg", "solves", 0.79),
    ("creative_block", "walking_tour", "solves", 0.81),
    ("creative_block", "slow_reveal", "solves", 0.73),

    ("decision_fatigue", "once_a_day", "solves", 0.87),
    ("decision_fatigue", "one_button_only", "solves", 0.82),
    ("decision_fatigue", "brutalism", "solves", 0.67),
    ("decision_fatigue", "pocket_hardware", "solves", 0.74),

    ("digital_clutter", "ephemeral", "solves", 0.88),
    ("digital_clutter", "memory_palace", "solves", 0.83),
    ("digital_clutter", "tide_pools", "transforms", 0.75),
    ("digital_clutter", "wabi_sabi", "transforms", 0.69),

    ("passive_scrolling", "foraging_loop", "transforms", 0.84),
    ("passive_scrolling", "slow_reveal", "solves", 0.82),
    ("passive_scrolling", "e_ink_surfaces", "solves", 0.78),
    ("passive_scrolling", "once_a_day", "solves", 0.85),

    ("commute_limbo", "spatial_audio", "transforms", 0.83),
    ("commute_limbo", "walking_tour", "transforms", 0.79),
    ("commute_limbo", "liminal_spaces", "resembles", 0.82),
    ("commute_limbo", "pocket_hardware", "transforms", 0.72),

    ("asymmetrical_coop", "tabletop_rpg", "enables", 0.83),
    ("asymmetrical_coop", "haptic_language", "enables", 0.78),
    ("asymmetrical_coop", "mesh_networks", "enables", 0.75),

    ("pheromone_trails", "mycelium_networks", "resembles", 0.88),
    ("pheromone_trails", "collective_intelligence", "enables", 0.86),
    ("pheromone_trails", "walking_tour", "transforms", 0.77),

    ("foraging_loop", "tide_pools", "resembles", 0.80),
    ("foraging_loop", "field_recording", "enables", 0.76),

    ("slow_reveal", "once_a_day", "related", 0.84),
    ("slow_reveal", "camera_obscura", "resembles", 0.70),
    ("slow_reveal", "e_ink_surfaces", "enables", 0.79),

    ("gift_economy", "time_banking", "related", 0.86),
    ("gift_economy", "third_places", "amplifies", 0.81),
    ("gift_economy", "patronage_circle", "related", 0.75),
    ("gift_economy", "mesh_networks", "enables", 0.69),

    ("memory_palace", "ancient_maps", "resembles", 0.82),
    ("memory_palace", "liminal_spaces", "related", 0.73),
    ("memory_palace", "spatial_audio", "enables", 0.77),

    ("on_device_voice", "field_recording", "enables", 0.76),
    ("on_device_voice", "haptic_language", "related", 0.66),
    ("on_device_voice", "offline_only", "enables", 0.85),

    ("spatial_audio", "field_recording", "amplifies", 0.87),
    ("spatial_audio", "hyperlocal_radio", "amplifies", 0.78),

    ("e_ink_surfaces", "risograph_print", "resembles", 0.79),
    ("e_ink_surfaces", "kinetic_typography", "transforms", 0.68),
    ("e_ink_surfaces", "pocket_hardware", "enables", 0.86),

    ("mesh_networks", "offline_only", "enables", 0.90),
    ("mesh_networks", "hyperlocal_radio", "enables", 0.84),
    ("mesh_networks", "mycelium_networks", "resembles", 0.85),
    ("mesh_networks", "night_market", "enables", 0.73),

    ("haptic_language", "zero_ui", "enables", 0.87),
    ("haptic_language", "one_button_only", "enables", 0.81),
    ("haptic_language", "pocket_hardware", "enables", 0.84),

    ("plant_bioacoustics", "micro_sensors", "enables", 0.83),
    ("plant_bioacoustics", "mycelium_networks", "related", 0.86),
    ("plant_bioacoustics", "field_recording", "transforms", 0.78),

    ("camera_obscura", "shadow_puppetry", "enables", 0.87),
    ("camera_obscura", "liminal_spaces", "transforms", 0.74),

    ("micro_sensors", "weather_systems", "enables", 0.82),
    ("micro_sensors", "pocket_hardware", "enables", 0.84),
    ("micro_sensors", "tide_pools", "related", 0.66),

    ("orbital_mechanics", "clockwork_universe", "resembles", 0.83),
    ("orbital_mechanics", "geometric_patterns", "reflects", 0.74),
    ("orbital_mechanics", "kinetic_typography", "transforms", 0.69),

    ("third_places", "night_market", "resembles", 0.81),
    ("third_places", "time_banking", "enables", 0.78),
    ("third_places", "patronage_circle", "enables", 0.74),

    ("shadow_puppetry", "kinetic_typography", "resembles", 0.72),
    ("shadow_puppetry", "interactive_fiction", "transforms", 0.75),

    ("risograph_print", "geometric_patterns", "related", 0.71),
    ("risograph_print", "wabi_sabi", "reflects", 0.80),

    ("kinetic_typography", "brutalism", "related", 0.73),
    ("auction", "territory_capture", "related", 0.71),
    ("auction", "night_market", "related", 0.74),
    ("territory_capture", "walking_tour", "transforms", 0.76),
    ("tide_pools", "ephemeral", "resembles", 0.85),
    ("time_banking", "patronage_circle", "related", 0.72),

    # --- Ensure rich outgoing traversals from every atom ---
    ("collective_intelligence", "mycelium_networks", "resembles", 0.85),
    ("collective_intelligence", "asymmetrical_coop", "enables", 0.79),
    ("geometric_patterns", "clockwork_universe", "reflects", 0.75),
    ("geometric_patterns", "brutalism", "related", 0.67),
    ("private_ritual", "offline_only", "enables", 0.81),
    ("private_ritual", "once_a_day", "amplifies", 0.83),
    ("private_ritual", "wabi_sabi", "reflects", 0.76),
    ("field_recording", "walking_tour", "enables", 0.79),
    ("field_recording", "memory_palace", "enables", 0.74),
    ("pocket_hardware", "offline_only", "enables", 0.78),
    ("pocket_hardware", "one_button_only", "enables", 0.82),
    ("walking_tour", "third_places", "enables", 0.80),
    ("walking_tour", "serendipity", "amplifies", 0.83),
    ("once_a_day", "tabletop_rpg", "transforms", 0.76),
    ("once_a_day", "liminal_spaces", "reflects", 0.71),
    ("one_button_only", "zero_ui", "resembles", 0.77),
    ("one_button_only", "foraging_loop", "transforms", 0.68),
]

# 50 Tier-1 Curated Exact Discoveries (19 preserved v1 classics + 31 new v2 gems).
DISCOVERIES_SPEC = [
    # --- 19 preserved v1 classics ---
    (
        "Organic Displays",
        ["ambient_computing", "bioluminescence"],
        "Living interfaces that glow based on data.",
        "By housing bio-luminescent algae in micro-fluidic chambers, ambient displays consume zero electricity and respond to environmental rhythms naturally.",
        ["Hardware", "Art Installation", "Architecture"],
        ["hardware", "bio", "future"],
        0.95, 0.40,
        [
            make_mutation(
                "smaller",
                "Make it smaller",
                "Desk Tide Lamp",
                "A palm-sized glass vial whose soft glow reflects your unread messages without showing a single number.",
                "Reduces bio-display complexity to one calm ambient cue on a desk.",
                ["Desk Object", "Hardware Prototype"],
                ["hardware", "calm", "minimal"],
            ),
            make_mutation(
                "game",
                "Turn into a game",
                "Algae Weather Terrarium",
                "Care for a glowing micro-colony whose brightness shifts with real local air quality and rainfall.",
                "Living maintenance turns passive environmental data into emotional attachment.",
                ["Connected Terrarium", "Ambient Game"],
                ["bio", "game", "climate"],
            ),
            make_mutation(
                "withoutAi",
                "Without AI",
                "Pure Chemical Status Glass",
                "Zero chips or models—simple temperature and light reactions signal room comfort organically.",
                "Removes electronics entirely so the artifact ages like glass and water.",
                ["Physical Object", "Design Study"],
                ["analog", "bio", "calm"],
            ),
        ],
    ),
    (
        "Ghost Network",
        ["loneliness", "hyperlocal_radio"],
        "Anonymous, localized audio broadcasts for the lonely.",
        "Hearing a live human voice a few blocks away dissolves isolation without social-media performance pressure.",
        ["App Feature", "Physical Radio", "Community Project"],
        ["audio", "social", "community"],
        0.75, 0.85,
        None,
    ),
    (
        "Sleep Auction",
        ["sleep_debt", "auction"],
        "A marketplace for buying and selling undisturbed rest.",
        "In an always-on culture, uninterrupted silence becomes a tangible gift coworkers or family can bid to protect for each other.",
        ["Marketplace", "Calm Tool", "Satirical Campaign"],
        ["economics", "health", "time"],
        0.85, 0.60,
        None,
    ),
    (
        "Memory Anchors",
        ["location_memory", "ephemeral"],
        "Digital messages tied to physical coordinates that decay over time.",
        "Like digital sandcastles, fading neighborhood notes invite immediate presence instead of permanent data hoarding.",
        ["AR App", "Location Toy", "Walking Game"],
        ["geo", "ephemeral", "social"],
        0.65, 0.90,
        None,
    ),
    (
        "The Hive Mind Protocol",
        ["brain_computer_interface", "collective_intelligence"],
        "Direct neural linking for shared intuition and creative flow.",
        "Syncing lightweight focus states across a small group broadcasts subtle resonance cues when someone cracks a sub-problem.",
        ["Research Project", "Hardware Prototype", "Game Mechanic"],
        ["neuro", "future", "collaboration"],
        0.98, 0.22,
        None,
    ),
    (
        "Ritual of Disconnection",
        ["private_ritual", "offline_only"],
        "A physical object that turns going offline into a celebrated ceremony.",
        "A weighted desk vessel opened by a deliberate mechanical motion reframes disconnection from deprivation into relief.",
        ["Physical Product", "Art Piece", "Calm Object"],
        ["hardware", "mindfulness", "offline"],
        0.62, 0.94,
        None,
    ),
    (
        "Nomadic Tax",
        ["digital_nomadism", "data_dividend"],
        "A micro-dividend from remote workers routed straight to neighborhood commons.",
        "Aligns transient remote workers with local residents by automatically channeling small usage dividends into neighborhood infrastructure.",
        ["Policy Proposal", "Fintech Feature", "Civic Protocol"],
        ["economics", "policy", "social"],
        0.71, 0.69,
        None,
    ),
    (
        "Algorithmic Heirloom",
        ["legacy", "generative_art"],
        "A living family archive that composes quiet artwork across generations.",
        "Instead of static photo folders, families pass down a small local model trained on letters and sketches that evolves slowly on a wall frame.",
        ["Software Service", "Hardware Frame", "Family Archive"],
        ["art", "family", "legacy"],
        0.84, 0.74,
        None,
    ),
    (
        "Vocal Territory",
        ["on_device_voice", "territory_capture"],
        "A playful room game where acoustic presence claims ambient control.",
        "On-device voice signatures let household members playfully claim music or lighting zones simply by speaking in a room.",
        ["Game Mechanic", "Smart Home Toy", "Audio Experiment"],
        ["voice", "iot", "game"],
        0.76, 0.81,
        None,
    ),
    (
        "Brutalist UI",
        ["brutalism", "zero_ui"],
        "Digital interfaces stripped of every friction-hiding pleasantry.",
        "Raw high-contrast typography and zero decorative chrome break hypnotic scrolling loops by making every action deliberate.",
        ["OS Theme", "Minimal Launcher", "Browser Extension"],
        ["design", "minimalism", "focus"],
        0.56, 0.95,
        None,
    ),
    (
        "Echo Chamber Escape",
        ["fragmented_identity", "interactive_fiction"],
        "A branching story experienced by switching between conflicting personas.",
        "Players jump across multiple viewpoints of the same event, discovering how identity framing alters truth through play.",
        ["ARG", "Narrative Game", "Interactive Essay"],
        ["narrative", "media", "social"],
        0.80, 0.85,
        None,
    ),
    (
        "Weather Tipping",
        ["weather_systems", "micro_tipping"],
        "Automatic micro-generosity triggered by extreme local weather.",
        "When storm alerts or heatwaves hit your neighborhood, tiny automatic tips flow directly to local relief funds and couriers.",
        ["Fintech Feature", "Civic App", "Community Fund"],
        ["climate", "finance", "charity"],
        0.70, 0.91,
        None,
    ),
    (
        "The Shadow Exchange",
        ["anonymous_exchange", "neon_noir"],
        "A moody peer-to-peer favor market built on pseudonymous trust.",
        "Trading favors instead of cash under cryptographic pseudonyms turns neighborly help into an atmospheric night-city game.",
        ["Marketplace", "Social Game", "Neighborhood Toy"],
        ["privacy", "social", "noir"],
        0.84, 0.66,
        None,
    ),
    (
        "Clockwork Economy",
        ["clockwork_universe", "compound_growth"],
        "A tactile brass-gear simulation that makes compounding visible to the eye.",
        "Representing saving, debt, and network effects as interlocking physical gears demystifies exponential math instantaneously.",
        ["Educational Game", "Interactive Explainer", "Toy App"],
        ["finance", "education", "visual"],
        0.66, 0.90,
        None,
    ),
    (
        "Silent Signaling",
        ["status_signaling", "ambient_computing"],
        "Subtle shared-interest cues visible only when two aligned people cross paths.",
        "Low-power proximity beacons reveal quiet badges only to peers sharing an obscure craft or hobby—zero public follower counts.",
        ["Hardware Pin", "Social Experiment", "Event Tool"],
        ["wearables", "social", "ambient"],
        0.89, 0.52,
        None,
    ),
    (
        "Pay It Forward Protocol",
        ["pay_it_forward", "belonging"],
        "A social space where you can only post by gifting something to another member.",
        "Replacing self-promotion with mandatory generosity flips status dynamics and builds immediate community warmth.",
        ["Social Network", "Community App", "Small Circle"],
        ["social", "community", "generosity"],
        0.74, 0.86,
        None,
    ),
    (
        "Geometry of Noise",
        ["urban_noise", "geometric_patterns"],
        "Translating city intersections into evolving architectural tessellations.",
        "Real-time frequency patterns from street soundscapes weave shifting geometric tiles that turn urban din into collectible art.",
        ["Data Viz", "Public Art", "Generative App"],
        ["art", "audio", "city"],
        0.61, 0.91,
        None,
    ),
    (
        "The Ephemeral Self",
        ["fragmented_identity", "ephemeral"],
        "Social profiles that dissolve completely every 24 hours.",
        "Erasing yesterday's persona removes reputation anxiety and invites playful, low-stakes self-expression every morning.",
        ["Social Toy", "Art Project", "Daily Playground"],
        ["social", "psychology", "ephemeral"],
        0.79, 0.89,
        None,
    ),
    (
        "Data Strike",
        ["data_dividend", "collective_intelligence"],
        "Coordinated privacy pools that negotiate fair value for shared user signals.",
        "Collective bargaining gives individual users leverage over data platforms once a critical quorum joins.",
        ["Activism Tool", "Browser Extension", "Cooperative"],
        ["privacy", "economics", "collective"],
        0.93, 0.59,
        None,
    ),

    # --- 31 New Handcrafted v2 Tier-1 Discoveries ---
    (
        "Sleep Empire",
        ["sleep_debt", "territory_capture"],
        "An async cartography game whose kingdom grows while you actually sleep.",
        "Every full night of rest expands your hand-drawn territory on an antique map, while late-night scrolling lets mist creep back across your borders.",
        ["Async Mobile Game", "Calm Health Toy", "Widget"],
        ["health", "game", "maps"],
        0.86, 0.88,
        [
            make_mutation(
                "social",
                "Make it social",
                "Sleep Alliance",
                "Pair with three friends to defend a shared archipelago—everyone's rest fortifies the sea walls.",
                "Gentle cooperative stakes beat guilt-inducing solo streaks.",
                ["Co-op Mobile Game", "Friend Circle App"],
                ["coop", "health", "social"],
            ),
            make_mutation(
                "physical",
                "Make it physical",
                "E-Ink Bedside Map",
                "A silent bedside E-Ink frame whose inked coastline updates only at dawn.",
                "Keeps phones out of the bedroom while rewarding rest visually every morning.",
                ["Bedside Hardware", "E-Ink Frame"],
                ["hardware", "calm", "sleep"],
            ),
            make_mutation(
                "stranger",
                "Make it stranger",
                "Dream Cartographer",
                "Unexplored territories sprout surreal landmarks named from a five-second morning voice fragment.",
                "Turns half-remembered dreams into a personal mythic atlas.",
                ["Voice Journal Game", "Art Toy"],
                ["voice", "dreams", "maps"],
            ),
        ],
    ),
    (
        "Pheromone City",
        ["walking_tour", "pheromone_trails"],
        "Neighborhood walk maps drawn solely by where curious locals linger.",
        "Instead of star ratings, footpaths glow faintly where walkers paused to look up, fading away over two weeks like biological trails.",
        ["Walking App", "Civic Map", "Location Toy"],
        ["geo", "exploration", "swarm"],
        0.83, 0.86,
        None,
    ),
    (
        "Whispering Canopy",
        ["plant_bioacoustics", "spatial_audio"],
        "Headphones that translate houseplants' ultrasonic clicks into subtle wind-chime harmonies.",
        "Makes invisible biological states audible in 3D space so caring for plants feels like listening to a quiet roommate.",
        ["Sensor + Audio App", "Sound Installation", "Wellness Toy"],
        ["nature", "audio", "sensors"],
        0.94, 0.54,
        None,
    ),
    (
        "Tide-Pool Inbox",
        ["digital_clutter", "tide_pools"],
        "A bookmark space where unread items naturally wash back out to sea after seven days.",
        "Treats digital saves like coastal tide pools—what matters gets picked up; everything else recedes guilt-free.",
        ["Read-Later App", "Browser Extension", "Calm Utility"],
        ["calm", "ephemeral", "knowledge"],
        0.78, 0.93,
        None,
    ),
    (
        "One-Turn Chronicle",
        ["once_a_day", "tabletop_rpg"],
        "A slow correspondence RPG where each player makes exactly one move at dusk.",
        "Scarcity transforms messaging fatigue into anticipation—every evening brings one rich story beat to savor.",
        ["Async Mobile Game", "Messaging Game", "Web Toy"],
        ["story", "game", "calm"],
        0.76, 0.92,
        None,
    ),
    (
        "Mycelium Mesh",
        ["mycelium_networks", "mesh_networks"],
        "Neighborhood offline exchange where spare tools and notes hop phone-to-phone like fungal signals.",
        "Zero central server or account; proximity relays keep local mutual aid alive even when the internet drops.",
        ["Local-First App", "Civic Mesh Tool", "Disaster Kit"],
        ["offline", "community", "network"],
        0.88, 0.72,
        None,
    ),
    (
        "Shadow Desk",
        ["camera_obscura", "creative_block"],
        "A tabletop lens that projects passing clouds and street silhouettes directly onto your sketchbook.",
        "Real moving light breaks blank-page paralysis by giving your pen accidental shapes to trace and remix.",
        ["Desk Object", "Analog Tool", "Design Kit"],
        ["analog", "creativity", "light"],
        0.82, 0.87,
        None,
    ),
    (
        "Haptic Compass",
        ["haptic_language", "serendipity"],
        "A screenless pocket pebble that tugs gently toward unfamiliar streets you have never walked.",
        "Removes map-staring so city exploration becomes pure bodily intuition and chance discovery.",
        ["Pocket Hardware", "Watch App", "Walking Toy"],
        ["hardware", "tactile", "exploration"],
        0.85, 0.84,
        None,
    ),
    (
        "E-Ink Daily Broadsheet",
        ["e_ink_surfaces", "slow_reveal"],
        "A silent wall tablet that prints one curated idea constellation at sunrise and never refreshes until tomorrow.",
        "Replaces infinite feeds with the calm finality of a morning newspaper printed just for your curiosity.",
        ["Hardware Frame", "Tablet Mode", "Editorial App"],
        ["calm", "hardware", "media"],
        0.79, 0.88,
        None,
    ),
    (
        "Acoustic Postcards",
        ["nostalgia", "field_recording"],
        "Send a 15-second raw room tone—rain on a balcony, cafe clatter—sealed to unlock one year later.",
        "Sound triggers deeper autobiographical memory than edited photos while requiring zero visual perfection.",
        ["Audio App", "Voice Keepsake", "Gift Toy"],
        ["audio", "memory", "personal"],
        0.73, 0.94,
        None,
    ),
    (
        "Liminal Station Radio",
        ["commute_limbo", "spatial_audio"],
        "Generative transit soundscapes sculpted live from your train's acceleration and tunnel echoes.",
        "Turns dead commuting minutes into an atmospheric cinema score scored by motion sensors alone.",
        ["Mobile Audio App", "Commute Toy", "Sound Art"],
        ["audio", "transit", "sensors"],
        0.81, 0.83,
        None,
    ),
    (
        "One-Button Orchestra",
        ["one_button_only", "playful_mischief"],
        "A multiplayer rhythm toy where each person controls one absurd instrument using a single tap cadence.",
        "Radical input simplicity lets total strangers improvise hilarious music together within five seconds.",
        ["Party Mobile Game", "Web Toy", "Pocket Synth"],
        ["music", "play", "minimal"],
        0.77, 0.93,
        None,
    ),
    (
        "Wabi-Sabi Notebook",
        ["wabi_sabi", "digital_clutter"],
        "A digital journal whose pages gently yellow and soften around notes you revisit most often.",
        "Gives digital writing physical wear patterns so your most meaningful ideas stand out effortlessly over time.",
        ["Notes App", "iPad Canvas", "Personal Archive"],
        ["design", "writing", "calm"],
        0.74, 0.91,
        None,
    ),
    (
        "Night Market of Micro-Skills",
        ["night_market", "time_banking"],
        "An evening pop-up map where neighbors trade 20-minute skills—guitar chords for bike tuning—for time tokens.",
        "Festive night-market pacing turns stiff skill-swapping into an inviting local social ritual.",
        ["Local App", "Civic Event Kit", "Community Platform"],
        ["community", "economics", "city"],
        0.80, 0.85,
        None,
    ),
    (
        "Blindfolded Co-op Walk",
        ["asymmetrical_coop", "haptic_language"],
        "A two-player urban game where one sees the map and guides the other purely through subtle wrist taps.",
        "Asymmetric senses build instant trust and transform ordinary sidewalks into high-focus collaborative play.",
        ["Watch + Phone Game", "Festival Experience", "Co-op Toy"],
        ["coop", "tactile", "game"],
        0.87, 0.82,
        None,
    ),
    (
        "Riso Zine Generator",
        ["risograph_print", "patronage_circle"],
        "Small creator circles compile their monthly fragments into a physical two-ink zine mailed to 50 patrons.",
        "Combines digital community curation with the unmistakable smell and permanence of ink on paper.",
        ["Publishing Tool", "Creator Club", "Print-on-Demand"],
        ["print", "creator", "community"],
        0.72, 0.89,
        None,
    ),
    (
        "Orbital Habits",
        ["orbital_mechanics", "private_ritual"],
        "Visualize personal rituals as moons drifting in gentle orbits—skipping never breaks a streak, it only widens the orbit.",
        "Replaces punishing red X streaks with forgiving gravitational physics that feel alive and humane.",
        ["Habit Toy", "Calm App", "Widget"],
        ["calm", "physics", "habit"],
        0.84, 0.92,
        None,
    ),
    (
        "Abyssal Voice Jar",
        ["deep_sea_ecology", "on_device_voice"],
        "Speak one unedited thought a day; it sinks into an ocean trench as a glowing deep-sea creature shaped by your vocal cadence.",
        "Private on-device voice analysis turns emotional journaling into a living bioluminescent aquarium.",
        ["Voice Journal", "Ambient Game", "Mobile App"],
        ["voice", "bio", "emotion"],
        0.91, 0.80,
        None,
    ),
    (
        "Palace of Forgotten Tabs",
        ["memory_palace", "passive_scrolling"],
        "Turns your week's scattered articles into three quiet architectural rooms you stroll through instead of scrolling.",
        "Spatial placement restores memory retention and breaks the endless vertical feed trance.",
        ["Spatial Browser", "Knowledge Game", "Desktop App"],
        ["spatial", "knowledge", "calm"],
        0.85, 0.77,
        None,
    ),
    (
        "Third-Place Radar",
        ["third_places", "solitude"],
        "A quiet map of cafes, libraries, and benches rated purely by light quality, acoustic calm, and laptop friendliness.",
        "Serves people seeking peaceful companionable solitude without noisy social check-ins.",
        ["Local Guide App", "Community Map", "Editorial Directory"],
        ["city", "calm", "places"],
        0.68, 0.95,
        None,
    ),
    (
        "Shadow Theater Storyteller",
        ["shadow_puppetry", "interactive_fiction"],
        "A bedtime story engine where fingers on the screen cast live animated silhouettes that steer the tale.",
        "Blends ancient backlit theater with tactile touch so reading together becomes hands-on puppetry.",
        ["iPad Story App", "Family Toy", "Interactive Book"],
        ["story", "theater", "family"],
        0.83, 0.86,
        None,
    ),
    (
        "Forager's Daily Prompt",
        ["foraging_loop", "creative_block"],
        "Collect three real-world textures, overheard phrases, or colors on a walk to unlock one weird project seed.",
        "Gets creators out of their chairs and feeds real physical serendipity into the start of a project.",
        ["Creative Mobile App", "Daily Walk Toy", "Zine Prompt"],
        ["creativity", "exploration", "walk"],
        0.77, 0.93,
        None,
    ),
    (
        "Gift-Only Micro-Press",
        ["gift_economy", "quiet_pride"],
        "A tiny digital library where every essay or tool can only be read if someone else gifted you a copy.",
        "Eliminates algorithmic virality in favor of thoughtful one-to-one recommendations you genuinely treasure.",
        ["Publishing Network", "Book Club App", "Web Platform"],
        ["generosity", "reading", "community"],
        0.81, 0.88,
        None,
    ),
    (
        "Pocket Decision Coin",
        ["decision_fatigue", "pocket_hardware"],
        "A machined brass spinner that pairs with three preset daily defaults so tiny choices resolve in two seconds.",
        "Tactile finality breaks loop-thinking far better than another productivity checklist.",
        ["Pocket Hardware", "Minimal App", "Desk Toy"],
        ["hardware", "focus", "minimal"],
        0.72, 0.90,
        None,
    ),
    (
        "Kinetic Poetry Wall",
        ["kinetic_typography", "micro_sensors"],
        "Public window lettering that leans, scatters, or gathers gently as pedestrians walk past outside.",
        "Low-cost motion sensors turn static storefronts and hallways into playful living typography.",
        ["Public Installation", "Retail Display", "Generative Art"],
        ["typography", "sensors", "city"],
        0.80, 0.84,
        None,
    ),
    (
        "Map of Unbuilt Cities",
        ["ancient_maps", "awe"],
        "A collaborative hand-inked atlas where players place impossible neighborhoods inspired by history and myth.",
        "Merges old cartographic romance with shared worldbuilding for pure imaginative wandering.",
        ["Web Worldbuilder", "Cozy Game", "Art Book"],
        ["maps", "worldbuilding", "art"],
        0.86, 0.81,
        None,
    ),
    (
        "Sun-Powered Field Synth",
        ["pocket_hardware", "offline_only"],
        "A tiny solar-powered field sampler that only plays and records while held in direct sunlight.",
        "Strict physical constraints turn weather and outdoor walks into essential musical collaborators.",
        ["Pocket Synth", "Hardware Kit", "Sound Art"],
        ["hardware", "music", "offline"],
        0.88, 0.71,
        None,
    ),
    (
        "Craft Apprenticeship Ledger",
        ["mastery", "time_banking"],
        "Track slow 100-hour craft journeys by pairing novices and mentors who swap studio hours instead of tuition.",
        "Honors patient skill acquisition while keeping independent craft studios financially sustainable.",
        ["Community Platform", "Craft Network", "Local Guild"],
        ["craft", "economics", "education"],
        0.74, 0.85,
        None,
    ),
    (
        "Dusk Threshold Journal",
        ["liminal_spaces", "once_a_day"],
        "An app that unlocks exclusively during the 40 minutes of local twilight to capture one honest sentence.",
        "Aligning software with real solar transition turns reflection into a quiet astronomical appointment.",
        ["Calm Journal App", "Clock Widget", "Poetic Utility"],
        ["calm", "time", "writing"],
        0.82, 0.94,
        None,
    ),
    (
        "Curiosity Trails",
        ["curiosity", "slow_reveal"],
        "Pick one intriguing question and receive one tiny clue from a different discipline every six hours.",
        "Replaces instant search summaries with the genuine suspense of following an intellectual breadcrumb trail.",
        ["Learning Toy", "Mobile App", "Daily Digest"],
        ["discovery", "learning", "pacing"],
        0.79, 0.91,
        None,
    ),
    (
        "No-Feed Patron Room",
        ["patronage_circle", "passive_scrolling"],
        "A quiet studio room for 100 supporters with zero comment counters, showing only works-in-progress on a tabletop canvas.",
        "Protects makers from engagement theater while giving patrons intimate proximity to real creative process.",
        ["Creator Studio", "Web Space", "Community App"],
        ["creator", "calm", "community"],
        0.75, 0.90,
        None,
    ),
]

assert len(DISCOVERIES_SPEC) == 50, f"Expected 50 discoveries, got {len(DISCOVERIES_SPEC)}"


def build_pack(
    *,
    pack_id: str,
    name: str,
    description: str,
    version: str,
    kind: str,
    id_prefix: str,
    atoms_spec: list,
    edges_spec: list,
    discoveries_spec: list,
    bespoke_lookup: dict[str, list[dict]] | None = None,
) -> dict:
    atoms = [make_atom(*spec) for spec in atoms_spec]
    atom_map = {a["id"]: a for a in atoms}

    symmetric_types = {"related", "resembles", "contrasts"}
    seen_pairs: set[str] = set()
    edges: list[dict] = []

    for source, target, rel_type, base_weight in edges_spec:
        assert source in atom_map, f"[{pack_id}] Missing source atom: {source}"
        assert target in atom_map, f"[{pack_id}] Missing target atom: {target}"
        assert source != target, f"[{pack_id}] Self edge: {source}"
        pair_key = f"{min(source, target)}::{max(source, target)}"
        if pair_key in seen_pairs:
            continue
        seen_pairs.add(pair_key)

        jitter = RNG.uniform(-0.04, 0.04)
        weight = round(max(0.35, min(0.97, base_weight + jitter)), 2)
        directionality = "bidirectional" if rel_type in symmetric_types else "directed"
        edges.append(
            {
                "sourceAtomId": source,
                "targetAtomId": target,
                "type": rel_type,
                "directionality": directionality,
                "weight": weight,
            }
        )

    for edge in edges:
        src = edge["sourceAtomId"]
        tgt = edge["targetAtomId"]
        if tgt not in atom_map[src]["relatedAtomIds"]:
            atom_map[src]["relatedAtomIds"].append(tgt)
        if edge["directionality"] == "bidirectional":
            if src not in atom_map[tgt]["relatedAtomIds"]:
                atom_map[tgt]["relatedAtomIds"].append(src)

    for atom in atoms:
        out_degree = sum(
            1
            for e in edges
            if e["sourceAtomId"] == atom["id"]
            or (
                e["targetAtomId"] == atom["id"]
                and e["directionality"] == "bidirectional"
            )
        )
        in_degree = sum(
            1
            for e in edges
            if e["targetAtomId"] == atom["id"]
            or (
                e["sourceAtomId"] == atom["id"]
                and e["directionality"] == "bidirectional"
            )
        )
        assert out_degree >= 2, (
            f"[{pack_id}] Atom {atom['id']} has too few traversable outgoing edges ({out_degree})"
        )
        assert in_degree >= 1, (
            f"[{pack_id}] Atom {atom['id']} is unreachable (0 incoming edges)"
        )

    discoveries: list[dict] = []
    seen_disc_pairs: set[str] = set()
    seen_mutation_titles: set[str] = set()
    for (
        title,
        atom_ids,
        pitch,
        why,
        forms,
        tags,
        novelty,
        feasibility,
        custom_mutations,
    ) in discoveries_spec:
        assert len(atom_ids) == 2
        for aid in atom_ids:
            assert aid in atom_map, (
                f"[{pack_id}] Discovery '{title}' references missing atom: {aid}"
            )
        pair_key = f"{min(atom_ids[0], atom_ids[1])}::{max(atom_ids[0], atom_ids[1])}"
        assert pair_key not in seen_disc_pairs, (
            f"[{pack_id}] Duplicate discovery pair: {pair_key}"
        )
        seen_disc_pairs.add(pair_key)

        mutations = (
            bespoke_lookup[title]
            if bespoke_lookup is not None and title in bespoke_lookup
            else custom_mutations
        )
        assert mutations is not None and len(mutations) == 3, (
            f"[{pack_id}] Discovery '{title}' must have 3 bespoke mutations."
        )
        axes = {item["axis"] for item in mutations}
        assert len(axes) == 3, f"[{pack_id}] Duplicate mutation axis on '{title}'"
        for item in mutations:
            mut_title = item["title"]
            assert mut_title not in seen_mutation_titles, (
                f"[{pack_id}] Duplicate mutation title: {mut_title}"
            )
            seen_mutation_titles.add(mut_title)

        discoveries.append(
            {
                "id": stable_id(id_prefix, pair_key),
                "atomIds": atom_ids,
                "title": title,
                "pitch": pitch,
                "whyItWorks": why,
                "tags": tags,
                "possibleForms": forms,
                "noveltyScore": round(novelty, 2),
                "feasibilityScore": round(feasibility, 2),
                "originType": "curated",
                "mutations": mutations,
            }
        )

    return {
        "schemaVersion": 2,
        "id": pack_id,
        "name": name,
        "description": description,
        "version": version,
        "kind": kind,
        "publishedAt": "2026-12-11T00:00:00Z",
        "atoms": atoms,
        "edges": edges,
        "discoveries": discoveries,
    }


def main() -> None:
    pack_v2 = build_pack(
        pack_id="pack_core_v2",
        name="Core Living Universe",
        description="Expanded curated universe spanning human desires, mechanisms, calm technologies, natural metaphors, and playful forms.",
        version="2.0.0",
        kind="core",
        id_prefix="disc_v2",
        atoms_spec=ATOMS_SPEC,
        edges_spec=EDGES_SPEC,
        discoveries_spec=DISCOVERIES_SPEC,
        bespoke_lookup=BESPOKE_MUTATIONS,
    )
    v2_path = DATA_DIR / "universe_pack_v2.json"
    v2_path.write_text(json.dumps(pack_v2, indent=2) + "\n", encoding="utf-8")

    pack_nocturne = build_pack(
        pack_id="pack_theme_nocturne",
        name="Nocturne & Quiet Craft",
        description="A twilight theme universe exploring nocturnal clarity, analog craft, slow correspondence, and gentle acoustics.",
        version="1.0.0",
        kind="theme",
        id_prefix="disc_noc",
        atoms_spec=NOCTURNE_ATOMS,
        edges_spec=NOCTURNE_EDGES,
        discoveries_spec=NOCTURNE_DISCOVERIES,
    )
    nocturne_path = DATA_DIR / "pack_theme_nocturne.json"
    nocturne_path.write_text(
        json.dumps(pack_nocturne, indent=2) + "\n", encoding="utf-8"
    )

    pack_museum = build_pack(
        pack_id="pack_event_museum_night",
        name="Museum Night",
        description="A Living World event layering nocturnal gallery artifacts, acoustics, and deep-time archives onto your sky.",
        version="1.0.0",
        kind="event",
        id_prefix="disc_mus",
        atoms_spec=MUSEUM_NIGHT_ATOMS,
        edges_spec=MUSEUM_NIGHT_EDGES,
        discoveries_spec=MUSEUM_NIGHT_DISCOVERIES,
    )
    museum_path = DATA_DIR / "pack_event_museum_night.json"
    museum_path.write_text(
        json.dumps(pack_museum, indent=2) + "\n", encoding="utf-8"
    )

    v1_data = json.loads((DATA_DIR / "universe_pack_v1.json").read_text(encoding="utf-8"))

    manifest = {
        "manifestVersion": 2,
        "defaultPackId": pack_v2["id"],
        "packs": [
            {
                "id": pack_v2["id"],
                "name": pack_v2["name"],
                "description": pack_v2["description"],
                "version": pack_v2["version"],
                "schemaVersion": pack_v2["schemaVersion"],
                "kind": pack_v2["kind"],
                "assetPath": "assets/data/universe_pack_v2.json",
                "atomCount": len(pack_v2["atoms"]),
                "edgeCount": len(pack_v2["edges"]),
                "discoveryCount": len(pack_v2["discoveries"]),
            },
            {
                "id": pack_nocturne["id"],
                "name": pack_nocturne["name"],
                "description": pack_nocturne["description"],
                "version": pack_nocturne["version"],
                "schemaVersion": pack_nocturne["schemaVersion"],
                "kind": pack_nocturne["kind"],
                "assetPath": "assets/data/pack_theme_nocturne.json",
                "atomCount": len(pack_nocturne["atoms"]),
                "edgeCount": len(pack_nocturne["edges"]),
                "discoveryCount": len(pack_nocturne["discoveries"]),
            },
            {
                "id": pack_museum["id"],
                "name": pack_museum["name"],
                "description": pack_museum["description"],
                "version": pack_museum["version"],
                "schemaVersion": pack_museum["schemaVersion"],
                "kind": pack_museum["kind"],
                "assetPath": "assets/data/pack_event_museum_night.json",
                "targetBasePackId": pack_v2["id"],
                "atomCount": len(pack_museum["atoms"]),
                "edgeCount": len(pack_museum["edges"]),
                "discoveryCount": len(pack_museum["discoveries"]),
            },
            {
                "id": v1_data["id"],
                "name": v1_data["name"],
                "description": v1_data["description"],
                "version": v1_data["version"],
                "schemaVersion": 1,
                "kind": "core",
                "assetPath": "assets/data/universe_pack_v1.json",
                "atomCount": len(v1_data["atoms"]),
                "edgeCount": len(v1_data["edges"]),
                "discoveryCount": len(v1_data["discoveries"]),
            },
        ],
        "events": [
            {
                "id": "event_museum_night",
                "title": "Museum Night",
                "subtitle": "After-hours artifacts, whispering halls, and deep-time fragments layered into your sky.",
                "packId": pack_museum["id"],
                "kind": "museumNight",
            }
        ],
    }

    manifest_path = DATA_DIR / "pack_manifest.json"
    manifest_path.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")

    print(
        f"Generated {v2_path.name}: {len(pack_v2['atoms'])} atoms, "
        f"{len(pack_v2['edges'])} edges, {len(pack_v2['discoveries'])} discoveries (150 bespoke mutations)."
    )
    print(
        f"Generated {nocturne_path.name}: {len(pack_nocturne['atoms'])} atoms, "
        f"{len(pack_nocturne['edges'])} edges, {len(pack_nocturne['discoveries'])} discoveries (48 bespoke mutations)."
    )
    print(
        f"Generated {museum_path.name}: {len(pack_museum['atoms'])} atoms, "
        f"{len(pack_museum['edges'])} edges, {len(pack_museum['discoveries'])} discoveries (18 bespoke mutations)."
    )
    print(
        f"Generated {manifest_path.name} with {len(manifest['packs'])} packs and {len(manifest['events'])} event(s)."
    )


if __name__ == "__main__":
    main()
