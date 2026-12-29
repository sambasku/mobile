# Firebase Measurement mereferensi AdvertisingIdClient, tapi modul
# play-services-ads-identifier dikeluarkan dari classpath karena app
# tidak mengumpulkan advertising ID (deklarasi Play = No).
-dontwarn com.google.android.gms.ads.identifier.AdvertisingIdClient
-dontwarn com.google.android.gms.ads.identifier.AdvertisingIdClient$Info

# SQLCipher (Bejelujor Phase 7E) - R8 jangan strip native bridge.
-keep class net.sqlcipher.** { *; }

# Godot (Bejanjang Lok) - dipanggil dari native lewat JNI, AAR tidak membawa
# aturan keep sendiri.
-keep class org.godotengine.godot.** { *; }
