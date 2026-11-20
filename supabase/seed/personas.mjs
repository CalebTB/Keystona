// The test accounts. Each persona is one way of using the app; together they
// reach every state the QA checklist covers. Offsets are in days from the day
// the seed runs (negative = past), so dates stay "close" on every reseed.

import { at } from "./lib/core.mjs";

export const DOMAIN = "test.keystona.app";

// ------------------------------------------------------------------ catalog
const SYS = {
  furnace: { key: "furnace", category: "hvac", system_type: "furnace", name: "Furnace", brand: "Carrier", model: "59SC5A060S17", serial_number: "2318A41205", installer: "Northside Heating & Air", location: "Basement utility room", expected_lifespan_min: 15, expected_lifespan_max: 20, estimated_replacement_cost: 5200, purchase_price: 4300, photos: ["furnace", "label_plate"] },
  ac: { key: "ac", category: "hvac", system_type: "central_ac", name: "Central air conditioner", brand: "Trane", model: "4TTR6036J1000A", serial_number: "21134XK5F", location: "Side yard", expected_lifespan_min: 12, expected_lifespan_max: 17, estimated_replacement_cost: 6800, photos: ["ac_condenser"] },
  waterHeater: { key: "waterHeater", category: "plumbing", system_type: "water_heater", name: "Water heater", brand: "Rheem", model: "XG50T06EC36U1", serial_number: "Q092312345", location: "Garage", expected_lifespan_min: 8, expected_lifespan_max: 12, estimated_replacement_cost: 1800, photos: ["water_heater", "label_nameplate"] },
  panel: { key: "panel", category: "electrical", system_type: "electrical_panel", name: "Electrical panel", brand: "Square D", model: "QO142L200PG", serial_number: "SD7781200", location: "Garage, north wall", expected_lifespan_min: 30, expected_lifespan_max: 40, estimated_replacement_cost: 2500, photos: ["electrical_panel"] },
  roof: { key: "roof", category: "roofing", system_type: "roof", name: "Roof", brand: "GAF Timberline HDZ", location: "Whole house", expected_lifespan_min: 20, expected_lifespan_max: 30, estimated_replacement_cost: 14500, photos: ["roof"] },
  sump: { key: "sump", category: "plumbing", system_type: "sump_pump", name: "Sump pump", brand: "Zoeller", model: "M53", serial_number: "ZM53-88213", location: "Basement", expected_lifespan_min: 7, expected_lifespan_max: 10, estimated_replacement_cost: 650, photos: ["sump_pump"] },
  softener: { key: "softener", category: "plumbing", system_type: "water_softener", name: "Water softener", brand: "Culligan", model: "HE 1.5", location: "Basement", expected_lifespan_min: 10, expected_lifespan_max: 15, estimated_replacement_cost: 1900, photos: ["water_softener"] },
  garage: { key: "garage", category: "garage", system_type: "garage_door", name: "Garage door opener", brand: "LiftMaster", model: "87504-267", serial_number: "LM5521983", location: "Garage", expected_lifespan_min: 10, expected_lifespan_max: 15, estimated_replacement_cost: 550, photos: ["garage_door"] },
};
const APP = {
  fridge: { key: "fridge", category: "kitchen", appliance_type: "refrigerator", name: "Refrigerator", brand: "LG", model: "LRFVS3006S", serial_number: "105KRWB2F123", retailer: "Home Depot", location: "Kitchen", purchase_price: 2299, expected_lifespan_min: 10, expected_lifespan_max: 14, estimated_replacement_cost: 2400, photos: ["refrigerator", "label_plate"] },
  dishwasher: { key: "dishwasher", category: "kitchen", appliance_type: "dishwasher", name: "Dishwasher", brand: "Bosch", model: "SHPM88Z75N", serial_number: "FD9903012345", retailer: "Best Buy", location: "Kitchen", purchase_price: 1149, expected_lifespan_min: 9, expected_lifespan_max: 12, estimated_replacement_cost: 1100, photos: ["dishwasher"] },
  washer: { key: "washer", category: "laundry", appliance_type: "washer", name: "Washing machine", brand: "Whirlpool", model: "WTW8127LC", serial_number: "C93412345", retailer: "Lowe's", location: "Laundry room", purchase_price: 899, expected_lifespan_min: 10, expected_lifespan_max: 13, estimated_replacement_cost: 950, photos: ["washer"] },
  dryer: { key: "dryer", category: "laundry", appliance_type: "dryer", name: "Dryer", brand: "Whirlpool", model: "WED8127LC", serial_number: "C93488812", retailer: "Lowe's", location: "Laundry room", purchase_price: 849, expected_lifespan_min: 10, expected_lifespan_max: 13, estimated_replacement_cost: 900, photos: ["dryer"] },
  range: { key: "range", category: "kitchen", appliance_type: "range", name: "Gas range", brand: "GE Profile", model: "PGB935YPFS", serial_number: "GE44120931", retailer: "Costco", location: "Kitchen", purchase_price: 1899, expected_lifespan_min: 13, expected_lifespan_max: 15, estimated_replacement_cost: 1900, photos: ["range"] },
  microwave: { key: "microwave", category: "kitchen", appliance_type: "microwave", name: "Microwave", brand: "Panasonic", model: "NN-SN966S", location: "Kitchen", purchase_price: 219, expected_lifespan_min: 7, expected_lifespan_max: 10, estimated_replacement_cost: 250, photos: ["microwave"] },
  mower: { key: "mower", category: "outdoor", appliance_type: "mower", name: "Lawn mower", brand: "Honda", model: "HRN216VKA", location: "Shed", purchase_price: 499, expected_lifespan_min: 8, expected_lifespan_max: 10, estimated_replacement_cost: 520, photos: ["lawn_mower"] },
};
const sys = (k, o = {}) => ({ ...SYS[k], ...o });
const app = (k, o = {}) => ({ ...APP[k], ...o });

const CONTACTS = [
  { key: "plumber", name: "Dana Ortiz", company_name: "Ortiz Plumbing", category: "plumber", phone_primary: "(512) 555-0142", email: "dana@ortizplumbing.example", is_24x7: true, is_favorite: true },
  { key: "electrician", name: "Sam Patel", company_name: "Bright Line Electric", category: "electrician", phone_primary: "(512) 555-0177", is_favorite: true },
  { key: "hvac", name: "Northside Heating & Air", company_name: "Northside Heating & Air", category: "hvac_tech", phone_primary: "(512) 555-0109", available_hours: "Mon-Sat 7am-6pm", is_favorite: true },
  { key: "gc", name: "Rachel Kim", company_name: "Kim Builders", category: "general_contractor", phone_primary: "(512) 555-0161", email: "rachel@kimbuilders.example" },
  { key: "roofer", name: "Lone Star Roofing", company_name: "Lone Star Roofing", category: "roofer", phone_primary: "(512) 555-0188" },
  { key: "agent", name: "Mike Chen", company_name: "State Farm", category: "insurance_agent", phone_primary: "(512) 555-0133", email: "mike.chen@insurance.example" },
  { key: "neighbor", name: "Pat (next door)", category: "neighbor", phone_primary: "(512) 555-0120", notes: "Has a spare key" },
];

const SHUTOFFS = (complete = true) => [
  { utility_type: "water", location_description: "Basement, front wall behind the water heater", valve_type: "Ball valve (lever)", turn_direction: "Quarter turn clockwise", is_complete: complete, steps: ["Find the lever valve on the main line.", "Turn it a quarter turn so it crosses the pipe.", "Open a faucet to confirm the water stops."], tools_required: [], photos: ["water_valve"] },
  { utility_type: "gas", location_description: "Outside, east side by the meter", valve_type: "Meter valve", turn_direction: "Quarter turn (needs a wrench)", gas_company_phone: "(800) 555-0199", company_name: "Texas Gas Service", is_complete: complete, steps: ["Use a 12-inch adjustable wrench.", "Turn the valve a quarter turn so the tang crosses the pipe.", "Call the gas company before turning it back on."], tools_required: ["Adjustable wrench"], photos: ["gas_meter"] },
  { utility_type: "electrical", location_description: "Garage, north wall", main_breaker_location: "Top of the panel", main_breaker_amperage: 200, is_complete: complete, circuit_directory: [{ number: "1", label: "Kitchen outlets" }, { number: "2", label: "Refrigerator" }, { number: "3", label: "Furnace" }, { number: "4", label: "Laundry" }], steps: ["Open the panel door.", "Flip the main breaker at the top to OFF."], tools_required: ["Flashlight"], photos: ["breaker_main"] },
];

const HOMEOWNERS = (o = {}) => ({ policy_type: "homeowners", carrier: "State Farm", policy_number: "HO-4471-2219-08", coverage_amount: 425000, deductible: 2500, premium_annual: 2140, premium_frequency: "yearly", agent_name: "Mike Chen", agent_phone: "(512) 555-0133", claims_phone: "(800) 555-0100", renewal_reminder_days: 30, expiresIn: 210, effectiveDaysAgo: 155, ...o });

const TASKS_BASE = [
  { name: "Replace HVAC filter", category: "hvac", recurrence: "monthly", priority: "medium", link: "furnace", dueIn: 12, estimated_minutes: 10, completions: [{ daysAgo: 18, photos: [["air_filter", "after"]] }, { daysAgo: 49 }, { daysAgo: 80, late: 4 }] },
  { name: "Service furnace", category: "hvac", recurrence: "annual", priority: "high", diy_or_pro: "professional", link: "furnace", dueIn: 40, completions: [{ daysAgo: 325, by: "contractor", contractor: "Luis", company: "Northside Heating & Air", cost: 149, history: true }] },
  { name: "Flush water heater", category: "plumbing", recurrence: "annual", priority: "medium", link: "waterHeater", dueIn: 75, estimated_minutes: 45 },
  { name: "Test smoke and CO detectors", category: "interior", recurrence: "monthly", priority: "high", dueIn: 5, completions: [{ daysAgo: 26, photos: [["smoke_detector", null]] }] },
  { name: "Clean gutters and downspouts", category: "exterior", recurrence: "biannual", priority: "medium", dueIn: 33, completions: [{ daysAgo: 150, by: "contractor", company: "Gutter Guys", cost: 180, photos: [["gutter", "before"], ["deck_before", "after"]] }] },
  { name: "Clean refrigerator condenser coils", category: "interior", recurrence: "biannual", link: "fridge", dueIn: 90 },
  { name: "Clean dryer vent", category: "interior", recurrence: "annual", priority: "high", link: "dryer", dueIn: 20 },
  { name: "Inspect roof", category: "exterior", recurrence: "annual", link: "roof", dueIn: 120, diy_or_pro: "either" },
];

const DOCS_BASE = [
  { key: "deed", name: "Warranty deed", type: "Deed", issuer: "Travis County Clerk", addedDaysAgo: 400 },
  { key: "hoPolicy", name: "Homeowners policy 2026", type: "Homeowners Policy", issuer: "State Farm", expiresIn: 210, facts: [["Policy", "HO-4471-2219-08"], ["Coverage", "$425,000"]], pages: 3 },
  { key: "furnaceWarranty", name: "Carrier furnace warranty", type: "System Warranty", issuer: "Carrier", link: "furnace", expiresIn: 1460 },
  { key: "fridgeManual", name: "LG refrigerator manual", type: "Product Manual", issuer: "LG Electronics", link: "fridge", pages: 3 },
  { key: "furnaceReceipt", name: "Furnace tune-up receipt", type: "Service Receipt", issuer: "Northside Heating & Air", link: "furnace", facts: [["Amount", "$149.00"]], addedDaysAgo: 325 },
  { key: "inspection", name: "Home inspection report", type: "Inspection Report", issuer: "Hill Country Inspections", pages: 3, addedDaysAgo: 420 },
  { key: "permit", name: "Bathroom remodel permit", type: "Renovation Permit", issuer: "City of Austin", expiresIn: 120 },
  { key: "tax", name: "2026 property tax assessment", type: "Property Tax Assessment", issuer: "Travis Central Appraisal District" },
];

// ------------------------------------------------------------------ helpers
const home = (o) => ({
  address_line1: "1428 Elm Hollow Ln", city: "Austin", state: "TX", zip_code: "78704",
  property_type: "single_family", year_built: 1998, square_feet: 2140, lot_size_sqft: 7800,
  bedrooms: 3, bathrooms: 2.5, stories: 2, garage_type: "attached", garage_spaces: 2,
  has_basement: true, purchase_date: "2021-06-15", purchase_price: 465000, climate_zone: 3, ...o,
});
const premium = { subscription_tier: "premium", subscription_expires_at: null, subscription_period: "normal", subscription_store: "manual" };
const settled = { onboarding_completed: true, last_app_open: at(0), reminders_reviewed_at: at(-60) };

function bigPersona() {
  const systems = Object.keys(SYS).map((k) => sys(k, { installedYearsAgo: 3 + (k.length % 9), warrantyDays: (k.length * 97) % 900 - 200 }));
  const appliances = [];
  for (let i = 0; i < 25; i++) {
    const k = Object.keys(APP)[i % 7];
    appliances.push(app(k, { key: `${k}${i}`, name: `${APP[k].name} ${i + 1}`, location: ["Kitchen", "Basement", "Garage", "Laundry room", "Patio"][i % 5], purchasedYearsAgo: (i % 12) + 0.5, warrantyDays: ((i * 53) % 1200) - 300, photos: i < 8 ? APP[k].photos : [] }));
  }
  const typeNames = ["Service Receipt", "Repair Invoice", "Appliance Warranty", "Product Manual", "Utility Bill", "Contractor Invoice", "Inspection Report", "Mortgage Statement", "Building Permit", "Insurance Claim Record"];
  const documents = [];
  for (let i = 0; i < 300; i++) {
    const type = typeNames[i % typeNames.length];
    documents.push({
      name: `${type} #${String(i + 1).padStart(3, "0")}`, type, issuer: ["Home Depot", "Austin Energy", "Northside Heating & Air", "Wells Fargo", "City of Austin"][i % 5],
      addedDaysAgo: i * 6, expiresIn: i % 4 === 0 ? (i * 37) % 2000 - 500 : undefined,
      link: i % 9 === 0 ? "furnace" : undefined, tags: i % 7 === 0 ? ["taxes", "2025"] : [],
    });
  }
  const tasks = [];
  const names = ["Replace HVAC filter", "Test smoke detectors", "Clean range hood filter", "Run unused drains", "Clean garbage disposal", "Check fire extinguisher", "Inspect caulking", "Clean gutters", "Service furnace", "Flush water heater"];
  for (let i = 0; i < 120; i++) {
    const rec = ["monthly", "quarterly", "biannual", "annual"][i % 4];
    const step = { monthly: 30, quarterly: 91, biannual: 182, annual: 365 }[rec];
    const completions = [];
    for (let d = 20 + (i % 15); d < 365 * 5; d += step) completions.push({ daysAgo: d, cost: i % 6 === 0 ? 85 + (i % 40) : undefined, by: i % 6 === 0 ? "contractor" : "diy" });
    tasks.push({ name: `${names[i % names.length]} (${["Main floor", "Upstairs", "Basement", "Garage", "Guest suite", "Exterior"][i % 6]})`, category: ["hvac", "interior", "plumbing", "exterior"][i % 4], recurrence: rec, dueIn: (i % 50) - 5, completions: completions.slice(0, 25), priority: ["low", "medium", "high"][i % 3] });
  }
  const slots = ["kitchen_before", "kitchen_progress", "kitchen_after", "bath_before", "bath_after", "deck_before", "deck_after", "paint_progress", "roof_progress"];
  const projects = [];
  for (let i = 0; i < 15; i++) {
    const photos = Array.from({ length: 8 }, (_, j) => ({ slot: slots[(i + j) % slots.length], type: ["before", "progress", "after", "progress"][j % 4], caption: `Photo ${j + 1}`, daysAgo: 200 - i * 10 - j }));
    projects.push({
      name: `${["Kitchen", "Bathroom", "Deck", "Basement", "Garage", "Patio", "Office", "Nursery", "Laundry", "Fence", "Landscaping", "Roof", "Siding", "Windows", "Attic"][i]} project`,
      project_type: ["kitchen_remodel", "bathroom_remodel", "deck_build", "general_renovation", "other"][i % 5],
      status: ["completed", "in_progress", "planning", "on_hold", "completed"][i % 5],
      estimated_budget: 5000 + i * 2500, actual_spent: i % 5 === 0 ? 4800 + i * 2600 : 1200 + i * 300,
      startIn: -200 + i * 10, endIn: i % 5 === 0 ? -20 - i : undefined, work_type: ["diy", "contractor", "mixed"][i % 3],
      phases: [{ name: "Plan", status: "completed" }, { name: "Build", status: i % 5 === 0 ? "completed" : "in_progress" }, { name: "Finish", status: i % 5 === 0 ? "completed" : "planning" }],
      items: Array.from({ length: 10 }, (_, j) => ({ name: `Item ${j + 1}`, category: ["materials", "labor", "fixtures", "permits"][j % 4], estimated_cost: 100 + j * 50, actual_cost: j % 2 ? 90 + j * 55 : null, is_paid: j % 2 === 1 })),
      contractors: i % 2 ? [{ contact: "gc", role: "General contractor", contract_amount: 8000 + i * 500, amount_paid: 4000, rating: 4 }] : [],
      photos, pairs: [[0, 2, "Before / after"]], cover: 2,
      notes: [{ title: "Kickoff", content: "Met with the contractor and agreed the scope.", daysAgo: 150 }],
    });
  }
  return { systems, appliances, documents, tasks, projects };
}

// ------------------------------------------------------------------ personas
export function personas() {
  const big = bigPersona();
  const longName = "Extremely long system name that keeps going to test wrapping, truncation and ellipsis behaviour on every screen that shows it";
  return [
    {
      email: "dev@keystona.app", label: "Normal lived-in home (Premium)",
      spec: {
        profile: { display_name: "Caleb (dev)", ...premium, ...settled },
        property: home({ photo: "house_craftsman" }),
        systems: [sys("furnace", { installedYearsAgo: 6, warrantyDays: 1460 }), sys("ac", { installedYearsAgo: 6, warrantyDays: 1460 }), sys("waterHeater", { installedYearsAgo: 9, warrantyDays: -400 }), sys("panel", { installedYearsAgo: 27 }), sys("roof", { installedYearsAgo: 11, warrantyDays: 3000 })],
        appliances: [app("fridge", { purchasedYearsAgo: 3, warrantyDays: 90 }), app("dishwasher", { purchasedYearsAgo: 2, warrantyDays: 400 }), app("washer", { purchasedYearsAgo: 5 }), app("dryer", { purchasedYearsAgo: 5 }), app("range", { purchasedYearsAgo: 4 }), app("microwave", { purchasedYearsAgo: 1, warrantyDays: 200 })],
        documents: [...DOCS_BASE, { key: "receiptPhoto", name: "Paint receipt (photo)", type: "Service Receipt", image: "paint_progress" }],
        tasks: [...TASKS_BASE, { name: "Re-caulk master shower", category: "plumbing", dueIn: -3, priority: "medium" },
          // Motion C8 "Your year" / D1 pick a system: tasks 5-12 months out on several
          // systems, with ~270 days left empty so one month shows "Nothing due this month."
          { name: "Service the AC before summer", category: "hvac", recurrence: "annual", diy_or_pro: "professional", link: "ac", dueIn: 150 },
          { name: "Test the main breaker", category: "electrical", recurrence: "annual", link: "panel", dueIn: 180 },
          { name: "Clean the dishwasher filter", category: "interior", recurrence: "biannual", link: "dishwasher", dueIn: 210, estimated_minutes: 15 },
          { name: "Check roof flashing after storm season", category: "exterior", recurrence: "annual", link: "roof", dueIn: 240 },
          { name: "Replace washer hoses", category: "plumbing", recurrence: "annual", link: "washer", dueIn: 300, estimated_minutes: 30 },
          { name: "Check the range gas line", category: "interior", recurrence: "annual", link: "range", dueIn: 330 },
          { name: "Drain sediment from the water heater", category: "plumbing", recurrence: "annual", link: "waterHeater", dueIn: 355 }],
        serviceLog: [{ item: "furnace", kind: "installed", daysAgo: 2190, title: "Installed", provider: "Northside Heating & Air", cost: 4300 }, { item: "furnace", daysAgo: 325, title: "Annual tune-up", provider: "Northside Heating & Air", cost: 149, doc: "furnaceReceipt" }, { item: "waterHeater", kind: "repair", daysAgo: 120, title: "Replaced anode rod", cost: 85 }],
        contacts: CONTACTS,
        shutoffs: SHUTOFFS(true),
        insurance: [HOMEOWNERS({ doc: "hoPolicy" })],
        projects: [
          { name: "Kitchen refresh", project_type: "kitchen_remodel", status: "completed", estimated_budget: 18000, actual_spent: 19250, startIn: -150, endIn: -40, work_type: "mixed", next_time_notes: "Order cabinets 8 weeks out; the backorder cost us a month.",
            phases: [{ name: "Planning & Design", status: "completed" }, { name: "Demo", status: "completed" }, { name: "Installation", status: "completed" }, { name: "Finishing", status: "completed" }],
            items: [{ name: "Cabinets", category: "materials", estimated_cost: 7000, actual_cost: 7850, is_paid: true, vendor: "IKEA" }, { name: "Quartz countertops", category: "materials", estimated_cost: 4200, actual_cost: 4400, is_paid: true }, { name: "Plumbing hookup", category: "labor", estimated_cost: 900, actual_cost: 950, is_paid: true }, { name: "Permit", category: "permits", estimated_cost: 250, actual_cost: 250, is_paid: true }],
            contractors: [{ contact: "gc", role: "General contractor", contract_amount: 6000, amount_paid: 6000, rating: 5, payments: [{ label: "Deposit", amount: 2000, paidDaysAgo: 140 }, { label: "Final", amount: 4000, paidDaysAgo: 40 }] }, { contact: "plumber", role: "Plumber", contract_amount: 950, amount_paid: 950, rating: 4 }],
            photos: [{ slot: "kitchen_before", type: "before", caption: "Original 1998 kitchen" }, { slot: "kitchen_progress", type: "progress", caption: "Demo day" }, { slot: "kitchen_after", type: "after", caption: "Finished" }],
            pairs: [[0, 2, "Kitchen"]], cover: 2,
            notes: [{ title: "Chose quartz", content: "Went with quartz over granite for less upkeep.", note_kind: "decided", is_pinned: true, daysAgo: 130 }],
            docLinks: [{ doc: "permit", type: "permit" }] },
          { name: "Guest bath remodel", project_type: "bathroom_remodel", status: "in_progress", estimated_budget: 9500, actual_spent: 3100, startIn: -25, plannedEndIn: 30, work_type: "contractor",
            phases: [{ name: "Demo", status: "completed" }, { name: "Rough-In", status: "in_progress" }, { name: "Tile & Waterproof", status: "planning" }, { name: "Finishing", status: "planning" }],
            items: [{ name: "Vanity", category: "fixtures", estimated_cost: 900, actual_cost: 940, is_paid: true }, { name: "Tile", category: "materials", estimated_cost: 1200 }],
            contractors: [{ contact: "plumber", role: "Plumber", contract_amount: 2400, amount_paid: 1200, payments: [{ label: "Deposit", amount: 1200, paidDaysAgo: 20 }, { label: "Balance", amount: 1200, dueIn: 25 }] }],
            photos: [{ slot: "bath_before", type: "before" }, { slot: "paint_progress", type: "progress" }], cover: 0,
            steps: [{ title: "Pick grout color", kind: "decision", dueIn: 4 }, { title: "Order shower valve", dueIn: -1 }, { title: "Schedule inspection", dueIn: 12, done: false }] },
          { name: "Backyard deck", project_type: "deck_build", status: "planning", estimated_budget: 12000, plannedStartIn: 45, plannedEndIn: 90, work_type: "diy",
            photos: [{ slot: "deck_before", type: "before" }, { slot: "deck_after", type: "inspiration", caption: "Inspiration" }],
            steps: [{ title: "Get 3 quotes", kind: "todo", dueIn: 14 }] },
        ],
      },
    },
    {
      email: `new@${DOMAIN}`, label: "Just signed up, no home yet",
      spec: { profile: { display_name: "Nora New", onboarding_completed: false, last_app_open: at(0) }, property: null },
    },
    {
      email: `empty@${DOMAIN}`, label: "Home added, nothing else (every empty state)",
      spec: { profile: { display_name: "Evan Empty", onboarding_completed: true, last_app_open: at(0) }, property: home({ address_line1: "77 Quiet Creek Rd", photo: null, purchase_price: null }) },
    },
    {
      email: `free@${DOMAIN}`, label: "Free plan, typical use (setup nearly done)",
      spec: {
        profile: { display_name: "Fran Free", onboarding_completed: true, last_app_open: at(0) },
        property: home({ address_line1: "2210 Maple Ave", city: "Round Rock", zip_code: "78664", photo: "house_ranch", year_built: 2006, has_basement: false }),
        systems: [sys("furnace", { installedYearsAgo: 4 }), sys("waterHeater", { installedYearsAgo: 2, warrantyDays: 1800 })],
        appliances: [app("fridge", { purchasedYearsAgo: 1, warrantyDays: 300 }), app("washer", { purchasedYearsAgo: 6 })],
        documents: DOCS_BASE.slice(0, 5),
        tasks: TASKS_BASE.slice(0, 5),
        contacts: CONTACTS.slice(0, 4),
        shutoffs: SHUTOFFS(true).slice(0, 2),
        projects: [{ name: "Paint the living room", project_type: "painting", project_kind: "upgrade", status: "in_progress", estimated_budget: 600, actual_spent: 240, startIn: -6, work_type: "diy", photos: [{ slot: "paint_progress", type: "progress" }], items: [{ name: "Paint (3 gal)", estimated_cost: 180, actual_cost: 165, is_paid: true }, { name: "Rollers & tape", estimated_cost: 60, actual_cost: 75, is_paid: true }] }],
      },
    },
    {
      email: `limits@${DOMAIN}`, label: "Free plan at every limit (upgrade prompts)",
      spec: {
        profile: { display_name: "Liam Limits", onboarding_completed: true, last_app_open: at(0), setup_guide_hidden_at: at(-30), reminders_reviewed_at: at(-30) },
        property: home({ address_line1: "9 Capacity Ct", photo: "house_colonial" }),
        systems: [sys("furnace", { installedYearsAgo: 5 })],
        appliances: [app("fridge", { purchasedYearsAgo: 2, photos: ["refrigerator", "label_plate", "kitchen_after", "range"] })],
        documents: Array.from({ length: 25 }, (_, i) => ({ name: `Document ${i + 1} of 25`, type: ["Service Receipt", "Product Manual", "Utility Bill"][i % 3], addedDaysAgo: i * 3 })),
        tasks: TASKS_BASE.slice(0, 3),
        contacts: [...CONTACTS, { name: "Extra contact 8", category: "other", phone_primary: "(512) 555-0108" }, { name: "Extra contact 9", category: "locksmith", phone_primary: "(512) 555-0109" }, { name: "Extra contact 10", category: "pest_control", phone_primary: "(512) 555-0110" }],
        shutoffs: SHUTOFFS(true),
        projects: [{ name: "Project one", status: "completed", project_type: "painting", startIn: -90, endIn: -60, photos: [{ slot: "paint_progress" }] }, { name: "Project two", status: "in_progress", project_type: "flooring", startIn: -10 }],
      },
    },
    {
      email: `big@${DOMAIN}`, label: "Large data set (performance, scrolling, search)",
      spec: {
        profile: { display_name: "Bea Big", ...premium, ...settled },
        property: home({ address_line1: "500 Grand Estates Blvd", photo: "house_victorian", square_feet: 5400, bedrooms: 6, bathrooms: 5.5, stories: 3 }),
        ...big, contacts: CONTACTS, shutoffs: SHUTOFFS(true), insurance: [HOMEOWNERS(), { policy_type: "flood", carrier: "FEMA NFIP", policy_number: "FL-88120", coverage_amount: 250000, deductible: 1250, expiresIn: 300 }, { policy_type: "umbrella", carrier: "Chubb", policy_number: "UMB-3321", coverage_amount: 2000000, expiresIn: 150 }],
      },
    },
    {
      email: `dates@${DOMAIN}`, label: "Expiry dates near and far (warranties, insurance, docs, tasks)",
      spec: {
        profile: { display_name: "Dee Dates", ...premium, ...settled },
        property: home({ address_line1: "31 Deadline Dr", photo: "house_brick" }),
        systems: [
          sys("furnace", { name: "Furnace (warranty ended 30 days ago)", warrantyDays: -30, installedYearsAgo: 10 }),
          sys("ac", { name: "AC (warranty ended yesterday)", warrantyDays: -1, installedYearsAgo: 5 }),
          sys("waterHeater", { name: "Water heater (warranty ends today)", warrantyDays: 0, installedYearsAgo: 11.5 }),
          sys("roof", { name: "Roof (warranty ends in 10 years)", warrantyDays: 3650, installedYearsAgo: 2 }),
          sys("sump", { name: "Sump pump (past expected life)", installedYearsAgo: 12 }),
        ],
        appliances: [
          app("fridge", { name: "Fridge (warranty ends tomorrow)", warrantyDays: 1, purchasedYearsAgo: 1 }),
          // Motion C3 countdown: color changes at 30 / 14 / 3 days; 45 is the plain gray before them.
          app("microwave", { key: "microwave3", name: "Microwave (warranty ends in 3 days)", warrantyDays: 3, purchasedYearsAgo: 1 }),
          app("fridge", { key: "fridge14", name: "Garage fridge (warranty ends in 14 days)", warrantyDays: 14, purchasedYearsAgo: 1, location: "Garage" }),
          app("mower", { key: "mower45", name: "Mower (warranty ends in 45 days)", warrantyDays: 45, purchasedYearsAgo: 1 }),
          app("dishwasher", { name: "Dishwasher (warranty ends in 7 days)", warrantyDays: 7, purchasedYearsAgo: 1 }),
          app("washer", { name: "Washer (warranty ends in 30 days)", warrantyDays: 30, purchasedYearsAgo: 1 }),
          app("dryer", { name: "Dryer (warranty ends in 90 days)", warrantyDays: 90, purchasedYearsAgo: 1 }),
          app("range", { name: "Range (warranty ends in 1 year)", warrantyDays: 365, purchasedYearsAgo: 1 }),
        ],
        documents: [-30, -1, 0, 1, 3, 7, 14, 30, 45, 90, 365, 3650].map((d) => ({ name: `Warranty expiring ${d < 0 ? `${-d} days ago` : d === 0 ? "today" : `in ${d} days`}`, type: "Extended Warranty", expiresIn: d })),
        tasks: [
          { name: "Overdue by 90 days", category: "exterior", dueIn: -90, priority: "high" },
          { name: "Overdue by 14 days", category: "hvac", dueIn: -14, priority: "medium", link: "furnace" },
          { name: "Overdue by 1 day", category: "interior", dueIn: -1, priority: "critical" },
          { name: "Due today", category: "plumbing", dueIn: 0 },
          { name: "Due tomorrow", category: "interior", dueIn: 1 },
          { name: "Due in 3 days", category: "interior", dueIn: 3, recurrence: "monthly" },
          { name: "Due in 6 months", category: "exterior", dueIn: 180, recurrence: "annual" },
        ],
        contacts: CONTACTS.slice(0, 5),
        shutoffs: SHUTOFFS(true),
        insurance: [HOMEOWNERS({ expiresIn: 5, renewal_reminder_days: 30 }), { policy_type: "home_warranty", carrier: "American Home Shield", policy_number: "AHS-77120", expiresIn: -10, service_fee: 125, warranty_covers: "Appliances and systems" }],
        projects: [{ name: "Fence repair (late)", project_type: "other", project_kind: "repair", status: "in_progress", plannedEndIn: -10, startIn: -40, estimated_budget: 2000, actual_spent: 2600,
          contractors: [{ contact: "gc", role: "Fence builder", contract_amount: 2600, insurance_expires_on: undefined }],
          steps: [{ title: "Final walkthrough", dueIn: -5 }] }],
      },
    },
    {
      email: `edge@${DOMAIN}`, label: "Edge cases (long text, emoji, zero/huge amounts, deleted items)",
      spec: {
        profile: { display_name: "Édgar O’Connor-Łukasiewicz 🏡", ...premium, ...settled },
        property: home({ address_line1: "1234567 Extraordinarily Long Street Name That Wraps Boulevard Northwest", address_line2: "Unit #B-12 ½", city: "Llanfairpwllgwyngyll", photo: "house_cottage", purchase_price: 0, year_built: 1901 }),
        systems: [
          sys("furnace", { name: longName, notes: "Line one\nLine two\n\nLine four after a blank line.", installedYearsAgo: 30 }),
          sys("ac", { name: "🔥 Heat pump ❄️ “dual fuel”", brand: null, model: null, serial_number: null, photos: [], installedYearsAgo: null }),
          sys("panel", { name: "Panel (deleted, restore me)", deleted: true }),
          sys("roof", { name: "Roof", status: "needs_repair", estimated_replacement_cost: 9999999.99 }),
          sys("garage", { name: "Garage door opener", status: "replaced" }),
        ],
        appliances: [app("fridge", { name: "Fridge", purchase_price: 0 }), app("fridge", { key: "fridge2", name: "Fridge", location: "Garage", photos: [] }), app("microwave", { name: "Microwave (deleted)", deleted: true })],
        documents: [
          { name: longName, type: "Other Ownership Document", notes: "Notes with émojis 🎉 and curly “quotes” and an apostrophe’s test." },
          { name: "Receipt — 50% off ½-price “sale”", type: "Service Receipt", facts: [["Amount", "$0.00"]] },
          { name: "Deleted document (restore me)", type: "Product Manual", deleted: true },
          { name: "Big manual (many pages)", type: "Product Manual", pages: 3 },
          { name: "Photo document", type: "Insurance Photos", image: "house_cottage" },
        ],
        tasks: [
          { name: longName, category: "interior", dueIn: 10, description: "A very long description. ".repeat(20) },
          { name: "Deleted task (restore me)", category: "interior", dueIn: 5, deleted: true },
          { name: "Every 3 years", category: "exterior", recurrence: "annual", recurrence_interval_years: 3, dueIn: 400 },
          { name: "Weekly chore", category: "interior", recurrence: "weekly", dueIn: 2, completions: [{ daysAgo: 5 }, { daysAgo: 12 }, { daysAgo: 19 }] },
          { name: "Skipped twice", category: "interior", recurrence: "monthly", dueIn: 8, skips: [{ daysAgo: 22, reason: "Travelling" }, { daysAgo: 52 }] },
          { name: "Reminders off", category: "interior", dueIn: 15, notifications_enabled: false },
        ],
        contacts: [{ name: "No email, no company", category: "other", phone_primary: "+44 20 7946 0958" }, { name: "Ünïcödé Plumber 🔧", category: "plumber", phone_primary: "(512) 555-0199", email: "very.long.email.address.for.testing@an-extremely-long-domain-name.example", is_24x7: true }],
        shutoffs: [SHUTOFFS(false)[0]],
        insurance: [HOMEOWNERS({ deductible: 0, premium_annual: 0, coverage_amount: 9999999 })],
        projects: [
          { name: "Project with no phases, photos or budget", status: "planning" },
          { name: "Over budget by a lot", project_type: "addition", status: "in_progress", estimated_budget: 1000, actual_spent: 87500, startIn: -30, items: [{ name: "Surprise foundation work", category: "labor", estimated_cost: 0, actual_cost: 86500, is_paid: false }, { name: "Refund", estimated_cost: 0, actual_cost: 0, is_return: true }] },
          { name: "Deleted project (restore me)", status: "planning", deleted: true },
        ],
      },
    },
    {
      email: `trial@${DOMAIN}`, label: "Trial ending in 2 days (setup barely started)",
      spec: {
        profile: { display_name: "Tara Trial", subscription_tier: "free", trial_started_at: at(-12), trial_ends_at: at(2), subscription_period: "trial", onboarding_completed: true, last_app_open: at(0) },
        property: home({ address_line1: "4 Trial Run Way", photo: "house_bungalow" }),
        systems: [sys("furnace", { installedYearsAgo: 3 }), sys("waterHeater", { installedYearsAgo: 3 })],
      },
    },
    {
      email: `lapsed@${DOMAIN}`, label: "Premium ended yesterday (over the free limits, lots overdue)",
      spec: {
        profile: { display_name: "Leo Lapsed", subscription_tier: "free", subscription_expires_at: at(-1), subscription_period: "normal", subscription_store: "manual", ...settled, setup_guide_hidden_at: at(-200) },
        property: home({ address_line1: "18 Former Premium Pl", photo: "house_farmhouse" }),
        systems: [sys("furnace", { installedYearsAgo: 14 }), sys("roof", { installedYearsAgo: 26 })],
        documents: Array.from({ length: 32 }, (_, i) => ({ name: `Saved while Premium ${i + 1}`, type: "Service Receipt", addedDaysAgo: i * 10 })),
        tasks: Array.from({ length: 8 }, (_, i) => ({ name: `Overdue chore ${i + 1}`, category: "interior", dueIn: -10 - i * 15, priority: "high" })),
        contacts: CONTACTS,
        projects: Array.from({ length: 4 }, (_, i) => ({ name: `Premium-era project ${i + 1}`, status: i < 2 ? "completed" : "in_progress", project_type: "general_renovation", startIn: -300 + i * 50 })),
      },
    },
    {
      email: `pending@${DOMAIN}`, label: "Account deletion requested (restore banner)",
      spec: {
        profile: { display_name: "Penny Pending", account_status: "pending_deletion", deletion_requested_at: at(-3), deletion_scheduled_at: at(27), ...settled },
        property: home({ address_line1: "60 Goodbye Ln", photo: "house_townhouse" }),
        systems: [sys("furnace", { installedYearsAgo: 4 })],
        documents: DOCS_BASE.slice(0, 2),
        tasks: TASKS_BASE.slice(0, 2),
      },
    },
    {
      email: `away@${DOMAIN}`, label: "Last opened 45 days ago (returning user)",
      spec: {
        profile: { display_name: "Abby Away", onboarding_completed: true, last_app_open: at(-45), reminders_reviewed_at: at(-120), setup_guide_hidden_at: at(-100) },
        property: home({ address_line1: "222 Long Trip Rd", photo: "house_modern" }),
        systems: [sys("furnace", { installedYearsAgo: 8 }), sys("ac", { installedYearsAgo: 8 }), sys("waterHeater", { installedYearsAgo: 9 })],
        appliances: [app("fridge", { purchasedYearsAgo: 4 })],
        documents: DOCS_BASE.slice(0, 4),
        tasks: [
          ...TASKS_BASE.slice(0, 3).map((t) => ({ ...t, dueIn: -30, completions: [] })),
          { name: "Missed while away: clean gutters", category: "exterior", dueIn: -40, priority: "high" },
          { name: "Missed while away: test detectors", category: "interior", dueIn: -20 },
          { name: "Coming up: flush water heater", category: "plumbing", dueIn: 6, link: "waterHeater" },
        ],
        contacts: CONTACTS.slice(0, 3),
        shutoffs: SHUTOFFS(true),
      },
    },
  ];
}
