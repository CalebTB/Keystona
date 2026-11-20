// Downloads seed photos from Openverse (CC0 / public domain / CC BY / CC BY-SA),
// resizes them with macOS `sips` and writes assets/images/CREDITS.md.
//
//   node supabase/seed/fetch_images.mjs          # fetch any slot not on disk
//   node supabase/seed/fetch_images.mjs --force  # refetch everything (discards the hand-picked set!)
//   node supabase/seed/fetch_images.mjs --redo=a,b  # refetch these slots
//
// The committed set was hand-picked and checked by eye (some from Wikimedia
// Commons), so normally leave it alone. Each slot is a search; the first result
// that is landscape-ish and large
// enough wins. Originals are 1280 px on the long side, thumbnails 400 px
// (`thumb_<slot>.jpg`), JPEG quality 72.

import { execFileSync } from "node:child_process";
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const out = join(here, "assets", "images");
const force = process.argv.includes("--force");
const redoArg = process.argv.find((a) => a.startsWith("--redo="));
const redo = new Set(redoArg ? redoArg.slice(7).split(",") : []);
mkdirSync(out, { recursive: true });

// slot -> [search query, words a result's title must match].
// Slot names are what the seed refers to.
export const SLOTS = {
  house_craftsman: ["craftsman bungalow house", /craftsman|bungalow/i],
  house_brick: ["brick colonial revival house", /brick|house/i],
  house_ranch: ["ranch style house", /ranch/i],
  house_colonial: ["colonial house", /house|home/i],
  house_modern: ["modern house sarasota", /house|studio|residence/i],
  house_cottage: ["cottage house", /cottage|house/i],
  house_victorian: ["queen anne style house", /queen anne|victorian/i],
  house_townhouse: ["townhouses alexandria virginia", /townhouse|row ?house/i],
  house_farmhouse: ["farmhouse porch", /farmhouse/i],
  house_bungalow: ["american craftsman bungalow", /bungalow/i],
  furnace: ["new furnace basement", /furnace/i],
  water_heater: ["gas water heater tank", /water heater/i],
  ac_condenser: ["air conditioner condenser unit outside", /condens|air condition|a\/c|hvac/i],
  electrical_panel: ["circuit breaker panel open", /breaker|panel/i],
  roof: ["asphalt shingles", /shingle/i],
  sump_pump: ["sump pump", /sump/i],
  water_softener: ["water softener tank", /softener/i],
  garage_door: ["carriage garage door house", /garage door/i],
  refrigerator: ["refrigerator", /refrigerator|fridge/i],
  dishwasher: ["dishwasher", /dishwasher/i],
  washer: ["washing machine", /washing machine|washer/i],
  dryer: ["clothes dryer laundry", /dryer/i],
  range: ["kitchen range stove", /range|stove/i],
  microwave: ["over the range microwave", /microwave/i],
  lawn_mower: ["lawn mower grass", /mower/i],
  label_plate: ["condensing unit spec tag", /tag|label|plate/i],
  label_nameplate: ["appliance nameplate type serial", /nameplate|type plate|typenschild|rating/i],
  kitchen_before: ["old kitchen", /kitchen/i],
  kitchen_after: ["modern kitchen", /kitchen/i],
  kitchen_progress: ["kitchen remodel progress cabinets", /kitchen|progress|remodel/i],
  bath_before: ["old bathroom tub tiles", /bathroom/i],
  bath_after: ["modern bathroom shower vanity", /bathroom/i],
  deck_before: ["backyard lawn", /yard|lawn|garden/i],
  deck_after: ["new wood deck railing", /deck/i],
  paint_progress: ["painting room wall roller", /paint/i],
  roof_progress: ["roofers reroofing house", /roof/i],
  water_valve: ["main water shut off valve", /valve|shut ?off/i],
  gas_meter: ["residential gas meter regulator", /gas meter/i],
  breaker_main: ["circuit breaker panel interior", /breaker/i],
  air_filter: ["furnace air filters", /filter/i],
  gutter: ["rain gutter roof edge", /gutter/i],
  smoke_detector: ["smoke alarm", /smoke (alarm|detector)/i],
};

const OK_LICENSES = new Set(["cc0", "pdm", "by", "by-sa"]);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function search(query, must) {
  const url = new URL("https://api.openverse.org/v1/images/");
  url.searchParams.set("q", query);
  url.searchParams.set("license", "cc0,pdm,by,by-sa");
  url.searchParams.set("page_size", "20");
  url.searchParams.set("mature", "false");
  let res;
  for (let attempt = 0; attempt < 5; attempt++) {
    res = await fetch(url, { headers: { "User-Agent": "seed-script/1.0" } });
    if (res.status !== 403 && res.status !== 429) break;
    await sleep(20000 * (attempt + 1)); // rate limited: back off
  }
  if (!res.ok) throw new Error(`search ${res.status} for "${query}"`);
  const { results } = await res.json();
  const text = (r) => r.title ?? "";
  return results.filter((r) => must.test(text(r)) &&
    OK_LICENSES.has(r.license) && (r.width ?? 0) >= 900 &&
    (r.width ?? 0) >= (r.height ?? 0) * 0.75 &&
    /\.(jpe?g)(\?|$)/i.test(r.url)
  );
}

function resize(src, dest, max) {
  execFileSync("sips", ["-s", "format", "jpeg", "-s", "formatOptions", "72", "-Z", String(max), src, "--out", dest], {
    stdio: "ignore",
  });
}

const creditsPath = join(out, "credits.json");
const credits = existsSync(creditsPath) ? JSON.parse(readFileSync(creditsPath, "utf8")) : {};

for (const [slot, [query, must]] of Object.entries(SLOTS)) {
  const dest = join(out, `${slot}.jpg`);
  if (!force && !redo.has(slot) && existsSync(dest)) continue;
  let done = false;
  for (const r of await search(query, must)) {
    try {
      const res = await fetch(r.url, { headers: { "User-Agent": "seed-script/1.0" } });
      if (!res.ok) continue;
      const raw = join(out, `.${slot}.raw`);
      writeFileSync(raw, Buffer.from(await res.arrayBuffer()));
      resize(raw, dest, 1280);
      resize(raw, join(out, `thumb_${slot}.jpg`), 400);
      execFileSync("rm", ["-f", raw]);
      credits[slot] = {
        title: r.title, creator: r.creator ?? "Unknown", license: r.license,
        license_url: r.license_url, source: r.foreign_landing_url ?? r.url,
      };
      console.log(`ok   ${slot}  (${r.license}) ${r.title}`);
      done = true;
      break;
    } catch {
      // try the next result
    }
  }
  if (!done) console.log(`MISS ${slot}  "${query}"`);
  await sleep(3500); // stay under the anonymous rate limit
}

writeFileSync(creditsPath, JSON.stringify(credits, null, 2));
const lines = Object.entries(credits).sort().map(([slot, c]) =>
  `| ${slot} | ${c.title.replace(/\|/g, "/")} | ${c.creator.replace(/\|/g, "/")} | ${c.license.toUpperCase()} | ${c.source} |`
);
writeFileSync(join(out, "CREDITS.md"), [
  "# Seed photo credits",
  "",
  "Test data only. All images are CC0, public domain, CC BY or CC BY-SA, found through Openverse",
  "(https://openverse.org) or Wikimedia Commons (https://commons.wikimedia.org) and resized.",
  "CC BY and CC BY-SA images are credited below; the resized copies keep their original licence.",
  "",
  "| Slot | Title | Creator | Licence | Source |",
  "|---|---|---|---|---|",
  ...lines,
  "",
].join("\n"));
console.log(`\n${Object.keys(credits).length} / ${Object.keys(SLOTS).length} slots have images.`);
