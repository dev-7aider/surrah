# Flutter ProGuard Rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Drift / SQLite ProGuard Rules
-keep class sqlite3.** { *; }
-keep class com.simonbinder.sqlite3_flutter_libs.** { *; }

# Home Widget ProGuard Rules
-keep class es.antonborri.home_widget.** { *; }
-keep class com.haider.surrah.** { *; }

# Local Notifications & Gson TypeToken ProGuard Rules (prevents R8 stripping scheduled notifications)
-keep class com.dexterous.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keepattributes Signature, InnerClasses, EnclosingMethod

# AndroidX and Material
-dontwarn androidx.**
-dontwarn com.google.android.play.core.**
-keep class androidx.lifecycle.DefaultLifecycleObserver

# Google Play Services Auth & Google Sign-In Rules
-keep class com.google.android.gms.auth.** { *; }
-keep class com.google.android.gms.common.** { *; }
-keep class io.flutter.plugins.googlesignin.** { *; }
