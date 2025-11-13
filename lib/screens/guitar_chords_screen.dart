import 'package:flutter/material.dart';
import 'package:firstproject/constants/app_colors.dart';

class GuitarChordsScreen extends StatefulWidget {
  const GuitarChordsScreen({super.key});

  @override
  State<GuitarChordsScreen> createState() => _GuitarChordsScreenState();
}

class _GuitarChordsScreenState extends State<GuitarChordsScreen> {
  final List<String> _categories = ['Basic', 'Major', 'Minor', '7th', 'Sus', 'Dim'];
  String _selected = 'Basic';

  late final Map<String, List<_Chord>> _chordsByCategory = {
    'Basic': [
      _Chord('C', ['x', '3', '2', '0', '1', '0']),
      _Chord('D', ['x', 'x', '0', '2', '3', '2']),
      _Chord('E', ['0', '2', '2', '1', '0', '0']),
      _Chord('F', ['1', '3', '3', '2', '1', '1']),
      _Chord('G', ['3', '2', '0', '0', '0', '3']),
      _Chord('A', ['x', '0', '2', '2', '2', '0']),
      _Chord('B', ['x', '2', '4', '4', '4', '2']),
    ],
    'Major': [
      _Chord('Cmaj', ['x', '3', '2', '0', '1', '0']),
      _Chord('Dmaj', ['x', 'x', '0', '2', '3', '2']),
      _Chord('Emaj', ['0', '2', '2', '1', '0', '0']),
      _Chord('Fmaj', ['1', '3', '3', '2', '1', '1']),
      _Chord('Gmaj', ['3', '2', '0', '0', '0', '3']),
      _Chord('Amaj', ['x', '0', '2', '2', '2', '0']),
      _Chord('Bmaj', ['x', '2', '4', '4', '4', '2']),
    ],
    'Minor': [
      _Chord('Cmin', ['x', '3', '5', '5', '4', '3']),
      _Chord('Dmin', ['x', 'x', '0', '2', '3', '1']),
      _Chord('Emin', ['0', '2', '2', '0', '0', '0']),
      _Chord('Fmin', ['1', '3', '3', '1', '1', '1']),
      _Chord('Gmin', ['3', '5', '5', '3', '3', '3']),
      _Chord('Amin', ['x', '0', '2', '2', '1', '0']),
      _Chord('Bmin', ['x', '2', '4', '4', '3', '2']),
    ],
    '7th': [
      _Chord('C7', ['x', '3', '2', '3', '1', '0']),
      _Chord('D7', ['x', 'x', '0', '2', '1', '2']),
      _Chord('E7', ['0', '2', '0', '1', '0', '0']),
      _Chord('F7', ['1', '3', '1', '2', '1', '1']),
      _Chord('G7', ['3', '2', '0', '0', '0', '1']),
      _Chord('A7', ['x', '0', '2', '0', '2', '0']),
      _Chord('B7', ['x', '2', '1', '2', '0', '2']),
    ],
    'Sus': [
      _Chord('Csus2', ['x', '3', '0', '0', '1', '3']),
      _Chord('Csus4', ['x', '3', '3', '0', '1', '1']),
      _Chord('Dsus2', ['x', 'x', '0', '2', '3', '0']),
      _Chord('Dsus4', ['x', 'x', '0', '2', '3', '3']),
      _Chord('Esus4', ['0', '2', '2', '2', '0', '0']),
      _Chord('Asus2', ['x', '0', '2', '2', '0', '0']),
      _Chord('Asus4', ['x', '0', '2', '2', '3', '0']),
    ],
    'Dim': [
      _Chord('Cdim', ['x', '3', '4', '5', '4', 'x']),
      _Chord('Ddim', ['x', '5', '6', '7', '6', 'x']),
      _Chord('Edim', ['x', '7', '8', '9', '8', 'x']),
      _Chord('Fdim', ['x', '8', '9', '10', '9', 'x']),
      _Chord('Gdim', ['x', '10', '11', '12', '11', 'x']),
      _Chord('Adim', ['x', '0', '1', '2', '1', 'x']),
      _Chord('Bdim', ['x', '2', '3', '4', '3', 'x']),
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Guitar Chords'),
        actions: [
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            color: AppColors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: _categories
                    .map((c) => _buildCategoryButton(c, isSelected: c == _selected))
                    .toList(),
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 900;
                final isTablet = constraints.maxWidth > 600 && constraints.maxWidth <= 900;
                final columns = isWide ? 4 : (isTablet ? 3 : 2);
                final chords = _chordsByCategory[_selected] ?? [];
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: GridView.builder(
                    key: ValueKey(_selected),
                    padding: const EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      childAspectRatio: 0.85,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                    ),
                    itemCount: chords.length,
                    itemBuilder: (context, index) {
                      final chord = chords[index];
                      return _ChordCard(
                        chord: chord,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Audio playback not available'),
                              duration: const Duration(milliseconds: 800),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryButton(String name, {bool isSelected = false}) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          setState(() {
            _selected = name;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryPurple : AppColors.backgroundGray,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            name,
            style: TextStyle(
              color: isSelected ? AppColors.white : AppColors.darkGray,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

class _Chord {
  final String name;
  final List<String>? positions;
  _Chord(this.name, this.positions);
}

class _ChordCard extends StatelessWidget {
  final _Chord chord;
  final VoidCallback? onTap;
  const _ChordCard({required this.chord, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              chord.name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: 16),
            _ChordDiagram(positions: chord.positions),
          ],
        ),
      ),
    );
  }
}

class _ChordDiagram extends StatelessWidget {
  final List<String>? positions;
  const _ChordDiagram({required this.positions});

  @override
  Widget build(BuildContext context) {
    if (positions == null || positions!.length != 6) {
      return Container(
        width: 120,
        height: 140,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.lightGray),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'Diagram unavailable',
          style: TextStyle(fontSize: 12, color: AppColors.mediumGray),
          textAlign: TextAlign.center,
        ),
      );
    }

    int minFret = 1000;
    for (final p in positions!) {
      final n = int.tryParse(p);
      if (n != null && n > 0) {
        if (n < minFret) minFret = n;
      }
    }
    if (minFret == 1000) minFret = 1;
    final baseFret = minFret > 1 ? minFret - 1 : 1;

    return SizedBox(
      width: 120,
      height: 140,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _DiagramPainter(baseFret: baseFret, fretCount: 5),
            ),
          ),
          ..._buildDots(baseFret: baseFret),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              width: 120,
              height: 24,
              child: Stack(children: _buildOpenMutedMarkers()),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDots({required int baseFret}) {
    final fretCount = 5;
    final stringCount = 6;
    final width = 120.0;
    final height = 140.0;
    final leftPadding = 16.0;
    final rightPadding = 16.0;
    final topPadding = 16.0;
    final bottomPadding = 32.0;
    final usableWidth = width - leftPadding - rightPadding;
    final usableHeight = height - topPadding - bottomPadding;
    final stringSpacing = usableWidth / (stringCount - 1);
    final fretSpacing = usableHeight / fretCount;

    return List.generate(stringCount, (s) {
      final p = positions![s];
      if (p == 'x' || p == '0') return const <Widget>[];
      final fret = int.tryParse(p);
      if (fret == null || fret <= 0) return const <Widget>[];
      final visibleIndex = fret - baseFret + 1;
      if (visibleIndex < 1 || visibleIndex > fretCount) return const <Widget>[];
      final dx = leftPadding + s * stringSpacing;
      final dy = topPadding + (visibleIndex - 0.5) * fretSpacing;
      return <Widget>[
        Positioned(
          left: dx - 8,
          top: dy - 8,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: AppColors.primaryPurple,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ];
    }).expand<Widget>((e) => e).toList();
  }

  List<Widget> _buildOpenMutedMarkers() {
    final stringCount = 6;
    final width = 120.0;
    final leftPadding = 16.0;
    final rightPadding = 16.0;
    final usableWidth = width - leftPadding - rightPadding;
    final stringSpacing = usableWidth / (stringCount - 1);

    return List.generate(stringCount, (s) {
      final p = positions![s];
      if (p != 'x' && p != '0') return const <Widget>[];
      final dx = leftPadding + s * stringSpacing;
      return <Widget>[
        Positioned(
          left: dx - 6,
          bottom: 6,
          child: Text(
            p == 'x' ? '×' : '○',
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ];
    }).expand<Widget>((e) => e).toList();
  }
}

class _DiagramPainter extends CustomPainter {
  final int baseFret;
  final int fretCount;
  _DiagramPainter({required this.baseFret, required this.fretCount});
  @override
  void paint(Canvas canvas, Size size) {
    final leftPadding = 16.0;
    final rightPadding = 16.0;
    final topPadding = 16.0;
    final bottomPadding = 32.0;
    final stringCount = 6;

    final usableWidth = size.width - leftPadding - rightPadding;
    final usableHeight = size.height - topPadding - bottomPadding;
    final stringSpacing = usableWidth / (stringCount - 1);
    final fretSpacing = usableHeight / fretCount;

    final linePaint = Paint()
      ..color = const Color(0xFFBDBDBD)
      ..strokeWidth = 2;

    for (int i = 0; i < stringCount; i++) {
      final dx = leftPadding + i * stringSpacing;
      canvas.drawLine(Offset(dx, topPadding), Offset(dx, topPadding + usableHeight), linePaint);
    }

    for (int f = 0; f <= fretCount; f++) {
      final dy = topPadding + f * fretSpacing;
      canvas.drawLine(Offset(leftPadding, dy), Offset(leftPadding + usableWidth, dy), linePaint);
    }

    if (baseFret == 1) {
      final nutPaint = Paint()
        ..color = const Color(0xFF8D8D8D)
        ..strokeWidth = 3;
      canvas.drawLine(Offset(leftPadding, topPadding), Offset(leftPadding + usableWidth, topPadding), nutPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
