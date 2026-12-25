import 'dart:convert';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

// ضع هنا App ID لتطبيق أندرويد من Firebase (يبدأ بـ 1:827962990201:android:)
const androidAppId = '1:827962990201:web:9b2164ad7dd1fe7660fea8';

const geo = {"أدرار":["تيمقتن","تيت","اقبلي","أولف","بودة","أولاد أحمد تيمي","أدرار","فنوغيل","تامست","تامنطيط","إن زغمير","زاوية كنتة","رقان","سالي","السبع","تسابيت"],"الشلف":["تلعصة","تاجنة","أبو الحسن","الزبوجة","بوزغاية","بنايرية","الحجاج","أولاد بن عبد القادر","عين مران","الهرانفة","بريرة","بني حواء","وادي قوسين","أولاد عباس","وادي الفضة","بني راشد","المرسى","مصدق","الشلف","أم الدروع","سنجاس","سيدي عبد الرحمن","سيدي عكاشة","تنس","بني بوعتاب","الكريمية","حرشون","تاوقريت","الظهرة","الشطية","أولاد فارس","الأبيض مجاجة","بوقادير","وادي سلي","الصبحة"],"الأغواط":["تاجموت","تاجرونة","عين ماضي","الحويطة","الخنق","الأغواط","قصر الحيران","بن ناصر بن شهرة","العسافية","سيدي مخلوف","حاسي الدلاعة","حاسي الرمل"],"أم البواقي":["فكيرينة","وادي نيني","الفجوج بوغرارة سعودي","عين فكرون","الرحية","مسكيانة","البلالة","بحير الشرقي","قصر الصباحي","سوق نعمان","أولاد زواي","بئر الشهداء","أم البواقي","عين الزيتون","عين ببوش","عين الديس","عين البيضاء","بريش","الزرق","عين مليلة","أولاد قاسم","أولاد حملة","العامرية","سيقوس","الضلعة","الجازية","عين كرشة","الحرملية","هنشير تومغني"],"باتنة":["معافة","عين التوتة","بني فضالة الحقانية","أولاد عوف","القصبات","تالخمت","رأس العيون","الرحبات","أولاد سلام","القيقبة","تيمقاد","أولاد فاضل","تاكسلانت","أولاد سي سليمان","لمسان","ثنية العابد","شير","وادي الطاقة","باتنة","فسديس","وادي الشعبة","حيدوسة","قصر بلزمة","مروانة","وادي الماء","لازرو","سريانة","زانة البيضاء","منعة","تغرغار","عين ياقوت","بومية","جرمة","المعذر","عيون العصافير","تازولت","بومقر","نقاوس","سفيان","أريس","تيغانمين","عين جاسر","الحاسي","فم الطوب","إشمول","إينوغيسن","بوزينة","لارباع","بولهيلات","الشمرة","غسيرة","كيمل","تكوت"],"بجاية":["سيدي عياد","الفلاي","سيدي عيش","تيفرة","تينبدار","برباشة","كنديرة","القصر","فناية الماثن","توجة","ذراع القايد","خراطة","بجاية","وادي غير","بني معوش","بني جليل","فرعون","سمعون","أميزور","تيمزريت","مالبو","سوق لإثنين","تامريجت","بوخليفة","تالة حمزة","تيشي","أيت رزين","إغيل علي","أيت إسماعيل","درقينة","تاسكريوت","أوقاس","تيزي نبربر","أدكار","بني كسيلة","تاوريرت إغيل","أقبو","شلاطة","اغرم","تامقرة","أمالو","بوحمزة","مسيسنة","صدوق","بني مليكش","بو جليل","تازمالت","أكفادو","شميني","سوق اوفلا","طيبان","أوزلاقن"],"بسكرة":["الفيض","خنقة سيدي ناجي","زريبة الوادي","المزيرعة","ليشانة","بوشقرون","برج بن عزوز","طولقة","مخادمة","مليلي","أورلال","أوماش","ليوة","بسكرة","الحاجب","فوغالة","الغروس","عين الناقة","شتمة","الحوش","سيدي عقبة","مشونش"],"بشار":["بشار","بوكايس","لحمر","موغل","المريجة","القنادسة","تاغيت","العبادلة","عرق فراج","مشرع هواري بومدين","بني ونيف","تبلبالة"],"البليدة":["بني مراد","أولاد يعيش","الشريعة","اولاد سلامة","حمام ملوان","بوقرة","موزاية","الشفة","عين الرمانة","صوحان","الأربعاء","الصومعة","قرواو","بوفاريك","مفتاح","جبابرة","وادي جر","العفرون","وادي العلايق","بن خليل","بني تامو","الشبلي","بوعينان","بوعرفة","البليدة"],"البويرة":["عين العلوي","عين الحجر","عين بسام","الحجرة الزرقاء","مزدور","تاقديت","برج أوخريص","ريدان","المعمورة","الحاكمية","ديرة","الدشمية","سور الغزلان","أهل القصر","بشلول","العجيبة","الأسنام","أولاد راشد","آث  منصور","سحاريج","أمشدالة","حنيف","شرفة","أغبالو","روراوة","الخبوزية","بئر غبالو","البويرة","عين الترك","أيت لعزيز","المقراني","سوق الخميس","أعمر","جباحية","قادرية","الهاشمية","وادي البردي","حيزر","تاغزوت","بودربالة","بوكرم","قرومة","الأخضرية","معلة","زبربر"],"تمنراست":["تاظروك","أدلس","ابلسة","تمنراست","عين امقل"],"تبسة":["الحويجبات","الماء الابيض","العوينات","بوخضرة","بئر مقدم","قريقر","الحمامات","بئر الذهب","مرسط","صفصاف الوسرى","أم علي","بكارية","بولحاف الدير","الكويف","الونزة","المريج","عين الزرقاء","سطح قنطيس","العقلة","المزرعة","بجن","ثليجان","الشريعة","تبسة"],"تلمسان":["باب العسة","سوق الثلاثاء","السواني","تيرني بني هديل","منصورة","بني مستر","عين غرابة","شتوان","عمير","عين فزة","هنين","بني خلاد","ندرومة","جبالة","مسيردة الفواقة","مرسى بن مهيدي","سيدي مجاهد","بني بوسعيد","سبدو","بوحلو","صبرة","مغنية","حمام بوغرارة","زناتة","أولاد رياح","الحناية","سيدي العبدلي","بن سكران","فلاوسن","عين الكبيرة","عين فتاح","تلمسان","عين النحالة","عين تالوت","عين يوسف","بني وارسوس","الفحول","الرمشي","سبعة شيوخ","دار يغمراسن","الغزوات","السواحلية","تيانت","بني صميل","وادي الخضر","أولاد ميمون","بني بهدل","بني سنوس","العزايل"],"تيارت":["مهدية","عين دزاريت","السبعين","الناظورة","الفايجة","سي عبد الغني","السوقر","توسنينة","مغيلة","السبت","سيدي حسني","عين الحديد","فرندة","تخمرت","عين كرمس","جبيلات الرصفاء","مادنة","مدريسة","سيدي عبد الرحمن","قرطوفة","الرحوية","وادي ليلي","سيدي علي ملال","تيدة","جيلالي بن عمار","مشرع الصفا","تاقدمت","تيارت","مدروسة","ملاكو","سيدي بختي","عين الذهب","شحيمة","النعيمة","عين بوشقيف","دحموني"],"تيزي وزو":["ميزرانـــة","إفليـــسن","تيقـزيرت","إيجــار","بني زيكــي","إيلولة أومـــالو","بوزقــن","بني دوالة","بني عيسي","أيت محمود","بنــــي زمنزار","أقني قغران","أيت بــوادو","واضية","تيزي نثلاثة","أغريب","أيت شافع","أقرو","أزفون","أسي يوسف","بوغني","بونوح","مشطراس","ذراع بن خدة","سيدي نعمان","تادمايت","تيرمتين","أيت بومهدي","أيت تودرت","واسيف","أيت خليلي","مقــلع","صوامـــع","بني يني","إبودرارن","يطــافن","تيزي وزو","أبي يوسف","عين الحمام","أيت يحيى","اقبيل","بوجيمة","ماكودة","عين الزاوية","أيت يحي موسى","ذراع الميزان","فريقات","مكيرة","تيزي غنيف","إيلـيــلتـن","إمســوحال","إفــرحــونان","عزازقة","فريحة","إيفيغاء","إعــكورن","زكري","أيت عقـواشة","إيرجـــن","الأربعــاء ناث إيراثن","أيت  أومالو","تيزي راشد","أيت عيسى ميمون","واقنون","تيمـيزار","معـــاتقة","سوق الإثنين"],"الجزائر":["حسين داي","القبة","محمد بلوزداد","المغارية","الكاليتوس","سيدي موسى","براقي","عين طاية","باب الزوار","برج الكيفان","الدار البيضاء","المحمدية","برج البحري","المرسى","بئر توتة","اولاد شبل","تسالة المرجة","هراوة","رغاية","الرويبة","المعالمة","الرحمانية","سويدانية","سطاوالي","زرالدة","بابا حسن","الدويرة","الدرارية","العاشور","الخرايسية","عين بنيان","الشراقة","دالي ابراهيم","اولاد فايت","الحمامات","الجزائر الوسطى","المدنية","المرادية","سيدي امحمد","السحاولة","بئر مراد رايس","بئر خادم","جسر قسنطينة","حيدرة","بولوغين بن زيري","القصبة","وادي قريش","الرايس حميدو","باب الوادي","ابن عكنون","بني مسوس","بوزريعة","الابيار","باش جراح","بوروبة","الحراش","وادي السمار"],"الجلفة":["حاسي العش","زعفران","عين معبد","حاسي بحبح","عين الإبل","تعظميت","زكار","مجبارة","القديد","الشارف","بن يعقوب","سيدي بايزيد","مليليحة","دار الشيوخ","دويس","الادريسية","عين الشهداء","الجلفة"],"جيجل":["جيجل","العوانة","سلمى بن زيادة","أراقن سويسي","زيامة منصورية","بوسيف أولاد عسكر","الشحنة","الامير عبد القادر","وجانة","الطاهير","الشقفة","القنار نشفي","سيدي عبد العزيز","برج الطهر","الميلية","أولاد يحيى خدروش","أولاد رابح","سيدي معروف","غبالة","السطارة","بوراوي بلهادف","العنصر","خيري واد عجول","الجمعة بني حبيبي","جيملة","بودريعة بني  ياجيس","قاوس","تاكسنة"],"سطيف":["الرصفة","بوطالب","الحامة","أولاد تبان","صالح باي","واد البارد","تيزي نبشار","عموشة","مزلوق","أوريسيا","عين عباسة","عين أرنات","قلال","قصر الابطال","أولاد سي أحمد","عين ولمان","أيت نوال مزادة","ايت تيزي","بوعنداس","بوسلام","حمام السخنة","الطاية","التلة","عين أزال","عين الحجر","بيضاء برج","بئر حدادة","قنزات","حربيل","عين الروى","بني وسين","بوقاعة","ذراع قبيلة","حمام قرقور","سطيف","عين الكبيرة","الدهامشة","أولاد عدوان","عين السبت","بني عزيز","معاوية","بلاعة","بئر العرش","الولجة","تاشودة","تالة إيفاسن","ماوكلان","سرج الغول","بابور","قجال","أولاد صابر","بازر سكرة","العلمة","قلتة زرقاء","بني فودة","جميلة","عين لقراج","بني شبانة","بني ورتيلان","بني موحلي"],"سعيدة":["سعيدة","تيرسين","أولاد إبراهيم","عين السلطان","المعمورة","الحساسنة","عين السخونة","سيدي بوبكر","أولاد خالد","هونت","سيدي عمر","يوب","دوي ثابت","سيدي احمد","مولاي العربي","عين الحجر"],"سكيكدة":["عين بوزيان","بني ولبان","سيدي مزغيش","صالح بو الشعور","زردازة","أولاد حبابة","مجاز الدشيش","الحروش","الحدائق","بوشطاطة","عين زويت","بني بشير","رمضان جمال","بين الويدان","تمالوس","الكركرة","عين قشرة","الولجة بولبلوط","أم الطوب","الغدير","السبت","عين شرشار","عزابة","جندل سعدي محمد","الزيتونة","قنواع","أولاد عطية","وادي الزهور","خناق مايو","القل","الشرايع","بني زيد","المرسى","بن عزوز","بكوش لخضر","فلفلة","حمادي كرومة","سكيكدة"],"سيدي بلعباس":["سيدي علي بن يوب","طابية","بوخنفيس","مولاي سليسن","الحصيبة","عين تندمين","تنيرة","وادي سفيون","حاسي دحو","بن عشيبة شلية","وادي تاوريرة","مرين","تفسور","تاودموت","سيدي يعقوب","سيدي لحسن","سيدي خالد","العمارنة","سيدي ابراهيم","سيدي حمادوش","مكدرة","عين البرد","حاسي زهانة","شيطوان البلايلة","بن باديس","بضرابين المقراني","سفيزف","مسيد","بوجبهة البرج","عين أدن","سيدي شعيب","مرحوم","بئر الحمام","رجم دموش","راس الماء","وادي السبع","سيدي بلعباس","عين الثريد","السهالة الثورة","تسالة","بلعربي","مصطفى بن ابراهيم","تلموني","زروالة","الضاية","مزاورو","تغاليمت","تلاغ","عين قادة","لمطار","سيدي علي بوسيدي","سيدي دحو الزاير"],"عنابة":["عنابة","سرايدي","برحال","واد العنب","التريعات","الحجار","سيدي عمار","البوني","عين الباردة","الشرفة","العلمة","شطايبي"],"قالمة":["نشماية","بومهرة أحمد","جبالة الخميسي","بلخير","بني مزلين","قلعة بوصبع","بوحمدان","حمام دباغ","الركنية","الدهوارة","حمام النبايل","وادي الشحم","قالمة","بن جراح","عين بن بيضاء","بوشقوف","مجاز الصفاء","وادي فراغة","بوعاتي محمود","الفجوج","هيليوبوليس","مجاز عمار","هواري بومدين","رأس العقبة","سلاوة عنونة","برج صباط","وادي الزناتي","عين رقادة","عين العربي","عين مخلوف","تاملوكة","عين صندل","بوحشانة","لخزارة"],"قسنطينة":["ديدوش مراد","حامة بوزيان","بني حميدان","زيغود يوسف","عين السمارة","الخروب","أولاد رحمون","عين عبيد","أبن باديس الهرية","ابن زياد","بوجريو مسعود","قسنطينة"],"المدية":["السواقي","جواب","سيدي زهار","سيدي زيان","العزيزية","مغراوة","ميهوب","حناشة","عوامري","وادي حربيل","بني سليمان","بوسكن","سيدي الربيع","بوعيشون","أولاد بوعشرة","سي المحجوب","البرواقية","أولاد دايد","الربعية","مجبر","ثلاث دوائر","الزبيرية","سغوان","العيساوية","الحوضان","مزغنة","تابلاط","ذراع السمار","المدية","تمسقيدة","بن شكاو","الحمدانية","وزرة","تيزي مهدي","بعطة","العمارية","أولاد إبراهيم","بئر بن عابد","القلب الكبير","سدراية","بوشراحيل","خمس جوامع","سيدي نعمان"],"مستغانم":["فرناقة","الحسيان (بني ياحي","عين نويسي","وادي الخير","عين تادلس","سيدي بلعطار","سور","حاسي ماماش","مزغران","ستيدية","عين بودينار","خير الدين","صيادة","سيدي علي","تزقايت","أولاد مع الله","بن عبد المالك رمضان","حجاج","سيدي لخضر","مستغانم","عشعاشة","خضرة","نكمارية","أولاد بوغالم","بوقيراط","صفصاف","سيرات","السوافلية","عين سيدي الشريف","ماسرة","الطواهرية","منصورة"],"المسيلة":["المسيلة","شلال","أولاد ماضي","خطوطي سد الجير","المعاريف","مقرة","برهوم","عين الخضراء","بلعايبة","دهاهنة","سيدي عيسى","بوطي السايح","بني يلمان","عين الحجل","سيدي هجرس","حمام الضلعة","ونوغة","أولاد منصور","تارمونت","أولاد دراج","السوامع","أولاد عدي لقبالة","المعاضيد","امطارفة"],"معسكر":["وادي الأبطال","سيدي عبد الجبار","عين فراح","سيدي عبد المومن","سجرارة","مقطع الدوز","فراقيق","الغمري","المحمدية","تيغنيف","سيدي قادة","السهايلية","زهانة","القعدة","رأس عين عميروش","عقاز","العلايمية","سيق","الشرفاء","بوهني","المأمونية","القطنة","بوحنيفية","حسين","عين فارس","غروس","بنيان","عوف","قرجوم","وادي التاغية","عين أفرص","عين فكان","خلوية","المنور","البرج","سيدي بوسعيد","المطمور","ماقضة","غريس","ماوسة","معسكر","القرط","فروحة","تيزي","الحشم","نسمط","زلامطة"],"ورقلة":["ورقلة","الرويسات","حاسي مسعود","عين البيضاء","حاسي بن عبد الله","سيدي خويلد","البرمة","انقوسة"],"وهران":["سيدي الشحمي","الكرمة","السانية","حاسي مفسوخ","قديل","بن فريحة","بئر الجير","حاسي بن عقبة","حاسي بونيف","أرزيو","سيدي بن يبقى","عين البية","بطيوة","مرسى الحجاج","عين الترك","وهران","العنصر","المرسى الكبير","بوسفر","بوفاتيس","البراية","وادي تليلات","طفراوي","عين الكرمة","بوتليليس","مسرغين"],"البيض":["البيض","رقاصة","الشقيق","الكاف الأحمر","بريزينة","غسول","كراكدة","بوقطب","الخيثر","توسمولين","بوعلام","سيدي سليمان","سيدي طيفور","ستيتن","سيدي عامر"],"إليزي":["برج عمر إدريس","دبداب","إن أمناس","إيليزي"],"برج بوعريريج":["الحمادية","العش","القصور","الرابطة","أولاد سيدي ابراهيم","عين تاغروت","تيكستار","بليمور","العناصر","غيلاسة","تقلعيت","برج الغدير","سيدي أمبارك","خليل","بئر قاصد علي","تفرق","الماين","جعافرة","القلة","ثنية النصر","الياشير","حسناوة","مجانة","المهير","المنصورة","حرازة","بن داود","عين تسرة","أولاد أبراهم","رأس الوادي","برج زمورة","أولاد دحمان","تسامرت","برج بوعريرج"],"بومرداس":["الخروبة","بوزقزة قدارة","أولاد هداج","بودواو","بودواو البحري","دلس","بن شود","أعفير","الثنية","بني عمران","عمال","سوق الحد","خميس الخشنة","الاربعطاش","أولاد موسى","حمادي","تيمزريت","زموري","لقاطة","جنات","برج منايل","يسر","شعبة العامر","سي مصطفى","أولاد عيسى","الناصرية","سيدي داود","بغلية","تاورقة","تيجلابين","بومرداس","قورصو"],"الطارف":["عين العسل","بوقوس","الطارف","الزيتونة","البسباس","زريزر","عصفور","عين الكرمة","بوحجار","حمام بني صالح","وادي الزيتون","بن مهيدي","بريحان","الشط","شبيطة مختار","شحاني","الذرعـان","العيون","القالة","السوارخ","رمل السوق","بوثلجة","الشافية","بحيرة الطيور"],"تندوف":["تندوف","أم العسل"],"تسمسيلت":["خميستي","العيون","ثنية الاحد","سيدي بوتوشنت","أولاد بسام","تيسمسيلت","سيدي العنتري","لرجام","الملعب","تملاحت","بني شعيب","بني لحسن","برج بونعامة","سيدي عابد","عماري","المعاصم","سيدي سليمان","بوقائد","الأزهرية","الأربعاء","اليوسفية","برج الأمير عبد القادر"],"الوادي":["دوار الماء","بن  قشة","الطالب العربي","العقلة","المقرن","سيدي عون","اميه وانسة","وادي العلندة","كوينين","الوادي","البياضة","النخلة","الرباح","قمار","ورماس","تغزوت","الحمراية","الرقيبة","الدبيلة","حساني عبد الكريم","حاسي خليفة","الطريفاوي"],"خنشلة":["خيران","جلال","الولجة","ششار","بابار","المحمل","أولاد رشاش","يابوس","شلية","بوحمامة","مصارة","خنشلة","قايس","الرميلة","تاوزيانت","بغاي","الحامة","انسيغة","طامزة","عين الطويلة","متوسة"],"سوق أهراس":["سوق أهراس","عين سلطان","سدراتة","خميسة","الحنانشة","المشروحة","عين الزانة","أولاد إدريس","ترقالت","أم العظايم","وادي الكبريت","تيفاش","الراقوبة","مداوروش","الدريعة","تاورة","الزعرورية","الحدادة","الخضارة","أولاد مومن","المراهنة","ويلان","سيدي فرج","بئر بوحوش","سافل الويدان","الزوابي"],"تيبازة":["حجوط","مراد","مناصر","الناظور","سيدي عامر","أغبال","قوراية","مسلمون","شرشال","حجرة النص","سيدي غيلاس","سيدي سميان","الداموس","الأرهاط","بني ميلك","فوكة","دواودة","عين تاقورايت","بوهارون","بواسماعيل","خميستي","أحمر العين","بورقيقة","سيدي راشد","الحطاطبة","الشعيبة","القليعة","تيبازة"],"ميلة":["مشيرة","التلاغمة","وادي سقان","العياضي برباس","عين البيضاء أحريش","تسالة لمطاعي","ترعي باينان","اعميرة اراس","تسدان حدادة","مينار زارزة","سيدي مروان","الشيقارة","حمالة","القرارم قوقة","تيبرقنت","الرواشد","دراحي بوصلاح","بوحاتم","زغاية","وادي النجاء","أحمد راشدي","تاجنانت","أولاد اخلوف","بن يحي عبد الرحمن","عين الملوك","وادي العثمانية","شلغوم العيد","عين التين","سيدي خليفة","ميلة","يحي بني قشة","فرجيوة"],"عين الدفلى":["خميس مليانة","سيدي الأخضر","عين البنيان","عين التركي","حمام ريغة","بوراشد","جليدة","جمعة أولاد الشيخ","الحسينية","بومدفع","عريب","العامرة","المخاطرية","العطاف","تبركانين","عين بويحيى","العبادية","تاشتة زقاغة","بربوش","جندل","وادي الشرفاء","بن علال","مليانة","عين الاشياخ","واد الجمعة","عين السلطان","الماين","الروينة","زدين","بئر ولد خليفة","برج الأمير خالد","طارق بن زياد","بطحية","بلعاص","الحسانية","عين الدفلى"],"النعامة":["تيوت","عين الصفراء","مغرار","جنين بورزق","عسلة","القصدير","مكمن بن عمار","المشرية","البيوض","عين بن خليل","النعامة","سفيسيفة"],"عين تموشنت":["سيدي بومدين","تامزورة","وادي الصباح","عين الأربعاء","شعبة اللحم","المالح","أولاد الكيحل","تارقة","شنتوف","الحساسنة","وادي برقش","حمام بوحجر","العامرية","حاسي الغلة","أولاد بوجمعة","المساعيد","بوزجار","أغلال","عين الكيحل","عين الطلبة","عقب الليل","بني صاف","سيدي صافي","الأمير عبد القادر","ولهاصة الغرابة","سيدي ورياش","سيدي بن عدة","عين تموشنت"],"غرداية":["ضاية بن ضحوة","المنصورة","العطف","بونورة","زلفانة","القرارة","سبسب","متليلي","بريان","غرداية"],"غليزان":["القطار","مازونة","أولاد يعيش","عمي موسى","بني درقن","دار بن عبد الله","زمورة","جديوية","حمري","أولاد سيدي الميهوب","بلعسل بوزقزة","المطمر","سيدي  خطاب","سيدي امحمد بن عودة","عين طارق","حد الشكالة","الولجة","عين الرحمة","القلعة","سيدي سعادة","يلل","سوق الحد","منداس","وادي السلام","سيدي لزرق","واريزان","مرجة سيدي عابد","وادي رهيو","لحلاف","بن داود","غليزان","الحاسي","سيدي أمحمد بن علي","مديونة","بني زنطيس","وادي الجمعة","الحمادنة","الرمكة"],"تيميمون":["تنركوك","قصر قدور","تيميمون","أولاد السعيد","المطارفة","أوقروت","طالمين","شروين","أولاد عيسى","دلدول"],"برج باجي مختار":["تيمياوين","برج باجي مختار"],"أولاد جلال":["رأس الميعاد","بسباس","سيدي  خالد","الدوسن","أولاد جلال","الشعيبة"],"بني عباس":["بني عباس","تامترت","إقلي","الواتة","أولاد خضير","القصابي","كرزاز","تيمودي","بن يخلف"],"عين صالح":["إينغر","عين صالح","فقارة الزوى"],"عين قزام":["تين زواتين","عين قزام"],"تقرت":["تماسين","بلدة اعمر","سيدي سليمان","المقارين","النزلة","تبسبست","تقرت","الزاوية العابدية","الطيبات","بن ناصر","المنقر","العالية","الحجيرة"],"جانت":["جانت","برج الحواس"],"المغير":["أم الطيور","المغير","سطيل","سيدي خليل","سيدي عمران","المرارة","جامعة","تندلة"],"المنيعة":["المنيعة","حاسي القارة","حاسي الفحل"],"أفلو":["أفلو","سبقاق","سيدي بوزيد","بريدة","الحاج المشري","تاويالة","قلتة سيدي سعد","عين سيدي علي","البيضاء","وادي مرة","وادي مزي","الغيشة"],"بريكة":["بريكة","بيطام","م دوكال","سقانة","تيلاطو","عبد القادر عزيز","جزار","أولاد عمار"],"القنطرة":["القنطرة","عين زعطوط","برانيس","الوتیة","جمورة"],"بئر العاتر":["بئر العاتر","نقرين","العقلة المالحة","فركان"],"العريشة":["العريشة","الگور","سيدي جيلالي","البويهي"],"قصر الشلالة":["قصر الشلالة","زمالة الأمير عبد القادر","حمادية","الرشايقة","سرغين","بوغارة"],"عين وسارة":["عين وسارة","الخميس","البيرين","بويرة الأحداب","سيدي لخضر","حاسي فدول","عين فكة","حاضرة","قرنيني","بنهار"],"مسعد":["مسعد","سلمانة","دلدول","فيض البطمة","أم العظام","عمورة","سد الرحال","قطارة"],"قصر البخاري":["قصر البخاري","أولاد معرف","سيدي دامد","عين بوسيف","الكاف الأحمر","عين اقصير","الدراق","بوطاط","شلالة العذاورة","بوغار","أولاد عنتر","العوينات","عزيز","شهبونية","شنيقل","أم الجليل","مفاتحة","بوقزول","السناقصة","أولاد هلال","تفراوت"],"بوسعادة":["بوسعادة","أولاد سيدي ابراهيم","سيدي عامر","تامسة","خوبانة","مصيف","أولاد سلامة","بن سرور","الحمادين","الهامل","الزرق","محمد بودياف","بنزو","بئر فضة","عين فارس","سيدي امحمد","مضاء","عين الملح","مدجيدل","سليم","عين الرش","أولتام","جبل مسعد"],"الأبيض سيدي الشيخ":["الأبيض سيدي الشيخ","عين العراك","أربوات","البنود","بوسمغون","الشلالة","المحرة"]};
const coords = [[27.87,-0.29],[36.16,1.33],[33.8,2.88],[35.88,7.11],[35.56,6.17],[36.75,5.08],[34.85,5.73],[31.62,-2.22],[36.47,2.83],[36.37,3.9],[22.79,5.52],[35.4,8.12],[34.88,-1.32],[35.37,1.32],[36.71,4.05],[36.75,3.06],[34.67,3.26],[36.82,5.77],[36.19,5.41],[34.83,0.15],[36.88,6.91],[35.19,-0.63],[36.9,7.77],[36.46,7.43],[36.37,6.61],[36.26,2.75],[35.93,0.09],[35.7,4.54],[35.4,0.14],[31.95,5.32],[35.7,-0.63],[33.68,1.02],[26.51,8.48],[36.07,4.76],[36.76,3.48],[36.77,8.31],[27.67,-8.15],[35.61,1.81],[33.37,6.86],[35.43,7.14],[36.29,7.95],[36.59,2.45],[36.45,6.26],[36.26,1.97],[33.27,-0.31],[35.3,-1.14],[32.49,3.67],[35.74,0.56],[29.26,0.24],[21.33,0.95],[34.43,5.07],[30.13,-2.17],[27.2,2.48],[19.57,5.77],[33.1,6.06],[24.55,9.48],[33.95,5.92],[30.58,2.88],[34.11,2.1],[35.39,5.37],[35.21,5.7],[34.74,8.06],[34.22,-1.27],[35.22,2.32],[35.45,2.9],[34.16,3.5],[35.89,2.75],[35.21,4.18],[32.89,0.54]];
const types = ["مواد غذائية","منتجات فلاحية","مواد بناء","أثاث وأغراض شخصية","بضائع عامة"];
const truckTypes = ['شاحنة بشباك أو مفتوحة', 'مغطاة أو مشمعة', 'مغلقة (فورغو)', 'مبردة أو مجمدة', 'صهريج', 'قلابة', 'حاويات', 'نقل سيارات', 'نقل مواشي', 'معدات ثقيلة', 'مزودة برافعة', 'جر وإنقاذ', 'نوع آخر'];
const truckIcons = ['🛻', '⛺', '🚚', '❄️', '🛢️', '🪨', '📦', '🚗', '🐄', '🚜', '🏗️', '🛠️', '➕'];
const statusText = {'open': 'مفتوح للعروض', 'accepted': 'تم تأكيد الطلب', 'picked': 'في الطريق', 'delivered': 'تم التسليم', 'cancelled': 'ملغى'};
const navy = Color(0xFF12306B);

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
        theme: ThemeData(colorSchemeSeed: navy),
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

Widget field(TextEditingController c, String label, {bool number = false, bool secret = false}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        obscureText: secret,
        keyboardType: number ? TextInputType.number : null,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      ),
    );

Widget pick(String label, String value, List<String> items, void Function(String) on) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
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
        appBar: AppBar(title: const Text('Naqel Cargo')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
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

class Home extends StatefulWidget {
  final Doc me;
  const Home(this.me, {super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;

  Widget list(Query<Doc> q) => StreamBuilder<QuerySnapshot<Doc>>(
        key: ValueKey(tab),
        stream: q.snapshots(),
        builder: (c, s) {
          if (s.hasError) return Center(child: Text('خطأ: ${s.error}'));
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final d = s.data!.docs.toList()..sort((a, b) => ((b.data()['createdAt'] ?? 0) as num).compareTo((a.data()['createdAt'] ?? 0) as num));
          if (d.isEmpty) return const Center(child: Text('لا توجد طلبات'));
          return ListView(children: [
            for (final x in d)
              Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text('${x.data()['from']} ← ${x.data()['to']}'),
                  subtitle: Text('${x.data()['type']} · ${x.data()['weight']} طن · ${statusText[x.data()['status']] ?? ''}'),
                  onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => Detail(x.id, widget.me))),
                ),
              ),
          ]);
        },
      );

  @override
  Widget build(BuildContext context) {
    final carrier = widget.me['role'] == 'carrier';
    final queries = carrier
        ? [reqs.where('status', isEqualTo: 'open'), reqs.where('offerers', arrayContains: uid), reqs.where('carrierId', isEqualTo: uid)]
        : [reqs.where('shipperId', isEqualTo: uid)];
    final i = tab < queries.length ? tab : 0;
    return Scaffold(
      appBar: AppBar(title: Text('${widget.me['name']}'), actions: [
        IconButton(icon: const Icon(Icons.verified_user), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VerifyDocs(widget.me)))),
        IconButton(icon: const Icon(Icons.logout), onPressed: () => auth.signOut()),
      ]),
      body: list(queries[i]),
      floatingActionButton: carrier
          ? null
          : FloatingActionButton.extended(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NewRequest(widget.me))),
              icon: const Icon(Icons.add),
              label: const Text('طلب جديد'),
            ),
      bottomNavigationBar: carrier
          ? NavigationBar(selectedIndex: i, onDestinationSelected: (v) => setState(() => tab = v), destinations: const [
              NavigationDestination(icon: Icon(Icons.search), label: 'المتاحة'),
              NavigationDestination(icon: Icon(Icons.local_offer), label: 'عروضي'),
              NavigationDestination(icon: Icon(Icons.local_shipping), label: 'رحلاتي'),
            ])
          : null,
    );
  }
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
  const NewRequest(this.me, {super.key});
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
    final km = max(1, (const Distance().as(LengthUnit.Kilometer, pa, pb) * 1.25).round());
    final ok = await run(context, () async {
      final r = await reqs.add({
        'km': km, 'shipperId': uid, 'shipperName': widget.me['name'], 'from': from, 'to': to, 'fromPlace': fromPlace, 'toPlace': toPlace,
        'type': type, 'weight': w, 'share': share, 'trucks': trucks.toList(),
        'temp': trucks.contains(3) ? temp.text.trim() : '', 'load': trucks.contains(4) ? load.text.trim() : '',
        'tow': trucks.contains(11) ? tow.text.trim() : '', 'other': trucks.contains(12) ? other.text.trim() : '',
        'status': 'open', 'createdAt': now,
      });
      await r.collection('private').doc('info').set({'phone': widget.me['phone'] ?? '', 'value': v, 'fromPt': [pa.latitude, pa.longitude], 'toPt': [pb.latitude, pb.longitude]});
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
        appBar: AppBar(title: const Text('طلب نقل جديد')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          pick('من', from, geo.keys.toList(), (v) => setState(() { from = v; fromPlace = geo[v]!.first; a = null; })),
          pick('بلدية الانطلاق', fromPlace, geo[from]!, (v) => setState(() => fromPlace = v)),
          pick('إلى', to, geo.keys.toList(), (v) => setState(() { to = v; toPlace = geo[v]!.first; b = null; })),
          pick('بلدية الوصول', toPlace, geo[to]!, (v) => setState(() => toPlace = v)),
          pick('نوع البضاعة', type, types, (v) => setState(() => type = v)),
          field(value, 'قيمة البضاعة (دج)', number: true),
          field(weight, 'الوزن (طن)', number: true),
          Wrap(spacing: 6, children: [
            for (var i = 0; i < truckTypes.length; i++)
              FilterChip(label: Text('${truckIcons[i]} ${truckTypes[i]}'), selected: trucks.contains(i), onSelected: (s) => setState(() => s ? trucks.add(i) : trucks.remove(i))),
          ]),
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
          button('نشر الطلب', busy ? null : post),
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

  Future<void> offer() async {
    final p = double.tryParse(price.text) ?? 0;
    if (p <= 0) return say(context, 'اكتب سعراً صحيحاً');
    final name = widget.me['name'];
    final ok = await run(context, () async {
      await ref.collection('offers').doc(uid).set({'carrierId': uid, 'carrierName': name, 'carrierPhone': widget.me['phone'] ?? '', 'price': p, 'eta': '', 'truck': widget.me['truck'] ?? '', 'createdAt': now});
      await ref.update({
        'lastOffer': {'name': name, 'price': p, 't': now},
        'offerers': FieldValue.arrayUnion([uid]),
        'offerPrices.$uid': p,
        'hist': FieldValue.arrayUnion([{'c': uid, 'by': 'ناقل', 'p': p, 't': now}]),
      });
    });
    if (mounted) say(context, ok ? 'أُرسل عرضك' : 'تأكد من توثيق حسابك');
  }

  Widget offers(Doc r) {
    final col = ref.collection('offers');
    return StreamBuilder<QuerySnapshot<Doc>>(
      stream: col.snapshots(),
      builder: (c, s) {
        final list = (s.data?.docs ?? []).where((o) => ((o.data()['createdAt'] ?? 0) as num) >= ((r['editedAt'] ?? 0) as num)).toList();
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
                  child: ListTile(
                    title: Text('${d['carrierName']} · ${d['price']} دج'),
                    subtitle: Text(rating > 0 ? '★ $rating' : 'بلا تقييم بعد'),
                    trailing: FilledButton(
                      onPressed: () => run(context, () => ref.update({'status': 'accepted', 'carrierId': o.id, 'carrierName': d['carrierName'], 'price': d['price'], 'carrierTruck': d['truck'] ?? '', 'carrierRating': rating, 'groupId': null})),
                      child: const Text('قبول'),
                    ),
                  ),
                );
              },
            ),
        ]);
      },
    );
  }

  Future<void> start() => run(context, () async {
        final p = ref.collection('pledge').doc(uid);
        if (!(await p.get()).exists) await p.set({'uid': uid, 'name': widget.me['name'], 'v': 1, 't': now, 'img': ''});
        await ref.update({'status': 'picked'});
      });

  Future<void> deliver() async {
    if (receiver.text.trim().isEmpty || proofImg.isEmpty) return say(context, 'اكتب اسم المستلم وأرفق صورة');
    await run(context, () async {
      final p = ref.collection('proof').doc(uid);
      if (!(await p.get()).exists) await p.set({'uid': uid, 'receiver': receiver.text.trim(), 'img': proofImg, 't': now});
      await ref.update({'doneReq': {'t': now}});
    });
  }

  Future<void> shareLocation() => run(context, () async {
        var perm = await Geolocator.checkPermission();
        if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
        final g = await Geolocator.getCurrentPosition();
        await ref.update({'loc': {'lat': g.latitude, 'lng': g.longitude, 't': now}});
      });

  Future<void> rate(Doc r, int n) => run(context, () async {
        final batch = db.batch();
        batch.update(ref, {'rating': n, 'review': review.text.trim()});
        batch.set(db.collection('ratings').doc(r['carrierId'] as String), {'sum': FieldValue.increment(n), 'count': FieldValue.increment(1), 'last': widget.id}, SetOptions(merge: true));
        await batch.commit();
      });

  List<Widget> actions(Doc r) {
    final shipper = r['shipperId'] == uid, carrier = r['carrierId'] == uid;
    final status = r['status'], cancel = r['cancel'] as Map?;
    return [
      if (status == 'open' && shipper) offers(r),
      if (status == 'open' && shipper)
        button('🗑️ حذف الطلب', () async {
          final ok = await run(context, () async {
            await ref.collection('private').doc('info').delete();
            await ref.delete();
          });
          if (ok && mounted) Navigator.pop(context);
        }),
      if (status == 'open' && !shipper) field(price, 'سعرك (دج)', number: true),
      if (status == 'open' && !shipper) button('إرسال العرض', offer),
      if (status == 'accepted' && carrier)
        button('أتعهد بمسؤولية البضاعة وأبدأ النقل', start),
      if (status == 'accepted' && (shipper || carrier)) ...[
        if (cancel == null) button('طلب إلغاء', () => run(context, () => ref.update({'cancel': {'by': uid, 't': now}}))),
        if (cancel != null && cancel['by'] == uid) const Text('طلب الإلغاء في انتظار الطرف الآخر'),
        if (cancel != null && cancel['by'] != uid) button('أوافق على الإلغاء', () => run(context, () => ref.update({'status': 'cancelled'}))),
        if (cancel != null) button('إلغاء طلب الإلغاء', () => run(context, () => ref.update({'cancel': null}))),
      ],
      if (status == 'picked' && carrier) button('📍 تحديث موقعي', shareLocation),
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
            final loc = r['loc'] as Map?;
            return ListView(padding: const EdgeInsets.all(16), children: [
              Text('${r['from']} (${r['fromPlace']}) ← ${r['to']} (${r['toPlace']})', style: Theme.of(c).textTheme.titleLarge),
              Text('${r['type']} · ${r['weight']} طن · ${r['km']} كم\n$t\n${r['temp'] ?? ''} ${r['load'] ?? ''} ${r['tow'] ?? ''} ${r['other'] ?? ''}'),
              Text('الحالة: ${statusText[r['status']] ?? ''}'),
              if (r['carrierName'] != null) Text('الناقل: ${r['carrierName']} · ${r['price']} دج'),
              if (loc != null)
                SizedBox(
                  height: 220,
                  child: FlutterMap(
                    key: ValueKey(loc['t']),
                    options: MapOptions(initialCenter: LatLng((loc['lat'] as num).toDouble(), (loc['lng'] as num).toDouble()), initialZoom: 12),
                    children: [
                      TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'dz.naqel.naqel_cargo'),
                      MarkerLayer(markers: [Marker(point: LatLng((loc['lat'] as num).toDouble(), (loc['lng'] as num).toDouble()), child: const Text('🚚', style: TextStyle(fontSize: 24)))]),
                      const SimpleAttributionWidget(source: Text('OpenStreetMap')),
                    ],
                  ),
                ),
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
