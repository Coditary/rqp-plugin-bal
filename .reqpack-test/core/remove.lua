return {
  name = "bal remove cached package version",
  request = {
    action = "remove",
    system = "bal",
    packages = {
      { name = "ballerinax/mysql", version = "1.5.0" },
    },
  },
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
  fakeExec = {
    { match = "ls -1A '/home/test/.ballerina/repositories'", exitCode = 0, stdout = "central.ballerina.io\n", stderr = "", success = true },
    { match = "test -e '/home/test/.ballerina/repositories/central.ballerina.io/bala'", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "ls -1A '/home/test/.ballerina/repositories/central.ballerina.io/bala'", exitCode = 0, stdout = "ballerinax\n", stderr = "", success = true },
    { match = "ls -1A '/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax'", exitCode = 0, stdout = "mysql\n", stderr = "", success = true },
    { match = "ls -1A '/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax/mysql'", exitCode = 0, stdout = "1.5.0\n", stderr = "", success = true },
    { match = "ls -1A '/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax/mysql/1.5.0'", exitCode = 0, stdout = "java21\n", stderr = "", success = true },
    { match = "cat '/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax/mysql/1.5.0/java21/package.json'", exitCode = 0, stdout = "{\"organization\":\"ballerinax\",\"name\":\"mysql\",\"version\":\"1.5.0\"}\n", stderr = "", success = true },
    { match = "rm -rf '/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax/mysql/1.5.0/java21'", exitCode = 0, stdout = "", stderr = "", success = true },
  },
  expect = {
    success = true,
    events = { "deleted", "success" },
  }
}
