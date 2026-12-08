# Roblox Agent Template

Локальная основа Roblox-проекта с Rojo, закреплёнными инструментами Rokit, Wally, проверками и инструкциями для Codex/EGM. Пример Score проверяет правило начисления очков за предмет и загрузку общего кода; сами предметы, интерфейс и сохранение ещё не реализованы.

## Быстрый старт

1. Установите Git, [Rokit](https://github.com/rojo-rbx/rokit#installation) и Roblox Studio. Откройте терминал в корне репозитория.
2. Выполните `rokit install`, затем `lune run setup`. Первая команда устанавливает инструменты из rokit.toml; вторая устанавливает Wally-пакеты и загружает Roblox type definitions для закреплённой версии luau-lsp. Нужен интернет.
3. Запустите `lune run check`. Команда проверяет формат, Selene, типы исходного кода через luau-lsp с Rojo sourcemap, Lune-тест и сборку Rojo в build/game.rbxlx. Если любая стадия не прошла, команда завершается с ошибкой.
4. Для Studio установите соответствующий [плагин Rojo](https://rojo.space/docs/v7/getting-started/installation/), запустите `rojo serve`, откройте собранный файл и подключите плагин. Проверьте Output и Play.

На новой машине команды выполняются из корня. Если исполняемые файлы не находятся, перезапустите терминал и проверьте PATH Rokit. Selene получает описание Roblox API через интернет при выполнении проверки. `Packages/`, определения, sourcemap и build генерируются; `wally.lock` следует хранить в Git. Чтобы повторить разрешение зависимостей, запустите setup после изменения wally.toml.

## Работа с агентами

Начните отдельный основной чат Game Elephant и создавайте отдельный основной чат Feature Elephant для каждой фичи. Готовые инструкции для старта, три режима работы, worktree и границы независимого ревью: [docs/AGENT_WORKFLOW.md](docs/AGENT_WORKFLOW.md). Файлы памяти находятся в docs/. Пользовательские роли субагентов лежат в .codex/agents, а проектные skills — в .agents/skills. При необходимости откройте проект как доверенный в Codex и начните новую сессию, чтобы конфигурация и навыки были обнаружены.

Для официального EGM в desktop установите [плагин EGM](https://chatgpt.com/plugins/plugins_6aeb90f47ec88191a3c107e01d3eb357); для CLI следуйте [инструкции EGM](https://github.com/google/elephant-goldfish-model/blob/main/docs/codex.md):

```sh
codex plugin marketplace add google/elephant-goldfish-model
codex plugin add egm@egm
```

После установки откройте новую сессию. Используйте официальный EGM только после проверки его требований к инструментам и изоляции. Сами файлы шаблона не устанавливают EGM.

## Проверка и границы

CI запускает те же `lune run setup` и `lune run check`. Автоматическая проверка архитектурных ограничений пока не реализована. Тесты Lune не проверяют Roblox engine, синхронизацию, RemoteEvents и многопользовательскую игру: это отдельные проверки в Studio. Studio MCP подключается по желанию, см. [официальную документацию Roblox](https://create.roblox.com/docs/studio/mcp).

В данном проекте template repository ещё локальный. После согласования создайте репозиторий на GitHub, отправьте содержимое и включите настройку Template repository; затем можно использовать GitHub “Use this template”. Не публикуйте без согласия владельца. Поменяйте имя в wally.toml и default.project.json под игру.
