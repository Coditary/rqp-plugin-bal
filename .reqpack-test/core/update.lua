return {
  name = "bal update package via pull",
  request = {
    action = "update",
    system = "bal",
    packages = {
      { name = "ballerinax/mysql" },
    },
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
      match = "'bal' 'pull' 'ballerinax/mysql'",
      exitCode = 0,
      stdout = "Pulled latest\n",
      stderr = "",
      success = true,
    },
  },
  expect = {
    success = true,
    events = { "updated", "success" },
  }
}
