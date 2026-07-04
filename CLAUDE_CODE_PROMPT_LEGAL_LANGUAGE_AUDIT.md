# Claude Code Prompt — Research Publisher Reframe & Liability Hardening

**Priority:** CRITICAL — must land before `vercel deploy`
**Phase:** Integrate into Phase 4 execution (Phase 4a, blocking)
**Scope:** Reframe Body Signals as an independent research digest, sweep directive and clinical language, create legal + editorial + corrections infrastructure, enforce primary-source linking discipline, label evidence grades as editorial judgment
**Not in scope:** Content rewrites of condition descriptions, new features, route changes beyond the legal/editorial pages

---

## Why this matters

Body Signals has been built as if it were a health education publisher. That framing is legally weaker than what the site actually does. Structurally, Body Signals is a **research digest**: it reads published health research, summarizes it in plain language for Canadian and US readers, assigns editorial evidence ratings, and links users to qualified providers for anything consequential. That activity is journalism, not medicine.

Reframing the site as an **independent research digest / research publisher** is the single highest-leverage legal move available before launch. It shifts the liability category from *high-exposure* (looks like practising medicine → state licensing boards, medical liability, punitive damages possible) to *low-exposure* (looks like science journalism → defamation and negligent publication standards, generally insurable, much higher bar for damages).

The closest existing commercial analog is **Examine.com**, which has operated as an independent nutrition and supplement research digest for 10+ years without ever being sued into oblivion. Their structural moves are the model this prompt implements.

The legal posture we are defending:

1. **Body Signals is an independent research digest / research publisher.** It is not a medical site, not a healthcare provider, not a telehealth service, not a health education service.
2. **We summarize and translate published research.** We do not originate medical claims. Every substantive claim links to a primary source.
3. **Evidence grades are editorial judgment by Body Signals editors**, not assertions of the underlying sources. Methodology is published.
4. **No practitioner-patient, doctor-patient, or therapist-client relationship** is created by using the site.
5. **All liability is disclaimed** to the maximum extent permitted by law in both jurisdictions.
6. **Users are always directed to qualified providers** for anything consequential.
7. **Editorial independence is publicly defended** through a published editorial policy, a corrections log, and visible separation of commercial relationships from content decisions.

This prompt does eight things:

1. Purges "medical site" and "health education publisher" framing site-wide and replaces with **research digest / research publisher** framing
2. Sweeps directive and prescriptive language from content ("you should" → "research suggests")
3. Creates five legal and editorial pages: `/terms`, `/privacy`, `/disclaimer`, `/editorial`, `/corrections`
4. Rewrites the `/methodology` page to be technical, long, and protective
5. Enforces a **primary source linking discipline**: every substantive claim links to its source
6. Labels all evidence grades as **editorial judgment by Body Signals editors**, not as source-derived
7. Adds a site-wide "what we are and are not" statement to homepage, about, and footer
8. Commits the research-publisher framing to `CLAUDE.md`, `README.md`, and `docs/CONTENT_STANDARDS.md` so future contributions preserve it

---

## Track L1 — Language sweep (find-replace with judgment)

### L1.1 — Forbidden phrases

Run these greps across the entire repo and fix every hit. Some need manual judgment; none can be left as-is.

```bash
# Framing — these must return 0 hits after the sweep
rg -i "medical site" .
rg -i "medical information site" .
rg -i "medical information" app/ components/ lib/data/ README.md CLAUDE.md docs/
rg -i "health advice" .
rg -i "health education publisher" .      # this is the old framing — remove
rg -i "health education site" .           # ditto
rg -i "we are a health" .

# Directive and prescriptive language
rg -i "we recommend" app/ components/ lib/data/
rg -i "you should (take|use|try|start|stop)" lib/data/
rg -i "this will (help|cure|treat|fix|solve)" lib/data/
rg -i "guaranteed" lib/data/
rg -i "proven to (cure|treat|heal)" lib/data/
rg -i "medical advice" app/ components/ | rg -v "not medical advice"
rg -i "(studies?|research|evidence|experts?) (show|suggest|indicate|agree|demonstrate)" lib/data/
```

The last grep is the expanded "studies show" catch from Phase 4 enhancements. Expect 0 hits after sweep.

### L1.2 — Replacement guide (canonical)

| Avoid | Prefer |
|---|---|
| "medical site" / "medical information site" / "health information site" | "independent research digest" / "research publisher" / "evidence-based research summaries" |
| "health education publisher" / "health education site" (the old framing) | "independent research digest for Canadian and US readers" |
| "health advice" / "medical advice" (outside disclaimers) | "research summaries" / "published research" / "general information drawn from peer-reviewed research" |
| "we recommend" | "the research suggests" / "studies have evaluated" / "peer-reviewed evidence points to" |
| "you should [do X]" | "research suggests [X] may help" / "some people find" / "published studies have examined" |
| "this will cure / treat / fix" | "has been studied for" / "associated with improvement in" / "evaluated in research for" |
| "medical advice" (outside disclaimers) | "research summaries" / "published evidence" |
| "diagnose yourself" | "understand what the research says about this" |
| "treatment" (when referring to self-care) | "intervention studied" / "approach evaluated in research" |
| "patient" (in general narration) | "person" / "reader" / "people with [condition]" |
| "prescribe" (when not referring to a physician) | no replacement — should only appear in reference to actual physicians |
| "cure" | "research on managing" / "evaluated for reducing symptoms of" |
| "guaranteed" / "always works" | "commonly studied" / "well-researched" |
| "doctor's orders" / directive phrasing | "discussed with your physician" |
| "studies show" / "research shows" / "evidence shows" | "[specific study] found" (with citation) / "a 2022 trial reported" |
| "experts agree" | "[specific body or author] stated" (with citation) |

### L1.3 — Places that are known offenders (verify and fix)

Claude Code should grep these paths explicitly and apply the replacement guide:

- `README.md` — any self-description of the project
- `CLAUDE.md` — the project context file, especially any self-description
- `docs/CONTENT_STANDARDS.md` — voice and terminology rules
- `docs/BRAND_VOICE.md` — if it exists after Phase 4b, verify it aligns with research-publisher framing
- `app/about/page.tsx` — site description
- `app/page.tsx` — homepage hero and sections
- `components/home/Hero.tsx` — homepage tagline area
- `lib/data/conditions.ts` — condition descriptions and firstSteps
- `lib/data/sleep.ts` — intervention descriptions
- `lib/data/adhd.ts` — system descriptions
- `lib/data/movement.ts` — program descriptions
- `app/providers/page.tsx` — provider page narrative

### L1.4 — Accepted words that stay

These are fine and should not be purged:

- "Medical disclaimer" as a heading label — industry-standard phrase
- "Not medical advice" inside disclaimers — this is the explicit disclaimer we want
- "Consult a physician" / "consult a qualified provider" — this is what we want users to do
- "Condition" as a noun — correct word
- "Symptom" — correct
- "Evidence" / "evidence-based" — core positioning
- "Research" / "study" / "clinical trial" / "systematic review" / "meta-analysis" — factual references
- "Peer-reviewed" — protective framing

The goal is not to strip all clinical vocabulary. The goal is to stop sounding like we are practising medicine, and start sounding like we are summarizing research.

---

## Track L2 — Legal + editorial pages

Five new routes, all static, all linked from the footer.

### L2.1 — `/terms` (`app/terms/page.tsx`)

New page, server component, matches site theme (slate-900, amber accent). Content sections:

1. **Acceptance of terms** — using the site means accepting these terms.
2. **Nature of the service** — explicit framing:
   > "Body Signals is an independent research digest and publisher. We summarize published health research in plain language for Canadian and US readers. Body Signals is not a healthcare provider, does not practise medicine, and does not provide medical advice, diagnosis, or treatment. We are a publisher, not a clinical service."
3. **No practitioner-patient relationship** — explicit:
   > "No practitioner-patient, doctor-patient, or therapist-client relationship is created by use of this site."
4. **Not a substitute for professional care** — explicit:
   > "Content on Body Signals is a research summary, not clinical guidance. It is not a substitute for consultation with qualified healthcare professionals. Always seek the advice of a physician or other qualified provider with any questions you may have regarding a medical condition."
5. **Emergencies** — "If you think you may have a medical emergency, call 911 (Canada and US) immediately."
6. **No warranty** — content provided "as is" without warranty of any kind, express or implied, including fitness for a particular purpose. Research summaries are editorial translations and may contain errors or become outdated as evidence evolves.
7. **Limitation of liability** — to the maximum extent permitted by law, Body Signals, its operators, editors, and contributors are not liable for any direct, indirect, incidental, consequential, or special damages arising from use of the site or reliance on its research summaries.
8. **Indemnification** — users agree to indemnify Body Signals against claims arising from their use of the site.
9. **External links disclaimer** — links to primary sources, third-party sites, telehealth services, labs, and practitioners are for convenience and transparency only; Body Signals does not control and is not responsible for third-party content or services.
10. **Referral disclosure** — if Body Signals has a commercial relationship with a linked service, that relationship is disclosed at the link and on `/disclosures`. (Placeholder today, real disclosures land with Phase 5 referral scaffolding.)
11. **Editorial independence** — evidence grades and content decisions are editorial judgments by Body Signals editors. Commercial relationships do not influence ratings.
12. **Changes to terms** — right to update terms with notice via the site.
13. **Governing law** — Ontario, Canada for Canadian users; state of user's residence for US users; disputes resolved by binding arbitration where permitted.
14. **Contact** — `corrections@bodysignals.org`, `editorial@bodysignals.org`, `privacy@bodysignals.org`.

Use plain-language section headings. Dense legalese increases liability, not decreases it, because courts disfavour unconscionable terms.

### L2.2 — `/privacy` (`app/privacy/page.tsx`)

PIPEDA-compliant and GDPR-adjacent-friendly. Sections:

1. **What we collect** — nothing by default; optional email if submitted via FeedbackWidget; anonymized analytics (if Plausible/Fathom is installed).
2. **What we don't collect** — no accounts, no personalization, no health data, no cross-site tracking, no third-party advertising pixels.
3. **How we use it** — feedback emails used only to respond and improve content; analytics used only to understand site traffic.
4. **Who we share it with** — nobody, except service providers (analytics platform, email host) under their own privacy terms.
5. **How long we keep it** — feedback emails retained 12 months then deleted; analytics per the analytics provider's retention.
6. **Your rights** — PIPEDA rights (access, correction, withdrawal of consent) and how to exercise them.
7. **Children** — site is not directed at children under 13 (US COPPA); do not submit feedback if you are under 18.
8. **Cookies** — minimal to none; if analytics uses cookies, disclosed here.
9. **Contact** — `privacy@bodysignals.org`.
10. **Changes** — how policy updates will be communicated.

### L2.3 — `/disclaimer` (`app/disclaimer/page.tsx`)

A dedicated expansion of the disclaimer language that page-level `STANDARD_DISCLAIMER` links to. Sections:

1. **General disclaimer** — Body Signals is a research digest. We summarize published research for educational purposes. We do not offer medical advice.
2. **Not medical advice** — restate clearly.
3. **No practitioner-patient relationship** — restate clearly.
4. **Research summaries may contain errors** — explicit acknowledgment that plain-language summaries are editorial translations and may differ in nuance from the underlying research. Users are encouraged to read the primary sources linked on every page.
5. **Evidence ratings are editorial judgment** — A-F ratings are assigned by Body Signals editors using the published methodology (link to `/methodology`). They reflect our interpretation of the evidence, not the assertions of the sources themselves. Ratings may be revised as new research is published.
6. **Evidence changes** — research evolves; ratings reflect evidence at time of publication (link to page `lastUpdated`).
7. **Accuracy and corrections** — we strive for accuracy but cannot guarantee content is free of errors; submit corrections to `corrections@bodysignals.org`. All corrections are logged on `/corrections`.
8. **External links** — third-party links are for convenience and primary-source transparency; Body Signals does not endorse or take responsibility for third-party content.
9. **Individual variation** — health research generalizes; individual responses vary; always consult a qualified provider before starting or stopping any intervention.
10. **Commercial relationships** — disclosed on `/disclosures`.
11. **Crisis resources** — restate the 988 / 686868 / 911 lines with explicit Canadian/US routing.

### L2.4 — `/editorial` (`app/editorial/page.tsx`) — NEW

The editorial policy page. This is a protective document that makes our research-publisher posture real. Sections:

1. **What Body Signals is** —
   > "Body Signals is an independent research digest. We read published, peer-reviewed health research and translate it into plain-language summaries for Canadian and US readers. We are a publisher, not a healthcare provider."
2. **What Body Signals is not** — explicit list:
   - Not a medical site
   - Not a healthcare provider
   - Not a telehealth service
   - Not a diagnostic tool
   - Not a substitute for professional care
   - Not a practitioner-patient relationship
3. **Our sources** — we prioritize peer-reviewed research, systematic reviews, meta-analyses, and guidelines from established bodies (Health Canada, NIH, CDC, FDA, WHO, Cochrane). We link primary sources on every substantive claim.
4. **How we select research** — inclusion criteria (peer-reviewed publication, sample size thresholds, study design hierarchy, recency); exclusion criteria (industry-sponsored without independent replication, preprints for clinical claims, retracted studies). Published so readers can assess bias.
5. **Evidence grades (A-F) explained** — what each grade means, how they are assigned, their limitations, when they are revised. Cross-link to `/methodology` for the full technical explanation. Explicit statement that grades are editorial judgments by Body Signals editors, not the assertions of sources.
6. **Who writes and edits** — contributor bios and qualifications. At launch this may be short; it should exist. Placeholder entries are acceptable: "Currently edited by the Body Signals founding team; expanding to additional contributors in 2026."
7. **Editorial independence** — commercial relationships do not influence content, ratings, or rank ordering. The firewall is documented: if a commercial partner's evidence quality drops below a competitor's, we demote or remove the partner. Violations of this firewall are logged on `/corrections`.
8. **Corrections policy** — how corrections are handled, timeline for review (48h acknowledgment, 7 days for resolution), cross-link to `/corrections`.
9. **Review cadence** — every published page has a `lastUpdated` date. Pages are reviewed for accuracy at least annually, and flagged for re-review when significant new research is published.
10. **Complaint channel** — `editorial@bodysignals.org`. Complaints about accuracy, bias, or commercial influence.
11. **Contact** — editorial, corrections, privacy contacts.

### L2.5 — `/corrections` (`app/corrections/page.tsx`) — NEW

The corrections log. Public, timestamped, unedited except for clarity. This page does more legal work than it appears to — it proves editorial discipline and good faith.

Sections:

1. **Our corrections policy** — we correct substantive errors promptly. Corrections are logged here publicly. Minor typos may be fixed without a log entry; any correction that affects meaning is logged.
2. **How to submit a correction** — `corrections@bodysignals.org`, include the page URL, the claim in question, the correct information, and a primary source if possible. We respond within 48 hours.
3. **Corrections log** — reverse-chronological list. Each entry includes: date logged, page affected, nature of the correction, resolution, date resolved.
4. **Launch state** — at launch, log starts empty with an explicit "No corrections logged yet" note and the date the log began tracking.
5. **Editorial firewall log** — separate sub-section tracking any commercial-relationship firewall events (partner demotions, removals, or declined partnerships due to evidence-quality concerns). Starts empty.

The file should use a data structure (e.g., `lib/data/corrections.ts`) so new entries are data, not code:

```typescript
export interface CorrectionEntry {
  id: string;
  dateLogged: string;        // ISO date
  pageUrl: string;
  claimCorrected: string;    // what was wrong
  correction: string;        // what it was changed to
  reason: string;            // why the correction was made
  primarySource?: string;    // URL to the source supporting the correction
  dateResolved: string;      // ISO date
  submittedBy?: 'editor' | 'reader' | 'source-author';
}

export interface FirewallEvent {
  id: string;
  dateLogged: string;
  partnerId: string;
  event: 'demoted' | 'removed' | 'declined';
  reason: string;
}

export const CORRECTIONS: CorrectionEntry[] = [];
export const FIREWALL_EVENTS: FirewallEvent[] = [];
```

### L2.6 — Footer changes

Update site footer (likely `components/layout/Footer.tsx` — Claude Code should grep) to include:

- Links to `/terms`, `/privacy`, `/disclaimer`, `/editorial`, `/corrections`, `/methodology`, `/about`, `/contact`
- A one-line site-wide statement:
  > *"Body Signals is an independent research digest. We summarize published health research for informational purposes. Nothing on this site is medical advice. Always consult a qualified healthcare provider."*
- Copyright line: `© 2026 Body Signals. All rights reserved.`

---

## Track L3 — Page-level hardening

### L3.1 — Homepage hero copy

Grep `components/home/Hero.tsx` and `app/page.tsx` for the hero subline. Current Phase 4 subline: *"Evidence-based, built for Canadian and US readers"*. Update to reflect research-publisher positioning. Target subline:

> "An independent research digest. Plain-language summaries of published health research, built for Canadian and US readers."

Within the first scroll-view, include a visible secondary line:

> "For informational purposes only. Not medical advice."

This can be a small banner under the hero, a tagline line, or part of the hero itself. It must be visible without scrolling.

### L3.2 — About page language

Open `app/about/page.tsx` and replace the self-description. Target framing:

> **Body Signals is an independent research digest.**
>
> We read published, peer-reviewed health research and translate it into plain-language summaries for Canadian and US readers. Every substantive claim links to its primary source. Evidence grades are editorial judgments by our editors, assigned using our published methodology.
>
> **We are a research publisher, not a healthcare provider.** We do not practise medicine, diagnose conditions, prescribe treatments, or offer medical advice. For anything consequential, see a qualified practitioner.
>
> **Why we exist.** Most health content online is marketing dressed up as information. We wanted to build something closer to a research journal digest, written for people who want to understand what the evidence actually says — with visible sources, transparent methodology, and no commercial conflicts in our ratings.

Replace any language that currently implies clinical authority or "medical site" framing.

### L3.3 — Site-wide "what we are and are not" placement

Three locations must carry the explicit framing:

1. **Homepage** — within the first scroll-view (see L3.1)
2. **Footer** — the one-line site-wide statement (see L2.6)
3. **About page** — the expanded framing (see L3.2)

Optional but recommended fourth location: a small persistent badge or text line under the site logo in the header that reads **"Research digest"** or similar. This is a quiet constant reminder of the category.

---

## Track L4 — Self-description in internal docs

These files describe the project to future Claude sessions and contributors. Update them too — they are how the reframe stays durable.

### L4.1 — `CLAUDE.md`

Find any line that describes the project. Replace with:

> Body Signals is an independent research digest publishing plain-language summaries of health research for Canadian and US readers. It is a research publisher, not a healthcare provider, not a medical site, and not a health education service. All content is a research summary; none is medical advice. Every substantive claim links to a primary source. Evidence grades (A-F) are editorial judgments by Body Signals editors, assigned via the methodology published at `/methodology`. Every condition, symptom, intervention, and program page must carry an appropriate disclaimer.

### L4.2 — `README.md`

Same treatment. Reframe the project description to "independent research digest" and remove any "medical site," "health education publisher," or "health information site" framing.

### L4.3 — `docs/CONTENT_STANDARDS.md`

Add a new section titled **"Research Publisher Positioning — Mandatory Language Rules"** that:

1. Lists the replacement guide from L1.2 as canonical content standards going forward
2. Explicitly states the research-publisher framing
3. Prohibits directive voice on clinical topics
4. Requires every substantive claim to link to a primary source
5. Labels all evidence grades as editorial judgment by Body Signals editors

This makes the sweep durable — future content additions won't re-introduce the forbidden phrases, and new contributors will know the framing from the standards doc.

### L4.4 — `docs/BRAND_VOICE.md` (if it exists from Phase 4b)

If `docs/BRAND_VOICE.md` was created in Phase 4b, verify it aligns with the research-publisher reframe. The "clinical vs tactical" voice split is still valid, but both registers must be written in descriptive, not directive, voice. Clinical voice becomes "research summaries in clinical register"; tactical voice becomes "research summaries in tactical register with practical framing." Neither uses "we recommend."

---

## Track L5 — Primary source linking discipline

This is a structural protection, not a cosmetic one. Every substantive claim on a content page must link to its primary source.

### L5.1 — What counts as a substantive claim

- A numeric claim ("reduces AHI by 30%")
- A causal claim ("blue light suppresses melatonin")
- A comparative claim ("CBT-I is more effective than sleep medication for chronic insomnia")
- A guideline claim ("Health Canada recommends...")
- A safety claim ("contraindicated in...")
- Anything that a reader might reasonably cite as a fact

### L5.2 — What does not need to be linked

- Definitional statements ("GERD is a condition where...")
- Structural framing ("this section covers...")
- Voice-of-editor commentary that is clearly labelled as opinion ("in our editors' assessment...")
- Widely accepted basic physiology ("the heart pumps blood")

### L5.3 — Current state audit

Grep across all `lib/data/*.ts` files and produce a sources-coverage report:

```bash
rg -c "sources:\s*\[\s*\]" lib/data/
rg -c "sources:\s*\[" lib/data/
```

The gap between these two numbers is the backfill target. Expected: `lib/data/movement.ts` has sources populated, `lib/data/conditions.ts`, `lib/data/sleep.ts`, and `lib/data/adhd.ts` have largely empty `sources` arrays.

**Phase 4 scope:** add sources to the 10-15 highest-risk claims across all files. These are:

- Every claim on the depression, anxiety, ADHD, and eating-disorder condition pages
- Every safety warning or contraindication
- Every "studies show" variant that was rephrased in Phase 4c (already two in sleep.ts)
- Every numeric claim in `lib/data/conditions.ts`
- The mouth-tape intervention (already flagged)

**Phase 5 scope:** full backfill of the remaining ~60 records. Phase 4 should not attempt this; it's a content project.

Update `TASKS.md` with an explicit "Primary source backfill — Phase 5" bucket with record counts per file.

### L5.4 — Component support for visible citations

The existing schema supports `sources: []` arrays on records. Verify that the rendering components (`components/conditions/ConditionDetail.tsx` and equivalents for sleep, ADHD, movement) actually render the sources visibly. If they do not, add a `<SourceList>` component to each detail page template. Sources should be:

- Visible (not hidden behind a tooltip or expand)
- Clickable to the primary source URL
- Formatted consistently: author, year, publication, title, link
- Labelled "Primary sources" or "Research cited"

This is the single highest-value protective addition in Phase 4 beyond the disclaimer framing itself. Visible sources are how a research digest proves it is a research digest.

### L5.5 — Content standard for new additions

Add to `docs/CONTENT_STANDARDS.md` under the new "Research Publisher Positioning" section:

> **Primary source linking is mandatory.** Every substantive claim on a content page must include a `sources[]` entry linking to the primary source (peer-reviewed study, systematic review, guideline document, or recognized authority). Pages with no sources may not be published. Sources render visibly on the page; they are not footnotes.

---

## Track L6 — Methodology page rewrite

The `/methodology` page is one of the most protective surfaces on the site. It should be long, technical, and boring. It is not a marketing page. It is a legal and editorial document that proves we know what we're doing.

### L6.1 — Sections required

Rewrite `app/methodology/page.tsx` to include all of the following:

1. **Purpose** — what this page is and why it exists:
   > "This page documents how Body Signals selects, summarizes, rates, and updates research. It is the technical complement to our editorial policy. Readers who want to evaluate our work should start here."
2. **What Body Signals is** — restate the research-digest framing.
3. **Source selection criteria** — inclusion and exclusion rules:
   - **Included:** peer-reviewed studies, systematic reviews, meta-analyses, clinical practice guidelines from recognized bodies (Health Canada, NIH, CDC, FDA, WHO, Cochrane, NICE, provincial health authorities, Canadian medical colleges)
   - **Preferred:** systematic reviews and meta-analyses over individual trials; randomized controlled trials over observational studies; recent research over older research unless older research is foundational
   - **Excluded:** press releases, industry marketing, preprints for clinical claims, retracted studies, non-peer-reviewed blog posts, single-source claims without independent replication
4. **Source hierarchy** — ranking of source types for weight given in editorial assessment
5. **Evidence grade methodology** — how A-F grades are assigned:
   - **A:** strong and consistent evidence from multiple high-quality systematic reviews or meta-analyses; clinical guideline consensus; effect is substantial
   - **B:** good evidence from systematic reviews or multiple RCTs; clinical consensus; effect is meaningful
   - **C:** moderate evidence; some RCT support but inconsistent or limited in scale; effect may be modest
   - **D:** limited evidence; small studies, inconsistent results, or mostly observational
   - **F:** evidence is poor, contradictory, or the intervention is not supported by research
   - **Editorial judgment:** grades are assigned by Body Signals editors using this rubric. They are not the assertions of the sources themselves. Different editors applying the same rubric may reach different conclusions on borderline cases.
6. **When grades are revised** — triggers for re-review:
   - Publication of new systematic review or major RCT
   - Updated clinical guidelines from recognized bodies
   - Reader or source-author correction submitted via `/corrections`
   - Annual scheduled re-review
7. **Update cadence** — every page has a `lastUpdated` date. Pages are reviewed at least annually. Review is triggered earlier if new evidence warrants it.
8. **Limitations of our methodology** — explicit acknowledgment:
   - We are a small team; we cannot read every study
   - Plain-language summaries lose nuance compared to primary sources
   - Evidence grades are editorial judgments and can be wrong
   - Research evolves; our content may lag
   - Individual responses vary; population-level evidence does not predict individual outcomes
9. **Conflicts of interest** — commercial relationships (none at launch; will be disclosed on `/disclosures` as they are signed) and how they are firewalled from editorial decisions
10. **How to challenge our work** — `editorial@bodysignals.org` for editorial complaints, `corrections@bodysignals.org` for factual corrections

### L6.2 — Tone

This page is written in plain language but is technical and complete. It is not breezy. It is not marketing. A journalist or regulator should be able to read this page and conclude that Body Signals is a serious research publisher.

### L6.3 — Length

Expect 1500-2500 words. This is the one page where length is protective.

---

## Track L7 — Evidence grade editorial labelling

Evidence grades are the single most protective AND most exposing thing on the site. They must be clearly labelled as editorial judgment by Body Signals editors, assigned using published methodology. This framing protects us from liability when someone relies on a grade and has a bad outcome.

### L7.1 — Grade component updates

Find the component(s) that render evidence grades on content pages (likely `components/conditions/EvidenceBadge.tsx` or equivalent). Audit:

1. **Does the badge link to `/methodology`?** If not, make every evidence badge link to the methodology page. This is a one-line change per component and hugely protective.
2. **Is the badge labelled as editorial judgment?** Add a hover/tooltip or sibling text reading: *"Editorial assessment by Body Signals editors. See methodology."*
3. **Is the grade explained inline?** Each grade badge should have an associated plain-language description (e.g., "A — Strong and consistent evidence") so readers understand what the letter means without leaving the page.

### L7.2 — Page-level context

On every page that displays evidence grades, include a brief labelled explanation near the first grade shown:

> **Evidence grades are editorial judgments** made by Body Signals editors using [our published methodology](/methodology). They reflect our assessment of the research at the time of publication and may be revised as new evidence is published.

This appears once per page, near the first grade. It can be compact (one or two sentences). It is protective because it makes the editorial nature of the grade visible, not hidden.

### L7.3 — Grade scale legend on index pages

On pages that list multiple interventions/conditions with grades (`/conditions`, `/topics/sleep`, `/topics/adhd`, `/topics/movement`), add a collapsible or visible "Grade scale" legend explaining all five grades. Link to `/methodology` for the full rubric.

### L7.4 — `types/index.ts` comment

Add a JSDoc comment to the `EvidenceRating` type clarifying editorial framing for future contributors:

```typescript
/**
 * Evidence grade assigned by Body Signals editors using the published
 * methodology at /methodology. These are editorial judgments, not
 * assertions by the underlying sources. Grades may be revised as new
 * research is published. See docs/CONTENT_STANDARDS.md for the rubric.
 */
export type EvidenceRating = 'A' | 'B' | 'C' | 'D' | 'F';
```

---

## Track L8 — Corrections infrastructure

Track L2.5 creates the `/corrections` page and data files. Track L8 makes the corrections system operational.

### L8.1 — Corrections data file

Already specified in L2.5. Create `lib/data/corrections.ts` with empty `CORRECTIONS` and `FIREWALL_EVENTS` arrays and the types.

### L8.2 — Corrections component

Create `components/corrections/CorrectionsLog.tsx` that renders the `CORRECTIONS` array in reverse-chronological order. For the empty-state (launch state), display:

> "No corrections logged yet. Body Signals launched on [LAUNCH_DATE]. This log will be updated whenever a correction is made."

### L8.3 — Runbook entry

Add to `docs/RUNBOOK.md` a new section **"Handling corrections"**:

1. Receive correction via `corrections@bodysignals.org`
2. Acknowledge within 48 hours
3. Evaluate: is it substantive? (changes meaning of a claim)
4. If substantive: update the content, add a `CorrectionEntry` to `lib/data/corrections.ts`, commit with message format `fix(content): correct [claim] on [page]`
5. Respond to the submitter confirming the fix and linking to the log entry
6. If not substantive (typo only): fix without logging
7. Review log entries quarterly to spot systemic issues

### L8.4 — Editorial firewall events

Same pattern for `FIREWALL_EVENTS`. Runbook section **"Handling editorial firewall events"**:

1. If a commercial partner's evidence quality drops below a competitor's, demote or remove
2. Log the event in `FIREWALL_EVENTS`
3. Update `/disclosures` to reflect the change
4. Commit with message format `chore(firewall): demote [partner] due to [reason]`

---

## Verification

Run after L1-L8 complete and before the Phase 4 deploy gate:

```bash
# Forbidden phrases — all must return 0 hits
rg -i "medical site" .
rg -i "medical information site" .
rg -i "medical information" app/ lib/data/ components/ README.md CLAUDE.md docs/
rg -i "health advice" .
rg -i "health education publisher" .
rg -i "we cure" .
rg -i "guaranteed" lib/data/
rg -i "proven to (cure|treat|heal)" lib/data/
rg -i "(studies?|research|evidence|experts?) (show|suggest|indicate|agree|demonstrate)" lib/data/

# "We recommend" should only appear in editorial guides, not content
rg -i "we recommend" app/ components/ lib/data/

# New research-publisher framing is present
rg -n "research digest" app/about/page.tsx
rg -n "research digest" CLAUDE.md README.md
rg -n "research digest" docs/CONTENT_STANDARDS.md

# Five legal/editorial pages exist
ls app/terms/page.tsx app/privacy/page.tsx app/disclaimer/page.tsx \
   app/editorial/page.tsx app/corrections/page.tsx

# Methodology page has been substantially rewritten
wc -l app/methodology/page.tsx
# Expect ≥300 lines; this is the long, protective version

# Footer links to all legal + editorial pages
rg -n "/terms|/privacy|/disclaimer|/editorial|/corrections|/methodology" components/layout/

# Corrections data file exists with empty arrays
rg -n "export const CORRECTIONS" lib/data/corrections.ts
rg -n "export const FIREWALL_EVENTS" lib/data/corrections.ts

# Evidence badge links to methodology
rg -n 'href="/methodology"' components/

# Primary sources are visible on detail pages
rg -n "SourceList\|sources\[\]" components/conditions/ components/topics/ components/movement/

# Sources backfill metric (trending down is good)
rg -c "sources:\s*\[\s*\]" lib/data/conditions.ts lib/data/sleep.ts lib/data/adhd.ts

# Site still builds
npm run typecheck && npm run lint && npm run build
# Expect 117 pages (112 content + terms + privacy + disclaimer + editorial + corrections)
# If methodology was new, that's 118
```

Manual spot check on `npm run dev`:

1. Open every footer link; verify legal and editorial pages render and read clearly
2. Open `/about` — verify "research digest" framing is present, no "medical site" language
3. Open `/methodology` — verify it's long, technical, and explicitly labels grades as editorial judgment
4. Open `/editorial` — verify the explicit "what we are / what we are not" sections
5. Open `/corrections` — verify empty-state message renders and structure is clear
6. Open `/conditions/depression` — verify (a) disclaimer mentions research-summary framing, (b) directive language is softened, (c) primary sources are visibly linked, (d) evidence grade has editorial-judgment label and links to `/methodology`
7. Open `/topics/adhd` — same checks
8. Open homepage — verify hero reflects research-digest positioning, visible "not medical advice" line in first scroll
9. Verify header includes "Research digest" label or badge under the logo

---

## Launch gate additions

Add to `docs/DEPLOY_CHECKLIST.md`:

- [ ] `rg -i "medical site" .` returns 0 hits
- [ ] `rg -i "health education publisher" .` returns 0 hits
- [ ] `rg -i "health advice" .` returns 0 hits
- [ ] `rg -i "medical information" app/ components/ lib/data/` returns 0 hits
- [ ] `rg -n "research digest" app/about/page.tsx CLAUDE.md README.md` returns ≥3 hits
- [ ] `app/terms/page.tsx`, `app/privacy/page.tsx`, `app/disclaimer/page.tsx`, `app/editorial/page.tsx`, `app/corrections/page.tsx` all exist and render
- [ ] `app/methodology/page.tsx` exists, is ≥300 lines, and includes all 10 required sections from L6.1
- [ ] Footer contains links to Terms, Privacy, Disclaimer, Editorial, Corrections, Methodology
- [ ] About page uses "independent research digest" framing, not "medical site" or "health education publisher"
- [ ] Homepage hero reflects research-digest positioning
- [ ] Homepage includes visible "For informational purposes only. Not medical advice." within first scroll
- [ ] Every evidence badge links to `/methodology`
- [ ] Primary sources are visibly rendered on condition and topic detail pages (at least for the 10-15 highest-risk claims identified in L5.3)
- [ ] `lib/data/corrections.ts` exists with empty arrays and typed schema
- [ ] Build produces 117 or 118 static pages (112 content + 5-6 legal/editorial/methodology)

---

## What this prompt does NOT do

1. **Does not hire a lawyer.** The Terms, Privacy, Disclaimer, Editorial, and Corrections pages this prompt generates are strong defaults based on independent research publisher norms (Examine.com model), but they are NOT a substitute for legal review. Before launch, Patrick should have a Canadian lawyer (Ontario preferred, one with publishing or media experience) review the five pages. Budget: $1-3K for a 2-hour review.
2. **Does not rewrite condition content wholesale.** The condition descriptions keep their clinical register (per `docs/BRAND_VOICE.md`). This sweep only touches directive language ("you should") and the framing surfaces, not the underlying clinical narrative.
3. **Does not remove evidence ratings.** A-F ratings stay; they are protective when properly labelled as editorial judgment.
4. **Does not backfill all sources.** Phase 4 adds sources to the 10-15 highest-risk claims only. Full backfill of ~60 remaining records is a Phase 5 content project, tracked in `TASKS.md`.
5. **Does not add an age gate.** COPPA/PIPEDA exposure is handled via FeedbackWidget 18+ copy and the Privacy page.
6. **Does not weaken the brand.** The research-publisher framing is a stronger positioning, not a weaker one. Examine.com has built a premium subscription business on exactly this framing. Body Signals becomes more defensible and more differentiated by adopting it.
7. **Does not create contributor bio content.** `/editorial` can launch with a placeholder "founding team" line; real bios can be added in Phase 5 as contributors join.

---

## Post-execution: lawyer review checklist

After Claude Code finishes this pass, Patrick should take these five files to a lawyer for review:

- `app/terms/page.tsx`
- `app/privacy/page.tsx`
- `app/disclaimer/page.tsx`
- `app/editorial/page.tsx`
- `app/corrections/page.tsx`

Plus these two for additional review:

- `app/methodology/page.tsx` — is the grade methodology description legally defensible?
- `app/about/page.tsx` — does the self-description avoid regulated-profession language?

Ask the lawyer specifically about:

1. Whether the "independent research digest" framing is sufficient to move the site out of "practice of medicine" risk under Ontario's Regulated Health Professions Act and comparable US state legislation
2. Whether the limitation-of-liability clause is enforceable in Ontario and in the top 10 US states by traffic
3. Whether the arbitration clause is enforceable (Ontario courts are increasingly hostile to mandatory consumer arbitration)
4. Whether the indemnification clause is reasonable
5. Whether the Privacy page meets PIPEDA requirements for a non-data-collecting publisher
6. Whether the A-F evidence rating system, labelled as editorial judgment, creates any specific liability exposure
7. Whether the editorial firewall disclosure (publicly logging firewall events on `/corrections`) creates any unexpected risk
8. Whether `corrections@bodysignals.org`, `editorial@bodysignals.org`, and `privacy@bodysignals.org` as contact channels satisfy complaint-handling and regulatory-notification expectations
9. Whether any content that remains directive (e.g., "take a multivitamin if...") needs further softening

---

## Coverage verification: Examine.com translation points

This prompt explicitly addresses all six points from the Examine.com model:

| Examine.com practice | Where addressed in this prompt |
|---|---|
| Never frame as "health advice" or "medical information" | L1.1 forbidden phrases grep; L1.2 replacement guide; L2.4 `/editorial` page "what we are not"; L3.2 About page reframe; L4.1-L4.3 internal docs reframe; Launch gate check |
| Every claim links to primary sources | L5 full track — audit, backfill for high-risk claims, visible `<SourceList>` component, content standard mandate |
| Evidence grades labelled as their editorial judgment, not the source's | L7 full track — badge links to methodology, tooltip label, page-level context line, index page legend, JSDoc comment on type; L2.3 disclaimer section 5; L2.4 editorial page section 5 |
| Public methodology page that is long, boring, and protective | L6 full track — 10 required sections, technical tone, 1500-2500 word target; Launch gate checks `wc -l ≥300` |
| Corrections policy and corrections log | L2.5 `/corrections` page; L8 full track — data file, component, runbook entry; L2.4 editorial page section 8 |
| Explicitly say "we are a research-summary publisher, not healthcare providers" | L2.4 `/editorial` page sections 1-2; L3.1 homepage hero; L3.2 About page; L3.3 site-wide placement in three locations; L4 internal docs; Footer one-line statement in L2.6 |
