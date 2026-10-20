// Run with: deno test supabase/functions/scan-label/
// Covers the pure module only: no network, no Supabase, no Anthropic.

import { assertEquals, assertStrictEquals } from "jsr:@std/assert@1";
import {
  cleanBool,
  MAX_BASE64_CHARS,
  normalizeScan,
  parseModelJson,
  toInt,
  unreadableScan,
  validateRequest,
} from "./normalize.ts";
import { promptFor } from "./prompts.ts";

const NOW = new Date("2026-06-01T00:00:00Z");

Deno.test("toInt coerces 13.0, '13' and rounds; rejects junk", () => {
  assertStrictEquals(toInt(13.0), 13);
  assertStrictEquals(toInt("13"), 13);
  assertStrictEquals(toInt(" 12.6 "), 13);
  assertStrictEquals(toInt("about 13"), null);
  assertStrictEquals(toInt(NaN), null);
  assertStrictEquals(toInt(null), null);
  assertStrictEquals(toInt({}), null);
});

Deno.test("system: numbers, clamps, strings and category", () => {
  const r = normalizeScan(
    {
      brand: "  Carrier ",
      modelNumber: "",
      serialNumber: "null",
      name: "Furnace",
      estimatedYear: "2015",
      category: "HVAC",
      estimatedLifespanYears: 200,
      estimatedReplacementCostUsd: -50,
      notes: "  80,000 BTU  ",
    },
    "system",
    NOW,
  );
  assertEquals(r.brand, "Carrier");
  assertEquals(r.modelNumber, null);
  assertEquals(r.serialNumber, null);
  assertEquals(r.estimatedYear, 2015);
  assertEquals(r.category, "hvac");
  assertEquals(r.estimatedLifespanYears, 60);
  assertEquals(r.estimatedReplacementCostUsd, 0);
  assertEquals(r.notes, "80,000 BTU");
  assertEquals(r.labelFound, true);
});

Deno.test("lifespan floors at 1 and 13.0 becomes 13", () => {
  assertEquals(
    normalizeScan({ estimatedLifespanYears: 0 }, "system", NOW)
      .estimatedLifespanYears,
    1,
  );
  assertEquals(
    normalizeScan({ estimatedLifespanYears: 13.0 }, "appliance", NOW)
      .estimatedLifespanYears,
    13,
  );
});

Deno.test("unknown category becomes other, per kind", () => {
  assertEquals(normalizeScan({ category: "kitchen" }, "system", NOW).category, "other");
  assertEquals(normalizeScan({ category: "kitchen" }, "appliance", NOW).category, "kitchen");
  assertEquals(normalizeScan({ category: "hvac" }, "appliance", NOW).category, "other");
  assertEquals(normalizeScan({}, "system", NOW).category, null);
});

Deno.test("estimatedYear outside a sane range is dropped", () => {
  assertEquals(normalizeScan({ estimatedYear: 1850 }, "system", NOW).estimatedYear, null);
  assertEquals(normalizeScan({ estimatedYear: 2090 }, "system", NOW).estimatedYear, null);
  assertEquals(normalizeScan({ estimatedYear: 2026 }, "system", NOW).estimatedYear, 2026);
});

Deno.test("manufactureDate keeps YYYY-MM / YYYY and converts MM/YYYY", () => {
  const d = (v: unknown) => normalizeScan({ manufactureDate: v }, "system", NOW).manufactureDate;
  assertEquals(d("2021-03"), "2021-03");
  assertEquals(d("2021"), "2021");
  assertEquals(d("3/2021"), "2021-03");
  assertEquals(d("2021-03-15"), "2021-03");
  assertEquals(d("2021-13"), null);
  assertEquals(d("March"), null);
});

Deno.test("confidence is constrained to three words and tied to read fields", () => {
  const r = normalizeScan(
    {
      brand: "LG",
      modelNumber: "X1",
      confidence: {
        brand: "HIGH",
        modelNumber: "sure",
        serialNumber: "low",
        manufactureDate: "medium",
      },
    },
    "appliance",
    NOW,
  );
  assertEquals(r.confidence, {
    brand: "high",
    modelNumber: null,
    serialNumber: null, // no serial was read
    manufactureDate: null, // no date was read
  });
  assertEquals(normalizeScan({}, "system", NOW).confidence, {
    brand: null,
    modelNumber: null,
    serialNumber: null,
    manufactureDate: null,
  });
});

Deno.test("specifications are string -> string only", () => {
  const r = normalizeScan(
    {
      specifications: {
        Voltage: " 240V ",
        Amps: 30,
        Blank: "  ",
        "": "x",
        Nested: { a: 1 },
        Flag: true,
        Nil: null,
      },
    },
    "system",
    NOW,
  );
  assertEquals(r.specifications, { Voltage: "240V", Amps: "30", Flag: "Yes" });
  assertEquals(normalizeScan({ specifications: "text" }, "system", NOW).specifications, {});
  assertEquals(normalizeScan({ specifications: [1, 2] }, "system", NOW).specifications, {});
});

Deno.test("specifications are capped", () => {
  const many: Record<string, string> = {};
  for (let i = 0; i < 50; i++) many[`k${i}`] = "v";
  const r = normalizeScan({ specifications: many }, "system", NOW);
  assertEquals(Object.keys(r.specifications ?? {}).length, 20);
});

Deno.test("system adds fuel/output/filter, not appliance fields", () => {
  const r = normalizeScan(
    { fuelType: " Natural gas ", outputLabel: "80,000 BTU", filterSize: "" },
    "system",
    NOW,
  ) as unknown as Record<string, unknown>;
  assertEquals(r.fuelType, "Natural gas");
  assertEquals(r.outputLabel, "80,000 BTU");
  assertEquals(r.filterSize, null);
  assertEquals("applianceType" in r, false);
});

Deno.test("appliance adds type/capacity/energyStar", () => {
  const r = normalizeScan(
    { applianceType: "Front-load", capacity: "4.5 cu ft", energyStar: "yes" },
    "appliance",
    NOW,
  ) as unknown as Record<string, unknown>;
  assertEquals(r.applianceType, "Front-load");
  assertEquals(r.capacity, "4.5 cu ft");
  assertEquals(r.energyStar, true);
  assertEquals("fuelType" in r, false);
});

Deno.test("cleanBool", () => {
  assertEquals(cleanBool(true), true);
  assertEquals(cleanBool("False"), false);
  assertEquals(cleanBool("yes"), true);
  assertEquals(cleanBool("maybe"), null);
  assertEquals(cleanBool(1), null);
  assertEquals(cleanBool(undefined), null);
});

Deno.test("labelFound: explicit value wins, otherwise inferred", () => {
  assertEquals(normalizeScan({ labelFound: false, brand: "X" }, "system", NOW).labelFound, false);
  assertEquals(normalizeScan({ labelFound: "true" }, "system", NOW).labelFound, true);
  assertEquals(normalizeScan({ brand: "X" }, "system", NOW).labelFound, true);
  assertEquals(normalizeScan({}, "system", NOW).labelFound, false);
});

Deno.test("non-object model output normalizes to an unreadable label", () => {
  assertEquals(normalizeScan("hello", "system", NOW).labelFound, false);
  assertEquals(normalizeScan(null, "appliance", NOW).labelFound, false);
  assertEquals(normalizeScan([1], "appliance", NOW).labelFound, false);
});

Deno.test("parseModelJson: fences, chatter, and garbage", () => {
  assertEquals(parseModelJson('```json\n{"a":1}\n```'), { a: 1 });
  assertEquals(parseModelJson('Here you go: {"a":1} done'), { a: 1 });
  assertEquals(parseModelJson("not json at all"), null);
  assertEquals(parseModelJson("[1,2]"), null);
  assertEquals(parseModelJson('{"a":'), null);
  assertEquals(parseModelJson(""), null);
});

Deno.test("unreadableScan: labelFound false and everything else null", () => {
  for (const kind of ["system", "appliance"] as const) {
    const r = unreadableScan(kind) as unknown as Record<string, unknown>;
    assertEquals(r.labelFound, false);
    for (const [k, v] of Object.entries(r)) {
      if (k !== "labelFound") assertEquals(v, null, k);
    }
  }
  assertEquals("fuelType" in unreadableScan("system"), true);
  assertEquals("capacity" in unreadableScan("appliance"), true);
});

Deno.test("validateRequest", () => {
  const ok = { imageBase64: "AAAA", mimeType: "image/jpeg" };
  const good = validateRequest(ok);
  assertEquals(good.ok && good.request.formType, "system");
  const app = validateRequest({ ...ok, formType: "appliance" });
  assertEquals(app.ok && app.request.formType, "appliance");

  const missing = validateRequest({ mimeType: "image/png" });
  assertEquals(!missing.ok && missing.status, 400);
  assertEquals(validateRequest(null).ok, false);

  const badMime = validateRequest({ ...ok, mimeType: "image/gif" });
  assertEquals(!badMime.ok && badMime.status, 400);

  const badForm = validateRequest({ ...ok, formType: "boat" });
  assertEquals(!badForm.ok && badForm.status, 400);

  const wrongType = validateRequest({ imageBase64: 12, mimeType: "image/png" });
  assertEquals(!wrongType.ok && wrongType.status, 400);

  const atLimit = validateRequest({
    ...ok,
    imageBase64: "A".repeat(MAX_BASE64_CHARS),
  });
  assertEquals(atLimit.ok, true);
  const big = validateRequest({
    ...ok,
    imageBase64: "A".repeat(MAX_BASE64_CHARS + 1),
  });
  assertEquals(!big.ok && big.status, 413);
});

Deno.test("prompts ask for the structured fields, per kind", () => {
  const sys = promptFor("system");
  for (const k of ["labelFound", "confidence", "fuelType", "outputLabel", "filterSize", "specifications"]) {
    assertEquals(sys.includes(`"${k}"`), true, k);
  }
  const app = promptFor("appliance");
  for (const k of ["labelFound", "confidence", "applianceType", "capacity", "energyStar", "specifications"]) {
    assertEquals(app.includes(`"${k}"`), true, k);
  }
  assertEquals(sys.includes('"applianceType"'), false);
  assertEquals(app.includes('"fuelType"'), false);
});
