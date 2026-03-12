# ==========================================
# ProGuard Rules for Flutter Release Build
# ==========================================
# Các rules này ngăn R8/ProGuard minify/obfuscate code
# gây ra LateInitializationError trong release builds
# ==========================================

# ==========================================
# CORE FLUTTER
# ==========================================
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# ==========================================
# JSON SERIALIZATION - CRITICAL
# ==========================================
# Keep all JSON serializable annotations
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses
-keepattributes EnclosingMethod

# Keep all DTO classes (Data Transfer Objects)
# IMPORTANT: Thay đổi package name nếu khác
-keep class vn.dktn.vantaiso.features.**.dtos.** { *; }
-keep class vn.dktn.vantaiso.features.**.data.dtos.** { *; }
-keep class vn.dktn.vantaiso.core.**.dtos.** { *; }

# Keep all model classes
-keep class vn.dktn.vantaiso.features.**.models.** { *; }
-keep class vn.dktn.vantaiso.core.**.models.** { *; }

# Keep all data classes
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
    @kotlinx.serialization.SerialName <fields>;
}

# ==========================================
# FREEZED CLASSES
# ==========================================
-keep class **.freezed.** { *; }
-keepclassmembers class **.freezed.** { *; }

# ==========================================
# DIO & NETWORK
# ==========================================
-keep class okhttp3.** { *; }
-keep interface okhttp3.** { *; }
-dontwarn okhttp3.**
-dontwarn okio.**

# ==========================================
# ERROR HANDLING
# ==========================================
# Keep all error/exception classes
-keep class * extends java.lang.Throwable { *; }
-keep class * extends java.lang.Exception { *; }
-keep class vn.dktn.vantaiso.core.error.** { *; }

# ==========================================
# KEEP SOURCE INFO FOR DEBUGGING
# ==========================================
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# ==========================================
# GSON
# ==========================================
-keep class com.google.gson.** { *; }
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer
-keepclassmembers,allowobfuscation class * {
  @com.google.gson.annotations.SerializedName <fields>;
}

# ==========================================
# PREVENT STRIPPING LATE-INIT VARIABLES
# ==========================================
# This is CRITICAL to prevent LateInitializationError
-keepclassmembers class * {
    <init>(...);
}

# ==========================================
# NATIVE METHODS
# ==========================================
-keepclasseswithmembernames class * {
    native <methods>;
}

# ==========================================
# ENUMS
# ==========================================
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
    *;
}

# ==========================================
# REMOVE DEBUG LOGS IN RELEASE
# ==========================================
-assumenosideeffects class android.util.Log {
    public static *** d(...);
    public static *** v(...);
    public static *** i(...);
    public static *** w(...);
}

# Remove print statements
-assumenosideeffects class java.io.PrintStream {
    public void println(...);
    public void print(...);
}
