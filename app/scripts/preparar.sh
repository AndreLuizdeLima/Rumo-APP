#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

# O SDK não estava instalado quando os fontes foram escritos.
# Copia somente o wrapper oficial; preserva todo o código e configurações do app.
if [[ ! -f android/gradle/wrapper/gradle-wrapper.jar ]]; then
  modelo_dir="$(mktemp -d)"
  trap 'rm -rf "$modelo_dir"' EXIT
  flutter create --no-pub --empty --platforms=android --org com.rumo --project-name rumo "$modelo_dir/modelo"
  cp "$modelo_dir/modelo/android/gradlew" android/gradlew
  cp "$modelo_dir/modelo/android/gradlew.bat" android/gradlew.bat
  cp "$modelo_dir/modelo/android/gradle/wrapper/gradle-wrapper.jar" android/gradle/wrapper/
  chmod +x android/gradlew
fi
flutter pub get
dart run flutter_launcher_icons
dart format lib
