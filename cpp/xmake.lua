set_project("playground")
set_version("0.1.0")
set_xmakever("3.0.0")

add_rules("mode.debug", "mode.release")
set_defaultmode("debug")

-- C++26 everywhere; keep the compiler honest about it.
set_languages("c++26")
add_cxflags("-Wall", "-Wextra", "-Wpedantic", { force = true })

-- Use clang from the flake devShell (CXX=clang++); otherwise let xmake pick.
if os.getenv("CXX") and os.getenv("CXX"):find("clang") then
    set_toolchains("clang")
end

-- Regenerate build/compile_commands.json after every build so clice always
-- sees the current flags. `lsp = "clangd"` keeps `-isystem` unrewritten, which
-- is what clice expects.
add_rules("plugin.compile_commands.autoupdate", { outputdir = "build", lsp = "clangd" })

-- Custom tasks, e.g. `xmake ast` to dump the Clang AST of a target.
includes("scripts/*.lua")

-- ---------------------------------------------------------------------------
-- One executable per src/*.cpp, named after the file:
--
--     src/perfect_forwarding.cpp  ->  xmake run perfect_forwarding
--     src/move_semantics.cpp      ->  xmake run move_semantics
--
-- All of them build with plain `xmake`. Code shared between them is
-- header-only in include/, or a .cpp in lib/ (compiled into every experiment,
-- so it must not define main).
-- ---------------------------------------------------------------------------
local shared_sources = os.isdir("lib") and os.files("lib/**.cpp") or {}

for _, source in ipairs(os.files("src/*.cpp")) do
    local name = path.basename(source)

    target(name)
        set_kind("binary")
        add_files(source)
        if #shared_sources > 0 then
            add_files(shared_sources)
        end
        add_includedirs("include")
        set_rundir("$(projectdir)")
end

-- ---------------------------------------------------------------------------
-- Optional test target: everything under tests/ in one binary.
--     xmake test
-- ---------------------------------------------------------------------------
if os.isdir("tests") and #(os.files("tests/*.cpp")) > 0 then
    target("tests")
        set_kind("binary")
        set_default(false)
        add_files("tests/*.cpp")
        add_includedirs("include")
        add_tests("default")
end
