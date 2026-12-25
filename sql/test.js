// Creates the sample database in memory and runs each query in queries.sql.
// Needs Node.js 22.5 or newer (node:sqlite module). Usage: node sql/test.js
const { DatabaseSync } = require("node:sqlite");
const fs = require("node:fs");
const path = require("node:path");

const read = (name) => fs.readFileSync(path.join(__dirname, name), "utf8");

const db = new DatabaseSync(":memory:");
db.exec(read("schema.sql"));

const withoutComments = read("queries.sql").replace(/^\s*--.*$/gm, "");
const queries = withoutComments.split(";").map((s) => s.trim()).filter(Boolean);

queries.forEach((sql, i) => {
  const rows = db.prepare(sql).all();
  console.log(`\nQuery ${i + 1}: ${rows.length} row(s)`);
  console.table(rows);
});
