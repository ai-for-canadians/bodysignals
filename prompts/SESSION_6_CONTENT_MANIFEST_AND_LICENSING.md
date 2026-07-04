# Session 6: Content Manifest + Licensing Landing Page

## Why This Session Is Deferred Until Needed

Do NOT run this session as part of pre-launch. Run it when one of the following happens:

1. A potential B2B partner (insurer, benefits platform, telehealth company) reaches out asking about content licensing
2. You decide to begin proactive outbound to enterprise prospects (Sun Life, Manulife, Dialogue, League, etc.)
3. A prospect specifically asks "do you have a content catalogue I can review?"

Until one of those happens, this work is speculative. The content manifest takes effort to build and maintain, and the `/licensing` page invites enterprise enquiries you may not be ready to handle. Build it when there's a real conversation driving the need — not before.

**Estimated scope:** ~3 new files, ~3 modified files, 1 new page.

## Context

Body Signals is a fully launched, statically generated health-research-digest site. By the time this session runs, it has:
- 120+ pages of evidence-graded health content
- Plausible analytics measuring traffic
- Source citations on critical claims
- JSON-LD structured data on all health pages
- Functional search and WCAG 2.1 AA accessibility
- Referral infrastructure (Phase B)
- Production deployment with SSL, sitemap submitted to search engines

The monetization strategy targets B2B content licensing as Path 3, with first deals in months 12-24 ($50K-500K per contract). This session builds the assets needed to support those conversations.

---

## 6.1 — Content Manifest

A build-time-generated JSON catalogue of all health content with metadata. This is the artefact you send (or link to) when a prospect asks "what content do you have?"

### Create:

**`lib/data/content-manifest.ts`**

```typescript
import { conditions } from '@/lib/data/conditions';
import { symptoms } from '@/lib/data/symptoms';
import { sleepInterventions } from '@/lib/data/sleep';
import { adhdSystems } from '@/lib/data/adhd';
import { movementPrograms } from '@/lib/data/movement';
import { providers } from '@/lib/data/providers';
import { EvidenceRating } from '@/types';

export interface ContentEntry {
  id: string;
  type: 'condition' | 'symptom' | 'sleep_intervention' | 'adhd_system' | 'movement_program' | 'provider';
  slug: string;
  route: string;
  title: string;
  category: string;
  evidenceRating?: EvidenceRating;
  sourceCount: number;
  lastUpdated: string;
  tags: string[];
}

export interface ContentManifest {
  version: string;
  generated: string;
  publisher: string;
  publisherUrl: string;
  license: string;                  // Default: 'all_rights_reserved'
  totalEntries: number;
  breakdown: {
    conditions: number;
    symptoms: number;
    sleepInterventions: number;
    adhdSystems: number;
    movementPrograms: number;
    providers: number;
  };
  sourceCoverage: {
    totalSourceArrays: number;
    populated: number;
    empty: number;
    percentPopulated: number;
  };
  jurisdictions: string[];
  evidenceDistribution: Record<EvidenceRating, number>;
  contentStandards: {
    methodologyUrl: string;
    editorialPolicyUrl: string;
    correctionsUrl: string;
  };
  entries: ContentEntry[];
}

export function generateManifest(): ContentManifest {
  const entries: ContentEntry[] = [];

  conditions.forEach(c => {
    entries.push({
      id: c.id,
      type: 'condition',
      slug: c.slug,
      route: `/conditions/${c.slug}`,
      title: c.name,
      category: c.category,
      evidenceRating: c.evidenceRating,
      sourceCount: c.sources.length,
      lastUpdated: c.lastUpdated,
      tags: [c.category, ...c.symptoms.map(s => s.name.toLowerCase())],
    });
  });

  symptoms.forEach(s => {
    entries.push({
      id: s.id,
      type: 'symptom',
      slug: s.slug,
      route: `/symptoms/${s.slug}`,
      title: s.name,
      category: s.bodyArea,
      evidenceRating: s.evidenceRating,
      sourceCount: s.sources.length,
      lastUpdated: s.lastUpdated,
      tags: [s.bodyArea, ...s.relatedConditions.map(rc => rc.name.toLowerCase())],
    });
  });

  sleepInterventions.forEach(si => {
    entries.push({
      id: si.id,
      type: 'sleep_intervention',
      slug: si.slug,
      route: `/topics/sleep/${si.slug}`,
      title: si.name,
      category: si.category,
      evidenceRating: si.evidenceRating,
      sourceCount: si.sources.length,
      lastUpdated: si.lastUpdated,
      tags: [si.category],
    });
  });

  adhdSystems.forEach(a => {
    entries.push({
      id: a.id,
      type: 'adhd_system',
      slug: a.slug,
      route: `/topics/adhd/${a.slug}`,
      title: a.name,
      category: a.category,
      evidenceRating: a.evidenceRating,
      sourceCount: 0,  // ADHD systems may not have a sources field — adjust if they do
      lastUpdated: a.lastUpdated,
      tags: [a.category, a.difficulty.toLowerCase(), a.impact.toLowerCase()],
    });
  });

  movementPrograms.forEach(m => {
    entries.push({
      id: m.id,
      type: 'movement_program',
      slug: m.slug,
      route: `/topics/movement/${m.slug}`,
      title: m.name,
      category: m.bodyPart,
      evidenceRating: m.evidenceRating,
      sourceCount: m.sources?.length ?? 0,
      lastUpdated: m.lastUpdated,
      tags: [m.bodyPart, ...m.equipmentNeeded],
    });
  });

  providers.forEach(p => {
    entries.push({
      id: p.id,
      type: 'provider',
      slug: p.slug,
      route: `/providers/${p.slug}`,
      title: p.name,
      category: 'provider',
      sourceCount: 0,
      lastUpdated: new Date().toISOString().split('T')[0],
      tags: p.bestFor,
    });
  });

  const allSourceCounts = entries
    .filter(e => e.type !== 'provider' && e.type !== 'adhd_system')
    .map(e => e.sourceCount);
  const populated = allSourceCounts.filter(c => c > 0).length;

  const evidenceDistribution: Record<string, number> = { A: 0, B: 0, C: 0, D: 0, F: 0 };
  entries.forEach(e => {
    if (e.evidenceRating) evidenceDistribution[e.evidenceRating]++;
  });

  return {
    version: '1.0',
    generated: new Date().toISOString(),
    publisher: 'Body Signals',
    publisherUrl: 'https://bodysignals.ca',
    license: 'all_rights_reserved',  // Until a licensing agreement is signed
    totalEntries: entries.length,
    breakdown: {
      conditions: conditions.length,
      symptoms: symptoms.length,
      sleepInterventions: sleepInterventions.length,
      adhdSystems: adhdSystems.length,
      movementPrograms: movementPrograms.length,
      providers: providers.length,
    },
    sourceCoverage: {
      totalSourceArrays: allSourceCounts.length,
      populated,
      empty: allSourceCounts.length - populated,
      percentPopulated: Math.round((populated / allSourceCounts.length) * 100),
    },
    jurisdictions: ['canada', 'us'],
    evidenceDistribution: evidenceDistribution as Record<EvidenceRating, number>,
    contentStandards: {
      methodologyUrl: 'https://bodysignals.ca/methodology',
      editorialPolicyUrl: 'https://bodysignals.ca/editorial',
      correctionsUrl: 'https://bodysignals.ca/corrections',
    },
    entries,
  };
}
```

### Generate at build time:

**`scripts/generate-manifest.ts`** (or extend an existing build script if Session 4 created one)

```typescript
import { generateManifest } from '../lib/data/content-manifest';
import { writeFileSync } from 'fs';

const manifest = generateManifest();
writeFileSync('public/content-manifest.json', JSON.stringify(manifest, null, 2));
console.log(`Generated content manifest: ${manifest.totalEntries} entries, ${manifest.sourceCoverage.percentPopulated}% source coverage`);
```

Modify `package.json`:
```json
"prebuild": "tsx lib/search/build-search-index.ts && tsx scripts/generate-manifest.ts"
```

(If Session 4's prebuild already runs, extend it. Don't duplicate.)

Modify `.gitignore`:
```
public/content-manifest.json
```

(Build artefact, regenerated each build.)

### Verification:
- `public/content-manifest.json` exists after build
- JSON is valid (parse it: `cat public/content-manifest.json | jq .totalEntries`)
- `totalEntries` matches expected count
- `sourceCoverage.percentPopulated` reflects current backfill state
- Evidence distribution sums correctly

---

## 6.2 — Licensing Landing Page

A clean, professional B2B-facing page. NOT consumer marketing — this is a lead-gen surface for enterprise conversations. The tone should be authoritative and factual, not salesy.

### Create:

**`app/licensing/page.tsx`**

Server component, follows the legal page pattern (numbered amber headings, slate-800 cards).

**Structure:**

**Hero section:**
- Heading: "License Evidence-Graded Health Content"
- Subhead: "Structured, source-cited, Canadian and US jurisdiction coverage. Built for integration into patient portals, benefits platforms, and telehealth applications."

**Section 1: Content Library**
Pull live numbers from the content manifest at build time:

```typescript
import { generateManifest } from '@/lib/data/content-manifest';
const manifest = generateManifest();
```

Then render:
- "{manifest.breakdown.conditions} conditions" with interventions, evidence ratings, and source citations
- "{manifest.breakdown.symptoms} symptom guides" with triage-level urgency classification
- "{manifest.breakdown.sleepInterventions} sleep interventions" with full safety profiles (contraindications, side effects, drug interactions)
- "{manifest.breakdown.adhdSystems} ADHD management systems" with difficulty and impact ratings
- "{manifest.breakdown.movementPrograms} movement rehabilitation programs" with phased progressions
- Total: "{manifest.totalEntries} structured content entries"

**Section 2: Content Standards**
- A-F evidence rating on every claim ([link to /methodology](/methodology))
- {manifest.sourceCoverage.percentPopulated}% of claims backed by named sources (PubMed, DOI, clinical guidelines)
- Canadian and US jurisdiction parity (Health Canada + FDA, provincial + state coverage)
- Editorial firewall — content decisions are independent of commercial relationships ([see /disclosures](/disclosures))
- Quarterly content review cycle ([see /editorial](/editorial))

**Section 3: Data Format**
- Structured TypeScript data (compiled to JSON)
- Every entry includes: id, slug, title, category, evidence rating, sources, last updated date
- JSON-LD structured data on every page (Schema.org MedicalCondition, MedicalSignOrSymptom, MedicalTherapy)
- Sample: [view content manifest](/content-manifest.json) to see the data structure

**Section 4: Use Cases**
- **Patient education portals:** pre-visit context, post-diagnosis information, condition self-management
- **Employer benefits platforms:** wellness resource library, mental health first-step guidance
- **Insurance member portals:** condition management resources, evidence-based intervention summaries
- **Telehealth applications:** pre-visit intake context, condition reference for clinicians and patients
- **Health and wellness apps:** embedded condition data, structured intervention library

**Section 5: What's NOT Available**
Be explicit about boundaries:
- We do not license content for use in advertising or sponsored material
- We do not grant editorial control to licensors
- We do not white-label without attribution to Body Signals
- We do not license content to entities that primarily sell supplements, pharmaceuticals, or medical devices

**Section 6: Contact**
- Email: licensing@bodysignals.ca (or your preferred address)
- "Tell us about your use case and audience. We respond to qualified enquiries within 48 hours."
- Note: "Body Signals content licensing is non-exclusive. Licensing does not grant editorial control or modification rights."

**Design notes:**
- Match existing legal page pattern (numbered headings, slate-800 cards)
- No images required (text-heavy, professional)
- Single column layout, max-w-4xl
- No CTA buttons — just an email link. This is a deliberately low-pressure page; B2B sales don't convert via "buy now" buttons.

### Modify:

**`app/sitemap.ts`**
Add `/licensing` route (priority: 0.4, changeFrequency: monthly).

**`components/layout/Footer.tsx`**
Add "Licensing" link in the About column (or create a new "Business" column if it makes sense). Don't make it prominent — it's a B2B page that doesn't need consumer visibility.

**`CLAUDE.md`**
Add to current state: "Phase B2B (Licensing): /licensing page live, content manifest at /content-manifest.json"

**`TASKS.md`**
Move "Content manifest" and "Licensing page" from Deferred to Completed.

---

## 6.3 — Outreach Preparation (Optional)

If this session is being run because of an inbound enquiry, you don't need outreach materials yet — just respond to the enquiry with a link to `/licensing`.

If this session is being run because you're starting outbound, prepare these supporting assets (NOT in code — these are sales/marketing artefacts):

**A two-page PDF leave-behind:**
- Page 1: What Body Signals is, content scale, evidence standards, Canadian + US coverage
- Page 2: Use cases, sample data structure, contact info
- Generate from the `/licensing` page content using the `pdf` skill

**Target prospect list:**
- Insurers: Sun Life, Manulife, Green Shield, Canada Life
- Benefits platforms: Dialogue, League, Lumino Health
- Telehealth: Maple, Felix (potential dual relationship — they could be both a partner and a content licensee)

**Pricing framework (internal — not on the page):**
- Tier 1: Limited use, single product (small employer wellness portal): $25K-50K/year
- Tier 2: Medium use, multi-product (regional insurer member portal): $75K-150K/year
- Tier 3: Enterprise use, white-label (large insurer or telehealth platform): $250K-500K/year
- All non-exclusive, 12-month minimum, content updates included

These are reference points only — actual pricing depends on the conversation. Document in `docs/RUNBOOK.md` under a new "B2B Licensing" section.

---

## Session 6 Gate

- [ ] `lib/data/content-manifest.ts` exists and exports `generateManifest()`
- [ ] `public/content-manifest.json` generates at build time with accurate counts
- [ ] Manifest includes: total entries, breakdown by type, source coverage %, evidence distribution, content standards URLs
- [ ] `/licensing` page renders with live numbers (not hardcoded — pulled from manifest)
- [ ] Licensing page covers: library, standards, data format, use cases, exclusions, contact
- [ ] Email address for licensing enquiries is set up and monitored
- [ ] Sitemap includes `/licensing`
- [ ] Footer links to `/licensing` (subtly, not prominently)
- [ ] `npm run typecheck && npm run lint && npm run build` all pass
- [ ] Spot-check `/licensing` on dev — numbers match content manifest
- [ ] Spot-check `/content-manifest.json` returns valid JSON
- [ ] CLAUDE.md and TASKS.md updated

## Post-Session 6: B2B Conversations Active

After this session, you have:
- A factual, professional licensing surface that prospects can review independently
- A machine-readable content catalogue that demonstrates the data structure
- Clear boundaries on what licensing does and doesn't include
- A monitored inbound channel (licensing@bodysignals.ca)

What to do next:
- Respond to the inbound enquiry that triggered this session
- Or begin outbound to the target prospect list
- Track conversations in your CRM (or a simple spreadsheet)
- Update `docs/RUNBOOK.md` with B2B licensing procedures: how to qualify enquiries, how to scope deals, contract template, content delivery method
