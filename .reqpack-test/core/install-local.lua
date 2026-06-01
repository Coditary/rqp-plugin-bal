return {
  name = "bal install local bala archive",
  request = {
    action = "install",
    system = "bal",
    localPath = "/tmp/example-0.1.0.bala",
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
      match = "'bal' 'push' '--repository' 'local' '/tmp/example-0.1.0.bala'",
      exitCode = 0,
      stdout = "Successfully pushed\n",
      stderr = "",
      success = true,
    },
  },
  expect = {
    success = true,
    events = { "installed", "success" },
  }
}
