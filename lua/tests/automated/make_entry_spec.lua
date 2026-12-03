local make_entry = require "telescope.make_entry"
local sorters = require "telescope.sorters"

describe("gen_from_apropos", function()
  it("matches all names on a macOS man page", function()
    local entry = make_entry.gen_from_apropos { sections = { "3" } }("pclose(3), popen(3)      - process I/O")
    entry.index = 1
    local sorter = sorters.get_substr_matcher()

    assert.are.equal(1, sorter.scoring_function(sorter, "popen", entry.ordinal, entry))
    assert.are.equal("pclose", entry.value)
    assert.are.equal("3", entry.section)
  end)

  it("keeps Linux man pages searchable and filters sections", function()
    local line = "popen (3)            - pipe stream to or from a process"
    local entry = make_entry.gen_from_apropos { sections = { "ALL" } }(line)
    entry.index = 1
    local sorter = sorters.get_substr_matcher()

    assert.are.equal(1, sorter.scoring_function(sorter, "popen", entry.ordinal, entry))
    assert.are.equal("popen", entry.value)
    assert.are.equal("3", entry.section)
    assert.is_nil(make_entry.gen_from_apropos { sections = { "1" } }(line))
  end)
end)
