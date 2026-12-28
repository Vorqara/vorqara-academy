"use client";
import { ArrowRight, BookOpen, BriefcaseBusiness, Code2, GraduationCap, ShieldCheck, Users } from "lucide-react";
import { useEffect, useState } from "react";
import Link from "next/link";

const productPaths = [
  { name:"Vorqara Flock", area:"Endpoint security", tracks:["Sales","Sales Technical","Technical"] },
  { name:"Vorqara Entry", area:"Identity & access management", tracks:["Sales","Sales Technical","Technical"] },
  { name:"Vorqara Keybox", area:"Privileged access management", tracks:["Sales","Sales Technical","Technical"] },
  { name:"Vorqara Forge", area:"Application & code security", tracks:["Sales","Sales Technical","Technical"] },
  { name:"Vorqara Beacon", area:"Detection & security operations", tracks:["Sales","Sales Technical","Technical"] },
  { name:"Vorqara Spark", area:"AI & security intelligence", tracks:["Sales","Sales Technical","Technical"] },
];
const rolePaths = [
  {icon:BriefcaseBusiness,name:"Sales",desc:"Positioning, discovery, qualification, value propositions, commercial models and objections."},
  {icon:Users,name:"Sales Technical",desc:"Technical discovery, architecture, demonstrations, integration design and pre-sales delivery."},
  {icon:Code2,name:"Technical",desc:"Deployment, configuration, administration, troubleshooting and advanced operations."},
  {icon:GraduationCap,name:"Expert pathways",desc:"Advanced, cross-product architecture and specialist capability development."},
];
type PublishedCourse={id:string;slug:string;title:string;summary:string;track:string;level:string;estimated_minutes:number;products?:{name:string;slug:string}};
export default function Catalogue(){
 const [courses,setCourses]=useState<PublishedCourse[]>([]);const [loading,setLoading]=useState(true);
 useEffect(()=>{fetch("/api/academy/courses").then(async r=>{const d=await r.json();if(r.ok)setCourses(d.courses||[])}).catch(()=>{}).finally(()=>setLoading(false))},[]);
 return <main className="inner-page"><header className="inner-header"><a className="inner-brand" href="/" aria-label="Vorqara Academy home"><img src="/brand/vorqara-logo-horizontal-dark.svg" alt="Vorqara" width="170" height="40"/><span>ACADEMY</span></a><nav><a href="/">Home</a><a href="/certifications">Professional Certification</a><a href="/labs">Practical Labs</a><a href="/foundations">Foundations</a><a href="/events">Academy Live</a><a href="/instructor">Teach at Vorqara</a><a href="/partners">Partners & MSPs</a><a href="mailto:academy@vorqara.com">Contact</a></nav></header>
 <section className="inner-hero"><div className="section-label">LEARNING CATALOGUE</div><h1>Choose what you<br/><em>want to master.</em></h1><p>Explore role-based learning structures across the Vorqara portfolio. Each product curriculum is designed around sales, sales technical and technical responsibilities.</p><div className="catalog-status">18 PUBLISHED LEARNING PATHS · FREE INDIVIDUAL TRAINING · PAID PROFESSIONAL CERTIFICATION</div></section>
 <section className="catalog-content"><div className="catalog-title"><div><div className="section-label">AVAILABLE COURSES</div><h2>Published learning paths.</h2><p>Browse the published sales, sales technical and technical pathways. Individual training is free after registration. Professional certification examinations are separate paid assessments.</p></div></div>{loading?<div className="catalog-empty">Loading published courses…</div>:courses.length?<div className="published-course-grid">{courses.map(c=><Link className="published-course-card" href={"/learn/"+c.slug} key={c.id}><span className="track-tag">{c.track.replace("_"," ")}</span><h3>{c.title}</h3><p>{c.summary}</p><div><small>{c.products?.name||"Vorqara Academy"} · {c.level} · {c.estimated_minutes} min</small><b>Open course <ArrowRight size={14}/></b></div></Link>)}</div>:<div className="catalog-empty"><b>New courses are being prepared.</b><p>Published courses will appear here after content review. Sign in to access your learner workspace.</p><Link href="/login">Sign in to Academy →</Link></div>}<div className="role-grid">{rolePaths.map(({icon:Icon,name,desc})=><article key={name}><Icon/><h3>{name}</h3><p>{desc}</p><span>Curriculum pathway <ArrowRight size={14}/></span></article>)}</div>
 <div className="catalog-title product-title"><div><div className="section-label">LEARN BY PRODUCT</div><h2>Six products. Three tracks each.</h2><p>Sales, Sales Technical and Technical learning paths will be maintained independently so credentials reflect the learner's actual role and demonstrated skills.</p></div></div>
 <div className="catalog-product-grid">{productPaths.map((p,i)=><article key={p.name}><div className="catalog-product-number">0{i+1}</div><h3>{p.name}</h3><p>{p.area}</p><div className="track-list">{p.tracks.map(t=><span key={t}>{t}</span>)}</div></article>)}</div>
 <div className="credential-note"><ShieldCheck/><div><h3>Credentials are earned, not assumed.</h3><p>Sales, Sales Technical and Technical credentials will have separate learning outcomes and assessments. Technical certification is not automatically awarded for completing a sales pathway. Professional certification is separate from course completion, uses its own paid examination seat and awards an independently verifiable credential. Payment checkout will be enabled after Paystack configuration. <Link href="/certifications">View professional certification pathways and approved prices →</Link></p></div></div>
 </section><footer className="inner-footer"><a href="/">Vorqara Academy</a><span>Learn. Enable. Certify.</span><a href="mailto:academy@vorqara.com">academy@vorqara.com</a></footer></main>
}
