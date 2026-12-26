const assert = require("node:assert/strict");
const vm = require("node:vm");
const [script, left, right, id] = process.argv.slice(2);
const container = {};
let models;
const editor = {
    createDiffEditor(element) {
        assert.equal(element, container);
        return { setModel(pair) { models = pair; } };
    },
    createModel(text, language) {
        assert.equal(language, "julia");
        return text;
    },
};
vm.runInNewContext(script, {
    atob, TextDecoder, monaco: { editor },
    document: { getElementById: key => key === id ? container : null },
    require: Object.assign((_, callback) => callback(), { config() {} }),
});
assert.equal(models.original, left);
assert.equal(models.modified, right);
