# PantryPlan — Smart Pantry, Meal Planner & Grocery App (প্যান্ট্রি প্ল্যান মোবাইল অ্যাপ)

> **"Plan meals. Save money. Waste less."**

**PantryPlan** হলো **Flutter** দিয়ে তৈরি একটি মোবাইল ও মাল্টি-প্ল্যাটফর্ম অ্যাপ্লিকেশন, যা আপনার বাসার রান্নাঘর/প্যান্ট্রির খাবার হিসাব রাখা, মিল প্ল্যান করা এবং বাজারের (Grocery) তালিকা গুছিয়ে রাখতে সাহায্য করে—যাতে খাবার নষ্ট কম হয় এবং টাকা সাশ্রয় হয়।

---

## 📱 সরাসরি Android অ্যাপ ডাউনলোড করুন (Public Download)

যারা কোড না চালিয়ে সরাসরি মোবাইলে অ্যাপটি ব্যবহার করতে চান, তারা নিচের লিংক থেকে **PantryPlan APK** ডাউনলোড করে Android ফোনে ইনস্টল করতে পারবেন:

- 👉 **[PantryPlan.apk ডাউনলোড করুন (v1.0.0)](https://github.com/ArmanX22/PantryPlan-Mobile-App/releases/latest/download/PantryPlan.apk)**
- অথবা **[Releases পেজ](https://github.com/ArmanX22/PantryPlan-Mobile-App/releases)** থেকে ডাউনলোড করুন।

*(ইনস্টল করার সময় ফোনে "Install from unknown sources" পারমিশন চাইলে Allow দিন।)*

---
## 🎯 প্রজেক্টের মূল কাজ কী?

অনেক সময় বাসায় কী কী খাবার বা উপকরণ আছে তা মনে না থাকায় প্রয়োজনের অতিরিক্ত বাজার হয়ে যায় অথবা খাবার মেয়াদোত্তীর্ণ হয়ে নষ্ট হয়। **PantryPlan** এই সমস্যার সহজ সমাধান দেয়:

1. **প্যান্ট্রি ইনভেন্টরি ম্যানেজমেন্ট (Pantry Inventory):** বাসায় থাকা সব খাবার ও উপকরণের তালিকা যোগ, আপডেট ও ডিলিট করা যায়।
2. **মিল প্ল্যানার (Meal Planner):** দিন ও তারিখ অনুযায়ী কী রান্না বা খাবার খাওয়া হবে তার পরিকল্পনা (`meals`) সাজিয়ে রাখা যায়।
3. **গ্রোসারি লিস্ট (Grocery List):** কী কী কিনতে হবে তার তালিকা তৈরি করা যায় এবং কেনা হয়ে গেলে টিক (`bought`) দিয়ে মার্ক করা যায়।
4. **অফলাইন SQLite ডেটাবেস:** ইন্টারনেট ছাড়াই `sqflite` ডেটাবেসে (`pantryplan.db`) আপনার সব ডেটা নিরাপদে সংরক্ষিত থাকে।

---

## ✨ প্রধান ফিচারসমূহ

- **ইউজার অথেনটিকেশন ও প্রোফাইল (`LoginScreen`, `SignUpScreen`, `AuthStore`):**
  - নতুন অ্যাকাউন্ট তৈরি, লগইন, **My Profile** দেখা এবং **Change Password** সুবিধা (`SharedPreferences` দিয়ে অ্যাকাউন্ট ও সেশন ম্যানেজমেন্ট)।
- **প্যান্ট্রি আইটেম CRUD (`pantry_items` টেবিল):**
  - প্যান্ট্রিতে নতুন খাবার যোগ করা, তালিকা দেখা, পরিবর্তন করা ও মুছে ফেলা।
- **মিল প্ল্যানিং (`meals` টেবিল):**
  - নির্দিষ্ট তারিখের জন্য মিল প্ল্যান যোগ ও পরিচালনা করা।
- **গ্রোসারি ট্র্যাকার (`groceries` টেবিল):**
  - বাজারের আইটেম যোগ করা এবং কেনা সম্পন্ন হলে স্ট্যাটাস আপডেট করা।
- **ক্রস-প্ল্যাটফর্ম সাপোর্ট:**
  - Android, iOS, Web (`sqflite_common_ffi_web`) এবং Desktop-এ চলার উপযোগী কাঠামো।
- **কাস্টম অ্যাপ আইকন:**
  - `flutter_launcher_icons` ও `assets/icon/pantryplan_icon.png` ব্যবহার করে ব্র্যান্ডেড অ্যাপ আইকন।

---

## 🛠️ ব্যবহৃত প্রযুক্তি (Tech Stack)

| ক্যাটাগরি | প্রযুক্তি |
| :--- | :--- |
| **Framework** | Flutter (Dart SDK `^3.13.2`) |
| **Local Database** | SQLite (`sqflite`, `sqflite_common_ffi_web`, `path`) |
| **Preferences / Auth** | `shared_preferences` |
| **UI & Icons** | Material Design, `cupertino_icons`, `flutter_launcher_icons` |

---

## 📂 প্রজেক্টের ফাইল পরিচিতি

- `lib/main.dart` — অ্যাপের সম্পূর্ণ UI ও বিজনেস লজিক (`PantryPlanApp`, `LoginScreen`, `SignUpScreen`, `DashboardScreen`, `AuthStore`, `AppData`)।
- `lib/database_helper.dart` — SQLite ডেটাবেস (`pantryplan.db`) এবং `pantry_items`, `meals`, `groceries` টেবিলের CRUD অপারেশন।
- `pubspec.yaml` — প্রজেক্টের সব প্যাকেজ ডিপেন্ডেন্সি ও অ্যাসেট কনফিগারেশন।
- `assets/icon/pantryplan_icon.png` — অ্যাপের অফিশিয়াল আইকন।
- `PantryPlan-Mobile-App.zip` — সম্পূর্ণ Flutter সোর্স কোড (`lib/`, `android/`, `ios/`, `web/`, `test/`, `assets/`, `pubspec.yaml`) এবং `docs/` ফোল্ডারে প্রজেক্ট প্রপোজাল ও ডকুমেন্টেশন রিপোর্টের জিপ আর্কাইভ।

---

## 🚀 কীভাবে চালাবেন (Run Locally)

1. রিপোজিটরিটি ক্লোন করুন অথবা `PantryPlan-Mobile-App.zip` ডাউনলোড করে আনজিপ করুন।
2. প্রজেক্ট ফোল্ডারে গিয়ে টার্মিনালে চালান:
   ```bash
   flutter pub get
   flutter run
   ```