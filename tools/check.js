// Runnable checks for the plain-JS logic: node tools/check.js
const fs = require("fs"), assert = require("assert");
eval(fs.readFileSync(__dirname + "/../package/contents/ui/code/power.js", "utf8").replace(".pragma library", ""));

assert.deepStrictEqual(format(order("lock-screen,shutdown")),
    ["lock-screen", "shutdown", "-logout", "-switch-user", "-suspend", "-hibernate", "-reboot"]);
// menu order kept, duplicates and unknown ids dropped
assert.deepStrictEqual(format(order("-reboot,shutdown,bogus,shutdown")),
    ["-reboot", "shutdown", "-lock-screen", "-logout", "-switch-user", "-suspend", "-hibernate"]);
assert.strictEqual(order("").filter(o => o.button).length, 0);
console.log("checks ok");
