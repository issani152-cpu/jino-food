import 'package:flutter/material.dart';

/// ====== الإعدادات: غيّر هذه القيم فقط ======

/// من Supabase: Project Settings > API
const String kSupabaseUrl = 'https://zihkydtcpjecuszgoqgp.supabase.co';
const String kSupabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InppaGt5ZHRjcGplY3VzemdvcWdwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTU3NDQ5OTIsImV4cCI6MjExMTMyMDk5Mn0.6nYpSNWTJriUa_V-5K-YhLxOCnmC7AFVRCccWc33iqM';

/// البريد الإلكتروني لحساب صاحب المطعم (نفس البريد في ملف supabase/setup.sql)
const String kAdminEmail = 'admin@jinofood.com';

/// رقم صاحب العمل
const String kOwnerPhone = '0674744441';

/// رقم المحل الظاهر للزبون في خانة حالة الطلب
const String kShopPhone = kOwnerPhone;

/// سعر التوصيل بالدينار
const int kDeliveryFee = 100;

/// أرقام الهاتف
const List<String> kPhones = [kOwnerPhone, '0667669602'];

/// اسم جدول الطلبات
const String kOrdersTable = 'jino_orders';

/// هذه نسخة صاحب المطعم (لا تشاركها مع الزبائن).
const bool kOwnerMode = true;

/// ألوان الشعار
const Color kOrange = Color(0xFFF7931E);
const Color kBlack = Color(0xFF111111);
