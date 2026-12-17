// usage: node syntax.js file.lua  -> exit 0 if parses (Lua 5.1)
const fs = require('fs');
const p = require('/home/claude/tools/node_modules/luaparse');
try { p.parse(fs.readFileSync(process.argv[2], 'utf8'), { luaVersion: '5.1' }); console.log('SYNTAX OK'); }
catch (e) { console.log('SYNTAX ERROR: ' + e.message); process.exit(1); }
