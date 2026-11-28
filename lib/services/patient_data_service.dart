import 'dart:io';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:fyp_revised/models/patient_model.dart';
import 'package:fyp_revised/models/memory_model.dart';
import 'package:fyp_revised/models/calming_item_model.dart';
import 'package:fyp_revised/models/routine_task_model.dart';
import 'package:fyp_revised/models/safe_zone_model.dart';

class PatientDataService {
  static const patientBoxName = 'patient'; 
  static const patientProfilesBoxName = 'patient_profiles';
  static const memoriesBoxName = 'memories';
  static const calmingBoxName = 'calming_items';
  static const routineBoxName = 'routine_tasks';
  static const safeZonesBoxName = 'safe_zones';

  static Future<void> init() async {
    await Hive.openBox(patientProfilesBoxName);
    await Hive.openBox(memoriesBoxName);
    await Hive.openBox(calmingBoxName);
    await Hive.openBox(routineBoxName);
    await Hive.openBox(safeZonesBoxName);
    await _clearOldCalmingItemsOnce();
  }

  // The calming feature changed from Music/Sound/Breathing Exercise to
  // audio/video. The old items were demo data, so wipe them once. The flag
  // is stored in the 'patient' box so this never runs a second time and
  // never deletes items the caregiver adds afterwards.
  static Future<void> _clearOldCalmingItemsOnce() async {
    const flag = 'calmingAudioVideoReset';
    if (_patientBox.get(flag, defaultValue: false) == true) return;
    await _calmingBox.clear();
    await _patientBox.put(flag, true);
  }

  static Box get _patientBox => Hive.box(patientBoxName);
  static Box get _profilesBox => Hive.box(patientProfilesBoxName);
  static Box get _memoriesBox => Hive.box(memoriesBoxName);
  static Box get _calmingBox => Hive.box(calmingBoxName);
  static Box get _routineBox => Hive.box(routineBoxName);
  static Box get _safeZonesBox => Hive.box(safeZonesBoxName);

  static String newId() => '${DateTime.now().microsecondsSinceEpoch}';

  static Future<String> appDocumentsPath() async {
    final dir = await getApplicationDocumentsDirectory();
    return dir.path;
  }

  static Future<String> persistFile(String sourcePath, String prefix) async {
    final dir = await getApplicationDocumentsDirectory();
    final ext = sourcePath.contains('.') ? sourcePath.split('.').last : 'dat';
    final destPath =
        '${dir.path}/${prefix}_${DateTime.now().microsecondsSinceEpoch}.$ext';
    await File(sourcePath).copy(destPath);
    return destPath;
  }


  static String? getActivePatientId() =>
      _patientBox.get('activePatientId') as String?;

  static bool isSetupComplete() =>
      _patientBox.get('isSetupComplete', defaultValue: false) as bool;

  static Future<void> setActivePatient(String patientId) async {
    await _patientBox.put('activePatientId', patientId);
    await _patientBox.put('isSetupComplete', true);
  }

  static Future<void> clearActivePatient() async {
    await _patientBox.delete('activePatientId');
    await _patientBox.put('isSetupComplete', false);
  }


  static PatientModel? getPatientProfile(String patientId) =>
      _profilesBox.get(patientId) as PatientModel?;

  static Future<void> savePatientProfile(PatientModel patient) async {
    await _profilesBox.put(patient.patientId, patient);
  }

  static Future<void> deletePatientProfile(String patientId) async {
    await _profilesBox.delete(patientId);
  }

  static Future<void> deleteAllDataForPatient(String patientId) async {
    await _profilesBox.delete(patientId);
    await _memoriesBox.delete(patientId);
    await _calmingBox.delete(patientId);
    await _routineBox.delete(patientId);
    await _safeZonesBox.delete(patientId);
    if (getActivePatientId() == patientId) {
      await clearActivePatient();
    }
  }


  static List<MemoryModel> getMemories(String patientId) {
    final raw = _memoriesBox.get(patientId) as List?;
    if (raw == null) return [];
    return List<MemoryModel>.from(raw);
  }

  static Future<void> addMemory(MemoryModel memory) async {
    final list = getMemories(memory.patientId)..add(memory);
    await _memoriesBox.put(memory.patientId, list);
  }

  static Future<void> updateMemory(MemoryModel memory) async {
    final list = getMemories(memory.patientId);
    final index = list.indexWhere((m) => m.id == memory.id);
    if (index == -1) {
      list.add(memory);
    } else {
      list[index] = memory;
    }
    await _memoriesBox.put(memory.patientId, list);
  }

  static Future<void> deleteMemory(String patientId, String memoryId) async {
    final list = getMemories(patientId)..removeWhere((m) => m.id == memoryId);
    await _memoriesBox.put(patientId, list);
  }


  static List<CalmingItemModel> getCalmingItems(String patientId) {
    final raw = _calmingBox.get(patientId) as List?;
    if (raw == null) return [];
    return List<CalmingItemModel>.from(raw);
  }

  static Future<void> addCalmingItem(CalmingItemModel item) async {
    final list = getCalmingItems(item.patientId)..add(item);
    await _calmingBox.put(item.patientId, list);
  }

  static Future<void> updateCalmingItem(CalmingItemModel item) async {
    final list = getCalmingItems(item.patientId);
    final index = list.indexWhere((c) => c.id == item.id);
    if (index == -1) {
      list.add(item);
    } else {
      list[index] = item;
    }
    await _calmingBox.put(item.patientId, list);
  }

  static Future<void> deleteCalmingItem(String patientId, String itemId) async {
    final list = getCalmingItems(patientId)..removeWhere((c) => c.id == itemId);
    await _calmingBox.put(patientId, list);
  }


  static List<RoutineTaskModel> getRoutineTasks(String patientId) {
    final raw = _routineBox.get(patientId) as List?;
    if (raw == null) return [];
    final tasks = List<RoutineTaskModel>.from(raw);
    tasks.sort((a, b) =>
        (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));
    return tasks;
  }

  static Future<void> addRoutineTask(RoutineTaskModel task) async {
    final list = getRoutineTasks(task.patientId)..add(task);
    await _routineBox.put(task.patientId, list);
  }

  static Future<void> updateRoutineTask(RoutineTaskModel task) async {
    final list = getRoutineTasks(task.patientId);
    final index = list.indexWhere((t) => t.id == task.id);
    if (index == -1) {
      list.add(task);
    } else {
      // Editing a task must not reset whether it has been completed.
      list[index] = task.copyWith(done: list[index].done);
    }
    await _routineBox.put(task.patientId, list);
  }

  static Future<void> deleteRoutineTask(String patientId, String taskId) async {
    final list = getRoutineTasks(patientId)..removeWhere((t) => t.id == taskId);
    await _routineBox.put(patientId, list);
  }

  static Future<void> setRoutineTaskDone(
      String patientId, String taskId, bool done) async {
    final list = getRoutineTasks(patientId);
    final index = list.indexWhere((t) => t.id == taskId);
    if (index == -1) return;
    list[index] = list[index].copyWith(done: done);
    await _routineBox.put(patientId, list);
  }


  static List<SafeZoneModel> getSafeZones(String patientId) {
    final raw = _safeZonesBox.get(patientId) as List?;
    if (raw == null) return [];
    return List<SafeZoneModel>.from(raw);
  }

  static Future<void> saveSafeZone(SafeZoneModel zone) async {
    final list = getSafeZones(zone.patientId);
    final index = list.indexWhere((z) => z.id == zone.id);
    if (index == -1) {
      list.add(zone);
    } else {
      list[index] = zone;
    }
    await _safeZonesBox.put(zone.patientId, list);
  }

  static Future<void> deleteSafeZone(String patientId, String zoneId) async {
    final list = getSafeZones(patientId)..removeWhere((z) => z.id == zoneId);
    await _safeZonesBox.put(patientId, list);
  }
}