import { readFileSync } from "node:fs";
import { test } from "node:test";
import assert from "node:assert/strict";
import { mtld } from "../src/index.js";

test("MTLD shared examples", () => {
    const cases = JSON.parse(
        readFileSync(new URL("./mtld.json", import.meta.url)),
    );
    for (const item of cases) {
        const result = mtld(item.tokens);
        assert.equal(result.kind, item.kind);
        assert.equal(result.forwardCompleteFactors, item.fc);
        assert.equal(result.reverseCompleteFactors, item.rc);
        for (const [key, expected] of [
            ["forwardPartialFactor", "fp"],
            ["reversePartialFactor", "rp"],
            ["forwardValue", "fv"],
            ["reverseValue", "rv"],
            ["value", "value"],
        ]) {
            if (item[expected] === null) assert.equal(result[key], null);
            else assert.ok(Math.abs(result[key] - item[expected]) < 1e-12);
        }
    }
    assert.throws(() => mtld(["a", 2]), TypeError);
});
