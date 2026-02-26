# openclaw.nvim

Neovim плагин для интеграции с OpenClaw AI ассистентом.

## Установка

### Lazy.nvim

```lua
{
  "KiboMibo/openclaw.nvim",
  opts = {
    url = "ws://100.94.174.31:18789",  -- твой Tailscale IP
    token = "твой-токен",
    prompt_prefix = "Объясни этот код:",
  }
}
```

## Настройка

```lua
opts = {
  -- URL OpenClaw Gateway (Tailscale или локально)
  url = "ws://localhost:18789",
  
  -- Токен доступа
  token = "твой-токен",
  
  -- Префикс по умолчанию
  prompt_prefix = "Объясни этот код:",
  
  -- Автоматически показывать ответ
  deliver = true,
}
```

## Контекст плейсхолдеры

- `@this` — выделение или текст под курсором
- `@buffer` — весь текущий буфер
- `@diff` — git diff
- `@diagnostics` — ошибки линтера

## Команды

| Команда | Описание |
|---------|----------|
| `<leader>oa` | Спросить с выделением |
| `<leader>oA` | Спросить с entire буфером |
| `<leader>o/` | Выбрать промпт |

## Примеры

```lua
-- Свой промпт
require("openclaw").ask("Напиши тесты для @this")

-- С буфером
require("openclaw").ask_buffer()

-- Выбрать из списка
require("openclaw").select()
```

## Токен

Получить токен:
```bash
grep "token" ~/.openclaw/openclaw.json
```

## Зависимости

- [plenary.nvim](https://github.com/nvim-lua/plenary.nvim) — для async job
- OpenClaw CLI в PATH
