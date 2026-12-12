# StockFlow demo QA

Independent static review by a separate Codex context — APPROVED for the demo diff, excluding temporary Android Kotlin output. Reviewer ran git status --short, git diff --stat, git diff --check, cat, tail, grep and ls. Initial scope findings resolved by excluding macOS generation and documenting l10n.yaml. Claude review remains pending.

Implementer checks using FVM Flutter 3.50.0 and Dart 3.14.0

- PASS — fvm dart format --set-exit-if-changed on affected Dart paths (14 files unchanged), fvm flutter analyze and fvm flutter analyze --no-pub, fvm flutter test -r expanded (3 passed).
- PASS — fixture identity and closed box, unknown upload manual fallback, category filter, required fields, creation and editing, suggestion correction, cancellation, caption privacy and reset.
- PASS — fvm flutter build web --release. Headless Google Chrome with Playwright at 320, 390, 768 and 1440 by 900. Tab and Enter from entry, Tab and type Salvia in search. New product, select file using browser picker, request suggestion and verify manual message at each width. Browser checks use synthetic photos.
- PASS — 1440 Chrome, search Salvia, open Compartir, download PNG and copy caption. Visually compared docs/demo/sf-export.png to preview and inspected clipboard. Lino, Caja Salvia, Regalos, matching green box and description. Neither output exposes quantity.
- PASS — fvm flutter build apk --debug and fvm flutter build ios --debug --no-codesign. Android build installed required SDK platforms. Gradle daemon stopped.
- NOT TESTED — physical Android and iOS camera, gallery, permission denial, share destinations, signed iOS installation, Safari and OS text scaling. No Android device detected. Wireless iPhone detected but no signing team in the project.
