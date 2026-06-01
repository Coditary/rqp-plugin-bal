return {
  name = "bal install local unsupported path",
  request = {
    action = "install",
    system = "bal",
    localPath = "/tmp/example.zip",
  },
  fakeExec = {
    {
      match = "command -v 'bal' >/dev/null 2>&1",
      exitCode = 0,
      stdout = "",
      stderr = "",
      success = true,
    },
  },
  expect = {
    success = false,
    events = { "failed", "unavailable" },
    eventPayloads = {
      failed = "installLocal only supports .bala archives",
      unavailable = "{path=/tmp/example.zip, reason=local-install-unsupported}",
    },
  }
}
