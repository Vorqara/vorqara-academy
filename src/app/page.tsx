"use client";

import { ArrowRight, BookOpen, BriefcaseBusiness, Building2, ChevronRight, GraduationCap, ShieldCheck, Users, Zap } from "lucide-react";
import { useState } from "react";

const divisions = [
  { icon: BriefcaseBusiness, number: "01", title: "Sales Academy", text: "Product positioning, discovery, qualification, value articulation, commercial conversations and solution selling." },
  { icon: Zap, number: "02", title: "Sales Technical Academy", text: "Technical discovery, solution design, product demonstrations, integrations and pre-sales excellence." },
  { icon: ShieldCheck, number: "03", title: "Technical Academy", text: "Implementation, configuration, administration, operations, troubleshooting and advanced architecture." },
  { icon: Users, number: "04", title: "Partner Academy", text: "Structured enablement and role-based learning paths for authorised channel partners." },
  { icon: Building2, number: "05", title: "MSP Academy", text: "A dedicated pathway for managed service providers to develop and track team capability." },
  { icon: GraduationCap, number: "06", title: "Corporate Academy", text: "Organisational learning programmes, employee development and workforce capability reporting." },
];

const products = [
  ["FL", "Vorqara Flock", "Endpoint security"],
  ["EN", "Vorqara Entry", "Identity & access management"],
  ["KB", "Vorqara Keybox", "Privileged access management"],
  ["FG", "Vorqara Forge", "Application & code security"],
  ["BC", "Vorqara Beacon", "Detection & security operations"],
  ["SP", "Vorqara Spark", "AI & security intelligence"],
];

const outcomes = ["Role-specific learning journeys", "Product-aligned curricula", "Practical labs and assessments", "Independent role-based credentials", "Partner and MSP team enablement", "Enterprise learning programmes"];

export default function Home() {
  const [mobileOpen, setMobileOpen] = useState(false);
  return <main>
    <header className="site-header">
      <a className="wordmark" href="/" aria-label="Vorqara Academy home"><img src="/brand/vorqara-logo-horizontal-dark.svg" alt="Vorqara" width="188" height="44"/><span className="academy-word">ACADEMY</span></a>
      <button className="mobile-menu" onClick={() => setMobileOpen(!mobileOpen)} aria-label="Toggle navigation">☰</button>
      <nav className={mobileOpen ? "main-nav open" : "main-nav"}>
        <a href="/catalog">Explore learning</a><a href="#products">Product paths</a><a href="/partners">Partners & MSPs</a><a href="/organization">Team workspace</a><a href="/events">Academy Live</a><a href="/instructor">Teach at Vorqara</a>
        <a href="/login">Sign in</a><a className="button button-small" href="/register">Join Academy</a>
      </nav>
    </header>

    <section className="hero-wrap">
      <div className="hero-grid">
        <div className="hero-copy">
          <div className="overline"><span className="pulse-dot"/> THE VORQARA LEARNING ECOSYSTEM</div>
          <h1>Build expertise.<br/><em>Prove capability.</em></h1>
          <p>Professional learning and certification for the people who sell, design, deploy and operate cybersecurity solutions. One academy, with pathways built around real-world roles.</p>
          <div className="hero-ctas"><a className="button" href="/catalog">Explore learning pathways <ArrowRight size={16}/></a><a className="text-link" href="/partners">For partners and MSPs <ChevronRight size={16}/></a></div>
          <div className="hero-proof"><span><b>01</b> Learn by role</span><span><b>02</b> Build product skill</span><span><b>03</b> Earn credentials</span></div>
        </div>
        <div className="hero-art" aria-label="Vorqara Academy learning ecosystem illustration">
          <div className="orbit orbit-one"/><div className="orbit orbit-two"/><div className="orbit orbit-three"/>
          <div className="core-card"><span className="core-mark">V</span><strong>VORQARA</strong><small>ACADEMY</small><div className="core-line"/></div>
          <div className="orbit-tag tag-a"><BookOpen size={16}/> LEARN</div><div className="orbit-tag tag-b"><ShieldCheck size={16}/> CERTIFY</div><div className="orbit-tag tag-c"><Users size={16}/> ENABLE</div>
          <div className="hero-caption">Knowledge that moves<br/>the whole ecosystem forward.</div>
        </div>
      </div>
      <div className="hero-bottom"><span>SALES</span><i/><span>PRE-SALES</span><i/><span>TECHNICAL</span><i/><span>PARTNER</span><i/><span>ENTERPRISE</span></div>
    </section>

    <section className="section-block intro-block">
      <div className="section-label">A DIFFERENT KIND OF CYBERSECURITY ACADEMY</div>
      <div className="intro-layout"><h2>Not just technical training.<br/><span>Capability for every role.</span></h2><p>Great cybersecurity outcomes depend on more than engineers. Sales teams must understand value. Pre-sales teams must design with confidence. Technical teams must deliver securely. Partners and enterprises must scale skills consistently.</p></div>
    </section>

    <section className="section-block pathway-section" id="pathways">
      <div className="section-heading"><div><div className="section-label">SEVEN LEARNING DIVISIONS</div><h2>Choose your pathway.</h2></div><a className="arrow-link" href="/catalog">View learning catalogue <ArrowRight size={16}/></a></div>
      <div className="pathway-grid">{divisions.map(({icon:Icon,number,title,text})=><article className="pathway-card" key={number}><div className="pathway-top"><span>{number}</span><Icon size={21}/></div><h3>{title}</h3><p>{text}</p><a href="/catalog">Explore pathway <ArrowRight size={14}/></a></article>)}</div>
    </section>

    <section className="product-section section-block" id="products">
      <div className="section-heading"><div><div className="section-label">THE VORQARA PORTFOLIO</div><h2>One product. Three perspectives.</h2><p className="muted">Dedicated Sales, Sales Technical and Technical curricula across all six products.</p></div><span className="portfolio-count">06 <small>PRODUCTS</small></span></div>
      <div className="product-grid">{products.map(([code,name,category])=><a className="product-tile" href="/catalog" key={code}><span className="product-code">{code}</span><span className="product-name">{name}<small>{category}</small></span><ArrowRight size={17}/></a>)}</div>
      <div className="three-pillars"><div><b>01 / SALES</b><span>Position, qualify and grow.</span></div><div><b>02 / SALES TECHNICAL</b><span>Discover, design and demonstrate.</span></div><div><b>03 / TECHNICAL</b><span>Deploy, operate and optimise.</span></div></div>
    </section>

    <section className="section-block outcomes-section">
      <div><div className="section-label">LEARNING THAT LEADS SOMEWHERE</div><h2>From first lesson<br/>to proven expertise.</h2><p className="muted">A structured journey that connects learning, practical capability and independently earned credentials.</p><a className="button" href="/catalog">Explore the curriculum <ArrowRight size={16}/></a></div>
      <div className="outcome-list">{outcomes.map((o,i)=><div key={o}><span>0{i+1}</span>{o}<ShieldCheck size={17}/></div>)}</div>
    </section>

    <section className="partner-cta"><div className="section-label">FOR ORGANISATIONS THAT BUILD CAPABILITY AT SCALE</div><h2>Train your people.<br/><em>Strengthen your delivery.</em></h2><p>Partner, MSP and enterprise programmes are designed for team enrolment, bulk training and exam vouchers, employee allocation, progress visibility and certification tracking.</p><a className="button button-light" href="/partners">Explore organisation enablement <ArrowRight size={16}/></a></section>
    <footer className="site-footer"><a className="wordmark" href="/" aria-label="Vorqara Academy home"><img src="/brand/vorqara-logo-horizontal-dark.svg" alt="Vorqara" width="188" height="44"/><span className="academy-word">ACADEMY</span></a><div>Part of Vorqara Technologies Limited</div><div>Learn. Enable. Certify.</div><small>© {new Date().getFullYear()} Vorqara Technologies Limited</small></footer>
  </main>;
}
