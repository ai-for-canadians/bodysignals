# Body Signals — Phase B/C/D Execution Prompt

## Context

Body Signals is a Next.js 14 static health-research-digest site (App Router, TypeScript strict, Tailwind dark theme). Phase A (Legal Language Audit) is complete or in progress — 6 legal pages exist, research-digest framing is site-wide, evidence badges link to `/methodology`, source rendering is on condition/symptom pages.

The site currently has 119+ statically generated pages, zero runtime data fetching, and zero monetization infrastructure. The codebase is in `/sessions/keen-adoring-faraday/mnt/body-signals-standalone/`.

### Revenue Model (ACTO-Inspired, Adapted for Content Publishing)

The monetization strategy follows a layered approach inspired by enterprise SaaS platform economics, adapted for a health-content publisher:

| Timeline | Layer | Revenue Source | Monetization Path | Phase |
|---|---|---|---|---|
| Months 0–6 | Foundation | Pure content, SEO traffic, domain authority | — | Done |
| Months 6–9 | Referral | Affiliate/referral partnerships (telehealth, labs, apps) | Path 1 ($20-80/referral) | **Phase B** |
| Months 9–12 | Content Licensing | Structured content for B2B consumers (insurers, benefits platforms, employer portals) | Path 3 ($50K-500K/yr per contract) | **Phase C** |
| Months 9–12 | Provider Directory | Freemium practitioner listings (Psychology Today playbook) | Path 2 ($30-60/mo per paid listing) | **Phase C.P** |
| Months 12–18 | AI Layer | Premium AI Q&A grounded in evidence-rated data (consumer + B2B) | Consulting + product | **Phase D** |
| Months 18–24 | Sister Brand | Separate entity for telehealth + fulfilment in ADHD, sleep, women's health | Path 4 (evaluate only) | Future |
| 500K+ MAU | Premium | Personalized protocols, practitioner-facing reports (probably skip) | Path 5 (reassess) | Future |

Each phase builds on the data architecture of the previous one. Phase B requires clean referral types. Phase C requires a content manifest and structured data. Phase C.P requires the provider data model from Phase 2 (already exists) plus listing infrastructure. Phase D requires B + C plus an embedding/retrieval layer.

### Monetization Gate Metrics (from Monetization Strategy)

No revenue path activates until these thresholds are met:
- **Path 1 (affiliates):** 50K MAU minimum
- **Path 2 (provider directory):** 100K MAU minimum
- **All paths:** 70% organic search traffic share, <60% bounce rate on detail pages, 20%+ return visitor rate, "body signals" branded search trending up
- **Editorial firewall proof:** At least one published content correction that went against a would-be commercial interest before activating any paid partnership

### What Body Signals Will NOT Do (Non-Negotiable)
- Sponsored content / native advertising
- Pharma advertising
- Supplement brand partnerships
- Data sales (beyond fully anonymised aggregates with consent)
- Personalisation or "symptom checker" diagnosis tools that create medical liability
- Fabricated testimonials or before/after content

---

## Phase B: Referral Scaffolding

**Goal:** Build the infrastructure so that activating a real affiliate deal is a one-line data edit + a `/disclosures` page update in the same commit. No code changes needed to go live with a partner.

**Prerequisite:** Phase A complete (legal pages exist, research-digest framing in place).

### B.1 — Data Model + Partner Registry (SERIAL — goes first)

Create three new files:

**`types/referrals.ts`**
```typescript
export type ReferralPartnerType =
  | 'telehealth'
  | 'laboratory'
  | 'pharmacy'
  | 'app'
  | 'device'
  | 'therapy_platform'
  | 'sister_brand';  // Supports future Path 4 (sister brand)

export type ReferralJurisdiction = 'canada' | 'us' | 'both';

export type CommercialRelationship =
  | 'affiliate'
  | 'sponsored'
  | 'no_commercial_relationship';  // For editorial links to services we mention but don't profit from

export type ReferralCategory =
  | 'mental_health_provider'
  | 'telehealth_general'
  | 'lab_testing'
  | 'sleep_study'
  | 'adhd_assessment'
  | 'physiotherapy'
  | 'pharmacy'
  | 'wellness_app';

export interface ReferralPartner {
  id: string;
  name: string;
  slug: string;
  type: ReferralPartnerType;
  jurisdiction: ReferralJurisdiction;
  category: ReferralCategory;
  description: string;               // One-line editorial description
  url: string;                        // Base URL (UTM params added by utility)
  commercialRelationship: CommercialRelationship;
  disclosureText?: string;            // Custom disclosure if needed
  active: boolean;                    // Gate rendering — inactive partners don't render
  lastReviewed: string;               // ISO date — for quarterly partner review
}

export interface ReferralCTAConfig {
  partnerId: string;
  heading: string;                    // e.g., "Looking for professional support?"
  body: string;                       // e.g., "Connect with a licensed therapist online"
  ctaLabel: string;                   // e.g., "Visit Maple"
  fallbackUrl: string;                // Generic resource URL if partner goes inactive
  fallbackLabel: string;              // e.g., "Find a provider near you"
}
```

Key architectural decisions:
- Partners are **data, not code**. Swapping a partner URL is a one-line edit.
- `active: boolean` gates rendering — stale partners don't show up without code changes.
- `sister_brand` type supports the 24-month roadmap.
- `no_commercial_relationship` allows editorial links to appear alongside affiliate ones with proper disclosure differentiation.

**`lib/data/referrals.ts`**
Create placeholder entries for 5–7 Canadian/US health service providers. All must launch with `commercialRelationship: 'no_commercial_relationship'` and `active: false`. Suggested initial registry:
- Maple (telehealth, Canada)
- Rocket Doctor (telehealth, Canada)
- Tia Health (telehealth, Canada)
- Felix (pharmacy/prescriptions, Canada)
- LifeLabs (lab testing, Canada)
- Dynacare (lab testing, Canada)
- Jane App (therapy booking, both)
- BetterHelp (therapy, US) — NOTE: include but flag for editorial review given FTC history
- Sesame Care (telehealth, US)

**`lib/utils/referral-url.ts`**
URL builder that appends UTM parameters:
```typescript
export function buildReferralUrl(baseUrl: string, context: {
  source: 'bodysignals';
  medium: 'referral';
  campaign: string;    // e.g., 'condition-depression' or 'topic-sleep'
  content?: string;    // e.g., 'sidebar-cta' or 'inline-cta'
}): string
```

**Verification:** All types compile. `npm run typecheck` passes. No new pages yet.

### B.2 — ReferralCTA Component + Disclosures Page (after B.1)

**`components/referrals/ReferralCTA.tsx`**
Server component. Design spec:
- Amber-500 left border, slate-800 background, consistent with design system
- Heading + body text + CTA button (amber-500 bg, slate-900 text)
- `rel="noopener noreferrer sponsored"` on partner links (or `rel="noopener noreferrer"` if `no_commercial_relationship`)
- Visible disclosure line below CTA: "Body Signals has [no commercial relationship with / an affiliate relationship with] [Partner Name]. [See our disclosures](/disclosures)."
- Fallback rendering: if partner is inactive, render fallback URL + fallback label instead
- No JavaScript required — pure server component

**`app/disclosures/page.tsx`**
New route. Sections:
1. What this page is (editorial transparency statement)
2. Active commercial relationships table (renders from `referrals.ts` where `commercialRelationship !== 'no_commercial_relationship'`). Empty state at launch: "Body Signals currently has no commercial relationships."
3. Non-commercial links (renders partners with `no_commercial_relationship` — explains these are editorial mentions, not paid)
4. Editorial firewall statement (editorial decisions are never influenced by commercial relationships)
5. How to report concerns (link to `/corrections`)

**Expected page count after B.2:** 120 (119 + disclosures)

### B.3 — Placement Mapping (after B.2)

**`lib/data/referral-placements.ts`**
Maps page slugs/categories to `ReferralCategory`:
```typescript
export const REFERRAL_PLACEMENTS: Record<string, {
  category: ReferralCategory;
  anchor: 'after_professional' | 'after_urgency' | 'below_intervention' | 'sidebar';
}> = {
  // Mental health conditions → after "When to see a professional"
  'depression': { category: 'mental_health_provider', anchor: 'after_professional' },
  'anxiety': { category: 'mental_health_provider', anchor: 'after_professional' },
  // ... etc
};
```

Modify detail page templates to consume placements:
- `app/conditions/[slug]/page.tsx` — render `<ReferralCTA>` at mapped anchor point
- `app/topics/sleep/[slug]/page.tsx` — after intervention detail
- `app/topics/adhd/[slug]/page.tsx` — sidebar position
- `app/symptoms/[slug]/page.tsx` — after urgency level

**Constraint:** No partner ID appears in page files. All routing goes through `referral-placements.ts`. This is the architectural firewall between editorial and commercial.

### B.4 — Footer + Disclosure Integration (parallel with B.3)

Modify:
- `components/layout/Footer.tsx` — Add "Disclosures" link in Legal column. Add one-line statement: "Body Signals is independently funded. [See our commercial disclosures](/disclosures)."
- `app/disclaimer/page.tsx` — Add "Commercial Relationships" section cross-linking to `/disclosures`
- `app/editorial/page.tsx` — Add "Advertising and Sponsorship" section referencing the editorial firewall and linking to `/disclosures`
- `docs/RUNBOOK.md` — Add "Managing referral partnerships" section covering: adding a partner, activating a partner, deactivating a partner, quarterly partner review, handling a partner compliance issue, removing a partner

### B.GATE — Phase B Verification

- [ ] All new files exist and compile: `npm run typecheck`
- [ ] `npm run build` → 120 pages
- [ ] ReferralCTA renders with fallback (no active partners at launch)
- [ ] `/disclosures` renders with empty-state commercial relationships table
- [ ] Partner links have correct `rel` attributes (`sponsored` vs plain `noopener noreferrer`)
- [ ] UTM parameters present on all partner URLs
- [ ] No partner IDs appear in page files (only in `referral-placements.ts` and `referrals.ts`)
- [ ] Footer links to `/disclosures`
- [ ] `/disclaimer` cross-links to `/disclosures`
- [ ] 5 manual spot checks: depression condition CTA, anxiety condition CTA, sleep intervention CTA, ADHD system CTA, symptom page CTA

---

## Phase C: Content Licensing Infrastructure

**Goal:** Structure the existing health content so it can be consumed programmatically by B2B clients (telehealth apps, wellness platforms, employer health portals) without building a full API server. This is a static-site-compatible approach.

**Prerequisite:** Phase B complete (referral types exist, disclosure infrastructure in place).

### C.1 — Content Manifest (SERIAL — goes first)

Create a build-time content manifest that catalogues every piece of health content with its metadata.

**`lib/data/content-manifest.ts`**
```typescript
export interface ContentEntry {
  id: string;
  type: 'condition' | 'symptom' | 'sleep_intervention' | 'adhd_system' | 'movement_program' | 'provider';
  slug: string;
  route: string;                    // Full route path
  title: string;
  category: string;
  evidenceRating: EvidenceRating;
  sourceCount: number;              // Number of citations — 0 is a content gap
  lastUpdated: string;
  wordCount: number;                // Approximate — signals content depth
  tags: string[];                   // Searchable tags for API consumers
}

export function generateManifest(): ContentEntry[]
```

This function aggregates from all data files (`conditions.ts`, `symptoms.ts`, `sleep.ts`, `adhd.ts`, `movement.ts`, `providers.ts`) and outputs a unified catalogue.

**`public/content-manifest.json`**
Generated at build time by a script in `package.json`:
```json
{
  "version": "1.0",
  "generated": "2026-04-13T00:00:00Z",
  "totalEntries": 143,
  "entries": [...]
}
```

This is the artefact that B2B prospects see. It demonstrates content breadth and structure without exposing the full content.

### C.2 — Structured Data / JSON-LD (parallel with C.1)

Add JSON-LD structured data to all health content pages. This serves dual purposes: SEO (Google rich results) and demonstrating to B2B prospects that the content is machine-readable.

**`lib/utils/structured-data.ts`**
Helper functions that generate JSON-LD objects:
```typescript
export function conditionJsonLd(condition: Condition): MedicalCondition
export function symptomJsonLd(symptom: Symptom): MedicalSignOrSymptom
export function interventionJsonLd(intervention: SleepIntervention): MedicalTherapy
export function articleJsonLd(page: { title, description, dateModified, url }): Article
```

Schema.org types to use:
- `MedicalCondition` for `/conditions/[slug]`
- `MedicalSignOrSymptom` for `/symptoms/[slug]`
- `MedicalTherapy` for `/topics/sleep/[slug]`
- `Article` with `specialty: MedicalSpecialty` for all health pages
- `MedicalWebPage` as the page type
- `BreadcrumbList` on all pages

Inject via `<script type="application/ld+json">` in each page's metadata or layout.

### C.3 — Evidence Tier Data File (parallel with C.1)

Extract the evidence-rating definitions into a standalone, importable data file that serves as the single source of truth. Currently, evidence tier descriptions exist only as prose on the methodology page.

**`lib/data/evidence-tiers.ts`**
```typescript
export interface EvidenceTier {
  grade: EvidenceRating;
  label: string;                     // e.g., "Strong Evidence"
  shortDescription: string;          // One line — used in tooltips
  fullDescription: string;           // Paragraph — used on methodology page
  criteria: string[];                // What qualifies for this grade
  colour: string;                    // Tailwind colour class
  examples?: string[];               // Optional real examples from the dataset
}

export const EVIDENCE_TIERS: Record<EvidenceRating, EvidenceTier> = { ... }
```

Update these consumers to import from `evidence-tiers.ts` instead of hardcoding:
- `components/ui/components/Badge.tsx` (EvidenceBadge tooltip text)
- `app/methodology/page.tsx` (grade rubric section)
- Any index page grade-scale legends (conditions, sleep, adhd, movement)
- Content manifest (can include tier metadata)

### C.4 — Source Gap Audit + Backfill Tracking

The content manifest from C.1 will expose that 136 of 144 source arrays are empty. This step creates a tracking mechanism and prioritised backfill queue.

**`lib/data/source-audit.ts`**
```typescript
export interface SourceGap {
  contentId: string;
  contentType: string;
  slug: string;
  priority: 'critical' | 'high' | 'medium' | 'low';
  reason: string;                    // Why this is high priority (e.g., "safety claim", "A-rated intervention", "numeric claim")
  status: 'pending' | 'backfilled' | 'no_source_available';
}
```

Priority rules:
- **Critical:** Any content with safety warnings, contraindications, or drug interactions
- **High:** A or B rated interventions (strongest claims need strongest citations), mental health conditions, content with numeric claims
- **Medium:** C-rated interventions, lifestyle factors
- **Low:** D/F-rated content (inherently flagged as weak), tools/apps

Create the initial audit programmatically by scanning all data files for `sources: []`.

**Backfill target:** 40+ sources before Phase C is considered complete. Focus on critical and high priority first.

### C.5 — Licensing Landing Page

**`app/licensing/page.tsx`**
A simple page aimed at potential B2B partners. Sections:
1. What Body Signals offers (structured, evidence-graded health content)
2. Content catalogue summary (pulls from content manifest — X conditions, Y interventions, Z systems, all with A-F evidence grades)
3. Data format (structured TypeScript/JSON, evidence-rated, source-cited, Canadian + US jurisdiction)
4. Use cases (patient education, app content, employer wellness, telehealth pre-visit)
5. Contact (email for licensing enquiries)
6. Sample (link to `content-manifest.json` so prospects can see the structure)

This page is NOT monetized — it's a lead-generation page for B2B conversations.

**Expected page count after C.5:** 121 (120 + licensing)

### C.GATE — Phase C Verification

- [ ] `content-manifest.json` generates at build time with correct entry count
- [ ] All condition pages have `MedicalCondition` JSON-LD
- [ ] All symptom pages have `MedicalSignOrSymptom` JSON-LD
- [ ] All sleep intervention pages have `MedicalTherapy` JSON-LD
- [ ] `BreadcrumbList` JSON-LD on all health pages
- [ ] `evidence-tiers.ts` is the single source of truth — methodology page and EvidenceBadge both import from it
- [ ] Source audit identifies all empty source arrays with correct priority assignments
- [ ] 40+ sources backfilled (critical and high priority)
- [ ] `/licensing` page renders with content manifest summary
- [ ] `npm run typecheck && npm run lint && npm run build` → 121 pages
- [ ] Validate JSON-LD with Google Rich Results Test on 3 sample pages

---

## Phase C.P: Provider Directory Infrastructure (Monetization Path 2)

**Goal:** Extend the existing `/providers` route from an informational page into a searchable, freemium practitioner directory — the most durable and defensible revenue stream in the strategy (Psychology Today playbook). Currently `/providers` shows 4 provider type cards (psychiatrist, psychologist, social worker, counsellor). This phase builds the listing infrastructure so that practitioner sign-ups can be accepted at the 100K MAU threshold.

**Prerequisite:** Phase C complete (content manifest exists, structured data in place). Can run in parallel with Phase C if resources allow.

**Revenue model:** Free basic listings for any licensed practitioner. Paid upgrades ($30-60/month) for enhanced profiles, photos, bios, direct booking links, and featured placement within quality tiers. Target: 5,000 paid listings × $45/month average = $2.7M/year at scale.

### C.P.1 — Provider Data Model Extension (SERIAL — goes first)

Extend `types/index.ts` with listing-related types:

**`types/providers.ts`** (new file)
```typescript
export type PractitionerCategory =
  | 'physiotherapist'
  | 'dietitian'
  | 'psychologist'
  | 'therapist_msw'
  | 'psychiatrist'
  | 'sleep_specialist'
  | 'adhd_assessor'
  | 'adhd_coach'
  | 'pelvic_health'
  | 'sport_medicine'
  | 'naturopath'
  | 'pharmacist';

export type ListingTier = 'basic' | 'enhanced' | 'featured';

export type ProviderJurisdiction = 'canada' | 'us' | 'both';

export interface PractitionerListing {
  id: string;
  slug: string;
  // Identity
  displayName: string;
  credentials: string[];              // e.g., ["RPT", "MSc"]
  category: PractitionerCategory;
  jurisdiction: ProviderJurisdiction;
  province?: string;                  // Canadian province code (ON, BC, AB, etc.)
  state?: string;                     // US state code
  city: string;

  // Listing content
  bio?: string;                       // Enhanced/featured only
  photoUrl?: string;                  // Enhanced/featured only
  specialties: string[];              // Free-text tags (e.g., "ADHD", "CBT-I", "pelvic floor")
  languages: string[];
  acceptsNewPatients: boolean;
  telehealth: boolean;
  inPerson: boolean;

  // Booking
  bookingUrl?: string;                // Enhanced/featured only — direct booking link
  websiteUrl?: string;
  phone?: string;

  // Verification
  licenseVerified: boolean;           // Manual or API verification
  licenseBody?: string;               // e.g., "College of Physiotherapists of Ontario"
  verifiedDate?: string;

  // Commercial
  tier: ListingTier;
  active: boolean;
  listingSince: string;               // ISO date
  lastUpdated: string;

  // Quality signals (editorial, not purchasable)
  responseTime?: 'within_24h' | 'within_48h' | 'within_week' | 'unknown';
}

export interface ProviderDirectoryConfig {
  categoriesEnabled: PractitionerCategory[];
  jurisdictionsEnabled: ProviderJurisdiction[];
  featuredMaxPerCategory: number;      // Cap on featured listings per category
  requireLicenseVerification: boolean; // Gate on listing approval
}
```

Key architectural decisions:
- **Payment does NOT buy the "evidence-based" badge** — that's editorial (from the existing `Provider` type), not commercial
- **Payment does NOT buy inclusion** — any licensed practitioner gets a free basic listing
- **Featured placement is capped** per category and clearly labelled
- **Quality signals** (license verification, response time) are objective and not purchasable
- `ListingTier` is separate from evidence ratings — these are orthogonal systems

### C.P.2 — Provider Directory Pages (after C.P.1)

Restructure the `/providers` route:

**`app/providers/page.tsx`** (modify existing)
Transform from a static 4-card page into a searchable directory index:
- Category filter (physiotherapist, psychologist, etc.)
- Jurisdiction filter (Canada / US)
- Province/state filter
- Specialty search (free-text)
- Telehealth / in-person toggle
- "Accepts new patients" filter
- Results render as `PractitionerCard` components
- Featured listings appear first, clearly labelled "Featured"
- Basic listings follow, sorted by license verification status then alphabetically

**`app/providers/[slug]/page.tsx`** (new)
Individual practitioner profile page:
- Basic tier: name, credentials, category, location, specialties, languages, accepts new patients
- Enhanced tier: + bio, photo, booking link
- Featured tier: + prominent placement in category listings

**`app/providers/submit/page.tsx`** (new)
Practitioner submission page:
- "List your practice on Body Signals" — explains free basic listing
- Form fields matching `PractitionerListing` (name, credentials, category, jurisdiction, etc.)
- License verification requirement explained
- Pricing table: Basic (free), Enhanced ($30/mo), Featured ($60/mo)
- Submit via Formspree or custom endpoint (Phase C.P does NOT implement payment processing — that's manual/Stripe integration later)

**`lib/data/provider-listings.ts`** (new)
Empty array at launch with the type:
```typescript
export const PRACTITIONER_LISTINGS: PractitionerListing[] = [];
```

Seed with 10-20 placeholder listings (real practitioners who have public websites, listed as basic tier with `licenseVerified: false`) to demonstrate the UX. These should span at least 4 categories and both jurisdictions.

### C.P.3 — Provider Directory Disclosure (after C.P.2)

Modify:
- `app/disclosures/page.tsx` — Add "Provider Directory" section explaining the free/paid tier model, that payment does not influence editorial content or evidence ratings, and that featured placement is clearly labelled
- `app/editorial/page.tsx` — Add "Provider Listings" section explaining the firewall between listing revenue and editorial independence
- `docs/RUNBOOK.md` — Add "Managing provider listings" section: approving a listing, verifying a license, upgrading/downgrading a tier, handling a complaint about a listed practitioner, quarterly license re-verification

### C.P.GATE — Phase C.P Verification

- [ ] Provider types compile: `npm run typecheck`
- [ ] `/providers` renders as a searchable directory with filters
- [ ] `/providers/[slug]` renders individual profiles with tier-appropriate content
- [ ] `/providers/submit` renders the submission form with pricing table
- [ ] Featured listings are clearly labelled "Featured" in the UI
- [ ] No evidence ratings appear on listing cards (editorial and commercial are separate)
- [ ] Disclosures page includes provider directory section
- [ ] 10-20 seed listings span 4+ categories and both jurisdictions
- [ ] `npm run build` → 121 + seed listing pages

---

## Phase D: AI Layer (Future — Architecture Only Now)

**Goal:** Add an AI-powered Q&A feature grounded exclusively in Body Signals' evidence-rated content. This serves as both a consumer feature and a B2B product demo, and as a proof of concept for consulting engagements.

**This phase is NOT implemented now.** The prompt below describes the architecture so that Phases B and C don't make decisions that block it.

### D.1 — Architecture Decisions (document now, build later)

Create `docs/AI_ARCHITECTURE.md` documenting:

1. **Retrieval approach:** RAG (Retrieval-Augmented Generation) over the content manifest + full content entries. Embeddings generated at build time from the structured data files.

2. **Grounding constraint:** The AI can ONLY cite content that exists in Body Signals' dataset. It cannot generate health information from its training data. Every response must include evidence ratings and source links from the underlying content.

3. **Disclaimer integration:** Every AI response carries the same research-digest disclaimer as static pages. The AI is framed as "search our research library" not "ask a health question."

4. **Deployment model:** Edge function (Vercel AI SDK) or client-side with API key proxy. No user data storage. No conversation history persistence. Stateless.

5. **B2B licensing variant:** The same RAG pipeline, exposed as an API endpoint that B2B clients embed in their own apps. The content manifest from Phase C defines what's available. Pricing is per-query or monthly access.

6. **Consulting template:** The architecture doc doubles as a technical spec you can adapt for consulting clients who want "AI grounded in their own content" — the pattern is identical, only the data source changes.

### Architectural constraints for Phases B and C that support Phase D:

- Keep all health content in structured TypeScript data files (not MDX, not markdown, not a CMS). This makes embedding generation trivial.
- Ensure the content manifest from C.1 includes enough metadata to build a retrieval index.
- Keep evidence ratings as typed enums (not free-text strings) so the AI layer can filter by evidence quality.
- Keep the editorial firewall from Phase B (no partner IDs in content) — the AI should never recommend a specific commercial partner.

---

## Parallelisation Map

```
PHASE B (Referral Scaffolding — Path 1)
═══════════════════════════════════════════════
B.1  Data Model + Registry         ← SERIAL, goes first
 │
 └──▶ B.2  ReferralCTA + /disclosures
       │
       ├──▶ B.3  Placement Mapping
       └──▶ B.4  Footer + Disclosure Integration

 B.GATE  → 120 pages
═══════════════════════════════════════════════

PHASE C (Content Licensing Infrastructure — Path 3)
═══════════════════════════════════════════════
C.1  Content Manifest              ← SERIAL, goes first
 │
 ├──▶ C.2  JSON-LD Structured Data     (parallel)
 ├──▶ C.3  Evidence Tier Data File     (parallel)
 └──▶ C.4  Source Gap Audit + Backfill (parallel)
       │
       └──▶ C.5  Licensing Landing Page (after C.4 — needs backfill count)

 C.GATE  → 121 pages
═══════════════════════════════════════════════

PHASE C.P (Provider Directory — Path 2)
═══════════════════════════════════════════════
C.P.1  Provider Data Model         ← SERIAL, goes first
  │
  └──▶ C.P.2  Directory Pages (index + profile + submit)
        │
        └──▶ C.P.3  Directory Disclosure Integration

 C.P.GATE  → 121 + seed listing pages
═══════════════════════════════════════════════

PHASE D (AI Layer — Architecture Only)
═══════════════════════════════════════════════
D.1  AI_ARCHITECTURE.md            ← Document only, no code
═══════════════════════════════════════════════
```

## Execution Order

1. **Phase B first** — referral infrastructure is the nearest-term revenue enabler (Path 1)
2. **Phase C second** — content licensing infrastructure, JSON-LD (immediate SEO benefit), source backfill (Path 3)
3. **Phase C.P third** — provider directory infrastructure (Path 2). Can overlap with Phase C if resources allow since they touch different files. This is the highest-ceiling revenue stream ($2.7M/year at 5K paid listings) but requires 100K MAU to activate.
4. **Phase D architecture doc** — can be written anytime, but ideally after C.1 so the content manifest shape is known

### Alignment with Monetization Strategy

| Monetization Path | Phase | Gate Metric | Status |
|---|---|---|---|
| Path 1: Affiliate partnerships | Phase B | 50K MAU | Infrastructure ready, activation pending traffic |
| Path 2: Provider directory | Phase C.P | 100K MAU | Infrastructure ready, activation pending traffic |
| Path 3: B2B content licensing | Phase C | 1-2 enterprise conversations | Infrastructure ready, outbound pending |
| Path 4: Sister brand | Future | Evaluate at month 18-24 | `sister_brand` type exists in referral model |
| Path 5: Premium content | Future | 500K MAU | Probably skip per strategy |

## Key Commands

```bash
npm run dev          # Start dev server
npm run build        # Build (verify page counts at each gate)
npm run typecheck    # TypeScript check
npm run lint         # ESLint
```

## Files This Prompt Will Create

| File | Phase | Type |
|---|---|---|
| `types/referrals.ts` | B.1 | New |
| `lib/data/referrals.ts` | B.1 | New |
| `lib/utils/referral-url.ts` | B.1 | New |
| `components/referrals/ReferralCTA.tsx` | B.2 | New |
| `app/disclosures/page.tsx` | B.2 | New |
| `lib/data/referral-placements.ts` | B.3 | New |
| `lib/data/content-manifest.ts` | C.1 | New |
| `lib/utils/structured-data.ts` | C.2 | New |
| `lib/data/evidence-tiers.ts` | C.3 | New |
| `lib/data/source-audit.ts` | C.4 | New |
| `app/licensing/page.tsx` | C.5 | New |
| `types/providers.ts` | C.P.1 | New |
| `lib/data/provider-listings.ts` | C.P.2 | New |
| `app/providers/[slug]/page.tsx` | C.P.2 | New |
| `app/providers/submit/page.tsx` | C.P.2 | New |
| `docs/AI_ARCHITECTURE.md` | D.1 | New |

## Files This Prompt Will Modify

| File | Phase | Change |
|---|---|---|
| `app/conditions/[slug]/page.tsx` | B.3 | Add ReferralCTA placement |
| `app/topics/sleep/[slug]/page.tsx` | B.3 | Add ReferralCTA placement |
| `app/topics/adhd/[slug]/page.tsx` | B.3 | Add ReferralCTA placement |
| `app/symptoms/[slug]/page.tsx` | B.3 | Add ReferralCTA placement |
| `components/layout/Footer.tsx` | B.4 | Add disclosures link + statement |
| `app/disclaimer/page.tsx` | B.4 | Add commercial relationships section |
| `app/editorial/page.tsx` | B.4 | Add advertising/sponsorship section |
| `docs/RUNBOOK.md` | B.4, C.P.3 | Add partner management + provider listing procedures |
| `components/ui/components/Badge.tsx` | C.3 | Import from evidence-tiers.ts |
| `app/methodology/page.tsx` | C.3 | Import from evidence-tiers.ts |
| `app/conditions/page.tsx` | C.3 | Import grade legend from evidence-tiers.ts |
| `app/topics/sleep/page.tsx` | C.3 | Import grade legend from evidence-tiers.ts |
| `app/topics/adhd/page.tsx` | C.3 | Import grade legend from evidence-tiers.ts |
| `app/sitemap.ts` | C.5, C.P.2 | Add /licensing, /disclosures, /providers/[slug], /providers/submit routes |
| `package.json` | C.1 | Add manifest generation script |
| `docs/DEPLOY_CHECKLIST.md` | B/C/C.P | Add Phase B, C, and C.P gate items |
| `lib/data/conditions.ts` | C.4 | Backfill critical/high-priority sources |
| `lib/data/sleep.ts` | C.4 | Backfill critical sources (safety claims) |
| `app/providers/page.tsx` | C.P.2 | Transform from static cards to searchable directory |
| `app/disclosures/page.tsx` | C.P.3 | Add provider directory disclosure section |
| `app/editorial/page.tsx` | C.P.3 | Add provider listings editorial firewall section |
