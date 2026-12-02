# بدون ماك محلي

نعم، يمكن إكمال التطوير والبناء بدون ماك على مكتبك:

## 1) السورس جاهز هنا
مشروع Xcode كامل: `DriveBrowser.xcodeproj`

## 2) البناء على ماك سحابي (GitHub Actions)
الملف: `.github/workflows/ios-build.yml`

- يشتغل على `macos-14`
- يبني للتطبيق على **iOS Simulator** بدون شهادات
- يرفع الـ `.app` كـ Artifact من تبويب Actions

## 3) التثبيت على آيفون حقيقي / السيارة
يحتاج:
1. حساب **Apple Developer** (مدفوع للنشر)
2. شهادات + Provisioning (ومنها CarPlay Audio)
3. إما:
   - Mac مستأجر / GitHub Actions مع أسرار التوقيع → IPA → TestFlight
   - أو خدمة مثل Codemagic / MacStadium

## 4) ما الذي لا يمكن تجاوزه بدون Apple؟
- نشر App Store
- صلاحية CarPlay على جهاز حقيقي
- اختبار شاشة السيارة فعلياً

السورس + نموذج CarPlay + StoreKit + المتصفح والمشغّل مكتملون في المشروع؛ البناء السحابي يغني عن شراء ماك للخطوة الأولى.
