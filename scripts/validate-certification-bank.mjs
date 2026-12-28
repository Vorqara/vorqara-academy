#!/usr/bin/env node
import fs from "node:fs";

const file = process.argv[2];
const expectedLevel = process.argv[3];
if (!file || !expectedLevel) {
  console.error("Usage: node scripts/validate-certification-bank.mjs <bank.json> <associate|professional|expert>");
  process.exit(2);
}
let bank;
try { bank = JSON.parse(fs.readFileSync(file, "utf8")); }
catch (error) { console.error("Unable to read valid JSON:", error.message); process.exit(2); }
const questions = Array.isArray(bank) ? bank : bank.questions;
const errors = [];
if (!Array.isArray(questions)) {
  console.error("Bank must be an array or an object with a questions array.");
  process.exit(2);
}
const prompts = new Set();
const ids = new Set();
const domains = { technical: 0, architecture: 0, scenario: 0 };
const answers = { A: 0, B: 0, C: 0, D: 0 };
const statuses = { technical_passed: 0, owner_pending: 0, sme_pending: 0, fully_approved: 0 };
questions.forEach((q, i) => {
  const label = `Question ${i + 1}`;
  if (typeof q.id !== "string" || !q.id.trim()) errors.push(`${label}: stable id missing`);
  else if (ids.has(q.id)) errors.push(`${label}: duplicate id ${q.id}`);
  else ids.add(q.id);
  if (typeof q.prompt !== "string" || q.prompt.trim().length < 40) errors.push(`${label}: prompt must be at least 40 characters`);
  const normalised = (q.prompt || "").trim().toLowerCase().replace(/\s+/g, " ");
  if (prompts.has(normalised)) errors.push(`${label}: duplicate prompt`);
  prompts.add(normalised);
  if (!Array.isArray(q.options) || q.options.length !== 4 || q.options.some(v => typeof v !== "string" || !v.trim())) errors.push(`${label}: must have four non-empty options`);
  else if (new Set(q.options.map(v => v.trim().toLowerCase())).size !== 4) errors.push(`${label}: options must be distinct`);
  if (!Object.hasOwn(answers, q.answer_key)) errors.push(`${label}: invalid answer key`);
  else answers[q.answer_key]++;
  if (typeof q.explanation !== "string" || q.explanation.trim().length < 20) errors.push(`${label}: explanation must be at least 20 characters`);
  if (!Object.hasOwn(domains, q.domain)) errors.push(`${label}: invalid domain`);
  else domains[q.domain]++;
  if (q.difficulty !== expectedLevel) errors.push(`${label}: difficulty must be ${expectedLevel}`);
  if (q.technical_review_status === "passed") statuses.technical_passed++;
  if (q.review_status !== "draft") errors.push(`${label}: imported draft bank must remain review_status=draft`);
  if (q.owner_approval_status !== "pending") errors.push(`${label}: owner approval must remain pending until explicit owner decision`);
  if (q.sme_validation_status !== "pending") errors.push(`${label}: SME validation must remain pending until independent validation`);
  if (q.owner_approval_status === "pending") statuses.owner_pending++;
  if (q.sme_validation_status === "pending") statuses.sme_pending++;
  if (q.review_status === "approved" && q.technical_review_status === "passed" && q.owner_approval_status === "approved" && q.sme_validation_status === "approved") statuses.fully_approved++;
});
if (questions.length !== 200) errors.push(`Expected 200 questions; found ${questions.length}`);
for (const [domain, target] of Object.entries({ technical: 60, architecture: 60, scenario: 80 })) {
  if (domains[domain] !== target) errors.push(`Expected ${target} ${domain} questions; found ${domains[domain]}`);
}
for (const key of Object.keys(answers)) {
  if (answers[key] < 35 || answers[key] > 65) errors.push(`Answer key ${key} distribution is unbalanced: ${answers[key]}`);
}
console.log(JSON.stringify({ file, level: expectedLevel, total: questions.length, domains, answers, statuses, errors }, null, 2));
if (errors.length) process.exit(1);
