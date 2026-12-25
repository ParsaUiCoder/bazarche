[//]: # (# shop_app)

[//]: # ()
[//]: # (A new Flutter project.)

[//]: # ()
[//]: # (## Getting Started)

[//]: # ()
[//]: # (This project is a starting point for a Flutter application.)

[//]: # ()
[//]: # (A few resources to get you started if this is your first Flutter project:)

[//]: # ()
[//]: # (- [Learn Flutter]&#40;https://docs.flutter.dev/get-started/learn-flutter&#41;)

[//]: # (- [Write your first Flutter app]&#40;https://docs.flutter.dev/get-started/codelab&#41;)

[//]: # (- [Flutter learning resources]&#40;https://docs.flutter.dev/reference/learning-resources&#41;)

[//]: # ()
[//]: # (For help getting started with Flutter development, view the)

[//]: # ([online documentation]&#40;https://docs.flutter.dev/&#41;, which offers tutorials,)

[//]: # (samples, guidance on mobile development, and a full API reference.)


# بازارچه (Bazarche)

فروشگاه اینترنتی ابزار و یراق‌آلات، ساخته‌شده با Flutter و Supabase. فارسی، راست‌چین و ریسپانسیو (اندروید و وب).

## امکانات

- فهرست محصولات، جستجو، فیلتر دسته‌بندی و مرتب‌سازی
- صفحه‌ی اصلی با بنر، پیشنهاد ویژه (تایمر قابل مدیریت) و پرطرفدارها
- جزئیات کالا: گالری، مشخصات فنی، موجودی، نظرات و امتیاز
- سبد خرید و علاقه‌مندی‌ها (ماندگار)
- ثبت‌نام و ورود، ثبت سفارش با آدرس، تاریخ شمسی
- پنل ادمین: محصولات و موجودی، دسته‌بندی‌ها، سفارش‌ها، درآمد، نظرات، تایمر پیشنهاد ویژه
- تم روشن/تاریک، نوار ناوبری منحنی

## تکنولوژی‌ها

Flutter، Riverpod، go_router، Supabase (Auth، Postgres، RLS، Storage)

## معماری

Feature-first با لایه‌های data / domain / presentation. امنیت (نقش ادمین، قیمت سفارش، موجودی) در دیتابیس با RLS و توابع SQL اعمال می‌شود، نه در اپ.

## اجرا

```bash
flutter pub get
flutter run
```

مقادیر `lib/core/config/env.dart` را با پروژه‌ی Supabase خودتان جایگزین کنید و اسکریپت‌های SQL را اجرا کنید.

## تست

```bash
flutter test
```

## اسکرین‌شات‌ها

![صفحه اصلی](screenshots/home.png)
![لیست محصولات و جستجو](screenshots/products.png)
![جزئیات کالا](screenshots/details.png)
![سبد خرید](screenshots/cart.png)
![ثبت سفارش](screenshots/checkout.png)
![سفارش های من](screenshots/orders.png)
![ورود](screenshots/login.png)
![مدیریت محصولات](screenshots/admin_products.png)
![درآمد](screenshots/admin_revenue.png)
![سفارش ها](screenshots/admin_orders.png)
![تم تاریک](screenshots/dark.png)