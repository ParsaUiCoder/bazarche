class Review {
  const Review({
    required this.author,
    required this.rating,
    required this.date,
    required this.text,
  });

  final String author;
  final int rating;
  final String date;
  final String text;
}

const _pool = [
  Review(
    author: 'علی ر.',
    rating: 5,
    date: 'دو هفته پیش',
    text: 'کیفیت ساخت عالی بود و دقیقاً مطابق توضیحات. ارزش خرید دارد.',
  ),
  Review(
    author: 'مریم ک.',
    rating: 4,
    date: 'سه هفته پیش',
    text: 'بسته‌بندی خوب بود و سریع رسید. فقط انتظار داشتم کمی ارزان‌تر باشد.',
  ),
  Review(
    author: 'حسین م.',
    rating: 5,
    date: 'یک ماه پیش',
    text: 'بعد از چند هفته استفاده کاملاً راضیم. پیشنهاد می‌کنم.',
  ),
  Review(
    author: 'سارا ت.',
    rating: 3,
    date: 'یک ماه پیش',
    text: 'در کل خوب است ولی با تصاویر کمی تفاوت داشت.',
  ),
  Review(
    author: 'رضا ن.',
    rating: 4,
    date: 'دو ماه پیش',
    text: 'نسبت به قیمت عملکرد قابل قبولی دارد.',
  ),
  Review(
    author: 'نگار ا.',
    rating: 5,
    date: 'دو ماه پیش',
    text: 'دقیقاً همان چیزی بود که می‌خواستم. ممنون از بازارچه.',
  ),
];

/// نظرات نمونه‌ی ثابت برای هر محصول (تا اتصال به بک‌اند).
List<Review> reviewsFor(int productId) => [
  for (var i = 0; i < 3; i++) _pool[(productId + i * 2) % _pool.length],
];