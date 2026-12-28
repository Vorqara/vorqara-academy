"use client";
import { useState } from "react";

type Option = { key: string; text: string };
type Question = { id: string; question_order: number; prompt: string; options: Option[]; difficulty: string };
type UnitSource = { title: string; publisher: string; url: string; published_date?: string };
type Unit = { id: string; title: string; unit_order: number; learning_objectives: string[]; content_md: string; sources?: UnitSource[]; estimated_minutes: number; academy_unit_questions?: Question[] };
type Feedback = { question_id: string; correct: boolean; correct_option: string; explanation: string; option_explanations?: Record<string,string> };
type Result = { score: number; correct_count: number; question_count: number; passed: boolean; feedback: Feedback[] };

function Markdown({ content }: { content: string }) {
  return <div className="lesson-markdown">{content.split("\n").map((line,i) =>
    line.startsWith("### ") ? <h4 key={i}>{line.slice(4)}</h4> :
    line.startsWith("## ") ? <h3 key={i}>{line.slice(3)}</h3> :
    line.startsWith("# ") ? <h3 key={i}>{line.slice(2)}</h3> :
    line.startsWith("- ") ? <li key={i}>{line.slice(2)}</li> :
    line ? <p key={i}>{line}</p> : <br key={i}/>
  )}</div>;
}

export default function UnitLearning({ units }: { units: Unit[] }) {
  if (!units?.length) return <section className="unit-framework-pending"><h3>Structured learning units are being prepared</h3><p>This lesson&apos;s existing learning material remains available above. The Academy is migrating each lesson to its reviewed, multi-unit format. Unit assessments will appear here after their content and answer keys pass review.</p></section>;
  return <section className="lesson-units"><div className="section-label">STRUCTURED LEARNING</div><h3>Lesson units</h3>
    {units.slice().sort((a,b)=>a.unit_order-b.unit_order).map(unit=><UnitCard key={unit.id} unit={unit}/>)}
  </section>;
}

function UnitCard({ unit }: { unit: Unit }) {
  const questions=unit.academy_unit_questions||[];
  const [answers,setAnswers]=useState<Record<string,string>>({});
  const [result,setResult]=useState<Result|null>(null);
  const [busy,setBusy]=useState(false);
  const [error,setError]=useState("");
  async function submit() {
    setBusy(true);setError("");
    try {
      const response=await fetch("/api/academy/lessons/unit-assessment",{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify({unitId:unit.id,answers})});
      const data=await response.json();
      if(!response.ok) throw new Error(data.error||"Assessment submission failed.");
      setResult(data);
    } catch(e) { setError(e instanceof Error?e.message:"Assessment submission failed."); }
    finally { setBusy(false); }
  }
  return <article className="lesson-unit"><div className="lesson-unit-heading"><span>UNIT {unit.unit_order}</span><small>{unit.estimated_minutes} MIN</small></div>
    <h4>{unit.title}</h4>
    {unit.learning_objectives?.length>0&&<div className="unit-objectives"><b>Learning objectives</b><ul>{unit.learning_objectives.map(x=><li key={x}>{x}</li>)}</ul></div>}
    <Markdown content={unit.content_md}/>
    {(unit.sources||[]).length>0&&<section className="unit-sources"><h5>References and further reading</h5><ul>{unit.sources!.map(source=><li key={source.url}><a href={source.url} target="_blank" rel="noreferrer">{source.title}</a> — {source.publisher}{source.published_date?` (${source.published_date})`:""}</li>)}</ul></section>}
    {questions.length>0&&<section className="unit-assessment"><h5>Unit knowledge check</h5><p>Select one answer for each question. Feedback and explanations are shown after submission.</p>
      {questions.slice().sort((a,b)=>a.question_order-b.question_order).map((q,i)=><fieldset key={q.id} disabled={!!result}><legend>{i+1}. {q.prompt}</legend>{(Array.isArray(q.options)?q.options:[]).map(option=><label key={option.key}><input type="radio" name={q.id} value={option.key} checked={answers[q.id]===option.key} onChange={()=>setAnswers(v=>({...v,[q.id]:option.key}))}/><span><b>{option.key}.</b> {option.text}</span></label>)}
        {result&&<div className={result.feedback.find(f=>f.question_id===q.id)?.correct?"unit-answer-correct":"unit-answer-incorrect"}>{result.feedback.find(f=>f.question_id===q.id)?.correct?"Correct":"Not quite"} — Correct answer: {result.feedback.find(f=>f.question_id===q.id)?.correct_option}<p>{result.feedback.find(f=>f.question_id===q.id)?.explanation}</p></div>}
      </fieldset>)}
      {error&&<p className="form-error">{error}</p>}
      {!result&&<button className="button" disabled={busy||questions.length===0||questions.some(q=>!answers[q.id])} onClick={submit}>{busy?"Submitting…":"Submit unit assessment"}</button>}
      {result&&<div className="unit-assessment-result"><b>{result.passed?"Unit assessment passed":"Keep practising"}</b><strong>{result.score}%</strong><span>{result.correct_count} of {result.question_count} correct</span></div>}
    </section>}
  </article>;
}
