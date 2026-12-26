const fs = require("fs"), path = require("path");
const read = f => fs.readFileSync(path.join(__dirname, "../payload/modules/windowrules", f), "utf8").replace(".pragma library", "");
exports.R = new Function(read("rules.js") + "; return { stripCount, suggestTitle, titleRegex, matches, findFor, workspaceRef, newId, draftFor, normalize, summary, luaString, buildLua };")();
exports.ENGINE = new Function(read("engine.js") + "; return SOURCE;")();
