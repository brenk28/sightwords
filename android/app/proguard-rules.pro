# Add project specific ProGuard rules here.
# By default, the flags in this file are appended to flags specified
# by Android build tools.
#
# For more details, see
#   http://developer.android.com/guide/developing/tools/proguard.html

# If your project uses WebView with JSBridge, uncomment the following
# and specify the fully qualified class name to the JSBridge interface:
#-keepclassmembers class fqcn.of.javascript.interface.for.webview {
#   public *;
#}

# Capacitor
-keep class com.getcapacitor.** { *; }
-keep public class * extends com.getcapacitor.Plugin

# AndroidX
-dontwarn androidx.appcompat.widget.SearchView$SearchAutoComplete
