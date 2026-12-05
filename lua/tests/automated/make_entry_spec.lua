local make_entry = require "telescope.make_entry"

local eq = function(a, b)
  assert.are.same(a, b)
end

describe("make_entry.gen_from_apropos", function()
  it("should parse standard linux apropos lines", function()
    local entry_maker = make_entry.gen_from_apropos { sections = { "ALL" } }
    local entry = entry_maker "popen (3)            - pipe stream to or from a process"

    assert.is_not_nil(entry)
    eq("popen", entry.value)
    eq("3", entry.section)
    eq("popen (3)", entry.keyword)
    eq("popen (3)", entry.ordinal)
    eq("pipe stream to or from a process", entry.description)
  end)

  it("should include comma-separated macOS aliases in ordinal", function()
    local entry_maker = make_entry.gen_from_apropos { sections = { "ALL" } }
    local entry = entry_maker "pclose(3), popen(3)      - process I/O"

    assert.is_not_nil(entry)
    eq("pclose", entry.value)
    eq("3", entry.section)
    eq("pclose(3), popen(3)", entry.keyword)
    eq("pclose(3), popen(3)", entry.ordinal)
    eq("process I/O", entry.description)
    assert.is_truthy(entry.ordinal:find("popen", 1, true))
  end)

  it("should include Void Linux comma-separated aliases in ordinal while keeping first cmd as value", function()
    local entry_maker = make_entry.gen_from_apropos { sections = { "ALL" } }
    local entry = entry_maker "alacritty, Alacritty (1) - A cross-platform, GPU-accelerated terminal emulator"

    assert.is_not_nil(entry)
    eq("alacritty", entry.value)
    eq("1", entry.section)
    eq("alacritty, Alacritty (1)", entry.keyword)
    eq("alacritty, Alacritty (1)", entry.ordinal)
    assert.is_truthy(entry.ordinal:find("Alacritty", 1, true))
  end)

  it("should filter by configured sections", function()
    local entry_maker = make_entry.gen_from_apropos { sections = { "1" } }
    eq(nil, entry_maker "pclose(3), popen(3)      - process I/O")

    local entry = entry_maker "ls (1)               - list directory contents"
    assert.is_not_nil(entry)
    eq("ls", entry.value)
    eq("1", entry.section)
  end)

  it("should return nil for non-matching lines", function()
    local entry_maker = make_entry.gen_from_apropos { sections = { "ALL" } }
    eq(nil, entry_maker "")
    eq(nil, entry_maker "apropos: nothing appropriate.")
  end)
end)
