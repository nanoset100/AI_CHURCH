import 'package:web/web.dart' as web;

/// 주소창에 `?church=코드`를 넣거나 뺍니다. 카카오톡 브라우저의 "다른 앱으로 공유"는
/// 지금 주소를 보내므로, 어떤 길로 들어왔든 교회 링크가 공유되게 합니다.
/// Flutter가 쓰는 history.state와 #경로는 그대로 둡니다.
void showChurchInAddress(String? code) {
  final location = web.window.location;
  final query = code == null ? '' : '?church=$code';
  if (location.search == query) return;
  web.window.history.replaceState(web.window.history.state, '',
      '${location.pathname}$query${location.hash}');
}
