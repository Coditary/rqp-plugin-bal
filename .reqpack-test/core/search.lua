return {
  name = "bal search package",
  request = {
    action = "search",
    system = "bal",
    prompt = "mysql",
  },
  fakeExec = {
    {
      match = "command -v 'bal' >/dev/null 2>&1",
      exitCode = 0,
      stdout = "",
      stderr = "",
      success = true,
    },
    {
      match = "'bal' 'search' 'mysql'",
      exitCode = 0,
      stdout = [[
Ballerina Central
=================

ballerinax/mysql:1.5.0 MySQL client package
]],
      stderr = "",
      success = true,
    },
  },
  expect = {
    success = true,
    events = { "searched" },
    resultCount = 1,
    resultName = "ballerinax/mysql",
    resultVersion = "1.5.0",
  }
}
