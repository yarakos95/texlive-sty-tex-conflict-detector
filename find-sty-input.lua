#!/usr/bin/env lua
-- The MIT License Copyright (c) 2025 Yarakashi Kikohshi

if not arg[1] then
    print("Usage: lua find-sty-input.lua <file_name>")
    os.exit(1)
end

local listfile = arg[1]

local function contains_self_input(realpath, basename)
    local f = io.open(realpath, "r")
    if not f then
        return false, "cannot open file: " .. realpath
    end

    -- Lua パターン安全化
    local function escape(s)
        return (s:gsub("(%W)", "%%%1"))
    end
    local b = escape(basename)

    -- コメント除去
    local function strip_comment(line)
        return line:gsub("%%.*", "")
    end

    local patterns = {
        -- \input basename.tex
        "\\input%s+" .. b .. "%.tex$",
        -- \input{basename.tex}
        "\\input%s*%{" .. b .. "%.tex%}$",
        -- \input basename
        "\\input%s+" .. b .. "$",
        -- \input{basename}
        "\\input%s*%{" .. b .. "%}$"
    }

    for line in f:lines() do
        line = strip_comment(line)
        for _, pat in ipairs(patterns) do
            if line:match(pat) then
                f:close()
                return true
            end
        end
    end

    f:close()
    return false
end

local lf = io.open(listfile, "r")
if not lf then
    error("cannot open list file: " .. listfile)
end

for basename in lf:lines() do
    basename = basename:gsub("%s+$", "")  -- 改行・空白除去
    if basename ~= "" then

        -- 対象ファイル名は "<basename>.sty"
        local styname = basename .. ".sty"

        -- kpsewhich で実ファイル検索
        local pipe = io.popen("kpsewhich " .. styname)
        local realpath = pipe:read("*l")
        pipe:close()

        if realpath and realpath ~= "" then
            -- 実際のファイル内容を調べる
            local ok = contains_self_input(realpath, basename)
            if ok then
                print(basename)
            end
        else
            print(basename .. " : NOT FOUND (kpsewhich failed)")
        end
    end
end

lf:close()
