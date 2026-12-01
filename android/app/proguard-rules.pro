# Regras R8 do app. As regras do engine do Flutter são injetadas pelo
# Flutter Gradle Plugin, e os plugins (OneSignal, ML Kit, notificações etc.)
# trazem as suas como consumer rules — aqui fica só o que falta.
# Se o build de release falhar com "Missing classes", copiar o conteúdo de
# build/app/outputs/mapping/release/missing_rules.txt para cá.

# Deferred components do Flutter referenciam o Play Core, que o app não usa.
-dontwarn com.google.android.play.core.**

# okhttp (adicionado para o ucrop) referencia provedores TLS opcionais.
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn org.conscrypt.**
-dontwarn org.bouncycastle.**
-dontwarn org.openjsse.**

# Mantém linha/arquivo nos stack traces (traduzidos pelo mapping.txt).
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
