"use client";
import {useEffect,useState} from "react";
import Link from "next/link";
import {useParams} from "next/navigation";

type Question={id:string;prompt:string;options:string[];domain:string;difficulty:string};
type Attempt={attempt_id:string;deadline_at:string;duration_minutes:number;questions:Question[];attempts_consumed:number;attempts_included:number};
export default function ProfessionalCertificationExam(){
  const {id}=useParams<{id:string}>();
  const [attempt,setAttempt]=useState<Attempt|null>(null);
  const [answers,setAnswers]=useState<Record<string,string>>({});
  const [seconds,setSeconds]=useState(0);
  const [busy,setBusy]=useState(false);
  const [autoSubmitTriggered,setAutoSubmitTriggered]=useState(false);
  const [result,setResult]=useState<any>(null);
  const [error,setError]=useState("");
  async function start(){
    setBusy(true);setAutoSubmitTriggered(false);setError("");
    const response=await fetch("/api/academy/certifications/start",{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify({programId:id})});
    const data=await response.json().catch(()=>({}));
    if(!response.ok){setError(data.error||"Unable to start examination.");setBusy(false);return;}
    setAttempt(data);setSeconds(Math.max(0,Math.floor((new Date(data.deadline_at).getTime()-Date.now())/1000)));setAnswers({});setAutoSubmitTriggered(false);setBusy(false);
  }
  async function submit(){
    if(!attempt||busy||result)return;
    setBusy(true);setAutoSubmitTriggered(true);setError("");
    const response=await fetch("/api/academy/certifications/submit",{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify({attemptId:attempt.attempt_id,answers})});
    const data=await response.json().catch(()=>({}));
    if(!response.ok)setError(data.error||"Unable to submit examination.");else setResult(data);
    setBusy(false);
  }
  useEffect(()=>{if(!attempt||result||seconds<=0)return;const timer=setInterval(()=>setSeconds(s=>Math.max(0,s-1)),1000);return()=>clearInterval(timer)},[attempt,result,seconds]);
  useEffect(()=>{if(attempt&&seconds===0&&!result&&!busy&&!autoSubmitTriggered)submit()},[attempt,seconds,result,busy,autoSubmitTriggered]);
  const fmt=(n:number)=>String(Math.floor(n/60)).padStart(2,"0")+":"+String(n%60).padStart(2,"0");
  return <main className="exam-shell">
    <header className="dash-header"><Link href="/" className="auth-logo"><img src="/brand/vorqara-logo-horizontal-dark.svg" width="155" alt="Vorqara"/><b>ACADEMY</b></Link><nav><Link href="/dashboard">My workspace</Link><Link href="/certifications">Certifications</Link></nav></header>
    <section className="exam-intro"><div className="section-label">VORQARA PROFESSIONAL CERTIFICATION</div><h1>Secure certification examination</h1><p>100 randomly selected questions · 80 minutes · 80% pass mark. Your answers are graded server-side.</p></section>
    {error&&<div className="form-error">{error}</div>}
    {result?<section className="exam-result">
      <div className="section-label">PROFESSIONAL CERTIFICATION RESULT</div>
      <h2>{result.expired?"Time expired.":result.passed?"Congratulations — certification earned.":"Examination completed"}</h2>
      {!result.expired&&<><strong>{result.score}%</strong><p>Required pass mark: {result.pass_mark}%</p></>}
      <p>{result.message}</p>
      {result.passed&&result.credential_number&&<><p>Credential number: <b>{result.credential_number}</b></p><p>Valid until: {new Date(result.expires_at).toLocaleDateString()}</p><Link className="button" href={"/verify?token="+result.verification_token}>Verify credential</Link></>}
      <p><Link href="/dashboard">Return to learner workspace</Link></p>
    </section>:!attempt?<section className="exam-start-card">
      <h2>Before you begin</h2>
      <ul><li>This is a paid professional certification examination and requires an active entitlement assigned to your account.</li><li>100 questions are selected randomly from the approved question bank.</li><li>The timer is enforced by the server. Expired attempts count toward the purchased attempt allowance.</li><li>Answer keys and explanations are never sent to your browser.</li></ul>
      <button className="button" disabled={busy} onClick={start}>{busy?"Preparing examination…":"Start professional certification examination"}</button>
    </section>:<section className="exam-paper">
      <div className="exam-timer">TIME REMAINING <b>{fmt(seconds)}</b></div>
      <div className="exam-progress">Answered {Object.keys(answers).length} of {attempt.questions.length}</div>
      {attempt.questions.map((question,index)=><article className="exam-question" key={question.id}>
        <h3>{index+1}. {question.prompt}</h3><small>{question.domain.replaceAll("_"," ")} · {question.difficulty}</small>
        {question.options.map((option,i)=>{const value=String.fromCharCode(65+i);return <label key={i}><input type="radio" name={question.id} checked={answers[question.id]===value} onChange={()=>setAnswers(old=>({...old,[question.id]:value}))}/><span>{value}. {option}</span></label>})}
      </article>)}
      <button className="button" disabled={busy} onClick={submit}>{busy?"Submitting…":"Submit professional certification examination"}</button>
    </section>}
    <footer className="dash-footer">Vorqara Academy · Professional certification examinations are audited.</footer>
  </main>;
}
