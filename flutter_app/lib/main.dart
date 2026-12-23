import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'geo.dart';
import 'extra.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const blue = Color(0xFF0B3A9E);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: const FirebaseOptions(
      apiKey: 'AIzaSyCEr-6szgaWbN15nn4b4b4IQr9DAaP_v8g', appId: '1:827962990201:web:9b2164ad7dd1fe7660fea8',
      messagingSenderId: '827962990201', projectId: 'naqel-cargo'));
  runApp(MaterialApp(
    title: 'Naqel Cargo',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: blue),
    builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
    home: StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      builder: (c, s) {
        final u = s.data;
        return u != null && u.emailVerified ? Home(u.uid) : const Login();
      },
    ),
  ));
}

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final email = TextEditingController(), pass = TextEditingController();
  String msg = '';
  bool busy = false;

  Future<void> signIn() async {
    setState(() { busy = true; msg = ''; });
    try {
      final c = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email.text.trim(), password: pass.text);
      if (!c.user!.emailVerified) msg = 'أكد بريدك من الرسالة المرسلة إليك ثم أعد الدخول.';
    } on FirebaseAuthException catch (e) {
      msg = 'تعذر الدخول: ${e.code}';
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(24), children: [
          const Icon(Icons.local_shipping, size: 80, color: blue),
          const Text('Naqel Cargo', textAlign: TextAlign.center,
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: blue)),
          const SizedBox(height: 32),
          TextField(controller: email, keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: pass, obscureText: true, textDirection: TextDirection.ltr,
              decoration: const InputDecoration(labelText: 'كلمة السر', border: OutlineInputBorder())),
          const SizedBox(height: 16),
          FilledButton(onPressed: busy ? null : signIn,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
              child: busy ? const CircularProgressIndicator() : const Text('دخول')),
          if (msg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text(msg, textAlign: TextAlign.center)),
        ])),
      );
}

class Home extends StatefulWidget {
  final String uid;
  const Home(this.uid, {super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;
  late final user = FirebaseFirestore.instance.collection('users').doc(widget.uid).get();

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: user,
        builder: (context, snap) {
          if (snap.hasError) return const Scaffold(body: Center(child: Text('تعذر تحميل الحساب')));
          if (!snap.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
          final me = snap.data!.data() ?? {};
          final shipper = me['role'] == 'shipper';
          final requests = FirebaseFirestore.instance.collection('requests');
          final query = shipper
              ? requests.where('shipperId', isEqualTo: widget.uid)
              : tab == 0
                  ? requests.where('status', isEqualTo: 'open')
                  : requests.where('carrierId', isEqualTo: widget.uid);
          return Scaffold(
            appBar: AppBar(
              backgroundColor: blue,
              foregroundColor: Colors.white,
              title: Text('${me['name'] ?? ''} · ${shipper ? 'صاحب بضاعة' : 'ناقل'}'),
              actions: [
                for (final x in <(IconData, Widget)>[
                  (Icons.verified_user, Verify(widget.uid, me)),
                  (Icons.support_agent, Support(widget.uid, me)),
                  if (support.contains(widget.uid)) (Icons.fact_check, Review(widget.uid)),
                ])
                  IconButton(icon: Icon(x.$1), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => x.$2))),
                IconButton(icon: const Icon(Icons.logout), onPressed: () { Tracker.stop(); FirebaseAuth.instance.signOut(); })],
            ),
            body: StreamBuilder(
              key: ValueKey(tab),
              stream: query.snapshots(),
              builder: (context, s) {
                if (s.hasError) return const Center(child: Text('تعذر تحميل الطلبات'));
                if (!s.hasData) return const Center(child: CircularProgressIndicator());
                if (!shipper && tab == 1) {
                  Tracker.sync([for (final d in s.data!.docs) if (d.data()['status'] == 'picked') d.reference]);
                }
                final docs = s.data!.docs.toList()
                  ..sort((a, b) => ((b.data()['createdAt'] ?? 0) as num).compareTo((a.data()['createdAt'] ?? 0) as num));
                if (docs.isEmpty) return const Center(child: Text('لا توجد طلبات'));
                int count(List<String> k) => docs.where((d) => k.contains(d.data()['status'])).length;
                Widget stat(String label, int n) => Expanded(child: Card(color: Colors.white,
                    child: Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Column(children: [
                      Text('$n', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: blue)),
                      Text(label, style: const TextStyle(fontSize: 12)),
                    ]))));
                return ListView(padding: const EdgeInsets.all(12), children: [
                  Row(children: [
                    stat('مفتوحة', count(['open'])),
                    stat('جارية', count(['accepted', 'picked'])),
                    stat('مسلمة', count(['delivered'])),
                  ]),
                  const SizedBox(height: 8),
                  for (final d in docs)
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Detail(d.id, widget.uid, me))),
                      child: RequestCard(d.data()),
                    ),
                ]);
              },
            ),
            floatingActionButton: shipper
                ? FloatingActionButton.extended(icon: const Icon(Icons.add), label: const Text('شحنة جديدة'),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NewRequest(widget.uid, me))))
                : null,
            bottomNavigationBar: shipper
                ? null
                : NavigationBar(
                    selectedIndex: tab,
                    onDestinationSelected: (v) => setState(() => tab = v),
                    destinations: const [
                      NavigationDestination(icon: Icon(Icons.search), label: 'الطلبات المتاحة'),
                      NavigationDestination(icon: Icon(Icons.local_shipping), label: 'رحلاتي'),
                    ],
                  ),
          );
        },
      );
}

class RequestCard extends StatelessWidget {
  final Map<String, dynamic> r;
  const RequestCard(this.r, {super.key});
  static const status = {'open': 'مفتوح للعروض', 'accepted': 'تم قبول عرض', 'picked': 'في الطريق', 'delivered': 'تم التسليم'};

  static const colors = {'open': Colors.blue, 'accepted': Colors.orange, 'picked': Colors.deepPurple, 'delivered': Colors.green};

  String money(dynamic v) => '$v'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');

  @override
  Widget build(BuildContext context) {
    final color = colors[r['status']] ?? Colors.grey;
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('${r['from'] ?? ''} ← ${r['to'] ?? ''}',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
            if (r['price'] != null)
              Text('${money(r['price'])} دج', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: blue)),
          ]),
          Text('${r['fromPlace'] ?? ''} ← ${r['toPlace'] ?? ''}', style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: Text('${r['type'] ?? ''} · ${r['weight'] ?? ''} طن', style: const TextStyle(fontSize: 13))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(color: color.withAlpha(30), borderRadius: BorderRadius.circular(20)),
              child: Text(status[r['status']] ?? '', style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
            ),
          ]),
        ]),
      ),
    );
  }
}

class Detail extends StatefulWidget {
  final String id, uid;
  final Map<String, dynamic> me;
  const Detail(this.id, this.uid, this.me, {super.key});
  @override
  State<Detail> createState() => _DetailState();
}

class _DetailState extends State<Detail> {
  final price = TextEditingController(), text = TextEditingController();
  late final ref = FirebaseFirestore.instance.collection('requests').doc(widget.id);
  late final request = ref.snapshots();
  late final offers = ref.collection('offers').snapshots();
  late final messages = ref.collection('messages').orderBy('t').snapshots();
  bool busy = false, agreed = false;

  Future<void> startTrip() => run(() async {
        final from = (await ref.collection('private').doc('info').get()).data()?['fromPt'];
        if (from == null) throw FirebaseException(plugin: 'app', code: 'مكان السلعة غير محدد');
        var perm = await Geolocator.checkPermission();
        if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
        if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
          throw FirebaseException(plugin: 'app', code: 'فعّل صلاحية الموقع');
        }
        final g = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.best));
        if (g.accuracy > 100) throw FirebaseException(plugin: 'app', code: 'موقعك غير دقيق، أعد المحاولة في مكان مفتوح');
        final m = Geolocator.distanceBetween(g.latitude, g.longitude, (from[0] as num).toDouble(), (from[1] as num).toDouble());
        if (m > 1000) throw FirebaseException(plugin: 'app', code: 'اقترب من مكان السلعة إلى أقل من 1 كم');
        final pledge = ref.collection('pledge').doc(widget.uid);
        if (!(await pledge.get()).exists) {
          await pledge.set({'uid': widget.uid, 'name': widget.me['name'], 'v': 1, 't': DateTime.now().millisecondsSinceEpoch, 'img': ''});
        }
        await ref.update({'status': 'picked'});
        Tracker.sync([ref]);
      }, 'بدأت الرحلة');

  Future<void> run(Future<void> Function() job, String done) async {
    setState(() => busy = true);
    var result = done;
    try {
      await job();
    } on FirebaseException catch (e) {
      result = e.code == 'permission-denied' ? 'غير مسموح. تأكد من توثيق حسابك.' : e.code;
    }
    if (!mounted) return;
    setState(() => busy = false);
    if (result.isNotEmpty) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result)));
  }

  Future<void> sendOffer() async {
    final p = int.tryParse(price.text);
    if (p == null || p <= 0) return;
    final name = widget.me['name'];
    final now = DateTime.now().millisecondsSinceEpoch;
    await run(() async {
      await ref.collection('offers').doc(widget.uid).set({
        'carrierId': widget.uid, 'carrierName': name, 'carrierPhone': widget.me['phone'] ?? '',
        'price': p, 'truck': widget.me['truck'] ?? '', 'createdAt': now,
      }, SetOptions(merge: true));
      await ref.update({
        'offerers': FieldValue.arrayUnion([widget.uid]),
        'offerPrices.${widget.uid}': p,
        'lastOffer': {'name': name, 'price': p, 't': now},
      });
    }, 'تم إرسال العرض');
  }

  Future<void> accept(Map<String, dynamic> o) => run(() => ref.update({
        'status': 'accepted', 'carrierId': o['carrierId'], 'carrierName': o['carrierName'],
        'price': o['price'], 'carrierTruck': o['truck'] ?? '', 'carrierRating': o['rating'] ?? 0,
      }), 'تم قبول العرض');

  Future<void> send() async {
    final m = text.text.trim();
    if (m.isEmpty) return;
    text.clear();
    final t = DateTime.now().millisecondsSinceEpoch;
    await run(() async {
      await ref.collection('messages').add({'from': widget.uid, 'name': widget.me['name'], 'text': m, 'img': '', 't': t});
      await ref.update({'lastMsg': {'from': widget.uid, 't': t}});
    }, '');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('تفاصيل الطلب'), backgroundColor: blue, foregroundColor: Colors.white),
        body: StreamBuilder(
          stream: request,
          builder: (context, snap) {
            final r = snap.data?.data();
            if (snap.hasError) return const Center(child: Text('تعذر تحميل الطلب'));
            if (r == null) return const Center(child: CircularProgressIndicator());
            final shipper = widget.me['role'] == 'shipper';
            final open = r['status'] == 'open';
            final part = r['shipperId'] == widget.uid || r['carrierId'] == widget.uid;
            return ListView(padding: const EdgeInsets.all(12), children: [
              RequestCard(r),
              if (open && !shipper) ...[
                TextField(controller: price, keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'سعرك (دج)', border: OutlineInputBorder())),
                const SizedBox(height: 8),
                FilledButton(onPressed: busy ? null : sendOffer, child: const Text('إرسال العرض')),
              ],
              if (open && shipper)
                StreamBuilder(
                  stream: offers,
                  builder: (context, s) {
                    final list = s.data?.docs ?? [];
                    if (list.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text('لا توجد عروض بعد'));
                    return Column(children: [
                      for (final d in list)
                        Card(child: ListTile(
                          title: Text('${d.data()['carrierName']} · ${d.data()['price']} دج'),
                          subtitle: SelectableText('${d.data()['carrierPhone'] ?? ''}'),
                          trailing: FilledButton(onPressed: busy ? null : () => accept(d.data()), child: const Text('قبول')),
                        )),
                    ]);
                  },
                ),
              if (r['carrierId'] == widget.uid && r['status'] == 'accepted') ...[
                const Card(child: Padding(padding: EdgeInsets.all(12), child: Text(
                    'أتعهد بالمحافظة على البضاعة وتسليمها للمستلم المحدد، وأتحمل المسؤولية القانونية عن فقدانها أو تلفها نتيجة فعلي أو إهمالي، وأعوض صاحبها وفق القيمة المصرح بها والقانون، وأبلغ صاحبها وإدارة التطبيق بأي حادث، وأقر بأنني عاينتها عند الاستلام.'))),
                CheckboxListTile(value: agreed, onChanged: (v) => setState(() => agreed = v!), title: const Text('أوافق على التعهد')),
                FilledButton(onPressed: busy || !agreed ? null : startTrip, child: const Text('بدأت الرحلة')),
              ],
              if (r['status'] == 'picked' && r['loc'] != null)
                SizedBox(height: 260, child: Pin(LatLng((r['loc']['lat'] as num).toDouble(), (r['loc']['lng'] as num).toDouble()))),
              if (r['carrierId'] == widget.uid && r['status'] == 'picked')
                FilledButton(onPressed: busy ? null : () => run(() async {
                  await ref.update({'status': 'delivered'});
                  Tracker.stop();
                }, 'تم التسليم'), child: const Text('تم التسليم')),
              if (!open && part) ...[
                const Padding(padding: EdgeInsets.all(8), child: Text('المحادثة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
                StreamBuilder(
                  stream: messages,
                  builder: (context, s) => Column(children: [
                    for (final d in s.data?.docs ?? [])
                      Align(
                        alignment: d.data()['from'] == widget.uid ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
                        child: Card(
                          color: d.data()['from'] == widget.uid ? const Color(0xFFDCE8FF) : Colors.white,
                          child: Padding(padding: const EdgeInsets.all(10),
                              child: Text((d.data()['text'] ?? '') == '' ? 'صورة' : '${d.data()['text']}')),
                        ),
                      ),
                  ]),
                ),
                Row(children: [
                  Expanded(child: TextField(controller: text, decoration: const InputDecoration(hintText: 'اكتب رسالة'))),
                  IconButton(icon: const Icon(Icons.send, color: blue), onPressed: send),
                ]),
              ],
            ]);
          },
        ),
      );
}

class Tracker {
  static StreamSubscription<Position>? sub;
  static List<DocumentReference> refs = [];
  static void sync(List<DocumentReference> list) {
    if (list.isEmpty) return stop();
    refs = list;
    sub ??= Geolocator.getPositionStream(
      locationSettings: AndroidSettings(
        accuracy: LocationAccuracy.high,
        intervalDuration: const Duration(seconds: 20),
        foregroundNotificationConfig: const ForegroundNotificationConfig(
            notificationTitle: 'Naqel Cargo', notificationText: 'تتبع الرحلة يعمل', enableWakeLock: true),
      ),
    ).listen((p) {
      for (final r in refs) {
        r.update({'loc': {'lat': p.latitude, 'lng': p.longitude, 't': DateTime.now().millisecondsSinceEpoch}}).catchError((_) {});
      }
    }, onError: (_) => stop());
  }

  static void stop() {
    sub?.cancel();
    sub = null;
  }
}

class Pin extends StatelessWidget {
  final LatLng at;
  final void Function(LatLng)? onPick;
  const Pin(this.at, {this.onPick, super.key});
  @override
  Widget build(BuildContext context) => FlutterMap(
        options: MapOptions(initialCenter: at, initialZoom: 12, onTap: onPick == null ? null : (_, p) => onPick!(p)),
        children: [
          TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'dz.naqel.naqel_cargo'),
          MarkerLayer(markers: [Marker(point: at, child: const Icon(Icons.location_on, color: Colors.red, size: 40))]),
          const SimpleAttributionWidget(source: Text('OpenStreetMap')),
        ],
      );
}

class PickPoint extends StatefulWidget {
  const PickPoint({super.key});
  @override
  State<PickPoint> createState() => _PickPointState();
}

class _PickPointState extends State<PickPoint> {
  LatLng at = const LatLng(35.6, 4.8);
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('اضغط على المكان')),
        body: Pin(at, onPick: (p) => setState(() => at = p)),
        floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.pop(context, at), label: const Text('تأكيد')),
      );
}

class NewRequest extends StatefulWidget {
  final String uid;
  final Map<String, dynamic> me;
  const NewRequest(this.uid, this.me, {super.key});
  @override
  State<NewRequest> createState() => _NewRequestState();
}

class _NewRequestState extends State<NewRequest> {
  String from = 'المسيلة', to = 'الجزائر', type = 'مواد غذائية';
  String? fromPlace, toPlace;
  LatLng? a, b;
  bool busy = false;
  final weight = TextEditingController(), value = TextEditingController();

  Widget drop(String label, String? v, List<String> items, void Function(String?) set) => InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: DropdownButton<String>(
          isExpanded: true,
          underline: const SizedBox(),
          value: items.contains(v) ? v : null,
          items: [for (final x in items) DropdownMenuItem(value: x, child: Text(x))],
          onChanged: (x) => setState(() => set(x)),
        ),
      );

  Widget point(String label, LatLng? v, void Function(LatLng) set) => OutlinedButton.icon(
        icon: Icon(v == null ? Icons.map : Icons.check_circle),
        label: Text(label),
        onPressed: () async {
          final p = await Navigator.push<LatLng>(context, MaterialPageRoute(builder: (_) => const PickPoint()));
          if (p != null && mounted) setState(() => set(p));
        },
      );

  void say(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> post() async {
    final w = double.tryParse(weight.text), v = int.tryParse(value.text);
    if (fromPlace == null || toPlace == null || a == null || b == null || w == null || v == null) {
      return say('أكمل كل الخانات وحدد المكانين على الخريطة');
    }
    setState(() => busy = true);
    try {
      final km = (Geolocator.distanceBetween(a!.latitude, a!.longitude, b!.latitude, b!.longitude) * 1.25 / 1000).round();
      final ref = await FirebaseFirestore.instance.collection('requests').add({
        'shipperId': widget.uid, 'shipperName': widget.me['name'], 'from': from, 'to': to,
        'fromPlace': fromPlace, 'toPlace': toPlace, 'type': type, 'weight': w, 'share': false,
        'km': km < 1 ? 1 : km, 'status': 'open', 'createdAt': DateTime.now().millisecondsSinceEpoch,
      });
      await ref.collection('private').doc('info').set({
        'phone': widget.me['phone'] ?? '', 'value': v,
        'fromPt': [a!.latitude, a!.longitude], 'toPt': [b!.latitude, b!.longitude],
      });
      if (mounted) Navigator.pop(context);
    } on FirebaseException catch (e) {
      if (!mounted) return;
      say(e.code == 'permission-denied' ? 'وثق حسابك أولا من زر التوثيق' : 'تعذر: ${e.code}');
      setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('شحنة جديدة'), backgroundColor: blue, foregroundColor: Colors.white),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          drop('من ولاية', from, geo.keys.toList(), (x) { from = x!; fromPlace = null; }),
          drop('بلدية الانطلاق', fromPlace, geo[from]!.toSet().toList(), (x) => fromPlace = x),
          point('مكان السلعة', a, (p) => a = p),
          drop('إلى ولاية', to, geo.keys.toList(), (x) { to = x!; toPlace = null; }),
          drop('بلدية الوصول', toPlace, geo[to]!.toSet().toList(), (x) => toPlace = x),
          point('مكان التسليم', b, (p) => b = p),
          drop('نوع البضاعة', type, const ['مواد غذائية', 'منتجات فلاحية', 'مواد بناء', 'أثاث وأغراض شخصية', 'بضائع عامة'], (x) => type = x!),
          TextField(controller: weight, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الوزن (طن)')),
          TextField(controller: value, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'قيمة البضاعة (دج)')),
          const SizedBox(height: 16),
          FilledButton(onPressed: busy ? null : post, child: const Text('نشر الطلب')),
        ]),
      );
}
