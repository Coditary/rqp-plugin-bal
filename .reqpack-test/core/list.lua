return {
  name = "bal list cached packages",
  request = {
    action = "list",
    system = "bal",
  },
  fixtureDirs = {
    "/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax/mysql/1.5.0/java21",
    "/home/test/.ballerina/repositories/local/bala/acme/demo/0.1.0/any",
  },
  fixtureFiles = {
    {
      path = "/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax/mysql/1.5.0/java21/package.json",
      content = [[
{"organization":"ballerinax","name":"mysql","version":"1.5.0","licenses":["Apache-2.0"],"authors":["WSO2"],"sourceRepository":"https://github.com/ballerina-platform/module-ballerinax-mysql","keywords":["sql","mysql"],"ballerinaVersion":"2201.10.0"}
]],
    },
    {
      path = "/home/test/.ballerina/repositories/local/bala/acme/demo/0.1.0/any/package.json",
      content = [[
{"organization":"acme","name":"demo","version":"0.1.0","licenses":["MIT"],"authors":["Acme"],"repository":"https://example.com/demo"}
]],
    },
  },
  fakeExec = {
    { match = "ls -1A '/home/test/.ballerina/repositories'", exitCode = 0, stdout = "central.ballerina.io\nlocal\n", stderr = "", success = true },
    { match = "test -e '/home/test/.ballerina/repositories/central.ballerina.io/bala'", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "ls -1A '/home/test/.ballerina/repositories/central.ballerina.io/bala'", exitCode = 0, stdout = "ballerinax\n", stderr = "", success = true },
    { match = "ls -1A '/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax'", exitCode = 0, stdout = "mysql\n", stderr = "", success = true },
    { match = "ls -1A '/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax/mysql'", exitCode = 0, stdout = "1.5.0\n", stderr = "", success = true },
    { match = "ls -1A '/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax/mysql/1.5.0'", exitCode = 0, stdout = "java21\n", stderr = "", success = true },
    { match = "cat '/home/test/.ballerina/repositories/central.ballerina.io/bala/ballerinax/mysql/1.5.0/java21/package.json'", exitCode = 0, stdout = "{\"organization\":\"ballerinax\",\"name\":\"mysql\",\"version\":\"1.5.0\",\"licenses\":[\"Apache-2.0\"],\"authors\":[\"WSO2\"],\"sourceRepository\":\"https://github.com/ballerina-platform/module-ballerinax-mysql\",\"keywords\":[\"sql\",\"mysql\"],\"ballerinaVersion\":\"2201.10.0\"}\n", stderr = "", success = true },
    { match = "test -e '/home/test/.ballerina/repositories/local/bala'", exitCode = 0, stdout = "", stderr = "", success = true },
    { match = "ls -1A '/home/test/.ballerina/repositories/local/bala'", exitCode = 0, stdout = "acme\n", stderr = "", success = true },
    { match = "ls -1A '/home/test/.ballerina/repositories/local/bala/acme'", exitCode = 0, stdout = "demo\n", stderr = "", success = true },
    { match = "ls -1A '/home/test/.ballerina/repositories/local/bala/acme/demo'", exitCode = 0, stdout = "0.1.0\n", stderr = "", success = true },
    { match = "ls -1A '/home/test/.ballerina/repositories/local/bala/acme/demo/0.1.0'", exitCode = 0, stdout = "any\n", stderr = "", success = true },
    { match = "cat '/home/test/.ballerina/repositories/local/bala/acme/demo/0.1.0/any/package.json'", exitCode = 0, stdout = "{\"organization\":\"acme\",\"name\":\"demo\",\"version\":\"0.1.0\",\"licenses\":[\"MIT\"],\"authors\":[\"Acme\"],\"repository\":\"https://example.com/demo\"}\n", stderr = "", success = true },
  },
  expect = {
    success = true,
    events = { "listed" },
    resultCount = 2,
    resultName = "acme/demo",
  }
}
