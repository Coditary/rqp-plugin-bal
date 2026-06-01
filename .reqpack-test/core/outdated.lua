return {
  name = "bal outdated central cached package",
  fixtureDirs = {
    "/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax/mysql/1.5.0/java21",
  },
  fixtureFiles = {
    {
      path = "/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax/mysql/1.5.0/java21/package.json",
      content = [[
{"organization":"ballerinax","name":"mysql","version":"1.5.0"}
]],
    },
  },
  request = {
    action = "outdated",
    system = "bal",
  },
  fakeExec = {
    { match = "command -v 'bal' >/dev/null 2>&1", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "ls -1A '/home/test/.ballerina/repositories'", exitCode = 0, stdout = "central.ballerina.io\n", stderr = "", success = true },
    { match = "test -e '/home/test/.ballerina/repositories/central.ballerina.io/bala'", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "ls -1A '/home/test/.ballerina/repositories/central.ballerina.io/bala'", exitCode = 0, stdout = "ballerinax\n", stderr = "", success = true },
    { match = "ls -1A '/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax'", exitCode = 0, stdout = "mysql\n", stderr = "", success = true },
    { match = "ls -1A '/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax/mysql'", exitCode = 0, stdout = "1.5.0\n", stderr = "", success = true },
    { match = "ls -1A '/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax/mysql/1.5.0'", exitCode = 0, stdout = "java21\n", stderr = "", success = true },
    { match = "cat '/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax/mysql/1.5.0/java21/package.json'", exitCode = 0, stdout = "{\"organization\":\"ballerinax\",\"name\":\"mysql\",\"version\":\"1.5.0\"}\n", stderr = "", success = true },
    { match = "'bal' 'search' 'ballerinax/mysql'", exitCode = 0, stdout = "ballerinax/mysql:1.6.0 MySQL client package\n", stderr = "", success = true },
  },
  expect = {
    success = true,
    events = { "outdated" },
    resultCount = 1,
    resultName = "ballerinax/mysql",
    resultVersion = "1.5.0",
  }
}
