# Погода

Первый прототип Android-приложения на Flutter: подсказки городов при вводе, текущая погода и прогноз на 5 дней.

## Запуск

```sh
flutter pub get
flutter run
```

Для получения названия города и прогноза приложение использует Open-Meteo. API-ключ не требуется; для работы нужен интернет.

## Структура кода

- `lib/app` — настройка приложения и темы.
- `lib/features/weather/data` — запросы к Open-Meteo.
- `lib/features/weather/domain` — модели города и погоды.
- `lib/features/weather/presentation` — экран погоды и его виджеты.
