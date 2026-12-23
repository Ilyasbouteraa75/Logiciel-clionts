import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'account.dart';
import 'extra.dart';
import 'geo.dart';
import 'images.dart';
import 'main.dart';
import 'nego.dart';
import 'price.dart';
import 'trucks.dart';

typedef Doc = QueryDocumentSnapshot<Map<String, dynamic>>;
void open(BuildContext c, Widget page) => Navigator.push(c, MaterialPageRoute(builder: (_) => page));
const states = {'open': ['open'], 'run': ['accepted', 'picked'], 'done': ['delivered']};
const soft = [BoxShadow(color: Color(0x1F0B3A9E), blurRadius: 14, offset: Offset(0, 4))];

Widget photo(dynamic bytes, String words, double height) => Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(22), boxShadow: soft),
      child: Stack(fit: StackFit.expand, children: [
        Image.memory(bytes, fit: BoxFit.cover),
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
            begin: AlignmentDirectional.centerStart, end: AlignmentDirectional.centerEnd,
            colors: [Color(0xE60B3A9E), Color(0x000B3A9E)]))),
        Align(alignment: AlignmentDirectional.centerStart, child: Padding(padding: const EdgeInsets.all(20),
            child: Text(words, style: const TextStyle(color: Colors.white, fontSize: 24, height: 1.4, fontWeight: FontWeight.w800)))),
      ]),
    );

Widget heading(String t) => Padding(padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
    child: Text(t, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)));

class HomeBody extends StatelessWidget {
  final String uid;
  final Map<String, dynamic> me;
  final List<Doc> docs;
  final List<Map<String, dynamic>> mine;
  const HomeBody(this.uid, this.me, this.docs, this.mine, {super.key});

  Widget big(BuildContext c, IconData icon, String title, String sub, Color color, Widget page) => Expanded(
        child: Material(
          color: color,
          elevation: 4,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => open(c, page),
            child: Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Column(children: [
              Icon(icon, color: Colors.white, size: 32),
              Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 11)),
            ])),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final sh = me['role'] == 'shipper';
    int count(String k) => mine.where((r) => states[k]!.contains(r['status'])).length;
    Widget stat(String k, int n, String label) => Expanded(child: GestureDetector(
          onTap: () => open(context, !sh && k == 'open' ? Mine(uid, me, only: 'open', title: 'الطلبات المتاحة', market: true) : Mine(uid, me, only: k)),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: soft),
            child: Column(children: [
              Text('$n', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF1550C8))),
              Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF5A6B8C))),
            ]),
          ),
        ));
    final tiles = <(IconData, String, Widget)>[
      (Icons.sell_outlined, 'أسعار الشحنات', const Prices()),
      (Icons.location_on_outlined, 'تتبع شحنة', Mine(uid, me, only: 'run', title: 'تتبع شحنة')),
      (Icons.inventory_2_outlined, 'إدارة الشحنات', Mine(uid, me)),
      (Icons.settings_outlined, 'إعدادات', Account(uid, me)),
      (Icons.bar_chart, 'التقارير', Report(mine)),
      (Icons.description_outlined, 'كشف الحساب', Mine(uid, me, only: 'done', title: 'كشف الحساب', total: true)),
      (Icons.local_shipping_outlined, sh ? 'شاحنات متاحة' : 'شاحنتي المتاحة', Trucks(uid, me)),
      if (!sh) (Icons.local_offer_outlined, 'عروضي', MyOffers(uid, me)),
      (Icons.warning_amber_rounded, 'الطوارئ', Mine(uid, me, only: 'run', title: 'الطوارئ: اختر الرحلة')),
      (Icons.help_outline, 'الدعم', Support(uid, me)),
      (Icons.verified_user_outlined, 'التوثيق', Verify(uid, me)),
      if (support.contains(uid)) (Icons.fact_check_outlined, 'المراجعة', Review(uid)),
    ];
    return ListView(padding: const EdgeInsets.fromLTRB(14, 14, 14, 90), children: [
      photo(truckPhoto, 'نقل أذكى ..\nلأعمال أسهل', 170),
      const SizedBox(height: 12),
      Row(children: [
        sh
            ? big(context, Icons.add_box_outlined, 'شحنة جديدة', 'New Shipment', bar, NewRequest(uid, me))
            : big(context, Icons.search, 'الطلبات المتاحة', 'Open requests', bar, Mine(uid, me, title: 'الطلبات المتاحة', market: true)),
        const SizedBox(width: 12),
        big(context, Icons.local_shipping_outlined, sh ? 'طلباتي' : 'رحلاتي', sh ? 'My requests' : 'My trips',
            const Color(0xFF2A8CF5), Mine(uid, me)),
      ]),
      const SizedBox(height: 14),
      Row(children: [
        stat('open', sh ? count('open') : docs.length, sh ? 'بانتظار العروض' : 'طلبات متاحة'),
        stat('run', count('run'), 'رحلات جارية'),
        stat('done', count('done'), 'تم تسليمها'),
      ]),
      heading('خدمات التطبيق'),
      GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (final (icon, title, page) in tiles)
            Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), boxShadow: soft),
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => open(context, page),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(icon, size: 28, color: title == 'الطوارئ' ? Colors.red : bar),
                    const SizedBox(height: 4),
                    Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: bar)),
                  ]),
                ),
              ),
            ),
        ],
      ),
      heading(sh ? 'آخر طلباتك' : 'أحدث الطلبات'),
      for (final d in docs.take(3))
        GestureDetector(onTap: () => open(context, Detail(d.id, uid, me)), child: RequestCard(d.data())),
      const SizedBox(height: 8),
      photo(handPhoto, 'معا نحو\nشراكة ناجحة', 130),
    ]);
  }
}

class Mine extends StatelessWidget {
  final String uid;
  final Map<String, dynamic> me;
  final String? only, title;
  final bool total, market;
  const Mine(this.uid, this.me, {this.only, this.title, this.total = false, this.market = false, super.key});
  @override
  Widget build(BuildContext context) {
    final all = FirebaseFirestore.instance.collection('requests');
    final query = market
        ? all.where('status', isEqualTo: 'open')
        : all.where(me['role'] == 'shipper' ? 'shipperId' : 'carrierId', isEqualTo: uid);
    return Scaffold(
      appBar: head(title ?? (me['role'] == 'shipper' ? 'طلباتي' : 'رحلاتي')),
      body: StreamBuilder(
        stream: query.snapshots(),
        builder: (context, s) {
          final docs = [
            for (final d in s.data?.docs ?? <Doc>[])
              if (only == null || states[only]!.contains(d.data()['status'])) d
          ];
          if (docs.isEmpty) return const Center(child: Text('لا توجد طلبات'));
          final sum = docs.fold<num>(0, (a, d) => a + ((d.data()['price'] as num?) ?? 0));
          return ListView(padding: const EdgeInsets.all(12), children: [
            if (total) Card(child: ListTile(title: Text('المجموع: $sum دج'))),
            for (final d in docs)
              GestureDetector(onTap: () => open(context, Detail(d.id, uid, me)), child: RequestCard(d.data())),
          ]);
        },
      ),
    );
  }
}

class Report extends StatelessWidget {
  final List<Map<String, dynamic>> mine;
  const Report(this.mine, {super.key});
  @override
  Widget build(BuildContext context) {
    final done = mine.where((r) => r['status'] == 'delivered');
    final sum = done.fold<num>(0, (a, r) => a + ((r['price'] as num?) ?? 0));
    return Scaffold(
      appBar: head('التقارير'),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        for (final (label, value) in [('كل الطلبات', '${mine.length}'), ('تم تسليمها', '${done.length}'), ('مجموع المبالغ', '$sum دج')])
          Card(child: ListTile(title: Text(label), trailing: Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)))),
      ]),
    );
  }
}

class Prices extends StatefulWidget {
  const Prices({super.key});
  @override
  State<Prices> createState() => _PricesState();
}

class _PricesState extends State<Prices> {
  String from = 'المسيلة', to = 'الجزائر';
  double weight = 1;

  Widget drop(String v, void Function(String) set) => DropdownButton<String>(
        isExpanded: true,
        value: v,
        items: [for (final w in geo.keys) DropdownMenuItem(value: w, child: Text(w))],
        onChanged: (x) => setState(() => set(x!)),
      );

  @override
  Widget build(BuildContext context) {
    final price = estimate(from, to, weight, types.first);
    return Scaffold(
      appBar: head('أسعار الشحنات'),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        drop(from, (x) => from = x),
        drop(to, (x) => to = x),
        TextField(keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الوزن (طن)'),
            onChanged: (v) => setState(() => weight = double.tryParse(v) ?? 0)),
        const SizedBox(height: 16),
        if (price != null) Card(child: ListTile(title: Text('السعر التقديري ≈ $price دج'), subtitle: const Text('السعر النهائي بالاتفاق'))),
      ]),
    );
  }
}
