const pathways = [
  { icon: "01", title: "Sales Academy", description: "Learn product positioning, customer discovery, value articulation, competitive conversations, commercial qualification and solution selling." },
  { icon: "02", title: "Sales Technical Academy", description: "Prepare pre-sales engineers and solution consultants to lead discovery, demonstrate products and shape technically sound solutions." },
  { icon: "03", title: "Technical Academy", description: "Build practical capability in deployment, configuration, administration, operations, troubleshooting and architecture." },
  { icon: "04", title: "Partner Academy", description: "Equip channel partners with structured enablement, role-based learning paths and credentials for the Vorqara portfolio." },
  { icon: "05", title: "MSP Academy", description: "Let managed service providers purchase training and examination vouchers, allocate them to staff and monitor team readiness." },
  { icon: "06", title: "Corporate Academy", description: "Give enterprise organisations a structured way to enrol employees, manage learning and report on workforce capability." },
];

const products = [
  { code: "FL", name: "Vorqara Flock", category: "Endpoint Security" },
  { code: "EN", name: "Vorqara Entry", category: "Identity & Access Management" },
  { code: "KB", name: "Vorqara Keybox", category: "Privileged Access Management" },
  { code: "FG", name: "Vorqara Forge", category: "Application & Code Security" },
  { code: "BC", name: "Vorqara Beacon", category: "Detection & Security Operations" },
  { code: "SP", name: "Vorqara Spark", category: "AI & Security Intelligence" },
];

export default function Home() {
  return (
    <main className="academy-shell">
      <header className="topbar">
        <a className="brand" href="/" aria-label="Vorqara Academy home">
          <span className="brand-mark">V</span>
          <span>VORQARA <small>ACADEMY</small></span>
        </a>
        <nav className="navlinks" aria-label="Main navigation">
          <a href="#pathways">Learning pathways</a>
          <a href="#products">Product training</a>
          <a href="#partners">Partners & MSPs</a>
          <a className="nav-cta" href="mailto:academy@vorqara.com?subject=Vorqara%20Academy%20enquiry">Enquire about training</a>
        </nav>
      </header>

      <section className="hero">
        <div className="eyebrow">The Vorqara learning & certification ecosystem</div>
        <h1>Learn. Enable.<br /><span>Certify.</span></h1>
        <p className="hero-copy">A professional enablement platform for the people who sell, demonstrate, deploy and operate the Vorqara cybersecurity ecosystem. Build capability across every role, every product and every stage of the customer journey.</p>
        <div className="hero-actions">
          <a className="primary-btn" href="#pathways">Explore learning pathways</a>
          <a className="secondary-btn" href="#partners">Partner & MSP enablement</a>
        </div>
        <div className="hero-note">
          <div><strong>Sales</strong>Product and commercial enablement</div>
          <div><strong>Pre-sales</strong>Technical positioning and demonstrations</div>
          <div><strong>Technical</strong>Practical skills and certification</div>
        </div>
      </section>

      <section className="section" id="pathways">
        <div className="section-head">
          <div>
            <div className="kicker">Role-based development</div>
            <h2>One academy. Multiple pathways.</h2>
            <p className="section-intro">Learning journeys designed around what each person needs to do: create demand, qualify opportunities, design solutions, deliver services or build deep product expertise.</p>
          </div>
        </div>
        <div className="path-grid">
          {pathways.map((item) => (
            <article className="path-card" key={item.title}>
              <div className="path-icon">{item.icon}</div>
              <h3>{item.title}</h3>
              <p>{item.description}</p>
              <span className="path-link">Learning pathway information ↗</span>
            </article>
          ))}
        </div>
      </section>

      <section className="section products" id="products">
        <div className="section-head">
          <div>
            <div className="kicker">Product-specific enablement</div>
            <h2>Six products. Clear learning journeys.</h2>
            <p className="section-intro">Each product will have dedicated Sales, Sales Technical and Technical curricula, with role-appropriate assessments and credentials.</p>
          </div>
        </div>
        <div className="product-grid">
          {products.map((product) => (
            <article className="product-card" key={product.code}>
              <div className="product-code">{product.code}</div>
              <div><strong>{product.name}</strong><span>{product.category}</span></div>
            </article>
          ))}
        </div>
      </section>

      <section className="section" id="partners">
        <div className="partner-band">
          <div>
            <div className="eyebrow">Built for channel growth</div>
            <h2>Develop your team. Scale your capability.</h2>
            <p>Partners and MSPs will be able to purchase training and examination vouchers in bulk, assign them to named employees, track progress and manage certification records from an organisation dashboard.</p>
            <a className="primary-btn" href="mailto:academy@vorqara.com?subject=Partner%20and%20MSP%20Academy">Discuss partner enablement</a>
          </div>
          <div className="partner-list">
            <div>Bulk voucher purchasing</div>
            <div>Employee registration</div>
            <div>Voucher allocation</div>
            <div>Team progress reporting</div>
            <div>Certification tracking</div>
            <div>Renewal visibility</div>
          </div>
        </div>
      </section>

      <footer className="footer">
        <div><strong>VORQARA ACADEMY</strong><br />Learn. Enable. Certify.</div>
        <div>Part of the Vorqara Technologies ecosystem.</div>
        <div>© {new Date().getFullYear()} Vorqara Technologies Limited</div>
      </footer>
    </main>
  );
}