import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// SwipeConfirmCard — Custom Widget dengan Gesture Drag
/// Geser KANAN  → Konfirmasi / Selesaikan pesanan
/// Geser KIRI   → Batalkan pesanan
/// Syarat terpenuhi: Custom drawing (painter latar status) + Gesture (drag horizontal)
class SwipeConfirmCard extends StatefulWidget {
  final int orderId;
  final String customerName;
  final int totalHarga;
  final String status;
  final VoidCallback onConfirm;   // geser kanan
  final VoidCallback onCancel;    // geser kiri

  const SwipeConfirmCard({
    Key? key,
    required this.orderId,
    required this.customerName,
    required this.totalHarga,
    required this.status,
    required this.onConfirm,
    required this.onCancel,
  }) : super(key: key);

  @override
  State<SwipeConfirmCard> createState() => _SwipeConfirmCardState();
}

class _SwipeConfirmCardState extends State<SwipeConfirmCard>
    with SingleTickerProviderStateMixin {
  double _dragOffset = 0;
  late AnimationController _snapController;
  late Animation<double> _snapAnim;
  bool _animating = false;

  static const double _threshold = 100.0;

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails d) {
    if (_animating) return;
    setState(() => _dragOffset += d.delta.dx);
  }

  void _onDragEnd(DragEndDetails _) {
    if (_dragOffset > _threshold) {
      _triggerAction(confirm: true);
    } else if (_dragOffset < -_threshold) {
      _triggerAction(confirm: false);
    } else {
      _snapBack();
    }
  }

  void _triggerAction({required bool confirm}) {
    _animating = true;
    final endOffset = confirm ? 400.0 : -400.0;
    _snapAnim = Tween<double>(begin: _dragOffset, end: endOffset).animate(
      CurvedAnimation(parent: _snapController, curve: Curves.easeOut),
    );
    _snapController.forward(from: 0).then((_) {
      if (confirm) {
        widget.onConfirm();
      } else {
        widget.onCancel();
      }
      if (mounted) setState(() { _dragOffset = 0; _animating = false; });
      _snapController.reset();
    });
    _snapAnim.addListener(() {
      if (mounted) setState(() => _dragOffset = _snapAnim.value);
    });
  }

  void _snapBack() {
    _animating = true;
    _snapAnim = Tween<double>(begin: _dragOffset, end: 0).animate(
      CurvedAnimation(parent: _snapController, curve: Curves.elasticOut),
    );
    _snapController.forward(from: 0).then((_) {
      if (mounted) setState(() { _dragOffset = 0; _animating = false; });
      _snapController.reset();
    });
    _snapAnim.addListener(() {
      if (mounted) setState(() => _dragOffset = _snapAnim.value);
    });
  }

  Color get _bgColor {
    if (_dragOffset > 30) return Colors.green.shade400;
    if (_dragOffset < -30) return Colors.red.shade400;
    return Colors.grey.shade200;
  }

  @override
  Widget build(BuildContext context) {
    final formatRp = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final double progress = (_dragOffset / _threshold).clamp(-1.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: SizedBox(
        height: 90,
        child: Stack(
          children: [
            // ── Latar belakang hint arah ──
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: CustomPaint(
                  painter: _SwipeBgPainter(progress: progress),
                ),
              ),
            ),
            // ── Card utama yang bisa digeser ──
            Transform.translate(
              offset: Offset(_dragOffset, 0),
              child: GestureDetector(
                onHorizontalDragUpdate: _onDragUpdate,
                onHorizontalDragEnd: _onDragEnd,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      // Status badge (custom paint lingkaran)
                      CustomPaint(
                        size: const Size(48, 48),
                        painter: _StatusCirclePainter(status: widget.status),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: Center(
                            child: Icon(
                              widget.status == 'Selesai'
                                  ? Icons.check_circle_outline
                                  : widget.status == 'Dibatalkan'
                                      ? Icons.cancel_outlined
                                      : Icons.hourglass_top_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Info pesanan
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              widget.customerName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              formatRp.format(widget.totalHarga),
                              style: TextStyle(
                                color: Colors.green.shade600,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Status chip
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _statusColor(widget.status).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _statusColor(widget.status).withOpacity(0.4),
                          ),
                        ),
                        child: Text(
                          widget.status,
                          style: TextStyle(
                            color: _statusColor(widget.status),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // ── Petunjuk arah geser (muncul saat drag) ──
            if (_dragOffset.abs() > 10)
              Positioned(
                left: _dragOffset > 0 ? 12 : null,
                right: _dragOffset < 0 ? 12 : null,
                top: 0,
                bottom: 0,
                child: Center(
                  child: AnimatedOpacity(
                    opacity: (_dragOffset.abs() / _threshold).clamp(0.0, 1.0),
                    duration: const Duration(milliseconds: 100),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _dragOffset > 0 ? Icons.check_rounded : Icons.close_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                        Text(
                          _dragOffset > 0 ? 'Selesai' : 'Batal',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Selesai': return Colors.green;
      case 'Dibatalkan': return Colors.red;
      default: return const Color(0xFF03A9F4);
    }
  }
}

/// Painter latar belakang: gradasi hijau (kanan) / merah (kiri)
class _SwipeBgPainter extends CustomPainter {
  final double progress; // -1 s/d 1

  const _SwipeBgPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0) return;

    final isRight = progress > 0;
    final opacity = progress.abs();
    final color = isRight
        ? Colors.green.shade400.withOpacity(opacity)
        : Colors.red.shade400.withOpacity(opacity);

    final paint = Paint()..color = color;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(16),
    );
    canvas.drawRRect(rect, paint);
  }

  @override
  bool shouldRepaint(_SwipeBgPainter old) => old.progress != progress;
}

/// Painter lingkaran status di kiri card
class _StatusCirclePainter extends CustomPainter {
  final String status;
  const _StatusCirclePainter({required this.status});

  @override
  void paint(Canvas canvas, Size size) {
    Color color;
    switch (status) {
      case 'Selesai': color = Colors.green.shade400; break;
      case 'Dibatalkan': color = Colors.red.shade400; break;
      default: color = const Color(0xFF03A9F4);
    }

    final paint = Paint()..color = color;
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width / 2,
      paint,
    );
  }

  @override
  bool shouldRepaint(_StatusCirclePainter old) => old.status != status;
}
