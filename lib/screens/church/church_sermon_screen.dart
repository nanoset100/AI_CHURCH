import 'package:flutter/material.dart';
import '../../models/public_sermon_model.dart';
import '../../services/church_sermon_service.dart';
import '../../services/share_service.dart';
import '../../services/web_address_stub.dart'
    if (dart.library.js_interop) '../../services/web_address.dart';
import '../../theme/app_theme.dart';
import '../../widgets/sermon_list_tile.dart';
import '../../widgets/today_sermon_card.dart';
import '../search/sermon_detail_screen.dart';

final _validCode = RegExp(r'^[A-Za-z0-9_-]{1,20}$');

/// 링크의 `?church=` 값이나 입력값이 교회코드로 쓸 수 있는 모양이면 정리해서 돌려줍니다.
String? cleanChurchCode(String? raw) {
  final code = raw?.trim();
  return code != null && _validCode.hasMatch(code) ? code : null;
}

class ChurchSermonScreen extends StatefulWidget {
  final String? initialCode;
  const ChurchSermonScreen({super.key, this.initialCode});

  @override
  State<ChurchSermonScreen> createState() => _ChurchSermonScreenState();
}

class _ChurchSermonScreenState extends State<ChurchSermonScreen> {
  final _input = TextEditingController();
  String? _code;
  ChurchSermons? _church;
  bool _loading = true;
  String? _message;
  bool _canRetry = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    showChurchInAddress(null);
    _input.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final code = widget.initialCode ?? await ChurchSermonService.savedCode();
    if (code == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    await _load(code);
  }

  Future<void> _load(String code) async {
    setState(() {
      _loading = true;
      _message = null;
      _canRetry = false;
    });
    try {
      final church = await ChurchSermonService.load(code);
      if (church == null) {
        await ChurchSermonService.saveCode(null);
        showChurchInAddress(null);
        if (!mounted) return;
        setState(() {
          _church = null;
          _code = null;
          _input.text = code;
          _message = '교회코드 $code 를 찾을 수 없어요. 목사님께 받은 코드를 다시 확인해 주세요.';
        });
      } else {
        await ChurchSermonService.saveCode(code);
        showChurchInAddress(code);
        if (!mounted) return;
        setState(() {
          _church = church;
          _code = code;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _code = code;
        _message = '설교를 불러오지 못했어요. 인터넷 연결을 확인해 주세요.';
        _canRetry = true;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _submit() {
    final code = cleanChurchCode(_input.text);
    if (code == null) {
      setState(() => _message = '숫자로 된 교회코드를 넣어 주세요.');
      return;
    }
    FocusScope.of(context).unfocus();
    _load(code);
  }

  Future<void> _changeChurch() async {
    await ChurchSermonService.saveCode(null);
    showChurchInAddress(null);
    setState(() {
      _church = null;
      _code = null;
      _message = null;
      _input.clear();
    });
  }

  void _openDetail(PublicSermonModel sermon) => Navigator.push(context,
      MaterialPageRoute(builder: (_) => SermonDetailScreen(sermon: sermon)));

  void _shareLink(ChurchSermons church) => shareText(
      context,
      '${church.churchName} 설교를 휴대폰으로 들어 보세요.\n'
      '${ChurchSermonService.shareBaseUrl}$_code');

  @override
  Widget build(BuildContext context) {
    final church = _church;
    return Scaffold(
      appBar: AppBar(
        title: Text(church == null ? '우리 교회 설교' : '${church.churchName} 설교'),
        actions: [
          if (church != null && !_loading)
            IconButton(
              icon: const Icon(Icons.share_outlined, color: Colors.white),
              tooltip: '교인에게 설교 링크 보내기',
              onPressed: () => _shareLink(church),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : church == null
              ? _buildCodeForm()
              : _buildSermons(church),
    );
  }

  Widget _buildCodeForm() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(Icons.church_outlined, size: 48, color: AppTheme.primary),
        const SizedBox(height: 16),
        const Text('우리 교회 설교 듣기',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        const Text('목사님께 받은 교회코드를 넣으면\n우리 교회 설교를 듣고 읽을 수 있어요.',
            textAlign: TextAlign.center,
            style:
                TextStyle(fontSize: 15, color: AppTheme.textMid, height: 1.6)),
        const SizedBox(height: 24),
        TextField(
          controller: _input,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, letterSpacing: 4),
          decoration: const InputDecoration(
              labelText: '교회코드', border: OutlineInputBorder()),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16)),
          child: const Text('설교 보기', style: TextStyle(fontSize: 17)),
        ),
        if (_message != null) ...[
          const SizedBox(height: 16),
          Text(_message!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.redAccent, height: 1.5)),
          if (_canRetry && _code != null)
            TextButton(
                onPressed: () => _load(_code!), child: const Text('다시 시도')),
        ],
      ],
    );
  }

  Widget _buildSermons(ChurchSermons church) {
    final sermons = church.sermons;
    return RefreshIndicator(
      onRefresh: () => _load(_code!),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          if (sermons.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Text('아직 등록된 설교가 없어요.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: AppTheme.textMid)),
            )
          else ...[
            TodaySermonCard(sermon: sermons.first, compact: true),
            if (sermons.length > 1) ...[
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Text('지난 설교',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark)),
              ),
              for (final s in sermons.skip(1))
                SermonListTile(sermon: s, onTap: () => _openDetail(s)),
            ],
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            child: OutlinedButton.icon(
              onPressed: () => _shareLink(church),
              icon: const Icon(Icons.share_outlined),
              label: const Text('교인에게 설교 링크 보내기'),
              style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ),
          TextButton(onPressed: _changeChurch, child: const Text('다른 교회코드 넣기')),
        ],
      ),
    );
  }
}
