import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'extra.dart';
import 'main.dart';

typedef Ref = DocumentReference<Map<String, dynamic>>;
int now() => DateTime.now().millisecondsSinceEpoch;

Future<void> attempt(BuildContext c, Future<void> Function() job, String done) async {
  try {
    await job();
    if (c.mounted) say(c, done);
  } on FirebaseException catch (e) {
    if (c.mounted) say(c, 'تعذر: ${e.code}');
  }
}

class History extends StatelessWidget {
  final dynamic hist;
  final String carrier;
  const History(this.hist, this.carrier, {super.key});
  @override
  Widget build(BuildContext context) => Wrap(spacing: 6, children: [
        for (final h in (hist as List? ?? []))
          if (h['c'] == carrier) Chip(label: Text('${h['by']}: ${h['p']} دج')),
      ]);
}

Future<void> counterOffer(BuildContext context, Ref ref, String carrier, String myName) async {
  var input = '';
  final price = await showDialog<int>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('اقترح سعرا'),
      content: TextField(keyboardType: TextInputType.number, onChanged: (v) => input = v),
      actions: [FilledButton(onPressed: () => Navigator.pop(c, int.tryParse(input)), child: const Text('إرسال'))],
    ),
  );
  if (price == null || price <= 0 || !context.mounted) return;
  await attempt(context, () => ref.update({
        'counters.$carrier': {'price': price, 't': now()},
        'hist': FieldValue.arrayUnion([{'c': carrier, 'by': 'تاجر', 'p': price, 't': now()}]),
        'lastNeg': {'by': 'shipper', 'name': myName, 'txt': 'اقترح التاجر $price دج على عرضك', 't': now()},
      }), 'أرسل اقتراحك للناقل');
}

class CounterCard extends StatelessWidget {
  final Ref ref;
  final Map<String, dynamic> r;
  final String uid, name;
  const CounterCard(this.ref, this.r, this.uid, this.name, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = (r['counters'] as Map?)?[uid];
    return Column(children: [
      History(r['hist'], uid),
      if (c != null)
        Card(child: ListTile(
          title: Text('التاجر يقترح ${c['price']} دج'),
          subtitle: OverflowBar(children: [
            TextButton(
              onPressed: () => attempt(context, () async {
                final p = c['price'];
                await ref.collection('offers').doc(uid).set({'price': p}, SetOptions(merge: true));
                await ref.update({
                  'offerPrices.$uid': p, 'counters.$uid': null,
                  'hist': FieldValue.arrayUnion([{'c': uid, 'by': 'ناقل', 'p': p, 't': now()}]),
                  'lastOffer': {'name': name, 'price': p, 't': now()},
                  'lastNeg': {'by': 'carrier', 'name': name, 'txt': 'قبل الناقل اقتراحك: $p دج', 't': now()},
                });
              }, 'قبلت السعر'),
              child: const Text('قبول'),
            ),
            TextButton(
              onPressed: () => attempt(context, () => ref.update({
                    'counters.$uid': null,
                    'lastNeg': {'by': 'carrier', 'name': name, 'txt': 'رفض الناقل اقتراحك', 't': now()},
                  }), 'رفضت الاقتراح'),
              child: const Text('رفض'),
            ),
          ]),
        )),
    ]);
  }
}

class Rate extends StatelessWidget {
  final Ref ref;
  final dynamic rating;
  const Rate(this.ref, this.rating, {super.key});
  @override
  Widget build(BuildContext context) => Card(
        child: Column(children: [
          Padding(padding: const EdgeInsets.only(top: 10), child: Text(rating == null ? 'قيم الناقل' : 'تقييمك')),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 1; i <= 5; i++)
              IconButton(
                icon: Icon(i <= (rating as num? ?? 0) ? Icons.star_rounded : Icons.star_outline_rounded, color: Colors.amber, size: 34),
                onPressed: rating != null ? null : () => attempt(context, () => ref.update({'rating': i}), 'شكرا على تقييمك'),
              ),
          ]),
        ]),
      );
}

class Services extends StatelessWidget {
  final List<(IconData, String, Widget)> items;
  const Services(this.items, {super.key});
  static const tints = [Color(0xFF0B3A9E), Color(0xFF0F7A4A), Color(0xFFA35F00), Color(0xFF5A37C4)];
  @override
  Widget build(BuildContext context) => GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 0.8,
        children: [
          for (var i = 0; i < items.length; i++)
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => items[i].$3)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: tints[i % 4].withAlpha(30), borderRadius: BorderRadius.circular(18)),
                  child: Icon(items[i].$1, color: tints[i % 4]),
                ),
                const SizedBox(height: 6),
                Text(items[i].$2, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
              ]),
            ),
        ],
      );
}

class MyOffers extends StatelessWidget {
  final String uid;
  final Map<String, dynamic> me;
  const MyOffers(this.uid, this.me, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: head('عروضي'),
        body: StreamBuilder(
          stream: FirebaseFirestore.instance.collection('requests').where('offerers', arrayContains: uid).snapshots(),
          builder: (context, s) {
            final docs = s.data?.docs ?? [];
            if (docs.isEmpty) return const Center(child: Text('لا توجد عروض'));
            return ListView(padding: const EdgeInsets.all(12), children: [
              for (final d in docs)
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Detail(d.id, uid, me))),
                  child: RequestCard(d.data()),
                ),
            ]);
          },
        ),
      );
}
