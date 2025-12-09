#!/usr/bin/env lua
-- The MIT License Copyright (c) 2025 Yarakashi Kikohshi

local lfs = require("lfs")

local want_main = false
for _, a in ipairs(arg or {}) do
    if a == "main" then
        want_main = true
        break
    end
end

-- kpsewhich で TEXMFDIST を取得
local function get_texmfdist()
    local p = io.popen("kpsewhich -var-value=TEXMFDIST")
    if not p then return nil end
    local dist = p:read("*l")
    p:close()
    return dist
end

-- tlpkg ディレクトリを決定
local function get_tlpkg_dir()
    local dist = get_texmfdist()
    if not dist then return nil end
    return dist:gsub("texmf%-dist$", "tlpkg")
end

-- tlpkg 内で texlive.tlpdb.main.* を探す
local function find_tlpdb()
    local dir = get_tlpkg_dir()
    if not dir then return nil end

    local pattern
    if want_main then
        pattern = "^texlive%.tlpdb%.main%."
    else
        pattern = "^texlive%.tlpdb"
    end

    for file in lfs.dir(dir) do
        if file:match(pattern) then
            return dir .. "/" .. file
        end
    end
    return nil
end

-- 実行
local tlpdb = find_tlpdb()
if not tlpdb then
    io.stderr:write("Error: texlive.tlpdb(.main.*) not found.\n")
    os.exit(1)
end

local current_pkg = nil
local in_runfiles = false
local runfiles = {}

local function basename(path)
    -- path の basename を抽出 (拡張子を除く)
    local name = path:match("([^/]+)$")          -- 最後の / 以降
    local base = name:match("^(.*)%.%w+$")       -- 拡張子除去
    local ext  = name:match("%.([%w]+)$")        -- 拡張子
    return base, ext
end

local function process_pkg(pkgname, runfiles)
    local sty = {}
    local tex = {}

    for _, f in ipairs(runfiles) do
        local base, ext = basename(f)
        if base and ext then
            if ext == "sty" then
                sty[base] = true
            elseif ext == "tex" then
                tex[base] = true
            end
        end
    end

    for base, _ in pairs(sty) do
        if tex[base] then
            print(string.format('%s', base))
        end
    end
end

for line in io.lines(tlpdb) do
    -- 新しい package 開始
    local name = line:match("^name%s+(.+)")
    if name then
        -- 前の pkg を処理
        if current_pkg then
        process_pkg(current_pkg, runfiles)
        end
        current_pkg = name
        in_runfiles = false
        runfiles = {}
    elseif line:match("^runfiles") then
        in_runfiles = true
    elseif line:match("^%S") then
        -- 新しいセクション開始 → runfiles セクション終了
        in_runfiles = false
    elseif in_runfiles then
        -- runfiles 中の行（先頭スペースで始まる）
        local f = line:match("^%s+(%S+)")
        if f then
        table.insert(runfiles, f)
        end
    end
end

-- 最後のパッケージを処理
if current_pkg then
    process_pkg(current_pkg, runfiles)
end
