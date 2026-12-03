# Module 5: tor-android calls into libtor.so through JNI (native methods of
# TorService) and ships no rules of its own: keep its classes as they are in
# release builds (R8).
-keep class org.torproject.jni.** { *; }
-keep class net.freehaven.tor.control.** { *; }
