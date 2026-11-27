\# ghstats 📊



CLI-утилита на \*\*Lua\*\* для получения статистики GitHub-репозитория.



```

⭐ Звёзды:        15.4k

🍴 Форки:         1.2k

💻 Языки:         C (98.5%) ██████████████████████

```



\## Установка



```bash

\# Установка зависимостей

sudo apt install lua5.4 curl        # Debian/Ubuntu

brew install lua curl               # macOS



\# JSON-парсер

luarocks install dkjson

```



\## Использование



```bash

lua ghstats.lua <owner/repo>



\# Примеры

lua ghstats.lua lua/lua

lua ghstats.lua torvalds/linux

```



\## Возможности



\- ⭐ Звёзды, форки, watchers

\- 🐛 Открытые issues

\- 💻 Разбивка по языкам (топ-5)

\- 📜 Последние 5 коммитов

\- 📅 Даты создания/обновления



\## Лицензия



MIT

