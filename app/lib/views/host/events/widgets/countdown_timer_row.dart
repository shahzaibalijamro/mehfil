import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CountdownTimerRow extends StatefulWidget {
  final String days;
  final String hours;
  final String minutes;
  final String seconds;
  final DateTime? targetDate;

  const CountdownTimerRow({
    super.key,
    this.days = '24',
    this.hours = '06',
    this.minutes = '41',
    this.seconds = '09',
    this.targetDate,
  });

  @override
  State<CountdownTimerRow> createState() => _CountdownTimerRowState();
}

class _CountdownTimerRowState extends State<CountdownTimerRow> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant CountdownTimerRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetDate != widget.targetDate) {
      _syncTimer();
    }
  }

  void _syncTimer() {
    _timer?.cancel();
    if (widget.targetDate == null) return;
    _updateRemaining();
    if (_remaining == Duration.zero) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        _updateRemaining();
        if (_remaining == Duration.zero) {
          _timer?.cancel();
        }
      }
    });
  }

  void _updateRemaining() {
    final target = widget.targetDate;
    if (target == null) return;
    final diff = target.difference(DateTime.now());
    setState(() {
      _remaining = diff.isNegative ? Duration.zero : diff;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String daysStr;
    final String hoursStr;
    final String minutesStr;
    final String secondsStr;

    if (widget.targetDate != null) {
      daysStr = _remaining.inDays.toString().padLeft(2, '0');
      hoursStr = (_remaining.inHours % 24).toString().padLeft(2, '0');
      minutesStr = (_remaining.inMinutes % 60).toString().padLeft(2, '0');
      secondsStr = (_remaining.inSeconds % 60).toString().padLeft(2, '0');
    } else {
      daysStr = widget.days;
      hoursStr = widget.hours;
      minutesStr = widget.minutes;
      secondsStr = widget.seconds;
    }

    return Row(
      children: [
        _buildTimerCard(value: daysStr, label: 'Days'),
        const SizedBox(width: 10),
        _buildTimerCard(value: hoursStr, label: 'Hours'),
        const SizedBox(width: 10),
        _buildTimerCard(value: minutesStr, label: 'Min'),
        const SizedBox(width: 10),
        _buildTimerCard(value: secondsStr, label: 'Sec'),
      ],
    );
  }

  Widget _buildTimerCard({required String value, required String label}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.08),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: Colors.white.withValues(alpha: 0.75),
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
