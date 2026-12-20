import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/country.dart';
import '../widgets/flag_image.dart';

class PassportStamp extends StatelessWidget {
  final Country? country;
  final String code;
  final int index;

  const PassportStamp({
    super.key,
    required this.country,
    required this.code,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    const colors = [
      Color(0xFFB94C4C),
      Color(0xFF4079BD),
      Color(0xFF38936C),
      Color(0xFFB18A36),
    ];

    final ink = colors[index % colors.length];
    final name = country?.name ?? code;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: country == null ? null : () => context.push('/country/$code'),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.rotate(
                angle: index.isEven ? -0.10 : 0.10,
                child: Container(
                  width: 104,
                  height: 104,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: ink, width: 3),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: ink),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'EXPLORED',
                          style: TextStyle(
                            color: ink,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (country != null)
                          flagImage(country!, width: 48, height: 30)
                        else
                          Icon(Icons.flag, color: ink, size: 30),
                        const SizedBox(height: 5),
                        Text(
                          code,
                          style: TextStyle(
                            color: ink,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
