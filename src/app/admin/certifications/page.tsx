"use client";
import {useCallback,useEffect,useMemo,useState} from "react";
import Link from "next/link";
import {useRouter} from "next/navigation";

type Programme={id:string;credential_code:string;title:string;level:string;product:string;is_published:boolean;total_questions:number;technical_reviewed:number;owner_approved:number;sme_approved:number;release_approved:number;needs_revision:number};
type Question={id:string;prompt:string;options:string[];answer_key:string;explanation:string;domain:string;difficulty:string;review_status:string;technical_review_status:string;owner_approval_status:string;sme_validation_status:string;sme_reviewer_name:string|null;sme_review_reference:string|null;review_notes:string|null};
const emptyQuestion=(q:Question)=>({...q,options:[...q.options]});
export default function CertificationReviewPage(){
 const router=useRouter();
 const [programmes,setProgrammes]=useState<Programme[]>([]);
 const [selected,setSelected]=useState("");
 const [questions,setQuestions]=useState<Question[]>([]);
 const [questionId,setQuestionId]=useState("");
 const [question,setQuestion]=useState<Question|null>(null);
 const [filter,setFilter]=useState("all");
 const [search,setSearch]=useState("");
 const [technical,setTechnical]=useState("pending");
 const [owner,setOwner]=useState("pending");
 const [sme,setSme]=useState("pending");
 const [smeName,setSmeName]=useState("");
 const [smeReference,setSmeReference]=useState("");
 const [notes,setNotes]=useState("");
 const [busy,setBusy]=useState(false);
 const [error,setError]=useState("");
 const [notice,setNotice]=useState("");
 const [editPrompt,setEditPrompt]=useState("");
 const [editOptions,setEditOptions]=useState<string[]>(["","","",""]);
 const [editAnswer,setEditAnswer]=useState("A");
 const [editExplanation,setEditExplanation]=useState("");
 const [editDomain,setEditDomain]=useState("technical");
 const [editDifficulty,setEditDifficulty]=useState("associate");
 const [editing,setEditing]=useState(false);
 const [importJson,setImportJson]=useState("");
 const [importFileName,setImportFileName]=useState("");
 const selectedProgramme=programmes.find(p=>p.id===selected)||null;
 const loadProgrammes=useCallback(async()=>{
  const r=await fetch("/api/admin/certifications");if(r.status===401){router.replace("/login");return}
  if(r.status===403){setError("Academy administrator access required.");return}
  const d=await r.json();if(!r.ok)throw Error(d.error);setProgrammes(d.programmes||[]);
 },[router]);
 const loadQuestions=useCallback(async(id:string)=>{
  const r=await fetch("/api/admin/certifications?program_id="+encodeURIComponent(id));const d=await r.json();
  if(!r.ok)throw Error(d.error);setQuestions(d.questions||[]);
 },[]);
 useEffect(()=>{loadProgrammes().catch(e=>setError(e.message||"Unable to load review queue."))},[loadProgrammes]);
 useEffect(()=>{if(selected){loadQuestions(selected).catch(e=>setError(e.message||"Unable to load questions."));}else setQuestions([])},[selected,loadQuestions]);
 useEffect(()=>{
  if(!question){setEditing(false);return}
  setTechnical(question.technical_review_status);setOwner(question.owner_approval_status);setSme(question.sme_validation_status);
  setSmeName(question.sme_reviewer_name||"");setSmeReference(question.sme_review_reference||"");setNotes(question.review_notes||"");
  setEditPrompt(question.prompt);setEditOptions([...question.options]);setEditAnswer(question.answer_key);
  setEditExplanation(question.explanation);setEditDomain(question.domain);setEditDifficulty(question.difficulty);setEditing(false);
 },[question]);
 const visible=useMemo(()=>questions.filter(q=>(filter==="all"||q.review_status===filter||q.technical_review_status===filter||q.owner_approval_status===filter||q.sme_validation_status===filter)&&(!search||q.prompt.toLowerCase().includes(search.toLowerCase()))),[questions,filter,search]);
 function chooseQuestion(q:Question){setQuestionId(q.id);setQuestion(emptyQuestion(q));setError("");setNotice("")}
 async function refresh(){await loadProgrammes();if(selected)await loadQuestions(selected);if(questionId){const r=await fetch("/api/admin/certifications?program_id="+encodeURIComponent(selected));const d=await r.json();const q=(d.questions||[]).find((x:Question)=>x.id===questionId);setQuestion(q?emptyQuestion(q):null)}}
 async function saveReview(){
  if(!question)return;setBusy(true);setError("");setNotice("");
  try{const r=await fetch("/api/admin/certifications",{method:"PATCH",headers:{"Content-Type":"application/json"},body:JSON.stringify({question_id:question.id,technical_review_status:technical,owner_approval_status:owner,sme_validation_status:sme,sme_reviewer_name:smeName,sme_review_reference:smeReference,review_notes:notes})});const d=await r.json();if(!r.ok)throw Error(d.error);setNotice("Review decision saved and audit logged.");await refresh()}
  catch(e){setError(e instanceof Error?e.message:"Unable to save review.")}finally{setBusy(false)}
 }
 async function saveQuestion(){
  if(!question)return;setBusy(true);setError("");setNotice("");
  try{const r=await fetch("/api/admin/certifications",{method:"PUT",headers:{"Content-Type":"application/json"},body:JSON.stringify({question_id:question.id,prompt:editPrompt,options:editOptions,answer_key:editAnswer,explanation:editExplanation,domain:editDomain,difficulty:editDifficulty})});const d=await r.json();if(!r.ok)throw Error(d.error);setNotice("Question updated. All prior review approvals were reset; it must go through the review process again.");setEditing(false);await refresh()}
  catch(e){setError(e instanceof Error?e.message:"Unable to update question.")}finally{setBusy(false)}
 }
 async function loadImportFile(event:React.ChangeEvent<HTMLInputElement>){
  const file=event.target.files?.[0];if(!file)return;
  setError("");setNotice("");
  try{
   if(file.size>2*1024*1024)throw Error("Certification bank JSON must be 2 MB or smaller.");
   const text=await file.text();const parsed=JSON.parse(text);const batch=Array.isArray(parsed)?parsed:parsed?.questions;
   if(!Array.isArray(batch)||batch.length<1||batch.length>200)throw Error("The selected file must contain between 1 and 200 questions.");
   if(!Array.isArray(parsed)&&parsed?.programme){
    if(parsed.programme.code!==selectedProgramme?.credential_code)throw Error("This file is for "+parsed.programme.code+"; select the matching programme before importing.");
    if(parsed.programme.id&&parsed.programme.id!==selectedProgramme?.id)throw Error("The JSON bank programme ID does not match the selected catalogue record.");
    if(parsed.programme.level!==selectedProgramme?.level)throw Error("The bank difficulty does not match the selected programme.");
    if(parsed.programme.product!==selectedProgramme?.product)throw Error("The bank product does not match the selected programme.");
   }
   setImportJson(text);setImportFileName(file.name);setNotice("Loaded "+file.name+" ("+batch.length+" questions). Review the selected programme and batch before importing.");
  }catch(e){setImportJson("");setImportFileName("");setError(e instanceof Error?e.message:"Unable to read certification bank JSON.");}
  finally{event.target.value="";}
 }
 async function importQuestions(){
  if(!selected)return;setBusy(true);setError("");setNotice("");
  try{const parsed=JSON.parse(importJson);const batch=Array.isArray(parsed)?parsed:parsed?.questions;if(!Array.isArray(batch))throw Error("The import file must contain a JSON array or a question-bank object with a questions array.");const r=await fetch("/api/admin/certifications/import",{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify({program_id:selected,questions:batch,programme:Array.isArray(parsed)?null:parsed?.programme||null})});const d=await r.json();if(!r.ok)throw Error(d.error);setNotice(`${d.result.imported} questions imported as drafts. No review approvals were applied.`);setImportJson("");setImportFileName("");await refresh()}
  catch(e){setError(e instanceof Error?e.message:"Unable to import question batch.")}finally{setBusy(false)}
 }
 async function bulkOwnerDecision(status:"approved"|"rejected"){
  if(!selectedProgramme)return;
  const pending=questions.filter(q=>q.technical_review_status==="passed"&&q.owner_approval_status==="pending").length;
  if(!pending){setError("There are no technically reviewed questions awaiting owner decision.");return}
  const confirmation=status==="approved"?"Approve all "+pending+" technically reviewed questions for "+selectedProgramme.credential_code+"?":"Reject all "+pending+" technically reviewed questions for "+selectedProgramme.credential_code+"?";
  if(!window.confirm(confirmation))return;
  const decisionNotes=window.prompt("Record the owner decision rationale (at least 10 characters):");
  if(!decisionNotes||decisionNotes.trim().length<10)return;
  setBusy(true);setError("");setNotice("");
  try{const r=await fetch("/api/admin/certifications/owner-approval",{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify({program_id:selected,status,notes:decisionNotes})});const d=await r.json();if(!r.ok)throw Error(d.error);setNotice("Owner decision recorded for "+d.result.questions_updated+" questions. Independent SME validation remains a separate gate.");await refresh()}
  catch(e){setError(e instanceof Error?e.message:"Unable to save bulk owner decision.")}finally{setBusy(false)}
 }
 async function publish(published:boolean){
  if(!selectedProgramme)return;const warning=published?"Publish this certification programme? Only questions with technical review, owner approval and recorded SME validation count toward the 200-question gate.":"Unpublish this certification programme?";
  if(!window.confirm(warning))return;setBusy(true);setError("");setNotice("");
  try{const r=await fetch("/api/admin/certifications",{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify({program_id:selected,published})});const d=await r.json();if(!r.ok)throw Error(d.error);setNotice(published?"Programme published.":"Programme unpublished.");await refresh()}
  catch(e){setError(e instanceof Error?e.message:"Unable to change publication status.")}finally{setBusy(false)}
 }
 const stats=selectedProgramme?[
  ["Questions",selectedProgramme.total_questions],["Technical review passed",selectedProgramme.technical_reviewed],
  ["Owner approved",selectedProgramme.owner_approved],["SME validated",selectedProgramme.sme_approved],
  ["Release approved",selectedProgramme.release_approved]
 ]:[];
 return <main className="admin-shell cert-review-shell">
  <header className="dash-header"><Link href="/" className="auth-logo"><img src="/brand/vorqara-logo-horizontal-dark.svg" width="155" alt="Vorqara"/><b>ACADEMY</b></Link><nav><Link href="/admin">Administration</Link><Link href="/admin/events">Academy Live</Link><Link href="/dashboard">Learner workspace</Link></nav></header>
  <section className="admin-intro"><div className="section-label">ACADEMY CONTROL CENTRE</div><h1>Professional certification review</h1><p>Manage the 18 product certification banks. Technical review, owner approval and independent SME validation are recorded separately. Nothing is published automatically.</p></section>
  {error&&<div className="form-error">{error}</div>}{notice&&<div className="admin-success">{notice}</div>}
  <section className="cert-review-layout">
   <aside className="cert-programme-list"><h2>18 certification programmes</h2><p>Select a programme to inspect its question bank and review status.</p>
    {programmes.map(p=><button key={p.id} className={selected===p.id?"selected":""} onClick={()=>{setSelected(p.id);setQuestion(null);setQuestionId("");setFilter("all")}}>
      <span className="cert-programme-top"><b>{p.credential_code}</b><em className={p.is_published?"published":""}>{p.is_published?"Published":"Draft"}</em></span>
      <strong>{p.product} · {p.level}</strong><small>{p.total_questions} questions · {p.release_approved} fully approved</small>
    </button>)}
   </aside>
   <section className="cert-review-main">
    {!selectedProgramme?<div className="empty-state"><h3>Select a certification programme</h3><p>The review workspace will show the question bank, technical review, owner approval and SME validation controls.</p></div>:<>
     <div className="cert-review-heading"><div><div className="section-label">{selectedProgramme.credential_code} · {selectedProgramme.product}</div><h2>{selectedProgramme.title}</h2><p>{selectedProgramme.total_questions} questions · {selectedProgramme.release_approved} fully reviewed · {selectedProgramme.is_published?"Published":"Unpublished"}</p></div>
      <div className="cert-review-actions"><a className="secondary-button" href={"/api/admin/certifications/export?program_id="+encodeURIComponent(selected)}>Download review pack CSV</a><button className={selectedProgramme.is_published?"quiet-button":"button button-publish"} disabled={busy} onClick={()=>publish(!selectedProgramme.is_published)}>{selectedProgramme.is_published?"Unpublish programme":"Publish programme"}</button></div>
     </div>
     <div className="cert-review-stats">{stats.map(([label,value])=><article key={String(label)}><b>{value}</b><small>{label}</small></article>)}</div>
     <div className="cert-review-bank-gate"><b>Publication standard</b><span>200+ fully approved questions · 30% technical · 30% architecture · 40% scenario · 100 per sitting · 80 minutes · 80% pass · 2-year credential.</span></div>
     <div className="cert-owner-bulk"><div><b>Owner approval</b><p>{questions.filter(q=>q.technical_review_status==="passed"&&q.owner_approval_status==="pending").length} technically reviewed questions are awaiting your decision. Bulk approval does not bypass independent SME validation.</p></div><button className="button" disabled={busy||!questions.some(q=>q.technical_review_status==="passed"&&q.owner_approval_status==="pending")} onClick={()=>bulkOwnerDecision("approved")}>Owner approve all technically reviewed questions</button></div>
     <details className="cert-import-panel"><summary>Import a reviewed draft batch (JSON)</summary><p>Use this for generated question batches. Imports are limited to 200 per request, validated for unique prompts, four distinct options, a valid answer key, explanation, domain and difficulty. All imported questions start as drafts with technical, owner and SME review pending.</p><label>Choose a certification bank JSON file<input type="file" accept=".json,application/json" onChange={loadImportFile}/></label>{importFileName&&<p className="admin-hint">Loaded: {importFileName}</p>}<textarea rows={8} value={importJson} onChange={e=>{setImportJson(e.target.value);setImportFileName("");}} placeholder={'[{"prompt":"...","options":["A","B","C","D"],"answer_key":"A","explanation":"...","domain":"technical","difficulty":"associate"}]'}/><button className="button" disabled={busy||!importJson.trim()} onClick={importQuestions}>Validate and import draft questions</button></details>
     <div className="cert-review-tools"><input value={search} onChange={e=>setSearch(e.target.value)} placeholder="Search question text"/><select value={filter} onChange={e=>setFilter(e.target.value)}><option value="all">All questions</option><option value="draft">Draft</option><option value="approved">Fully approved</option><option value="rejected">Rejected</option><option value="passed">Technical review passed</option><option value="needs_revision">Needs revision</option><option value="pending">Pending review</option></select></div>
     <div className="cert-question-workspace">
      <div className="cert-question-list"><div className="cert-question-list-title">Question bank <span>{visible.length} shown / {questions.length}</span></div>
       {visible.map((q,i)=><button key={q.id} className={questionId===q.id?"selected":""} onClick={()=>chooseQuestion(q)}><b>{questions.findIndex(x=>x.id===q.id)+1}. {q.prompt.slice(0,110)}{q.prompt.length>110?"…":""}</b><span>{q.domain} · {q.difficulty}</span><small>Technical: {q.technical_review_status} · Owner: {q.owner_approval_status} · SME: {q.sme_validation_status}</small></button>)}
       {!visible.length&&<p className="muted">No questions match this filter.</p>}
      </div>
      <div className="cert-question-detail">
       {!question?<div className="empty-state"><h3>Select a question</h3><p>Review its technical accuracy, answer key, distractors and explanation.</p></div>:<>
        <div className="cert-question-detail-head"><div><div className="section-label">QUESTION REVIEW</div><h3>Question details</h3></div><button className="secondary-button" onClick={()=>setEditing(v=>!v)}>{editing?"Cancel edit":"Edit question"}</button></div>
        {editing?<div className="cert-question-edit">
          <label>Question prompt<textarea rows={5} value={editPrompt} onChange={e=>setEditPrompt(e.target.value)}/></label>
          {editOptions.map((v,i)=><label key={i}>Option {String.fromCharCode(65+i)}<textarea rows={2} value={v} onChange={e=>setEditOptions(old=>old.map((x,j)=>j===i?e.target.value:x))}/></label>)}
          <div className="admin-fields"><label>Correct answer<select value={editAnswer} onChange={e=>setEditAnswer(e.target.value)}>{["A","B","C","D"].map(x=><option key={x}>{x}</option>)}</select></label><label>Domain<select value={editDomain} onChange={e=>setEditDomain(e.target.value)}><option value="technical">Technical / implementation</option><option value="architecture">Architecture / design</option><option value="scenario">Scenario analysis</option></select></label><label>Difficulty<select value={editDifficulty} onChange={e=>setEditDifficulty(e.target.value)}><option value="associate">Associate</option><option value="professional">Professional</option><option value="expert">Expert</option></select></label></div>
          <label>Answer explanation<textarea rows={4} value={editExplanation} onChange={e=>setEditExplanation(e.target.value)}/></label>
          <button className="button" disabled={busy} onClick={saveQuestion}>Save edits and reset review</button>
         </div>:<div className="cert-question-read">
          <h4>{question.prompt}</h4><ol type="A">{question.options.map((o,i)=><li key={i}>{o}{question.answer_key===String.fromCharCode(65+i)&&<b> · Answer key</b>}</li>)}</ol><p><b>Explanation:</b> {question.explanation}</p><small>{question.domain} · {question.difficulty} · {question.review_status}</small>
         </div>}
        <div className="cert-review-form">
         <h3>Review record</h3>
         <div className="admin-fields"><label>Technical review<select value={technical} onChange={e=>setTechnical(e.target.value)}><option value="pending">Pending</option><option value="passed">Passed</option><option value="needs_revision">Needs revision</option></select></label><label>Owner approval<select value={owner} onChange={e=>setOwner(e.target.value)}><option value="pending">Pending</option><option value="approved">Approved</option><option value="rejected">Rejected</option></select></label><label>Independent SME validation<select value={sme} onChange={e=>setSme(e.target.value)}><option value="pending">Pending</option><option value="approved">Approved</option><option value="rejected">Rejected</option></select></label></div>
         <div className="admin-fields"><label>SME reviewer name<input value={smeName} onChange={e=>setSmeName(e.target.value)} placeholder="Required if SME validation is approved"/></label><label>SME review evidence/reference<input value={smeReference} onChange={e=>setSmeReference(e.target.value)} placeholder="Review ticket, report or evidence reference"/></label></div>
         <label>Review notes<textarea rows={4} value={notes} onChange={e=>setNotes(e.target.value)} placeholder="Explain technical correctness, ambiguity, distractor quality, product alignment and any required corrections."/></label>
         <p className="cert-review-warning">A question enters the approved exam bank only when technical review has passed, the owner has approved it and independent SME validation has been recorded. Editing a question resets all three approvals.</p>
         <button className="button" disabled={busy} onClick={saveReview}>{busy?"Saving…":"Save review decision"}</button>
        </div>
       </>}
      </div>
     </div>
    </>}
   </section>
  </section>
  <footer className="dash-footer">Vorqara Academy · Certification governance and review history are audited.</footer>
 </main>;
}
