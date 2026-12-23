import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'geo.dart';

const agent = {'User-Agent': 'NaqelCargo/1.0 (dz.naqel)', 'Accept-Language': 'ar'};
LatLng pt(dynamic a) => LatLng((a[0] as num).toDouble(), (a[1] as num).toDouble());

Future<dynamic> getJson(Uri u) async {
  try {
    final r = await http.get(u, headers: agent).timeout(const Duration(seconds: 8));
    if (r.statusCode == 200) return jsonDecode(utf8.decode(r.bodyBytes));
  } catch (_) {}
  return null;
}

String norm(String s) => s
    .replaceAll(RegExp('[أإآ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي')
    .replaceAll(RegExp(r'^(ولايه|بلديه|دايره) '), '')
    .trim();

/// (wilaya, commune) of a point, as far as the names match the app's list.
Future<(String?, String?)> placeAt(LatLng p) async {
  final j = await getJson(Uri.https('nominatim.openstreetmap.org', '/reverse',
      {'format': 'jsonv2', 'zoom': '13', 'lat': '${p.latitude}', 'lon': '${p.longitude}'}));
  final a = j?['address'] as Map?;
  if (a == null) return (null, null);
  final state = norm('${a['state'] ?? ''}');
  final keys = geo.keys.toList()..sort((x, y) => (norm(y) == state ? 1 : 0) - (norm(x) == state ? 1 : 0));
  for (final k in ['municipality', 'city', 'town', 'village', 'suburb', 'county']) {
    if (a[k] == null) continue;
    for (final w in keys) {
      for (final c in geo[w]!) {
        if (norm(c) == norm('${a[k]}')) return (w, c);
      }
    }
  }
  return (keys.where((w) => norm(w) == state).firstOrNull, null);
}

Future<LatLng?> findPlace(String? commune, String wilaya) async {
  final j = await getJson(Uri.https('nominatim.openstreetmap.org', '/search',
      {'format': 'jsonv2', 'limit': '1', 'countrycodes': 'dz', 'q': '${commune ?? wilaya}، $wilaya'}));
  if (j is! List || j.isEmpty) return null;
  return LatLng(double.parse(j[0]['lat']), double.parse(j[0]['lon']));
}

class RouteMap extends StatefulWidget {
  final DocumentReference<Map<String, dynamic>> ref;
  final dynamic loc;
  const RouteMap(this.ref, this.loc, {super.key});
  @override
  State<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends State<RouteMap> {
  LatLng? from, to;
  List<LatLng> line = [];
  String info = '';

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final d = (await widget.ref.collection('private').doc('info').get()).data();
      if (d == null || !mounted) return;
      from = pt(d['fromPt']);
      to = pt(d['toPt']);
      final l = widget.loc;
      final start = l == null ? from! : LatLng((l['lat'] as num).toDouble(), (l['lng'] as num).toDouble());
      final j = await getJson(Uri.parse('https://router.project-osrm.org/route/v1/driving/'
          '${start.longitude},${start.latitude};${to!.longitude},${to!.latitude}?overview=simplified&geometries=geojson'));
      if (j != null) {
        final r = j['routes'][0];
        line = [for (final c in r['geometry']['coordinates']) LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble())];
        final min = ((r['duration'] as num) / 60).round();
        info = 'الطريق المتبقي ≈ ${((r['distance'] as num) / 1000).round()} كم · ${min ~/ 60} س ${min % 60} د';
      }
      if (mounted) setState(() {});
    } on FirebaseException catch (_) {}
  }

  Marker mark(LatLng p, IconData i, Color c) => Marker(point: p, width: 44, height: 44, child: Icon(i, color: c, size: 38));

  @override
  Widget build(BuildContext context) {
    if (from == null) return const SizedBox();
    final l = widget.loc;
    final truck = l == null ? null : LatLng((l['lat'] as num).toDouble(), (l['lng'] as num).toDouble());
    return Column(children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: 320,
          child: FlutterMap(
            options: MapOptions(initialCameraFit: CameraFit.coordinates(
                coordinates: [from!, to!, ?truck], padding: const EdgeInsets.all(40), maxZoom: 14)),
            children: [
              TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'dz.naqel.naqel_cargo'),
              PolylineLayer(polylines: [if (line.isNotEmpty) Polyline(points: line, color: const Color(0xFF1550C8), strokeWidth: 5)]),
              MarkerLayer(markers: [
                mark(from!, Icons.radio_button_checked, Colors.green),
                mark(to!, Icons.location_on, Colors.red),
                if (truck != null) mark(truck, Icons.local_shipping, const Color(0xFF0B3A9E)),
              ]),
              const SimpleAttributionWidget(source: Text('OpenStreetMap')),
            ],
          ),
        ),
      ),
      if (info.isNotEmpty) Padding(padding: const EdgeInsets.all(8), child: Text(info, style: const TextStyle(fontWeight: FontWeight.w800))),
    ]);
  }
}
