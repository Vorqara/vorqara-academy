#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";

const root = path.resolve("supabase/seed/certification");
const files = fs.readdirSync(root).filter(name => name.endsWith("-draft-bank-v1.json")).sort();
const errors = [];
const warnings = [];
const ids = new Map();
const prompts = new Map();
const optionSets = new Map();
let total = 0;

const normalise = value => String(value ?? "").normalize("NFKC").toLowerCase().replace(/[^a-z0-9]+/g, " ").trim().replace(/\s+/g, " ");

for (const filename of files) {
  const fullPath = path.join(root, filename);
  let bank;
  try {
    bank = JSON.parse(fs.readFileSync(fullPath, "utf8"));
  } catch (error) {
    errors.push(`${filename}: invalid JSON: ${error.message}`);
    continue;
  }
  const questions = bank?.questions;
  if (!Array.isArray(questions)) {
    errors.push(`${filename}: questions must be an array`);
    continue;
  }
  for (const [index, question] of questions.entries()) {
    total++;
    const label = `${filename} Q${index + 1}`;
    if (typeof question.id !== "string" || !question.id.trim()) {
      errors.push(`${label}: missing question ID`);
    } else if (ids.has(question.id)) {
      errors.push(`${label}: duplicate global question ID also used by ${ids.get(question.id)}`);
    } else {
      ids.set(question.id, label);
    }

    const prompt = normalise(question.prompt);
    if (typeof question.prompt !== "string" || question.prompt.trim().length < 40) {
      errors.push(`${label}: prompt must be at least 40 characters to match the database constraint`);
    }
    if (!prompt) {
      errors.push(`${label}: empty prompt`);
    } else if (prompts.has(prompt)) {
      errors.push(`${label}: duplicate normalised prompt also used by ${prompts.get(prompt)}`);
    } else {
      prompts.set(prompt, label);
    }

    if (!Array.isArray(question.options) || question.options.length !== 4) {
      errors.push(`${label}: expected exactly four options`);
      continue;
    }
    const options = question.options.map(normalise);
    if (options.some(option => !option)) errors.push(`${label}: contains an empty option`);
    if (new Set(options).size !== 4) errors.push(`${label}: contains duplicate normalised options`);
    const optionSignature = [...options].sort().join(" | ");
    if (optionSets.has(optionSignature)) {
      warnings.push(`${label}: option set repeats that used by ${optionSets.get(optionSignature)}; inspect for template reuse`);
    } else {
      optionSets.set(optionSignature, label);
    }

    if (typeof question.explanation !== "string" || question.explanation.trim().length < 20) {
      errors.push(`${label}: explanation missing or too short`);
    }
    if (typeof question.prompt === "string" && question.prompt.trim().length < 35) {
      warnings.push(`${label}: unusually short prompt; inspect context and ambiguity`);
    }
    const weakDistractor = question.options.find(option =>
      /wallpaper|font|screen brightness|screen resolution|hostname colour|number of installed fonts/i.test(option)
    );
    if (weakDistractor) {
      warnings.push(`${label}: implausible/gimmick distractor detected; SME should assess distractor quality`);
    }
  }
}

const result = {
  banks: files.length,
  questions: total,
  unique_question_ids: ids.size,
  unique_normalised_prompts: prompts.size,
  duplicate_option_sets: warnings.filter(w => w.includes("option set repeats")).length,
  quality_warnings: warnings.length,
  errors
};
console.log(JSON.stringify(result, null, 2));
if (warnings.length) {
  console.log("\nReview warnings (non-blocking; not a semantic approval):");
  for (const warning of warnings.slice(0, 200)) console.log(`- ${warning}`);
  if (warnings.length > 200) console.log(`- ... ${warnings.length - 200} additional warnings`);
}
if (files.length !== 18) errors.push(`Expected 18 bank files; found ${files.length}`);
if (total !== 3600) errors.push(`Expected 3,600 questions; found ${total}`);
if (errors.length) {
  console.error("\nCross-bank quality gate failed:");
  for (const error of errors) console.error(`- ${error}`);
  process.exit(1);
}
