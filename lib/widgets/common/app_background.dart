import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../theme/app_colors.dart';

/// Sfondo dell'app: colore `surface` con il pattern SVG ripetuto
/// che scorre in verticale all'infinito.
///
/// Ogni pagina ha il proprio sfondo (opaco, così le transizioni non mostrano
/// la pagina sotto), ma tutti leggono lo stesso orologio: il pattern resta
/// allineato cambiando pagina e non riparte da capo.
class AppBackground extends StatefulWidget {
  static const String patternAsset = 'assets/images/background_pattern.svg';

  /// Lato della piastrella in pixel logici: il pattern SVG è 60×60, qui ingrandito 2×
  /// (meno elementi sullo schermo, più grandi).
  static const double tileSize = 120;

  /// Velocità di scorrimento in pixel logici al secondo (verso il basso).
  static const double speed = 20;

  /// Opacità del pattern sopra il colore di sfondo.
  static const double patternOpacity = 0.3;

  final Widget child;

  const AppBackground({required this.child, super.key});

  @override
  State<AppBackground> createState() => _AppBackgroundState();
}

class _AppBackgroundState extends State<AppBackground> with SingleTickerProviderStateMixin {
  /// Orologio condiviso da tutte le istanze: stessa fase del pattern su ogni pagina.
  static final Stopwatch _clock = Stopwatch()..start();

  /// Piastrella rasterizzata una sola volta per densità dello schermo.
  static final Map<double, Future<ui.Image>> _tiles = {};

  late final Ticker _ticker;
  final ValueNotifier<double> _offset = ValueNotifier(0);
  ui.Image? _tile;
  double? _tileRatio;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) => _offset.value = _currentOffset());
    _offset.value = _currentOffset();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final double ratio = MediaQuery.devicePixelRatioOf(context);
    if (ratio != _tileRatio) {
      _tileRatio = ratio;
      _tiles.putIfAbsent(ratio, () => _rasterizeTile(ratio)).then((image) {
        if (mounted) setState(() => _tile = image);
      });
    }

    // Con "riduci animazioni" attivo il pattern resta fermo.
    final bool animate = !MediaQuery.disableAnimationsOf(context);
    if (animate && !_ticker.isActive) {
      _ticker.start();
    } else if (!animate && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _offset.dispose();
    super.dispose();
  }

  double _currentOffset() {
    final double seconds = _clock.elapsedMicroseconds / Duration.microsecondsPerSecond;
    return (seconds * AppBackground.speed) % AppBackground.tileSize;
  }

  /// Disegna l'SVG in un'immagine alla risoluzione reale dello schermo,
  /// con l'opacità già applicata: ogni frame è solo uno shader ripetuto.
  static Future<ui.Image> _rasterizeTile(double ratio) async {
    final PictureInfo info = await vg.loadPicture(const SvgAssetLoader(AppBackground.patternAsset), null);
    final int pixels = (AppBackground.tileSize * ratio).ceil();
    final double scale = pixels / info.size.width;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(scale);
    canvas.saveLayer(
      Offset.zero & info.size,
      Paint()..color = Color.fromRGBO(0, 0, 0, AppBackground.patternOpacity),
    );
    canvas.drawPicture(info.picture);
    canvas.restore();
    info.picture.dispose();
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = await picture.toImage(pixels, pixels);
    picture.dispose();
    return image;
  }

  @override
  Widget build(BuildContext context) {
    final ui.Image? tile = _tile;
    return ColoredBox(
      color: AppColors.surface,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (tile != null)
            RepaintBoundary(
              child: CustomPaint(painter: _PatternPainter(tile: tile, offset: _offset)),
            ),
          // Leggero alone blu dall'alto per dare profondità.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -1.2),
                radius: 1.3,
                colors: [Color(0x26425DD4), Color(0x00425DD4)],
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  final ui.Image tile;
  final ValueNotifier<double> offset;

  _PatternPainter({required this.tile, required this.offset}) : super(repaint: offset);

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = AppBackground.tileSize / tile.width;
    final matrix = Matrix4.diagonal3Values(scale, scale, 1)..setTranslationRaw(0, offset.value, 0);
    final paint = Paint()
      ..shader = ImageShader(tile, TileMode.repeated, TileMode.repeated, matrix.storage)
      ..filterQuality = FilterQuality.low; // Bilineare: scorrimento morbido anche tra un pixel e l'altro
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(_PatternPainter oldDelegate) => oldDelegate.tile != tile;
}
