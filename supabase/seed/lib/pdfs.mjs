// Realistic-looking document PDFs for the seed (receipts, warranties,
// policies, permits...). Standard Helvetica is enough here: the text is
// plain ASCII on purpose, the app only stores and previews these files.

import { PDFDocument, StandardFonts, rgb } from "pdf-lib";

const INK = rgb(0.12, 0.13, 0.16);
const SOFT = rgb(0.42, 0.44, 0.5);
const RULE = rgb(0.85, 0.86, 0.9);

/** ASCII only: Helvetica's WinAnsi encoding rejects most other characters. */
const ascii = (s) => String(s ?? "").normalize("NFKD").replace(/[^\x20-\x7E]/g, "");

/**
 * @param {object} d
 * @param {string} d.issuer   letterhead, e.g. "Acme Heating & Air"
 * @param {string} d.title    e.g. "Service Receipt"
 * @param {[string,string][]} d.facts  label/value rows
 * @param {string[]} [d.body] paragraphs
 * @param {number} [d.pages]  total pages (extra pages repeat terms text)
 */
export async function makePdf({ issuer, title, facts = [], body = [], pages = 1 }) {
  const pdf = await PDFDocument.create();
  pdf.setTitle(ascii(title));
  pdf.setProducer("Keystona seed");
  const font = await pdf.embedFont(StandardFonts.Helvetica);
  const bold = await pdf.embedFont(StandardFonts.HelveticaBold);

  for (let n = 0; n < pages; n++) {
    const page = pdf.addPage([612, 792]);
    let y = 740;
    page.drawText(ascii(issuer), { x: 56, y, size: 11, font: bold, color: SOFT });
    page.drawText(`Page ${n + 1} of ${pages}`, { x: 480, y, size: 9, font, color: SOFT });
    y -= 34;
    page.drawText(ascii(title), { x: 56, y, size: 22, font: bold, color: INK });
    y -= 16;
    page.drawLine({ start: { x: 56, y }, end: { x: 556, y }, thickness: 1, color: RULE });
    y -= 26;
    if (n === 0) {
      for (const [label, value] of facts) {
        page.drawText(ascii(label).toUpperCase(), { x: 56, y, size: 8, font: bold, color: SOFT });
        page.drawText(ascii(value), { x: 200, y, size: 11, font, color: INK });
        y -= 20;
      }
      y -= 10;
    }
    const paras = n === 0 ? body : [
      "Terms and conditions (continued). Coverage applies only to defects in materials and",
      "workmanship under normal residential use. Keep this document with your home records.",
    ];
    for (const p of paras) {
      for (const line of wrap(ascii(p), 92)) {
        if (y < 72) break;
        page.drawText(line, { x: 56, y, size: 10, font, color: INK });
        y -= 14;
      }
      y -= 8;
    }
  }
  return Buffer.from(await pdf.save());
}

function wrap(text, width) {
  const out = [];
  let line = "";
  for (const w of text.split(/\s+/)) {
    if ((line + " " + w).trim().length > width) {
      out.push(line);
      line = w;
    } else line = (line + " " + w).trim();
  }
  if (line) out.push(line);
  return out;
}
