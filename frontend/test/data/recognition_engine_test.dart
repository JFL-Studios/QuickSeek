import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';
import 'package:quickseek/recognition/object_recognition/object_recognition.dart';
import 'package:quickseek/data/detection/recognition_engine.dart';
import 'package:quickseek/data/models/mission.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const expectedOutdoorTargets = <String, String>{
    'bicycle': 'bicycle',
    'car': 'car',
    'stop_sign': 'stop sign',
    'traffic_light': 'traffic light',
    'bench': 'bench',
    'bus': 'bus',
    'dog': 'dog',
    'fire_hydrant': 'fire hydrant',
    'parking_meter': 'parking meter',
  };

  group('LiveRecognitionEngine outdoor COCO catalog', () {
    test(
      'mergeOutdoorCocoCatalog includes all 9 outdoor targets with COCO model and 0.5 confidence',
      () async {
        final base = await ObjectCatalog.loadBundled();
        final merged = LiveRecognitionEngine.mergeOutdoorCocoCatalog(base);

        for (final entry in expectedOutdoorTargets.entries) {
          final obj = merged.byId(entry.key);
          expect(obj.modelId, cocoModelId);
          expect(obj.minConfidence, 0.5);
          expect(obj.labels, contains(entry.value));
        }

        // Bundled targets remain available alongside added outdoor objects.
        expect(merged.byId('cup'), isNotNull);
        expect(merged.byId('stop_sign'), isNotNull);
      },
    );

    test('mergeOutdoorCocoCatalog is idempotent and deduplicates existing IDs', () async {
      final base = await ObjectCatalog.loadBundled();
      final once = LiveRecognitionEngine.mergeOutdoorCocoCatalog(base);
      final twice = LiveRecognitionEngine.mergeOutdoorCocoCatalog(once);

      expect(twice.objects.length, once.objects.length);
      expect({for (final obj in twice.objects) obj.id}.length, twice.objects.length);
    });

    test('confidenceIn matches exact COCO labels for all 9 outdoor targets', () async {
      final merged = LiveRecognitionEngine.mergeOutdoorCocoCatalog(
        await ObjectCatalog.loadBundled(),
      );

      for (final entry in expectedOutdoorTargets.entries) {
        final obj = merged.byId(entry.key);
        final hit = obj.confidenceIn(
          RecognitionResult(
            recognitions: [Recognition(entry.value, 0.72)],
            analysisTime: const Duration(milliseconds: 10),
          ),
        );
        final miss = obj.confidenceIn(
          RecognitionResult(
            recognitions: const [Recognition('unrelated_label', 0.99)],
            analysisTime: const Duration(milliseconds: 10),
          ),
        );
        expect(hit, closeTo(0.72, 1e-6));
        expect(miss, 0.0);
      }
    });
  });

  group('LiveRecognitionEngine.resolveObjectIdForMission', () {
    late ObjectCatalog merged;

    setUpAll(() async {
      merged = LiveRecognitionEngine.mergeOutdoorCocoCatalog(await ObjectCatalog.loadBundled());
    });

    test('resolves all 9 outdoor targets from updated backend payloads', () {
      const acceptedByTarget = <String, List<String>>{
        'bicycle': ['bike'],
        'car': ['automobile'],
        'stop_sign': ['stop_sign'],
        'traffic_light': ['traffic_light'],
        'bench': [],
        'bus': ['autobus'],
        'dog': [],
        'fire_hydrant': ['fire_hydrant', 'hydrant'],
        'parking_meter': ['parking_meter'],
      };

      for (final entry in expectedOutdoorTargets.entries) {
        final mission = Mission(
          id: 'm_${entry.key}',
          targetId: entry.key,
          pool: 'outdoor',
          modelClass: entry.value,
          acceptedClasses: acceptedByTarget[entry.key]!,
        );
        expect(
          LiveRecognitionEngine.resolveObjectIdForMission(mission, merged),
          entry.key,
          reason: 'Updated backend payload should resolve ${entry.key}',
        );
      }
    });

    test('resolves all 9 outdoor targets from legacy Fly.io payloads with empty targetId', () {
      for (final entry in expectedOutdoorTargets.entries) {
        final mission = Mission(
          id: 'm_legacy_${entry.key}',
          targetId: '',
          pool: 'outdoor',
          modelClass: entry.value,
          acceptedClasses: const [],
        );
        expect(
          LiveRecognitionEngine.resolveObjectIdForMission(mission, merged),
          entry.key,
          reason: 'Legacy empty targetId should resolve ${entry.value} -> ${entry.key}',
        );
      }
    });

    test('resolves space-separated targetId, mixed case, whitespace, and legacy synonyms', () {
      final cases = <(Mission, String)>[
        (
          const Mission(id: 'm1', targetId: 'traffic light', modelClass: 'traffic light'),
          'traffic_light',
        ),
        (
          const Mission(id: 'm2', targetId: '  Fire Hydrant  ', modelClass: 'fire hydrant'),
          'fire_hydrant',
        ),
        (
          const Mission(id: 'm3', targetId: 'parking meter', modelClass: 'parking meter'),
          'parking_meter',
        ),
        (const Mission(id: 'm4', targetId: 'stop sign', modelClass: 'stop sign'), 'stop_sign'),
        (const Mission(id: 'm5', targetId: '', modelClass: 'bike'), 'bicycle'),
        (const Mission(id: 'm6', targetId: '', modelClass: 'automobile'), 'car'),
        (const Mission(id: 'm7', targetId: '', modelClass: 'autobus'), 'bus'),
        (const Mission(id: 'm8', targetId: '', modelClass: 'hydrant'), 'fire_hydrant'),
      ];

      for (final (mission, expectedId) in cases) {
        expect(LiveRecognitionEngine.resolveObjectIdForMission(mission, merged), expectedId);
      }
    });

    test('returns null for motion and unknown targets', () {
      for (final id in ['six_seven', 'jumping_jacks', 'jumps', 'push_ups', 'unicorn']) {
        final mission = Mission(id: 'm_$id', targetId: id, modelClass: id);
        expect(LiveRecognitionEngine.resolveObjectIdForMission(mission, merged), isNull);
      }
    });
  });

  // Cross-checks the real backend catalog: no mission may fall into
  // RecognitionMode.unsupported (which would never open the camera).
  group('backend catalog.json resolves on device', () {
    late List<Mission> missions;
    late ObjectCatalog objects;
    final motions = MotionCatalog.defaults();

    setUpAll(() async {
      final file = File('../backend/internal/mission/catalog.json');
      final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      missions = [
        for (final m in json['missions'] as List<dynamic>)
          Mission.fromJson(m as Map<String, dynamic>),
      ];
      objects = LiveRecognitionEngine.mergeOutdoorCocoCatalog(await ObjectCatalog.loadBundled());
    });

    test('contains 37 missions: 9 outdoor, 24 indoor, 4 motion', () {
      int count(String pool) => missions.where((m) => m.pool == pool).length;
      expect(missions, hasLength(37));
      expect(count('outdoor'), 9);
      expect(count('indoor'), 24);
      expect(count('motion'), 4);
    });

    test('every enabled object of the catalog has a mission', () {
      final targets = {for (final m in missions) m.targetId};
      for (final object in objects.enabledObjects) {
        expect(targets, contains(object.id), reason: '${object.id} would never be asked in game');
      }
    });

    test('every object mission resolves to its targetId in the merged catalog', () {
      for (final m in missions.where((m) => m.pool != 'motion')) {
        expect(
          LiveRecognitionEngine.resolveMotionIdForMission(m, motions),
          isNull,
          reason: '${m.targetId} must not be routed to motion recognition',
        );
        expect(
          LiveRecognitionEngine.resolveObjectIdForMission(m, objects),
          m.targetId,
          reason: '${m.pool}/${m.targetId} would be unsupported',
        );
      }
    });

    test('every motion mission resolves to a MotionCatalog detector', () {
      for (final m in missions.where((m) => m.pool == 'motion')) {
        expect(
          LiveRecognitionEngine.resolveMotionIdForMission(m, motions),
          m.targetId,
          reason: 'motion/${m.targetId} would be unsupported',
        );
      }
    });

    test('legacy payloads (empty targetId) still resolve every motion mission', () {
      for (final m in missions.where((m) => m.pool == 'motion')) {
        final legacy = m.copyWith(targetId: '');
        expect(LiveRecognitionEngine.resolveMotionIdForMission(legacy, motions), m.targetId);
      }
    });
  });
}
