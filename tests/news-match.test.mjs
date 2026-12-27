// Run with: npm test
import assert from "node:assert/strict";
import { test } from "node:test";

import { matchNews } from "../lib/news-match.js";

const gujarat = { slug: "gvf", name: "Gujarat Victory Forgings Limited" };
const story = (title, summary = "", ipoSlug = null) => ({ title, summary, ipoSlug });

test("a place named in passing does not file a story under a company", () => {
  const jakson = story("Jakson Powergen files papers", "Plants in Gujarat support production.");
  assert.deepEqual(matchNews([jakson], gujarat), []);
  assert.deepEqual(matchNews([story("Gujarat IPOs hit a record")], gujarat), []);
  assert.equal(matchNews([story("Gujarat Victory Forgings IPO opens")], gujarat).length, 1);
});

test("a long lead word alone counts in the headline only", () => {
  const ipo = { slug: "x", name: "Sitaram Denims India Limited" };
  assert.equal(matchNews([story("Sitaram files papers")], ipo).length, 1);
  assert.equal(matchNews([story("Zeta files papers", "Rival Sitaram fell.")], ipo).length, 0);
  assert.equal(matchNews([story("SME issue opens", "Sitaram Denims opens today.")], ipo).length, 1);
});

test("the writer's own link wins over the name", () => {
  assert.equal(matchNews([story("Day two demand", "", "gvf")], gujarat).length, 1);
  assert.equal(matchNews([story("Gujarat Victory Forgings", "", "other")], gujarat).length, 0);
});
