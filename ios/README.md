# Электрокалькулятор для iPhone (iOS)

Нативная оболочка SwiftUI + WKWebView, iOS 16.0 и новее. Идентификатор приложения: `com.electrocalc.app`. Все вычисления работают офлайн из упакованного `web/index.html`; ссылки на источники открываются в системном Safari View Controller с возможностью открыть их в Safari. Приложение не запрашивает доступ к файлам, контактам, камере или сети. Интернет нужен только для открытия внешней документации.

## Запуск на Mac

1. Скопируйте папку `ios` целиком. Убедитесь, что в `ios/web/index.html` лежит актуальный мобильный HTML. Если рядом с ios находится общая папка `web`, можно обновить копию командой `sh prepare-assets.sh` (в Terminal в папке ios).
2. На Mac установите Xcode с iOS SDK (Xcode 14 или новее; предпочтительно актуальный Xcode), откройте `ElectroCalc.xcodeproj`. Дополнительные пакеты, CocoaPods и генератор не нужны.
3. Для симулятора выберите ElectroCalc → любой установленный iPhone Simulator → Run (⌘R). Либо выполните в папке ios:
   ```sh
   xcodebuild -project ElectroCalc.xcodeproj -scheme ElectroCalc -configuration Debug -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
   ```
4. Для установки на свой iPhone: Xcode → Settings → Accounts / Apple Accounts → войти в свой Apple Account. Подключить iPhone к Mac и подтвердить доверие; при необходимости включить «Режим разработчика» на телефоне. Target ElectroCalc → Signing & Capabilities → Automatically manage signing → выбрать собственную Team. Если идентификатор `com.electrocalc.app` занят, задать уникальный собственный идентификатор. Выбрать подключённый iPhone и нажать Run. Персональный аккаунт подходит для локального тестирования, но имеет ограничения на срок подписи/профили.
5. Для экспортируемого IPA с действительной подписью нужен соответствующий сертификат/профиль и зарегистрированный iPhone. В Xcode выбрать Any iOS Device (arm64), Product → Archive → Distribute App → Development/Ad Hoc (варианты зависят от аккаунта) → Export. Не передавайте никому ключи или учётные данные. Для TestFlight или App Store требуется участие в Apple Developer Program и отдельная публикация.

Официальные инструкции:
- https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices
- https://developer.apple.com/documentation/xcode/distributing-apps-to-your-development-devices

## Проверка после сборки
1. Запустить на iPhone и в авиарежиме; все вкладки, ввод и расчёт должны работать без Интернета.
2. Переключить материалы/размеры и убедиться, что таблица/схема обновились.
3. Включить Интернет и открыть источник в Safari; закрыть документ и убедиться, что состояние калькулятора не сбросилось.
4. Проверить поворот экрана, тёмную тему, область выреза/индикатора Home и клавиатуру.

## Статус
Это исходный проект, не готовый подписанный IPA. На Windows нет Xcode/iOS SDK; подпись, сборка и проверка на реальном iPhone выполняются на Mac. Иконка, схема запуска, исходники Swift и локальный HTML входят в проект.
