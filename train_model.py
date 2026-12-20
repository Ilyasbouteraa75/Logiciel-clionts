# -*- coding: utf-8 -*-
"""
تدريب نموذج تسعير رحلات النقل — Naqel Cargo
نموذج: شبكة عصبية (MLP) تتنبأ بسعر الرحلة (دج) من: المسافة، الوزن، نوع البضاعة، المشاركة (11 خاصية بعد الاشتقاق).

تنبيه علمي مهم:
  لا توجد بعد بيانات رحلات حقيقية، لذلك تُولَّد هنا بيانات اصطناعية من دالة تسعير مفترضة
  (انظر true_price) مع ضجيج عشوائي. النموذج يُثبت سلسلة العمل (بيانات -> تدريب -> تقييم -> نشر)
  ويجب إعادة تدريبه على رحلات حقيقية: ضع ملف real_trips.csv بالأعمدة
  from_idx,to_idx,weight,type_idx,share,price  بجانب هذا السكربت وشغّله من جديد.
الاستعمال:  python train_model.py
"""
import json, math, os, csv
import numpy as np
from sklearn.neural_network import MLPRegressor
from sklearn.linear_model import LinearRegression
from sklearn.ensemble import GradientBoostingRegressor
from sklearn.model_selection import train_test_split
from sklearn.metrics import mean_absolute_error, r2_score

SEED = 42
rng = np.random.default_rng(SEED)

# (خط العرض، خط الطول) تقريبي لمقر كل ولاية، بترتيب رقم الولاية 1..69
COORDS = [(27.87,-0.29),(36.16,1.33),(33.80,2.88),(35.88,7.11),(35.56,6.17),(36.75,5.08),(34.85,5.73),(31.62,-2.22),(36.47,2.83),(36.37,3.90),
(22.79,5.52),(35.40,8.12),(34.88,-1.32),(35.37,1.32),(36.71,4.05),(36.75,3.06),(34.67,3.26),(36.82,5.77),(36.19,5.41),(34.83,0.15),
(36.88,6.91),(35.19,-0.63),(36.90,7.77),(36.46,7.43),(36.37,6.61),(36.26,2.75),(35.93,0.09),(35.70,4.54),(35.40,0.14),(31.95,5.32),
(35.70,-0.63),(33.68,1.02),(26.51,8.48),(36.07,4.76),(36.76,3.48),(36.77,8.31),(27.67,-8.15),(35.61,1.81),(33.37,6.86),(35.43,7.14),
(36.29,7.95),(36.59,2.45),(36.45,6.26),(36.26,1.97),(33.27,-0.31),(35.30,-1.14),(32.49,3.67),(35.74,0.56),(29.26,0.24),(21.33,0.95),
(34.43,5.07),(30.13,-2.17),(27.20,2.48),(19.57,5.77),(33.10,6.06),(24.55,9.48),(33.95,5.92),(30.58,2.88),(34.11,2.10),(35.39,5.37),
(35.21,5.70),(34.74,8.06),(34.22,-1.27),(35.22,2.32),(35.45,2.90),(34.16,3.50),(35.89,2.75),(35.21,4.18),(32.89,0.54)]
TYPES = ["مواد غذائية", "منتجات فلاحية", "مواد بناء", "أثاث وأغراض شخصية", "بضائع عامة"]
TYPE_MULT = [1.12, 1.00, 1.08, 1.20, 1.00]

def road_km(i, j):
    if i == j: return 25.0                       # نقل داخل الولاية
    (a, b), (c, d) = COORDS[i], COORDS[j]
    p = math.pi / 180
    h = math.sin((c-a)*p/2)**2 + math.cos(a*p)*math.cos(c*p)*math.sin((d-b)*p/2)**2
    return 2*6371*math.asin(math.sqrt(h)) * 1.25  # خط مستقيم × معامل طريق

def true_price(km, w, t, share):
    """دالة التسعير المفترضة لتوليد البيانات الاصطناعية (افتراض، لا واقع)"""
    rate = 60 + 7*min(w, 25)                     # دج/كم تزداد مع الحمولة
    p = (4000 + km*rate) * TYPE_MULT[t]          # 4000 دج رسوم تحميل ثابتة
    if share: p *= 0.55                          # تقاسم الشاحنة يخفض حصة التاجر
    return max(p, 6000)

def feats(km, w, t, share):
    return [km, w, km*w/1000, math.log(km), math.log(w)] + [1.0 if t == k else 0.0 for k in range(5)] + [1.0 if share else 0.0]

N = 20000
rows = []
for _ in range(N):
    i, j = int(rng.integers(0, 69)), int(rng.integers(0, 69))
    w = float(np.clip(round(rng.lognormal(0.8, 0.9), 1), 0.2, 25))
    t, s = int(rng.integers(0, 5)), bool(rng.random() < 0.3)
    km = road_km(i, j)
    price = true_price(km, w, t, s) * float(rng.lognormal(0, 0.10))
    rows.append((km, w, t, s, price))

if os.path.exists("real_trips.csv"):             # بيانات حقيقية إن وُجدت
    for r in csv.DictReader(open("real_trips.csv", encoding="utf-8")):
        rows.append((road_km(int(r["from_idx"]), int(r["to_idx"])), float(r["weight"]), int(r["type_idx"]), r["share"] in ("1", "True", "true"), float(r["price"])))
    print("تمت إضافة بيانات حقيقية")

X = np.array([feats(km, w, t, s) for km, w, t, s, _ in rows])
y = np.array([r[4] for r in rows])
Xtr, Xte, ytr, yte = train_test_split(X, y, test_size=0.2, random_state=SEED)

mu, sd = Xtr.mean(0), Xtr.std(0); sd[sd == 0] = 1
Z = lambda A: (A - mu) / sd

def metrics(pred):
    return dict(MAE=mean_absolute_error(yte, pred), MAPE=float(np.mean(np.abs(pred-yte)/yte))*100, R2=r2_score(yte, pred))

res = {}
lin = LinearRegression().fit(Xtr, ytr); res["انحدار خطي (أساس مقارنة)"] = metrics(lin.predict(Xte))
gbr = GradientBoostingRegressor(n_estimators=200, max_depth=3, random_state=SEED).fit(Z(Xtr), np.log(ytr)); res["Gradient Boosting"] = metrics(np.exp(gbr.predict(Z(Xte))))
mlp = MLPRegressor(hidden_layer_sizes=(32, 16), activation="relu", max_iter=3000, early_stopping=True, n_iter_no_change=40, tol=1e-6, learning_rate_init=0.003, random_state=SEED).fit(Z(Xtr), np.log(ytr))
res["شبكة عصبية MLP (المنشورة)"] = metrics(np.exp(mlp.predict(Z(Xte))))
true_te = np.array([true_price(x[0], x[1], int(np.argmax(x[5:10])), x[10] > 0.5) for x in Xte])
res["سقف نظري (الدالة الحقيقية دون ضجيج)"] = metrics(true_te)

print(f"{'النموذج':44s}{'MAE (دج)':>12s}{'MAPE %':>9s}{'R²':>8s}")
for k, v in res.items(): print(f"{k:44s}{v['MAE']:12.0f}{v['MAPE']:9.1f}{v['R2']:8.3f}")

r5 = lambda a: [float(f"{x:.5g}") for x in np.ravel(a)]
m = res["شبكة عصبية MLP (المنشورة)"]
model = dict(
    mu=r5(mu), sd=r5(sd),
    W=[[[float(f"{x:.5g}") for x in row] for row in W] for W in mlp.coefs_],
    b=[r5(b) for b in mlp.intercepts_],
    meta=dict(n=len(rows), mae=round(m["MAE"]), mape=round(m["MAPE"], 1), r2=round(m["R2"], 3), arch="11-32-16-1"))
json.dump(model, open("model.json", "w"), ensure_ascii=False, separators=(",", ":"))
json.dump(res, open("metrics.json", "w"), ensure_ascii=False, indent=1)
print("saved model.json:", os.path.getsize("model.json"), "bytes")
