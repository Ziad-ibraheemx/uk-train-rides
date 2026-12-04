# UK Train Rides — مرحلة MySQL Workbench

الخطوات ماشية على نفس ترتيب وأسامي ملف التيم التاني (`UK_Train_Rides_Analysis.sql`)، متحولة من SQL Server لـ MySQL، وجوه الـ 9 مهام بتاعة المرحلة.

## ترتيب التشغيل
شغّل الملفات من `01` لـ `09` بالترتيب، أو شغّل `00_full_script_all_steps.sql` لوحده.

| الملف | المحتوى |
|---|---|
| 01_create_database.sql | إنشاء قاعدة البيانات `uk_train_rides` |
| 02_import_dataset.sql | استيراد الـ CSV في `TrainRides_Raw` |
| 03_data_exploration.sql | أول 10 صفوف، معلومات الأعمدة، القيم الناقصة، القيم الفريدة، الـ cardinality بتاعة المحطات، فحوصات الصحة، إحصائيات السعر والـ outliers |
| 04_data_cleaning.sql | جدول `TrainRides` النضيف + توحيد حالة الحروف (UPPER) + الأعمدة الجديدة `Journey_Duration_Minutes` و `Delay_Duration_Minutes` و `Is_Cancelled` |
| 05_data_modeling.sql | Star Schema: `Fact_Rides` + 5 جداول Dim |
| 06_sql_analysis.sql | Part A: تحليلات التيم التاني (median حسب درجة ونوع التذكرة، أداء المحطات، Composite Risk Score...) / Part B: أسئلة الإيراد والطرق والطلب والـ refunds |
| 07_kpis.sql | الـ KPIs الإجمالية والشهرية |
| 08_create_views.sql | 6 Views لـ Power BI و Python |
| 09_data_validation.sql | 34 اختبار PASS/FAIL |

**قبل ملف 02:** عدّل مسار الـ CSV في `LOAD DATA`، وضيف `OPT_LOCAL_INFILE=1` في
Manage Connections ← Advanced ← Others.

## التحويل من SQL Server لـ MySQL
`TOP` ← `LIMIT` · `sp_help` ← `DESCRIBE` · `LTRIM(RTRIM())` ← `TRIM()` · `LEN` ← `CHAR_LENGTH` ·
`ISNUMERIC` ← `REGEXP` · `TRY_CAST` ← `STR_TO_DATE` · `DATEDIFF(MINUTE)` ← `TIME_TO_SEC` ·
`BIT` ← `TINYINT(1)` · `PERCENTILE_CONT` ← `ROW_NUMBER` + `COUNT` (حساب الـ median والـ quartiles)

## المكان اللي اختلفت فيه عن ملف التيم التاني
1. **الـ 916 رحلة اللي وقت وصولها قبل وقت قيامها** كانوا بيتمسحوا (بيتحطلهم `''`). دي قطارات بتعدّي نص الليل (مثلاً تقوم 23:30 وتوصل 01:20)، فسبت الأوقات وزودت 24 ساعة في حساب المدة.
2. **الأسعار اللي فوق 80 ماتقصّتش.** اتحسبت وظهرت كـ outliers (1,555 تذكرة) بنفس طريقة الـ IQR، بس اتسابت زي ما هي لأنها أسعار حقيقية (First Class / Anytime / طرق طويلة). لو اتقصّت، إجمالي الإيراد هيقع من £741,921 لـ £678,348 وكل توقعات الإيراد هتبوظ.
3. **العملة GBP (£)** مش Euros.
4. **الـ KPIs بتحسب كل الرحلات.** فلتر `WHERE Journey_Duration_Minutes IS NOT NULL` كان بيشيل كل الرحلات الملغية، فعدد الإلغاءات في الـ KPIs كان بيطلع 0.
5. **Top 10 Departure Station** مترتبة حسب العدد (كانت مترتبة حسب الاسم).
6. زودت توحيد `EDINBURGH` ← `EDINBURGH WAVERLEY`، وتحويل `'0'` في وقت الوصول الفعلي لـ NULL.

## التسليم لمسؤول Python
- `data/TrainRides_cleaned.csv`: الداتا النضيفة (31,653 صف × 20 عمود) بنفس أسامي أعمدة التيم التاني.
- لو هيتصل بالقاعدة مباشرة: `vw_TrainRides_Full` للـ EDA، و `vw_Daily_Demand` و `vw_Daily_Class_Demand` للـ Forecasting.
- الخانات الفاضية في `Actual_Arrival_Time` و `Journey_Duration_Minutes` = رحلات ملغية.
