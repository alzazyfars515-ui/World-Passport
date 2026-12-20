import 'package:flutter/material.dart';
import '../models/country.dart';

Widget flagImage(Country c, {double width = 64, double height = 44}) {
  Widget fallback() => SizedBox(
    width: width,
    height: height,
    child: Center(
      child: Text(
        c.data['flag']?.toString() ?? c.code,
        style: const TextStyle(fontSize: 24),
      ),
    ),
  );
  if (c.flag.isEmpty) return fallback();
  return Image.network(
    c.flag,
    width: width,
    height: height,
    fit: BoxFit.contain,
    errorBuilder: (_, e, s) => fallback(),
  );
}
