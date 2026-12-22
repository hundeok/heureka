import '../entities/atom_edge.dart';
import '../entities/discovery.dart';
import '../entities/discovery_lineage.dart';
import '../entities/idea_atom.dart';

/// Five semantic layers mapped from Blueprint §10 / §22:
/// Human Core × Engine/Structure × Capability × Aesthetic/World × Form/Medium.
enum SemanticLayer { humanCore, structure, capability, aesthetic, form }

class CollisionGrammarResolver {
  const CollisionGrammarResolver();

  static SemanticLayer layerOf(IdeaCategory category) {
    return switch (category) {
      IdeaCategory.desire ||
      IdeaCategory.emotion ||
      IdeaCategory.problem => SemanticLayer.humanCore,
      IdeaCategory.mechanism ||
      IdeaCategory.businessModel ||
      IdeaCategory.constraint => SemanticLayer.structure,
      IdeaCategory.technology ||
      IdeaCategory.concept => SemanticLayer.capability,
      IdeaCategory.worldview ||
      IdeaCategory.visualMotif => SemanticLayer.aesthetic,
      IdeaCategory.medium => SemanticLayer.form,
    };
  }

  /// Evaluates whether two atoms form a meaningful non-random collision
  /// according to Blueprint §10 (cross-layer collision or explicit graph edge).
  bool isGrammarCompatible(
    IdeaAtom first,
    IdeaAtom second, {
    AtomEdge? connectingEdge,
  }) {
    if (first.id == second.id) return false;
    if (connectingEdge != null) return true;
    return layerOf(first.category) != layerOf(second.category);
  }

  /// Resolves a collision in two tiers:
  /// - Tier 1: curated exact discovery from the loaded pack.
  /// - Tier 2: deterministic category-aware Blueprint §10 synthesis.
  /// Returns null for unconnected same-layer pairs to preserve intentional bounce.
  Discovery? resolve({
    required IdeaAtom first,
    required IdeaAtom second,
    Discovery? exactDiscovery,
    AtomEdge? connectingEdge,
    String? sourcePackId,
  }) {
    if (first.id == second.id) return null;

    if (exactDiscovery != null) {
      if (exactDiscovery.lineage != null) return exactDiscovery;
      return exactDiscovery.copyWith(
        lineage: DiscoveryLineage(
          originType: exactDiscovery.originType,
          sourcePackId: sourcePackId,
          ancestorAtomIds: List<String>.unmodifiable(exactDiscovery.atomIds),
        ),
      );
    }

    if (!isGrammarCompatible(first, second, connectingEdge: connectingEdge)) {
      return null;
    }

    final canonical = first.id.compareTo(second.id) < 0
        ? (first, second)
        : (second, first);
    final a = canonical.$1;
    final b = canonical.$2;
    final pairKey = '${a.id}::${b.id}';
    final hash = _stableHash(pairKey);

    final layerA = layerOf(a.category);
    final layerB = layerOf(b.category);

    final ordered = layerA.index <= layerB.index
        ? (a, b, layerA, layerB)
        : (b, a, layerB, layerA);
    final primary = ordered.$1;
    final secondary = ordered.$2;
    final primaryLayer = ordered.$3;
    final secondaryLayer = ordered.$4;

    final synthesis = _synthesize(
      primary: primary,
      secondary: secondary,
      primaryLayer: primaryLayer,
      secondaryLayer: secondaryLayer,
      connectingEdge: connectingEdge,
      hash: hash,
    );

    final novelty = _computeNovelty(a, b, primaryLayer != secondaryLayer);
    final feasibility = _computeFeasibility(a, b, primaryLayer, secondaryLayer);
    final tags = _mergeTags(a, b, primaryLayer, secondaryLayer);
    final mutations = _buildContextualMutations(
      primary: primary,
      secondary: secondary,
      baseTitle: synthesis.title,
      tags: tags,
    );

    return Discovery(
      id: 'syn::$pairKey',
      atomIds: List<String>.unmodifiable([a.id, b.id]),
      title: synthesis.title,
      pitch: synthesis.pitch,
      whyItWorks: synthesis.whyItWorks,
      tags: List<String>.unmodifiable(tags),
      possibleForms: List<String>.unmodifiable(synthesis.possibleForms),
      noveltyScore: novelty,
      feasibilityScore: feasibility,
      originType: DiscoveryOriginType.synthesized,
      lineage: DiscoveryLineage(
        originType: DiscoveryOriginType.synthesized,
        sourcePackId: sourcePackId,
        ancestorAtomIds: List<String>.unmodifiable([a.id, b.id]),
      ),
      mutations: List<DiscoveryMutation>.unmodifiable(mutations),
    );
  }

  /// Recursive Blueprint §7.3 collision: evolves a living Discovery Cloud when
  /// collided with another Idea Atom, advancing Idea DNA generation.
  Discovery resolveRecursive({
    required Discovery discoveryCloud,
    required IdeaAtom catalyst,
    String? sourcePackId,
  }) {
    final parentGeneration = discoveryCloud.lineage?.generation ?? 1;
    final ancestors = <String>{
      ...(discoveryCloud.lineage?.ancestorAtomIds.isNotEmpty == true
          ? discoveryCloud.lineage!.ancestorAtomIds
          : discoveryCloud.atomIds),
      catalyst.id,
    }.toList(growable: false);

    final evoId = '${discoveryCloud.id}::evo::${catalyst.id}';
    final hash = _stableHash(evoId);
    final cLabel = catalyst.label;
    final cLead = _cleanClause(catalyst.summary);
    final baseTitle = discoveryCloud.title;

    final title = switch (catalyst.category) {
      IdeaCategory.constraint => _pick(hash, [
        '$cLabel $baseTitle',
        '$baseTitle: $cLabel Edition',
        '$baseTitle ($cLabel Cut)',
      ]),
      IdeaCategory.businessModel => _pick(hash, [
        '$baseTitle Commons',
        '$cLabel $baseTitle',
        '$baseTitle Guild',
      ]),
      IdeaCategory.medium => _pick(hash, [
        '$baseTitle: $cLabel',
        '$baseTitle ($cLabel)',
        '$cLabel of $baseTitle',
      ]),
      IdeaCategory.worldview || IdeaCategory.visualMotif => _pick(hash, [
        '$cLabel $baseTitle',
        '$baseTitle in $cLabel',
        '$baseTitle: $cLabel Cut',
      ]),
      IdeaCategory.technology || IdeaCategory.concept => _pick(hash, [
        '$baseTitle × $cLabel',
        '$cLabel-Driven $baseTitle',
        'Living $baseTitle',
      ]),
      IdeaCategory.desire || IdeaCategory.emotion => _pick(hash, [
        '$baseTitle for $cLabel',
        '$cLabel $baseTitle',
        'Quiet $baseTitle',
      ]),
      IdeaCategory.problem => _pick(hash, [
        '$baseTitle vs. $cLabel',
        'Calm $baseTitle',
        '$baseTitle Relief',
      ]),
      IdeaCategory.mechanism => _pick(hash, [
        '$baseTitle Loop',
        '$cLabel $baseTitle',
        'Playable $baseTitle',
      ]),
    };

    final pitch = switch (catalyst.category) {
      IdeaCategory.constraint =>
        'Rebuilds "$baseTitle" inside one unbreakable "$cLabel" boundary so every single gesture carries sharper weight.',
      IdeaCategory.problem =>
        'Points "$baseTitle" straight at $cLabel, turning a playful spark into quiet, immediate relief.',
      IdeaCategory.businessModel =>
        'Gives "$baseTitle" a self-sustaining $cLabel circle without ads, feeds, or attention traps.',
      IdeaCategory.medium =>
        'Translates "$baseTitle" out of abstract concept into a tactile $cLabel you can pick up in seconds.',
      IdeaCategory.worldview || IdeaCategory.visualMotif =>
        'Re-skins "$baseTitle" in the atmospheric craft of $cLabel so its mood hits before any explanation.',
      IdeaCategory.technology || IdeaCategory.concept =>
        'Embeds $cLabel quietly beneath "$baseTitle" so the experience reacts organically to real-world signals.',
      IdeaCategory.desire || IdeaCategory.emotion =>
        'Re-centers "$baseTitle" around $cLabel, deepening the emotional pull that makes people return unprompted.',
      IdeaCategory.mechanism =>
        'Injects a lightweight $cLabel rhythm into "$baseTitle" so small actions snowball into surprise.',
    };

    final whyItWorks =
        'Taking "$baseTitle" (${_cleanClause(discoveryCloud.pitch)}) and anchoring it in $cLabel ($cLead) pushes the spark into generation ${parentGeneration + 1}—sharpening both form and emotional resonance.';

    final tags = <String>{
      ...discoveryCloud.tags.take(2),
      ...catalyst.tags.take(2),
      'gen-${parentGeneration + 1}',
    }.take(4).toList(growable: false);

    final forms = <String>{
      if (catalyst.category == IdeaCategory.medium) catalyst.label,
      ...discoveryCloud.possibleForms.take(2),
      'Evolved Prototype',
    }.take(3).toList(growable: false);

    final novelty = _round2(
      ((discoveryCloud.noveltyScore * 0.65) + (catalyst.novelty * 0.35) + 0.05)
          .clamp(0.40, 0.98),
    );
    final feasibility = _round2(
      (discoveryCloud.feasibilityScore -
              0.03 +
              (catalyst.rarity == AtomRarity.common ? 0.04 : 0.0))
          .clamp(0.25, 0.95),
    );

    final syntheticRoot = IdeaAtom(
      id: discoveryCloud.id,
      label: baseTitle,
      summary: discoveryCloud.pitch,
      category: IdeaCategory.concept,
      sourceName: 'HEUREKA Synthesis',
      tags: discoveryCloud.tags,
      relatedAtomIds: discoveryCloud.atomIds,
      rarity: AtomRarity.rare,
      novelty: discoveryCloud.noveltyScore,
    );

    final mutations = _buildContextualMutations(
      primary: syntheticRoot,
      secondary: catalyst,
      baseTitle: title,
      tags: tags,
    );

    return Discovery(
      id: evoId,
      atomIds: List<String>.unmodifiable(ancestors),
      title: title,
      pitch: pitch,
      whyItWorks: whyItWorks,
      tags: List<String>.unmodifiable(tags),
      possibleForms: List<String>.unmodifiable(forms),
      noveltyScore: novelty,
      feasibilityScore: feasibility,
      originType: DiscoveryOriginType.mutated,
      lineage: DiscoveryLineage(
        originType: DiscoveryOriginType.mutated,
        parentDiscoveryId: discoveryCloud.id,
        sourcePackId: sourcePackId ?? discoveryCloud.lineage?.sourcePackId,
        generation: parentGeneration + 1,
        ancestorAtomIds: List<String>.unmodifiable(ancestors),
      ),
      mutations: List<DiscoveryMutation>.unmodifiable(mutations),
    );
  }

  /// Collides two living Discovery Clouds into a rare cross-bred synthesis.
  Discovery resolveTwoDiscoveries({
    required Discovery first,
    required Discovery second,
    String? sourcePackId,
  }) {
    final canonical = first.id.compareTo(second.id) < 0
        ? (first, second)
        : (second, first);
    final a = canonical.$1;
    final b = canonical.$2;
    final gen =
        ((a.lineage?.generation ?? 1) > (b.lineage?.generation ?? 1)
            ? (a.lineage?.generation ?? 1)
            : (b.lineage?.generation ?? 1)) +
        1;
    final ancestors = <String>{
      ...(a.lineage?.ancestorAtomIds ?? a.atomIds),
      ...(b.lineage?.ancestorAtomIds ?? b.atomIds),
    }.toList(growable: false);
    final id = 'fusion::${_stableHash('${a.id}::${b.id}')}';
    final hash = _stableHash('${a.id}::${b.id}');
    final title = _pick(hash, [
      '${a.title} × ${b.title}',
      '${a.title} / ${b.title}',
    ]);
    final tags = <String>{
      ...a.tags.take(2),
      ...b.tags.take(2),
    }.take(4).toList(growable: false);
    final forms = <String>{
      ...a.possibleForms.take(2),
      ...b.possibleForms.take(2),
    }.take(3).toList(growable: false);

    return Discovery(
      id: id,
      atomIds: List<String>.unmodifiable(ancestors),
      title: title,
      pitch:
          'Cross-pollinates "${a.title}" and "${b.title}" into one cohesive, multi-layered experience.',
      whyItWorks:
          'Pairing "${a.title}" (${_cleanClause(a.pitch)}) with "${b.title}" (${_cleanClause(b.pitch)}) bridges two proven sparks into a richer generation-$gen direction.',
      tags: List<String>.unmodifiable(tags),
      possibleForms: List<String>.unmodifiable(forms),
      noveltyScore: _round2(
        ((a.noveltyScore + b.noveltyScore) / 2 + 0.08).clamp(0.50, 0.99),
      ),
      feasibilityScore: _round2(
        ((a.feasibilityScore + b.feasibilityScore) / 2 - 0.06).clamp(
          0.22,
          0.90,
        ),
      ),
      originType: DiscoveryOriginType.mutated,
      lineage: DiscoveryLineage(
        originType: DiscoveryOriginType.mutated,
        parentDiscoveryId: a.id,
        sourcePackId: sourcePackId ?? a.lineage?.sourcePackId,
        generation: gen,
        ancestorAtomIds: List<String>.unmodifiable(ancestors),
      ),
      mutations: List<DiscoveryMutation>.unmodifiable([
        ...a.mutations.take(2),
        ...b.mutations
            .where((m) => !a.mutations.take(2).any((x) => x.axis == m.axis))
            .take(1),
      ]),
    );
  }

  _SynthesizedCopy _synthesize({
    required IdeaAtom primary,
    required IdeaAtom secondary,
    required SemanticLayer primaryLayer,
    required SemanticLayer secondaryLayer,
    required AtomEdge? connectingEdge,
    required int hash,
  }) {
    if (primaryLayer == secondaryLayer) {
      return _synthesizeConnectedSameLayer(
        primary: primary,
        secondary: secondary,
        connectingEdge: connectingEdge,
        hash: hash,
      );
    }

    // Dedicated category-aware handlers for constraints & business models so
    // adjective-like labels ("Ephemeral", "Once a Day", "Offline Only") and
    // economic models always read as natural, crisp editorial English.
    if (primary.category == IdeaCategory.constraint ||
        secondary.category == IdeaCategory.constraint) {
      final constraint = primary.category == IdeaCategory.constraint
          ? primary
          : secondary;
      final partner = identical(constraint, primary) ? secondary : primary;
      return _synthesizeWithConstraint(
        constraint: constraint,
        partner: partner,
        hash: hash,
      );
    }

    if (primary.category == IdeaCategory.businessModel ||
        secondary.category == IdeaCategory.businessModel) {
      final model = primary.category == IdeaCategory.businessModel
          ? primary
          : secondary;
      final partner = identical(model, primary) ? secondary : primary;
      return _synthesizeWithBusinessModel(
        model: model,
        partner: partner,
        hash: hash,
      );
    }

    final pLabel = primary.label;
    final sLabel = secondary.label;
    final pLead = _cleanClause(primary.summary);
    final sLead = _cleanClause(secondary.summary);
    final isProblem = primary.category == IdeaCategory.problem;

    return switch ((primaryLayer, secondaryLayer)) {
      (SemanticLayer.humanCore, SemanticLayer.structure) => _SynthesizedCopy(
        title: _pick(hash, [
          if (isProblem) ...[
            'Antidote to $pLabel',
            'Unwinding $pLabel',
            '$sLabel Against $pLabel',
            'The Quiet $sLabel Loop',
          ] else ...[
            '$sLabel of $pLabel',
            'The $pLabel Loop',
            'Rituals of $sLabel',
            '$sLabel Commons',
          ],
        ]),
        pitch: isProblem
            ? 'Applies the dynamics of $sLabel to dissolve the friction of $pLabel through play rather than willpower.'
            : 'Uses the lightweight rules of $sLabel to cultivate $pLabel without turning it into a chore.',
        whyItWorks:
            '$pLabel starts from an unmistakable human pull ($pLead). Pairing it with $sLabel ($sLead) creates a self-sustaining rhythm people come back to out of curiosity.',
        possibleForms: const [
          'Async Mobile App',
          'Community Mechanic',
          'Social Experiment',
        ],
      ),
      (SemanticLayer.humanCore, SemanticLayer.capability) => _SynthesizedCopy(
        title: _pick(hash, [
          if (isProblem) ...[
            'Calm Relief via $sLabel',
            'Quiet Shield for $pLabel',
            '$sLabel Buffer',
            'Softening $pLabel',
          ] else ...[
            'Living Signal for $pLabel',
            '$sLabel Sanctuary',
            'The $pLabel Instrument',
            'Resonant $sLabel',
          ],
        ]),
        pitch: isProblem
            ? 'Deploys $sLabel quietly in the background to absorb $pLabel before it demands attention.'
            : 'Channels $sLabel beneath the surface to give $pLabel a subtle, responsive presence.',
        whyItWorks:
            'Rather than asking users to manage $pLabel ($pLead) manually, $sLabel ($sLead) senses context gracefully and acts with near-zero friction.',
        possibleForms: const [
          'Ambient Tool',
          'Connected Object',
          'Mobile Companion',
        ],
      ),
      (SemanticLayer.humanCore, SemanticLayer.aesthetic) => _SynthesizedCopy(
        title: _pick(hash, [
          '$sLabel Keepsake',
          'Atlas of $pLabel',
          'Studies in $sLabel',
          'Echoes of $sLabel',
        ]),
        pitch: isProblem
            ? 'Reframes the tension of $pLabel inside the tactile sensory language of $sLabel.'
            : 'Gives $pLabel an evocative physical atmosphere shaped by $sLabel.',
        whyItWorks:
            'Intangible states like $pLabel ($pLead) feel newly approachable when translated through the visual and spatial grammar of $sLabel ($sLead).',
        possibleForms: const [
          'Interactive Toy',
          'Visual Journal',
          'Art Installation',
        ],
      ),
      (SemanticLayer.humanCore, SemanticLayer.form) => _SynthesizedCopy(
        title: _pick(hash, [
          '$sLabel for $pLabel',
          'Slow $sLabel',
          'The $pLabel Edition',
          'Intimate $sLabel',
        ]),
        pitch: isProblem
            ? 'Uses the welcoming frame of $sLabel to turn $pLabel into a five-minute playful release.'
            : 'Channels $pLabel into an unhurried $sLabel built for wandering rather than productivity.',
        whyItWorks:
            'People already know how to step into $sLabel ($sLead). Anchoring that familiar form in $pLabel ($pLead) creates immediate emotional pull with zero onboarding.',
        possibleForms: [sLabel, 'Mobile Experience', 'Weekend Prototype'],
      ),
      (SemanticLayer.structure, SemanticLayer.capability) => _SynthesizedCopy(
        title: _pick(hash, [
          '$sLabel Protocol',
          'Autonomous $pLabel',
          'Field $pLabel',
          'The $sLabel Engine',
        ]),
        pitch:
            'Pairs the coordination logic of $pLabel with $sLabel so small groups self-organize effortlessly.',
        whyItWorks:
            '$pLabel ($pLead) typically stalls under manual upkeep; $sLabel ($sLead) provides the quiet technical substrate that makes the loop feel natural.',
        possibleForms: const [
          'Local-First Tool',
          'Protocol Prototype',
          'Utility App',
        ],
      ),
      (SemanticLayer.structure, SemanticLayer.aesthetic) => _SynthesizedCopy(
        title: _pick(hash, [
          '$sLabel Almanac',
          'The $pLabel Diorama',
          'Tactile $pLabel',
          '$sLabel Playbook',
        ]),
        pitch:
            'Expresses the emergent rules of $pLabel through the unmistakable atmosphere of $sLabel.',
        whyItWorks:
            'Abstract mechanisms like $pLabel ($pLead) become immediately legible and joyful when every state change looks and feels like $sLabel ($sLead).',
        possibleForms: const ['Cozy Strategy Game', 'Interactive Essay', 'App'],
      ),
      (SemanticLayer.structure, SemanticLayer.form) => _SynthesizedCopy(
        title: _pick(hash, [
          '$pLabel Studio',
          'Playable $pLabel',
          'The $sLabel Loop',
          'Emergent $sLabel',
        ]),
        pitch:
            'Reinvents $sLabel around one defining interactive mechanic borrowed from $pLabel.',
        whyItWorks:
            'Conventional $sLabel experiences ($sLead) follow predictable arcs. Injecting $pLabel ($pLead) sparks surprising behavior from the very first minute.',
        possibleForms: [sLabel, 'Indie Game', 'Interactive Zine'],
      ),
      (SemanticLayer.capability, SemanticLayer.aesthetic) => _SynthesizedCopy(
        title: _pick(hash, [
          '$sLabel Instrument',
          'Poetic $pLabel',
          'Cabinet of $sLabel',
          'Living $sLabel',
        ]),
        pitch:
            'Hides $pLabel quietly behind a tactile $sLabel surface so technology feels humane and collectible.',
        whyItWorks:
            'Raw capabilities like $pLabel ($pLead) often read as sterile demos; clothing them in $sLabel ($sLead) invites emotional curiosity before explanation.',
        possibleForms: const [
          'Creative Tool',
          'Interactive Exhibition',
          'Hardware Concept',
        ],
      ),
      (SemanticLayer.capability, SemanticLayer.form) => _SynthesizedCopy(
        title: _pick(hash, [
          'Live $sLabel',
          'Responsive $sLabel',
          '$pLabel Studio',
          'Adaptive $sLabel',
        ]),
        pitch:
            'Creates a responsive $sLabel that reacts organically to real-world signals through $pLabel.',
        whyItWorks:
            'Placing $pLabel ($pLead) inside the familiar invitation of $sLabel ($sLead) lets people discover a new capability by playing with it directly.',
        possibleForms: [sLabel, 'Creative App', 'Hardware Prototype'],
      ),
      (SemanticLayer.aesthetic, SemanticLayer.form) => _SynthesizedCopy(
        title: _pick(hash, [
          '$pLabel Folio',
          'Nocturne $sLabel',
          'The $pLabel Archive',
          'Crafted $sLabel',
        ]),
        pitch:
            'Blends the sensory world of $pLabel with the intimate pacing of $sLabel.',
        whyItWorks:
            'The visual character of $pLabel ($pLead) gives $sLabel ($sLead) an unmistakable signature that stands apart from generic utility software.',
        possibleForms: [sLabel, 'Editorial App', 'Physical Artifact'],
      ),
      _ => _SynthesizedCopy(
        title: 'Drift of $pLabel',
        pitch: 'Weaves $pLabel and $sLabel into a compact exploratory toy.',
        whyItWorks:
            'Combining $pLabel ($pLead) with $sLabel ($sLead) opens an unexpected design direction worth prototyping.',
        possibleForms: const ['Micro-App', 'Interactive Toy'],
      ),
    };
  }

  _SynthesizedCopy _synthesizeWithConstraint({
    required IdeaAtom constraint,
    required IdeaAtom partner,
    required int hash,
  }) {
    final cLabel = constraint.label;
    final pLabel = partner.label;
    final cLead = _cleanClause(constraint.summary);
    final pLead = _cleanClause(partner.summary);
    final isProblem = partner.category == IdeaCategory.problem;

    return _SynthesizedCopy(
      title: _pick(hash, [
        '$cLabel Edition: $pLabel',
        'Strict $pLabel',
        'The $cLabel Cut',
        'Bound by $cLabel',
      ]),
      pitch: isProblem
          ? 'Applies a deliberate "$cLabel" boundary to disarm $pLabel and restore calm agency.'
          : 'Reimagines $pLabel under one unbreakable "$cLabel" constraint so limitation becomes the delight.',
      whyItWorks:
          'When $pLabel ($pLead) obeys a strict "$cLabel" discipline ($cLead), feature bloat vanishes and every single interaction carries sharper meaning.',
      possibleForms: [
        if (partner.category == IdeaCategory.medium) partner.label,
        'Single-Purpose App',
        'Minimalist Toy',
        'Hardware Study',
      ].take(3).toList(growable: false),
    );
  }

  _SynthesizedCopy _synthesizeWithBusinessModel({
    required IdeaAtom model,
    required IdeaAtom partner,
    required int hash,
  }) {
    final mLabel = model.label;
    final pLabel = partner.label;
    final mLead = _cleanClause(model.summary);
    final pLead = _cleanClause(partner.summary);

    return _SynthesizedCopy(
      title: _pick(hash, [
        '$mLabel Guild',
        'Sustained $pLabel',
        'The $pLabel Commons',
        '$mLabel Circle',
      ]),
      pitch:
          'Sustains a community around $pLabel using a $mLabel model instead of ads or engagement traps.',
      whyItWorks:
          'Aligning $pLabel ($pLead) with $mLabel ($mLead) protects creative trust while giving small circles a durable way to keep the work alive.',
      possibleForms: [
        if (partner.category == IdeaCategory.medium) partner.label,
        'Community Platform',
        'Indie Co-op',
        'Civic Prototype',
      ].take(3).toList(growable: false),
    );
  }

  _SynthesizedCopy _synthesizeConnectedSameLayer({
    required IdeaAtom primary,
    required IdeaAtom secondary,
    required AtomEdge? connectingEdge,
    required int hash,
  }) {
    final pLabel = primary.label;
    final sLabel = secondary.label;
    final pLead = _cleanClause(primary.summary);
    final sLead = _cleanClause(secondary.summary);
    final relation = connectingEdge?.type ?? AtomRelationType.related;

    final phrase = switch (relation) {
      AtomRelationType.contrasts => 'reconciles the creative tension between',
      AtomRelationType.solves => 'turns the friction between',
      AtomRelationType.transforms => 'mutates',
      AtomRelationType.amplifies => 'intensifies',
      AtomRelationType.enables => 'bridges',
      AtomRelationType.resembles => 'mirrors the hidden structure linking',
      AtomRelationType.reflects => 'echoes',
      AtomRelationType.related => 'braids together',
    };
    final tail = relation == AtomRelationType.solves
        ? 'into a calm interactive counterweight.'
        : 'into a single playful interactive loop.';

    return _SynthesizedCopy(
      title: _pick(hash, [
        'Counterweight: $pLabel',
        'Dual Lens on $sLabel',
        'Bridge of $pLabel',
      ]),
      pitch: 'An exploratory study that $phrase $pLabel and $sLabel $tail',
      whyItWorks:
          'Because $pLabel ($pLead) and $sLabel ($sLead) sit in the same layer yet pull along distinct axes, pairing them reveals an immediate tactile contrast.',
      possibleForms: const [
        'Interactive Prototype',
        'Playable Study',
        'Micro-App',
      ],
    );
  }

  List<DiscoveryMutation> _buildContextualMutations({
    required IdeaAtom primary,
    required IdeaAtom secondary,
    required String baseTitle,
    required List<String> tags,
  }) {
    final compactTags = tags.take(2).toList(growable: false);
    final axes = _chooseMutationAxes(primary, secondary);
    return axes
        .map(
          (axis) => _buildMutationForAxis(
            axis: axis,
            primary: primary,
            secondary: secondary,
            baseTitle: baseTitle,
            compactTags: compactTags,
          ),
        )
        .toList(growable: false);
  }

  List<MutationAxis> _chooseMutationAxes(IdeaAtom primary, IdeaAtom secondary) {
    final cats = {primary.category, secondary.category};
    final chosen = <MutationAxis>[MutationAxis.smaller];

    if (cats.contains(IdeaCategory.technology) ||
        primary.rarity == AtomRarity.legendary ||
        secondary.rarity == AtomRarity.legendary) {
      chosen.add(MutationAxis.soloBuildable);
    } else if (cats.contains(IdeaCategory.visualMotif) ||
        cats.contains(IdeaCategory.medium)) {
      chosen.add(MutationAxis.physical);
    } else {
      chosen.add(MutationAxis.game);
    }

    if (cats.contains(IdeaCategory.emotion) ||
        cats.contains(IdeaCategory.desire) ||
        cats.contains(IdeaCategory.businessModel)) {
      chosen.add(MutationAxis.social);
    } else if (cats.contains(IdeaCategory.technology)) {
      chosen.add(MutationAxis.withoutAi);
    } else {
      chosen.add(MutationAxis.stranger);
    }

    return chosen;
  }

  DiscoveryMutation _buildMutationForAxis({
    required MutationAxis axis,
    required IdeaAtom primary,
    required IdeaAtom secondary,
    required String baseTitle,
    required List<String> compactTags,
  }) {
    final p = primary.label;
    final s = secondary.label;
    return switch (axis) {
      MutationAxis.smaller => DiscoveryMutation(
        axis: MutationAxis.smaller,
        label: 'Make it smaller',
        title: 'One-Minute $baseTitle',
        pitch:
            'Condense "$baseTitle" into a single 30-second daily gesture built strictly from $p and $s.',
        whyItWorks:
            'Removing setup menus lets the core spark fit effortlessly into a brief pocket pause.',
        possibleForms: const ['Home Widget', 'Single-Screen App', 'Daily Toy'],
        tags: [...compactTags, 'minimal'],
      ),
      MutationAxis.game => DiscoveryMutation(
        axis: MutationAxis.game,
        label: 'Turn into a game',
        title: '$baseTitle: Playable Loop',
        pitch:
            'Reframe "$baseTitle" as a calm asynchronous game where $p shifts the world through $s.',
        whyItWorks:
            'Gentle discovery loops invite repeat wandering far longer than static tools.',
        possibleForms: const [
          'Async Mobile Game',
          'Tabletop Prototype',
          'Playable World',
        ],
        tags: [...compactTags, 'game'],
      ),
      MutationAxis.stranger => DiscoveryMutation(
        axis: MutationAxis.stranger,
        label: 'Make it stranger',
        title: 'Uncanny $baseTitle',
        pitch:
            'Push "$baseTitle" toward a poetic extreme where $s behaves like an autonomous living creature.',
        whyItWorks:
            'Stepping past safe utility uncovers distinctive creative forms mainstream apps ignore.',
        possibleForms: const [
          'Experimental Toy',
          'Art Installation',
          'Speculative Study',
        ],
        tags: [...compactTags, 'experimental'],
      ),
      MutationAxis.withoutAi => DiscoveryMutation(
        axis: MutationAxis.withoutAi,
        label: 'Without AI',
        title: 'Analog $baseTitle',
        pitch:
            'Strip out models and servers—deliver "$baseTitle" through simple deterministic rules and craft.',
        whyItWorks:
            'Offline deterministic mechanics feel trustworthy, fast, and timeless.',
        possibleForms: const ['Offline Tool', 'Analog Kit', 'Minimal App'],
        tags: [...compactTags, 'analog'],
      ),
      MutationAxis.soloBuildable => DiscoveryMutation(
        axis: MutationAxis.soloBuildable,
        label: 'Solo weekend build',
        title: 'Weekend $baseTitle',
        pitch:
            'Scope "$baseTitle" to one weekend prototype using local phone sensors to test $p × $s fast.',
        whyItWorks:
            'Validating the emotional spark in 48 hours beats spending months on speculative infrastructure.',
        possibleForms: const [
          'Weekend Prototype',
          'Indie Mobile App',
          'Web Toy',
        ],
        tags: [...compactTags, 'indie'],
      ),
      MutationAxis.physical => DiscoveryMutation(
        axis: MutationAxis.physical,
        label: 'Make it physical',
        title: 'Tactile $baseTitle',
        pitch:
            'Move "$baseTitle" off glass entirely into a pocket object or paper artifact shaped by $s.',
        whyItWorks:
            'Physical weight and texture give the idea quiet permanence in real rooms.',
        possibleForms: const ['Desk Object', 'Print Edition', 'Hardware Toy'],
        tags: [...compactTags, 'physical'],
      ),
      MutationAxis.social => DiscoveryMutation(
        axis: MutationAxis.social,
        label: 'Make it social',
        title: 'Shared $baseTitle',
        pitch:
            'Open "$baseTitle" to a quiet circle of three to five friends who co-evolve $p through $s.',
        whyItWorks:
            'Small high-trust circles create warm resonance without public feed pressure.',
        possibleForms: const [
          'Small-Circle App',
          'Co-op Toy',
          'Community Ritual',
        ],
        tags: [...compactTags, 'social'],
      ),
    };
  }

  double _computeNovelty(IdeaAtom a, IdeaAtom b, bool crossLayer) {
    final avg = (a.novelty + b.novelty) / 2;
    final rarityBonus = (a.rarity.index + b.rarity.index) * 0.03;
    final layerBonus = crossLayer ? 0.08 : 0.02;
    return _round2((avg * 0.78 + rarityBonus + layerBonus).clamp(0.32, 0.96));
  }

  double _computeFeasibility(
    IdeaAtom a,
    IdeaAtom b,
    SemanticLayer layerA,
    SemanticLayer layerB,
  ) {
    var score = 0.84 - ((a.novelty + b.novelty) * 0.2);
    if (a.rarity == AtomRarity.legendary || b.rarity == AtomRarity.legendary) {
      score -= 0.16;
    }
    if (layerA == SemanticLayer.form || layerB == SemanticLayer.form) {
      score += 0.07;
    }
    if (layerA == SemanticLayer.structure ||
        layerB == SemanticLayer.structure) {
      score += 0.04;
    }
    return _round2(score.clamp(0.24, 0.95));
  }

  List<String> _mergeTags(
    IdeaAtom a,
    IdeaAtom b,
    SemanticLayer layerA,
    SemanticLayer layerB,
  ) {
    final set = <String>{
      ...a.tags.take(2),
      ...b.tags.take(2),
      if (layerA != layerB) 'cross-layer',
    };
    return set.take(4).toList(growable: false);
  }

  static String _cleanClause(String summary) {
    final trimmed = summary.trim();
    if (trimmed.isEmpty) return trimmed;
    final noPeriod = trimmed.endsWith('.')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
    if (noPeriod.length <= 1) return noPeriod.toLowerCase();
    return '${noPeriod[0].toLowerCase()}${noPeriod.substring(1)}';
  }

  static String _pick(int hash, List<String> options) =>
      options[hash % options.length];

  static double _round2(double value) => (value * 100).round() / 100;

  static int _stableHash(String input) {
    var hash = 2166136261;
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * 16777619) & 0x7fffffff;
    }
    return hash;
  }
}

class _SynthesizedCopy {
  const _SynthesizedCopy({
    required this.title,
    required this.pitch,
    required this.whyItWorks,
    required this.possibleForms,
  });

  final String title;
  final String pitch;
  final String whyItWorks;
  final List<String> possibleForms;
}
