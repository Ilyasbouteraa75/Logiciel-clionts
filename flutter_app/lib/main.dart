import 'package:flutter/material.dart';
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
              actions: [IconButton(icon: const Icon(Icons.logout), onPressed: FirebaseAuth.instance.signOut)],
            ),
            body: StreamBuilder(
              key: ValueKey(tab),
              stream: query.snapshots(),
              builder: (context, s) {
                if (s.hasError) return const Center(child: Text('تعذر تحميل الطلبات'));
                if (!s.hasData) return const Center(child: CircularProgressIndicator());
                final docs = s.data!.docs;
                if (docs.isEmpty) return const Center(child: Text('لا توجد طلبات'));
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (c, i) => RequestCard(docs[i].data()),
                );
              },
            ),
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

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Chip(label: Text(status[r['status']] ?? '')),
              if (r['price'] != null)
                Text('${r['price']} دج', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: blue)),
            ]),
            ListTile(dense: true, contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.circle_outlined, color: Colors.green),
                title: Text('${r['from'] ?? ''}'), subtitle: Text('${r['fromPlace'] ?? ''}')),
            ListTile(dense: true, contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.location_on, color: Colors.red),
                title: Text('${r['to'] ?? ''}'), subtitle: Text('${r['toPlace'] ?? ''}')),
            Text('${r['type'] ?? ''} · ${r['weight'] ?? ''} طن'),
          ]),
        ),
      );
}
