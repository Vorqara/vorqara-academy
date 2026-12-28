#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";

const root = path.resolve("supabase/seed/certification");
const programmes = [
  ["VBSA", "vbsa-associate-draft-bank-v1.json", "Vorqara Beacon", "associate"],
  ["VBSP", "vbsp-professional-draft-bank-v1.json", "Vorqara Beacon", "professional"],
  ["VBSE", "vbse-expert-draft-bank-v1.json", "Vorqara Beacon", "expert"],
  ["VEICA", "veica-associate-draft-bank-v1.json", "Vorqara Entry", "associate"],
  ["VEICP", "veicp-professional-draft-bank-v1.json", "Vorqara Entry", "professional"],
  ["VEICE", "veice-expert-draft-bank-v1.json", "Vorqara Entry", "expert"],
  ["VFCA", "vfca-associate-draft-bank-v1.json", "Vorqara Flock", "associate"],
  ["VFCP", "vfcp-professional-draft-bank-v1.json", "Vorqara Flock", "professional"],
  ["VFCE", "vfce-expert-draft-bank-v1.json", "Vorqara Flock", "expert"],
  ["VFACA", "vfaca-associate-draft-bank-v1.json", "Vorqara Forge", "associate"],
  ["VFACP", "vfacp-professional-draft-bank-v1.json", "Vorqara Forge", "professional"],
  ["VFACE", "vface-expert-draft-bank-v1.json", "Vorqara Forge", "expert"],
  ["VKPCA", "vkpca-associate-draft-bank-v1.json", "Vorqara Keybox", "associate"],
  ["VKPCP", "vkpcp-professional-draft-bank-v1.json", "Vorqara Keybox", "professional"],
  ["VKPCE", "vkpce-expert-draft-bank-v1.json", "Vorqara Keybox", "expert"],
  ["VSASCA", "vsasca-associate-draft-bank-v1.json", "Vorqara Spark", "associate"],
  ["VSASCP", "vsascp-professional-draft-bank-v1.json", "Vorqara Spark", "professional"],
  ["VSASCE", "vsasce-expert-draft-bank-v1.json", "Vorqara Spark", "expert"]
];
const report = [];
for (const [code, filename, product, level] of programmes) {
  const file = path.join(root, filename);
  const errors = [];
  if (!fs.existsSync(file)) {
    report.push({ code, filename, total: 0, errors: ["missing bank file"] });
    continue;
  }
  let bank;
  try { bank = JSON.parse(fs.readFileSync(file, "utf8")); }
  catch (error) {
    report.push({ code, filename, total: 0, errors: [`invalid JSON: ${error.message}`] });
    continue;
  }
  const questions = bank.questions;
  if (bank.programme?.code !== code) errors.push(`programme code must be ${code}`);
  if (bank.programme?.product !== product) errors.push(`product must be ${product}`);
  if (bank.programme?.level !== level) errors.push(`level must be ${level}`);
  if (!Array.isArray(questions)) {
    report.push({ code, filename, total: 0, errors: [...errors, "questions must be an array"] });
    continue;
  }
  const ids = new Set(), prompts = new Set();
  const domains = { technical: 0, architecture: 0, scenario: 0 };
  const technicalReview = { pending: 0, passed: 0, needs_revision: 0 };
  const answers = { A: 0, B: 0, C: 0, D: 0 };
  questions.forEach((q, i) => {
    const label = `Q${i + 1}`;
    if (!q.id || ids.has(q.id)) errors.push(`${label}: missing/duplicate id`);
    ids.add(q.id);
    const prompt = (q.prompt || "").trim().toLowerCase().replace(/\s+/g, " ");
    if (prompt.length < 15 || prompts.has(prompt)) errors.push(`${label}: missing/duplicate prompt`);
    prompts.add(prompt);
    if (!Array.isArray(q.options) || q.options.length !== 4 || q.options.some(v => typeof v !== "string" || !v.trim()) || new Set((q.options || []).map(v => String(v).trim().toLowerCase())).size !== 4) errors.push(`${label}: requires four distinct non-empty options`);
    if (!Object.hasOwn(answers, q.answer_key)) errors.push(`${label}: invalid answer key`);
    else answers[q.answer_key]++;
    if (typeof q.explanation !== "string" || q.explanation.trim().length < 20) errors.push(`${label}: explanation too short`);
    if (!Object.hasOwn(domains, q.domain)) errors.push(`${label}: invalid domain`);
    else domains[q.domain]++;
    if (q.difficulty !== level) errors.push(`${label}: difficulty must be ${level}`);
    if (!Object.hasOwn(technicalReview, q.technical_review_status)) errors.push(`${label}: invalid technical review status`);
    else technicalReview[q.technical_review_status]++;
    if (q.review_status !== "draft" || q.owner_approval_status !== "pending" || q.sme_validation_status !== "pending") errors.push(`${label}: draft/owner/SME governance state changed`);
  });
  if (questions.length !== 200) errors.push(`expected 200 questions; found ${questions.length}`);
  for (const [domain, count] of Object.entries({ technical: 60, architecture: 60, scenario: 80 })) {
    if (domains[domain] !== count) errors.push(`expected ${count} ${domain}; found ${domains[domain]}`);
  }
  for (const [key, count] of Object.entries(answers)) {
    if (count < 35 || count > 65) errors.push(`answer key ${key} distribution out of range: ${count}`);
  }
  report.push({ code, filename, total: questions.length, domains, technical_review: technicalReview, answers, errors });
}
const complete = report.filter(item => item.total === 200 && item.errors.length === 0).length;
const missing = report.filter(item => item.errors.includes("missing bank file")).length;
console.log(JSON.stringify({ expected_programmes: 18, structurally_complete: complete, missing_files: missing, draft_only: true, report }, null, 2));
if (complete !== 18) process.exit(1);
