# Конфигурация Neovim

Персональная конфигурация Neovim на **Lua** + **lazy.nvim** с LSP, автодополнением,
форматированием, линтингом, поиском, git-интеграцией, терминалом,
просмотром Markdown и отладкой (DAP) для Python и других языков.

Проверено на:

| Компонент | Версия |
| --- | --- |
| ОС | ALT Workstation K 11.5 (Nemorosa), `ID=altlinux` |
| Neovim | 0.11.5 (`neovim-0.11.5-alt1`) |
| Python | 3.13.13 через pyenv (`~/.pyenv/shims/python3`) |
| Node.js / npm | 22.23.3 / 10.9.9 |
| ripgrep | 16.0.0 |

Репозиторий: `git@github.com:pilotrzn/neovim_config.git` (ветка `main`),
разворачивается в `~/.config/nvim`.

## Содержание

- [1. Требования](#1-требования)
- [2. Порядок установки](#2-порядок-установки)
- [3. Структура проекта](#3-структура-проекта)
- [4. Плагины](#4-плагины)
- [5. LSP, форматтеры, линтеры](#5-lsp-форматтеры-линтеры)
- [6. Горячие клавиши](#6-горячие-клавиши)
- [7. Пользовательские и полезные команды](#7-пользовательские-и-полезные-команды)
- [8. Отладка Python: практические сценарии](#8-отладка-python-практические-сценарии)
- [9. Обслуживание и обновление](#9-обслуживание-и-обновление)
- [10. Известные особенности и ограничения](#10-известные-особенности-и-ограничения)
- [11. Соглашение о коммитах](#11-соглашение-о-коммитах)

<!-- markdownlint-disable MD013 -- таблицы клавиш и команды бывают длиннее 80 символов -->

---

## 1. Требования

### 1.1. Neovim ≥ 0.11 — обязательно

Конфиг использует API, появившийся в Neovim 0.11:

- `vim.lsp.config()` / `vim.lsp.enable()` (`lua/lsp.lua`) — вместо `require("lspconfig").setup()`;
- `vim.diagnostic.jump()` (`<leader>`-маппинги `[d` / `]d`);
- `mason-lspconfig.nvim` v2 (в v2 обязателен Neovim 0.11+);
- `vim.loader.enable()` в `init.lua`.

Проверка:

```bash
nvim --version | head -1     # должно быть NVIM v0.11.x или новее
```

В репозитории ALT Linux 11 (p11) версия `neovim` соответствует требованиям.
Если на другой машине версия старее — поставьте 0.11+ из upstream (AppImage/`unsquashfs`,
сборка/официальный tarball), иначе конфиг не загрузится.

### 1.2. Пакеты ОС (ALT Linux 11К)

```bash
sudo apt-get update
sudo apt-get install -y \
    neovim \
    git curl wget unzip \
    ripgrep \
    node npm \
    gcc make \
    python3
```

Что и зачем:

| Пакет ALT | Обязательность | Зачем нужен |
| --- | --- | --- |
| `neovim` | обязательно | сам редактор, версия ≥ 0.11 |
| `git` | обязательно | bootstrap `lazy.nvim`, установка плагинов, Mason, `vim-fugitive` |
| `ripgrep` (`rg`) | обязательно | `Telescope live_grep` (`<leader>fg`) иначе не работает |
| `node` + `npm` | обязательно | Mason ставит npm-пакеты: `vtsls`, `vue-language-server`, `yaml-language-server`, `bash-language-server`, `html-lsp`, `prettier`, `eslint_d`, `markdownlint-cli2` |
| `gcc` + `make` | обязательно | сборка `telescope-fzf-native` (`build = "make"`) и компиляция treesitter-парсеров |
| `unzip`, `curl`/`wget` | обязательно | Mason скачивает релизы архивами, `lazy.nvim` — через git/curl, `markdown-preview` — свой бинарник |
| `python3` | обязательно | Mason-пакет `debugpy` (отладчик Python), `pyright` |
| `python3-venv` | опционально | нужен, если Mason использует **системный** python3 (`python3 -m venv`); при работе через `pyenv` не требуется — pyenv-сборки содержат `venv` |
| `chromium-browser` | опционально | `markdown-preview.nvim`: в `lua/plugins/markdown-preview.lua` жёстко задан `vim.g.mkdp_browser = "/usr/bin/chromium-browser"` (в ALT 11.5 это симлинк на `/usr/bin/chromium`) |
| `xclip` (X11) или `wl-clipboard` (Wayland) | рекомендуется | `core/options.lua` включает `clipboard = "unnamedplus"` — без провайдера буфера копирование в системный буфер не работает |

Проверка провайдеров и окружения внутри Neovim:

```vim
:checkhealth provider
:checkhealth vim.lsp
```

### 1.3. Шрифт

Интерфейс использует иконки (devicons, neo-tree, bufferline, lualine, диагностика).
Нужен **Nerd Font** (например, JetBrainsMono Nerd Font / Hack Nerd Font): скачать с
<https://www.nerdfonts.com>, распаковать в `~/.local/share/fonts`, затем `fc-cache -f -v`.
Без Nerd Font иконки будут отображаться квадратами/вопросиками.

### 1.4. Python-окружение (для LSP и DAP)

- `pyright` (LSP) и `debugpy` (отладчик) ставятся через Mason — отдельно `pip install` не нужен.
- В конфиге `pyright` запускается как `pyright-langserver --stdio` из `mason/bin`, а
  интерпретатор проекта определяется:
  - для отладки — `resolve_python` в `lua/plugins/dap-python.lua`
    (`.venv`/`venv`/`.env`/`env` в корне проекта → иначе `python3` из `PATH`, т.е. pyenv-shim);
  - для LSP — pyright берёт `python` из `PATH` процесса, который его запустил
    (сам `VIRTUAL_ENV` он не читает: при `python` из `.venv/bin` в `PATH` в поиск
    попадает `.venv/lib/pythonX.Y/site-packages`, без него — системный интерпретатор).
- Важен **порядок `PATH`**, а не сам факт активации. Если `eval "$(pyenv init --path)"`
  вызывается в `~/.zshrc`, его shims встают **перед** унаследованным `.venv/bin`, и в
  дочернем шелле `python`/`pip` указывают на pyenv, а не на venv проекта.
  В консоли это не видно (`source .venv/bin/activate` выполняется уже после `.zshrc`),
  а в терминале Neovim — видно: `toggleterm`/`:terminal` запускают новый `zsh`, который
  заново читает `~/.zshrc`. Лечится переносом `eval "$(pyenv init --path)"` в
  `~/.zprofile` либо блоком в конце `~/.zshrc`, возвращающим `"$VIRTUAL_ENV/bin"` в
  начало `PATH`:

  ```zsh
  # ~/.zshrc — после export PATH="$PYENV_ROOT/bin:$PATH" и eval "$(pyenv init --path)"
  if [[ -n "$VIRTUAL_ENV" && -d "$VIRTUAL_ENV/bin" ]]; then
    if [[ ":$PATH:" != ":$VIRTUAL_ENV/bin:"* ]]; then
      export PATH="$VIRTUAL_ENV/bin:$PATH"
    fi
  fi
  ```

- Если pyright всё равно не видит пакеты проекта, задайте интерпретатор явно:
  `python.pythonPath` или `python.venvPath` + `python.venv` в `lua/lsp.lua`.

---

## 2. Порядок установки

### Шаг 1. Бэкап текущей конфигурации

```bash
mv ~/.config/nvim       ~/.config/nvim.bak.$(date +%F)
mv ~/.local/share/nvim  ~/.local/share/nvim.bak.$(date +%F)
mv ~/.local/state/nvim  ~/.local/state/nvim.bak.$(date +%F)
```

(последние два каталога содержат плагины, Mason-пакеты и treesitter-парсеры)

### Шаг 2. Клонирование репозитория

```bash
git clone git@github.com:pilotrzn/neovim_config.git ~/.config/nvim
# если нет SSH-ключа:
# git clone https://github.com/pilotrzn/neovim_config.git ~/.config/nvim

cd ~/.config/nvim
git config commit.template .gitmessage   # шаблон сообщений коммитов (необязательно)
```

### Шаг 3. Установка пакетов ОС

```bash
sudo apt-get update
sudo apt-get install -y neovim git curl wget unzip ripgrep node npm gcc make python3
```

### Шаг 4. Первый запуск — bootstrap `lazy.nvim`

```bash
nvim
```

При старте `lua/core/lazy.lua` сам клонирует менеджер плагинов в
`~/.local/share/nvim/lazy/lazy.nvim` (ветка `stable`), после чего подхватывает
все спеки из `lua/plugins/*.lua` (`spec = { { import = "plugins" } }`).

### Шаг 5. Установка плагинов

Внутри Neovim:

```vim
:Lazy sync
```

`sync` доустановит/обновит все плагины по `lazy-lock.json`. Дождитесь окончания,
затем перезапустите Neovim.

### Шаг 6. Установка LSP-серверов, форматтеров, линтеров и отладчика

```vim
:MasonToolsInstallSync
```

Команда блокирующая (`...Sync`) — дождётся установки всего из `ensure_installed`:

- LSP: `pyright`, `lua_ls`, `jinja_lsp`, `ansiblels`, `yamlls`, `bashls`, `marksman`;
- форматтеры: `stylua`, `prettier`, `fixjson`;
- линтеры: `ruff`, `djlint`, `yamllint`, `markdownlint-cli2`, `eslint_d`;
- отладчик: `debugpy` (для `nvim-dap-python`).

При следующих запусках это происходит автоматически: в
`lua/plugins/mason-tool-installer.lua` включён `run_on_start = true`.
Статус и ручная установка — `:Mason`.

### Шаг 7. Treesitter-парсеры

```vim
:TSUpdate
```

`nvim-treesitter` ставит парсеры из `ensure_installed` (`python`, `yaml`, `lua`, `vim`,
`bash`, `json`, `jinja`, `markdown`, `html`, `css`, `javascript`, `typescript`, `vue`)
с `auto_install = true`; первая установка компилируется через `gcc`/`make`.

### Шаг 8. (опционально) Недостающие компоненты

```vim
:MasonInstall vue-language-server
```

В `lua/lsp.lua` включён сервер `vue` (`vue-language-server --stdio`), но его нет в
`ensure_installed`, поэтому на чистой машине он не установится сам — доустановите
вручную либо уберите `vim.lsp.enable("vue")` из `lua/lsp.lua`.

Прочее:

- `chromium-browser` — если пользуетесь `markdown-preview` (`<leader>mp`);
- `xclip` / `wl-clipboard` — для системного буфера обмена;
- Nerd Font — см. раздел 1.3.

### Шаг 9. Проверка работоспособности

```vim
:Lazy          " все плагины установлены, ошибок нет
:Mason         " все пакеты в статусе Installed
:LspInfo       " кастомная команда: список подключённых LSP-клиентов и их root
:checkhealth   " общий отчёт
```

Быстрые «дымовые» проверки:

```bash
# конфиг грузится без ошибок
nvim --headless +qa && echo OK

# адаптер отладки Python зарегистрирован (после открытия .py файла)
nvim --headless -c 'edit /tmp/t.py' \
  -c 'lua print(vim.inspect(require("dap").adapters.python))' -c qa
```

---

## 3. Структура проекта

```text
~/.config/nvim
├── init.lua                     # точка входа: loader, options, keymaps, lazy, lsp
├── lazy-lock.json               # зафиксированные коммиты плагинов
├── .gitignore                   # .archive/, lazy-lock.json
├── .gitmessage                  # шаблон сообщений коммитов
├── .archive/                    # старые/резервные варианты конфигов (не загружаются)
└── lua
    ├── lsp.lua                  # vim.lsp.config/enable, on_attach, :LspInfo, filetype jinja
    ├── core
    │   ├── options.lua          # опции редактора, PATH mason/bin, диагностика, прозрачные окна
    │   ├── keymaps.lua          # глобальные горячие клавиши (leader = Space)
    │   └── lazy.lua             # bootstrap lazy.nvim + spec = plugins
    └── plugins                  # по одному плагину (или группе) на файл
        ├── autopairs.lua            ├── lualine.lua
        ├── autosave.lua             ├── markdown-preview.lua
        ├── bufdel.lua               ├── mason.lua
        ├── bufferline.lua           ├── mason-tool-installer.lua
        ├── cmp.lua                  ├── neo-tree.lua
        ├── conform.lua              ├── none-ls.lua
        ├── dap.lua                  ├── nvim-surround.lua
        ├── dap-python.lua           ├── onedark.lua
        ├── dressing.lua             ├── telescope.lua
        ├── flog.lua                 ├── toggleterm.lua
        ├── fugitive.lua             ├── treesitter.lua
        ├── gitsigns.lua             ├── trouble.lua
        ├── lint.lua                 └── which-key.lua
        └── lspconfig.lua
```

Особенности архитектуры:

- **Один плагин — один файл** в `lua/plugins/`; новый файл подхватывается автоматически.
- **`lazy.nvim`** — менеджер плагинов, `checker = { enabled = true }` (сообщает о новых коммитах).
- **LSP настраивается встроенным API Neovim 0.11**, `nvim-lspconfig` нужен только как источник
  конфигов (`lua/plugins/lspconfig.lua`).
- **Mason** — единая точка установки серверов/форматтеров/линтеров/отладчика; каталог
  `~/.local/share/nvim/mason/bin` добавляется в `PATH` в `core/options.lua`.
- **Русские комментарии** в конфигах, табы (stylua по умолчанию в проекте: `indent_type = Tabs`,
  ширина 4) — Lua-файлы форматируются `stylua` в `conform` при сохранении.

---

## 4. Плагины

| Файл | Плагин | Назначение |
| --- | --- | --- |
| `onedark.lua` | `navarasu/onedark.nvim` | тема `deep`, прозрачный фон, кастомные цвета номеров строк |
| `lualine.lua` | `nvim-lualine/lualine.nvim` | статуслайн (`globalstatus`), индикатор сессии DAP |
| `bufferline.lua` | `akinsho/bufferline.nvim` | вкладки-буферы с иконками и диагностикой |
| `which-key.lua` | `folke/which-key.nvim` | подсказка по `<leader>`-клавишам |
| `neo-tree.lua` | `nvim-neo-tree/neo-tree.nvim` (+ `nvim-lsp-file-operations`, `nvim-window-picker`) | файловое дерево, git-статусы, диагностика |
| `telescope.lua` | `nvim-telescope/telescope.nvim` (+ `fzf-native`) | поиск файлов/строк/буферов/help |
| `cmp.lua` | `hrsh7th/nvim-cmp` (+ `cmp-nvim-lsp`, `cmp-buffer`, `cmp-path`, `cmp-cmdline`, `LuaSnip`) | автодополнение |
| `autopairs.lua` | `windwp/nvim-autopairs` | автозакрытие скобок, интеграция с cmp |
| `nvim-surround.lua` | `kylechui/nvim-surround` | работа со скобками/кавычками/тегами (`ys`, `cs`, `ds`) |
| `lspconfig.lua` | `neovim/nvim-lspconfig` | источник конфигов LSP (сами серверы настраиваются в `lua/lsp.lua`) |
| `mason.lua` | `williamboman/mason.nvim`, `mason-lspconfig.nvim` | установка LSP-серверов |
| `mason-tool-installer.lua` | `WhoIsSethDaniel/mason-tool-installer.nvim` | автоустановка форматтеров/линтеров/отладчика при старте |
| `none-ls.lua` | `nvimtools/none-ls.nvim` | `djlint` для Jinja (форматтер + линтер) |
| `conform.lua` | `stevearc/conform.nvim` | форматирование при сохранении (кроме yaml/jinja) |
| `lint.lua` | `mfussenegger/nvim-lint` | линтинг на `BufWritePost` |
| `treesitter.lua` | `nvim-treesitter/nvim-treesitter` (master) | подсветка, парсеры, `auto_install` |
| `trouble.lua` | `folke/trouble.nvim` | панели диагностик, LSP-символов, quickfix/loclist |
| `gitsigns.lua` | `lewis6991/gitsigns.nvim` | знаки git-изменений в gutter |
| `fugitive.lua` | `tpope/vim-fugitive` | git-команды внутри Neovim |
| `flog.lua` | `rbong/vim-flog` | граф истории git |
| `toggleterm.lua` | `akinsho/toggleterm.nvim` | плавающий терминал |
| `dressing.lua` | `stevearc/dressing.nvim` | красивые `vim.ui.select` / `vim.ui.input` |
| `markdown-preview.lua` | `iamcco/markdown-preview.nvim` | предпросмотр Markdown в браузере |
| `autosave.lua` | `pocco81/auto-save.nvim` | автосохранение на `InsertLeave` (debounce 800 мс) |
| `bufdel.lua` | `wsdjeg/bufdel.nvim` | закрытие/удаление буферов |
| **`dap.lua`** | `mfussenegger/nvim-dap`, `rcarriga/nvim-dap-ui`, `nvim-nio`, `theHamsta/nvim-dap-virtual-text` | отладка (DAP), UI, inline-значения переменных |
| **`dap-python.lua`** | `mfussenegger/nvim-dap-python` | Python-адаптер `debugpy`, конфиги запуска и отладка тестов |

---

## 5. LSP, форматтеры, линтеры

### 5.1. LSP-серверы (`lua/lsp.lua`)

| Сервер | Бинарник | Mason-пакет | Filetypes |
| --- | --- | --- | --- |
| `pyright` | `pyright-langserver --stdio` | `pyright` | python |
| `lua_ls` | `lua-language-server` | `lua-language-server` | lua |
| `bashls` | `bash-language-server start` | `bash-language-server` | sh, bash |
| `yamlls` | `yaml-language-server --stdio` | `yaml-language-server` | yaml, yml (схема Ansible) |
| `ansiblels` | `ansible-language-server --stdio` | `ansible-language-server` | yaml, ansible, yml |
| `jinja_lsp` | `jinja-lsp` | `jinja-lsp` | jinja, j2 |
| `marksman` | `marksman server` | `marksman` | markdown |
| `html` | `vscode-html-language-server --stdio` | `html-lsp` | html, htmldjango |
| `vtsls` | `vtsls --stdio` | `vtsls` | javascript(react), typescript(react) |
| `vue` | `vue-language-server --stdio` | `vue-language-server` ⚠️ не установлен | vue |

Буферные маппинги LSP назначаются в `on_attach` (`lua/lsp.lua`) — см. раздел 6.7.

### 5.2. Форматирование (`lua/plugins/conform.lua`)

| Filetype | Форматтер |
| --- | --- |
| python | `ruff_format` |
| lua | `stylua` |
| json | `fixjson` |
| markdown, javascript, typescript, html, css, vue, jsx/tsx | `prettier` |
| yaml, jinja/j2 | **отключено** (`format_on_save` возвращает `nil`) |
| jinja (через none-ls) | `djlint` |

Форматирование выполняется при сохранении (`timeout_ms = 500`, с фолбэком на LSP-форматирование)
и вручную — `<leader>F` (см. 6.7).

### 5.3. Линтинг (`lua/plugins/lint.lua`, `none-ls`)

| Filetype | Линтер |
| --- | --- |
| python | `ruff` |
| yaml | `yamllint` |
| markdown | `markdownlint-cli2` |
| javascript(react), typescript(react), vue | `eslint_d` |
| jinja | `djlint` (через `none-ls`) |

Линт запускается на `BufWritePost` (`require("lint").try_lint()`).

### 5.4. Дополнительные пакеты Mason

Помимо перечисленного, в системе могут присутствовать пакеты, не входящие в `ensure_installed`
(например, `ansible-lint`, `markdownlint`, `yamlfmt`, `pgformatter`). Это не ошибка — просто
установлены ранее вручную и доступны для использования.

---

## 6. Горячие клавиши

`<leader>` = **пробел** (`vim.g.mapleader = " "` в `core/keymaps.lua`).
`n` — normal, `i` — insert, `v` — visual, `t` — режим терминала.

### 6.1. Общие

| Клавиши | Режим | Действие |
| --- | --- | --- |
| `<leader>w` | n | сохранить файл/буфер (`:w`) |
| `jj` | i | выйти из режима вставки |
| `<leader>bn` | n | открыть новый пустой буфер (`:enew`) |
| `<leader>q` | n | закрыть окно (`:q`) |
| `<leader>r` | n | показать содержимое регистров |
| `<leader>Y` | n | скопировать строку в системный буфер (`"+Y`) |
| `<leader>e` | n | дерево файлов neo-tree (`:Neotree left toggle reveal`) |
| `<leader>?` | n | which-key: подсказка по локальным маппингам буфера |

### 6.2. Окна и перемещение текста

| Клавиши | Режим | Действие |
| --- | --- | --- |
| `<C-h>` `<C-j>` `<C-k>` `<C-l>` | n | переход к левому / нижнему / верхнему / правому окну |
| `\|` | n | вертикальный сплит (`:vsplit`) |
| `\` | n | горизонтальный сплит (`:split`) |
| `J` | v | переместить выделенные строки вниз |
| `K` | v | переместить выделенные строки вверх |
| `<` | v | уменьшить отступ (с сохранением выделения) |
| `>` | v | увеличить отступ (с сохранением выделения) |

### 6.3. Буферы и вкладки

| Клавиши | Режим | Действие |
| --- | --- | --- |
| `<Tab>` | n | следующий буфер (`:BufferLineCycleNext`) |
| `<S-Tab>` | n | предыдущий буфер (`:BufferLineCyclePrev`) |
| `<leader>x` | n | закрыть выбранный буфер (`:BufferLinePickClose`) |
| `<leader>X` | n | закрыть все остальные буферы (`:BufferLineCloseOthers`) |
| `<leader>bd` | n | удалить буфер (`:Bdelete`) |
| `<leader>bD` | n | удалить буфер принудительно (`:Bdelete!`) |
| `<leader>bw` | n | выгрузить буфер (`:Bwipeout`) |

### 6.4. Поиск (Telescope)

| Клавиши | Режим | Действие |
| --- | --- | --- |
| `<leader>ff` | n | поиск файлов (`find_files`) |
| `<leader>fg` | n | поиск по содержимому — live grep (нужен `ripgrep`) |
| `<leader>fb` | n | список открытых буферов |
| `<leader>fh` | n | поиск по справке Neovim |

### 6.5. Терминал (toggleterm)

| Клавиши | Режим | Действие |
| --- | --- | --- |
| `<C-\>` | n, t | показать/скрыть плавающий терминал (`direction = "float"`, 85% экрана, `shell = "zsh"`) |
| `<Esc>` или `jj` | t | выйти из режима терминала в normal (`<C-\><C-n>`) |
| `<C-h>` `<C-j>` `<C-k>` `<C-l>` | t | переключение окон из терминала |
| `<C-w>` | t | префикс оконных команд из терминала |

### 6.6. Markdown

| Клавиши | Режим | Действие |
| --- | --- | --- |
| `<leader>mp` | n | запустить предпросмотр (`:MarkdownPreview`, открывается в chromium) |
| `<leader>mps` | n | остановить предпросмотр |
| `<leader>mpt` | n | переключить предпросмотр |

### 6.7. LSP (маппинги буфера, назначаются при подключении сервера)

Из `on_attach` в `lua/lsp.lua` — работают только в буферах с активным LSP-клиентом:

| Клавиши | Режим | Действие |
| --- | --- | --- |
| `gd` | n | переход к определению |
| `gi` | n | переход к реализации |
| `gr` | n | список ссылок (references) |
| `K` | n | подсказка по символу (hover) |
| `<leader>D` | n | переход к определению типа |
| `<leader>lr` | n | переименование символа (rename) |
| `<leader>ca` | n | code action (исправления/рефакторинг) |
| `[d` | n | предыдущая диагностика (с плавающим окном) |
| `]d` | n | следующая диагностика (с плавающим окном) |
| `<leader>F` | n | форматирование (`conform`, фолбэк на LSP) |
| `<leader>f` | n | форматирование через LSP — только в буферах с `none-ls` (Jinja/djlint) |

### 6.8. Диагностика и списки (Trouble)

| Клавиши | Режим | Действие |
| --- | --- | --- |
| `<leader>qq` | n | все диагностики проекта (`:Trouble diagnostics`) |
| `<leader>qB` | n | диагностики текущего буфера |
| `<leader>cs` | n | символы документа (Trouble symbols) |
| `<leader>cl` | n | LSP-панель (определения/ссылки) справа |
| `<leader>qL` | n | список location list |
| `<leader>qQ` | n | список quickfix |

### 6.9. Git (Fugitive + Flog + Gitsigns)

| Клавиши | Режим | Действие |
| --- | --- | --- |
| `<leader>gs` | n | статус git (`:Git`) |
| `<leader>gb` | n | `:Git blame` |
| `<leader>gd` | n | дифф (`:Gvdiffsplit`) |
| `<leader>gl` | n | лог (`:Git log`) |
| `<leader>gp` | n | `:Git push` |
| `<leader>gf` | n | `:Git fetch` |
| `<leader>gc` | n | `:Git commit --verbose` |
| `<leader>ga` | n | `:Git add` текущего файла |
| `<leader>gA` | n | `:Git add .` (все изменения) |

Дополнительно в буфере `fugitive` (filetype `fugitive`) — локальные маппинги:

| Клавиши | Режим | Действие |
| --- | --- | --- |
| `gs` | n | `:Git` |
| `gq` | n | закрыть окно fugitive |
| `ga` | n | добавить текущий файл |
| `gc` | n | коммит |
| `gp` | n | push |
| `gl` | n | **pull** (в отличие от глобального `<leader>gl` = log) |
| `gd` | n | дифф |

Граф истории — `:Flog`, `:Flogsplit`, `:Floggit` (плагин `vim-flog`).
Знаки изменений и команды `:Gitsigns` (например, `:Gitsigns toggle_current_line_blame`) — от `gitsigns.nvim`.

### 6.10. Отладка (DAP) — Python и не только

Группа `Debug` в which-key; клавиши работают из любого буфера, плагины грузятся по требованию.

| Клавиши | Режим | Действие |
| --- | --- | --- |
| `<leader>db` | n | поставить/снять точку останова |
| `<leader>dB` | n | условная точка останова (спросит условие) |
| `<leader>dR` | n | удалить все точки останова |
| `<leader>dc` | n | старт / продолжить (первый запуск предложит конфигурацию) |
| `<leader>dC` | n | выполнить до курсора (run to cursor) |
| `<leader>di` | n | шаг внутрь (step into) |
| `<leader>dO` | n | шаг через (step over) |
| `<leader>do` | n | шаг наружу (step out) |
| `<leader>dp` | n | пауза |
| `<leader>dr` | n | перезапустить сессию |
| `<leader>dl` | n | повторить последнюю конфигурацию |
| `<leader>dt` | n | остановить отладку |
| `<leader>du` | n | показать/скрыть UI отладчика (scopes, watches, stack, repl) |
| `<leader>de` | n, v | вычислить выражение под курсором / выделение |
| `<leader>dtm` | n | отладить тест-метод (pytest/unittest/django) |
| `<leader>dtc` | n | отладить тест-класс |
| `<leader>dts` | v | отладить выделенный фрагмент кода |

Требует `debugpy` (ставится Mason-ом). При первом `<leader>dc` для нового проекта
`nvim-dap` предложит конфигурацию и может создать `.vscode/launch.json`.

### 6.11. Автодополнение (insert) и surround

| Клавиши | Режим | Действие |
| --- | --- | --- |
| `<C-Space>` | i | вызвать автодополнение |
| `<CR>` | i | подтвердить выбранный пункт |
| `<Tab>` | i, s | следующий пункт меню / переход по сниппету |
| `<S-Tab>` | i, s | предыдущий пункт меню / переход по сниппету назад |
| `<C-e>` | i | отменить автодополнение |
| `<C-b>` / `<C-f>` | i | прокрутить окно документации |
| `ys{motion}{char}` | n, v | добавить окружение (surround) |
| `cs{old}{new}` | n | заменить окружение |
| `ds{char}` | n | удалить окружение |
| `S{char}` | v | обернуть выделение |
| `<C-g>s` | i | обернуть в режиме вставки |

Автопары (`nvim-autopairs`) работают автоматически в режиме вставки и дружат с автодополнением.

### 6.12. Neo-tree (в окне дерева)

| Клавиши | Действие |
| --- | --- |
| `<CR>` / `o` | открыть файл/каталог |
| `l` / `h` | раскрыть / свернуть каталог |
| `a` | создать файл/каталог |
| `d` | удалить |
| `r` | переименовать |
| `y` / `x` / `p` | копировать / вырезать / вставить |
| `R` | обновить дерево |
| `H` | показать/скрыть скрытые файлы |
| `/` | фильтр |
| `q` | закрыть дерево |
| `?` | справка по всем клавишам neo-tree |

---

## 7. Пользовательские и полезные команды

| Команда | Что делает |
| --- | --- |
| `:LspInfo` | кастомная команда из `lua/lsp.lua`: выводит список активных LSP-клиентов, их id и root |
| `:Lazy` | интерфейс менеджера плагинов |
| `:Mason` | интерфейс установки LSP/форматтеров/линтеров/DAP |
| `:MasonToolsInstallSync` | синхронно доустановить всё из `ensure_installed` |
| `:TSUpdate` | обновить/доустановить treesitter-парсеры |
| `:Trouble diagnostics` | панель диагностик (то же, что `<leader>qq`) |
| `:Git`, `:Git blame`, `:Gvdiffsplit` | команды fugitive |
| `:Flog` | граф истории git |
| `:Gitsigns toggle_current_line_blame` | включить/выключить виртуальный blame |
| `:MarkdownPreviewToggle` | предпросмотр Markdown (то же, что `<leader>mpt`) |
| `:DapContinue`, `:DapToggleBreakpoint`, `:DapNew` | команды `nvim-dap` без маппингов |
| `:checkhealth` | диагностика окружения (провайдеры, LSP, treesitter) |

---

## 8. Отладка Python: практические сценарии

### 8.1. Быстрый старт

1. Открыть `.py`-файл (`ft = python` подгружает `nvim-dap-python`).
2. `<leader>db` — поставить точку останова (знак `●` в gutter).
3. `<leader>dc` — запуск. Если для проекта нет `.vscode/launch.json`, `nvim-dap`
   предложит выбрать конфигурацию и создаст его.
4. `<leader>du` — открыть UI (scopes / watches / stack / repl), `<leader>de` — вычислить выражение.
5. `<leader>dt` — завершить сессию.

### 8.2. Своя конфигурация запуска

Файл `.vscode/launch.json` в корне проекта (поддерживается из коробки, `:h dap-launch.json`):

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Run module",
      "type": "python",
      "request": "launch",
      "module": "app.main",
      "args": ["--debug"],
      "env": { "ENV": "dev" },
      "cwd": "${workspaceFolder}",
      "justMyCode": true,
      "console": "integratedTerminal"
    }
  ]
}
```

Либо добавить конфигурацию глобально в `lua/plugins/dap-python.lua`
(`table.insert(require("dap").configurations.python, { ... })`).

### 8.3. Отладка тестов

- `<leader>dtm` — ближайший тест-метод под курсором, `<leader>dtc` — тест-класс,
  `<leader>dts` (visual) — выделенный фрагмент.
- Фреймворк определяется автоматически: `pytest` (если есть `pytest.ini` / `[tool.pytest]`
  в `pyproject.toml`), `django` (если есть `manage.py`), иначе `unittest`.
  Принудительно: `require("dap-python").test_runner = "pytest"` в `dap-python.lua`.
- Отладка тестов использует treesitter-парсер `python` — он в `ensure_installed`.

### 8.4. Интерпретатор и виртуальные окружения

Порядок выбора интерпретатора (`resolve_python` в `lua/plugins/dap-python.lua`):
`VIRTUAL_ENV` → `CONDA_PREFIX` → каталоги `.venv/venv/.env/env` в корне проекта →
`python3` из `PATH` (pyenv-shim). Если нужно жёстко зафиксировать путь — добавьте
в конфигурацию `"python": ["/path/to/python"]` или переопределите `resolve_python`.

### 8.5. Консоль отладчика

По умолчанию `console = "integratedTerminal"` — программа запускается в сплите Neovim.
При желании можно направить консоль в `toggleterm` через
`dap.defaults.fallback.terminal_win_cmd` в `lua/plugins/dap.lua`.

### 8.6. Отладка других языков

Ядро (`dap.lua`) универсально: добавьте адаптер и конфигурацию в `dap.lua`, например

```lua
local dap = require("dap")
dap.adapters.node2 = {
  type = "executable",
  command = "node",
  args = { vim.fn.stdpath("data") .. "/mason/packages/node-debug2-adapter/out/src/nodeDebug.js" },
}
dap.configurations.javascript = {
  { type = "node2", request = "launch", name = "Node", program = "${file}", cwd = vim.fn.getcwd() },
}
```

---

## 9. Обслуживание и обновление

| Команда | Описание |
| --- | --- |
| `:Lazy sync` | привести плагины к состоянию `lazy-lock.json` (установить/обновить недостающее) |
| `:Lazy update` | обновить плагины до последних коммитов и переписать lock-файл |
| `:Lazy restore` | откатить плагины к коммитам из `lazy-lock.json` |
| `:Lazy clean` | удалить плагины, которых больше нет в спецификации |
| `:Lazy profile` | профилирование времени загрузки плагинов |
| `:Mason` | управление пакетами (Install / Update / Uninstall) |
| `:MasonToolsUpdate` | обновить все пакеты из `ensure_installed` |
| `:MasonToolsClean` | удалить пакеты, которых больше нет в `ensure_installed` |
| `:TSUpdate` | обновить treesitter-парсеры |

⚠️ **Важно про `!`**: `:Lazy! sync` (с восклицательным знаком) **игнорирует lock-файл**
и обновляет все плагины до последних версий. Для воспроизводимой установки используйте
`:Lazy sync` без `!`.

Обновление самой конфигурации:

```bash
cd ~/.config/nvim && git pull
nvim +"Lazy sync" +qa                    # или :Lazy sync внутри Neovim
nvim +"MasonToolsInstallSync" +qa
```

### Про `lazy-lock.json` и `.gitignore`

В `.gitignore` добавлена строка `lazy-lock.json`, однако файл уже отслеживается git
(был закоммичен ранее), поэтому изменения в нём продолжают попадать в `git status`.
Если хотите версионировать lock-файл (рекомендуется для воспроизводимости) — уберите
строку из `.gitignore`. Если наоборот, не хотите его в репозитории:

```bash
git rm --cached lazy-lock.json
```

---

## 10. Известные особенности и ограничения

- **Neovim 0.11+** — обязателен (см. 1.1).
- **Автосохранение**: `auto-save.nvim` сохраняет текущий буфер на `InsertLeave`
  (debounce 800 мс) и показывает сообщение `AutoSave: saved at HH:MM:SS`.
  Отключается через `enabled = false` в `lua/plugins/autosave.lua`.
- **Буфер обмена**: `clipboard = "unnamedplus"` требует `xclip` (X11) или `wl-clipboard`
  (Wayland) — проверка `:checkhealth provider`.
- **pyright и venv**: `venvPath`/`venv` не заданы, поэтому для проектов с нестандартным
  расположением окружения добавьте их в `lua/lsp.lua`; для отладки venv определяется
  через `resolve_python` (см. 8.4).
- **markdown-preview** использует жёстко заданный `vim.g.mkdp_browser = "/usr/bin/chromium-browser"`.
  Если браузера нет или он в другом месте — поправьте путь в `lua/plugins/markdown-preview.lua`.
- **`vue-language-server`** включён в `lua/lsp.lua`, но отсутствует в `ensure_installed`
  (см. шаг 8 установки).
- **toggleterm** настроен на `shell = "zsh"`. Если zsh не установлен — замените на `bash`
  в `lua/plugins/toggleterm.lua`.
- **Floating-окна прозрачные** (`NormalFloat`/`FloatBorder` без фона) — задаётся в
  `core/options.lua` и переприменяется на `ColorScheme`.
- **`swapfile`/`backup` отключены, `undofile` включён** — история undo хранится в
  `~/.local/state/nvim/undo`.
- **Кэш Lua-модулей** включён (`vim.loader.enable()`). При подозрительном поведении после
  правок конфига: `:lua vim.loader.reset()` и перезапуск.
- **`.archive/`** — старые варианты конфигов (`_after`, `neo-tree.work`, `tokyonight.bkp`,
  `treesitter.work`), не загружаются и не влияют на работу.

---

## 11. Соглашение о коммитах

В репозитории есть `.gitmessage`:

```text
# Номер заявки:что сделано

# Состояние - применено на указанной среде
# только внесены изменения без применения
```

Включение шаблона:

```bash
cd ~/.config/nvim
git config commit.template .gitmessage
```

Формат сообщения: `Номер заявки: что сделано` (пример из истории:
`AI: выполнены правки с помощью deepseek`).
