import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_theme.dart';
import '../../widgets/aqua_hero_banner.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen>
    with SingleTickerProviderStateMixin {
  int score = 0;
  int questionIndex = 0;
  int? selectedAnswer;
  bool? lastAnswerCorrect;
  bool locked = false;
  late final List<_QuizQuestion> questions;
  late final AnimationController _celebrationController;
  Timer? _nextTimer;

  static const List<_QuizQuestion> questionBank = <_QuizQuestion>[
    _QuizQuestion(
      question: 'TDS phản ánh đại lượng nào trong nước?',
      answers: <String>[
        'Độ mặn của không khí',
        'Tổng chất rắn hòa tan',
        'Tốc độ gió',
      ],
      correct: 1,
      explanation: 'TDS là tổng lượng chất rắn hòa tan trong nước.',
    ),
    _QuizQuestion(
      question: 'Hành động nào giúp bảo vệ nguồn nước tốt nhất?',
      answers: <String>[
        'Đổ dầu ăn thừa xuống cống',
        'Thu gom và xử lý chất thải đúng nơi quy định',
        'Xả rác xuống kênh khi trời mưa',
      ],
      correct: 1,
      explanation:
          'Chất thải cần được thu gom, phân loại và xử lý đúng quy định.',
    ),
    _QuizQuestion(
      question: 'Khi phát hiện nước đổi màu và có mùi lạ, nên làm gì?',
      answers: <String>[
        'Tiếp tục sử dụng bình thường',
        'Ghi nhận hiện trường và báo cơ quan chức năng',
        'Đổ thêm hóa chất tẩy rửa',
      ],
      correct: 1,
      explanation:
          'Cần ghi nhận, tránh tiếp xúc và thông báo sớm cho đơn vị quản lý.',
    ),
    _QuizQuestion(
      question:
          'Luật Bảo vệ môi trường số 72/2020/QH14 có hiệu lực từ khi nào?',
      answers: <String>['01/01/2022', '01/01/2020', '01/07/2025'],
      correct: 0,
      explanation:
          'Luật Bảo vệ môi trường 2020 có hiệu lực từ ngày 01/01/2022.',
    ),
    _QuizQuestion(
      question: 'Nghị định 45/2022/NĐ-CP chủ yếu quy định nội dung nào?',
      answers: <String>[
        'Xử phạt vi phạm hành chính trong lĩnh vực bảo vệ môi trường',
        'Cấp giấy phép lái xe',
        'Quản lý trường học',
      ],
      correct: 0,
      explanation:
          'Nghị định 45/2022/NĐ-CP quy định xử phạt hành chính về môi trường.',
    ),
    _QuizQuestion(
      question: 'Việc phân loại rác tại nguồn mang lại lợi ích gì?',
      answers: <String>[
        'Làm tăng lượng rác phải chôn lấp',
        'Hỗ trợ tái chế và giảm ô nhiễm',
        'Không có tác dụng đáng kể',
      ],
      correct: 1,
      explanation:
          'Phân loại giúp thu hồi vật liệu và giảm lượng rác phải xử lý.',
    ),
    _QuizQuestion(
      question: 'Loại rác nào nên được đưa tới điểm thu gom chuyên biệt?',
      answers: <String>[
        'Pin và ắc quy đã qua sử dụng',
        'Lá cây sạch',
        'Vỏ rau củ',
      ],
      correct: 0,
      explanation:
          'Pin và ắc quy có thể chứa chất nguy hại, cần thu gom riêng.',
    ),
    _QuizQuestion(
      question: 'Cách tiết kiệm nước phù hợp trong gia đình là gì?',
      answers: <String>[
        'Để vòi chảy khi đánh răng',
        'Sửa ngay vòi bị rò và dùng nước vừa đủ',
        'Rửa sân bằng vòi mở liên tục',
      ],
      correct: 1,
      explanation: 'Khắc phục rò rỉ và sử dụng vừa đủ giúp giảm lãng phí nước.',
    ),
    _QuizQuestion(
      question: 'Rừng đầu nguồn có vai trò quan trọng nào?',
      answers: <String>[
        'Giữ nước, giảm xói mòn và bảo vệ lưu vực',
        'Làm nước chảy nhanh hơn',
        'Không liên quan đến nguồn nước',
      ],
      correct: 0,
      explanation: 'Rừng đầu nguồn giúp điều tiết nước và hạn chế xói mòn đất.',
    ),
    _QuizQuestion(
      question: 'Vì sao không nên đổ thuốc, hóa chất thừa xuống cống?',
      answers: <String>[
        'Có thể gây ô nhiễm nước và ảnh hưởng hệ sinh thái',
        'Vì làm cống sạch hơn',
        'Vì không có đường thoát',
      ],
      correct: 0,
      explanation:
          'Hóa chất có thể đi vào nguồn tiếp nhận và gây độc cho sinh vật.',
    ),
    _QuizQuestion(
      question: 'Khi tham gia dọn rác ven sông, việc nào cần ưu tiên?',
      answers: <String>[
        'Mang đồ bảo hộ và phân loại rác an toàn',
        'Nhặt vật sắc nhọn bằng tay không',
        'Đốt tất cả rác tại chỗ',
      ],
      correct: 0,
      explanation: 'An toàn cá nhân và phân loại đúng là yêu cầu quan trọng.',
    ),
    _QuizQuestion(
      question: 'Độ đục tăng cao thường cho thấy điều gì?',
      answers: <String>[
        'Nước có nhiều hạt lơ lửng hơn',
        'Nước luôn an toàn để uống',
        'Không có thay đổi nào',
      ],
      correct: 0,
      explanation:
          'Độ đục phản ánh mức độ hạt lơ lửng làm giảm độ trong của nước.',
    ),
    _QuizQuestion(
      question: 'Khi bơm chạy nhưng lưu lượng bằng 0, nên làm gì trước?',
      answers: <String>[
        'Dừng bơm và kiểm tra đường hút, đường ống',
        'Tăng điện áp ngay',
        'Để bơm chạy lâu hơn',
      ],
      correct: 0,
      explanation:
          'Cần dừng để tránh chạy khô và kiểm tra nguyên nhân mất lưu lượng.',
    ),
    _QuizQuestion(
      question: 'Giảm đồ nhựa dùng một lần giúp ích gì?',
      answers: <String>[
        'Giảm rác nhựa có nguy cơ đi vào sông và biển',
        'Làm tăng vi nhựa',
        'Không ảnh hưởng môi trường',
      ],
      correct: 0,
      explanation: 'Giảm nhựa dùng một lần giúp hạn chế rác và vi nhựa.',
    ),
    _QuizQuestion(
      question: 'Một phản ánh môi trường tốt nên có thông tin nào?',
      answers: <String>[
        'Vị trí, thời gian, mô tả và hình ảnh hiện trường',
        'Chỉ cần một câu không rõ vị trí',
        'Thông tin cá nhân của người khác',
      ],
      correct: 0,
      explanation: 'Thông tin rõ ràng giúp cơ quan quản lý xác minh nhanh hơn.',
    ),
    _QuizQuestion(
      question: 'Khi thấy cá chết bất thường hàng loạt, nên làm gì?',
      answers: <String>[
        'Thu gom làm thực phẩm',
        'Tránh tiếp xúc và thông báo cơ quan chức năng',
        'Khuấy nước để che hiện tượng',
      ],
      correct: 1,
      explanation:
          'Đây có thể là sự cố môi trường, cần báo ngay và tránh tiếp xúc.',
    ),
    _QuizQuestion(
      question: 'Tái sử dụng nước mưa phù hợp nhất cho hoạt động nào?',
      answers: <String>[
        'Uống trực tiếp không xử lý',
        'Tưới cây hoặc vệ sinh phù hợp',
        'Pha thuốc tùy ý',
      ],
      correct: 1,
      explanation:
          'Nước mưa có thể dùng cho mục đích không ăn uống khi được thu gom phù hợp.',
    ),
    _QuizQuestion(
      question: 'Hành vi nào có nguy cơ gây ô nhiễm nguồn nước?',
      answers: <String>[
        'Xả nước thải chưa xử lý ra sông',
        'Thu gom rác đúng nơi',
        'Trồng cây ven bờ',
      ],
      correct: 0,
      explanation:
          'Nước thải chưa xử lý có thể mang chất ô nhiễm vào nguồn tiếp nhận.',
    ),
    _QuizQuestion(
      question: 'Cộng đồng có thể tham gia bảo vệ môi trường bằng cách nào?',
      answers: <String>[
        'Phản ánh vi phạm và tham gia hoạt động xanh',
        'Bỏ qua mọi dấu hiệu ô nhiễm',
        'Đốt rác ngoài trời thường xuyên',
      ],
      correct: 0,
      explanation:
          'Sự tham gia và giám sát của cộng đồng giúp phát hiện sự cố sớm.',
    ),
    _QuizQuestion(
      question: 'Thông điệp nào phù hợp nhất với AquaSentinel_AI?',
      answers: <String>[
        'Bảo vệ nguồn nước là bảo vệ tương lai',
        'Nước là tài nguyên vô hạn',
        'Ô nhiễm nước không ảnh hưởng sức khỏe',
      ],
      correct: 0,
      explanation:
          'Nguồn nước sạch gắn trực tiếp với sức khỏe và phát triển bền vững.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    questions = List<_QuizQuestion>.from(questionBank)..shuffle();
    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void dispose() {
    _nextTimer?.cancel();
    _celebrationController.dispose();
    super.dispose();
  }

  void _answer(int index) {
    if (locked) return;
    final _QuizQuestion question = questions[questionIndex];
    final bool correct = index == question.correct;
    setState(() {
      selectedAnswer = index;
      lastAnswerCorrect = correct;
      locked = true;
      if (correct) score += 10;
    });
    if (correct) _celebrationController.forward(from: 0);
    _nextTimer = Timer(const Duration(milliseconds: 1900), () {
      if (!mounted) return;
      setState(() {
        questionIndex = (questionIndex + 1) % questions.length;
        if (questionIndex == 0) questions.shuffle();
        selectedAnswer = null;
        lastAnswerCorrect = null;
        locked = false;
      });
    });
  }

  Future<void> _open(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final _QuizQuestion question = questions[questionIndex];
    return Scaffold(
      appBar: AppBar(title: const Text('Tuyên truyền môi trường')),
      body: Stack(
        children: <Widget>[
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Color(0xFFF8FCFE),
                  Color(0xFFEDF9F8),
                  Color(0xFFEAF5FC),
                ],
              ),
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
              children: <Widget>[
                const AquaHeroBanner(
                  title: 'Thông điệp xanh hôm nay',
                  subtitle:
                      'Bảo vệ nguồn nước là bảo vệ sức khỏe, sinh kế và tương lai của cộng đồng.',
                  icon: Icons.campaign_rounded,
                  height: 190,
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const Icon(
                            Icons.extension_rounded,
                            color: AppColors.teal,
                          ),
                          const SizedBox(width: 9),
                          const Expanded(
                            child: Text(
                              'Mini Game môi trường',
                              style: TextStyle(
                                color: AppColors.text,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          Text(
                            '$score điểm',
                            style: const TextStyle(
                              color: AppColors.teal,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Câu ${questionIndex + 1}/${questions.length}',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 10.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        question.question,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...List<Widget>.generate(question.answers.length,
                          (int index) {
                        final bool isSelected = selectedAnswer == index;
                        final bool isCorrectAnswer = index == question.correct;
                        Color? background;
                        Color border = AppColors.border;
                        IconData? trailing;
                        if (locked && isCorrectAnswer) {
                          background =
                              AppColors.success.withValues(alpha: 0.10);
                          border = AppColors.success;
                          trailing = Icons.check_circle_rounded;
                        } else if (locked && isSelected && !isCorrectAnswer) {
                          background = AppColors.danger.withValues(alpha: 0.09);
                          border = AppColors.danger;
                          trailing = Icons.cancel_rounded;
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: Material(
                            color: background ?? Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            child: InkWell(
                              onTap: locked ? null : () => _answer(index),
                              borderRadius: BorderRadius.circular(18),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: border),
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        question.answers[index],
                                        style: const TextStyle(
                                          color: AppColors.text,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    if (trailing != null)
                                      Icon(trailing, color: border, size: 21),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      if (lastAnswerCorrect != null)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: double.infinity,
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: (lastAnswerCorrect!
                                    ? AppColors.success
                                    : AppColors.warning)
                                .withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(17),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                lastAnswerCorrect!
                                    ? 'Tuyệt vời! Bạn đã trả lời đúng.'
                                    : 'Chưa chính xác, nhưng bạn đang học thêm một điều hữu ích.',
                                style: TextStyle(
                                  color: lastAnswerCorrect!
                                      ? AppColors.success
                                      : AppColors.warning,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                question.explanation,
                                style: const TextStyle(
                                  color: AppColors.text,
                                  fontSize: 11,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Hình ảnh và thông điệp bảo vệ môi trường',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 11),
                const _EnvironmentalPoster(
                  type: _PosterType.river,
                  title: 'Giữ dòng sông xanh',
                  message:
                      'Không xả rác, dầu mỡ hay hóa chất xuống hệ thống thoát nước và sông hồ.',
                ),
                const _EnvironmentalPoster(
                  type: _PosterType.recycling,
                  title: 'Phân loại để tái chế',
                  message:
                      'Tách rác tái chế, rác thực phẩm và chất thải cần xử lý riêng ngay từ nguồn.',
                ),
                const _EnvironmentalPoster(
                  type: _PosterType.coast,
                  title: 'Giảm nhựa dùng một lần',
                  message:
                      'Mang bình nước, túi dùng nhiều lần và ưu tiên sản phẩm có thể tái sử dụng.',
                ),
                const SizedBox(height: 22),
                const Text(
                  'Nguồn thông tin môi trường',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 11),
                _NewsTile(
                  icon: Icons.gavel_rounded,
                  title: 'Luật Bảo vệ môi trường 2020',
                  subtitle: 'Văn bản chính thức số 72/2020/QH14.',
                  onTap: () => _open(
                    'https://vanban.chinhphu.vn/?docid=202613&pageid=27160',
                  ),
                ),
                _NewsTile(
                  icon: Icons.policy_rounded,
                  title: 'Nghị định 45/2022/NĐ-CP',
                  subtitle:
                      'Quy định xử phạt vi phạm hành chính về môi trường.',
                  onTap: () => _open(
                    'https://vanban.chinhphu.vn/?docid=206083&pageid=27160',
                  ),
                ),
                _NewsTile(
                  icon: Icons.water_rounded,
                  title: 'Tài nguyên nước và bảo vệ nguồn nước',
                  subtitle: 'Kiến thức quản lý và sử dụng nước bền vững.',
                  onTap: () => _open('https://dwrm.gov.vn/'),
                ),
              ],
            ),
          ),
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _celebrationController,
              builder: (_, __) => CustomPaint(
                size: MediaQuery.sizeOf(context),
                painter: _CelebrationPainter(
                  progress: _celebrationController.value,
                  visible: _celebrationController.isAnimating,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NewsTile extends StatelessWidget {
  const _NewsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: AppColors.teal.withValues(alpha: 0.11),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: AppColors.teal),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.text,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: AppColors.muted, fontSize: 10.5),
        ),
        trailing: const Icon(Icons.open_in_new_rounded, size: 20),
      ),
    );
  }
}

class _QuizQuestion {
  const _QuizQuestion({
    required this.question,
    required this.answers,
    required this.correct,
    required this.explanation,
  });

  final String question;
  final List<String> answers;
  final int correct;
  final String explanation;
}

enum _PosterType { river, recycling, coast }

class _EnvironmentalPoster extends StatelessWidget {
  const _EnvironmentalPoster({
    required this.type,
    required this.title,
    required this.message,
  });

  final _PosterType type;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.10),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Positioned.fill(child: CustomPaint(painter: _PosterPainter(type))),
          Positioned(
            left: 18,
            right: 18,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: const Color(0xFF032D4E).withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.82),
                      fontSize: 10.5,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PosterPainter extends CustomPainter {
  const _PosterPainter(this.type);

  final _PosterType type;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF5CD6F2),
            Color(0xFF3CCF9B),
            Color(0xFF146DA0),
          ],
        ).createShader(rect),
    );

    if (type == _PosterType.river) {
      canvas.drawCircle(
        Offset(size.width * 0.78, 38),
        24,
        Paint()..color = const Color(0xFFFFE990),
      );
      final Paint mountain = Paint()..color = const Color(0xFF1A8D76);
      final Path m1 = Path()
        ..moveTo(0, 105)
        ..lineTo(85, 28)
        ..lineTo(170, 108)
        ..close();
      final Path m2 = Path()
        ..moveTo(95, 105)
        ..lineTo(200, 40)
        ..lineTo(size.width, 112)
        ..close();
      canvas.drawPath(m1, mountain);
      canvas.drawPath(m2, Paint()..color = const Color(0xFF177B70));
      final Path river = Path()
        ..moveTo(size.width * 0.40, 75)
        ..quadraticBezierTo(size.width * 0.65, 105, size.width * 0.48, 180)
        ..lineTo(size.width * 0.75, 180)
        ..quadraticBezierTo(size.width * 0.86, 110, size.width * 0.58, 75)
        ..close();
      canvas.drawPath(river, Paint()..color = const Color(0xFF8BE8FF));
    } else if (type == _PosterType.recycling) {
      for (int i = 0; i < 8; i++) {
        canvas.drawCircle(
          Offset(24.0 + i * 52, 32 + (i % 3) * 18),
          28,
          Paint()..color = Colors.white.withValues(alpha: 0.10),
        );
      }
      final TextPainter painter = TextPainter(
        text: const TextSpan(
          text: '♻',
          style: TextStyle(
            color: Colors.white,
            fontSize: 100,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        Offset(size.width * 0.5 - painter.width / 2, 5),
      );
    } else {
      final Path sea = Path()..moveTo(0, 85);
      for (double x = 0; x <= size.width; x += 8) {
        sea.lineTo(x, 88 + math.sin(x / 28) * 8);
      }
      sea
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(sea, Paint()..color = const Color(0xFF0989B4));
      canvas.drawCircle(
        Offset(size.width * 0.78, 34),
        25,
        Paint()..color = const Color(0xFFFFE992),
      );
      for (int i = 0; i < 5; i++) {
        final double x = 40 + i * 70;
        canvas.drawLine(
          Offset(x, 100),
          Offset(x - 8, 55),
          Paint()
            ..color = const Color(0xFF166A58)
            ..strokeWidth = 6,
        );
        canvas.drawCircle(
          Offset(x - 12, 48),
          19,
          Paint()..color = const Color(0xFF4AD17E),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PosterPainter oldDelegate) => false;
}

class _CelebrationPainter extends CustomPainter {
  const _CelebrationPainter({required this.progress, required this.visible});

  final double progress;
  final bool visible;

  @override
  void paint(Canvas canvas, Size size) {
    if (!visible || progress <= 0) return;
    final math.Random random = math.Random(17);
    final List<Color> colors = <Color>[
      const Color(0xFFFFD54F),
      const Color(0xFF65F0C2),
      const Color(0xFF5CCBFF),
      const Color(0xFFFF7188),
      const Color(0xFFB494FF),
    ];
    for (int i = 0; i < 70; i++) {
      final double startX = random.nextDouble() * size.width;
      final double drift = (random.nextDouble() - 0.5) * 110;
      final double x = startX + drift * progress;
      final double y =
          -30 + progress * (size.height * 0.75) + random.nextDouble() * 160;
      final double rotation =
          progress * math.pi * (2 + random.nextDouble() * 5);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: 5 + random.nextDouble() * 6,
          height: 9 + random.nextDouble() * 8,
        ),
        Paint()
          ..color =
              colors[i % colors.length].withValues(alpha: 1 - progress * 0.25),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CelebrationPainter oldDelegate) => true;
}
