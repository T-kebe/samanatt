import 'dart:math';
import 'package:flutter/material.dart';
import '../models/participation.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';

class RouletteTirageDialog extends StatefulWidget {
  final List<Participation> participants;

  const RouletteTirageDialog({super.key, required this.participants});

  @override
  State<RouletteTirageDialog> createState() => _RouletteTirageDialogState();
}

class _RouletteTirageDialogState extends State<RouletteTirageDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  final Random _random = Random();

  late List<Participation> _listeTiree;
  bool _tirageTermine = false;
  double _angleFinal = 0;

  @override
  void initState() {
    super.initState();
    _listeTiree = List<Participation>.from(widget.participants);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    // 6 tours complets + un angle aléatoire
    _angleFinal = (6 * 2 * pi) + (_random.nextDouble() * 2 * pi);

    _animation = Tween<double>(begin: 0, end: _angleFinal).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _calculerOrdreFinal();
        }
      });

    _controller.forward();
  }

  void _calculerOrdreFinal() {
    final int n = widget.participants.length;
    final double sweep = (2 * pi) / n;
    // La flèche pointe en haut (-pi / 2)
    double normalized = ((-pi / 2 - _angleFinal) % (2 * pi));
    if (normalized < 0) normalized += 2 * pi;
    final int gagnantIndex = (normalized / sweep).floor() % n;

    // Le gagnant de la roue passe en 1er, puis les autres sont tirés au sort
    final gagnant = widget.participants[gagnantIndex];
    final autres = List<Participation>.from(widget.participants)
      ..removeAt(gagnantIndex)
      ..shuffle(_random);

    final resultat = [gagnant, ...autres];
    for (int i = 0; i < resultat.length; i++) {
      resultat[i].ordrePassage = i + 1;
    }

    setState(() {
      _listeTiree = resultat;
      _tirageTermine = true;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusBanner),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingXL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _tirageTermine ? 'Résultat du tirage !' : 'La roue tourne...',
              style: const TextStyle(
                fontSize: AppSizes.fontTitle,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSizes.paddingL),

            // Flèche indicatrice en haut de la roue
            const Icon(
              Icons.arrow_drop_down_rounded,
              size: 40,
              color: AppColors.terreCuite,
            ),

            // Roue circulaire dessinée en Canvas
            SizedBox(
              width: 220,
              height: 220,
              child: AnimatedBuilder(
                animation: _animation,
                builder: (_, __) {
                  return Transform.rotate(
                    angle: _animation.value,
                    child: CustomPaint(
                      painter: _RouePainter(participants: widget.participants),
                    ),
                  );
                },
              ),
            ),

            if (_tirageTermine) ...[
              const SizedBox(height: AppSizes.paddingL),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 190),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _listeTiree.length,
                  itemBuilder: (_, index) {
                    final p = _listeTiree[index];
                    return ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 13,
                        backgroundColor: index == 0
                            ? AppColors.orSoleil
                            : AppColors.tealTeranga,
                        child: Text(
                          '${p.ordrePassage}',
                          style: TextStyle(
                            fontSize: AppSizes.fontCaption,
                            fontWeight: FontWeight.w800,
                            color: index == 0 ? AppColors.textDark : Colors.white,
                          ),
                        ),
                      ),
                      title: Text(
                        p.nomMembre,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      trailing: index == 0
                          ? const Text(
                              '1er tour',
                              style: TextStyle(
                                color: AppColors.orSoleil,
                                fontWeight: FontWeight.w800,
                                fontSize: AppSizes.fontCaption,
                              ),
                            )
                          : null,
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSizes.paddingM),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, _listeTiree),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.tealTeranga,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radiusM),
                    ),
                  ),
                  child: const Text(
                    'Valider cet ordre',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RouePainter extends CustomPainter {
  final List<Participation> participants;

  _RouePainter({required this.participants});

  final List<Color> _segmentColors = const [
    AppColors.tealTeranga,
    AppColors.orSoleil,
    AppColors.tealProfond,
    AppColors.terreCuite,
    Color(0xFF2B8A78),
    Color(0xFFD98A2B),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final int n = participants.length;
    final double sweepAngle = (2 * pi) / n;

    final paint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white
      ..strokeWidth = 2;

    for (int i = 0; i < n; i++) {
      final startAngle = i * sweepAngle;
      paint.color = _segmentColors[i % _segmentColors.length];
      canvas.drawArc(rect, startAngle, sweepAngle, true, paint);
      canvas.drawArc(rect, startAngle, sweepAngle, true, borderPaint);

      // Écriture du prénom dans chaque part
      final textAngle = startAngle + sweepAngle / 2;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(textAngle);

      final textPainter = TextPainter(
        text: TextSpan(
          text: participants[i].nomMembre.split(' ').first,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: radius * 0.65);

      textPainter.paint(canvas, Offset(radius * 0.28, -textPainter.height / 2));
      canvas.restore();
    }

    // Pastille centrale
    canvas.drawCircle(center, 16, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
