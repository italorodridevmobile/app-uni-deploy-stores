# COLABORA UNIMEDJP

```Versão beta 1.0.1 ´´´

>>> develop: Branch desenvolvimento
>>> main: branch de produção

COMANDOS PARA RODAR TESTES UNITÁRIOS
>>> flutter test
>>> dart test

COMANDOS PARA GERAR RELEASE (sempre ofuscado)
>>> flutter build appbundle --release --obfuscate --split-debug-info=build/debug-info/<versao>
>>> flutter build ipa --release --obfuscate --split-debug-info=build/debug-info/<versao>

Guardar a pasta build/debug-info/<versao> e o build/app/outputs/mapping/release/mapping.txt de cada versão publicada
(o mapping.txt vai no Play Console como arquivo de desofuscação). Sem eles não dá para ler stack traces de produção:
>>> flutter symbolize -i <stacktrace.txt> -d build/debug-info/<versao>/app.android-arm64.symbols
