import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/public_sermon_model.dart';

typedef ChurchSermons = ({String churchName, List<PublicSermonModel> sermons});

class ChurchSermonService {
  static const _codeKey = 'church_code';
  static const shareBaseUrl = 'https://ai-canaan-church.web.app/?church=';

  static Future<String?> savedCode() async =>
      (await SharedPreferences.getInstance()).getString(_codeKey);

  static Future<void> saveCode(String? code) async {
    final prefs = await SharedPreferences.getInstance();
    code == null
        ? await prefs.remove(_codeKey)
        : await prefs.setString(_codeKey, code);
  }

  /// 교회가 없거나 사용 중이 아니면 null.
  static Future<ChurchSermons?> load(String code, {int limit = 30}) async {
    final church = FirebaseFirestore.instance.collection('churches').doc(code);
    final info = await church.get();
    final data = info.data();
    if (data == null || data['isActive'] != true) return null;
    final name = (data['name'] as String?) ?? '우리 교회';
    final region = (data['region'] as String?) ?? '';
    final snap = await church
        .collection('sermons')
        .orderBy('date', descending: true)
        .limit(limit)
        .get();
    return (
      churchName: name,
      sermons: snap.docs
          .map((d) => PublicSermonModel.fromChurchSermon(d.id, d.data(),
              churchName: name, region: region))
          .toList(),
    );
  }
}
