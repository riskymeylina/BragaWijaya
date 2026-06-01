import 'package:flutter/material.dart';

class BottomNavSection extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavSection({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<BottomNavSection> createState() => _BottomNavSectionState();
}

class _BottomNavSectionState extends State<BottomNavSection> {
  double _fromIndex = 0;
  double _toIndex = 0;

  static const List<IconData> _icons = [
    Icons.home_rounded,
    Icons.explore_outlined,
    Icons.favorite_border_rounded,
    Icons.chat_bubble_outline_rounded,
    Icons.person_outline_rounded,
  ];

  static const List<String> _labels = [
    'Home',
    'Jelajah',
    'Suka',
    'Konsultasi',
    'Profile',
  ];

  @override
  void initState() {
    super.initState();
    _fromIndex = widget.currentIndex.toDouble();
    _toIndex = widget.currentIndex.toDouble();
  }

  @override
  void didUpdateWidget(covariant BottomNavSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _fromIndex = _toIndex;
      _toIndex = widget.currentIndex.toDouble();
    }
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: _fromIndex, end: _toIndex),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOutCubic,
      builder: (context, animatedIndex, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final itemWidth = width / _icons.length;
            final centerX = itemWidth * (animatedIndex + 0.5);

            const bubbleSize = 68.0;
            final bubbleLeft = centerX - bubbleSize / 2;

            return SizedBox(
              height: 70,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // 1. BACKGROUND NAVBAR PUTIH DENGAN CEKUNGAN (NOTCH)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    top: 0,
                    child: CustomPaint(
                      painter: _BottomNavBackgroundPainter(
                        notchCenterX: centerX,
                      ),
                    ),
                  ),

                  // 2. LINGKARAN AKTIF (BUBBLE) - WARNA PUTIH, IKON COKLAT
                  Positioned(
                    top: -5, // Mengambang sedikit ke atas sesuai gambar
                    left: bubbleLeft,
                    child: Container(
                      width: bubbleSize,
                      height: bubbleSize,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          _icons[widget.currentIndex],
                          size: 30,
                          color: const Color(0xFFA76624), // COKLAT
                        ),
                      ),
                    ),
                  ),

                  // 3. ITEM ICON & LABEL
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    top: 0,
                    child: Row(
                      children: List.generate(_icons.length, (index) {
                        final selected = widget.currentIndex == index;
                        return Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => widget.onTap(index),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Sembunyikan ikon asli jika sedang dipilih (karena sudah ada bubble)
                                Opacity(
                                  opacity: selected ? 0.0 : 1.0,
                                  child: Icon(
                                    _icons[index],
                                    size: 24,
                                    color: const Color(0xFF9E9E9E),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _labels[index],
                                  style: TextStyle(
                                    color: selected
                                        ? const Color(0xFFA76624)
                                        : const Color(0xFF9E9E9E),
                                    fontSize: 12,
                                    fontWeight: selected
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _BottomNavBackgroundPainter extends CustomPainter {
  final double notchCenterX;

  _BottomNavBackgroundPainter({required this.notchCenterX});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    const double cornerRadius = 0;
    const double notchRadius = 40.0; // Radius cekungan untuk mengikuti bubble

    final path = Path();

    path.moveTo(0, cornerRadius);
    path.quadraticBezierTo(0, 0, cornerRadius, 0);

    // Garis lurus sebelum cekungan
    path.lineTo(notchCenterX - notchRadius, 0);

    // CEKUNGAN KE DALAM (NOTCH)
    path.arcToPoint(
      Offset(notchCenterX + notchRadius, 0),
      radius: const Radius.circular(notchRadius),
      clockwise: false, // Menghadap ke bawah (cekung)
    );

    path.lineTo(size.width - cornerRadius, 0);
    path.quadraticBezierTo(size.width, 0, size.width, cornerRadius);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawShadow(path, Colors.black.withOpacity(0.1), 10.0, false);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BottomNavBackgroundPainter oldDelegate) =>
      oldDelegate.notchCenterX != notchCenterX;
}
