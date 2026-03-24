import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService extends GetxService {
  static SettingsService get to => Get.find();

  late SharedPreferences _prefs;

  // Observable settings
  final RxBool autofillEnabled = true.obs;
  final RxBool autoSave = true.obs;
  final RxBool encryptSensitive = false.obs;
  final RxBool rankByFrequency = true.obs;
  final RxBool rankByRecency = true.obs;
  final RxInt suggestionLimit = 5.obs;

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
    _load();
  }

  void _load() {
    autofillEnabled.value = _prefs.getBool('autofill_enabled') ?? true;
    autoSave.value = _prefs.getBool('auto_save') ?? true;
    encryptSensitive.value = _prefs.getBool('encrypt_sensitive') ?? false;
    rankByFrequency.value = _prefs.getBool('rank_by_frequency') ?? true;
    rankByRecency.value = _prefs.getBool('rank_by_recency') ?? true;
    suggestionLimit.value = _prefs.getInt('suggestion_limit') ?? 5;
  }

  Future<void> setAutofillEnabled(bool v) async {
    autofillEnabled.value = v;
    await _prefs.setBool('autofill_enabled', v);
  }

  Future<void> setAutoSave(bool v) async {
    autoSave.value = v;
    await _prefs.setBool('auto_save', v);
  }

  Future<void> setEncryptSensitive(bool v) async {
    encryptSensitive.value = v;
    await _prefs.setBool('encrypt_sensitive', v);
  }

  Future<void> setRankByFrequency(bool v) async {
    rankByFrequency.value = v;
    await _prefs.setBool('rank_by_frequency', v);
  }

  Future<void> setRankByRecency(bool v) async {
    rankByRecency.value = v;
    await _prefs.setBool('rank_by_recency', v);
  }

  Future<void> setSuggestionLimit(int v) async {
    suggestionLimit.value = v;
    await _prefs.setInt('suggestion_limit', v);
  }

  Future<void> resetAll() async {
    await _prefs.clear();
    _load();
  }
}
