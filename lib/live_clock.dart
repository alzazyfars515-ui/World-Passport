import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzdata;

class LiveClock extends StatefulWidget {
  final String city;
  final String zone;

  const LiveClock({super.key, required this.city, required this.zone});

  @override
  State<LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<LiveClock> {
  Timer? timer;
  DateTime? now;

  @override
  void initState() {
    super.initState();
    tzdata.initializeTimeZones();
    updateTime();

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(updateTime);
      }
    });
  }

  void updateTime() {
    try {
      now = tz.TZDateTime.now(tz.getLocation(widget.zone));
    } catch (_) {
      now = null;
    }
  }

  String two(int n) => n.toString().padLeft(2, '0');

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final time = now;

    if (time == null) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.access_time),
          title: Text('Local time unavailable'),
        ),
      );
    }

    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;

    final period = time.hour >= 12 ? 'PM' : 'AM';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold),
      ),
      child: Column(
        children: [
          const Text(
            'CURRENT LOCAL TIME',
            style: TextStyle(
              color: Color(0xFFD4AF37),
              letterSpacing: 2,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            widget.city,
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: 160,
            height: 160,
            child: CustomPaint(painter: ClockPainter(time)),
          ),
          const SizedBox(height: 15),
          Text(
            '${two(hour)}:${two(time.minute)}:${two(time.second)} $period',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(widget.zone, style: const TextStyle(color: Color(0xFFD4AF37))),
        ],
      ),
    );
  }
}

class ClockPainter extends CustomPainter {
  final DateTime time;
  ClockPainter(this.time);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final radius = size.width / 2 - 4;
    const gold = Color(0xFFD4AF37);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    for (int i = 0; i < 60; i++) {
      final angle = i * math.pi / 30;
      final outer = radius - 5;
      final inner = radius - (i % 5 == 0 ? 15 : 9);

      canvas.drawLine(
        center + Offset(math.sin(angle) * inner, -math.cos(angle) * inner),
        center + Offset(math.sin(angle) * outer, -math.cos(angle) * outer),
        Paint()
          ..color = gold
          ..strokeWidth = i % 5 == 0 ? 2 : 1,
      );
    }

    void hand(double angle, double length, double width, Color color) {
      canvas.drawLine(
        center,
        center + Offset(math.sin(angle) * length, -math.cos(angle) * length),
        Paint()
          ..color = color
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
    }

    hand(
      (time.hour % 12 + time.minute / 60) * math.pi / 6,
      radius * 0.48,
      5,
      Colors.white,
    );

    hand(
      (time.minute + time.second / 60) * math.pi / 30,
      radius * 0.70,
      3,
      Colors.white,
    );

    hand(time.second * math.pi / 30, radius * 0.80, 1.5, gold);

    canvas.drawCircle(center, 4, Paint()..color = gold);
  }

  @override
  bool shouldRepaint(covariant ClockPainter oldDelegate) =>
      oldDelegate.time != time;
}
