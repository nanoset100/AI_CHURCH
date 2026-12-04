import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'web_share_support_stub.dart'
    if (dart.library.js_interop) 'web_share_support.dart';

/// 카카오톡 안의 브라우저처럼 공유 창이 없는 곳에서는 share_plus가 메일 쓰기로
/// 넘어가므로, 대신 글을 복사하고 붙여 넣으라고 안내합니다.
Future<void> shareText(BuildContext context, String text) async {
  if (!kIsWeb || webShareAvailable) {
    await Share.share(text);
    return;
  }
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
    duration: Duration(seconds: 8),
    content: Text(
        '복사했어요. 카카오톡 대화방에서 입력칸을 길게 눌러 붙여넣기 해 주세요.\n'
        '또는 화면 아래 ⋮ 메뉴의 "다른 앱으로 공유"를 눌러도 돼요.',
        style: TextStyle(fontSize: 15)),
  ));
}
