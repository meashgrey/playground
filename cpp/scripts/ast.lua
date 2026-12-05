--[[
xmake task: dump the Clang AST of the project's sources.

    xmake ast                          -- every source file
    xmake ast perfect_forwarding       -- one target (a src/*.cpp file name)
    xmake ast --dumpfilter=factory     -- only declarations whose name matches
    xmake ast --dumpfilter=factory move_semantics

Compile flags come from build/compile_commands.json, so the AST reflects the
same -std, -I and -D flags the real build uses. Run a plain `xmake` first if
that file is missing or stale.

Extra Clang flags can be passed through as well:

    xmake ast --extra="-Xclang -ast-dump-decl-types"
]]

task("ast")
    set_category("plugin")
    on_run(function (name)
        import("core.base.json")
        import("core.base.option")

        -- Where the compilation database lives (see plugin.compile_commands.
        -- autoupdate in xmake.lua).
        local compdb = "build/compile_commands.json"

        -- Read the database into { [file] = { directory = ..., args = {...} } }.
        -- xmake writes "arguments"; fall back to "command" for other tools.
        local function load_database()
            if not os.isfile(compdb) then
                raise("no " .. compdb .. ": run `xmake` once so xmake writes the compilation database")
            end
            local by_file = {}
            for _, entry in ipairs(json.loadfile(compdb)) do
                local args = entry.arguments
                if not args and entry.command then
                    args = {}
                    for word in entry.command:gmatch("%S+") do
                        table.insert(args, word)
                    end
                end
                if args then
                    by_file[entry.file] = { file = entry.file, directory = entry.directory, args = args }
                end
            end
            return by_file
        end

        -- Rewrite a compdb argv into a `-fsyntax-only -ast-dump` run: drop the
        -- compiler, -c, the output/dependency files, and the source (added last).
        local function to_ast_argv(entry, filter)
            local argv = {}
            local skip_next = false
            for i, arg in ipairs(entry.args) do
                if i > 1 then -- argv[1] is the compiler; we name it ourselves
                    if skip_next then
                        skip_next = false
                    elseif arg == "-o" or arg == "-MF" or arg == "-MT" or arg == "-MQ" then
                        skip_next = true
                    elseif arg == "-c" or arg == "-MD" or arg == "-MMD" or arg == "-MP" then
                        -- irrelevant for a syntax-only dump
                    elseif arg == entry.file or arg == "-o" .. entry.file then
                        -- the source goes last, explicitly
                    else
                        table.insert(argv, arg)
                    end
                end
            end
            table.insert(argv, "-Xclang")
            table.insert(argv, "-ast-dump")
            if filter and filter ~= "" then
                table.insert(argv, "-Xclang")
                table.insert(argv, "-ast-dump-filter=" .. filter)
            end
            table.insert(argv, "-fsyntax-only")
            table.insert(argv, entry.file)
            return argv
        end

        -- Split `--extra="-Xclang -ast-dump-decl-types"` into words.
        local function split_flags(s)
            local out = {}
            for word in (s or ""):gmatch("%S+") do
                table.insert(out, (word:gsub("^['\"]", ""):gsub("['\"]$", "")))
            end
            return out
        end

        local targets = option.get("targets")
        local filter = option.get("dumpfilter")
        local extra_flags = split_flags(option.get("extra"))

        local wanted = {}
        if targets then
            for _, t in ipairs(targets) do
                wanted[t] = true
            end
        end

        local by_file = load_database()
        local ran = 0
        for file, entry in pairs(by_file) do
            -- Targets are named after the source stem (src/<name>.cpp), so
            -- accept either the stem or the full relative path.
            local stem = path.basename(file):gsub("%.cpp$", ""):gsub("%.cc$", ""):gsub("%.cxx$", "")
            if not targets or wanted[stem] or wanted[file] then
                local argv = to_ast_argv(entry, filter)
                for _, flag in ipairs(extra_flags) do
                    table.insert(argv, flag)
                end
                print("==> %s", file)
                -- -w: the warnings the build legitimately emits (FORTIFY_SOURCE
                -- etc.) would otherwise land in the middle of the dump.
                table.insert(argv, 1, "-w")
                os.execv("clang++", argv, { curdir = entry.directory })
                ran = ran + 1
            end
        end

        if ran == 0 then
            raise("no matching source file in " .. compdb
                .. (targets and (" (asked for: " .. table.concat(targets, ", ") .. ")") or ""))
        end
    end)
    set_menu {
        usage = "xmake ast [options] [targets...]",
        description = "Dump the Clang AST of project sources using the build's real flags.",
        options = {
            { nil, "dumpfilter", "kv", nil, "Only dump declarations whose name matches (-ast-dump-filter)." },
            { nil, "extra", "kv", nil, "Extra Clang flags, e.g. --extra=\"-Xclang -ast-dump-decl-types\"." },
            { nil, "targets", "vs", nil, "Targets to dump (src/*.cpp file names). Default: all." },
        },
    }
