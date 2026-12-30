// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';

class Region {
  const Region(this.code, this.name);

  final String code;
  final String name;
}

const regions = <Region>[
  Region('+86', 'China'),
  Region('+852', 'Hong Kong'),
  Region('+853', 'Macau'),
  Region('+886', 'Taiwan'),
  Region('+1', 'United States'),
  Region('+44', 'United Kingdom'),
  Region('+81', 'Japan'),
  Region('+82', 'South Korea'),
  Region('+65', 'Singapore'),
  Region('+60', 'Malaysia'),
  Region('+66', 'Thailand'),
  Region('+84', 'Vietnam'),
  Region('+62', 'Indonesia'),
  Region('+91', 'India'),
  Region('+61', 'Australia'),
  Region('+49', 'Germany'),
  Region('+33', 'France'),
];

class RegionSelectPage extends StatefulWidget {
  const RegionSelectPage({super.key});

  @override
  State<RegionSelectPage> createState() => _RegionSelectPageState();
}

class _RegionSelectPageState extends State<RegionSelectPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = regions
        .where(
          (region) =>
              region.name.toLowerCase().contains(_query.toLowerCase()) ||
              region.code.contains(_query),
        )
        .toList(growable: false);
    return Scaffold(
      appBar: AppBar(title: const Text('Region')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                hintText: 'Search region',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final region = filtered[index];
                return ListTile(
                  title: Text(region.name),
                  trailing: Text(region.code),
                  onTap: () => Navigator.of(context).pop(region),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
