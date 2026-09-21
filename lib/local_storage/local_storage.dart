import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../Model/medicine_model.dart';

class LocalMedicineStorage {
  static const String medicineKey = "local_medicines";

  static Future<void> saveMedicine(MedicineModel medicine) async {
    try {
      print("========== saveMedicine() ==========");

      final prefs = await SharedPreferences.getInstance();

      List<MedicineModel> medicines = await getMedicines();

      print("Current Count : ${medicines.length}");

      medicines.add(medicine);

      print("After Add Count : ${medicines.length}");

      List<String> jsonList =
      medicines.map((e) => jsonEncode(e.toJson())).toList();

      bool result =
      await prefs.setStringList(medicineKey, jsonList);

      print("SharedPreferences Saved : $result");

      final stored = prefs.getStringList(medicineKey);

      print("========== STORED DATA ==========");

      if (stored == null || stored.isEmpty) {
        print("No data found");
      } else {
        for (int i = 0; i < stored.length; i++) {
          print("Medicine ${i + 1}");
          print(stored[i]);
        }
      }

      print("===============================");
    } catch (e, stack) {
      print("saveMedicine Error : $e");
      print(stack);
    }
  }

  static Future<List<MedicineModel>> getMedicines() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final List<String> jsonList =
          prefs.getStringList(medicineKey) ?? [];

      print("Reading ${jsonList.length} medicines");

      return jsonList
          .map((e) => MedicineModel.fromJson(jsonDecode(e)))
          .toList();
    } catch (e, stack) {
      print("getMedicines Error : $e");
      print(stack);
      return [];
    }
  }

  static Future<void> clearMedicines() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(medicineKey);

    print("All local medicines deleted.");
  }

  static Future<void> updateMedicine(MedicineModel medicine) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<MedicineModel> medicines = await getMedicines();
      int index = medicines.indexWhere((element) => element.id == medicine.id);
      if (index != -1) {
        medicines[index] = medicine;
      } else {
        medicines.add(medicine);
      }
      List<String> jsonList =
          medicines.map((e) => jsonEncode(e.toJson())).toList();
      await prefs.setStringList(medicineKey, jsonList);
      print("Local medicine updated: ${medicine.id}");
    } catch (e) {
      print("updateMedicine Error : $e");
    }
  }

  static Future<void> deleteMedicine(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<MedicineModel> medicines = await getMedicines();
      medicines.removeWhere((element) => element.id == id);
      List<String> jsonList =
          medicines.map((e) => jsonEncode(e.toJson())).toList();
      await prefs.setStringList(medicineKey, jsonList);
      print("Local medicine deleted: $id");
    } catch (e) {
      print("deleteMedicine Error : $e");
    }
  }
}