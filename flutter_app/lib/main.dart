import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

// ضع هنا App ID لتطبيق أندرويد من Firebase (يبدأ بـ 1:827962990201:android:)
const androidAppId = '1:827962990201:web:9b2164ad7dd1fe7660fea8';

const geo = {"أدرار":["تيمقتن","تيت","اقبلي","أولف","بودة","أولاد أحمد تيمي","أدرار","فنوغيل","تامست","تامنطيط","إن زغمير","زاوية كنتة","رقان","سالي","السبع","تسابيت"],"الشلف":["تلعصة","تاجنة","أبو الحسن","الزبوجة","بوزغاية","بنايرية","الحجاج","أولاد بن عبد القادر","عين مران","الهرانفة","بريرة","بني حواء","وادي قوسين","أولاد عباس","وادي الفضة","بني راشد","المرسى","مصدق","الشلف","أم الدروع","سنجاس","سيدي عبد الرحمن","سيدي عكاشة","تنس","بني بوعتاب","الكريمية","حرشون","تاوقريت","الظهرة","الشطية","أولاد فارس","الأبيض مجاجة","بوقادير","وادي سلي","الصبحة"],"الأغواط":["تاجموت","تاجرونة","عين ماضي","الحويطة","الخنق","الأغواط","قصر الحيران","بن ناصر بن شهرة","العسافية","سيدي مخلوف","حاسي الدلاعة","حاسي الرمل"],"أم البواقي":["فكيرينة","وادي نيني","الفجوج بوغرارة سعودي","عين فكرون","الرحية","مسكيانة","البلالة","بحير الشرقي","قصر الصباحي","سوق نعمان","أولاد زواي","بئر الشهداء","أم البواقي","عين الزيتون","عين ببوش","عين الديس","عين البيضاء","بريش","الزرق","عين مليلة","أولاد قاسم","أولاد حملة","العامرية","سيقوس","الضلعة","الجازية","عين كرشة","الحرملية","هنشير تومغني"],"باتنة":["معافة","عين التوتة","بني فضالة الحقانية","أولاد عوف","القصبات","تالخمت","رأس العيون","الرحبات","أولاد سلام","القيقبة","تيمقاد","أولاد فاضل","تاكسلانت","أولاد سي سليمان","لمسان","ثنية العابد","شير","وادي الطاقة","باتنة","فسديس","وادي الشعبة","حيدوسة","قصر بلزمة","مروانة","وادي الماء","لازرو","سريانة","زانة البيضاء","منعة","تغرغار","عين ياقوت","بومية","جرمة","المعذر","عيون العصافير","تازولت","بومقر","نقاوس","سفيان","أريس","تيغانمين","عين جاسر","الحاسي","فم الطوب","إشمول","إينوغيسن","بوزينة","لارباع","بولهيلات","الشمرة","غسيرة","كيمل","تكوت"],"بجاية":["سيدي عياد","الفلاي","سيدي عيش","تيفرة","تينبدار","برباشة","كنديرة","القصر","فناية الماثن","توجة","ذراع القايد","خراطة","بجاية","وادي غير","بني معوش","بني جليل","فرعون","سمعون","أميزور","تيمزريت","مالبو","سوق لإثنين","تامريجت","بوخليفة","تالة حمزة","تيشي","أيت رزين","إغيل علي","أيت إسماعيل","درقينة","تاسكريوت","أوقاس","تيزي نبربر","أدكار","بني كسيلة","تاوريرت إغيل","أقبو","شلاطة","اغرم","تامقرة","أمالو","بوحمزة","مسيسنة","صدوق","بني مليكش","بو جليل","تازمالت","أكفادو","شميني","سوق اوفلا","طيبان","أوزلاقن"],"بسكرة":["الفيض","خنقة سيدي ناجي","زريبة الوادي","المزيرعة","ليشانة","بوشقرون","برج بن عزوز","طولقة","مخادمة","مليلي","أورلال","أوماش","ليوة","بسكرة","الحاجب","فوغالة","الغروس","عين الناقة","شتمة","الحوش","سيدي عقبة","مشونش"],"بشار":["بشار","بوكايس","لحمر","موغل","المريجة","القنادسة","تاغيت","العبادلة","عرق فراج","مشرع هواري بومدين","بني ونيف","تبلبالة"],"البليدة":["بني مراد","أولاد يعيش","الشريعة","اولاد سلامة","حمام ملوان","بوقرة","موزاية","الشفة","عين الرمانة","صوحان","الأربعاء","الصومعة","قرواو","بوفاريك","مفتاح","جبابرة","وادي جر","العفرون","وادي العلايق","بن خليل","بني تامو","الشبلي","بوعينان","بوعرفة","البليدة"],"البويرة":["عين العلوي","عين الحجر","عين بسام","الحجرة الزرقاء","مزدور","تاقديت","برج أوخريص","ريدان","المعمورة","الحاكمية","ديرة","الدشمية","سور الغزلان","أهل القصر","بشلول","العجيبة","الأسنام","أولاد راشد","آث  منصور","سحاريج","أمشدالة","حنيف","شرفة","أغبالو","روراوة","الخبوزية","بئر غبالو","البويرة","عين الترك","أيت لعزيز","المقراني","سوق الخميس","أعمر","جباحية","قادرية","الهاشمية","وادي البردي","حيزر","تاغزوت","بودربالة","بوكرم","قرومة","الأخضرية","معلة","زبربر"],"تمنراست":["تاظروك","أدلس","ابلسة","تمنراست","عين امقل"],"تبسة":["الحويجبات","الماء الابيض","العوينات","بوخضرة","بئر مقدم","قريقر","الحمامات","بئر الذهب","مرسط","صفصاف الوسرى","أم علي","بكارية","بولحاف الدير","الكويف","الونزة","المريج","عين الزرقاء","سطح قنطيس","العقلة","المزرعة","بجن","ثليجان","الشريعة","تبسة"],"تلمسان":["باب العسة","سوق الثلاثاء","السواني","تيرني بني هديل","منصورة","بني مستر","عين غرابة","شتوان","عمير","عين فزة","هنين","بني خلاد","ندرومة","جبالة","مسيردة الفواقة","مرسى بن مهيدي","سيدي مجاهد","بني بوسعيد","سبدو","بوحلو","صبرة","مغنية","حمام بوغرارة","زناتة","أولاد رياح","الحناية","سيدي العبدلي","بن سكران","فلاوسن","عين الكبيرة","عين فتاح","تلمسان","عين النحالة","عين تالوت","عين يوسف","بني وارسوس","الفحول","الرمشي","سبعة شيوخ","دار يغمراسن","الغزوات","السواحلية","تيانت","بني صميل","وادي الخضر","أولاد ميمون","بني بهدل","بني سنوس","العزايل"],"تيارت":["مهدية","عين دزاريت","السبعين","الناظورة","الفايجة","سي عبد الغني","السوقر","توسنينة","مغيلة","السبت","سيدي حسني","عين الحديد","فرندة","تخمرت","عين كرمس","جبيلات الرصفاء","مادنة","مدريسة","سيدي عبد الرحمن","قرطوفة","الرحوية","وادي ليلي","سيدي علي ملال","تيدة","جيلالي بن عمار","مشرع الصفا","تاقدمت","تيارت","مدروسة","ملاكو","سيدي بختي","عين الذهب","شحيمة","النعيمة","عين بوشقيف","دحموني"],"تيزي وزو":["ميزرانـــة","إفليـــسن","تيقـزيرت","إيجــار","بني زيكــي","إيلولة أومـــالو","بوزقــن","بني دوالة","بني عيسي","أيت محمود","بنــــي زمنزار","أقني قغران","أيت بــوادو","واضية","تيزي نثلاثة","أغريب","أيت شافع","أقرو","أزفون","أسي يوسف","بوغني","بونوح","مشطراس","ذراع بن خدة","سيدي نعمان","تادمايت","تيرمتين","أيت بومهدي","أيت تودرت","واسيف","أيت خليلي","مقــلع","صوامـــع","بني يني","إبودرارن","يطــافن","تيزي وزو","أبي يوسف","عين الحمام","أيت يحيى","اقبيل","بوجيمة","ماكودة","عين الزاوية","أيت يحي موسى","ذراع الميزان","فريقات","مكيرة","تيزي غنيف","إيلـيــلتـن","إمســوحال","إفــرحــونان","عزازقة","فريحة","إيفيغاء","إعــكورن","زكري","أيت عقـواشة","إيرجـــن","الأربعــاء ناث إيراثن","أيت  أومالو","تيزي راشد","أيت عيسى ميمون","واقنون","تيمـيزار","معـــاتقة","سوق الإثنين"],"الجزائر":["حسين داي","القبة","محمد بلوزداد","المغارية","الكاليتوس","سيدي موسى","براقي","عين طاية","باب الزوار","برج الكيفان","الدار البيضاء","المحمدية","برج البحري","المرسى","بئر توتة","اولاد شبل","تسالة المرجة","هراوة","رغاية","الرويبة","المعالمة","الرحمانية","سويدانية","سطاوالي","زرالدة","بابا حسن","الدويرة","الدرارية","العاشور","الخرايسية","عين بنيان","الشراقة","دالي ابراهيم","اولاد فايت","الحمامات","الجزائر الوسطى","المدنية","المرادية","سيدي امحمد","السحاولة","بئر مراد رايس","بئر خادم","جسر قسنطينة","حيدرة","بولوغين بن زيري","القصبة","وادي قريش","الرايس حميدو","باب الوادي","ابن عكنون","بني مسوس","بوزريعة","الابيار","باش جراح","بوروبة","الحراش","وادي السمار"],"الجلفة":["حاسي العش","زعفران","عين معبد","حاسي بحبح","عين الإبل","تعظميت","زكار","مجبارة","القديد","الشارف","بن يعقوب","سيدي بايزيد","مليليحة","دار الشيوخ","دويس","الادريسية","عين الشهداء","الجلفة"],"جيجل":["جيجل","العوانة","سلمى بن زيادة","أراقن سويسي","زيامة منصورية","بوسيف أولاد عسكر","الشحنة","الامير عبد القادر","وجانة","الطاهير","الشقفة","القنار نشفي","سيدي عبد العزيز","برج الطهر","الميلية","أولاد يحيى خدروش","أولاد رابح","سيدي معروف","غبالة","السطارة","بوراوي بلهادف","العنصر","خيري واد عجول","الجمعة بني حبيبي","جيملة","بودريعة بني  ياجيس","قاوس","تاكسنة"],"سطيف":["الرصفة","بوطالب","الحامة","أولاد تبان","صالح باي","واد البارد","تيزي نبشار","عموشة","مزلوق","أوريسيا","عين عباسة","عين أرنات","قلال","قصر الابطال","أولاد سي أحمد","عين ولمان","أيت نوال مزادة","ايت تيزي","بوعنداس","بوسلام","حمام السخنة","الطاية","التلة","عين أزال","عين الحجر","بيضاء برج","بئر حدادة","قنزات","حربيل","عين الروى","بني وسين","بوقاعة","ذراع قبيلة","حمام قرقور","سطيف","عين الكبيرة","الدهامشة","أولاد عدوان","عين السبت","بني عزيز","معاوية","بلاعة","بئر العرش","الولجة","تاشودة","تالة إيفاسن","ماوكلان","سرج الغول","بابور","قجال","أولاد صابر","بازر سكرة","العلمة","قلتة زرقاء","بني فودة","جميلة","عين لقراج","بني شبانة","بني ورتيلان","بني موحلي"],"سعيدة":["سعيدة","تيرسين","أولاد إبراهيم","عين السلطان","المعمورة","الحساسنة","عين السخونة","سيدي بوبكر","أولاد خالد","هونت","سيدي عمر","يوب","دوي ثابت","سيدي احمد","مولاي العربي","عين الحجر"],"سكيكدة":["عين بوزيان","بني ولبان","سيدي مزغيش","صالح بو الشعور","زردازة","أولاد حبابة","مجاز الدشيش","الحروش","الحدائق","بوشطاطة","عين زويت","بني بشير","رمضان جمال","بين الويدان","تمالوس","الكركرة","عين قشرة","الولجة بولبلوط","أم الطوب","الغدير","السبت","عين شرشار","عزابة","جندل سعدي محمد","الزيتونة","قنواع","أولاد عطية","وادي الزهور","خناق مايو","القل","الشرايع","بني زيد","المرسى","بن عزوز","بكوش لخضر","فلفلة","حمادي كرومة","سكيكدة"],"سيدي بلعباس":["سيدي علي بن يوب","طابية","بوخنفيس","مولاي سليسن","الحصيبة","عين تندمين","تنيرة","وادي سفيون","حاسي دحو","بن عشيبة شلية","وادي تاوريرة","مرين","تفسور","تاودموت","سيدي يعقوب","سيدي لحسن","سيدي خالد","العمارنة","سيدي ابراهيم","سيدي حمادوش","مكدرة","عين البرد","حاسي زهانة","شيطوان البلايلة","بن باديس","بضرابين المقراني","سفيزف","مسيد","بوجبهة البرج","عين أدن","سيدي شعيب","مرحوم","بئر الحمام","رجم دموش","راس الماء","وادي السبع","سيدي بلعباس","عين الثريد","السهالة الثورة","تسالة","بلعربي","مصطفى بن ابراهيم","تلموني","زروالة","الضاية","مزاورو","تغاليمت","تلاغ","عين قادة","لمطار","سيدي علي بوسيدي","سيدي دحو الزاير"],"عنابة":["عنابة","سرايدي","برحال","واد العنب","التريعات","الحجار","سيدي عمار","البوني","عين الباردة","الشرفة","العلمة","شطايبي"],"قالمة":["نشماية","بومهرة أحمد","جبالة الخميسي","بلخير","بني مزلين","قلعة بوصبع","بوحمدان","حمام دباغ","الركنية","الدهوارة","حمام النبايل","وادي الشحم","قالمة","بن جراح","عين بن بيضاء","بوشقوف","مجاز الصفاء","وادي فراغة","بوعاتي محمود","الفجوج","هيليوبوليس","مجاز عمار","هواري بومدين","رأس العقبة","سلاوة عنونة","برج صباط","وادي الزناتي","عين رقادة","عين العربي","عين مخلوف","تاملوكة","عين صندل","بوحشانة","لخزارة"],"قسنطينة":["ديدوش مراد","حامة بوزيان","بني حميدان","زيغود يوسف","عين السمارة","الخروب","أولاد رحمون","عين عبيد","أبن باديس الهرية","ابن زياد","بوجريو مسعود","قسنطينة"],"المدية":["السواقي","جواب","سيدي زهار","سيدي زيان","العزيزية","مغراوة","ميهوب","حناشة","عوامري","وادي حربيل","بني سليمان","بوسكن","سيدي الربيع","بوعيشون","أولاد بوعشرة","سي المحجوب","البرواقية","أولاد دايد","الربعية","مجبر","ثلاث دوائر","الزبيرية","سغوان","العيساوية","الحوضان","مزغنة","تابلاط","ذراع السمار","المدية","تمسقيدة","بن شكاو","الحمدانية","وزرة","تيزي مهدي","بعطة","العمارية","أولاد إبراهيم","بئر بن عابد","القلب الكبير","سدراية","بوشراحيل","خمس جوامع","سيدي نعمان"],"مستغانم":["فرناقة","الحسيان (بني ياحي","عين نويسي","وادي الخير","عين تادلس","سيدي بلعطار","سور","حاسي ماماش","مزغران","ستيدية","عين بودينار","خير الدين","صيادة","سيدي علي","تزقايت","أولاد مع الله","بن عبد المالك رمضان","حجاج","سيدي لخضر","مستغانم","عشعاشة","خضرة","نكمارية","أولاد بوغالم","بوقيراط","صفصاف","سيرات","السوافلية","عين سيدي الشريف","ماسرة","الطواهرية","منصورة"],"المسيلة":["المسيلة","شلال","أولاد ماضي","خطوطي سد الجير","المعاريف","مقرة","برهوم","عين الخضراء","بلعايبة","دهاهنة","سيدي عيسى","بوطي السايح","بني يلمان","عين الحجل","سيدي هجرس","حمام الضلعة","ونوغة","أولاد منصور","تارمونت","أولاد دراج","السوامع","أولاد عدي لقبالة","المعاضيد","امطارفة"],"معسكر":["وادي الأبطال","سيدي عبد الجبار","عين فراح","سيدي عبد المومن","سجرارة","مقطع الدوز","فراقيق","الغمري","المحمدية","تيغنيف","سيدي قادة","السهايلية","زهانة","القعدة","رأس عين عميروش","عقاز","العلايمية","سيق","الشرفاء","بوهني","المأمونية","القطنة","بوحنيفية","حسين","عين فارس","غروس","بنيان","عوف","قرجوم","وادي التاغية","عين أفرص","عين فكان","خلوية","المنور","البرج","سيدي بوسعيد","المطمور","ماقضة","غريس","ماوسة","معسكر","القرط","فروحة","تيزي","الحشم","نسمط","زلامطة"],"ورقلة":["ورقلة","الرويسات","حاسي مسعود","عين البيضاء","حاسي بن عبد الله","سيدي خويلد","البرمة","انقوسة"],"وهران":["سيدي الشحمي","الكرمة","السانية","حاسي مفسوخ","قديل","بن فريحة","بئر الجير","حاسي بن عقبة","حاسي بونيف","أرزيو","سيدي بن يبقى","عين البية","بطيوة","مرسى الحجاج","عين الترك","وهران","العنصر","المرسى الكبير","بوسفر","بوفاتيس","البراية","وادي تليلات","طفراوي","عين الكرمة","بوتليليس","مسرغين"],"البيض":["البيض","رقاصة","الشقيق","الكاف الأحمر","بريزينة","غسول","كراكدة","بوقطب","الخيثر","توسمولين","بوعلام","سيدي سليمان","سيدي طيفور","ستيتن","سيدي عامر"],"إليزي":["برج عمر إدريس","دبداب","إن أمناس","إيليزي"],"برج بوعريريج":["الحمادية","العش","القصور","الرابطة","أولاد سيدي ابراهيم","عين تاغروت","تيكستار","بليمور","العناصر","غيلاسة","تقلعيت","برج الغدير","سيدي أمبارك","خليل","بئر قاصد علي","تفرق","الماين","جعافرة","القلة","ثنية النصر","الياشير","حسناوة","مجانة","المهير","المنصورة","حرازة","بن داود","عين تسرة","أولاد أبراهم","رأس الوادي","برج زمورة","أولاد دحمان","تسامرت","برج بوعريرج"],"بومرداس":["الخروبة","بوزقزة قدارة","أولاد هداج","بودواو","بودواو البحري","دلس","بن شود","أعفير","الثنية","بني عمران","عمال","سوق الحد","خميس الخشنة","الاربعطاش","أولاد موسى","حمادي","تيمزريت","زموري","لقاطة","جنات","برج منايل","يسر","شعبة العامر","سي مصطفى","أولاد عيسى","الناصرية","سيدي داود","بغلية","تاورقة","تيجلابين","بومرداس","قورصو"],"الطارف":["عين العسل","بوقوس","الطارف","الزيتونة","البسباس","زريزر","عصفور","عين الكرمة","بوحجار","حمام بني صالح","وادي الزيتون","بن مهيدي","بريحان","الشط","شبيطة مختار","شحاني","الذرعـان","العيون","القالة","السوارخ","رمل السوق","بوثلجة","الشافية","بحيرة الطيور"],"تندوف":["تندوف","أم العسل"],"تسمسيلت":["خميستي","العيون","ثنية الاحد","سيدي بوتوشنت","أولاد بسام","تيسمسيلت","سيدي العنتري","لرجام","الملعب","تملاحت","بني شعيب","بني لحسن","برج بونعامة","سيدي عابد","عماري","المعاصم","سيدي سليمان","بوقائد","الأزهرية","الأربعاء","اليوسفية","برج الأمير عبد القادر"],"الوادي":["دوار الماء","بن  قشة","الطالب العربي","العقلة","المقرن","سيدي عون","اميه وانسة","وادي العلندة","كوينين","الوادي","البياضة","النخلة","الرباح","قمار","ورماس","تغزوت","الحمراية","الرقيبة","الدبيلة","حساني عبد الكريم","حاسي خليفة","الطريفاوي"],"خنشلة":["خيران","جلال","الولجة","ششار","بابار","المحمل","أولاد رشاش","يابوس","شلية","بوحمامة","مصارة","خنشلة","قايس","الرميلة","تاوزيانت","بغاي","الحامة","انسيغة","طامزة","عين الطويلة","متوسة"],"سوق أهراس":["سوق أهراس","عين سلطان","سدراتة","خميسة","الحنانشة","المشروحة","عين الزانة","أولاد إدريس","ترقالت","أم العظايم","وادي الكبريت","تيفاش","الراقوبة","مداوروش","الدريعة","تاورة","الزعرورية","الحدادة","الخضارة","أولاد مومن","المراهنة","ويلان","سيدي فرج","بئر بوحوش","سافل الويدان","الزوابي"],"تيبازة":["حجوط","مراد","مناصر","الناظور","سيدي عامر","أغبال","قوراية","مسلمون","شرشال","حجرة النص","سيدي غيلاس","سيدي سميان","الداموس","الأرهاط","بني ميلك","فوكة","دواودة","عين تاقورايت","بوهارون","بواسماعيل","خميستي","أحمر العين","بورقيقة","سيدي راشد","الحطاطبة","الشعيبة","القليعة","تيبازة"],"ميلة":["مشيرة","التلاغمة","وادي سقان","العياضي برباس","عين البيضاء أحريش","تسالة لمطاعي","ترعي باينان","اعميرة اراس","تسدان حدادة","مينار زارزة","سيدي مروان","الشيقارة","حمالة","القرارم قوقة","تيبرقنت","الرواشد","دراحي بوصلاح","بوحاتم","زغاية","وادي النجاء","أحمد راشدي","تاجنانت","أولاد اخلوف","بن يحي عبد الرحمن","عين الملوك","وادي العثمانية","شلغوم العيد","عين التين","سيدي خليفة","ميلة","يحي بني قشة","فرجيوة"],"عين الدفلى":["خميس مليانة","سيدي الأخضر","عين البنيان","عين التركي","حمام ريغة","بوراشد","جليدة","جمعة أولاد الشيخ","الحسينية","بومدفع","عريب","العامرة","المخاطرية","العطاف","تبركانين","عين بويحيى","العبادية","تاشتة زقاغة","بربوش","جندل","وادي الشرفاء","بن علال","مليانة","عين الاشياخ","واد الجمعة","عين السلطان","الماين","الروينة","زدين","بئر ولد خليفة","برج الأمير خالد","طارق بن زياد","بطحية","بلعاص","الحسانية","عين الدفلى"],"النعامة":["تيوت","عين الصفراء","مغرار","جنين بورزق","عسلة","القصدير","مكمن بن عمار","المشرية","البيوض","عين بن خليل","النعامة","سفيسيفة"],"عين تموشنت":["سيدي بومدين","تامزورة","وادي الصباح","عين الأربعاء","شعبة اللحم","المالح","أولاد الكيحل","تارقة","شنتوف","الحساسنة","وادي برقش","حمام بوحجر","العامرية","حاسي الغلة","أولاد بوجمعة","المساعيد","بوزجار","أغلال","عين الكيحل","عين الطلبة","عقب الليل","بني صاف","سيدي صافي","الأمير عبد القادر","ولهاصة الغرابة","سيدي ورياش","سيدي بن عدة","عين تموشنت"],"غرداية":["ضاية بن ضحوة","المنصورة","العطف","بونورة","زلفانة","القرارة","سبسب","متليلي","بريان","غرداية"],"غليزان":["القطار","مازونة","أولاد يعيش","عمي موسى","بني درقن","دار بن عبد الله","زمورة","جديوية","حمري","أولاد سيدي الميهوب","بلعسل بوزقزة","المطمر","سيدي  خطاب","سيدي امحمد بن عودة","عين طارق","حد الشكالة","الولجة","عين الرحمة","القلعة","سيدي سعادة","يلل","سوق الحد","منداس","وادي السلام","سيدي لزرق","واريزان","مرجة سيدي عابد","وادي رهيو","لحلاف","بن داود","غليزان","الحاسي","سيدي أمحمد بن علي","مديونة","بني زنطيس","وادي الجمعة","الحمادنة","الرمكة"],"تيميمون":["تنركوك","قصر قدور","تيميمون","أولاد السعيد","المطارفة","أوقروت","طالمين","شروين","أولاد عيسى","دلدول"],"برج باجي مختار":["تيمياوين","برج باجي مختار"],"أولاد جلال":["رأس الميعاد","بسباس","سيدي  خالد","الدوسن","أولاد جلال","الشعيبة"],"بني عباس":["بني عباس","تامترت","إقلي","الواتة","أولاد خضير","القصابي","كرزاز","تيمودي","بن يخلف"],"عين صالح":["إينغر","عين صالح","فقارة الزوى"],"عين قزام":["تين زواتين","عين قزام"],"تقرت":["تماسين","بلدة اعمر","سيدي سليمان","المقارين","النزلة","تبسبست","تقرت","الزاوية العابدية","الطيبات","بن ناصر","المنقر","العالية","الحجيرة"],"جانت":["جانت","برج الحواس"],"المغير":["أم الطيور","المغير","سطيل","سيدي خليل","سيدي عمران","المرارة","جامعة","تندلة"],"المنيعة":["المنيعة","حاسي القارة","حاسي الفحل"],"أفلو":["أفلو","سبقاق","سيدي بوزيد","بريدة","الحاج المشري","تاويالة","قلتة سيدي سعد","عين سيدي علي","البيضاء","وادي مرة","وادي مزي","الغيشة"],"بريكة":["بريكة","بيطام","م دوكال","سقانة","تيلاطو","عبد القادر عزيز","جزار","أولاد عمار"],"القنطرة":["القنطرة","عين زعطوط","برانيس","الوتیة","جمورة"],"بئر العاتر":["بئر العاتر","نقرين","العقلة المالحة","فركان"],"العريشة":["العريشة","الگور","سيدي جيلالي","البويهي"],"قصر الشلالة":["قصر الشلالة","زمالة الأمير عبد القادر","حمادية","الرشايقة","سرغين","بوغارة"],"عين وسارة":["عين وسارة","الخميس","البيرين","بويرة الأحداب","سيدي لخضر","حاسي فدول","عين فكة","حاضرة","قرنيني","بنهار"],"مسعد":["مسعد","سلمانة","دلدول","فيض البطمة","أم العظام","عمورة","سد الرحال","قطارة"],"قصر البخاري":["قصر البخاري","أولاد معرف","سيدي دامد","عين بوسيف","الكاف الأحمر","عين اقصير","الدراق","بوطاط","شلالة العذاورة","بوغار","أولاد عنتر","العوينات","عزيز","شهبونية","شنيقل","أم الجليل","مفاتحة","بوقزول","السناقصة","أولاد هلال","تفراوت"],"بوسعادة":["بوسعادة","أولاد سيدي ابراهيم","سيدي عامر","تامسة","خوبانة","مصيف","أولاد سلامة","بن سرور","الحمادين","الهامل","الزرق","محمد بودياف","بنزو","بئر فضة","عين فارس","سيدي امحمد","مضاء","عين الملح","مدجيدل","سليم","عين الرش","أولتام","جبل مسعد"],"الأبيض سيدي الشيخ":["الأبيض سيدي الشيخ","عين العراك","أربوات","البنود","بوسمغون","الشلالة","المحرة"]};
const coords = [[27.87,-0.29],[36.16,1.33],[33.8,2.88],[35.88,7.11],[35.56,6.17],[36.75,5.08],[34.85,5.73],[31.62,-2.22],[36.47,2.83],[36.37,3.9],[22.79,5.52],[35.4,8.12],[34.88,-1.32],[35.37,1.32],[36.71,4.05],[36.75,3.06],[34.67,3.26],[36.82,5.77],[36.19,5.41],[34.83,0.15],[36.88,6.91],[35.19,-0.63],[36.9,7.77],[36.46,7.43],[36.37,6.61],[36.26,2.75],[35.93,0.09],[35.7,4.54],[35.4,0.14],[31.95,5.32],[35.7,-0.63],[33.68,1.02],[26.51,8.48],[36.07,4.76],[36.76,3.48],[36.77,8.31],[27.67,-8.15],[35.61,1.81],[33.37,6.86],[35.43,7.14],[36.29,7.95],[36.59,2.45],[36.45,6.26],[36.26,1.97],[33.27,-0.31],[35.3,-1.14],[32.49,3.67],[35.74,0.56],[29.26,0.24],[21.33,0.95],[34.43,5.07],[30.13,-2.17],[27.2,2.48],[19.57,5.77],[33.1,6.06],[24.55,9.48],[33.95,5.92],[30.58,2.88],[34.11,2.1],[35.39,5.37],[35.21,5.7],[34.74,8.06],[34.22,-1.27],[35.22,2.32],[35.45,2.9],[34.16,3.5],[35.89,2.75],[35.21,4.18],[32.89,0.54]];
const types = ["مواد غذائية","منتجات فلاحية","مواد بناء","أثاث وأغراض شخصية","بضائع عامة"];
const truckTypes = ['شاحنة بشباك أو مفتوحة', 'مغطاة أو مشمعة', 'مغلقة (فورغو)', 'مبردة أو مجمدة', 'صهريج', 'قلابة', 'حاويات', 'نقل سيارات', 'نقل مواشي', 'معدات ثقيلة', 'مزودة برافعة', 'جر وإنقاذ', 'نوع آخر'];
const truckIcons = ['🛻', '⛺', '🚚', '❄️', '🛢️', '🪨', '📦', '🚗', '🐄', '🚜', '🏗️', '🛠️', '➕'];
const statusText = {'open': 'مفتوح للعروض', 'accepted': 'تم تأكيد الطلب', 'picked': 'في الطريق', 'delivered': 'تم التسليم', 'cancelled': 'ملغى'};
const navy = Color(0xFF0B3A9E);
const brand = Color(0xFF1550C8);
const ink = Color(0xFF0F2547);
const muted = Color(0xFF5A6B8C);
const line = Color(0xFFD9E4F5);
const amber = Color(0xFFF5A524);
const pageBg = Color(0xFFE9F0FD);
const blue = LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF0B3A9E), Color(0xFF2A7BF0)]);
const softShadow = [BoxShadow(color: Color(0x1A0B3A9E), blurRadius: 24, offset: Offset(0, 8))];
final truckImg = base64Decode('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');
final logoImg = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAMAAAADACAIAAADdvvtQAAAWfmNhQlgAABZ+anVtYgAAAB5qdW1kYzJwYQARABCAAACqADibcQNjMnBhAAAAFlhqdW1iAAAAR2p1bWRjMm1hABEAEIAAAKoAOJtxA3VybjpjMnBhOmQ1YzMyNjVjLWZjMjgtNGNjZi1hZWNlLWUzNGZiOGI1MjJkOQAAAAOTanVtYgAAAClqdW1kYzJhcwARABCAAACqADibcQNjMnBhLmFzc2VydGlvbnMAAAAAuGp1bWIAAABEanVtZGNib3IAEQAQgAAAqgA4m3ETYzJwYS5pbmdyZWRpZW50LnYzAAAAABhjMnNoRRLYPKC4QdkCYjVCw2lnfwAAAGxjYm9yo2lkYzpmb3JtYXRpaW1hZ2UvcG5namluc3RhbmNlSUR4LHhtcDppaWQ6MGNmY2E2NjEtNGNjNC00NTExLWEzNWQtNjFmZGU2M2VjYTYzbHJlbGF0aW9uc2hpcGhwYXJlbnRPZgAAAeJqdW1iAAAAQWp1bWRjYm9yABEAEIAAAKoAOJtxE2MycGEuYWN0aW9ucy52MgAAAAAYYzJzaMu3fx7LcJDj65/2DjwBtZoAAAGZY2JvcqJnYWN0aW9uc4KiZmFjdGlvbmtjMnBhLm9wZW5lZGpwYXJhbWV0ZXJzoWtpbmdyZWRpZW50c4GiY3VybHgtc2VsZiNqdW1iZj1jMnBhLmFzc2VydGlvbnMvYzJwYS5pbmdyZWRpZW50LnYzZGhhc2hYIGbLmEP3yJJlAS2zVveUJJoQ2tik2+834XAbMtqVQh12pGZhY3Rpb254HWNvbS5hbnRocm9waWMuY2xhdWRlLnByb3ZpZGVkanBhcmFtZXRlcnOheB9jb20uYW50aHJvcGljLm9yaWdpbi1jb25maWRlbmNlZ3Vua25vd25rZGVzY3JpcHRpb254ZkNsYXVkZSBwcm92aWRlZCB0aGlzIGZpbGUgYXQgdGhlIHJlcXVlc3Qgb2YgYSB1c2VyIGFuZCBtYXkgaGF2ZSBjcmVhdGVkIG9yIG1vZGlmaWVkIHRoZSBmaWxlIGNvbnRlbnRzLm1zb2Z0d2FyZUFnZW50oWRuYW1lZkNsYXVkZXJhbGxBY3Rpb25zSW5jbHVkZWT1AAAAyGp1bWIAAABAanVtZGNib3IAEQAQgAAAqgA4m3ETYzJwYS5oYXNoLmRhdGEAAAAAGGMyc2gdxH10MsEDKB/1m6b8bIeyAAAAgGNib3KlY2FsZ2ZzaGEyNTZjcGFkTQAAAAAAAAAAAAAAAABkaGFzaFggseFfeaVFwe2f8z+AKMRQm8IYTLsiTuQLwhoLMpu7g61kbmFtZW5qdW1iZiBtYW5pZmVzdGpleGNsdXNpb25zgaJlc3RhcnQYIWZsZW5ndGgZFooAAAI+anVtYgAAACdqdW1kYzJjbAARABCAAACqADibcQNjMnBhLmNsYWltLnYyAAAAAg9jYm9ypWNhbGdmc2hhMjU2aXNpZ25hdHVyZXhNc2VsZiNqdW1iZj0vYzJwYS91cm46YzJwYTpkNWMzMjY1Yy1mYzI4LTRjY2YtYWVjZS1lMzRmYjhiNTIyZDkvYzJwYS5zaWduYXR1cmVqaW5zdGFuY2VJRHgseG1wOmlpZDoxYjE5YjU3OS1hMjgwLTRlMTctYjQ5MS02ZDYxYzNiYjA0ODByY3JlYXRlZF9hc3NlcnRpb25zg6JjdXJseC1zZWxmI2p1bWJmPWMycGEuYXNzZXJ0aW9ucy9jMnBhLmluZ3JlZGllbnQudjNkaGFzaFggZsuYQ/fIkmUBLbNW95QkmhDa2KTb7zfhcBsy2pVCHXaiY3VybHgqc2VsZiNqdW1iZj1jMnBhLmFzc2VydGlvbnMvYzJwYS5hY3Rpb25zLnYyZGhhc2hYIEgyxAUFSANjVeFu6uABBEKjWbOmPWXZTpqgc0eBzBesomN1cmx4KXNlbGYjanVtYmY9YzJwYS5hc3NlcnRpb25zL2MycGEuaGFzaC5kYXRhZGhhc2hYILcpX7yexgbC5AKzEtK7CXr2p5qoWHbSu6D++VFw5PPbdGNsYWltX2dlbmVyYXRvcl9pbmZvo2RuYW1lb0FudGhyb3BpYyBGaWxlc2d2ZXJzaW9uZTEuMC4wa3NwZWNWZXJzaW9uZTIuNC4wAAAQOGp1bWIAAAAoanVtZGMyY3MAEQAQgAAAqgA4m3EDYzJwYS5zaWduYXR1cmUAAAAQCGNib3LShFkCEqIBJhghWQIKMIICBjCCAY2gAwIBAgIUQOWgCu7COdC+uIP6BkIFPWdVEwAwCgYIKoZIzj0EAwMwSTEXMBUGA1UEChMOQW50aHJvcGljLCBQQkMxLjAsBgNVBAMTJUFudGhyb3BpYyBDb250ZW50IENyZWRlbnRpYWxzIFJvb3QgQ0EwHhcNMjYwODA3MTg0MzU2WhcNMjgwODA2MTk0MzU2WjBEMRcwFQYDVQQKEw5BbnRocm9waWMsIFBCQzEpMCcGA1UEAxMgQW50aHJvcGljIENsYXVkZSBDb250ZW50IFNpZ25pbmcwWTATBgcqhkjOPQIBBggqhkjOPQMBBwNCAASYegpry1AYBRTVNL1CpTlbROnY3dey+UrsF9C3phYrATN3ZHf93Mo8RQN0KOUuOn19P4oWNFWe5n2/She9N7eTo1gwVjAOBgNVHQ8BAf8EBAMCB4AwFQYDVR0lBA4wDAYKKwYBBAGD6F4CATAMBgNVHRMBAf8EAjAAMB8GA1UdIwQYMBaAFM5R4gSBTmRbI/jjxM+aPpzB11zCMAoGCCqGSM49BAMDA2cAMGQCMDFzHRSeAXrSy1WOzkbhPZ6Km2wGTmZ/2gK18k8BQGXyqz88Rdrz6CTX9flAnYNVxgIwcF9c3fVhqmJKpi+UhasNUMko69cyX6STPfta3Q8EjyzDjzoyrol46FP6VFHhvUcJoWNwYWRZDZ4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD2WEBU/KQavNwcHW6Xs2Sozx/r8X8SzxzBJHCl4rY3PhE+6o0N0Z/QHDSZwyxKN7YKWxoGtIZdOemVE609kRgVfnRPPLtXCQAASqtJREFUeJztvXecXMWx9/2r6j5n4uZVzhIggQgi5xxMMphkwDbgACY74oBzwDlxnQ3XNtgXMJgkcjYgEYQQEihnlFdp8+7MnNNd9f5xZlbC9r3PfRhAej7vfFmk3dXs7ITfqa6u1KSqqFHj7cI7+gHU+H+bmoBqVEVNQDWqoiagGlVRE1CNqqgJqEZV1ARUoypqAqpRFTUB1aiKmoBqVEVNQDWqoiagGlVRE1CNqqgJqEZV1ARUoypqAqpRFTUB1aiKmoBqVEVNQDWqoiagGlVRE1CNqqgJqEZV1ARUoypqAqpRFTUB1aiKmoBqVEVNQDWqoiagGlVRE1CNqqgJqEZV1ARUoypqAqpRFTUB1aiKmoBqVEVNQDWqoiagGlVRE1CNqqgJqEZV1ARUoypqAqpRFTUB1aiKmoBqVEVNQDWqoiagGlVRE1CNqqgJqEZV1ARUoypqAqpRFTUB1aiKmoBqVEVNQDWqwu7oB/DPiCgz3f/C+h/915J0Lk9MMIESA1AybIhMIGAiQmhhWAmwzMwwpMTE5C0bNggEVpkIIREzEYriDhwqNxzalFYSKBO9R89IlYle7oi+Nb9fbAAR8tY7UVWK1ETiY1YncIqY4LyKUOwp9hp7OBEXIYrYiUhJI6exg8YGzjunLiaJnZPhzXTzDac11mVU8V49rTI7nYASHpmx8eXZDo0RwDAAW5CBNWBCwGALJrCBtWCGtTCMwMAwrEEIGEYKsAIGLGAZVhBmn99a0KDrJwc0kKjSe/RSKwjwz7SXHt+aQhjAEzyV5VIilAQlIFZEhJIi8og9ohilCJGWv+8IkSB2cBEiBynBFeBjuBjq0NWz/wH1uVwKAN5b9WBnE5ACzFTw8trSfs4bmzICAzZkLNioMWCoZWKGYWVD5c9JA9bAkGGyrBZkGYEiYBhSC2aChVpoOvfzBX1k+340JUMK4F2/XhVgwMPM6lC2NiTjmKBChuBJDciSeiiIlVQFYIiHBdQQMbEqWTKi5JUtGYUh9aLOkwc8GeW4n44+YEzA7L0Y8177JDuZgFSJaNXGwpL1/Woy3kNZIQpWJggUIAgpESkNHFcuICRfKLR8c5BCy3+qEABSVVYxmdzP5vVlTOG7e+VEoaB3+yUnwqbYz+tgEeNERZRE1IE8qZKoQEm9qicSqBdS1bc8foEqlFRBSgSokoKhBIEXiMEhU4Ylv+pdfir/hp3LiU4OsZ+/vLOny7E1CoUCREoAKUhBBCIiBij5XInUEBlDzEpQgpIqqRJApICSKldecwAqJp37wXzcsKifqfzuvJvPCADmdERvdjMLiVN2qg4akzpAhARQghAJkQd5EMoflT9UARAnH0oEIsAATETOa31DZs+Jg5ObvPfsXAJKDMnL87YiMsnLQRUqn/O26yz5mnngBlr59r+5W0rsUyIsoXTum3PlB0tLhqGKd09CyT3P3IyoaIxTOEKsiEGO1IFiIsfkhUVJVES3B0DyV+WqISLQtpeEmAmR7DYuN25EHfTfPfF3n51IQAplo7H4GfM7kQogUn6xQJUlSUFghpKAt1mgys8rEUFBUEq+LtsWTuwSwMlujghMSpnct+bGP1nRzwwRqayB7+xTUoIKMHt9hBiImCKII3LEntiROohTFUCgoipKiuRPiJLX8nKlpKqk0O0eYfm1cLr3pCFpa73IDpDPziUgVYJZubE4f1UvAhKV7f5tu9sl61SiFOhbbrbtJgM/p4ryTSnxj0TLayGRT+W/Olt+uaLfMPnkWn9Hn5EATLKx5OZu8lCjkdcYcIADYmgMjQFHGkMd1CmJwAuJJgaJpCwg1bdYSUWytCfXU3zg5MHv6KP+v2NnEpAAwPyVXe0dag1pcklK8p5XTLoX7wVa/kcVQfJvIgNfVhzqxAwhEQ1U4ZW8qqh4r6LkwEqSyl33hv52ZcESicg76w+JKkDzNrt17SF7o7HACZxqDIm0rCQHxIRY4ZS8wHt4L95jO9GoClTKykkuCgUA7yWoowMmD8a/XbjfE3YiASXMWbgFzjOUFVAh9VABiaqo91CQaNlp0LJNr5h9ZQErIIAASuqJhFiIPFg4sTysRMoiKiLwsAoJsl+YFd/0Zp9hEvXvpIRUAZrdFheLzA4aEZKPWNUpOcApbftwJB4qKgKoQLzEql7FQzypQIVUoEoAExkicX78sPpdRzcAuoP0szNt45nJAy/MbYdlVNaTxO4g8ZhZiEWJk9icqCa3EFHm5Iotm3sRUYEyVElVGSySiIsT/SVOkYgIEAgVgvpPv9JDKFw2NuNVDaj6xUwBZijwylqBhoh9Em9QVQjIMRTwUAc4hRM4UfHkBKJwyl5ElJyqFxUhHYhbJPegYIPI7TNxWEM2FHFMO+at3FkEpAoi2tjev+DNHthAVLHNOUaiDIAAocpePdEOERGUVFS5YpNIFSTlTTxpsoxtW9RUFApWViIInMIyIlt/7YxukcLl47PeK5l3YFPMxBsL8exVCg1Rku2de/IqovAKJ/Ci3sN7OAcvUIF6iHDi6KiAAFXxDt5DhMv+tkCKB+zRDECUeAetJTuLgETVEM1b1rlxS8Gk07qdgLaDkv8Ty0PJiwsiCFD+LomyEJhUFA6qapgqyxxUlECaBCIFaqgcMXJiwCWb/+zLvUD/5eMzTpSqy5Yll8T8jX7dFuIM4IkUIDDIi6gXeECUnBdf8Z0VSJw658U5Fg/nIWISw6qiKqSa+EPel2wYHLzXEAC8Q0JAAHYeASVe4SuL26XINgvRSgyOymvT9hurckRHFUQDK1f5X1XhfBJ3A0GZNAYAUrBVEUCSgAqVnW4D4sTGOUu2ZOo+9UIXRC/fJecVXMVSljy8mauKpZIJrJeKbyWqQKIYlC2QeHhhBRInWh28kNdEVSSqzsP7SlSiHKf2kY5osbuPacS7n5D5H9gpBJS4CwBmzm2DYUBQDhgKiEACUlWBGGIVccoA2YopgikbICEmEAmIPJSJlNUTJT62kHpWeGIhJVEiUrWe1QDGVN4AC3XU8OnnOsXplZOy3hObstn7v4WJFDpzWYQ4rZGrXA2JT1bZVzohJwRPgHoPH8EL1JMKiRf1UK/ioA4Ss/flYJGqQYxCNPmAxtamtL53eeF/w04hoCSKurUvnru8B9ao6MDuMIklYsB5UKUkP+aVoEQYCJWg7CkpgRSAFyKQZXgiZoBUSJWIAU4yAuyhwsrQSgyOCGIIJdv42Wc7GYXLJ5Xt0P/9EwIRthb93DUCFY09NMmrJm60lHcGTuA8qbCqOqfew1V2W6IsUOdZVEWTpQ2qqh6IlQRRcd/dGgnwotuugPecnUJAImIML1zRsbataGxdeUkiARgK3m6BglbSid4lb5KSgQgxQQWVH6IkUJ0sCmTUERRkAEdggFWNlh0SVqXkCk4kyKpqoJFpuPapbtLeT+6ed+IN/1+tZioCw7SkLV61xREDkQMplJCENCEDYa3y8iRCXgBPoipevVfvSTwpIALvWL1AFWIYpEpeOeUP2XswkjiGyj9bSdru/3eTnUJACgF45ry2uC8KWtSXYx5U2X+BRIkhSOKErInX7J0yQxmQJDVNBDCpCEjARpUgpF5ECQJWJcMQhSnn7xkMKadlyy+1QpVBsApvGj7zRBdR32WTMrHAMuh/HatOwtovLe4pdaltEPGOmCtB8eTXCAD1Qk5UvPokxuPhVX2s3hsRQBiiFAv52Csih6gkcYyoD8W+oL60x26tqsKURBG38xK3PQpJ4mXlbOG7sNTtFAIiYgCvzN8CDpQ8ynnzMuWQrKokEqnkF1lJkxwkV/xoVQJjO+eaCOTBZY+cyhlH5aQmQkW3z31v+3WAKJhQ4sZPPdTtXOHKPXMiAOn/xg4piEgBvLq0BKfkSlAD2raJp4FosvdwXtWzJokLYVGIek+uBEQRol64GCy5HAYPCUYPzo1oNaOHjBrSmt1tdN0uwxsBECF2WixFxSgWURBZy+mUTYeBIfNPkhEvCk1y0NW+bQB2BgGpwjD3FuPXl7QjDJD4IwwiEhURJS4Xc5BaCIOU4JhYAPKi8GrSpCBRkAKewFpeJqCGiUmFwAQPFoGBKJEysxAIlez+toyaohxHFGWKSzb3uQd6rfRctned82L+N+6GqmHqKLrXV/SCMxo7EkdESdxfVRWevEIB9iRkBOLVxTGKRZQc4ILQjxlsdh2d231U05Rd6iaMqBvcnEoHvtBf3LK5e+OWnjXrtjzx+Lzf/35jV28kHuJd5D28ywQmSIXpbJhNh435bH1jdnBTftzoQWNGt44c3TK8Jc/bKs7UeeGqlbQzCEiJaOmarjc39FFYn0SAyrmvirlP3lAiTuKCZd85cSNix+Q4bYUql7WocrJ1E4FCmAxrea+rKBupcqZfKSnT+jcvoioBxsBHpu7q+3ti13vVfnkvYP4/WKFkyVi8rvjm2j5jjRahxEkkk9kwVMUlxRveCUoOcQkoDW9N77abOWLPwQft3rTryOyw5qDY379uffu8BavvnrZm/pK2pavWb97SZ0zY0pxpbsi1NuZHDW+aPCnHJk2EOC719kfdvcX+ou/v61/d1r6g0Fbsj/v6iiBrUtlsJhg9tH7irkMOmDLmkCnj9hg/yBpT/du3MwgIAGYv2lzoUdtE2+XEdaCOZ+C2AJKVCJI4yWCQliJh4mxGyouDEpA4Nwwg2dIoSVJcr8RJepIg5Yg2iPSfPE6pPDIWtoA3+c/c28+u94qD8iKK/zHGmGh/5sLO/k5vG4uiBDZMIDJQiWNBoeSjGByNHIwpe2WP3X/4IXs0TR6dyQbYsLF95qzlv7l/wUuvrl60pK2/FLU0Z8eNHDxlz9EnHbf3oJZ8LpeKXLx+Q/f6tra2zd2L39iwYXNn2/r2no4ueEGQhs3AEHxx7z3GnnHqnnWZlKOwrz/esKFr3bqtL81Y9cK0Rb9iHjG08dCDRp12wpSJE4Zm0uHbfvt2vICSAO1rC7dUqmcSd6+ckqCBSgxVFQGXNzJA2R8CCCRaiMkYpNNJRqO841GQQFkgRMSJqgS+skqSMmE7c0KVyliiARuIpOqUoM7mP3Xv5pL4Tx9S70TMf2/6E3s2a3E7eWecJzaINHYOUR/UN7fSvpMy79tv8JF7N08en0sRlq9se37GzF/+x/IZry5/c83WMAwmjht02AETrvzYcRPGDs6n05s7uucvXzt/+ZuLn1i/en3nho3dvidGXzeYUN9qMnzI5BH77X3Q6JHD8+n0I8+98eT0JWoHrWjr7np0RikWF7u6AC3NmdYhrbvsPSJsbMpmsunQeuZFazobmrLjhre+7bdvBwtIAWaOvbw2fzOs/bc1OUQQVVawqHpSFt3ON1T1gBpR6W4nbpJURisVQkkmicsxJQFTpR4CXMmoQSpOEJUL1pRIy7UAAFTUJ6krJu9s8xf+3q7a/ZlDG7wo/zs7pElfQCxzl3apUqmzBz5G2uw+Kn3M/s2nHDLkyMkNjSE2dvQ8+9KSX/16ztMvLt64emuYSU3Za+wFZx9x5AETdhnXEjssX7lu1tzldzw6c/6S9Rs3tWufBxmEBi6GkbETBx2yz2HWmKlPz4pK0aTdxg8a3PKPl5csXr5p9YZNcXcBqWKuKRjc1LjfgXs3jBnqm5qosSmbTTVn7Ii61IR6O7oh1TJg6auAKgHyHUPSM7VsXeeBH7q3K8qaIABZNYbYgoywJTZkrJBhtspMMGq4vItgUlERIQiDxDuxoR081FliCLGpGCoGA0TK8GXpKIjARlE2TKhk/Ae2ZJWogIoXACRK6ggs3nBx6w/OTV93dIsXz/+6zRFlppcWbDrs40+n8g2HTak//dBhxx44fK/RGVF5dc6Kh55e9OBT8+YtXEOG9po48tTj9j7+qN12Gz8sLkTzl655Ye7q6TOXL1y8pmNrN0QR5KAOcUT5rLGBkcL5J+173ukHpjLh6jWbZsxed+/jr3YX4rgvQk8fyKIx3GeXluOP2mP85PEYMmq9aVzvyPloXJ73brF7NgWjckGu7EcrpGzvq9nd72ABeVHDNPW5FR/49D+CfE4oILLKhqwFjBhLbGGMEhFbZUswYFZO6oETeyKkIgDESVzkTJ0ZMsYn1WLJxnmgYppVuLyWDRQlDjwS5SSvjyQEkIiIFJpUu4pQ2UknEUKx64dnpb94You8NeeqCi9C0BkLNs1e3nnG0RNGNYXtPcVHn5t/z0OznnlhcVdnYfjI1uMO2/XMk/Y9eL/xmbRdvnzj9Jnzn3hh6Yx5b3Zt6YEGyKTBitgjimDiSWMH7TJuxKz5azZ2Fg38HuObhg9tnv3G2raNHQDDpBEXw3o+bO9xpx6/37777eKahkzrTP1jRaHfR1MGmZNG2yNGhKOzA15OuemD3oGKlcrdvRP38zbx3htjvnLj9B/cvCDV1OKgYKtJIxgZZVvuCCMGWzIBEYGMMhGSxp6klkNFhL0XX/IusnWtPGxsTFHiGZuKiRZWIYIxRJWYNpW1B4CYE5OT+D+JF5ZEB5ICnHIfmYpRiIfv6/rmBzLfOHOoJrldASBmu33NsnXtf3/49XsefvW1eatA9rAp4848aa9TTth7zLDm9q6+6a8tfuwfc19+beWyNZ0oxghDSmdtkCzTcV3W7Dqy6ZRj9jru8N1bm+qXrlz3oz88+dKslUE6XYpLiATGwpUolEP33OXsU/Y64og9TMvwp9cG9yzuW9FZGlvnPrxn+oyJ+QlZBrgc/QGDlN8x5ZTZkT6QqjKpALMWbYFhRdLSIlAiFRBpkhVCuYKsHCpkIiEikoF4XFI2pkIgBsmmtSY0wZCRvlQk1m2JfIUakPPJV8l3K9YcEE/Eb60+1kpxoxIltRYCFQipiHj+5k1tWzZv/fHFu6bDAIYA40RnzF3z4FNzH3z89QUL19U1Npx01MQvXX7ikQdPqq9PL1q69sEnZz383PzXF67t7SiBGNlUqq5BM1FUKDBUhcR7V+o77PA9b/jc2R0dfX97aOZjz89dvnw9gmw6k469IgLEjRrVcO5Jh59z6v5jdxvz2tbgJ3OKDy3qFu/O2if87lH1x460YSXmJADTQPTnnU9s7EgLlDhAbZ39B3/wztVb1aTTSoZMoDDEBmzAAdho2RMKlEzSzKIgZk4KrgiAVAqyfCReGMIrnw0n7h9NOgl9XQIdWKt80iq0XTyZtl9/EoFWBFcJB0i5bE1VHVy/Q7EbiMYN9qcdPOicQ5qO2aO+6PwLr664+7E5j/9j0ao3N48c0XL6Cfuce8aUAyePVkMzZi+f+vjMJ19cunjlZhQcwtBm06nARtC4rw89PfWt+ZFDG9a2dRcdiRIgPo7qcmF3dz+KivpsKp2OSiXtKwYZPe6g3T5+3mFHH7VXf1h39/zod9M7Vm7wLUNTH9kvvHRKuGdjABBUnBLTOxVt/p/YwRYIRCvXdW1o72eThxCxQgXMCi2njhIDk9QcgsqpB4KWIzgDlqn8F0FYnHStKT4/N9M0ptA8gUq9iTgYYAXKu47yDyR3UU5yabmTMUnwExwLAyqqLvLojSHF0UPlpKOzHzxyzFGT8ynoK6+vvOpbTz/45Btr12zebcLQ80494IL377/P7oM7e4vPzlh25Tf+69kZi9du6IFXBIFNZU1GnBpXKLiuAmUz+00aet5JJ37wjMOGDWn41Z+f/9FNj3b2xWQtm6An8umGJq7n/t6+UkfnsFGt51905KXnHrjLbmNmr5fPP9l+7+yeQpQZOTL4/jmZi/fKjMhagEQUBCK271WBxw7dxqsCmDFnbdwbB00s8ICFesBWttuaVB5ioIxqW2C68lYLIIKKkgREUS8pfLG7+MyN6ZO/XMwOQ9SflOBQJSc+8AC2BYEUKpLsw1QFIiyISjH6YkhfawuddETDRSeOOXav+hTw/Ksrrv3ygw8+ubhtS9eUPUZeduHR55yy1+QJLZvaC09Mn/ud3z4wbeabWzd1gxmZVFiXJ8B5r+K9V4N417HZ9x128IfOOfygvcb09/vbpz5/29RXXl+6ubvoYCzDkzEqXOzoQ4oO22/MZecfft4pU4Js9r55fVfe+OaLG9LeNEwYwlccGn5k73Bo2gDsRYnwXtict7IjBZQ815lzt0JNpYisUkU/UIio5UVl+6V24HMt94chaXxRVUApKmpcoEzab10bPfenzPFXFzgH78uGRysRHiSl0pRsS8R7UiVSInEevt+jr78u7w+fkrnoxFGnHzqo3mDOwjVfueGZvz3y+voNvZPGt159yeHnn3ngrmMa2zr6Hp+24Pqf3jPt1WWd7f2gAOkw1VBHbEAkKqpR0qAszg1pzn3u0tM/fOYh8xav/uT1f37wH4va1mxBwJTJBoEhQqmk6O6pa8qd+v79r7no8CMOmtgR4w/Ttt4ybfPcjno0j6HiyvcNX//ny/celrZJSQiRN/wO5CXeBjvMB0pS5v1Ff/CH/jJvSSnMp7wacEDGJBsxsFEKKNmIEYONcJD0Mm9fwqlSaeoUB+eIONi8rLj8YUuewHGpP73bsXz4xwuOmYukCl8uLxIoedFKpQeTqGhc8igUmN2Bk4IPHzf07MMGjajnFWu33nrXjDumvrH0zU0Tdhn64TP3+9BZ+00c1bylu/jA03Pueey1F15b1dXeB2LKpKw1DCIwVEqlWIsx4OAcMpbDIGkFYHGDmrObNne6/hj19WEqYCL1KBWKiEojRg/50On7XnnhkeNGD17Z7X/z+Ka/vRqv669DQ0NW2sJlczqfffTHXz/xC9eeEcVi7XtvdN7CDrNASQ512dqOlWu6KZUV0XL6QbGtzJkqPe1JpwUGqp8V5WyHQpSS/LYoBIbU929mVWUiVZvKREueTeWa0/ufXyp6Ig+48jUjQk4Sj9rH3vVHiAtjh+CMk5s/euKwfUdnO3r77npgxp/uevmVuasGt9RdcNpBd57/iX0nDeqN3BPPLfj6j+95+pXl7Zt7YCyy6VRjPZRUPECx99LXAxePHFZ/8gcOOPHIPRYuXXPnI28sWd1OhpKLYf3Wkknl01kDQiwa9UZAac/Joy49+5CPnndoQz736vrCd25Zde8c7ZY8mofkeIsufCx+Y3qxux2RjN9lrCoMv51qyXeWHSkggF5ftKGvu2QbsskEAVT25OWOUhZSDxCSQlTxoKRNh5NAasWW+HKnr4/ZsjWFXu9sGIrzpMqpdOmNB1L5Jrvr+1xfL5lkY8VGREV8MUapVJfXYw/NXHLChNMObE5BHn528de/8+KT05aE1px+4j4/vP6sYw8eC+DpF5d87PrHH3thcdvadhBTOp2ub1AiEZXYARpHMYqldF14yIFjLj7r4HNOP6g+l+7qLZaKLp9ZAlVik5QIBKkUEZe8055+BHTUQROu/PDRF7x/f4CeXtLzq8fefHQRIq43rfm6Uqef/Uhx0UvS3cUmpZmWbINMmtBaZQT5nWKHCSh57i+/tgZeqFxEnKynQsrJkB/1npIKQQ2gCnFkSdVAhMrtDUn23bNXqHjRpqD4859ceP1nV69f22HT8B4AyKA44/Zs2KDD95OoZMjEzsd9RUhxn7HmouMHn3fc8NF1tGhF21e/N/W/Hnh1U3vp0P3G3/yTC887eUomxNylG6//2X33PDl/6fKt8A6ZVNBQRwpR8RKj4udbkYkj604/7uCPfOCwKXuMAfDq6yv+dOf0e5+ctbGtH5nAptPlWjgLF6n29YXZ4LST9rrqkmNOOGIPAPe82vHrJzc/v5LFDg4a03VRu8x5rLBwlnR1IExRrgkwGmPo0PyIYS3Yce3M27NjBJTkUJ3o7AVbEGRI4ZHkCipJTQglbcrbdmNJqhMV13mbK80CeGES7/3gvLvolInZ+LJzz/8WIc8kAMAhuyh69bbwmJa+cJRv31SXL510SP6Tp40+aa+6yMV3TJ3x61unvTpn3ejRLZddeOSl5x88ZlhDe0/x1num/fWBl2fMW+f7YqQzQT7LJN5LkiBTVYYDABA7veSsw75yzUljhjXE3v/1/pduvWva9FdXlvodcinb3KTkWIiMKRUjdJeaWlIfOH3/qz583AH7jFHg1he3/P6Z9pdXWGRaw8F1Yd8GmTOzsPwN6enUMG/qhihUSNkEKLmRI1vr8yns0GaMAXaQgESJae2m7iWrtyIIRTwxkXglTUa7CQTiGZQUqApVOtuRtAKWq0Mrd+aJPAMoFHcb06iq55xx6Gc/d/4vfvT3VEuj946NCqfizWvjp26aeMFlF7x/6MdPHDa6gRcsW3/l1x++/f45pUJ08jF7fPf2s08+YgKAZ15Z+s1f3PPQswu3bu0FBzabSjekoN5LzCAiLUUOAKdYxLCIAmpw16MzZsx8Y+89RsxetHbe/HUwaZPPhBlSUVUhtlEUo9A7fHj+go8cd8WHj9513OCi6k3PtP3hqa7X1qaQbw2H1IXxJnn9+cLiOdLThTBFda1MoST7UrJkLaiw67jBTBCvvOOaMQbYQQJSBWjhik3t7UWbTiVT3kACmPLGsKKQpA+8PN+OymXRSSsgbRceYhGFwkV7jK0jIufi733jktmzlz77zBumPhu195tseMxJB1x76akfOHt/ht7z+JwP/eG5F15ZMWps0+evOuGKDx0xuCG9paPvJzc/eseDM2cv3AgnlMmm6vKqqiKiSfOwFPpKiAuDhjTGpbizvQfpNAdhki/pLMSdKwqvL9yCNFKNzQqIiiqR4bi/iDgeO6b5o2cfe8WHjh7S2tAV642PrP/T831z1xlkW8ORuaDYIW88X1w+x/f0IpXmfCuYwSnlQAnMpLAwBtbvtssQVOJgO5wd5QMpgFmvr9MSTJbcwJ7rLTdIqlNB8JDEGaJyY7MrN+IoFElHsKrCg2Xy+CYAqpRJmZt+++kjTriuq7Nw8aUnXn3lGfvvPaGzL/7Br5743X+9sG5T+7FHTn7otqtOO3oSgJmzl19/xzMPPL9wy4YepAObTVsiOJVYhIXYxE60uw+WDpg8/LxT9z/r1ANTgX3p1RW/uuWZl+auMGEGopYNZQzlCQIRT8zEHBdKiONJuw79+AcPu+y8Ixsbspv73U+nrrt5eu+SdYL8oPSwLJV6de60wvKX0dWJME35RlAgasgEMGkYW56ZRUYNI6O7jmsG8O537Pyv2DECKvehzlmPgdGZlbomBlDuekn6UEghCkflavhyncXABVie/wK42DfUYd/dWwEYa733u44d+ui938nn0rtNGL5gWduHrrn574/MCdPpi8857DMfP3riuFbncdvUl/541/TpM5bHpQi5XKqxHhARSQK7MHBFRX9HviE8+ZR9LjrniJOO3isdMIBX5ix7aea8DZt6yIQV9aso4GGZYGxUiBEV99x9+FUfOeaj5xyaSYdtXdF3//7mLc/3rNgaItcYDK8LSj266Pl4+RvStRlBGvkWJUNkwRYmIAqVA1ibFC0RsQflGuz4UY3YOTxo7BABqYKIO/qKC1ZsRRioCJEFkVZ63iveTaWyotyjI6RcDlIndT7lRFkyYEHJ6Zix2TFDc6oqXq01APbbe/yTLy++9Ks/nzZt8Zixg378lQ9+/IIjGvKmbVPnd395/633vbh82WaYVJDNpDIZFXjnyl68hy/2Q+JxY4acd9ph559xyH57jAUQO7n7kZl/vOOJp6YtckWgrjlM2XJZiSozgbjUV4C4ffca/snzj7nk7EMz6XBNR/GmB1b/9R8dq9qzqBsUDMuFxV5Z+lK07DXtatOgjvKDiawQgQIyFhzAJDHVQNmUx2ey0VhbB8vwQTlAdw4DtGMEJES8bOXm1eu7OcxVooOqlIznVVVhZpBCvXqQYTJEIqhseVBJkycxR0Ns2Ba7u8eNbEkHTETWUqEY3z715R//5pElS9oPPHSPv/3x0+efvAeAOQtW/ebWp+57cvbWti5kMmFDnlW9ePVSvqpFIZoJ5bBD97zgtANPOmqv4YPrAXR09f5t6gt/vnvazDfWQ8jkG1P17ASSzJAlMEypvwSJ9ttz5DUXH//Rsw4mY1Z19P/6rjV/m967tjuL3KDUiDorfbLi1dKS11z3ejZp5FtBgVIoNmQOhKyapArKgg1MCDJJKQ8xw5VGD6tvqgt2ki0YdoiARJWBNxZvjvqioDGv0HJLFyfxQwEbqCIpRiaGQkWYSJJMvFRq7lWJYIjjfheX2seNDa45d09m3tTec8vdL//65mfXbuk48/i9bvrx5UcfMhbA0y/O/81fnnrsH/MKvRFymXRzo3hR7x2I4FS3lZl550eNGXzZOYedePSe9XXZtRu23PHAC3+56+V5C1cilbH5fKJncahMiUWpr4C4uP/e46666LiLzz7YWrt8Y//vH1l3+4t96ztC1LWGQ3JGPa2aEy19Md6yiUJrs81qUgqjHMCEMKFyQCYkNjABjFVi4QBUbiRQa9BPu41ttkQ7ZKb4v2UHCCi5dKbNfBMaJBd8eQdWKTJEJdOpVB6fAMV2bjMAGIaC4v7YF/smTcxcd/GBF58+ceOm7s999+4//m1aqSAXnnvEl68+ceKYZgB33f/i72975tlZSzWiIJtLN4Yq4rxAhckwlVs4pLKIGmsWr2g794pfDG6p23/KbouWrVq5dDPyDammVoVAWMgAniyIOOovoVTcZ/Lwqy859qPnHhVY8+bG/t88svLW57o2dxrkB4fDGwzHtH5+tOQlv3mNUkjZJrJp4YBMQCYEWy2vWQFMSGyUrZIhYmVLldmzHIQ+RbvvUo9kz/Bv+g92AO+1gBQwzLH3C5ZuQhgm07+1PMwlKV3eVrNLIKgQBLDlzAZgmKCm1FOEK+yzR8N1Hz30gpPGt7V1fOorf735tukNTY1XffTkaz565IhB+WIU3fRfz/7nHc/MfH05iG02a9Is3jkHJI48UdTfj6gEMJgQhjYIEqEay6auaVOfe/TpuQiDsLUFgPeiZJhBpIaDQhShv3OPiUOuvfjsj513ZCodrNla/N1Dy/7yTO+67gzyreGwPBuxGxdEy15xbcuFibON4BRxqDYDkyK2akIyIUwAtmSMclBRT0DMzIQkecykxMi4MSNyAIjNzqAe7AABqRLRmg09y9Z0IzT/2sdTGRleMUWVFCrK3RJc6otR6jhon/ovX3rMmUePXLK87eKrf3/HfbOGjhz83S998OqPHlOfNV09fT/57UM33/HE0hWbwOkwX69QEfFeVJWNgSLqjeD799x92EUfPF7FP/viwqWrNq/b1OuknHAj0jA0SOVU1YtnlOuJmbkUxSh07zJu0BUXnfnJC4+oy6XauqPf3r3s1qc7Vm9Ooa4lGJo3YUBbV7rFL5Y2LAU8p+pNkFUOwCFMQEEaNpU4y+CQTUqIYQwoADMZA5NSZk2Sr2TA8MLp0I8ZksFOYXrKvOcCEsBg8YpNHe2xyaYVlIzvJyYtTxWngUl2UCGQQJhBxHFvBOk7ZErLlz5+3PuPGjV33qozPvLLh5+YucvEsX/4ySc+9qFDAsK6jVt/8psn/3rPjFVvbkCQSuXrAZJkFgxgyHj4uLMHRo85aPdLP3z06Scd0FCXAXDdJ8/46U2P/PA3D/ZEkpxxkmROpJz5N0xgYwqxuN6e4SPrLz3/hE9dfHxLU113Kf7R3ct/99imVZvSyDSa4XU2TJveNjf3Zb9qrroSp+vYZsUEalIwKeKAbAgbkkklTg/YKIcwRo0hE4JY2cAaMtawVWIFkSE4DG6tGzU4jZ1mD48d4QMpQLPmtyHyNk+xlvVS+futtxMlA0OIe/vhCgdNGfStqw496fCRL81YfOK5P/vHtIV7Txl/602fu/gD+wJ4c/Wm3/z5ydunvrh+3SZk0mFDPUS9T6Zwgg2Jl1Jnt0nRKcfuduUlJ7/v2P3D0ADo7u67fer0m/76+OuLNiOVNiZx5rnSVkYAjGUvWurobB7S8PGPnnjtJe8bPbyxGOtvHlr1+0c2z1vtkW2wg+o5yJhShyx7qrRiDkr9mspTehA4FLYIMjApNSFsCJMiE6oJlIyakIyFCWEsDKlJETMZhmVim4zgA4OMQVHGDePWnAV2IhP0ngmoXACYXDmvzG6DTepWkzL3pPMBKJe2UzLgAgZxXwlx6YD9mr9++eEnHzV2+stLjzzzRy9NX3LAYRPvuuXT552yF4Cly9f98k+P/23qS1s29iCfTTU1wolzDpVjJbyI7+gNMvac06dc9bGTjzp0sjUMoKO78Lf7nvvDXx57fe5ahKkwmxOwVh5J8rCZWUGlrr5Uzn74wiO/cPlpk3cd7oHbn1n38/vXz1qmyOSD5rRmGwNfkjdfiJa8IL0dSOc510omBZMCp9SGCNKwaSQeD4dqQjUGxgzsv2CtMsGEMESGYI0ya1lASsbCy/gRsU32qTvFDgx4rwSkoqIgQwRCd19p6cpNCKyACabcjKXJmYQKwLBnhKX+Eor9++7V/NVrjnn/MeOmv7jgiNO+M/O1Nw8/dspD919/2pG7AJi3cM0v//jw3Q+/0rGlB/lMqikv4nxcccFV4eOoo9vW2XPPOuzaj5161MGTkgfU21+6877nfnnTw2/MX4NUOtXYXOknlMqYBQUxGS719RPotJMmf/7y9x978G4AHn1l44/vWf3svAhBxrY2cphlIt240C162revRpgxda3KGdg0mVBsCjZNJkU2BROqCZUtmQA2JBuQtWpCmBCG1VjmAJbBrMnBZ5SMCk3m8RFSxd1GpVAJ2e8kvBcCckqWGKB5m7szBu0bC6s2dpkwp/LPQ7+SitWoEKG4efIeDV+54n0fOH7Xl19ZfPSZP3p5xuLDj9xr6p1fPOPoSQBem7vit//56F2PzOjp6KN8Lt3U6MV778vWrDyVIQ4JF110ypeuff/ECcOTX1GM/L0PvvDzPzw4a/YyBNmwqRkQkRhkgfLAdyJYpmIUSW9p/33Hf/my08894wAA0+e3/+r+1fe90hdrLqxv0kyWUqlg85J4wSN+y1qxKcq3qMkIp8ik1WbUhmpTsGmYlJoUrFVjwQHZADalNoC1akI1FjbpuGVYQ4ZhTTLZqBLxIm8I5HYdsmMKn/8H3l0BCRQCy9Tl9bczNqZd8fLDRr0wfVWhR8IGK1Iea0AgIiVDUamEnv4Ju9Z97eoTzz9l4mtzlp9w9vdfemnxIccf+NiDX3/fweMAvPr6shtveuDeR18rdBWoPptuavTee1fSyowE0iQ04FVEDa/bvOXOe56bMnn8fvuMX7Bk9Q033jXt5cUw6bCxudKYSuXGHiIkA/MF/b29I4bXX3PpOZ+65IRs2i5b33Pj3atveaa9r5SmhuYwlUUqH/St9XMeLix/WYvdXD/KZMeISbEN1WbUpGFTZFNkU2rTsCmYEMbAWrKhJk6PDdQYJHFny0hmYVlWw7AEayoVduVXJ5fisc0WlVq8nYR3UUDJlDgwHl9b+vY/tp48Pvz8UWNDYMYba6AG5bmWBIBC4wqi7VtGjc184YtHXXT2PosWrDzlwhufe37+/kdOvv+er515zK4AZr++/Bc3Tb37kVcKnTE1ZIOmPESdjyrjELTcgOnLzcggLnl94vFXn3jgRWR46NBhW7q6XKkUNjRCSUQqszXLhwgQERku9ZRs6D/+4aO+9qkzx40ctLU3+o87l/7m/k3rtjIaBtm6LIehKXVj7uOlJU9JbxsFIVJ56W+z6Xpq2QesbOolSJENYFKwKQpCtSFMCJtoJQVLapLIIatlZiZr1BAMkTEwUANlKndAMmAgXgfn3fDGNHYiBxp4dwSkSYcbM3U6+da0vpte7b3hxLrPTamDiANmzd2AwCQzWMggdoJNHa1Dg89ec8QVH95/xfIN51zy82eeWrjX4XvfdedXzjtuVwCvz1vxs99PvfuhFwu9EdfVhS2hiBe/7TcaZq+Iu3rgFYYRWA5MMnoxrMtzvQoFbV1Fa9KpuqyIEMqDGSuQMaYUxdrVd+ghE7/z+QtOOHJ3AH+ftuH7f1k+Z6WiriFsbdR0xko/L3+qtOgp37maAsPpPABShWHXsyrMj9KWyTEZsoHYkDhAkEKQUmsoSMFaJLoJSTmAMbCAYeWK1TGq1pik7tKQkBCRsrJRRH5EC5oz5Vz0u/CuvU3eYQElBwpAxTC/uL503TPFl9a4/zyj4ROTc86LNbR1a++a9T1kDJPGCmnvz9X7K67e7/OfOLS3s/uTn/ntPX+fNWG/3f902+cvOXVPBhYsXvPz3z3w96nPd3cUqT4b1qVEvIgQMdQJEbEx0KizhwzOO/Owlqa6F156fW1bZyEmEfGkTi3DQBEYQyAvUGyb7KOAIYC02N07aHDu05+58DOXnZrLBLOXd91w67J7Z/YhqDOD65DKghCufSVa+qTbvJTIcToPLZ/fCgUoACTaMCuVH8GD9hCJOMhIYNiEZFMShBRaWEuG1TAZS4bJGGKjVmAAq7AgYmF4lmTqnhqUpzUawOnoZpMCecVOUIe4jXdYQJKcBkv029m9X39K2ov027PTn5ic9T5pJ6V5Szdv3lw0QarU1W5C+4kP7fPVa46yHH/9hr/+8U/PD91jwo1//NSl5x6YA5au3HDjb++77b7nu7b2m3w+1Zz3XkVkWw8qKGAu9RV87E44dvKXrzn3+GP3TR7GwqUbPv2VW55+/jWbCaVsacpBb620BSUejzWmWCjCFc474+hvXnfu5F2Gbu4sfO+2FX94clN7T2DygzjXYELQpsWy4PH+jQuAmMI8wyX9jJX5wERgIlJXilY/nW4ZXWwYq1RCkAJb2JACi9DCkDKpNTDJqdMMA7XEzGoERhVQQ+UDFpIJjpTkawFTnNiCgdV25+GdEVDS0iUCwygoXf9o53/MSsHQ90/0V07OORFjSLwCNG/JlnhzAa3ug6fv9rVrjxsxPP/zXz38vZ8/kGlp/tqPL73248cOtrSmbes3//Dwn29/tH1jN9fn0k11It57KlfdgAA1xkYl5zo7J00edf1nzv3IuccyM+AB89yLb/zgF3dOe2kFp6xgoBC/fNkOWB5mgEyxs3f06IbrP/PxKz58DIC/T9/w/b+smLO0iMbmoLkeNsc9q7D06WjtbHUFCjLEKYAVYaWerXyv5Xn2YYi4EC+4K3vI1f1No9mX1Bq1lozRgGBYDcESTPIBJMd+I2ncBwhkklNdK0Ur5U0YyMpuLYydzAHCO2eBNBYNmLaU9NJ7OqcuycH6K/fo/9Ihg31lnGCypZg+Y9ERR438ybdPnzJ56B//+vRXvn17d5S64roLPv3JYyc1ZTd39X37Px+46ZbH1q/aiLq6VFODqnrvUdZBcomyB5U6uhtbc5/71IXXXH5mU2M+uc2bq7fe8NPbbrnrOR+LyWWpUghRfoioVDMCxnCpFKkrfPC8o37wxfPGj25d9Gb3DbctvWN6t3AuGNJIQd5EvbrsiXjFDCl2IZWhIISqEg8MMkvey4Eh35rMMw/Trmczzbkte8qn+u1g1YgCIiZYkDXCqkaISa2QBQhqWFmSgCcMyqP3kpeLWQGCOHA6q6MbApQHQexEvDOtzaLKhHX97uI7Op9ZWW/C4oF+9kPXHdScy5bPOgeJqPN+/rL1e04a/diTsz71tTvfXL7l9A8fef3nzzxsTHNPHP35v5747R+mLl6wDtm6dNqIbjvhpvxYCcQm6u0H5PwPHPaN6z60x8TR3nljTRz5P97y0A033rluXZetr7cGTsonHFdmANG2E3fZlHr6Rgxr+vp151724eOd4D8ffPOHd6xes5VsYx2ncyxe177qV74ofR2wQXm4IpFhU448JFoszxMfeCGVRFSVQT7qSY07wJ5yVZ/JQZWsqGVjCKRiPJFVK8pgQ2KYyJfHyCej+JIWjIGAIcELxoQ9z5+VHZ2xVR9D9Q5TrQVKhukb1g39csGfO6ava8jmkZp57+9vOLqlLutFDLGqiBdjTcjWR3rc6d+c/szCKScfcs/vrjlj/9EC3HbfP2789b2vzlqGMBM2N4q42A/ssUHlS1LiyKN369777fqt6z961ikHAxK7OLDBtBff+Op3b5n2wnzk8qnmBu/gRP9pprxCFJ6NFefi3s6TTzz4h9/4xD4TB89a1PX1mxc8+kYvZVqQs0qGt65wK16U9hVgcDqniUjIJie20ICAKlUDSZs0oAQS7wleRSjdWFw+J/vyHdnTP9ZfYCKmkNUm8mM1ADFYNBCm5PyY8ugZgoK1MpEkUTzBy+g6HpyxA79356FKASUDsLQj0ktu2zp9VUNda9Bz3y+//7Fd9pk8PvbemnLtnLFY8ubGb//wzttvnz50j91+evtXP3LWPs3A0y/M/9mNdzz59KtAGNQ3gNT7pG5VdNtB6EqkItGwlsy1X/jEtVeelc+mXRzbIOjq7v/Bz/74mz9OLUU2aGmFOO99+Wx5LY+7T2qqBWRMEPX2ZbOp67540ReuOtsb/OD2hb/4+7rN/RaZZo1LR++fWTXrpTdnzrSZWDMNBE5CDVDAmORMQKrYs3LjUfmwbS2H1Mmrj4m9qlA23z/rmVx9ffakCwoFDwMKymuo2mSID1NySEMy7pEq6xMlBeIgUDkxJzImj3QygX/n0k91AlIQVBzTNXdvfXJRunFIqufxWw/Mrb7q0k95L6pCsMbQlo7en//u4Z/9+uE4zFx1w+VXXnrsLll+femaz/7ijr/fN80VJKyrB8GL0PamGwOfq5c4FdirP372Rz90HINVYYPgvoee/8p3/7Jo4RpbXx+mjfh4YLXa/kGSKgiGbNTVsfukEd//2tVnvG+P5+d13fDX+U/P6kWqDkS7DJPPnzPu0pOGvDiDT/3Ikn5hrkxKTBZC0DarwImSFIBuG4pHSfefBRjwEM/eU7qu79mH65obwyNOLhY8WyJVYtaKMgGg3HGBbaoB3hptVoju2mgAJI1zOxVV+UBe1DB+8lzXF+/16SEtdvGzvVN/efst133w/YcQCbMtRe6Pdzz33Z/d17am84SPnHzlZ04/fEJjx9bCzb+7889/ntqxqcc01FvD3r2lwCUZ4ExIrk/VZIEggroUyejhgyZOGg2l+x96Tilj6+o0We/Ku5eBkrTkUiZiFoHrL5156mHf+/pHhg9r/dOjK398x/JNPRlwUJd3V5ze+tmzRg+rTyfG8o/3zb7081NtOgd1UjmJrDIFg7aVeUBVwQNDiZKjchWsXn0kqkZiVVHnVF3dRz5W3OewqD9iw0ScRAgpmRSanL458H68ZXJNWVuuv3TbSfjQ2MzOFgRCNQJKMhWvrCuc9MvOntSwXGltz50/GNEoy2b9Lm3QV4weeHT2j39135yXlu5y/KGf+Ox5Jxw/JhPr43c+8/tf37F03lLk8jaVhldigvJb5kcRERMzDwgoOaZPBFCV2CGOocp1eWYj6ojs9gKqPDMCwRhTiqI045pLz/305Wdv7C7dcOvCqa/1qU/DyikHpr/5obEH79YIqPfKzN57a82Xf/Hcj371UtDU5H2UVO9vG25KSWFB2TSyK59ESRBFTAKGqHdeHIsTiZlUoj4Kgvwnri2MmyRFR8YkAkpe/kRAlXjSNlQ1OXZaQSnX98QZqSNaQ3lbp9+9q7x9AXkVpzjzpvWPL2lID8rztNv6Z07NNTR87spTYu8feuzVeS+vyO0y9gNXnXXy2YePbcWSFxb/+cZbpz/1Mkw6zKZ90s5FA1d2gqqqMUHkHHp6QQowbAgmDq0prydMYEBjrSRCacCul4uqARCRMUGpr2fIkOZvfeHSU08+9JGX1//irhVLNgDp9C7D+MsXDPvYCcMY5Lzn8pk1pCoqcIQLrnvivifXhXVp75zCbbesSmXuqwJQDxKfGE2VCKIGnsR770hiEUeIyYsUu0xjS/rqzxSah2nJwXB5N16eYf2Wt2DbOyJEpM5heNg//ezMuKzdOero30I1S5jeNbf3wpsiU5830u8e/Ll0rgKnpKsXfb0YOeyQ808//rwTdt0tG2/sfezm2x7+rweKvYWgrg4wSSKTaGAiavkOiUAURF1ddY3paz95Zl0+N3f+iqXL13Z0Fddu6o694/KmhYDyiRdE9NasVvkNYDZxT/ekybv88JtX77LbuN/cv/TWx9v6i9mgTj/+vpZvXDhmeGOoIgIyb63OSkISW7rdcVc9MXdpMUiz9zGVY6Uq6pNS/+Q0F1IiiUQEBPKxiGf1rF4GBKQOcQyKqK+Hx40LL7+iGDbC+XLRGhG9xdtRJBuTBA8mxCU9qKXvmXPzOeKdUEBv34mOQbe+WBRkDTFU1RWlUOQA6ZFDhh50+qTTjt5935Fpg2fuePapm/+6fuFyztcF9Q3qBeSTg5O3LwQC1BgTRSXt6zjxhIN/9K1P7rv3hIF//vXNU7/6nVtduYPvLaG0bQPLKu9EEq6Oe7qPPvaQr37hEwVkrvjlnOnzYmh6ymT7zUvGfGD/QYBGXgzjn5obFGAiEWmtt//5zUNP/fSM9oI1gRNJat2UVSojZpIJ5AIxUA8AzBBR8SpOyapnYksSKxietc7GK9+0t/819bErC2xZvCSjR7b/3YlDLpzUZHIyOCnW8XnKJfVuO9serBoLNGtd8X3/0d2uDRQQp01q83zdsMAOac3tM2nELiNHtCK7bu3cW26d9+RzUErlsr6cxhp4m7evIwMzFzu7m5qz3/rih6++4hzDXCqUUplUZ1fv17/zh9//5VHhvAmC5PbJY05S6gP3Uh4BTCQCV+i94ILTP33tR5+b2/Hre5ev3WiCRr7q9NavXzi2JRuI6D9d+f+Kc2It3/H8ho98Z74J8ypFUSIoiS8fKKWexYmSIoY4Vk8SiyiJhzhRzz5WieBjklh9zBKJlrS7J3vscXTOeX0FHTgniBKPXJGc6YzKoVVGmQlRb+mLh8Q/OiyfFDi8vTfr3ePtW6DnlxW39gc2JwIjXopj9jb77O0yQA7dUVy8+6nld/6lsGFjkKsjonI6girxt6RiBwBgjIkjJz0dJ524/0++f/Xek8e52JVclMqkX351/tWfu/G1GUu4uYkN/ulo2X+VQPKLJI6vvvqScy54/63Prv/zo22lHt5nn+z3Lhl52r6DAOdE7f/mbTAoeX/hUcMWXlr87q0bwmy9eJ8MAxHxELAKyqVIFsmhp+xYBRKrOKiHsfAGbNQbkBEhOJi8Fp57Mtdanz72lGJPXI4RCCWHMpdDplqen+VFlAne7Vr3lnTeTsXbF9DsVSWoAZLWF4s4jrvEmND2rGubemv3S8+xNWG+XsTrdvV+lf11EiomDqjU2VNXF3zj+5d99toLjOFSsZAK05bt7/54/5e+8YeefkkNbdXYQ4zQv1iv7V5Yw3CxE48vf/HSo05634//tvSxmd3IBFde2PTdi8a1ZAIvSsT2f1eObgiGWcR/44Kxi9fFdz0bBXXGO1XxJArvCaKaIlGSSEVgRCUGhMTCxyQe3oBYiYkMyCQumxAoLX0PPpptHmT3PCDuiYiIhKFEmhzmrFAiQXkssCerNKEpAHa+GCKAagTUtjkG0snQDFWP2AS5VGr+yz1Tb3abVptsBoAX/9Z8AgaCKIbZwUebth5x1L7/8ePP7LfPLl5cqehS6UxHV+/nvvCLW257nOsaw3zKx8l+7V9aEAfWXhU2Ji4VgiD1+998oWnMvp+5ecHipX78mNRPLxtz1oGtgMReAsP/ex80OYlOwVb9jVeMXbx52etvZoKMuFhIFOLKgx29J28hHhCIES+slnwA70AGYsBG2RAbDLwSITTqL9xxZ+ayBh2xq/bERCQqyaEcgEIZXpOdvoupAfGwfAb4p9zMzsLbF5B3gFc4D1WoCTIcvPJA3+P/qVLkuixcssf+t89ZmYNSfz9L8QufveDbX78sk0mXSo4gqXQ4e97yT1zxg9mzFwfNg1VIvR+ofN3285Xlj5LD4QyXCoVcJnPHn78ZDplwyY/mb9yk555U/5NLRo9tTTtxRBy8rT4YJnjhYTl7y7VjTvnh+raePGdFnVByBpQqvECsilcVEstO4COwJ06WsChZv0A2cYBJQaomzdLXVbrt1twnrunOD0HBJ3PWKgfiKXylQ6UkwxsxPM+A7ozyqcT+3w6NWYZz7KCRBNaaeY/3Pv57QsRBKC5GxWhopXpLy46PGMOlzvZRQ+vvv+27P/7+tel0WCyVTIAwFd55z1MnnH7N7LmrwpZB6j22ncudbFB84i8MfEC9ZY76+5vyqQf+9r3O1OhTvzqnz5sbPzPyzs/vOrY17UUtJwGkt/lMDbMXnTIi96tLB6cCx2HIqRTSGUqlkE5zOoUwS2GOgiyFeaSyFGY1SEuY1iCjQQZBmoI0bEgmJJMim4bNKIWUrY83dhbvuT0fFUiJnSdHFDPFjBhwUAeOBZGMbaZ6a1S3T/3vRLx9AR041lJUkDgGTNC5Kn7+NtJYjVUV+u+uFlYolTZtPeWUA557/FfvP+2IKC4671NhaNl+64d/vOBj3+noNUFdTmL3Tz9K/27jZIwp9vUNbqp7/P6fLesfdPG335iyW8NT35/w6ZOHJKfCm20piLcHATBMsbhz92n4xgdzTpRSKQSWUmkKQwkDTac0lUIqjXRGUxlJZzWd0zArQYbCDAVZDTIIMhSkEWRg02pSCNLKITc0usVL/GP3ZkKot3AKBzjAQ53ACRyj5MbVAyBfGQ6ws/H2l7BT9sv/7IH+9iICC790hu9bb8KcqN/+NtvcZgUR+dgHUrj+axd97csfSwVUKJVYTZgOunv7r/j0D+644x+2oZmYxAv9nwyGKqzhYl9h2KC6u+/50UOL8t+5ad6VHxz+vY+MaUrbyPug2gPR34KF8eK/dGLTkk1bbn0ZQSYUp6oG1pBqsqhBvHJAEsDFYEfWwFkiA2IQJXsGgJhJHCM5CK6+ufDqS3X1ramDTo56YiS9JMpIfHQSRG5CUyW1t1Py9gW094jsGQfznx7upUzK93aCyiN4K6NZtjMYmtRjoC7kn33vuksveV/y7UwqBWDFyraLL//uC9PmppoHe/UiWq7HeCsDCYrkczZc7CsMakjf/ffv3zEr/Yepy35//a6XHzMUgIiG78SJ6NtDTKyGVH96TsvSrVteXF0fZFljD1XySkagAmfUCQmDGcbCkybDp7CtehHgcoGRls/SpAz6nn0029jixx7oukuAIQF5wKuHkMYTBqUB/J/Oqt9hvP1Aoqqs6oxP/MbyZVuH5HpeLbzwK6Q8yUCOh/9pxVHVdCoYM7Ilm6Jhg1oGDW4ZPKixIZ+99Y5HF81fE7Y0eu8TT/HfCmh7mDkqlppzwZ9v//bd8xpmzd34ly9N3n9UTpwX8y4elSUizHhjizv1D73riw2GVJyQVyJV8XCijuEiEqfew0fkHcWRRkV1MeIC4hK5ErmidwW4AuIiuSL5SAvdSJn8B67szY7WfkekJArnvTcN3D3ti/V7DQ13wjx8QhXJVFHD9OKK7nNuaGvrTmUX/La48RWEWUgyUatSTVdGkkS2lBxE4D1Ekjm+yGeDdEokOVH5n1wW+dffy2S8K2UgN93yrYeXt/T09N7yuT2bUtZ7rdidd/GV9uIM278t6rvkdie2QdWRLx8VxaLiobEn8eo9YkcSkytRHPk4RqlIrqhxgVxB44hcEa6grkhxUbRIvVt4yOjU+y7vj3PkHAQk3pdobGP3y19rGZIzO2EpWcLbd6INkxc9bHz91K8OnzKy0D/yXMrvYVzJkNe3rowViSoThZkwzGfChvpUc2OqpSlsbQpSocjA8dOcmK7/LtFARAJhV/jCt66cvr5xwmCaev2UphRiL8Zg+1TJu4MaNt7jgkm5b54I53uRMhoCAWlg1Bq1BqGlVEipgFIhglBtqEEIGyJMaZDWgU5nmwzrSCNIE4WcafYb1voZ96etqIPGnpyiFI2o883ZygCTnZKqxoQYJu/loAn5J787/przhuf2/mAc7BWXiNkZkzTvJbv4bYZENDmEVLwX772IbDOB25zFge3/P6FE7Hu6Lr36YmqefOIeDd/+4AQvImqNeW8CJQQQG4jIl46sv3D/yEcxpRiBQWAQsIakAatlWKOBURuoDcWmEKQQhAjTFGYpyCLIqE2rTWuQ1mRjb0LO1kcLX6FFz5pUSF5JFaV4XIsJiCpDBHZGqi2qN4ZF0FoX/uqyYRcc03DLw0MevOfZjfP+gbid0saGYWJKpHxoyr84N5WhQEkta5Jw3n5Vpcqtksb14tatZ1xw+gmnnDBxRG7y6CYRrWy23jsvkwAlGJWfnli3aFPX7E2NQcjiCUTkFSASJmItl8mHWulsTMoYUY5pKZEQKSAQUXUEx6lcNPtxWz8irt8dxX54P7o1uap2wjqOMu9MW49XkDpmA9CSjdHUp5c98fjzr814uX3tasQRbIDAUhhYa5lMpdsGA4vbdoUKRLStxkE0KQp1cA4C9HYdftIhv7zxaxPHNORSdgdmpxXiFZZoxhb3gdt72+ImowqnKoBTeJCCnKiLETuNPWJPcUlcBBchKiIuIi4gLlJcJFdUV9K4l1w/vEixw9a1hgd/PJZs3L71D1dnP3lskxfsHDN9/w3v5JGXiZnhylSbFeu758yZ/8rMua/PW7HszfVtbR19hRLiGE6QtNBtq+OsNP1JcsiBApTMHrCpoKk+P2RI89AhzeNHNH3x8x+bMGoQoKLYge1RiTFJthF/XVy4dKo6m2XvnBhKgoEicCDnyJUdakQOrgQXISrBlTTqp7hEroS4gLigrh9xAb5IGklfTzh8H+x+Zqmz89Gv1Z28T/3/XwSUIAoV5WS+VoXu3sL6ti3r2ra0bWrftLFzc3t3V1d/T3efc85771WNNYG1qdDm89mGukxjY76luX5wa0NLa8PQwa2tzfXZVJjclarfroZ1R6KAF2+ZvjKt+wcvmDCTE6/qmBzIqcRKIvBenYeLEXlyEeIi4hhRpFGBXFlAEveTK5IrqSuqL8EXuNBJu30gM2LSc9/O7jMitxOWQg/wzo93YQIMaVJ9LqqAIarPZ+p3GTVpl1Fv+25VRFXorSfu7lgq9Wv09SPql3R03bMohjEQgSd4ghOIQhhe4ABPcApPEC7/KQzP8AwJoAIVeAcfwQWeMlgybcightb6ycnZezv6uf63vFsDpiiJB1YsRZJHrfRQlW/wT8n6SrHHNpNIlf+S7pyd8HU0xAJkCN8/rq6/1N5ZSkHJO9VI4T0LQ+G9h4s5FvURidfYu1jYs/EBHNSRxiF8KC5NkmNfkjgiaS4VCpOGrW7O7bUTpzGAd2MJq/H/K3a6a7rG/1vUBFSjKmoCqlEVNQHVqIqagGpURU1ANaqiJqAaVVETUI2qqAmoRlXUBFSjKmoCqlEVNQHVqIqagGpURU1ANaqiJqAaVVETUI2qqAmoRlXUBFSjKmoCqlEVNQHVqIqagGpURU1ANaqiJqAaVVETUI2qqAmoRlXUBFSjKmoCqlEVNQHVqIqagGpURU1ANaqiJqAaVVETUI2qqAmoRlXUBFSjKmoCqlEVNQHVqIqagGpURU1ANaqiJqAaVVETUI2qqAmoRlXUBFSjKmoCqlEVNQHVqIqagGpURU1ANaqiJqAaVVETUI2qqAmoRlXUBFSjKmoCqlEVNQHVqIr/D6aUm1QReZ+FAAAAAElFTkSuQmCC');

ThemeData appTheme() {
  final base = ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: brand, primary: brand, surface: Colors.white));
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  return base.copyWith(
    textTheme: GoogleFonts.cairoTextTheme(base.textTheme).apply(bodyColor: ink, displayColor: ink),
    scaffoldBackgroundColor: pageBg,
    appBarTheme: AppBarTheme(
      backgroundColor: navy,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
      titleTextStyle: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(26))),
    ),
    cardTheme: CardThemeData(color: Colors.white, elevation: 3, shadowColor: const Color(0x330B3A9E), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), margin: const EdgeInsets.only(bottom: 12)),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: const Size(64, 52), shape: shape, textStyle: GoogleFonts.cairo(fontWeight: FontWeight.w700, fontSize: 15))),
    navigationBarTheme: const NavigationBarThemeData(backgroundColor: Colors.white, indicatorColor: Color(0xFFD6E5FF), height: 68),
  );
}

InputDecoration deco(String label) {
  OutlineInputBorder b(Color c) => OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c));
  return InputDecoration(labelText: label, filled: true, fillColor: Colors.white, border: b(line), enabledBorder: b(line), focusedBorder: b(brand));
}

typedef Doc = Map<String, dynamic>;
FirebaseAuth get auth => FirebaseAuth.instance;
FirebaseFirestore get db => FirebaseFirestore.instance;
String get uid => auth.currentUser!.uid;
int get now => DateTime.now().millisecondsSinceEpoch;
CollectionReference<Doc> get reqs => db.collection('requests');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyCEr-6szgaWbN15nn4b4b4IQr9DAaP_v8g',
      appId: androidAppId,
      messagingSenderId: '827962990201',
      projectId: 'naqel-cargo',
      storageBucket: 'naqel-cargo.firebasestorage.app',
    ),
  );
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Naqel Cargo',
        debugShowCheckedModeBanner: false,
        theme: appTheme(),
        builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
        home: StreamBuilder<User?>(
          stream: auth.userChanges(),
          builder: (c, s) {
            if (s.connectionState == ConnectionState.waiting) return const Loading();
            final u = s.data;
            if (u == null) return const AuthPage();
            if (!u.emailVerified) return const VerifyPage();
            return StreamBuilder<DocumentSnapshot<Doc>>(
              key: ValueKey(u.uid),
              stream: db.collection('users').doc(u.uid).snapshots(),
              builder: (c, p) {
                final me = p.data?.data();
                if (me == null) return const Loading(out: true);
                return Home(me);
              },
            );
          },
        ),
      );
}

class Loading extends StatelessWidget {
  final bool out;
  const Loading({super.key, this.out = false});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const CircularProgressIndicator(),
            if (out) TextButton(onPressed: () => auth.signOut(), child: const Text('خروج')),
          ]),
        ),
      );
}

void say(BuildContext c, String t) {
  if (c.mounted) ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(t)));
}

Future<bool> run(BuildContext c, Future<void> Function() f) async {
  try {
    await f();
    return true;
  } on FirebaseException catch (e) {
    if (c.mounted) say(c, 'تعذر التنفيذ: ${e.code}');
  } catch (e) {
    if (c.mounted) say(c, 'تعذر التنفيذ: $e');
  }
  return false;
}

Widget field(TextEditingController c, String label, {bool number = false, bool secret = false, void Function(String)? on}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        obscureText: secret,
        onChanged: on,
        keyboardType: number ? TextInputType.number : null,
        decoration: deco(label),
      ),
    );

Widget pick(String label, String value, List<String> items, void Function(String) on) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InputDecorator(
        decoration: deco(label),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            isDense: true,
            value: value,
            items: items.map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(),
            onChanged: (v) => on(v!),
          ),
        ),
      ),
    );

Widget button(String t, VoidCallback? on) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: SizedBox(width: double.infinity, child: FilledButton(onPressed: on, child: Text(t))),
    );

Future<String?> pickImage() async {
  final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 640, maxHeight: 640, imageQuality: 60);
  if (f == null) return null;
  final b = await f.readAsBytes();
  final mime = b.length > 1 && b[0] == 0x89 ? 'png' : 'jpeg';
  final s = 'data:image/$mime;base64,${base64Encode(b)}';
  return s.length <= 600000 ? s : null;
}

Widget dataImage(dynamic s) {
  if (s is! String || !s.startsWith('data:image/')) return const SizedBox.shrink();
  try {
    return Image.memory(base64Decode(s.split(',').last), height: 180, errorBuilder: (a, b, c) => const SizedBox.shrink());
  } catch (_) {
    return const SizedBox.shrink();
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final email = TextEditingController(), pass = TextEditingController(), name = TextEditingController(), phone = TextEditingController();
  bool register = false, busy = false;
  String role = 'تاجر / صاحب بضاعة';

  Future<void> submit() async {
    final em = email.text.trim();
    if (register) {
      if (name.text.trim().isEmpty) return say(context, 'اكتب اسمك');
      if (!RegExp(r'^0[567][0-9]{8}$').hasMatch(phone.text.trim())) return say(context, 'رقم الهاتف: 10 أرقام تبدأ بـ 05 أو 06 أو 07');
      if (!em.toLowerCase().endsWith('@gmail.com')) return say(context, 'التسجيل ببريد Gmail فقط');
    }
    setState(() => busy = true);
    final data = {'name': name.text.trim(), 'phone': phone.text.trim(), 'role': role == 'ناقل' ? 'carrier' : 'shipper'};
    await run(context, () async {
      if (register) {
        final c = await auth.createUserWithEmailAndPassword(email: em, password: pass.text);
        await db.collection('users').doc(c.user!.uid).set(data);
        await c.user!.sendEmailVerification();
      } else {
        await auth.signInWithEmailAndPassword(email: em, password: pass.text);
      }
    });
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: ListView(padding: const EdgeInsets.all(20), children: [
          const SizedBox(height: 24),
          Center(child: ClipRRect(borderRadius: BorderRadius.circular(28), child: Image.memory(logoImg, width: 110, height: 110))),
          const SizedBox(height: 8),
          Center(child: Text(register ? 'إنشاء حساب' : 'تسجيل الدخول', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: navy))),
          const SizedBox(height: 18),
          if (register) field(name, 'الاسم'),
          if (register) field(phone, 'الهاتف', number: true),
          if (register) pick('الدور', role, const ['تاجر / صاحب بضاعة', 'ناقل'], (v) => setState(() => role = v)),
          field(email, 'البريد الإلكتروني'),
          field(pass, 'كلمة السر', secret: true),
          button(register ? 'إنشاء الحساب' : 'دخول', busy ? null : submit),
          TextButton(onPressed: () => setState(() => register = !register), child: Text(register ? 'لديك حساب؟ سجّل الدخول' : 'إنشاء حساب جديد')),
          TextButton(
            onPressed: () async {
              if (await run(context, () => auth.sendPasswordResetEmail(email: email.text.trim())) && context.mounted) say(context, 'تفقد بريدك');
            },
            child: const Text('نسيت كلمة السر؟'),
          ),
        ]),
      );
}

class VerifyPage extends StatelessWidget {
  const VerifyPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('أكّد بريدك الإلكتروني')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const Text('اضغط الرابط الذي وصلك في البريد ثم ارجع هنا.'),
          button('تحققت', () => run(context, () async {
                await auth.currentUser!.reload();
                await auth.currentUser!.getIdToken(true);
              })),
          button('أعد الإرسال', () => run(context, () => auth.currentUser!.sendEmailVerification())),
          TextButton(onPressed: () => auth.signOut(), child: const Text('خروج')),
        ]),
      );
}

class VerifyDocs extends StatelessWidget {
  final Doc me;
  const VerifyDocs(this.me, {super.key});

  Future<void> send(BuildContext context, String kind) async {
    final a = await pickImage();
    final b = kind == 'carrier' && a != null ? await pickImage() : '';
    if (a == null || b == null || !context.mounted) return;
    await run(context, () async {
      if (kind == 'merchant') await db.collection('users').doc(uid).update({'kind': kind});
      await db.collection('verif').doc(uid).set({'name': me['name'], 'phone': me['phone'] ?? '', 'email': auth.currentUser!.email ?? '', 'kind': kind, 'img1': a, 'img2': b, 'status': 'pending', 'note': '', 't': now});
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('توثيق الحساب')),
        body: StreamBuilder<DocumentSnapshot<Doc>>(
          stream: db.collection('verif').doc(uid).snapshots(),
          builder: (c, s) {
            final v = s.data?.data();
            final state = {'pending': 'قيد المراجعة', 'approved': 'موثق ✅', 'rejected': 'مرفوض'}[v?['status']] ?? 'غير موثق';
            return ListView(padding: const EdgeInsets.all(16), children: [
              Text('الحالة: $state ${v?['note'] ?? ''}'),
              if (me['role'] == 'carrier') button('إرسال رخصة السياقة ثم البطاقة الرمادية', () => send(c, 'carrier')),
              if (me['role'] != 'carrier') button('تاجر: إرسال السجل التجاري', () => send(c, 'merchant')),
              if (me['role'] != 'carrier')
                button('أنا فرد (بلا وثائق)', () async {
                  if (await run(c, () => db.collection('users').doc(uid).update({'kind': 'individual'})) && c.mounted) say(c, 'تم');
                }),
            ]);
          },
        ),
      );
}

class MapPick extends StatefulWidget {
  final LatLng start;
  final String title;
  const MapPick(this.start, this.title, {super.key});
  @override
  State<MapPick> createState() => _MapPickState();
}

class _MapPickState extends State<MapPick> {
  late LatLng p = widget.start;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: FlutterMap(
          options: MapOptions(initialCenter: widget.start, initialZoom: 11, onTap: (a, x) => setState(() => p = x)),
          children: [
            TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'dz.naqel.naqel_cargo'),
            MarkerLayer(markers: [Marker(point: p, child: const Icon(Icons.location_pin, color: Colors.red, size: 36))]),
            const SimpleAttributionWidget(source: Text('OpenStreetMap')),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(onPressed: () => Navigator.pop(context, p), label: const Text('تأكيد المكان')),
      );
}

class NewRequest extends StatefulWidget {
  final Doc me;
  final String? id;
  final Doc? old, info;
  const NewRequest(this.me, {super.key, this.id, this.old, this.info});
  @override
  State<NewRequest> createState() => _NewRequestState();
}

class _NewRequestState extends State<NewRequest> {
  String from = geo.keys.first, to = geo.keys.elementAt(1), type = types.first;
  late String fromPlace = geo[from]!.first, toPlace = geo[to]!.first;
  final value = TextEditingController(), weight = TextEditingController(text: '1');
  final temp = TextEditingController(), load = TextEditingController(), tow = TextEditingController(), other = TextEditingController();
  final trucks = <int>{};
  bool share = false, busy = false;
  LatLng? a, b;

  @override
  void initState() {
    super.initState();
    final o = widget.old;
    if (o == null) return;
    from = '${o['from']}';
    to = '${o['to']}';
    type = '${o['type']}';
    fromPlace = geo[from]!.contains(o['fromPlace']) ? '${o['fromPlace']}' : geo[from]!.first;
    toPlace = geo[to]!.contains(o['toPlace']) ? '${o['toPlace']}' : geo[to]!.first;
    weight.text = '${o['weight']}';
    value.text = '${widget.info?['value'] ?? ''}';
    temp.text = '${o['temp'] ?? ''}';
    load.text = '${o['load'] ?? ''}';
    tow.text = '${o['tow'] ?? ''}';
    other.text = '${o['other'] ?? ''}';
    share = o['share'] == true;
    trucks.addAll(((o['trucks'] ?? []) as List).map((x) => (x as num).toInt()));
    if (widget.info?['fromPt'] != null) a = ll(widget.info!['fromPt']);
    if (widget.info?['toPt'] != null) b = ll(widget.info!['toPt']);
  }

  Future<LatLng?> choose(String wilaya, LatLng? old, String title) {
    final i = geo.keys.toList().indexOf(wilaya);
    final start = old ?? LatLng(coords[i][0].toDouble(), coords[i][1].toDouble());
    return Navigator.push<LatLng>(context, MaterialPageRoute(builder: (_) => MapPick(start, title)));
  }

  Future<void> post() async {
    final w = double.tryParse(weight.text) ?? 0, v = double.tryParse(value.text) ?? 0;
    final pa = a, pb = b;
    if (w <= 0 || w > 100 || v <= 0) return say(context, 'تحقق من الوزن والقيمة');
    if (trucks.isEmpty) return say(context, 'اختر نوع الشاحنة');
    if (pa == null || pb == null) return say(context, 'حدد المكانين على الخريطة');
    setState(() => busy = true);
    final km = max(1, (kmBetween(pa, pb) * 1.25).round());
    final wrong = await farFrom(pa, from, fromPlace) || await farFrom(pb, to, toPlace);
    if (!mounted) return;
    if (wrong) {
      setState(() => busy = false);
      return say(context, 'المكان على الخريطة لا يطابق الولاية والبلدية');
    }
    final ok = await run(context, () async {
      final data = <String, Object>{
        'km': km, 'from': from, 'to': to, 'fromPlace': fromPlace, 'toPlace': toPlace,
        'type': type, 'weight': w, 'share': share, 'trucks': trucks.toList(),
        'temp': trucks.contains(3) ? temp.text.trim() : '', 'load': trucks.contains(4) ? load.text.trim() : '',
        'tow': trucks.contains(11) ? tow.text.trim() : '', 'other': trucks.contains(12) ? other.text.trim() : '',
      };
      final info = {'phone': widget.me['phone'] ?? '', 'value': v, 'fromPt': [pa.latitude, pa.longitude], 'toPt': [pb.latitude, pb.longitude]};
      final DocumentReference<Doc> r;
      if (widget.id != null) {
        r = reqs.doc(widget.id);
        await r.update({...data, 'editedAt': now, 'offerPrices': <String, Object>{}, 'counters': <String, Object>{}});
      } else {
        r = await reqs.add({...data, 'shipperId': uid, 'shipperName': widget.me['name'], 'status': 'open', 'createdAt': now});
      }
      await r.collection('private').doc('info').set(info);
    });
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      say(context, 'تأكد من توثيق حسابك (أيقونة التوثيق)');
      setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.id == null ? 'طلب نقل جديد' : 'تعديل الطلب')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          pick('من', from, geo.keys.toList(), (v) => setState(() { from = v; fromPlace = geo[v]!.first; a = null; })),
          pick('بلدية الانطلاق', fromPlace, geo[from]!, (v) => setState(() => fromPlace = v)),
          pick('إلى', to, geo.keys.toList(), (v) => setState(() { to = v; toPlace = geo[v]!.first; b = null; })),
          pick('بلدية الوصول', toPlace, geo[to]!, (v) => setState(() => toPlace = v)),
          pick('نوع البضاعة', type, types, (v) => setState(() => type = v)),
          field(value, 'قيمة البضاعة (دج)', number: true),
          field(weight, 'الوزن (طن)', number: true, on: (_) => setState(() {})),
          const Text('نوع الشاحنة (واحد أو أكثر)', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          GridView.count(crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: .9, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), children: [
            for (var i = 0; i < truckTypes.length; i++)
              InkWell(
                onTap: () => setState(() => trucks.contains(i) ? trucks.remove(i) : trucks.add(i)),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: trucks.contains(i) ? const Color(0xFFD6E5FF) : Colors.white, border: Border.all(color: trucks.contains(i) ? brand : line, width: trucks.contains(i) ? 2 : 1), borderRadius: BorderRadius.circular(16)),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(truckIcons[i], style: const TextStyle(fontSize: 30)),
                    Text(truckTypes[i], textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
                  ]),
                ),
              ),
          ]),
          const SizedBox(height: 10),
          if (trucks.contains(3)) field(temp, 'درجة التبريد'),
          if (trucks.contains(4)) field(load, 'طبيعة الحمولة'),
          if (trucks.contains(11)) field(tow, 'نوع المركبة المراد جرها'),
          if (trucks.contains(12)) field(other, 'اكتب النوع'),
          SwitchListTile(value: share, onChanged: (v) => setState(() => share = v), title: const Text('أقبل مشاركة الشاحنة')),
          button(a == null ? '📍 مكان السلعة' : '✅ مكان السلعة', () async {
            final p = await choose(from, a, 'مكان السلعة');
            if (p != null && mounted) setState(() => a = p);
          }),
          button(b == null ? '🏁 مكان التسليم' : '✅ مكان التسليم', () async {
            final p = await choose(to, b, 'مكان التسليم');
            if (p != null && mounted) setState(() => b = p);
          }),
          if (predict(from, to, double.tryParse(weight.text) ?? 0, type, share) != null)
            Text('💡 السعر المقترح من النموذج: ${(predict(from, to, double.tryParse(weight.text) ?? 0, type, share)! / 50).round() * 50} دج'),
          button(widget.id == null ? 'نشر الطلب' : 'حفظ التعديلات', busy ? null : post),
        ]),
      );
}

class Detail extends StatefulWidget {
  final String id;
  final Doc me;
  const Detail(this.id, this.me, {super.key});
  @override
  State<Detail> createState() => _DetailState();
}

class _DetailState extends State<Detail> {
  final price = TextEditingController(), receiver = TextEditingController(), review = TextEditingController();
  String proofImg = '';
  DocumentReference<Doc> get ref => reqs.doc(widget.id);

  String pledgeImg = '';
  bool agreed = false;

  Future<void> offer() async {
    final p = double.tryParse(price.text) ?? 0;
    if (p <= 0) return say(context, 'اكتب سعراً صحيحاً');
    final ok = await run(context, () => sendOffer(widget.id, widget.me, p));
    if (mounted) say(context, ok ? 'أُرسل عرضك' : 'تأكد من توثيق حسابك');
  }

  Future<void> counter(String cid) async {
    final c = TextEditingController();
    final v = await showDialog<double>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('اقترح سعراً'),
        content: field(c, 'دج', number: true),
        actions: [TextButton(onPressed: () => Navigator.pop(d, double.tryParse(c.text)), child: const Text('إرسال'))],
      ),
    );
    if (v == null || v <= 0 || !mounted) return;
    await run(context, () => ref.update({
          'counters.$cid': {'price': v, 't': now},
          'hist': FieldValue.arrayUnion([{'c': cid, 'by': 'تاجر', 'p': v, 't': now}]),
          'lastNeg': {'by': 'shipper', 'name': widget.me['name'], 'txt': 'اقترح التاجر $v دج', 't': now},
        }));
  }

  Future<void> answerCounter(double? p) => run(context, () async {
        if (p != null) await ref.collection('offers').doc(uid).set({'price': p}, SetOptions(merge: true));
        await ref.update({
          if (p != null) 'offerPrices.$uid': p,
          if (p != null) 'hist': FieldValue.arrayUnion([{'c': uid, 'by': 'ناقل', 'p': p, 't': now}]),
          if (p != null) 'lastOffer': {'name': widget.me['name'], 'price': p, 't': now},
          'counters.$uid': null,
          'lastNeg': {'by': 'carrier', 'name': widget.me['name'], 'txt': p == null ? 'رفض الناقل اقتراحك' : 'قبل الناقل اقتراحك', 't': now},
        });
      });

  Widget history(Doc r, String cid) {
    final h = ((r['hist'] ?? []) as List).where((x) => x['c'] == cid).toList()..sort((a, b) => numOf(a['t']).compareTo(numOf(b['t'])));
    return Column(children: [for (final x in h) Text('${x['by']}: ${x['p']} دج', style: const TextStyle(fontSize: 12))]);
  }

  double score(Doc o, Doc r, double mn, double mx) {
    final m = RegExp(r'\d+(\.\d+)?').firstMatch('${o['truck']}');
    final cap = m == null ? null : double.tryParse(m.group(0)!);
    final a = mx == mn ? 1.0 : (mx - numOf(o['price'])) / (mx - mn);
    final rating = numOf(o['rating']) > 0 ? numOf(o['rating']) / 5 : .5;
    final fit = cap == null ? .6 : (cap >= numOf(r['weight']) ? 1.0 : .2);
    return .5 * a + .3 * rating + .2 * fit;
  }

  Widget offers(Doc r) {
    return StreamBuilder<QuerySnapshot<Doc>>(
      stream: ref.collection('offers').snapshots(),
      builder: (c, s) {
        final list = (s.data?.docs.toList() ?? <QueryDocumentSnapshot<Doc>>[]).where((o) => numOf(o.data()['createdAt']) >= numOf(r['editedAt'])).toList();
        final prices = list.map((o) => numOf(o.data()['price'])).toList();
        final mn = prices.isEmpty ? 0.0 : prices.reduce(min), mx = prices.isEmpty ? 0.0 : prices.reduce(max);
        list.sort((a, b) => score(b.data(), r, mn, mx).compareTo(score(a.data(), r, mn, mx)));
        return Column(children: [
          Text('العروض (${list.length})'),
          for (final o in list)
            FutureBuilder<DocumentSnapshot<Doc>>(
              future: db.collection('ratings').doc(o.id).get(),
              builder: (c2, rs) {
                final x = rs.data?.data();
                final rating = x == null || x['count'] == 0 ? 0.0 : double.parse(((x['sum'] as num) / (x['count'] as num)).toStringAsFixed(1));
                final d = o.data();
                return Card(
                  child: Column(children: [
                    ListTile(
                      title: Text('${d['carrierName']} · ${d['price']} دج${d['plan'] == 'premium' ? ' ⭐' : ''}'),
                      subtitle: Text('${rating > 0 ? '★ $rating' : 'بلا تقييم بعد'} · ${d['truck'] ?? ''}${d['docs'] == true ? ' · 📄' : ''}${d['pool'] != null ? ' · 🤝 مشترك' : ''}'),
                    ),
                    history(r, o.id),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                      FilledButton(
                        onPressed: () => run(context, () => ref.update({'status': 'accepted', 'carrierId': o.id, 'carrierName': d['carrierName'], 'price': d['price'], 'carrierTruck': d['truck'] ?? '', 'carrierRating': rating, 'groupId': d['pool']?['id']})),
                        child: const Text('قبول'),
                      ),
                      OutlinedButton(onPressed: () => counter(o.id), child: const Text('تفاوض')),
                    ]),
                  ]),
                );
              },
            ),
        ]);
      },
    );
  }

  Future<Doc> info() async => (await ref.collection('private').doc('info').get()).data() ?? <String, dynamic>{};

  Future<void> start() async {
    if (!agreed) return say(context, 'اقرأ التعهد ووافق عليه');
    await run(context, () async {
      final group = (await ref.get()).data()?['groupId'];
      var ids = [widget.id];
      if (group != null) {
        final s = await reqs.where('carrierId', isEqualTo: uid).get();
        ids = [for (final d in s.docs) if (d.data()['groupId'] == group && d.data()['status'] == 'accepted') d.id];
      }
      for (final id in ids) {
        final pt = (await reqs.doc(id).collection('private').doc('info').get()).data()?['fromPt'];
        if (!mounted) return;
        if (pt == null || !await near(context, ll(pt), 'مكان السلعة')) return;
      }
      for (final id in ids) {
        final p = reqs.doc(id).collection('pledge').doc(uid);
        if (!(await p.get()).exists) await p.set({'uid': uid, 'name': widget.me['name'], 'v': 1, 't': now, 'img': pledgeImg});
        await reqs.doc(id).update({'status': 'picked'});
      }
    });
  }

  Future<void> deliver() async {
    if (receiver.text.trim().isEmpty || proofImg.isEmpty) return say(context, 'اكتب اسم المستلم وأرفق صورة');
    await run(context, () async {
      final pt = (await info())['toPt'];
      if (!mounted) return;
      if (pt == null || !await near(context, ll(pt), 'مكان التسليم')) return;
      final p = ref.collection('proof').doc(uid);
      if (!(await p.get()).exists) await p.set({'uid': uid, 'receiver': receiver.text.trim(), 'img': proofImg, 't': now});
      await ref.update({'doneReq': {'t': now}});
    });
  }

  Future<void> rate(Doc r, int n) => run(context, () async {
        final batch = db.batch();
        batch.update(ref, {'rating': n, 'review': review.text.trim()});
        batch.set(db.collection('ratings').doc(r['carrierId'] as String), {'sum': FieldValue.increment(n), 'count': FieldValue.increment(1), 'last': widget.id}, SetOptions(merge: true));
        await batch.commit();
      });

  Future<void> report(Doc r) async {
    final c = TextEditingController();
    final x = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('اكتب ما حدث'),
        content: field(c, 'البلاغ'),
        actions: [TextButton(onPressed: () => Navigator.pop(d, c.text.trim()), child: const Text('إرسال'))],
      ),
    );
    if (x == null || x.isEmpty || !mounted) return;
    final target = r['shipperId'] == uid ? r['carrierId'] : r['shipperId'];
    final ok = await run(context, () => db.collection('tickets').add({'uid': uid, 'name': widget.me['name'], 'phone': widget.me['phone'] ?? '', 'role': widget.me['role'], 'type': 'إبلاغ', 'target': target, 'request': widget.id, 'text': x, 'status': 'جديدة', 't': now}));
    if (ok && mounted) say(context, 'وصل بلاغك إلى فريق الدعم');
  }

  List<Widget> actions(Doc r) {
    final shipper = r['shipperId'] == uid, carrier = r['carrierId'] == uid;
    final status = r['status'], cancel = r['cancel'] as Map?;
    return [
      if (status == 'open' && shipper) offers(r),
      if (status == 'open' && shipper)
        button('✏️ تعديل الطلب', () => run(context, () async {
              final i = await info();
              if (mounted) await go(context, NewRequest(widget.me, id: widget.id, old: r, info: i));
            })),
      if (status == 'open' && shipper)
        button('🗑️ حذف الطلب', () async {
          final ok = await run(context, () async {
            await ref.collection('private').doc('info').delete();
            await ref.delete();
          });
          if (ok && mounted) Navigator.pop(context);
        }),
      if (status == 'open' && !shipper) history(r, uid),
      if (status == 'open' && !shipper && r['counters']?[uid] != null) ...[
        Text('اقترح التاجر: ${r['counters'][uid]['price']} دج'),
        button('قبول الاقتراح', () => answerCounter(numOf(r['counters'][uid]['price']))),
        button('رفض', () => answerCounter(null)),
      ],
      if (status == 'open' && !shipper && predict('${r['from']}', '${r['to']}', numOf(r['weight']), '${r['type']}', r['share'] == true) != null)
        Text('💡 السعر المقترح: ${(predict('${r['from']}', '${r['to']}', numOf(r['weight']), '${r['type']}', r['share'] == true)! / 50).round() * 50} دج'),
      if (status == 'open' && !shipper) field(price, 'سعرك (دج)', number: true),
      if (status == 'open' && !shipper) button('إرسال العرض', offer),
      if (status == 'accepted' && carrier) ...[
        const Text('تعهد والتزام الناقل بمسؤولية البضائع'),
        for (final x in pledge) Text('• ${x.replaceAll(RegExp(r'<[^>]*>'), '')}'),
        button(pledgeImg.isEmpty ? 'صورة البضاعة عند الاستلام (اختيارية)' : '✅ الصورة جاهزة', () async {
          final i = await pickImage();
          if (i != null && mounted) setState(() => pledgeImg = i);
        }),
        CheckboxListTile(value: agreed, onChanged: (v) => setState(() => agreed = v == true), title: const Text('قرأت التعهد وأوافق عليه')),
        button('بدء النقل', start),
      ],
      if (status == 'accepted' && (shipper || carrier)) ...[
        if (cancel == null) button('طلب إلغاء', () => run(context, () => ref.update({'cancel': {'by': uid, 't': now}}))),
        if (cancel != null && cancel['by'] == uid) const Text('طلب الإلغاء في انتظار الطرف الآخر'),
        if (cancel != null && cancel['by'] != uid) button('أوافق على الإلغاء', () => run(context, () => ref.update({'status': 'cancelled'}))),
        if (cancel != null) button('إلغاء طلب الإلغاء', () => run(context, () => ref.update({'cancel': null}))),
      ],
      if (shipper || carrier)
        FutureBuilder<Doc>(
          future: info(),
          builder: (c, s) {
            final i = s.data;
            if (i == null) return const SizedBox.shrink();
            final pt = status == 'picked' ? i['toPt'] : i['fromPt'];
            return Column(children: [
              Text('القيمة المصرح بها: ${i['value'] ?? ''} دج'),
              if (status == 'picked') TripMap(r, i),
              if (carrier) button('📞 اتصال بالتاجر', () => openUrl('tel:${i['phone']}')),
              if (carrier && pt != null) button('🧭 الاتجاهات', () => openUrl('https://www.google.com/maps?q=${pt[0]},${pt[1]}')),
            ]);
          },
        ),
      if ((shipper || carrier) && status != 'open') button('⚠️ إبلاغ عن مخالفة', () => report(r)),
      if ((shipper || carrier) && (status == 'picked' || status == 'delivered') && r['carrierId'] != null)
        FutureBuilder<DocumentSnapshot<Doc>>(
          future: ref.collection('pledge').doc(r['carrierId'] as String).get(),
          builder: (c, s) => dataImage(s.data?.data()?['img']),
        ),
      if (status == 'picked' && carrier && r['doneReq'] == null) ...[
        field(receiver, 'اسم المستلم'),
        button(proofImg.isEmpty ? 'أرفق صورة التسليم' : '✅ الصورة جاهزة', () async {
          final i = await pickImage();
          if (i != null && mounted) setState(() => proofImg = i);
        }),
        button('إرسال إثبات التسليم', deliver),
      ],
      if (status == 'picked' && carrier && r['doneReq'] != null) const Text('في انتظار تأكيد صاحب البضاعة'),
      if (status == 'picked' && shipper && r['doneReq'] != null) ...[
        FutureBuilder<DocumentSnapshot<Doc>>(
          future: ref.collection('proof').doc(r['carrierId'] as String).get(),
          builder: (c, s) => Column(children: [Text('المستلم: ${s.data?.data()?['receiver'] ?? ''}'), dataImage(s.data?.data()?['img'])]),
        ),
        button('✅ أؤكد استلام البضاعة', () => run(context, () => ref.update({'status': 'delivered'}))),
      ],
      if (status == 'delivered' && shipper && r['rating'] == null) ...[
        field(review, 'رأيك (اختياري)'),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var n = 1; n <= 5; n++) IconButton(icon: const Icon(Icons.star, color: Colors.amber), tooltip: '$n', onPressed: () => rate(r, n)),
        ]),
      ],
      if ((shipper || carrier) && status != 'open') button('💬 المحادثة', () => Navigator.push(context, MaterialPageRoute(builder: (_) => Chat(widget.id, widget.me)))),
    ];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('تفاصيل الطلب')),
        body: StreamBuilder<DocumentSnapshot<Doc>>(
          stream: ref.snapshots(),
          builder: (c, s) {
            final r = s.data?.data();
            if (r == null) return const Center(child: Text('...'));
            final t = ((r['trucks'] ?? []) as List).map((i) => truckTypes[(i as num).toInt()]).join('، ');
            return ListView(padding: const EdgeInsets.all(16), children: [
              Text('${r['from']} (${r['fromPlace']}) ← ${r['to']} (${r['toPlace']})', style: Theme.of(c).textTheme.titleLarge),
              Text('${r['type']} · ${r['weight']} طن · ${r['km']} كم\n$t\n${r['temp'] ?? ''} ${r['load'] ?? ''} ${r['tow'] ?? ''} ${r['other'] ?? ''}'),
              Text('الحالة: ${statusText[r['status']] ?? ''}'),
              if (r['carrierName'] != null) Text('الناقل: ${r['carrierName']} · ${r['price']} دج'),
              ...actions(r),
            ]);
          },
        ),
      );
}

class Chat extends StatefulWidget {
  final String id;
  final Doc me;
  const Chat(this.id, this.me, {super.key});
  @override
  State<Chat> createState() => _ChatState();
}

class _ChatState extends State<Chat> {
  final text = TextEditingController();

  Future<void> send(String t, String img) async {
    if (t.isEmpty && img.isEmpty) return;
    final time = now;
    final ok = await run(context, () async {
      await reqs.doc(widget.id).collection('messages').add({'from': uid, 'name': widget.me['name'], 'text': t, 'img': img, 't': time});
      await reqs.doc(widget.id).update({'lastMsg': {'from': uid, 't': time}});
    });
    if (ok) text.clear();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('المحادثة')),
        body: Column(children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Doc>>(
              stream: reqs.doc(widget.id).collection('messages').orderBy('t', descending: true).snapshots(),
              builder: (c, s) => ListView(reverse: true, children: [
                for (final m in s.data?.docs ?? <QueryDocumentSnapshot<Doc>>[])
                  ListTile(
                    title: Text('${m.data()['name']}', style: const TextStyle(fontSize: 12)),
                    subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${m.data()['text']}'), dataImage(m.data()['img'])]),
                    tileColor: m.data()['from'] == uid ? Colors.blue.shade50 : null,
                  ),
              ]),
            ),
          ),
          SafeArea(
            child: Row(children: [
              IconButton(icon: const Icon(Icons.image), onPressed: () async {
                final i = await pickImage();
                if (i != null) await send('', i);
              }),
              Expanded(child: TextField(controller: text, maxLength: 1000, decoration: const InputDecoration(hintText: 'اكتب رسالة', counterText: ''))),
              IconButton(icon: const Icon(Icons.send), onPressed: () => send(text.text.trim(), '')),
            ]),
          ),
        ]),
      );
}

// بريد التواصل الذي يظهر في صفحة الخصوصية: اكتبه هنا
const contactEmail = 'CONTACT_EMAIL';
const faq = [{"q":"ما هو تطبيق Naqel Cargo؟","a":"Naqel Cargo منصة جزائرية تربط أصحاب البضائع بالناقلين. التاجر ينشر طلبه، والناقلون يرسلون عروضهم، ثم يتفقان ويتابع التاجر الشاحنة حتى التسليم، مع تقييم للناقل ونقل مشترك لتقليل الكلفة.","k":["ما هو+تطبيق","ما هذا","ما هي ناقل","ما هو+ناقل","عن التطبيق","فكره التطبيق","نقل كارغو","شرح التطبيق","كيف يعمل التطبيق","كيف نخدم"]},{"q":"كيف أنشئ حساباً وما الفرق بين الدورين؟","a":"من شاشة الدخول اضغط «أنشئ حساباً»، واكتب اسمك وهاتفك، واختر دورك:\n• صاحب بضاعة: ينشر الطلبات ويقبل العروض.\n• ناقل: يرسل العروض وينفذ الرحلات.\nثم أكّد بريدك الإلكتروني. لا يمكن تغيير الدور بعد التسجيل، فأنشئ حساباً آخر ببريد مختلف إن احتجت.","k":["انشاء حساب","انشئ حساب","تسجيل","حساب جديد","سجل","الفرق بين","اي دور","اختار الدور","كيف ندخل"]},{"q":"كيف أنشر طلب نقل؟","a":"من الرئيسية اضغط «شحنة جديدة» (لصاحب البضاعة):\n1) اختر ولاية وبلدية الانطلاق والوصول.\n2) اختر نوع البضاعة والوزن.\n3) فعّل «أقبل مشاركة الشاحنة» إن أردت تقاسم الكلفة.\n4) اضغط «نشر الطلب».\nيصل الطلب إلى الناقلين فيرسلون عروضهم.","k":["انشر","نشر طلب","طلب جديد","شحنه جديده","اضيف طلب","اطلب نقل","كيف اطلب","انشاء طلب","نشحن","نبعث طلب","نحط طلب","كيفاش نطلب"]},{"q":"كيف أرسل عرضاً (للناقل)؟","a":"من «الطلبات المتاحة» افتح الطلب، واكتب سعرك وملاحظة عن موعد التحميل، ثم اضغط «إرسال العرض». يظهر لك سعر مقترح من النموذج للاستئناس فقط، ويمكنك تعديل عرضك قبل قبوله.","k":["ارسل عرض","قدم عرض","عرض سعر","كيف اعرض","كيف اقدم عرض","قدّم عرض","نبعث عرض"]},{"q":"كيف يُحسب السعر التقديري؟","a":"يحسبه التطبيق من المسافة بين الولايتين، والوزن، ونوع البضاعة، وهل الشاحنة مشتركة. هو تقدير تجريبي مدرَّب على بيانات اصطناعية، وليس سعر السوق. السعر النهائي يتفق عليه التاجر والناقل.","k":["السعر التقديري","كيف يحسب","كيف يحدد السعر","كيف السعر","سعر مقترح","نموذج التسعير","كيف حسب","سعر متوقع","السعر المتوقع"]},{"q":"كيف يقدر التطبيق الأسعار ويرتب العروض؟","a":"في التطبيق:\n1) نموذج تسعير (شبكة عصبية) يقدّر سعر الرحلة.\n2) ترتيب العروض بدرجة ملاءمة: السعر 50% والتقييم 30% والحمولة 20%.\n3) تجميع الطلبات للنقل المشترك.\n4) هذا المساعد للأسئلة الشائعة.\nتجد مواصفات النموذج ودقته في «التقارير».","k":["ذكاء+اصطناعي","ذكاء اصطناعي","الذكاء","نموذج","شبكه عصبيه","ذكي","اي ات"]},{"q":"كيف أقارن العروض وأقبل أحدها؟","a":"من «طلباتي» افتح الطلب لترى العروض مرتبة بدرجة الملاءمة. الأفضل يحمل وسم «الأنسب ⭐» وأرخصها «الأرخص»، وتظهر عبارة تقارن السعر بالمتوقع. اضغط «قبول» على ما تختاره، وبعدها تفتح المحادثة مع الناقل.","k":["قارن","مقارنه","العروض","اقبل","قبول","اختار ناقل","الانسب","الارخص","ملاءمه","ملاءمة"]},{"q":"كيف يعمل النقل المشترك (3 تجار في شاحنة)؟","a":"فعّل «أقبل مشاركة الشاحنة» عند نشر الطلب. إذا وُجد تاجران أو ثلاثة لنفس المسار (ولاية الانطلاق والوصول) يظهر للناقل عرض «رحلة مشتركة»، فيضع سعراً إجمالياً واحداً للشاحنة ويُقسَّم بين التجار بحسب وزن كل واحد، ويقبل كل تاجر حصته بنفسه.","k":["مشترك","مشاركه","شاركه","تجار","ثلاث","تقاسم","شاحنه واحده","نتشاركو"]},{"q":"كيف يبدأ الناقل الرحلة ويسلّم؟","a":"بعد أن يقبل التاجر عرضك تجد الرحلة في «رحلاتي». افتحها واضغط «بدأت الرحلة» (فيبدأ إرسال موقعك)، وعند الوصول اضغط «تم التسليم». في الرحلة المشتركة يبدأ الضغط على «بدأت الرحلة» كل طلبات المجموعة معاً.","k":["بدء الرحله","ابدا الرحله","ابدأ الرحله","تم التسليم","كيف انفذ","بعد قبول عرضي","رحلاتي","ابدا"]},{"q":"كيف أتتبع شحنتي؟","a":"عندما يضغط الناقل «بدأت الرحلة» يرسل هاتفه موقعه، فتظهر الشاحنة على الخريطة داخل صفحة الطلب وفي تبويب «الخريطة». يلزم أن يمنح الناقل صلاحية الموقع وأن يبقى التطبيق مفتوحاً على شاشته.","k":["تتبع","اتتبع","موقع الشاحنه","وين الشاحنه","الخريطه","خريطه","gps","وين وصلت"]},{"q":"لماذا لا تظهر الخريطة؟","a":"تحقق من:\n1) أن حالة الطلب «في الطريق»، أي أن الناقل ضغط «بدأت الرحلة».\n2) أن هاتف الناقل يسمح بالموقع ويعمل GPS والتطبيق مفتوح على الشاشة.\n3) أن عندك إنترنت لتحميل الخريطة.\nإن ظهرت عبارة «في انتظار أول موقع» فالناقل لم يرسل موقعه بعد.","k":["خريطه+لا تظهر","خريطه+ما تظهر","خريطه+فارغه","خريطه+مشكله","خريطه+مطلعتش","خريطه+ماظهرت","خريطه+لماذا","خريطه+علاش"]},{"q":"كيف أقيّم الناقل؟","a":"بعد أن يضغط الناقل «تم التسليم» تظهر لصاحب البضاعة نجوم التقييم داخل الطلب، فاختر من 1 إلى 5. يظهر متوسط تقييم الناقل مع عروضه، ويدخل في ترتيب العروض.","k":["قيم","تقييم","نجوم","اقيم","نقيم"]},{"q":"كيف أتواصل مع الناقل أو التاجر وأرسل صورة؟","a":"بعد قبول العرض تظهر بطاقة «المحادثة» داخل صفحة الطلب للتاجر والناقل، وفيها إرسال نص أو صورة (تُضغط لتكون خفيفة).","k":["محادثه","دردشه","رساله","رسائل","ارسل صوره","صوره","كلم الناقل","تواصل مع الناقل","تواصل مع التاجر"]},{"q":"كيف تعمل الإشعارات؟","a":"تصلك تنبيهات داخل التطبيق (طلب جديد، عرض جديد، قبول عرض، رسالة...) وتُحفظ في تبويب «إشعارات». تعمل حالياً والتطبيق مفتوح فقط، ولا تصل وهو مغلق.","k":["اشعار","تنبيه","جرس","تنبيهات"]},{"q":"لم تصلني رسالة تأكيد البريد","a":"ابحث في الرسائل غير المرغوب فيها (Spam)، فرسائل التطبيق تصل غالباً إليها. اضغط الرابط ثم ارجع واضغط «أكدت بريدي». لا تكثر من «أعد إرسال الرسالة»، وانتظر دقيقة على الأقل بين كل محاولة.","k":["تاكيد البريد","رساله التاكيد","لم تصلني","ما وصلت","رابط التاكيد","تفعيل الحساب","البريد","ايميل","email","ماوصلتنيش"]},{"q":"نسيت كلمة السر","a":"من شاشة الدخول اكتب بريدك ثم اضغط «نسيت كلمة السر؟»، فيصلك رابط لإعادة التعيين (ابحث أيضاً في الرسائل غير المرغوب فيها).","k":["نسيت كلمه","كلمه السر","كلمه المرور","استرجاع","password","نسيت الرمز","استعاده الحساب"]},{"q":"كيف أعدّل بياناتي أو بيانات شاحنتي؟","a":"من تبويب «حسابي» تعدّل الاسم والهاتف، وللناقل نوع الشاحنة وحمولتها (مثل: شاحنة 10 طن). الحمولة مهمة لأنها تدخل في ترتيب عروضك.","k":["عدل بياناتي","تعديل","غير اسمي","نوع الشاحنه","شاحنتي","ملفي","غير هاتفي"]},{"q":"كيف أحذف حسابي؟","a":"من «حسابي» انزل إلى «حذف الحساب»، واكتب كلمة السر، ثم اضغط الزر مرتين للتأكيد. يُحذف حسابك وبياناتك الشخصية نهائياً، وتبقى طلباتك السابقة في النظام.","k":["حذف+حساب","مسح+حساب","حذف","احذف","امسح","الغاء حسابي","مسح حسابي"]},{"q":"كيف أدفع؟","a":"لا يوجد دفع داخل التطبيق حالياً. يتفق التاجر والناقل على السعر وطريقة الدفع بينهما (عبر المحادثة مثلاً).","k":["دفع","ادفع","الدفع","فلوس","مبلغ","كيف ندفع","بطاقه","سداد","نخلص"]},{"q":"أين التقارير وكشف الحساب؟","a":"في «التقارير» إحصاءات طلباتك (عددها وحالاتها، ومجموع الأرباح للناقل أو المصاريف للتاجر)، وفي «كشف الحساب» قائمة الرحلات المكتملة ومجموعها. تصل إليهما من الرئيسية.","k":["تقرير","تقارير","كشف الحساب","ارباح","مصاريف","احصائيات"]},{"q":"أي الولايات والبلديات يغطيها التطبيق؟","a":"يغطي التطبيق الولايات الـ 69 وبلدياتها (1541 بلدية). يُحسب السعر التقديري والتجميع في الرحلة المشتركة على مستوى الولاية.","k":["بلديه","بلديات","ولايه","ولايات","69","مناطق","نغطي","تغطيه","المسافات"]},{"q":"هل توجد «شاحنة متاحة» ورحلات العودة؟","a":"الناقل: من الرئيسية اضغط «شاحنتي المتاحة»، واختر المسار والسعة الفارغة والموعد، وفعّل «رحلة عودة» لتفادي العودة فارغاً، ثم «نشر».\nالتاجر: من «شاحنات متاحة» يرى الشاحنات المنشورة ويضغط «اطلب نقلاً على هذا المسار» فيُفتح نموذج الطلب جاهزاً.","k":["رحله العوده","شاحنه متاحه","عوده فارغه","فارغه","نشر مساري","متاح للعمل"]},{"q":"ماذا أفعل في الطوارئ؟","a":"من الرئيسية اضغط «الطوارئ»: أرقام اتصال مباشر (الشرطة 17، الحماية المدنية 14، الدرك الوطني 1055) وزر «إرسال تنبيه طوارئ» يرسل موقعك إلى أطراف رحلاتك النشطة ويفتح رسالة قصيرة برابط موقعك. التطبيق لا يتصل بالجهات الرسمية آلياً.","k":["طوارئ","حادث","سرقه","نجده","استغاثه","شرطه"]},{"q":"كيف أتواصل مع الدعم أو أقدم شكوى؟","a":"من الرئيسية اضغط «الدعم»، اختر النوع (مشكلة فنية أو شكوى أو اقتراح)، واكتب رسالتك ثم «إرسال». تصل إلى مطوّر التطبيق، وتجد رسائلك السابقة وحالتها في الصفحة نفسها.","k":["دعم","شكوى","شكاوي","مساعده","تواصل معكم","مشكله فنيه","اتصل","خدمه الزبائن","الدعم الفني","نبلغ"]},{"q":"هل التطبيق مجاني؟ وماذا عن الاشتراكات؟","a":"التطبيق مجاني، دون اشتراكات أو عمولات.","k":["اشتراك","اشتراكات","باقه","premium","مميزه","اعلان","عمولات","مجاني","تكلفه التطبيق"]},{"q":"لا أرى أي طلبات (ناقل)","a":"الناقل يرى الطلبات المفتوحة فقط (التي لم يُقبل لها عرض بعد). تأكد أنك سجلت بدور «ناقل» وأن بريدك مؤكد وأن الإنترنت يعمل. إن ظهرت رسالة حمراء بخطأ فاضغط «إعادة المحاولة»، وإن تكررت فسجّل الخروج ثم الدخول.","k":["لا اجد طلبات","لا توجد طلبات","ما في طلبات","طلبات فارغه","لا يظهر الطلب","ما ظهر الطلب","الطلب ما","مكاش طلبات","ما لقيت طلب"]},{"q":"كيف أتفاوض على السعر؟","a":"التاجر: في صفحة الطلب اكتب سعراً في خانة «اقترح سعراً» بجانب العرض واضغط «تفاوض».\nالناقل: يصله تنبيه ويجد الاقتراح في «عروضي» أو في صفحة الطلب، فيضغط «قبول الاقتراح» (فيتحدث عرضه) أو «رفض».\nبعد الاتفاق يضغط التاجر «قبول» على العرض.","k":["تفاوض","نفاوض","اقتراح سعر","اقترح سعر","خفض السعر","نزل السعر","مساومه","عروضي"]},{"q":"كيف أرفع وثائقي كناقل؟","a":"من «حسابي» تجد بطاقة «وثائقي»: لوحة الترقيم، رقم رخصة السياقة، تاريخ انتهاء التأمين، وصورتا الرخصة والبطاقة الرمادية. عند اكتمالها تظهر للتجار عبارة «وثائق مُدخلة» مع عروضك. الصور لا يراها غيرك، ولا تُراجَع من إدارة التطبيق في هذه النسخة.","k":["وثائق","وثيقه","رخصه","تامين","بطاقه رماديه","لوحه ترقيم","رفع وثائق"]},{"q":"كيف أعرف المسافة والوقت المتوقع للوصول؟","a":"في صفحة أي طلب يظهر سطر «🛣️» بأقصر طريق بالسيارات بين مركزي الولايتين وزمن القيادة التقريبي. وأثناء الرحلة يُحسب المتبقي والوصول المتوقع من موقع الشاحنة، ويُرسم المسار على الخريطة. الحساب بخدمة خرائط مفتوحة (OSRM) وهو تقديري.","k":["كم يستغرق","وقت الوصول","زمن الوصول","متى توصل","اقصر طريق","مسار","المسافه الطرقيه","كم كيلومتر"]}];
const ai = {"mu":[731.36,3.3058,2.4449,6.2712,0.79399,0.19531,0.20588,0.19656,0.20363,0.19862,0.30162],"sd":[556.44,3.4603,3.8232,0.88647,0.89988,0.39644,0.40434,0.3974,0.40269,0.39897,0.45896],"W":[[[-0.13198,0.27356,0.12355,0.13015,-0.2137,-0.17081,-0.15905,0.26486,-0.06536,0.087328,-0.18993,0.17874,0.093003,-0.18387,-0.092111,-0.21345,-0.062088,-0.11765,-0.052098,0.03393,0.13743,-0.27154,-0.14422,-0.023278,-0.18384,0.15219,-0.20908,0.14686,0.0056138,-0.35292,0.19564,-0.23154],[-0.27674,0.35701,0.0445,0.010297,-0.040025,-0.27409,0.07243,-0.028776,-0.13291,-0.018089,-0.19011,0.30452,-0.063967,0.24547,-0.12078,-0.00047454,0.056924,-0.21631,0.28624,0.27402,0.24596,0.1052,-0.010457,0.15657,-0.21314,-0.13084,-0.28677,-0.033888,-0.13958,-0.23454,0.26097,-0.14124],[-0.20439,0.018457,-0.37217,0.015148,-0.019845,0.12082,0.12319,-0.14028,-0.40162,0.29301,0.052907,0.13353,0.1697,-0.053166,0.042696,0.032557,0.15437,0.10499,-0.20257,0.19691,-0.20451,-0.095727,-0.053003,-0.14283,0.10246,-0.05984,-0.14988,0.25366,0.11992,0.026964,0.26273,-0.067257],[-0.010977,-0.019477,-0.35999,-0.10394,-0.23021,0.34417,0.13116,0.20909,0.29742,-0.0031029,0.0034221,0.2329,0.045438,-0.046145,-0.044635,-0.089774,0.43549,0.34353,0.42001,-0.064149,0.41839,-0.30462,0.52857,0.37186,0.17629,0.45099,-0.068557,-0.3795,-0.11709,-0.03623,0.38529,0.27618],[-0.35512,0.21344,0.18518,-0.33542,-0.11345,-0.023008,0.36799,-0.049405,0.022959,0.31593,0.015773,0.50875,0.38121,-0.36071,-0.020029,0.10988,0.12173,-0.1269,-0.10755,-0.25227,-0.018554,0.012605,0.34594,-0.0064273,-0.2308,-0.057558,0.19249,-0.1909,0.3776,0.25045,-0.044054,0.15863],[-0.3312,0.25635,0.21713,0.29424,-0.10554,0.30375,-0.40741,-0.28268,-0.54967,0.089564,0.23374,-0.52903,0.023109,-0.1,0.30707,-0.39722,0.35773,-0.35478,0.52954,-0.18929,-0.36436,-0.5264,0.54538,0.43774,-0.056005,0.21801,0.38895,0.17202,-0.11218,-0.50399,-0.23677,0.5115],[0.55331,0.1761,-0.51952,0.031824,0.22866,0.62334,0.42597,0.43628,0.13578,-0.31728,-0.59422,0.31454,-0.051847,-0.20776,-0.61297,0.27188,-0.70467,-0.46923,-0.28175,0.012393,0.4424,-0.27446,0.050753,-0.43662,-0.21717,0.0042563,0.28571,0.17128,-0.039383,0.063831,-0.067863,-0.35457],[-0.24335,-0.54225,0.52368,0.12432,0.34568,-0.024566,0.33419,-0.17756,-0.045531,-0.57494,-0.56817,0.26418,-0.22136,-0.14273,0.1021,-0.45944,0.39408,0.56324,0.46404,-0.15981,-0.72914,0.59341,-0.051764,0.46822,0.44958,0.44875,-0.35001,0.075619,0.50699,-0.20082,-0.42264,0.091791],[0.32063,0.1248,0.17125,-0.60634,0.30663,0.34918,-0.29068,-0.1185,0.29439,0.28865,0.31175,0.41295,-0.072351,-0.30184,0.03476,0.36318,0.19683,0.051875,-0.21153,0.14295,0.27386,0.043068,-0.18764,0.46827,0.45331,-0.51105,-0.38268,-0.2746,-0.23849,-0.47452,-0.3791,0.109],[-0.23313,0.35332,-0.49558,-0.67711,-0.017428,-0.36359,-0.39034,-0.047658,0.44397,-0.013732,0.48184,-0.36885,-0.23198,-0.14938,0.31698,0.13286,0.42844,0.76032,0.042437,-0.073736,0.47797,-0.2285,-0.2713,-0.55471,-0.67341,0.55137,0.49323,0.0082934,-0.31969,0.11359,-0.11052,-0.44731],[-0.076481,0.15084,0.22743,-0.1428,0.26628,0.14929,0.060904,-0.021808,-0.098633,0.01518,0.097208,0.15191,-0.56075,-0.08792,-0.56686,-0.2292,0.13414,0.33964,-0.14124,0.0024492,-0.15957,0.053313,0.084852,-0.23354,-0.10727,0.064394,0.035943,-0.18115,-0.26839,0.14385,-0.0050793,0.30717]],[[0.23444,0.11782,-2.2904e-193,-0.26745,0.077101,0.29872,0.42234,-0.11747,-0.029191,0.10469,-0.031881,0.38277,0.10742,-0.14628,0.13562,0.23709],[-0.35824,0.16723,1.6166e-197,0.3952,0.090189,0.34188,-0.022586,-0.24947,0.34818,-0.44641,-0.045069,0.37801,0.25023,-0.042398,-0.0074651,0.0055611],[0.0069391,-0.18024,-3.9948e-194,0.2125,0.20818,0.35075,-0.16803,-0.11452,-0.058195,0.15699,0.12734,0.42059,-0.2734,-0.30005,-0.35265,0.33743],[0.27089,-0.36304,-9.55e-189,0.041372,-0.22725,0.39816,0.32153,-0.36782,-0.037451,0.49232,0.10258,0.077632,0.336,0.27526,0.29738,0.36317],[0.078936,-0.33668,-2.9005e-192,-0.15412,-0.094153,0.4356,-0.11532,-0.054162,0.15703,0.21353,-0.13297,-0.10974,-0.29922,0.060963,0.13013,0.24198],[0.47985,-0.18254,1.8215e-193,0.16539,-0.13837,0.45556,-0.21217,0.25256,-0.18036,0.32299,0.15357,0.47463,-0.3764,-0.084179,0.26684,0.14809],[0.20324,0.054484,7.9575e-196,0.070499,0.18265,0.40216,-0.21035,-0.22704,0.43827,0.29788,0.10741,0.20414,-0.3902,-0.29319,-0.16814,0.010319],[0.15574,-0.38211,-5.1308e-187,0.38078,-0.2478,0.13448,-0.02347,0.15517,0.24118,-0.33391,0.40342,0.33632,0.25616,0.057566,-0.038506,0.04361],[0.37102,0.15867,-9.849e-188,-0.28067,0.52904,0.29582,0.41388,-0.38558,0.11948,-0.31861,0.40414,0.31386,0.1509,-0.096757,-0.13489,-0.11045],[-0.19262,0.15681,-2.2819e-191,0.41785,0.45195,0.1784,0.33341,0.21907,0.39554,0.062449,0.15435,-0.12469,0.21414,0.012437,-0.27882,0.26989],[0.26742,-0.20468,-4.0287e-190,0.082418,-0.61702,0.37626,0.19017,0.15314,0.28329,0.23245,0.44411,0.11026,-0.19634,-0.36991,0.077274,0.2788],[0.17674,-0.2915,-3.9715e-190,-1.1759,0.17737,0.13746,-0.021228,-0.21183,0.35814,-0.14516,0.091136,0.27206,-0.1141,0.010376,0.12775,0.37068],[-0.11969,0.20302,9.6763e-197,-0.1642,0.10635,0.47922,0.14216,-0.23235,0.23817,0.0027786,-0.1329,-0.12252,-0.31407,-0.27643,-0.34657,0.24338],[-0.0972,-0.17424,-3.2702e-189,-0.073283,0.47663,-0.091151,-0.081928,-0.39759,-0.049268,-0.277,-0.091658,-0.15533,-0.43401,-0.093959,-0.20887,0.053583],[0.18023,0.039604,2.7948e-187,0.15655,-0.18968,-0.11078,0.44785,0.20406,-0.026406,0.049043,0.40444,0.3539,-0.34555,-0.23806,-0.25144,0.19087],[0.27061,-0.17833,2.079e-196,0.16649,-0.42767,-0.0036431,0.33463,0.18912,0.25604,0.27531,-0.09453,0.13452,-0.094717,-0.22937,-0.25265,0.11758],[-0.26698,-0.22524,5.6986e-192,-0.16508,0.10058,0.38501,0.17616,0.093428,0.31621,-0.0042799,-0.14388,0.1348,0.11252,0.095784,-0.037973,-0.15773],[0.027932,-0.18618,1.6464e-194,-0.073523,0.010369,0.52523,0.25856,-0.33534,-0.059273,-0.19568,0.015466,-0.057085,-0.20214,-0.22841,-0.2654,0.47294],[-0.17617,-0.087252,-9.4837e-196,0.25743,-0.2629,0.075096,0.48269,0.20173,0.36147,-0.12467,-0.051689,0.26491,0.3381,-0.0073593,-0.035225,-0.0091869],[0.11477,-0.27315,-4.6396e-194,-0.13715,0.51415,-0.1505,-0.31902,0.039741,-0.1346,-0.19291,-0.24097,0.0094227,0.31822,-0.31469,-0.13939,-0.30794],[-0.14467,0.22767,-4.7874e-194,0.36294,-0.52844,0.31527,0.37912,-0.10538,0.18599,0.030765,0.091212,0.4915,0.22075,0.24907,-0.3606,0.36634],[0.44667,-0.30412,5.8452e-188,0.070576,0.29024,0.37624,-0.13773,0.15089,-0.013176,-0.18885,-0.08729,0.35679,-0.031031,-0.028715,-0.21416,0.40412],[0.12708,0.12796,-5.1195e-196,-0.3701,-0.13379,0.001179,0.32484,-0.061683,-0.053031,0.37954,0.097099,0.17128,0.14815,0.033635,-0.38708,0.46907],[0.30216,-0.21273,2.4639e-190,0.23144,0.081525,0.21503,0.48151,0.12068,-0.010169,0.044612,0.043641,0.36225,-0.38732,-0.0040563,0.071806,0.47688],[0.06303,0.13244,-2.7123e-189,0.27497,-0.18145,0.078002,0.36734,-0.31767,0.011507,0.274,0.32414,0.2504,0.014407,-0.024162,-0.11298,0.058599],[-0.098938,0.19212,-2.5347e-195,-0.22896,0.21881,0.45162,-0.101,-0.051307,0.15067,0.057807,-0.18513,0.39919,0.45379,-0.042388,0.041225,0.44071],[0.2958,-0.33069,8.5556e-196,-0.016207,0.74925,0.31344,0.4512,0.21365,0.12135,-0.20662,0.4847,0.3827,-0.37766,0.20792,0.13958,0.15848],[0.065969,-0.139,1.414e-187,-0.12557,0.55487,-0.26364,-0.038409,-0.05037,0.10704,0.31217,0.0090407,-0.02265,0.26067,0.031269,-0.3588,0.031646],[-0.074135,-0.2942,-7.3014e-198,-0.079885,0.3018,0.086111,0.23328,-0.1066,-0.07903,0.27554,0.020127,0.51157,-0.29026,-0.10767,-0.25425,0.54927],[0.15014,-0.016135,5.8497e-188,0.085647,-0.45117,0.42941,-0.054537,-0.28297,-0.13264,0.10821,0.20641,-0.15587,-0.21706,-0.13302,-0.12113,0.1174],[0.042661,-0.059452,5.28e-191,-0.27666,0.37919,0.45741,0.065045,-0.23024,0.24941,0.076852,-0.1346,-0.098891,0.15756,0.039842,-0.52774,-0.041907],[0.050782,0.03144,-1.4736e-186,-0.34815,-0.092982,-0.032947,0.30349,-0.26949,0.0001253,0.026226,0.35989,0.44204,0.1616,-0.1292,0.019071,0.016223]],[[0.27337],[0.0086541],[3.0143e-195],[0.16293],[-0.53019],[0.65703],[0.46604],[-0.3638],[0.51667],[0.19785],[0.63437],[0.48977],[0.10679],[-0.51473],[-0.24874],[0.19632]]],"b":[[0.34585,-0.139,-0.20506,0.3485,-0.59423,0.29588,0.59557,0.3473,0.13001,0.31029,0.27706,0.31157,0.66294,-0.30114,0.57305,0.26547,0.042484,-0.091609,-0.14529,-0.68422,0.061291,0.32988,-0.087542,0.10484,0.53429,-0.08263,0.50822,-0.29476,-0.02653,0.41525,0.33697,0.57869],[0.10069,0.19113,-0.34436,-0.31752,-0.79139,-0.12148,0.0084722,-0.031802,0.23181,0.59068,0.46428,0.10226,-0.212,-0.15713,-0.034245,0.096122],[0.35025]],"meta":{"n":20000,"mae":5302,"mape":8.5,"r2":0.969,"arch":"11-32-16-1"}};
const pledge = ["أتحمل المسؤولية القانونية عن البضاعة من لحظة استلامها إلى غاية تسليمها الفعلي للمستلم المحدد.","أتحمل مسؤولية أي فقدان كلي أو جزئي أو نقصان في الكمية أو الوزن أو تلف أو ضرر يلحق بالبضاعة نتيجة فعلي أو إهمالي أو إخلالي بالتزامات النقل.","ألتزم بتعويض صاحب البضاعة عن الأضرار والخسائر المثبتة وفقا للقيمة المصرح بها والوثائق المقدمة وطبقا للقوانين المعمول بها.","أتعهد بعدم تسليم البضاعة لأي شخص غير المستلم المحدد دون موافقة صاحبها.","ألتزم بإبلاغ صاحب البضاعة وإدارة التطبيق فورا عند وقوع أي حادث أو ظرف يؤثر على سلامة الشحنة.","أقر بأنني اطلعت على حالة البضاعة وكميتها عند الاستلام وأتحمل مسؤولية المحافظة عليها خلال فترة النقل."];
const support = ['LaNxcT9yc2TvbEihVlBi1knbUOm2', 'xh6QnLO5kOcMwXZ5DlwUbGvhqBA2', 'TEohoMS0jOUwzECc9ASqod5Weiw2'];
final phoneRe = RegExp(r'^0[567][0-9]{8}$');
final notices = ValueNotifier<List<String>>([]);

double numOf(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
int newest(QueryDocumentSnapshot<Doc> a, QueryDocumentSnapshot<Doc> b) => numOf(b.data()['createdAt'] ?? b.data()['t']).compareTo(numOf(a.data()['createdAt'] ?? a.data()['t']));
Future<void> go(BuildContext c, Widget w) => Navigator.push<void>(c, MaterialPageRoute(builder: (_) => w));
Future<void> openUrl(String u) async => launchUrl(Uri.parse(u), mode: LaunchMode.externalApplication);
double kmBetween(LatLng a, LatLng b) => const Distance().as(LengthUnit.Meter, a, b) / 1000;
LatLng ll(dynamic l) => LatLng(numOf(l[0]), numOf(l[1]));

double? predict(String a, String b, double w, String type, bool share) {
  final keys = geo.keys.toList(), i = keys.indexOf(a), j = keys.indexOf(b);
  if (i < 0 || j < 0 || w <= 0) return null;
  var km = 25.0;
  if (i != j) {
    const p = pi / 180;
    final la = numOf(coords[i][0]), lo = numOf(coords[i][1]), lb = numOf(coords[j][0]), lc = numOf(coords[j][1]);
    final h = pow(sin((lb - la) * p / 2), 2) + cos(la * p) * cos(lb * p) * pow(sin((lc - lo) * p / 2), 2);
    km = 2 * 6371 * asin(sqrt(h)) * 1.25;
  }
  final t = types.indexOf(type);
  final raw = <double>[km, w, km * w / 1000, log(km), log(w), for (var k = 0; k < 5; k++) k == t ? 1.0 : 0.0, share ? 1.0 : 0.0];
  final mu = ai['mu'] as List, sd = ai['sd'] as List, ws = ai['W'] as List, bs = ai['b'] as List;
  var x = <double>[for (var n = 0; n < raw.length; n++) (raw[n] - numOf(mu[n])) / numOf(sd[n])];
  for (var layer = 0; layer < ws.length; layer++) {
    final m = ws[layer] as List, bias = bs[layer] as List;
    final y = <double>[];
    for (var o = 0; o < bias.length; o++) {
      var z = numOf(bias[o]);
      for (var n = 0; n < x.length; n++) {
        z += x[n] * numOf((m[n] as List)[o]);
      }
      y.add(layer < ws.length - 1 ? max(0.0, z) : z);
    }
    x = y;
  }
  return exp(x[0]);
}

Future<Position?> position() async {
  try {
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    if (p == LocationPermission.denied || p == LocationPermission.deniedForever) return null;
    return await Geolocator.getCurrentPosition();
  } catch (_) {
    return null;
  }
}

Future<bool> near(BuildContext c, LatLng target, String label) async {
  final g = await position();
  if (!c.mounted) return false;
  if (g == null || g.accuracy > 100) {
    say(c, 'تعذر تحديد موقعك بدقة، أعد المحاولة في مكان مفتوح');
    return false;
  }
  if (kmBetween(LatLng(g.latitude, g.longitude), target) > 1) {
    say(c, 'أنت بعيد عن $label (أكثر من 1 كم)');
    return false;
  }
  return true;
}

Future<bool> farFrom(LatLng pt, String wilaya, String commune) async {
  final i = geo.keys.toList().indexOf(wilaya);
  var at = LatLng(numOf(coords[i][0]), numOf(coords[i][1]));
  var limit = 150.0;
  try {
    final u = Uri.https('nominatim.openstreetmap.org', '/search', {'format': 'jsonv2', 'limit': '1', 'countrycodes': 'dz', 'q': '$commune، $wilaya'});
    final res = await http.get(u, headers: {'User-Agent': 'NaqelCargo/1.0'}).timeout(const Duration(seconds: 8));
    final x = jsonDecode(res.body) as List;
    if (x.isNotEmpty) {
      at = LatLng(numOf(x[0]['lat']), numOf(x[0]['lon']));
      limit = 40;
    }
  } catch (_) {}
  return kmBetween(pt, at) > limit;
}

Future<List<LatLng>> route(LatLng a, LatLng b) async {
  try {
    final u = Uri.parse('https://router.project-osrm.org/route/v1/driving/${a.longitude},${a.latitude};${b.longitude},${b.latitude}?overview=full&geometries=geojson');
    final res = await http.get(u).timeout(const Duration(seconds: 10));
    final c = jsonDecode(res.body)['routes'][0]['geometry']['coordinates'] as List;
    return [for (final p in c) LatLng(numOf(p[1]), numOf(p[0]))];
  } catch (_) {
    return <LatLng>[];
  }
}

class TripMap extends StatelessWidget {
  final Doc r;
  final Doc? info;
  const TripMap(this.r, this.info, {super.key});
  @override
  Widget build(BuildContext context) {
    final loc = r['loc'] as Map?;
    final truck = loc == null ? null : LatLng(numOf(loc['lat']), numOf(loc['lng']));
    final a = info?['fromPt'] == null ? null : ll(info!['fromPt']);
    final b = info?['toPt'] == null ? null : ll(info!['toPt']);
    final center = truck ?? a;
    if (center == null) return const Text('في انتظار أول موقع من الناقل...');
    return SizedBox(
      height: 260,
      child: FutureBuilder<List<LatLng>>(
        future: a != null && b != null ? route(truck ?? a, b) : Future.value(<LatLng>[]),
        builder: (c, s) {
          final line = s.data ?? <LatLng>[];
          return FlutterMap(
            key: ValueKey('${loc?['t']}'),
            options: MapOptions(initialCenter: center, initialZoom: 9),
            children: [
              TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'dz.naqel.naqel_cargo'),
              if (line.isNotEmpty) PolylineLayer(polylines: [Polyline(points: line, strokeWidth: 4, color: navy)]),
              MarkerLayer(markers: [
                if (a != null) Marker(point: a, child: const Icon(Icons.location_pin, color: Colors.green, size: 32)),
                if (b != null) Marker(point: b, child: const Icon(Icons.location_pin, color: Colors.red, size: 32)),
                if (truck != null) Marker(point: truck, child: const Text('🚚', style: TextStyle(fontSize: 24))),
              ]),
              const SimpleAttributionWidget(source: Text('OpenStreetMap')),
            ],
          );
        },
      ),
    );
  }
}

class Screen extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const Screen(this.title, this.children, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(title)), body: ListView(padding: const EdgeInsets.all(16), children: children));
}

Widget docs(Query<Doc> q, List<Widget> Function(BuildContext, List<QueryDocumentSnapshot<Doc>>) make) => StreamBuilder<QuerySnapshot<Doc>>(
      stream: q.snapshots(),
      builder: (c, s) {
        if (s.hasError) return Text('خطأ: ${s.error}');
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        final d = s.data!.docs.toList()..sort(newest);
        if (d.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('لا يوجد شيء بعد')));
        return Column(children: make(c, d));
      },
    );

Widget chip(String t) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFFF0F5FF), borderRadius: BorderRadius.circular(20)),
      child: Text(t, style: const TextStyle(fontSize: 12, color: muted)),
    );

Widget stop(Color c, String city, dynamic place) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(top: 6), child: Icon(c == Colors.red ? Icons.circle : Icons.circle_outlined, size: 13, color: c)),
      const SizedBox(width: 10),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(city, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          Text('${place ?? ''}', style: const TextStyle(fontSize: 12, color: muted)),
        ]),
      ),
    ]);

Widget requestCard(BuildContext c, String id, Doc r, Doc me) => Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => go(c, Detail(id, me)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFE3EDFF), borderRadius: BorderRadius.circular(20)),
                child: Text(statusText[r['status']] ?? '', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: navy)),
              ),
              const Spacer(),
              if (r['price'] != null) Text('${r['price']} دج', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: navy)),
            ]),
            const SizedBox(height: 10),
            stop(const Color(0xFF16A34A), '${r['from']}', r['fromPlace']),
            const SizedBox(height: 4),
            stop(Colors.red, '${r['to']}', r['toPlace']),
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 6, children: [chip('${r['type']}'), chip('${r['weight']} طن'), chip('≈ ${r['km']} كم'), if (r['share'] == true) chip('نقل مشترك')]),
          ]),
        ),
      ),
    );

class Requests extends StatelessWidget {
  final String title;
  final Query<Doc> query;
  final Doc me;
  const Requests(this.title, this.query, this.me, {super.key});
  @override
  Widget build(BuildContext context) => Screen(title, [docs(query, (c, d) => [for (final x in d) requestCard(c, x.id, x.data(), me)])]);
}

class Home extends StatefulWidget {
  final Doc me;
  const Home(this.me, {super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;
  StreamSubscription<QuerySnapshot<Doc>>? sub;
  StreamSubscription<Position>? gps;
  List<String> active = [];
  int lastSent = 0;
  final seen = <String, Doc>{};

  bool get carrier => widget.me['role'] == 'carrier';

  @override
  void initState() {
    super.initState();
    notices.value = [];
    var first = true;
    sub = reqs.where(carrier ? 'carrierId' : 'shipperId', isEqualTo: uid).snapshots().listen((s) {
      for (final d in s.docs) {
        final r = d.data(), p = seen[d.id];
        final label = '${r['from']} ← ${r['to']}';
        if (!first) {
          if (p == null) {
            if (carrier) notify('تم قبول عرضك: $label');
          } else {
            if (p['status'] != r['status']) notify('${statusText[r['status']]}: $label');
            if (!carrier && r['lastOffer']?['t'] != p['lastOffer']?['t']) notify('عرض جديد من ${r['lastOffer']?['name']}: $label');
            if (r['lastMsg']?['t'] != p['lastMsg']?['t'] && r['lastMsg']?['from'] != uid) notify('رسالة جديدة: $label');
            if (r['sos']?['t'] != p['sos']?['t'] && r['sos']?['uid'] != uid) notify('🚨 تنبيه طوارئ من ${r['sos']?['by']}: $label');
            if (!carrier && r['doneReq'] != null && p['doneReq'] == null) notify('الناقل يطلب تأكيد الاستلام: $label');
            if (r['cancel'] != null && p['cancel'] == null && r['cancel']['by'] != uid) notify('طلب إلغاء: $label');
          }
        }
        seen[d.id] = r;
      }
      first = false;
      if (carrier) track([for (final d in s.docs) if (d.data()['status'] == 'picked') d.id]);
    });
  }

  void notify(String t) {
    notices.value = [t, ...notices.value];
    if (mounted) say(context, '🔔 $t');
  }

  Future<void> track(List<String> ids) async {
    active = ids;
    if (ids.isEmpty) {
      await gps?.cancel();
      gps = null;
      return;
    }
    if (gps != null) return;
    if (await position() == null || !mounted || active.isEmpty || gps != null) return;
    gps = Geolocator.getPositionStream(
      locationSettings: AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 30,
        foregroundNotificationConfig: const ForegroundNotificationConfig(notificationTitle: 'Naqel Cargo', notificationText: 'تتبع الرحلة يعمل'),
      ),
    ).listen((g) async {
      if (now - lastSent < 20000) return;
      lastSent = now;
      for (final id in active) {
        try {
          await reqs.doc(id).update({'loc': {'lat': g.latitude, 'lng': g.longitude, 't': now}});
        } catch (_) {}
      }
    });
  }

  @override
  void dispose() {
    sub?.cancel();
    gps?.cancel();
    super.dispose();
  }

  Widget big(IconData i, String t, String sub, VoidCallback on) => Expanded(
        child: InkWell(
          onTap: on,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            height: 124,
            decoration: BoxDecoration(gradient: blue, borderRadius: BorderRadius.circular(24), boxShadow: softShadow),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(i, size: 34, color: Colors.white),
              Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
              Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 11)),
            ]),
          ),
        ),
      );

  Widget tile(IconData i, String t, Color color, VoidCallback on) => InkWell(
        onTap: on,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: softShadow),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withAlpha(30), borderRadius: BorderRadius.circular(14)),
              child: Icon(i, size: 26, color: color),
            ),
            const SizedBox(height: 6),
            Text(t, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ]),
        ),
      );

  Widget stat(int n, String t) => Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: softShadow),
          child: Column(children: [
            Text('$n', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: navy)),
            Text(t, style: const TextStyle(fontSize: 11, color: muted)),
          ]),
        ),
      );

  Widget home() {
    final me = widget.me;
    final items = <Widget>[
      if (!carrier) tile(Icons.local_shipping, 'الشاحنات المتاحة', brand, () => go(context, Trucks(me))),
      if (carrier) tile(Icons.route, 'رحلاتي', brand, () => go(context, Requests('رحلاتي', reqs.where('carrierId', isEqualTo: uid), me))),
      if (carrier) tile(Icons.campaign, 'نشر شاحنتي', amber, () => go(context, Trucks(me))),
      if (carrier) tile(Icons.handshake, 'رحلات مشتركة', const Color(0xFF1A8F5A), () => go(context, Pools(me))),
      tile(Icons.bar_chart, 'التقارير', const Color(0xFF7C3AED), () => go(context, Reports(me))),
      tile(Icons.sos, 'الطوارئ', Colors.red, () => go(context, Sos(me))),
      tile(Icons.support_agent, 'المساعدة', const Color(0xFF0891B2), () => go(context, Help(me))),
    ];
    return ListView(padding: const EdgeInsets.all(14), children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: SizedBox(
          height: 160,
          child: Stack(fit: StackFit.expand, children: [
            Image.memory(truckImg, fit: BoxFit.cover, alignment: Alignment.centerLeft),
            const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.centerRight, end: Alignment.centerLeft, colors: [navy, Color(0xD90B3A9E), Color(0x000B3A9E)], stops: [.34, .54, .92]))),
            const Padding(
              padding: EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('نقل أذكى ..\nلأعمال أسهل', style: TextStyle(color: Colors.white, fontSize: 23, height: 1.4, fontWeight: FontWeight.w800)),
                Text('Naqel Cargo · نقل البضائع في الجزائر', style: TextStyle(color: Colors.white70, fontSize: 11)),
              ]),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 14),
      Row(children: [
        if (!carrier) big(Icons.inventory_2_outlined, 'شحنة جديدة', 'New Shipment', () => go(context, NewRequest(me))),
        if (carrier) big(Icons.search, 'الطلبات المتاحة', 'Open requests', () => go(context, Requests('الطلبات المتاحة', reqs.where('status', isEqualTo: 'open'), me))),
        const SizedBox(width: 12),
        if (!carrier) big(Icons.local_shipping_outlined, 'طلباتي', 'My requests', () => go(context, Requests('طلباتي', reqs.where('shipperId', isEqualTo: uid), me))),
        if (carrier) big(Icons.local_offer_outlined, 'عروضي', 'My offers', () => go(context, Requests('عروضي', reqs.where('offerers', arrayContains: uid), me))),
      ]),
      const SizedBox(height: 12),
      StreamBuilder<QuerySnapshot<Doc>>(
        stream: reqs.where(carrier ? 'carrierId' : 'shipperId', isEqualTo: uid).snapshots(),
        builder: (c, s) {
          final d = s.data?.docs.toList() ?? <QueryDocumentSnapshot<Doc>>[];
          int n(String x) => d.where((e) => e.data()['status'] == x).length;
          return Row(children: [stat(n(carrier ? 'accepted' : 'open'), carrier ? 'مؤكدة' : 'بانتظار العروض'), stat(n('picked'), 'رحلات جارية'), stat(n('delivered'), 'تم تسليمها')]);
        },
      ),
      const SizedBox(height: 14),
      GridView.count(crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: .95, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), children: items),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final body = <Widget>[
      home(),
      ValueListenableBuilder<List<String>>(
        valueListenable: notices,
        builder: (c, l, child) => l.isEmpty ? const Center(child: Text('لا توجد إشعارات')) : ListView(children: [for (final t in l) ListTile(leading: const Icon(Icons.notifications), title: Text(t))]),
      ),
      ListView(padding: const EdgeInsets.all(12), children: [
        docs(reqs.where(carrier ? 'carrierId' : 'shipperId', isEqualTo: uid), (c, d) {
          final on = d.where((x) => x.data()['status'] == 'picked').toList();
          if (on.isEmpty) return [const Text('لا توجد شحنة قيد التنقل الآن')];
          return [for (final x in on) Column(children: [requestCard(c, x.id, x.data(), widget.me), TripMap(x.data(), null)])];
        }),
      ]),
      Account(widget.me),
    ];
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 82,
        automaticallyImplyLeading: false,
        flexibleSpace: const DecoratedBox(decoration: BoxDecoration(gradient: blue, borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)))),
        title: Row(children: [
          CircleAvatar(backgroundColor: Colors.white24, child: Text('${widget.me['name']}'.isEmpty ? '?' : '${widget.me['name']}'.substring(0, 1), style: const TextStyle(color: Colors.white))),
          const SizedBox(width: 8),
          Expanded(child: Text('${widget.me['name']}\n${carrier ? 'ناقل' : 'صاحب بضاعة'}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: Colors.white))),
          ClipOval(child: Image.memory(logoImg, width: 54, height: 54)),
          const Spacer(),
          IconButton(icon: const Icon(Icons.notifications_none, color: Colors.white), onPressed: () => setState(() => tab = 1)),
        ]),
      ),
      body: body[tab],
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v), destinations: const [
        NavigationDestination(icon: Icon(Icons.home), label: 'الرئيسية'),
        NavigationDestination(icon: Icon(Icons.notifications), label: 'إشعارات'),
        NavigationDestination(icon: Icon(Icons.map), label: 'الخريطة'),
        NavigationDestination(icon: Icon(Icons.person), label: 'حسابي'),
      ]),
    );
  }
}

class Account extends StatefulWidget {
  final Doc me;
  const Account(this.me, {super.key});
  @override
  State<Account> createState() => _AccountState();
}

class _AccountState extends State<Account> {
  late final name = TextEditingController(text: '${widget.me['name'] ?? ''}');
  late final phone = TextEditingController(text: '${widget.me['phone'] ?? ''}');
  late final truck = TextEditingController(text: '${widget.me['truck'] ?? ''}');
  late final plate = TextEditingController(text: '${widget.me['plate'] ?? ''}');
  late final license = TextEditingController(text: '${widget.me['licenseNo'] ?? ''}');
  late final insurance = TextEditingController(text: '${widget.me['insExp'] ?? ''}');
  final password = TextEditingController();
  DocumentReference<Doc> get user => db.collection('users').doc(uid);

  @override
  Widget build(BuildContext context) {
    final carrier = widget.me['role'] == 'carrier';
    final premium = widget.me['plan'] == 'premium';
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(auth.currentUser?.email ?? ''),
      const SizedBox(height: 8),
      button('🪪 توثيق الحساب', () => go(context, VerifyDocs(widget.me))),
      if (support.contains(uid)) button('🛡️ لوحة الدعم', () => go(context, const SupportPanel())),
      const SizedBox(height: 12),
      field(name, 'الاسم'),
      field(phone, 'الهاتف', number: true),
      if (carrier) ...[field(truck, 'الشاحنة (النوع والحمولة بالطن)'), field(plate, 'رقم التسجيل'), field(license, 'رقم رخصة السياقة'), field(insurance, 'تاريخ انتهاء التأمين')],
      button('حفظ التعديلات', () async {
        if (name.text.trim().isEmpty || !phoneRe.hasMatch(phone.text.trim())) return say(context, 'تحقق من الاسم والهاتف');
        final d = <String, Object>{'name': name.text.trim(), 'phone': phone.text.trim()};
        if (carrier) d.addAll({'truck': truck.text.trim(), 'plate': plate.text.trim(), 'licenseNo': license.text.trim(), 'insExp': insurance.text.trim()});
        if (await run(context, () => user.update(d)) && context.mounted) say(context, 'تم الحفظ');
      }),
      if (carrier) button(premium ? 'إلغاء الباقة المميزة' : '⭐ تفعيل تجريبي للباقة المميزة (1,000 دج مقترح)', () => run(context, () => user.update({'plan': premium ? 'free' : 'premium'}))),
      button('🔒 تغيير كلمة السر', () async {
        if (await run(context, () => auth.sendPasswordResetEmail(email: auth.currentUser!.email!)) && context.mounted) say(context, 'أرسلنا رابط التغيير إلى بريدك');
      }),
      button('🛡️ الخصوصية', () => go(context, const Screen('سياسة الخصوصية', [
            Text('نجمع: الاسم والبريد ورقم الهاتف، وموقع الهاتف، ووثائق التوثيق، وصور البضاعة، وبيانات الطلبات والرسائل.\n\nيُجمع موقع الناقل أثناء الرحلة الجارية حتى والتطبيق غير ظاهر.\n\nيرى الطرف الآخر ما يلزم للشحنة، ويرى فريق الدعم وثائق التوثيق والشكاوى.\n\nنستعين بمزودين خارجيين للحفظ والخرائط، وقد تُعالج البيانات خارج الجزائر.\n\nيمكنك حذف حسابك من التطبيق. التواصل: $contactEmail'),
          ]))),
      button('خروج', () => auth.signOut()),
      const SizedBox(height: 24),
      field(password, 'كلمة السر (لحذف الحساب)', secret: true),
      TextButton(
        onPressed: () => run(context, () async {
          final u = auth.currentUser!;
          await u.reauthenticateWithCredential(EmailAuthProvider.credential(email: u.email!, password: password.text));
          try {
            await db.collection('verif').doc(u.uid).delete();
          } catch (_) {}
          await db.collection('users').doc(u.uid).delete();
          await u.delete();
        }),
        child: const Text('حذف حسابي نهائياً', style: TextStyle(color: Colors.red)),
      ),
    ]);
  }
}

class Trucks extends StatefulWidget {
  final Doc me;
  const Trucks(this.me, {super.key});
  @override
  State<Trucks> createState() => _TrucksState();
}

class _TrucksState extends State<Trucks> {
  String from = geo.keys.first, to = geo.keys.elementAt(1);
  final cap = TextEditingController(), when = TextEditingController(), note = TextEditingController();
  bool back = false;

  @override
  Widget build(BuildContext context) {
    final carrier = widget.me['role'] == 'carrier';
    final col = db.collection('trucks');
    return Screen(carrier ? 'نشر توفّر شاحنتي' : 'شاحنات متاحة', [
      if (carrier) ...[
        pick('من', from, geo.keys.toList(), (v) => setState(() => from = v)),
        pick('إلى', to, geo.keys.toList(), (v) => setState(() => to = v)),
        field(cap, 'السعة الفارغة (طن)', number: true),
        field(when, 'الموعد'),
        field(note, 'ملاحظة'),
        SwitchListTile(value: back, onChanged: (v) => setState(() => back = v), title: const Text('رحلة عودة')),
        button('نشر', () async {
          final c = double.tryParse(cap.text) ?? 0;
          if (from == to || c <= 0 || c > 100) return say(context, 'تحقق من المسار والسعة');
          final ok = await run(context, () => col.add({'carrierId': uid, 'carrierName': widget.me['name'], 'truck': widget.me['truck'] ?? '', 'plan': widget.me['plan'] ?? 'free', 'from': from, 'to': to, 'cap': c, 'when': when.text.trim(), 'back': back, 'note': note.text.trim(), 'active': true, 'createdAt': now}));
          if (ok && context.mounted) say(context, 'تم النشر');
        }),
      ],
      docs(carrier ? col.where('carrierId', isEqualTo: uid) : col, (c, d) {
        d.sort((a, b) => (b.data()['plan'] == 'premium' ? 1 : 0) - (a.data()['plan'] == 'premium' ? 1 : 0));
        return [
          for (final x in d)
            Card(
              child: ListTile(
                title: Text('${x.data()['from']} ← ${x.data()['to']}${x.data()['plan'] == 'premium' ? ' ⭐' : ''}${x.data()['back'] == true ? ' 🔙' : ''}'),
                subtitle: Text('${x.data()['carrierName']} · ${x.data()['truck']}\nسعة ${x.data()['cap']} طن · ${x.data()['when']}\n${x.data()['note']}'),
                trailing: carrier ? IconButton(icon: const Icon(Icons.delete), onPressed: () => run(c, () => x.reference.delete())) : null,
              ),
            ),
        ];
      }),
    ]);
  }
}

Future<void> sendOffer(String id, Doc me, double p, [Doc? pool]) async {
  final ref = reqs.doc(id);
  final done = await reqs.where('carrierId', isEqualTo: uid).get();
  final rated = done.docs.map((d) => d.data()['rating']).whereType<num>().toList();
  final avg = rated.isEmpty ? 0 : double.parse((rated.fold<num>(0, (a, b) => a + b) / rated.length).toStringAsFixed(1));
  final hasDocs = '${me['plate'] ?? ''}'.isNotEmpty && '${me['licenseNo'] ?? ''}'.isNotEmpty;
  await ref.collection('offers').doc(uid).set({'carrierId': uid, 'carrierName': me['name'], 'carrierPhone': me['phone'] ?? '', 'price': p, 'eta': '', 'truck': me['truck'] ?? '', 'docs': hasDocs, 'plan': me['plan'] ?? 'free', 'rating': avg, if (pool != null) 'pool': pool, 'createdAt': now});
  await ref.update({
    'lastOffer': {'name': me['name'], 'price': p, 't': now},
    'offerers': FieldValue.arrayUnion([uid]),
    'offerPrices.$uid': p,
    'hist': FieldValue.arrayUnion([{'c': uid, 'by': 'ناقل', 'p': p, 't': now}]),
  });
}

class Pools extends StatelessWidget {
  final Doc me;
  const Pools(this.me, {super.key});
  @override
  Widget build(BuildContext context) => Screen('رحلات مشتركة', [
        docs(reqs.where('status', isEqualTo: 'open'), (c, d) {
          final groups = <String, List<QueryDocumentSnapshot<Doc>>>{};
          for (final x in d.reversed) {
            if (x.data()['share'] != true) continue;
            final g = groups.putIfAbsent('${x.data()['from']} ← ${x.data()['to']}', () => []);
            if (g.length < 3 && !g.any((y) => y.data()['shipperId'] == x.data()['shipperId'])) g.add(x);
          }
          final list = groups.entries.where((e) => e.value.length > 1).toList();
          if (list.isEmpty) return [const Text('لا توجد طلبات قابلة للجمع الآن')];
          return [for (final e in list) PoolCard(e.key, e.value, me)];
        }),
      ]);
}

class PoolCard extends StatefulWidget {
  final String title;
  final List<QueryDocumentSnapshot<Doc>> items;
  final Doc me;
  const PoolCard(this.title, this.items, this.me, {super.key});
  @override
  State<PoolCard> createState() => _PoolCardState();
}

class _PoolCardState extends State<PoolCard> {
  final total = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final w = widget.items.fold<double>(0, (a, x) => a + numOf(x.data()['weight']));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Text('${widget.title}\n${widget.items.length} تجار · $w طن'),
          field(total, 'السعر الإجمالي للشاحنة (دج)', number: true),
          button('إرسال عرض مشترك (يُقسَّم بحسب الوزن)', () async {
            final t = double.tryParse(total.text) ?? 0;
            if (t <= 0) return say(context, 'اكتب السعر');
            final gid = '${uid}_$now';
            final ok = await run(context, () async {
              for (final x in widget.items) {
                final p = max(50, (t * numOf(x.data()['weight']) / w / 50).round() * 50).toDouble();
                await sendOffer(x.id, widget.me, p, {'id': gid, 'n': widget.items.length, 'total': t});
              }
            });
            if (ok && context.mounted) say(context, 'أُرسل العرض المشترك');
          }),
        ]),
      ),
    );
  }
}

class Reports extends StatelessWidget {
  final Doc me;
  const Reports(this.me, {super.key});
  @override
  Widget build(BuildContext context) {
    final carrier = me['role'] == 'carrier';
    return Screen('التقارير وكشف الحساب', [
      docs(reqs.where(carrier ? 'carrierId' : 'shipperId', isEqualTo: uid), (c, d) {
        int n(String s) => d.where((x) => x.data()['status'] == s).length;
        final done = d.where((x) => x.data()['status'] == 'delivered').toList();
        final sum = done.fold<double>(0, (a, x) => a + numOf(x.data()['price']));
        final rated = done.map((x) => x.data()['rating']).whereType<num>().toList();
        final meta = ai['meta'] as Map;
        return [
          Text('إجمالي الطلبات: ${d.length}\nبانتظار العروض: ${n('open')}\nقيد التنفيذ: ${n('accepted') + n('picked')}\nمكتملة: ${done.length}\n${carrier ? 'إجمالي الأرباح' : 'إجمالي المصاريف'}: $sum دج'),
          if (carrier && rated.isNotEmpty) Text('متوسط التقييم: ★ ${(rated.fold<num>(0, (a, b) => a + b) / rated.length).toStringAsFixed(1)}'),
          const Divider(),
          for (final x in done) requestCard(c, x.id, x.data(), me),
          Text('🤖 نموذج التسعير مدرَّب على بيانات اصطناعية · متوسط الخطأ ${meta['mape']}%', style: const TextStyle(fontSize: 12)),
        ];
      }),
    ]);
  }
}

class Sos extends StatelessWidget {
  final Doc me;
  const Sos(this.me, {super.key});
  @override
  Widget build(BuildContext context) => Screen('🚨 الطوارئ', [
        button('الشرطة 17', () => openUrl('tel:17')),
        button('الحماية المدنية 14', () => openUrl('tel:14')),
        button('الدرك 1055', () => openUrl('tel:1055')),
        const SizedBox(height: 16),
        const Text('يرسل موقعك إلى طرف رحلاتك النشطة ثم يفتح رسالة قصيرة. لا يتصل بالجهات الرسمية آلياً.'),
        button('🚨 إرسال تنبيه طوارئ', () async {
          final g = await position();
          if (!context.mounted) return;
          if (g == null) return say(context, 'فعّل صلاحية الموقع');
          await run(context, () async {
            final s = await reqs.where(me['role'] == 'carrier' ? 'carrierId' : 'shipperId', isEqualTo: uid).get();
            for (final d in s.docs.where((d) => d.data()['status'] == 'accepted' || d.data()['status'] == 'picked')) {
              await d.reference.update({'sos': {'t': now, 'lat': g.latitude, 'lng': g.longitude, 'by': me['name'], 'uid': uid}});
            }
          });
          final body = Uri.encodeComponent('🚨 طوارئ Naqel Cargo: أحتاج مساعدة. موقعي: https://maps.google.com/?q=${g.latitude},${g.longitude}');
          await openUrl('sms:?body=$body');
        }),
      ]);
}

String norm(String t) => t
    .toLowerCase()
    .replaceAll(RegExp('[\u064B-\u0652\u0640]'), '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll('ؤ', 'و')
    .replaceAll('ئ', 'ي')
    .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

String answer(String t) {
  final q = norm(t);
  String? best;
  var score = 0;
  for (final f in faq) {
    var s = 0;
    for (final kw in f['k'] as List) {
      final parts = '$kw'.split('+').map(norm).toList();
      if (parts.every(q.contains)) s += parts.length * 2 + '$kw'.split(' ').length - 1;
    }
    if (s > score) {
      score = s;
      best = f['a'] as String;
    }
  }
  return best ?? 'لم أفهم سؤالك. أرسل رسالة إلى فريق الدعم من الأسفل.';
}

class Help extends StatefulWidget {
  final Doc me;
  const Help(this.me, {super.key});
  @override
  State<Help> createState() => _HelpState();
}

class _HelpState extends State<Help> {
  final ask = TextEditingController(), text = TextEditingController();
  String reply = '', img = '', type = 'استفسار';

  @override
  Widget build(BuildContext context) => Screen('المساعدة والشكاوى', [
        field(ask, '🤖 اسأل المساعد'),
        button('اسأل', () => setState(() => reply = answer(ask.text))),
        if (reply.isNotEmpty) Card(child: Padding(padding: const EdgeInsets.all(12), child: Text(reply))),
        ExpansionTile(title: const Text('الأسئلة الشائعة'), children: [for (final f in faq) ExpansionTile(title: Text(f['q'] as String), children: [Padding(padding: const EdgeInsets.all(12), child: Text(f['a'] as String))])]),
        const Divider(),
        pick('نوع الرسالة', type, const ['استفسار', 'شكوى', 'اقتراح'], (v) => setState(() => type = v)),
        field(text, 'رسالتك'),
        button(img.isEmpty ? 'إرفاق صورة (اختياري)' : '✅ الصورة جاهزة', () async {
          final i = await pickImage();
          if (i != null && mounted) setState(() => img = i);
        }),
        button('إرسال إلى الدعم', () async {
          final x = text.text.trim();
          if (x.length < 3 || x.length > 1000) return say(context, 'اكتب رسالة أوضح');
          final ok = await run(context, () => db.collection('tickets').add({'uid': uid, 'name': widget.me['name'], 'phone': widget.me['phone'] ?? '', 'email': auth.currentUser?.email ?? '', 'role': widget.me['role'], 'type': type, 'img': img, 'text': x, 'status': 'جديدة', 't': now}));
          if (ok && mounted) {
            text.clear();
            setState(() => img = '');
          }
        }),
        docs(db.collection('tickets').where('uid', isEqualTo: uid), (c, d) => [for (final t in d) Card(child: ListTile(title: Text('${t.data()['text']}'), subtitle: Text('${t.data()['status']}\n${t.data()['reply'] ?? ''}')))]),
      ]);
}

class SupportPanel extends StatefulWidget {
  const SupportPanel({super.key});
  @override
  State<SupportPanel> createState() => _SupportPanelState();
}

class _SupportPanelState extends State<SupportPanel> {
  String state = 'pending';
  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(title: const Text('لوحة الدعم'), bottom: const TabBar(tabs: [Tab(text: 'الوثائق'), Tab(text: 'الشكاوى')])),
          body: TabBarView(children: [
            ListView(padding: const EdgeInsets.all(12), children: [
              pick('الحالة', state, const ['pending', 'approved', 'rejected'], (v) => setState(() => state = v)),
              docs(db.collection('verif').where('status', isEqualTo: state), (c, d) => [
                    for (final v in d)
                      Card(
                        child: Column(children: [
                          Text('${v.data()['name']} · ${v.data()['kind']}\n${v.data()['phone']} · ${v.data()['email']}'),
                          dataImage(v.data()['img1']),
                          dataImage(v.data()['img2']),
                          button('✓ قبول', () => run(c, () => v.reference.update({'status': 'approved', 'note': '', 'by': uid}))),
                          button('✕ رفض', () => run(c, () => v.reference.update({'status': 'rejected', 'note': 'الوثيقة غير واضحة أو غير صحيحة', 'by': uid}))),
                        ]),
                      ),
                  ]),
            ]),
            ListView(padding: const EdgeInsets.all(12), children: [
              docs(db.collection('tickets'), (c, d) => [for (final t in d) TicketCard(t, key: ValueKey(t.id))]),
            ]),
          ]),
        ),
      );
}

class TicketCard extends StatefulWidget {
  final QueryDocumentSnapshot<Doc> t;
  const TicketCard(this.t, {super.key});
  @override
  State<TicketCard> createState() => _TicketCardState();
}

class _TicketCardState extends State<TicketCard> {
  final reply = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final v = widget.t.data(), target = v['target'];
    final banned = db.collection('banned');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Text('${v['type']} · ${v['name']} · ${v['phone']}\n${v['text']}\n${v['status']} ${v['reply'] ?? ''}'),
          dataImage(v['img']),
          field(reply, 'اكتب الرد'),
          button('إرسال الرد', () {
            if (reply.text.trim().isNotEmpty) run(context, () => widget.t.reference.update({'reply': reply.text.trim(), 'status': 'تم الرد', 'by': uid}));
          }),
          if (target is String && target.isNotEmpty) ...[
            button('⛔ إيقاف الحساب المُبلَّغ عنه', () => run(context, () => banned.doc(target).set({'by': uid, 't': now}))),
            button('إلغاء الإيقاف', () => run(context, () => banned.doc(target).delete())),
          ],
        ]),
      ),
    );
  }
}
