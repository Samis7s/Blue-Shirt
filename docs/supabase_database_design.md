# Blue Shirt Supabase Database Design

هذا الملف هو خريطة النقل من Firebase إلى Supabase. الهدف أن ننقل المشروع على قاعدة PostgreSQL منظمة من البداية، خصوصاً لأن قلب التطبيق هو أرشفة الرياضة والبيانات المترابطة.

## الفكرة العامة

سنستخدم Supabase Auth للحسابات، وPostgreSQL للبيانات، وSupabase Storage للصور والمستندات.

أهم قرار تصميمي: لا نفصل اللاعب والمدرب والحكم والإداري في جداول حسابات مختلفة مثل Firebase. الأفضل في PostgreSQL أن يكون لدينا:

- `profiles`: حساب واحد لكل مستخدم.
- `athlete_profiles`: تفاصيل الفئات الرياضية المقبولة أو قيد المراجعة.
- `registration_requests`: طلبات التسجيل.
- `documents`: كل الملفات والمستندات.
- جداول مرجعية للاتحادات والأندية والرياضات.

هذا يسهل البحث، التقارير، الصلاحيات، والربط المستقبلي مع الأرشفة.

## ERD

```mermaid
erDiagram
  profiles ||--o{ role_assignments : has
  profiles ||--o{ registration_requests : submits
  profiles ||--o| athlete_profiles : owns
  profiles ||--o{ documents : uploads

  roles ||--o{ role_assignments : grants
  federations ||--o{ role_assignments : scoped_to
  clubs ||--o{ role_assignments : scoped_to

  federations ||--o{ federation_clubs : includes
  clubs ||--o{ federation_clubs : belongs_to
  federations ||--o{ federation_content : has
  clubs ||--o{ club_content : has

  federations ||--o{ athlete_profiles : registers_under
  clubs ||--o{ athlete_profiles : registers_under
  athlete_profiles ||--o{ experience_entries : has
  athlete_profiles ||--o{ achievements : has
  athlete_profiles ||--o{ medical_records : has
  athlete_profiles ||--o{ travel_documents : has
  athlete_profiles ||--o{ documents : owns

  sports ||--o{ competitions : categorizes
  federations ||--o{ competitions : organizes
  competitions ||--o{ matches : contains
  clubs ||--o{ match_teams : participates
  matches ||--o{ match_teams : has
  matches ||--o{ match_officials : has
  athlete_profiles ||--o{ match_officials : officiates
  matches ||--o{ sports_archive_entries : source
  profiles ||--o{ sports_archive_entries : creates
```

## الجداول الأساسية

### الحسابات والصلاحيات

| Table | Purpose |
|---|---|
| `profiles` | بيانات المستخدم العامة المرتبطة بـ `auth.users` |
| `roles` | قائمة الأدوار: admin, player, coach, referee, club_admin, federation_editor, club_editor |
| `role_assignments` | صلاحية المستخدم ونطاقها، مثل موظف اتحاد محدد أو موظف نادي محدد |

### الكيانات الرياضية

| Table | Purpose |
|---|---|
| `federations` | الاتحادات |
| `clubs` | الأندية |
| `federation_clubs` | ربط الأندية بالاتحادات |
| `sports` | الرياضات |

### محتوى صفحات الاتحاد والنادي

| Table | Purpose |
|---|---|
| `federation_content` | نبذة، صورة عضو في، بيانات التواصل |
| `club_content` | نبذة، صورة عضو في، بيانات التواصل |
| `social_links` | روابط السوشال ميديا لأي اتحاد أو نادي |
| `gallery_images` | معرض صور الاتحاد أو النادي |

### التسجيل والبروفايلات

| Table | Purpose |
|---|---|
| `registration_requests` | طلبات التسجيل وقبول/رفض الأدمن |
| `athlete_profiles` | بيانات اللاعب/المدرب/الحكم/الإداري بعد التسجيل |
| `experience_entries` | مختصر الخبرات الرياضية المتكررة |
| `achievements` | البطولات والجوائز |
| `medical_records` | بيانات اللاعب الصحية |
| `travel_documents` | الجواز، البوليصة، التأمين، التأشيرة |
| `documents` | كل المستندات والصور المرفوعة |

### الأرشفة الرياضية

| Table | Purpose |
|---|---|
| `competitions` | البطولات والفعاليات |
| `matches` | المباريات أو النتائج |
| `match_teams` | أطراف المباراة أو المشاركين |
| `match_officials` | الحكام والمراقبين |
| `sports_archive_entries` | مدخلات الأرشفة العامة: نتيجة، خبر، صورة، فيديو |

## صلاحيات Supabase المقترحة

سنفعل RLS على كل الجداول.

القواعد الأساسية:

- الأدمن يرى ويعدل كل شيء.
- المستخدم يرى ويعدل بروفايله الشخصي فقط.
- موظف الاتحاد يعدل فقط محتوى اتحاده.
- موظف النادي يعدل فقط محتوى ناديه.
- طلبات التسجيل:
  - المستخدم ينشئ طلبه ويرى طلبه.
  - الأدمن يرى الكل ويقبل/يرفض.
  - لاحقاً موظف الاتحاد أو النادي ممكن يرى الطلبات المرتبطة بنطاقه فقط.
- صفحات الاتحادات والأندية العامة تقرأ للجميع.
- Storage:
  - bucket عام للشعارات والصور العامة.
  - bucket خاص لمستندات المستخدمين.
  - bucket لمحتوى الاتحادات والأندية.

## خريطة نقل Firebase إلى Supabase

| Firebase | Supabase |
|---|---|
| `users/{uid}` | `profiles` + `role_assignments` |
| `players/{uid}` | `athlete_profiles` with `profile_type = player` |
| `coaches/{uid}` | `athlete_profiles` with `profile_type = coach` |
| `referees/{uid}` | `athlete_profiles` with `profile_type = referee` |
| `clubAdmins/{uid}` | `athlete_profiles` with `profile_type = club_admin` |
| `registrationRequests` | `registration_requests` |
| `federations/{id}` | `federations` + `federation_content` + `social_links` + `gallery_images` |
| `clubs/{id}` | `clubs` + `club_content` + `social_links` + `gallery_images` |
| Firebase Storage `users/...` | Supabase Storage bucket `user-documents` + table `documents` |
| Firebase Storage `federations/...` | Supabase Storage bucket `organization-media` + `gallery_images` / content fields |
| Firebase Storage `clubs/...` | Supabase Storage bucket `organization-media` + `gallery_images` / content fields |

## ترتيب التنفيذ المقترح

1. إنشاء مشروع Supabase.
2. تشغيل ملف SQL الأساسي: `docs/supabase_schema.sql`.
3. إنشاء Storage buckets:
   - `public-assets`
   - `organization-media`
   - `user-documents`
4. تشغيل ملف البيانات المرجعية: `docs/supabase_seed_reference_data.sql`.
5. رفع الشعارات والصور الحالية إلى Storage، ثم تحديث `logo_path` لاحقاً إذا قررنا استعمال روابط Storage بدل مسارات assets.
6. بناء Supabase service layer داخل Flutter بدل Firebase service layer.
7. نقل تسجيل الحسابات:
   - Supabase Auth
   - `profiles`
   - `role_assignments`
8. نقل نماذج التسجيل والملفات.
9. نقل داشبورد الاتحاد والنادي.
10. نقل لوحة الأدمن.
11. إيقاف Firebase بعد التأكد من أن كل شاشة تعمل.

## قرار مهم قبل التنفيذ

يفضل أن تكون كل الـ IDs ثابتة ومقروءة مثل:

- federation: `football`, `equestrian`, `shooting`
- club: `kuwait_sc`, `qadsia_club`
- sport: `football`, `equestrian`, `shooting`

هذا يسهل الروابط، الصلاحيات، والهجرة من البيانات الحالية.
