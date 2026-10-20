// Prompts for scan-label. Pure strings, no imports.

import type { FormType } from "./normalize.ts";

const COMMON_RULES = `Rules for the label facts (everything except the lifespan and cost estimates):
- Only report what is actually readable on the label. Use null for anything you cannot read. Never invent a value that is not on the label.
- Copy model and serial numbers exactly. Be precise.
- "labelFound" is false when the image shows no readable label or rating plate (then every label fact is null).
- "confidence" says how sure you are of each value you read: "high" (clearly legible), "medium" (some characters uncertain), "low" (blurry, glare, or partly hidden; the person should double-check). Use null for a field you did not read.`;

const SYSTEM_PROMPT =
  `You are reading a home system label. Extract what you can see AND use your knowledge of the brand/model to estimate lifespan and replacement cost. Return ONLY a valid JSON object — no explanation, no markdown, just the JSON.

{
  "labelFound": true or false,
  "brand": "manufacturer or brand name",
  "modelNumber": "model number (look for MOD, MODEL, M/N)",
  "serialNumber": "serial number (look for SER, SERIAL, S/N)",
  "name": "product type (e.g. 'Central Air Conditioner', 'Water Heater', 'Electrical Panel')",
  "manufactureDate": "YYYY-MM or YYYY from label (look for MFG DATE, DATE, DOM), or null",
  "estimatedYear": manufacture year as integer or null,
  "confidence": { "brand": "high|medium|low|null", "modelNumber": "high|medium|low|null", "serialNumber": "high|medium|low|null", "manufactureDate": "high|medium|low|null" },
  "fuelType": "fuel as printed or clearly implied by the label, e.g. 'Natural gas', 'Electric', 'Propane', 'Oil', or null",
  "outputLabel": "heating or cooling output as printed, e.g. '80,000 BTU' or '3.5 tons', or null",
  "filterSize": "air filter size if printed, e.g. '16x25x1', or null",
  "specifications": { "Label": "Value" } — other facts printed on the label as short string pairs (e.g. "Voltage": "240V", "Amperage": "30A", "Tank capacity": "50 gal", "SEER": "16"); an empty object if none,
  "category": "one of exactly: hvac, plumbing, electrical, roofing, foundation, siding, windows_doors, insulation, garage, other",
  "estimatedLifespanYears": typical lifespan in years as integer (e.g. AC=15, furnace=20, water_heater=12, panel=35, roof=25),
  "estimatedReplacementCostUsd": rough mid-range replacement cost in USD as integer (e.g. AC=5000, water_heater=1200, panel=3000),
  "notes": "key specs from the label: BTU/tonnage, SEER rating, voltage, amperage, fuel type, tank capacity, etc. — one concise sentence, or null if nothing notable"
}

Categories: hvac=heating/cooling/ventilation; plumbing=water heaters/pumps; electrical=panels/generators; roofing=roof/gutters; garage=doors/openers.
${COMMON_RULES}`;

const APPLIANCE_PROMPT =
  `You are reading a home appliance label. Extract what you can see AND use your knowledge of the brand/model to estimate lifespan and replacement cost. Return ONLY a valid JSON object — no explanation, no markdown, just the JSON.

{
  "labelFound": true or false,
  "brand": "manufacturer or brand name",
  "modelNumber": "model number (look for MOD, MODEL, M/N)",
  "serialNumber": "serial number (look for SER, SERIAL, S/N)",
  "name": "product type (e.g. 'Refrigerator', 'Washing Machine', 'Dishwasher')",
  "manufactureDate": "YYYY-MM or YYYY from label (look for MFG DATE, DATE, DOM), or null",
  "estimatedYear": manufacture year as integer or null,
  "confidence": { "brand": "high|medium|low|null", "modelNumber": "high|medium|low|null", "serialNumber": "high|medium|low|null", "manufactureDate": "high|medium|low|null" },
  "applianceType": "configuration if printed or clearly shown, e.g. 'Front-load', 'Top-load', 'Stackable', 'French door', or null",
  "capacity": "capacity as printed with its unit, e.g. '4.5 cu ft', or null",
  "energyStar": true if the label shows an Energy Star mark, false if it clearly does not, null if you cannot tell,
  "specifications": { "Label": "Value" } — other facts printed on the label as short string pairs (e.g. "Spin speed": "1300 RPM", "Hookup": "Electric", "Voltage": "120V"); an empty object if none,
  "category": "one of exactly: kitchen, laundry, climate, cleaning, outdoor, bathroom, other",
  "estimatedLifespanYears": typical lifespan in years as integer (e.g. fridge=13, washer=11, dishwasher=10, dryer=13),
  "estimatedReplacementCostUsd": rough mid-range replacement cost in USD as integer (e.g. fridge=1200, washer=800, dishwasher=700),
  "notes": "key specs as clean lines in format 'Label: Value', one per line, e.g. 'Capacity: 25.6 cu ft\\nVoltage: 115V\\nEnergy Star: Yes\\nRefrigerant: R-600a' — only include what is actually on the label, or null if nothing notable"
}

Categories: kitchen=fridge/freezer/dishwasher/oven/microwave; laundry=washer/dryer; climate=AC/heater/air purifier; cleaning=vacuum; outdoor=mower/generator; bathroom=personal care appliances.
${COMMON_RULES}`;

export function promptFor(formType: FormType): string {
  return formType === "appliance" ? APPLIANCE_PROMPT : SYSTEM_PROMPT;
}
