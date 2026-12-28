"use client";
import {useEffect,useState} from "react";
import Link from "next/link";

const products = [
  {name:"Vorqara Flock", area:"Endpoint Security", codes:["VFCA","VFCP","VFCE"]},
  {name:"Vorqara Entry", area:"Identity & Access Management", codes:["VEICA","VEICP","VEICE"]},
  {name:"Vorqara Keybox", area:"Privileged Access Management", codes:["VKPCA","VKPCP","VKPCE"]},
  {name:"Vorqara Forge", area:"Application & Code Security", codes:["VFACA","VFACP","VFACE"]},
  {name:"Vorqara Beacon", area:"Detection & Security Operations", codes:["VBSA","VBSP","VBSE"]},
  {name:"Vorqara Spark", area:"AI & Security Intelligence", codes:["VSASCA","VSASCP","VSASCE"]},
];
const levels = [
  {name:"Associate",price:"US$99",attempts:"1 attempt",detail:"Core concepts, implementation fundamentals and routine operational tasks."},
  {name:"Professional",price:"US$179",attempts:"1 attempt",detail:"Solution design, advanced configuration, integration and operational judgement."},
  {name:"Expert",price:"US$279",attempts:"2 attempts",detail:"Enterprise architecture, complex scenarios, trade-offs and advanced troubleshooting."},
];
type PublishedProgramme={id:string;product:string;title:string;level:string;credential_code:string;duration_minutes:number;question_count:number;pass_mark:number;attempts_per_purchase:number;validity_days:number;currency:string|null;price_minor:number|null};
type Entitlement={id:string;program_id:string;credential_code:string;title:string;level:string;attempts_remaining:number;attempts_included:number;status:string;expires_at:string|null};
export default function CertificationsPage(){
 const [published,setPublished]=useState<PublishedProgramme[]>([]);
 const [entitlements,setEntitlements]=useState<Entitlement[]>([]);
 const [catalogError,setCatalogError]=useState("");
 useEffect(()=>{
  fetch("/api/academy/certifications/catalog").then(async r=>{const d=await r.json();if(!r.ok)throw Error(d.error);setPublished(d.programmes||[])}).catch(e=>setCatalogError(e.message||"Unable to load published programmes."));
  fetch("/api/academy/certifications/entitlements").then(async r=>{if(!r.ok)return;const d=await r.json();setEntitlements(d.entitlements||[])}).catch(()=>{});
 },[]);
 return <main className="inner-page">
  <header className="inner-header"><Link className="inner-brand" href="/" aria-label="Vorqara Academy home"><img src="/brand/vorqara-logo-horizontal-dark.svg" alt="Vorqara" width="170" height="40"/><span>ACADEMY</span></Link><nav><Link href="/">Home</Link><Link href="/catalog">Learning catalogue</Link><Link href="/dashboard">My workspace</Link></nav></header>
  <section className="inner-hero"><div className="section-label">VORQARA PROFESSIONAL CERTIFICATION</div><h1>Prove what<br/><em>you can do.</em></h1><p>Independent, product-specific professional examinations for engineers and security practitioners working across the Vorqara ecosystem.</p><div className="catalog-status">18 CERTIFICATION PROGRAMMES · 6 PRODUCTS · 3 LEVELS · 2-YEAR VALIDITY</div></section>
  <section className="catalog-content">
   <div className="catalog-title"><div><div className="section-label">APPROVED EXAM PRICING</div><h2>One transparent price structure.</h2><p>USD is the official list currency. Learners in Nigeria may choose an NGN equivalent at checkout, calculated from a fresh exchange-rate quote and shown before payment.</p></div></div>
   <div className="published-course-grid">{levels.map(x=><article className="published-course-card" key={x.name}><span className="track-tag">{x.attempts}</span><h3>{x.name}</h3><h2>{x.price}</h2><p>{x.detail}</p><small>Certificate validity: 2 years</small></article>)}</div>
   <div className="catalog-title product-title"><div><div className="section-label">18 PROFESSIONAL CERTIFICATIONS</div><h2>Choose your product pathway.</h2><p>Each product has Associate, Professional and Expert technical certifications. Sales and Sales Technical courses remain separate learning pathways and do not automatically confer a technical certification.</p></div></div>
   <div className="catalog-product-grid">{products.map((p)=><article key={p.name}><h3>{p.name}</h3><p>{p.area}</p><div className="track-list">{p.codes.map((c,i)=><span key={c}>{levels[i].name} · {c}</span>)}</div></article>)}</div>
   <div className="catalog-title"><div><div className="section-label">OPEN EXAMINATIONS</div><h2>Published certification programmes.</h2><p>Only programmes that have passed the question-bank and release gates appear here.</p></div></div>
   {catalogError&&<div className="form-error">{catalogError}</div>}
   {published.length===0?<div className="catalog-empty">No professional certification examination is open yet. Programmes will appear here after the required question-bank review and release approval.</div>:<div className="published-course-grid">{published.map(p=>{const entitlement=entitlements.find(e=>e.program_id===p.id&&e.status==="active"&&e.attempts_remaining>0);return <article className="published-course-card" key={p.id}><span className="track-tag">{p.credential_code}</span><h3>{p.title}</h3><p>{p.product} · {p.level}</p><small>{p.question_count} questions · {p.duration_minutes} minutes · {p.pass_mark}% pass · {p.validity_days/365} years validity</small>{entitlement?<><p>{entitlement.attempts_remaining} of {entitlement.attempts_included} attempts remaining.</p><Link className="button" href={"/certification-exam/"+p.id}>Start examination</Link></>:<p>Examination access requires a paid entitlement assigned to your Academy account. Checkout will open after Paystack is configured.</p>}</article>})}</div>}
   <div className="credential-note"><div><h3>Examination release remains controlled.</h3><p>Professional certification examinations are separate from free course training and course-completion badges. Each live examination contains 100 randomised questions, an 80-minute time limit and an 80% pass mark. Every programme requires at least 200 approved questions and technical/editorial review before publication. The secure examination engine and credential verification workflow are in place; question-bank review and Paystack/FX checkout remain release gates.</p><p>Associate and Professional include one attempt per purchase. Expert includes two attempts in the same purchase. Every paid seat is assigned to one learner.</p></div></div>
   <div className="catalog-title"><div><h2>Prepare before you certify.</h2><p>Individual training is free. Complete product learning paths, practise in approved labs and build your readiness before booking a professional examination.</p><Link className="button" href="/catalog">Explore free training →</Link></div></div>
  </section>
  <footer className="inner-footer"><Link href="/">Vorqara Academy</Link><span>Learn. Enable. Certify.</span><a href="mailto:academy@vorqara.com">academy@vorqara.com</a></footer>
 </main>;
}
