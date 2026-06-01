return {
  name = "bal install exact package",
  request = {
    action = "install",
    system = "bal",
    packages = {
      { name = "ballerinax/mysql", version = "1.5.0" },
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
      match = "'bal' 'pull' 'ballerinax/mysql:1.5.0'",
      exitCode = 0,
      stdout = "Pulled ballerinax/mysql:1.5.0\n",
      stderr = "",
      success = true,
    },
  },
  expect = {
    success = true,
    events = { "installed", "success" },
  }
}
