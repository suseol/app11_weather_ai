import 'package:flutter/material.dart';

import '../models/weather_models.dart';
import '../services/weather_ai_service.dart';

// lab11 제공: AI에게 날씨를 묻는 화면.
// 질문을 보내면 답과 함께 '앱이 실행한 함수' 기록을 보여 준다(S03, S04).
class AskAiPage extends StatefulWidget {
  final Region region; // 홈에서 보고 있던 지역 ('여기 날씨'를 물을 때 사용)

  const AskAiPage({super.key, required this.region});

  @override
  State<AskAiPage> createState() => _AskAiPageState();
}

class _AskAiPageState extends State<AskAiPage> {
  final _controller = TextEditingController();
  String _answer = ''; // AI의 마지막 답
  final _logs = <String>[]; // 함수 호출 기록 (AI 요청 → 앱 실행)
  bool _asking = false; // 답을 기다리는 중인지
  final _ai = WeatherAiService(); // S03

  // 눌러서 바로 물어볼 수 있는 예시 질문
  static const _examples = [
    '대전 지금 날씨 어때?',
    '부산이랑 제주 중 어디가 더 따뜻해?',
    '내일 서울 날씨는?',
    '천안에 최근 올라온 사진 있어?',
  ];

  // 기록 한 줄을 화면과 콘솔에 함께 남긴다.
  void _addLog(String line) {
    debugPrint(line);
    if (mounted) setState(() => _logs.add(line));
  }

  Future<void> _ask() async {
    final question = _controller.text.trim();
    if (question.isEmpty || _asking) return;
    FocusScope.of(context).unfocus(); // 키보드 닫기
    setState(() {
      _asking = true;
      _answer = '';
      _logs.clear();
    });
    _addLog('질문: $question');
    try {
      final answer = await _ai.ask(question, _addLog); // S03 AI에게 질문
      if (!mounted) return;
      setState(() => _answer = answer);
    } catch (e) {
      if (!mounted) return;
      setState(() => _answer = 'AI 오류: $e');
    } finally {
      if (mounted) setState(() => _asking = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI에게 날씨 묻기')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextField(
              controller: _controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _ask(),
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: '예: ${widget.region.name} 지금 날씨 어때?',
                suffixIcon: IconButton(
                  onPressed: _asking ? null : _ask,
                  icon: const Icon(Icons.send),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final example in _examples)
                  ActionChip(
                    label: Text(example),
                    onPressed: () {
                      _controller.text = example;
                      _ask();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            if (_asking) const LinearProgressIndicator(),
            if (_answer.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(_answer, style: const TextStyle(fontSize: 16)),
                ),
              ),
            const SizedBox(height: 20),
            const Text(
              '함수 호출 기록 (AI 요청 → 앱 실행)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _logs.isEmpty ? '(아직 없음)' : _logs.join('\n'),
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
