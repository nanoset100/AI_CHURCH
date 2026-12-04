import 'package:ai_canaan_church/models/public_sermon_model.dart';
import 'package:ai_canaan_church/screens/church/church_sermon_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('church sermon maps to the public sermon card fields', () {
    final date = DateTime(2026, 11, 30);
    final sermon = PublicSermonModel.fromChurchSermon(
        's1',
        {
          'title': '살아있는 제물',
          'pastor': '이재훈',
          'bibleVerse': '로마서 12:1-2',
          'summary': '**거룩한** 산 제물',
          'date': Timestamp.fromDate(date),
          'audioUrl': 'https://example.com/a.mp3',
          'devotionals': {'day1': '[월요일] **오늘** 묵상', 'day2': '화요일 묵상'},
        },
        churchName: '임자진리교회',
        region: '전남');

    expect(sermon.broadcastDate, date);
    expect(sermon.source, '임자진리교회 설교');
    expect(sermon.region, '전남');
    expect(sermon.summary, '거룩한 산 제물');
    expect(sermon.devotionals['day1'], '오늘 묵상');
    expect(sermon.application, '오늘 묵상');
    expect(sermon.audioUrl, 'https://example.com/a.mp3');
  });

  test('church code accepts short ids and rejects paths', () {
    expect(cleanChurchCode(' 1004 '), '1004');
    expect(cleanChurchCode('1004/members'), isNull);
    expect(cleanChurchCode(''), isNull);
    expect(cleanChurchCode(null), isNull);
  });
}
