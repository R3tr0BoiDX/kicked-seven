// SPDX-FileCopyrightText: 2026 Kicked Seven contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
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

eval(fs.readFileSync(__dirname + "/../package/contents/ui/code/websearch.js", "utf8").replace(".pragma library", ""));
assert.strictEqual(url("", "a b&c"), "https://duckduckgo.com/?q=a%20b%26c");
assert.strictEqual(url("https://www.google.com/search?q=\\\\{@}&ie=UTF-8\n", "kde"), "https://www.google.com/search?q=kde&ie=UTF-8");
assert.strictEqual(url("https://x.org/?s=\\{0}", "ä"), "https://x.org/?s=%C3%A4");
console.log("websearch ok");
