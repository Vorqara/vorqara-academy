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
export default function CertificationsPage(){
 return <main className="inner-page">
  <header className="inner-header"><Link className="inner-brand" href="/" aria-label="Vorqara Academy home"><img src="/brand/vorqara-logo-horizontal-dark.svg" alt="Vorqara" width="170" height="40"/><span>ACADEMY</span></Link><nav><Link href="/">Home</Link><Link href="/catalog">Learning catalogue</Link><Link href="/dashboard">My workspace</Link></nav></header>
  <section className="inner-hero"><div className="section-label">VORQARA PROFESSIONAL CERTIFICATION</div><h1>Prove what<br/><em>you can do.</em></h1><p>Independent, product-specific professional examinations for engineers and security practitioners working across the Vorqara ecosystem.</p><div className="catalog-status">18 CERTIFICATION PROGRAMMES · 6 PRODUCTS · 3 LEVELS · 2-YEAR VALIDITY</div></section>
  <section className="catalog-content">
   <div className="catalog-title"><div><div className="section-label">APPROVED EXAM PRICING</div><h2>One transparent price structure.</h2><p>USD is the official list currency. Learners in Nigeria may choose an NGN equivalent at checkout, calculated from a fresh exchange-rate quote and shown before payment.</p></div></div>
   <div className="published-course-grid">{levels.map(x=><article className="published-course-card" key={x.name}><span className="track-tag">{x.attempts}</span><h3>{x.name}</h3><h2>{x.price}</h2><p>{x.detail}</p><small>Certificate validity: 2 years</small></article>)}</div>
   <div className="catalog-title product-title"><div><div className="section-label">18 PROFESSIONAL CERTIFICATIONS</div><h2>Choose your product pathway.</h2><p>Each product has Associate, Professional and Expert technical certifications. Sales and Sales Technical courses remain separate learning pathways and do not automatically confer a technical certification.</p></div></div>
   <div className="catalog-product-grid">{products.map((p)=><article key={p.name}><h3>{p.name}</h3><p>{p.area}</p><div className="track-list">{p.codes.map((c,i)=><span key={c}>{levels[i].name} · {c}</span>)}</div></article>)}</div>
   <div className="credential-note"><div><h3>Examination release is in preparation.</h3><p>Professional certification examinations are separate from free course training and course-completion badges. Each live examination will contain 100 randomised questions, have an 80-minute time limit and require an 80% pass mark. The question bank must pass technical and editorial review before an examination is opened. Payment checkout will be enabled after Paystack and the local-currency FX quote flow are configured and tested.</p><p>Associate and Professional include one attempt per purchase. Expert includes two attempts in the same purchase. Every paid seat is assigned to one learner.</p></div></div>
   <div className="catalog-title"><div><h2>Prepare before you certify.</h2><p>Individual training is free. Complete product learning paths, practise in approved labs and build your readiness before booking a professional examination.</p><Link className="button" href="/catalog">Explore free training →</Link></div></div>
  </section>
  <footer className="inner-footer"><Link href="/">Vorqara Academy</Link><span>Learn. Enable. Certify.</span><a href="mailto:academy@vorqara.com">academy@vorqara.com</a></footer>
 </main>;
}
