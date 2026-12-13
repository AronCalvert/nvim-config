return {
  {
    "rcasia/neotest-java",
    dependencies = {
      "nvim-neotest/neotest",
    },
  },
  {
    "nvim-neotest/neotest",
    opts = {
      adapters = {
        ["neotest-java"] = {
          junit_jar = nil, -- uses bundled jar by default
        },
      },
    },
  },
}
