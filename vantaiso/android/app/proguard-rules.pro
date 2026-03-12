# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class com.google.firebase.** { *; }
-dontwarn io.flutter.embedding.**

# HTTP Package (dart:io based HTTP client)
-keep class dart.** { *; }
-keepclassmembers class ** {
    *** get(...);
    *** post(...);
    *** put(...);
    *** delete(...);
    *** patch(...);
}

# Gson (used for JSON serialization)
-keepattributes Signature
-keepattributes *Annotation*
-dontwarn sun.misc.**
-keep class com.google.gson.** { *; }
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer

# Keep JsonSerializable classes
-keepclassmembers class * {
  @com.google.gson.annotations.SerializedName <fields>;
}

# Keep all model classes (DTOs)
-keep class vn.dktn.vantaiso.** { *; }
-keep class * extends java.lang.Object { *; }

# Keep data classes and their constructors
-keepclassmembers class * {
    <init>(...);
}

# Json Serialization (json_serializable package)
-keepattributes *Annotation*
-keepclassmembers class * {
  @com.google.gson.annotations.SerializedName <fields>;
  @kotlinx.serialization.SerialName <fields>;
}

# Keep all classes with @JsonSerializable annotation
-keep @interface com.google.gson.annotations.SerializedName
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

# Freezed classes (if using)
-keep class **.freezed.** { *; }
-keep class * extends **.freezed.** { *; }

# Keep ApiError and related error classes
-keep class * extends java.lang.Throwable { *; }
-keep class * implements java.io.Serializable { *; }

# Retrofit (if using)
-keepattributes Signature
-keepattributes Exceptions
-keepattributes *Annotation*

# OkHttp
-dontwarn okhttp3.**
-dontwarn okio.**
-keep class okhttp3.** { *; }
-keep interface okhttp3.** { *; }

# Keep line numbers for debugging
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Keep generic signature of classes
-keepattributes Signature

# Keep inner classes
-keepattributes InnerClasses
-keepattributes EnclosingMethod

# Firebase
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

# Remove logging in release
-assumenosideeffects class android.util.Log {
    public static *** d(...);
    public static *** v(...);
    public static *** i(...);
}

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep enums
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# Parcelable
-keepclassmembers class * implements android.os.Parcelable {
    public static final ** CREATOR;
}

# Keep custom exceptions
-keep public class * extends java.lang.Exception

# ⭐⭐⭐ CRITICAL: Prevent LateInitializationError ⭐⭐⭐
# Keep all local variables and late-init fields
-keepclassmembers class * {
    *** result;
    *** response;
    *** data;
    *** token;
}

# Don't optimize away late-init logic
-optimizations !code/simplification/arithmetic,!code/simplification/cast,!field/*,!class/merging/*
-keepattributes LocalVariableTable,LocalVariableTypeTable

# Keep all Dart/Flutter internal classes
-keep class io.flutter.** { *; }
-keep class androidx.lifecycle.** { *; }
-dontwarn androidx.lifecycle.**

# Prevent stripping of late-init variables and their initialization
-keepclassmembers class * {
    private <fields>;
}

# Keep R8 from removing unused code that might be needed at runtime
-dontwarn javax.annotation.**
-dontwarn javax.inject.**
-dontwarn sun.misc.Unsafe

# Keep source file names and line numbers for better error reporting
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
