<img src="assets/icon.png" width="160" alt="Иконка Carrierdots">

# Carrierdots

**Точки вместо полосок сигнала, как в iOS 7–10**

![iOS](https://img.shields.io/badge/iOS-15-black?logo=apple)
![Jailbreak](https://img.shields.io/badge/jailbreak-rootless-7a4be6)
![Version](https://img.shields.io/badge/version-1.4.0-409cff)

</div>

---

## ✨ Возможности

- ●●●○○ вместо стандартных полосок в статус-баре
- 4 или 5 точек на выбор
- Настройка размера, расстояния и толщины контура

## 📱 Требования

| | |
|---|---|
| Система | iOS 15 |
| Джейлбрейк | rootless |
| Зависимости | PreferenceLoader, ElleKit |
| Тестировалось на | iPhone 6s, iOS 15.8.4 |

## 📦 Установка

1. Скачайте `.deb` из раздела **Releases**.
2. Откройте его в **Sileo** или **Filza** и установите.
3. Вы великолепны!

## ⚙️ Настройки

| Параметр | Значения |
|---|---|
| Язык | Русский / English |
| Включить | вкл / выкл |
| Пустые кружки | вкл / выкл |
| Количество точек | 4 / 5 |
| Размер точки | 3 – 7 |
| Расстояние между точками | 0.5 – 3 |
| Толщина контура | 0.5 – 1.5 |

> iOS 15 передаёт только 4 уровня сигнала. В режиме 5 точек они растягиваются на всю шкалу. Для точного соответствия выберите 4 точки.

## 🛠 Сборка из исходников

Нужны [Theos](https://theos.dev) и iOS SDK.

```bash
make package FINALPACKAGE=1
```

Готовый пакет появится в папке `packages/`.

## 🗂 Структура

```
├── Tweak.x      # Твик
├── prefs/       # Меню настроек
├── layout/      # запись для PreferenceLoader и иконки
├── assets/      # Иконка для README
├── control      
└── Makefile
```

## 🐞 Нашли баг?

Создайте [issue](https://github.com/cursedovych1/carrierdots/issues): укажите модель, версию iOS и приложите скриншот статус-бара.
