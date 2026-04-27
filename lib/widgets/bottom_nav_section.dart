import 'package:flutter/material.dart';

class BottomNavSection extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavSection({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const List<IconData> _icons = [
    Icons.home_rounded,
    Icons.place_rounded,
    Icons.bookmark_rounded,
    Icons.forum_rounded,
    Icons.person_rounded,
  ];

  static const List<String> _labels = [
    'Beranda',
    'Jelajah',
    'Simpan',
    'Konsultasi',
    'Profil',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFCE8CF), Color(0xFFFFF5E8)],
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFD8B88A)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_icons.length, (index) {
          final selected = currentIndex == index;
          return InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => onTap(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 230),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(
                horizontal: selected ? 12 : 8,
                vertical: selected ? 8 : 6,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: selected
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFAF6220), Color(0xFFD58A3A)],
                      )
                    : null,
                color: selected ? null : Colors.white.withValues(alpha:0.65),
                border: Border.all(
                  color: selected ? Colors.transparent : const Color(0xFFE4C9A4),
                ),
                boxShadow: selected
                    ? const [
                        BoxShadow(
                          color: Color(0x459F5A1C),
                          blurRadius: 14,
                          offset: Offset(0, 6),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _icons[index],
                    size: 21,
                    color: selected ? Colors.white : const Color(0xFF694E38),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    child: selected
                        ? Padding(
                            padding: const EdgeInsets.only(left: 7),
                            child: Text(
                              _labels[index],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.4,
                                fontWeight: FontWeight.w800,
                                shadows: [
                                  Shadow(
                                    color: Color(0x70000000),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
