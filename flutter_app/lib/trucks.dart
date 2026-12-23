import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'extra.dart';
import 'geo.dart';
import 'nego.dart';

class SosButton extends StatelessWidget {
  final Ref ref;
  final String uid, name;
  const SosButton(this.ref, this.uid, this.name, {super.key});

  Future<void> send(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('إرسال نداء طوارئ؟'),
        content: const Text('يصل إلى الطرف الآخر داخل التطبيق فقط. في الخطر اتصل بالحماية المدنية 14 أو النجدة 17.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('إرسال')),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    Position? g;
    try {
      g = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(timeLimit: Duration(seconds: 10)));
    } catch (_) {}
    if (!context.mounted) return;
    await attempt(context, () => ref.update({
          'sos': {'t': now(), 'lat': g?.latitude, 'lng': g?.longitude, 'by': name, 'uid': uid},
        }), 'أرسل النداء');
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
        onPressed: () => send(context),
        icon: const Icon(Icons.sos),
        label: const Text('طوارئ'),
      );
}

class Trucks extends StatefulWidget {
  final String uid;
  final Map<String, dynamic> me;
  const Trucks(this.uid, this.me, {super.key});
  @override
  State<Trucks> createState() => _TrucksState();
}

class _TrucksState extends State<Trucks> {
  final trucks = FirebaseFirestore.instance.collection('trucks');
  late final stream = trucks.snapshots();
  final capacity = TextEditingController();
  String from = 'المسيلة', to = 'الجزائر';

  Widget drop(String v, void Function(String) set) => Expanded(
        child: DropdownButton<String>(
          isExpanded: true,
          value: v,
          items: [for (final w in geo.keys) DropdownMenuItem(value: w, child: Text(w))],
          onChanged: (x) => setState(() => set(x!)),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: head('الشاحنات المتاحة'),
        body: ListView(padding: const EdgeInsets.all(12), children: [
          if (widget.me['role'] != 'shipper') ...[
            Row(children: [drop(from, (x) => from = x), const SizedBox(width: 8), drop(to, (x) => to = x)]),
            TextField(controller: capacity, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'السعة (طن)')),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () {
                final cap = double.tryParse(capacity.text);
                if (cap == null || cap <= 0 || from == to) return say(context, 'تحقق من المسار والسعة');
                attempt(context, () => trucks.add({
                      'carrierId': widget.uid, 'carrierName': widget.me['name'], 'truck': widget.me['truck'] ?? '',
                      'plan': widget.me['plan'] ?? 'free', 'from': from, 'to': to, 'cap': cap, 'when': '',
                      'back': false, 'note': '', 'active': true, 'createdAt': now(),
                    }), 'نشرت شاحنتك');
              },
              child: const Text('نشر توفر شاحنتي'),
            ),
          ],
          StreamBuilder(
            stream: stream,
            builder: (context, s) => Column(children: [
              for (final d in s.data?.docs ?? [])
                if (d.data()['active'] == true)
                  Card(child: ListTile(
                    leading: const Icon(Icons.local_shipping, color: bar),
                    title: Text('${d.data()['from']} ← ${d.data()['to']}'),
                    subtitle: Text('${d.data()['carrierName']} · ${d.data()['cap']} طن'),
                    trailing: d.data()['carrierId'] == widget.uid
                        ? IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => d.reference.delete())
                        : null,
                  )),
            ]),
          ),
        ]),
      );
}
