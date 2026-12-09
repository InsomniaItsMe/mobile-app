# Мобильная разработка

**Выполнил: Буянов Никита**

## Демонстрация проектов

- [Веб-приложение Supabase](https://insomniaitsme.github.io/mobile-app/)
- [Веб-приложение Firebase](https://insomniaitsme.github.io/mobile-app/firebase/)
- [Приложение Flutter Web](https://insomniaitsme.github.io/mobile-app/flutter/)
- [Сборки Android APK](https://github.com/InsomniaItsMe/mobile-app/actions/workflows/build.yml)
- [Сборки Flutter Web](https://github.com/InsomniaItsMe/mobile-app/actions/workflows/web.yml)

## Реализованный функционал

### Supabase

- Авторизация через GitHub.
- Подключение базы данных PostgreSQL.
- Регистрация пользователей.
- Получение списка записей.
- Настройка прав доступа RLS.

### Firebase

- Авторизация через GitHub.
- Работа с Cloud Firestore.
- Чтение и запись данных.

### Мобильное приложение

Приложение разработано на Flutter и Dart.

Поддерживается запуск на Android и в браузере.
Реализован вход через GitHub с использованием
Firebase Authentication и выход из аккаунта.

### Автоматизация сборки

GitHub Actions используется для создания APK,
сборки Flutter Web и публикации на GitHub Pages.

## Структура репозитория

| Файл или папка | Назначение |
|---|---|
| lib/main.dart | Код приложения Flutter |
| android/ | Конфигурация Android |
| docs/ | Сайт Supabase |
| docs/firebase/ | Сайт Firebase |
| web/ | Конфигурация веб-приложения |
| pubspec.yaml | Зависимости Flutter |
| .github/workflows/ | Автоматизация сборки |

## Технологии

Dart, Flutter, Firebase, Supabase, PostgreSQL,
HTML, CSS, JavaScript, GitHub Actions.
