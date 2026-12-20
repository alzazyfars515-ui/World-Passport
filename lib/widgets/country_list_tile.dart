import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/country.dart';
import 'flag_image.dart';

class CountryListTile extends StatelessWidget {
  final Country country;
  final bool visited;
  const CountryListTile({super.key, required this.country, required this.visited});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: flagImage(country),
        title: Text(country.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${country.capital} | ${country.region}'),
        trailing: Icon(visited ? Icons.verified : Icons.chevron_right),
        onTap: () => context.push('/country/${country.code}', extra: country),
      ),
    );
  }
}
