# android/app/proguard-rules.pro
-keepattributes Signature,RuntimeVisibleAnnotations,AnnotationDefault
-keep class com.android.billingclient.** { *; }
-keep class com.google.android.gms.ads.** { *; }