# توضيح بنية الباك إند - Backend Architecture Clarification

## الوضع الحالي - Current Situation

### 🔴 المشكلة - The Problem
هناك **مشروعان منفصلان** للباك إند:

1. **AI Backend** (yanabie-ai-backend) - مشروع محلي للـ AI Chat
   - المسار: `C:\Users\HP\CascadeProjects\yanabie-ai-backend`
   - الوظيفة: AI Assistant & Smart Search فقط
   - السيرفر: `http://localhost:8000` (محلي)
   - **لا يحتوي على** إندبوينت البحث عن المنتجات

2. **Main E-commerce Backend** (yanabieperfumes.com) - المشروع الأساسي المرفوع لايف
   - المسار: `/home/u784611111/domains/yanabieperfumes.com/public_html` (سيرفر)
   - الوظيفة: المتجر الإلكتروني الكامل + المنتجات + الطلبات
   - السيرفر: `https://yanabieperfumes.com` (لايف)
   - **يحتوي على** إندبوينت البحث عن المنتجات

## ✅ الحل الصحيح - The Correct Solution

### 1. تخزين الصور - Image Storage
**الإجابة:** نعم، يجب أن تكون منفصلة تماماً في المشروع الأساسي

- **المسار المقترح في السيرفر:** `/home/u784611111/domains/yanabieperfumes.com/public_html/public/uploads/panoramas`
- **الإندبوينت:** `POST /api/v1/admin/panorama/upload`
- **الوصول عبر الويب:** `https://yanabieperfumes.com/uploads/panoramas/`

هذا المسار:
- منفصل تماماً عن ملفات المشروع الأساسية
- لا يسبب أي تعارض مع السورس كود
- آمن ومحمي في مجلد public

### 2. البحث عن المنتجات - Product Search
**الإجابة:** نعم، يجب أن يكون من السيرفر المرفوع لايف

- **الإندبوينت:** `GET /api/v1/products/suggestion-product`
- **السيرفر:** `https://yanabieperfumes.com`
- **الوظيفة:** البحث في قاعدة بيانات المنتجات الرئيسية

## 📋 الخطوات المطلوبة - Required Steps

### الخطوة 1: نشر إندبوينت رفع الصور على السيرفر
يجب إنشاء PanoramaController في المشروع الأساسي (على السيرفر) وليس في AI Backend المحلي.

**الملفات المطلوبة للنشر عبر FTP:**
1. `PanoramaController.php` → `/app/Http/Controllers/Api/`
2. تحديث `routes/api.php` → إضافة Route جديد
3. إنشاء مجلد `public/uploads/panoramas`

### الخطوة 2: إعداد Flutter App
تم بالفعل:
- ✅ baseUrl = `https://yanabieperfumes.com` (السيرفر المرفوع لايف)
- ✅ إندبوينت البحث عن المنتجات: `/api/v1/products/suggestion-product`
- ✅ إندبوينت رفع الصور: `/api/v1/admin/panorama/upload`

## 🎯 الخلاصة - Summary

| العملية | السيرفر | الإندبوينت | الحالة |
|---------|---------|------------|--------|
| رفع صور البانوراما | yanabieperfumes.com (لايف) | `/api/v1/admin/panorama/upload` | ⚠️ يحتاج نشر |
| البحث عن المنتجات | yanabieperfumes.com (لايف) | `/api/v1/products/suggestion-product` | ✅ جاهز |
| تخزين بيانات الجولات | Firebase Firestore | - | ✅ جاهز |

## ⚠️ ملاحظة هامة
AI Backend المحلي (yanabie-ai-backend) هو مشروع منفصل تماماً ولا يجب استخدامه لعمليات Panorama Admin App. جميع العمليات يجب أن تتم على السيرفر الرئيسي yanabieperfumes.com.
