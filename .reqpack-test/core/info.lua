return {
  name = "bal info from cache",
  request = {
    action = "info",
    system = "bal",
    prompt = "ballerinax/mysql",
  },
  fixtureDirs = {
    "/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax/mysql/1.5.0/java21",
  },
  fixtureFiles = {
    {
      path = "/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax/mysql/1.5.0/java21/package.json",
      content = [[
{"organization":"ballerinax","name":"mysql","version":"1.5.0","licenses":["Apache-2.0"],"authors":["WSO2"],"sourceRepository":"https://github.com/ballerina-platform/module-ballerinax-mysql","keywords":["sql","mysql"],"description":"MySQL client"}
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
    { match = "cat '/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax/mysql/1.5.0/java21/package.json'", exitCode = 0, stdout = "{\"organization\":\"ballerinax\",\"name\":\"mysql\",\"version\":\"1.5.0\",\"licenses\":[\"Apache-2.0\"],\"authors\":[\"WSO2\"],\"sourceRepository\":\"https://github.com/ballerina-platform/module-ballerinax-mysql\",\"keywords\":[\"sql\",\"mysql\"],\"description\":\"MySQL client\"}\n", stderr = "", success = true },
  },
  expect = {
    success = true,
    events = { "informed" },
    resultCount = 1,
    resultName = "ballerinax/mysql",
    resultVersion = "1.5.0",
  }
}
