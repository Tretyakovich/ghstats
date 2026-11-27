#!/usr/bin/env lua
-- ghstats.lua — статистика GitHub-репозитория через API
-- Зависимости: lua, curl, luarocks install dkjson (или lua-cjson)
-- Использование: lua ghstats.lua <owner/repo>

local function sh(cmd)
    local p = io.popen(cmd)
    local out = p:read("*a")
    p:close()
    return out
end

local function get_json(url)
    local raw = sh(string.format('curl -s -H "Accept: application/vnd.github+json" "%s"', url))
    local ok, data = pcall(require, "dkjson")
    if not ok then
        error("Установите dkjson: luarocks install dkjson")
    end
    return data.decode(raw)
end

local function fmt_num(n)
    if n >= 1000000 then return string.format("%.1fM", n / 1000000) end
    if n >= 1000    then return string.format("%.1fk", n / 1000) end
    return tostring(n)
end

local function fmt_date(s)
    -- "2024-01-15T10:20:30Z" -> "2024-01-15"
    return s and s:sub(1, 10) or "—"
end

local function get_stars(owner, repo)
    return (get_json(string.format("https://api.github.com/repos/%s/%s", owner, repo)))
end

local function get_langs(owner, repo)
    return (get_json(string.format("https://api.github.com/repos/%s/%s/languages", owner, repo)))
end

local function get_commits(owner, repo, n)
    return (get_json(string.format(
        "https://api.github.com/repos/%s/%s/commits?per_page=%d",
        owner, repo, n or 5)))
end

-- ---------------- main ----------------

local args = {...}
if #args < 1 then
    print("Использование: lua ghstats.lua <owner/repo>")
    print("Пример:        lua ghstats.lua lua/lua")
    os.exit(1)
end

local slug = args[1]
local owner, repo = slug:match("^([^/]+)/([^/]+)$")
if not owner then
    print("❌ Неверный формат. Используйте owner/repo")
    os.exit(1)
end

print(string.format("🔍 Загружаю данные: %s/%s\n", owner, repo))

local info = get_stars(owner, repo)
if not info or info.message then
    print("❌ Ошибка API: " .. (info and info.message or "нет ответа"))
    os.exit(1)
end

print("📦 " .. (info.full_name or slug))
print("📝 " .. (info.description or "без описания"))
print(string.rep("─", 50))
print(string.format("⭐ Звёзды:        %s", fmt_num(info.stargazers_count or 0)))
print(string.format("🍴 Форки:         %s", fmt_num(info.forks_count or 0)))
print(string.format("👀 Watchers:      %s", fmt_num(info.watchers_count or 0)))
print(string.format("🐛 Открыто issue: %s", fmt_num(info.open_issues_count or 0)))
print(string.format("📅 Создан:        %s", fmt_date(info.created_at)))
print(string.format("🔄 Обновлён:      %s", fmt_date(info.updated_at)))
print(string.format("📜 Лицензия:      %s", info.license and info.license.spdx_id or "—"))
print(string.format("🌿 Ветка:         %s", info.default_branch or "—"))

-- Языки
local langs = get_langs(owner, repo)
if langs then
    local total = 0
    for _, v in pairs(langs) do total = total + v end
    if total > 0 then
        print("\n💻 Языки:")
        local list = {}
        for k, v in pairs(langs) do
            table.insert(list, {name = k, bytes = v})
        end
        table.sort(list, function(a, b) return a.bytes > b.bytes end)
        for i = 1, math.min(#list, 5) do
            local pct = list[i].bytes / total * 100
            print(string.format("   %-12s %5.1f%%  %s", list[i].name, pct,
                string.rep("█", math.floor(pct / 2))))
        end
    end
end

-- Последние коммиты
local commits = get_commits(owner, repo, 5)
if commits and #commits > 0 then
    print("\n📜 Последние коммиты:")
    for _, c in ipairs(commits) do
        local msg = (c.commit.message:gsub("\n.*", ""))
        local author = c.commit.author.name or "?"
        local date = fmt_date(c.commit.author.date)
        print(string.format("   %s  %-15s  %s", date, author:sub(1, 15), msg:sub(1, 40)))
    end
end

print()