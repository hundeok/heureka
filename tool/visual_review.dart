import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heureka/app/theme/universe_theme.dart';
import 'package:heureka/features/constellation/presentation/pages/constellation_page.dart';
import 'package:heureka/features/constellation/presentation/providers/constellation_provider.dart';
import 'package:heureka/features/discovery/presentation/widgets/discovery_sheet.dart';
import 'package:heureka/features/universe/domain/entities/discovery.dart';

const samples = [
  Discovery(
    id: 'organic_displays',
    atomIds: ['ambient_computing', 'bioluminescence'],
    title: 'Organic Displays',
    pitch: 'Living interfaces that glow with the rhythm of nearby data.',
    whyItWorks:
        'Ambient computing disappears into a space, while bioluminescence gives information a quiet, living presence.',
    tags: ['calm tech', 'living systems', 'interface'],
    possibleForms: ['Public installation', 'Home object', 'Data artwork'],
    noveltyScore: 0.88,
    feasibilityScore: 0.64,
  ),
  Discovery(
    id: 'memory_weather',
    atomIds: ['location_memory', 'weather_systems'],
    title: 'Memory Weather',
    pitch: 'A place-based archive that changes with the atmosphere.',
    whyItWorks:
        'Weather gives personal memories a changing emotional texture tied to place.',
    tags: ['memory', 'place', 'atmosphere'],
    possibleForms: ['Audio walk', 'Archive', 'Mobile experience'],
    noveltyScore: 0.76,
    feasibilityScore: 0.72,
  ),
  Discovery(
    id: 'quiet_collective',
    atomIds: ['collective_intelligence', 'private_ritual'],
    title: 'Quiet Collective',
    pitch: 'Private rituals that gently accumulate into shared knowledge.',
    whyItWorks:
        'Small personal practices can reveal collective patterns without demanding public performance.',
    tags: ['ritual', 'community', 'knowledge'],
    possibleForms: ['Journal', 'Gathering', 'Research tool'],
    noveltyScore: 0.81,
    feasibilityScore: 0.68,
  ),
];

void main() {
  const screen = String.fromEnvironment(
    'HEUREKA_REVIEW_SCREEN',
    defaultValue: 'discovery',
  );
  runApp(
    ProviderScope(
      overrides: [
        savedDiscoveriesProvider.overrideWith((ref) async => samples),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: HeurekaTokens.materialTheme(),
        home: screen == 'constellation'
            ? const ConstellationPage()
            : Scaffold(
                backgroundColor: const Color(0xFFBDDCE7),
                body: DiscoverySheet(discovery: samples.first, onClose: () {}),
              ),
      ),
    ),
  );
}
