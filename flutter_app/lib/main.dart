import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'geo.dart';
import 'extra.dart';
import 'account.dart';
import 'nego.dart';
import 'maps.dart';
import 'alerts.dart';
import 'home.dart';
import 'images.dart';
import 'price.dart';
import 'trucks.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';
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
    theme: ThemeData(
      colorSchemeSeed: blue,
      scaffoldBackgroundColor: const Color(0xFFEAF1FB),
      fontFamily: GoogleFonts.cairo().fontFamily,
      cardTheme: CardThemeData(color: Colors.white, elevation: 3, shadowColor: blue.withAlpha(40),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22))),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
          minimumSize: const Size(72, 54), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)))),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
          minimumSize: const Size(72, 52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)))),
      inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)),
    ),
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

  bool creating = false;
  String role = 'shipper';
  final name = TextEditingController(), phone = TextEditingController();

  Future<void> register() async {
    final mail = email.text.trim().toLowerCase();
    if (name.text.trim().isEmpty || phone.text.trim().isEmpty) return setState(() => msg = 'اكتب اسمك ورقم هاتفك');
    if (!mail.endsWith('@gmail.com')) return setState(() => msg = 'التسجيل متاح ببريد Gmail فقط');
    setState(() { busy = true; msg = ''; });
    try {
      final c = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: mail, password: pass.text);
      await FirebaseFirestore.instance.collection('users').doc(c.user!.uid).set(
          {'name': name.text.trim(), 'phone': phone.text.trim(), 'role': role});
      await c.user!.sendEmailVerification();
      await FirebaseAuth.instance.signOut();
      creating = false;
      msg = 'أرسلنا رابط التأكيد إلى بريدك. أكده ثم ادخل.';
    } on FirebaseException catch (e) {
      msg = 'تعذر التسجيل: ${e.code}';
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> reset() async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.text.trim());
      msg = 'إن كان البريد مسجلا فستصلك رسالة لتغيير كلمة السر';
    } on FirebaseAuthException catch (e) {
      msg = 'اكتب بريدك أولا (${e.code})';
    }
    if (mounted) setState(() {});
  }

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
        body: Container(
          decoration: const BoxDecoration(gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [blue, Color(0xFF2374E8)])),
          child: Column(children: [
            const Expanded(child: SingleChildScrollView(child: Column(children: [SizedBox(height: 60),
              Icon(Icons.local_shipping_rounded, size: 84, color: Colors.white),
              Text('Naqel Cargo', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white)),
              Text('بضاعتك في الطريق الصحيح', style: TextStyle(color: Colors.white70)),
            ]))),
            Flexible(flex: 3, child: Container(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
              decoration: const BoxDecoration(color: Color(0xFFF3F6FC),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(36))),
              child: SafeArea(top: false, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (creating) ...[
                  TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم', prefixIcon: Icon(Icons.person_outline))),
                  const SizedBox(height: 12),
                  TextField(controller: phone, keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'رقم الهاتف', prefixIcon: Icon(Icons.phone_outlined))),
                  const SizedBox(height: 12),
                  SegmentedButton<String>(
                    segments: const [ButtonSegment(value: 'shipper', label: Text('صاحب بضاعة')), ButtonSegment(value: 'carrier', label: Text('ناقل'))],
                    selected: {role},
                    onSelectionChanged: (v) => setState(() => role = v.first),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(controller: email, keyboardType: TextInputType.emailAddress, textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(labelText: 'البريد الإلكتروني', prefixIcon: Icon(Icons.mail_outline))),
                const SizedBox(height: 12),
                TextField(controller: pass, obscureText: true, textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(labelText: 'كلمة السر', prefixIcon: Icon(Icons.lock_outline))),
                const SizedBox(height: 18),
                FilledButton(onPressed: busy ? null : creating ? register : signIn,
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                    child: busy ? const CircularProgressIndicator() : Text(creating ? 'إنشاء الحساب' : 'دخول')),
                TextButton(onPressed: () => setState(() { creating = !creating; msg = ''; }),
                    child: Text(creating ? 'لدي حساب' : 'إنشاء حساب جديد')),
                if (!creating) TextButton(onPressed: reset, child: const Text('نسيت كلمة السر؟')),
                if (msg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text(msg, textAlign: TextAlign.center)),
              ]))),
            )),
          ]),
        ),
      );
}

class Home extends StatefulWidget {
  final String uid;
  const Home(this.uid, {super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  StreamSubscription? trips;
  final mine = ValueNotifier<List<Map<String, dynamic>>>([]);
  late final user = FirebaseFirestore.instance.collection('users').doc(widget.uid).get();
  StreamSubscription? watch;
  int tab = 0;

  @override
  void initState() {
    super.initState();
    user.then((d) async {
      if (!mounted) return;
      if (d.data()?['role'] != 'shipper') {
        trips = FirebaseFirestore.instance.collection('requests').where('carrierId', isEqualTo: widget.uid).snapshots().listen((s) {
          mine.value = [for (final d in s.docs) d.data()];
          Tracker.sync([for (final d in s.docs) if (d.data()['status'] == 'picked') d.reference]);
        });
      }
      final store = await SharedPreferences.getInstance();
      if (!mounted) return;
      watch = Alerts.listen(store, widget.uid, d.data()?['role'] == 'shipper', (m) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
      });
    }).catchError((_) {});
  }

  @override
  void dispose() {
    watch?.cancel();
    trips?.cancel();
    super.dispose();
  }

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
              : requests.where('status', isEqualTo: 'open');
          return PopScope(
            canPop: tab == 0,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) setState(() => tab = 0);
            },
            child: Scaffold(
            appBar: tab != 0 ? null : AppBar(
              toolbarHeight: 96,
              foregroundColor: Colors.white,
              backgroundColor: Colors.transparent,
              centerTitle: false,
              flexibleSpace: Container(
                decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [blue, Color(0xFF2374E8)]),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(30))),
                child: SafeArea(child: Center(child: ClipOval(child: Image.memory(logo, width: 68, height: 68, fit: BoxFit.cover)))),
              ),
              title: Row(mainAxisSize: MainAxisSize.min, children: [
                CircleAvatar(backgroundColor: Colors.white24, child: Text('${me['name'] ?? ' '}'.characters.take(1).toString(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
                const SizedBox(width: 8),
                ConstrainedBox(constraints: const BoxConstraints(maxWidth: 76), child: Text('${me['name'] ?? ''}',
                    overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: Colors.white))),
              ]),
              actions: [
                IconButton(
                    icon: ValueListenableBuilder(valueListenable: Alerts.list, builder: (_, l, __) =>
                        Badge(isLabelVisible: l.isNotEmpty, label: Text('${l.length}'), child: const Icon(Icons.notifications))),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Notices(widget.uid, me)))),
                IconButton(icon: const Icon(Icons.logout), onPressed: () { Tracker.stop(); FirebaseAuth.instance.signOut(); })],
            ),
            body: tab == 1 ? Notices(widget.uid, me)
                : tab == 2 ? MapTab(widget.uid, me)
                : tab == 3 ? Account(widget.uid, me)
                : StreamBuilder(
              stream: query.snapshots(),
              builder: (context, s) {
                if (s.hasError) return const Center(child: Text('تعذر تحميل الطلبات'));
                if (!s.hasData) return const Center(child: CircularProgressIndicator());
                final docs = s.data!.docs.toList()
                  ..sort((a, b) => ((b.data()['createdAt'] ?? 0) as num).compareTo((a.data()['createdAt'] ?? 0) as num));
                return ValueListenableBuilder(
                    valueListenable: mine,
                    builder: (context, trips, _) => HomeBody(widget.uid, me, docs, shipper ? [for (final d in docs) d.data()] : trips));
              },
            ),
            floatingActionButton: tab != 0 ? null : FloatingActionButton(
              backgroundColor: blue,
              foregroundColor: Colors.white,
              shape: const CircleBorder(),
              onPressed: () => open(context, const Assistant()),
              child: const Icon(Icons.chat_bubble_outline),
            ),
            bottomNavigationBar: NavigationBar(
              backgroundColor: Colors.white,
              selectedIndex: tab,
              onDestinationSelected: (v) => setState(() => tab = v),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
                NavigationDestination(icon: Icon(Icons.notifications_outlined), label: 'إشعارات'),
                NavigationDestination(icon: Icon(Icons.location_on_outlined), label: 'الخريطة'),
                NavigationDestination(icon: Icon(Icons.person_outline), label: 'حسابي'),
              ],
            ),
          ));
        },
      );
}

class RequestCard extends StatelessWidget {
  final Map<String, dynamic> r;
  const RequestCard(this.r, {super.key});
  static const status = {'open': 'مفتوح للعروض', 'accepted': 'تم قبول عرض', 'picked': 'في الطريق', 'delivered': 'تم التسليم'};

  static const colors = {'open': Colors.blue, 'accepted': Colors.orange, 'picked': Colors.deepPurple, 'delivered': Colors.green};

  Widget stop(IconData icon, Color c, dynamic city, dynamic place) => Row(children: [
        Icon(icon, color: c, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text.rich(TextSpan(children: [
          TextSpan(text: '${city ?? ''}  ', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          TextSpan(text: '${place ?? ''}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ]))),
      ]);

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
          if (r['price'] != null)
            Align(alignment: AlignmentDirectional.centerEnd, child: Text('${money(r['price'])} دج',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: blue))),
          stop(Icons.radio_button_checked, Colors.green, r['from'], r['fromPlace']),
          const Padding(padding: EdgeInsetsDirectional.only(start: 9),
              child: SizedBox(height: 14, child: VerticalDivider(width: 2, thickness: 2, color: Color(0xFFBFD0EE)))),
          stop(Icons.location_on, Colors.red, r['to'], r['toPlace']),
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
  String photo = '';
  String get pledgeKey => 'pledge_${widget.uid}_${widget.id}';

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted && (p.getBool(pledgeKey) ?? false)) setState(() => agreed = true);
    });
  }

  void agree(bool v) {
    setState(() => agreed = v);
    SharedPreferences.getInstance().then((p) => p.setBool(pledgeKey, v));
  }

  Future<void> takePhoto() async {
    final f = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1000, imageQuality: 60);
    if (f == null) return;
    final b = await f.readAsBytes();
    if (mounted) setState(() => photo = 'data:image/jpeg;base64,${base64Encode(b)}');
  }

  Future<void> mustBeNear(String key, String place) async {
    final target = (await ref.collection('private').doc('info').get()).data()?[key];
    if (target == null) throw FirebaseException(plugin: 'app', code: '$place غير محدد');
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
      throw FirebaseException(plugin: 'app', code: 'فعّل صلاحية الموقع');
    }
    final g = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.best, timeLimit: Duration(seconds: 20)));
    if (g.isMocked) throw FirebaseException(plugin: 'app', code: 'تم رصد موقع وهمي، أوقف تطبيق تزييف الموقع');
    if (g.accuracy > 100) throw FirebaseException(plugin: 'app', code: 'موقعك غير دقيق، أعد المحاولة في مكان مفتوح');
    final m = Geolocator.distanceBetween(g.latitude, g.longitude, (target[0] as num).toDouble(), (target[1] as num).toDouble());
    if (m > 1000) {
      throw FirebaseException(plugin: 'app', code: 'أنت على بعد ${(m / 1000).toStringAsFixed(1)} كم من $place، اقترب إلى أقل من 1 كم');
    }
  }

  Future<void> startTrip() => run(() async {
        await mustBeNear('fromPt', 'مكان السلعة');
        final pledge = ref.collection('pledge').doc(widget.uid);
        if (!(await pledge.get()).exists) {
          await pledge.set({'uid': widget.uid, 'name': widget.me['name'], 'v': 1, 't': DateTime.now().millisecondsSinceEpoch, 'img': photo});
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
    } catch (_) {
      result = 'تعذرت العملية. تأكد من تشغيل الموقع والإنترنت.';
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
              if (part) TripInfo(ref, r, key: ValueKey('${r['status']}_${r['carrierId']}')),
              if (open && !shipper) ...[
                CounterCard(ref, r, widget.uid, '${widget.me['name']}'),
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
                          subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            SelectableText('${d.data()['carrierPhone'] ?? ''}'),
                            History(r['hist'], d.id),
                            TextButton(onPressed: () => counterOffer(context, ref, d.id, '${widget.me['name']}'), child: const Text('اقترح سعرا')),
                          ]),
                          trailing: FilledButton(onPressed: busy ? null : () => accept(d.data()), child: const Text('قبول')),
                        )),
                    ]);
                  },
                ),
              if (r['carrierId'] == widget.uid && r['status'] == 'accepted') ...[
                const Card(child: Padding(padding: EdgeInsets.all(12), child: Text(
                    'أتعهد بالمحافظة على البضاعة وتسليمها للمستلم المحدد، وأتحمل المسؤولية القانونية عن فقدانها أو تلفها نتيجة فعلي أو إهمالي، وأعوض صاحبها وفق القيمة المصرح بها والقانون، وأبلغ صاحبها وإدارة التطبيق بأي حادث، وأقر بأنني عاينتها عند الاستلام.'))),
                CheckboxListTile(value: agreed, onChanged: (v) => agree(v!), title: const Text('أوافق على التعهد')),
                OutlinedButton.icon(onPressed: takePhoto, icon: Icon(photo.isEmpty ? Icons.photo_camera : Icons.check_circle),
                    label: const Text('صورة البضاعة (اختيارية)')),
                FilledButton(onPressed: busy || !agreed ? null : startTrip, child: const Text('بدأت الرحلة')),
              ],
              if (part && (r['status'] == 'accepted' || r['status'] == 'picked')) SosButton(ref, widget.uid, '${widget.me['name']}'),
              if (!open && part) RouteMap(ref, r['loc'], key: ValueKey('${r['loc']?['t']}')),
              if (r['status'] == 'picked' || r['status'] == 'delivered')
                if (part)
                  FutureBuilder(
                    future: ref.collection('pledge').doc('${r['carrierId']}').get(),
                    builder: (context, s) {
                      final p = s.data?.data();
                      if (p == null) return const SizedBox();
                      return Column(children: [const Text('وافق الناقل على التعهد'), picture(p['img'])]);
                    },
                  ),
              if (r['carrierId'] == widget.uid && r['status'] == 'picked')
                FilledButton(onPressed: busy ? null : () => run(() async {
                  await mustBeNear('toPt', 'مكان التسليم');
                  await ref.update({'status': 'delivered'});
                  Tracker.stop();
                }, 'تم التسليم'), child: const Text('تم التسليم')),
              if (r['status'] == 'delivered' && r['shipperId'] == widget.uid) Rate(ref, r['rating']),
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

class MapTab extends StatelessWidget {
  final String uid;
  final Map<String, dynamic> me;
  const MapTab(this.uid, this.me, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: head('الخريطة'),
        body: StreamBuilder(
          stream: FirebaseFirestore.instance.collection('requests')
              .where(me['role'] == 'shipper' ? 'shipperId' : 'carrierId', isEqualTo: uid).snapshots(),
          builder: (context, s) {
            if (s.hasError) return const Center(child: Text('تعذر تحميل الخريطة'));
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            final run = s.data!.docs.where((d) => d.data()['status'] == 'accepted' || d.data()['status'] == 'picked').toList();
            if (run.isEmpty) {
              return Stack(children: [
                FlutterMap(
                  options: const MapOptions(initialCenter: LatLng(34.0, 3.0), initialZoom: 5.5),
                  children: [
                    TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'dz.naqel.naqel_cargo'),
                    const SimpleAttributionWidget(source: Text('OpenStreetMap')),
                  ],
                ),
                const Card(margin: EdgeInsets.all(12), child: ListTile(title: Text('لا توجد رحلة جارية حاليا'))),
              ]);
            }
            return ListView(padding: const EdgeInsets.all(12), children: [
              for (final d in run) ...[
                GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Detail(d.id, uid, me))),
                    child: RequestCard(d.data())),
                RouteMap(d.reference, d.data()['loc'], key: ValueKey('${d.id}_${d.data()['loc']?['t']}')),
              ],
            ]);
          },
        ),
      );
}

class TripInfo extends StatefulWidget {
  final DocumentReference<Map<String, dynamic>> ref;
  final Map<String, dynamic> r;
  const TripInfo(this.ref, this.r, {super.key});
  @override
  State<TripInfo> createState() => _TripInfoState();
}

class _TripInfoState extends State<TripInfo> {
  late final info = load(widget.ref.collection('private').doc('info'));
  late final offer = widget.r['carrierId'] == null
      ? Future.value(<String, dynamic>{})
      : load(widget.ref.collection('offers').doc('${widget.r['carrierId']}'));

  Future<Map<String, dynamic>> load(DocumentReference<Map<String, dynamic>> d) async {
    try {
      return (await d.get()).data() ?? {};
    } on FirebaseException catch (_) {
      return {};
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: Future.wait([info, offer]),
        builder: (context, s) {
          if (!s.hasData) return const SizedBox();
          final i = s.data![0], o = s.data![1], r = widget.r;
          return Card(child: Padding(padding: const EdgeInsets.all(8), child: Column(children: [
            line('صاحب البضاعة', r['shipperName']),
            line('هاتف صاحب البضاعة', i['phone']),
            line('الناقل', r['carrierName']),
            line('هاتف الناقل', o['carrierPhone']),
            line('الشاحنة', r['carrierTruck']),
            line('المسافة التقريبية', r['km'] == null ? null : '${r['km']} كم'),
            line('قيمة البضاعة', i['value'] == null ? null : '${i['value']} دج'),
            line('تاريخ النشر', day(r['createdAt'])),
          ])));
        },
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
  final LatLng? start;
  const PickPoint({this.start, super.key});
  @override
  State<PickPoint> createState() => _PickPointState();
}

class _PickPointState extends State<PickPoint> {
  late LatLng at = widget.start ?? const LatLng(35.6, 4.8);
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

  Widget point(String label, LatLng? v, bool isFrom) => OutlinedButton.icon(
        icon: Icon(v == null ? Icons.map : Icons.check_circle),
        label: Text(label),
        onPressed: () async {
          final start = v ?? await findPlace(isFrom ? fromPlace : toPlace, isFrom ? from : to);
          if (!mounted) return;
          final p = await Navigator.push<LatLng>(context, MaterialPageRoute(builder: (_) => PickPoint(start: start)));
          if (p == null || !mounted) return;
          setState(() => isFrom ? a = p : b = p);
          final (w, c) = await placeAt(p);
          if (!mounted) return;
          if (w == null || c == null) say('اختر البلدية يدويا');
          if (w == null) return;
          setState(() {
            if (isFrom) { from = w; fromPlace = c; } else { to = w; toPlace = c; }
          });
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
          point('مكان السلعة', a, true),
          drop('إلى ولاية', to, geo.keys.toList(), (x) { to = x!; toPlace = null; }),
          drop('بلدية الوصول', toPlace, geo[to]!.toSet().toList(), (x) => toPlace = x),
          point('مكان التسليم', b, false),
          drop('نوع البضاعة', type, const ['مواد غذائية', 'منتجات فلاحية', 'مواد بناء', 'أثاث وأغراض شخصية', 'بضائع عامة'], (x) => type = x!),
          TextField(controller: weight, onChanged: (_) => setState(() {}), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الوزن (طن)')),
          TextField(controller: value, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'قيمة البضاعة (دج)')),
          const SizedBox(height: 8),
          Builder(builder: (context) {
            final v = estimate(from, to, double.tryParse(weight.text) ?? 0, type);
            return v == null ? const SizedBox() : Card(child: ListTile(
                title: Text('السعر التقديري ≈ $v دج'), subtitle: const Text('السعر النهائي بالاتفاق')));
          }),
          const SizedBox(height: 8),
          FilledButton(onPressed: busy ? null : post, child: const Text('نشر الطلب')),
        ]),
      );
}
