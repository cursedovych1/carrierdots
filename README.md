<div align="center">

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
- Пустые кружки можно скрыть
- Меню настроек на русском и английском
- Кнопка респринга прямо в настройках

## 📱 Требования

| | |
|---|---|
| Система | iOS 15 |
| Джейлбрейк | rootless, например [Dopamine](https://ellekit.space/dopamine/) |
| Зависимости | PreferenceLoader, ElleKit |
| Целевое устройство | iPhone 6s, iOS 15.8.4 |

## 📦 Установка

1. Скачайте `.deb` из раздела **Releases**.
2. Откройте его в **Sileo** или **Filza** и установите.
3. Сделайте респринг.
4. Откройте **Настройки → Carrierdots**.

## ⚙️ Настройки

| Параметр | Значения | По умолчанию |
|---|---|---|
| Язык | Русский / English | Русский |
| Включить | вкл / выкл | вкл |
| Пустые кружки | вкл / выкл | вкл |
| Количество точек | 4 / 5 | 5 |
| Размер точки | 3 – 7 | 5.5 |
| Расстояние между точками | 0.5 – 3 | 1.0 |
| Толщина контура | 0.5 – 1.5 | 0.75 |

> iOS 15 передаёт только 4 уровня сигнала. В режиме 5 точек они растягиваются на всю шкалу. Для точного соответствия выберите 4 точки.

## 🛠 Сборка из исходников

Нужны [Theos](https://theos.dev) и iOS SDK.

```bash
make package FINALPACKAGE=1
```

Готовый пакет появится в папке `packages/`.

## 🗂 Структура

```
├── Tweak.x      # сам твик
├── prefs/       # меню настроек
├── layout/      # запись для PreferenceLoader и иконки
├── assets/      # картинки для README
├── control      # описание пакета
└── Makefile
```

## 🐞 Нашли баг?

Создайте [issue](https://github.com/cursedovych1/carrierdots/issues): укажите модель, версию iOS и приложите скриншот статус-бара.

## 🇬🇧 English

Carrierdots replaces the iOS 15 cellular signal bars with the classic dots from iOS 7–10. Rootless jailbreaks only. Install the `.deb` from **Releases** with Sileo or Filza, respring, then open **Settings → Carrierdots**.
