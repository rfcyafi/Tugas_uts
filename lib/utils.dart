import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'dart:math';

// WARNA TEMA
const Color kPrimaryColor = Color(0xFF00897B); // Teal/Hijau Utama
const Color kGradientStart = Color(0xFF4DB6AC);
const Color kGradientEnd = Color(0xFF00695C);
const Color kBackgroundColor = Color(0xFFF5F5F5);

// FORMAT RUPIAH
String formatCurrency(num value) {
  return NumberFormat.decimalPattern('id').format(value);
}

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(oldValue, newValue) {
    String digits = newValue.text.replaceAll('.', '');
    if (digits.isEmpty) return newValue.copyWith(text: '');
    final number = int.parse(digits);
    final formatted = NumberFormat.decimalPattern('id').format(number);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

// PAINTER UNTUK GRAFIK (HIJAU vs MERAH)
class PieChartPainter extends CustomPainter {
  final double pemasukan;
  final double pengeluaran;

  PieChartPainter({required this.pemasukan, required this.pengeluaran});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2);
    final total = pemasukan + pengeluaran;

    final paint = Paint()..style = PaintingStyle.fill;

    if (total == 0) {
      paint.color = Colors.grey.shade300;
      canvas.drawCircle(center, radius, paint);
      return;
    }

    // Pemasukan (HIJAU)
    final sweepPemasukan = (pemasukan / total) * 2 * pi;
    paint.color = Colors.green.shade600;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      sweepPemasukan,
      true,
      paint,
    );

    // Pengeluaran (MERAH)
    final sweepPengeluaran = (pengeluaran / total) * 2 * pi;
    paint.color = Colors.red.shade600;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2 + sweepPemasukan,
      sweepPengeluaran,
      true,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
