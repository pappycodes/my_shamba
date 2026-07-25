# Flutter ProGuard Rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.provider.** { *; }

# Isar Database ProGuard Rules
-keep class dev.isar.** { *; }
-dontwarn dev.isar.**

# Firebase ProGuard Rules
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# Serialization & Annotations
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod

# Google Play Core Deferred Components
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }

