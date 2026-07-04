# Claude Code Prompt: Merge Health Sites into Body Signals

> **Copy this entire prompt into Claude Code to execute the Health & Body site consolidation.**
> Run from: `MasterSites/body-signals-standalone/` (the target project)

---

## Context

You are consolidating 7 standalone health information sites into one unified site called **Body Signals**. The target project is a standalone Next.js app at `MasterSites/body-signals-standalone/` — a copy of the original Body Signals anchor site with all UI components inlined (no monorepo dependencies).

You are pulling data and the best components from 6 source sites (read-only) and merging them into the standalone target.

### Folder structure:
```
MasterSites/
├── body-signals-standalone/          ← TARGET: you are building here
├── extracted-apps/                   ← SOURCE: read data from these, do NOT modify
│   ├── condition-control/
│   ├── gut-health-deep-dive/
│   ├── mental-health/
│   ├── sleep-better/
│   ├── movement-rx/
│   └── adhd-systems/
├── infobank/                         ← REFERENCE: shared packages & docs
│   ├── packages/ui/                  (design system reference)
│   ├── docs/DESIGN_SYSTEM.md         (colour/spacing/typography specs)
│   └── docs/CONTENT_STANDARDS.md     (evidence rating rules, Canadian context)
└── HEALTH_CONSOLIDATION_STRATEGY.md  ← Full strategy doc (read this first)
```

### Source sites being merged INTO body-signals-standalone:
1. `../extracted-apps/condition-control/` — 9 chronic conditions with interventions
2. `../extracted-apps/gut-health-deep-dive/` — 7 digestive conditions with treatments
3. `../extracted-apps/mental-health/` — 6 mental health conditions + providers + therapy types
4. `../extracted-apps/sleep-better/` — 20 sleep interventions with safety profiles
5. `../extracted-apps/movement-rx/` — 3 rehabilitation programs with phased exercises
6. `../extracted-apps/adhd-systems/` — 75 ADHD management systems + tools

### Important: Standalone project rules
- This project must be fully self-contained — NO imports from `@infobank/*` packages
- All shared components (Button, Card, Badge, etc.) are already inlined in `components/ui/`
- The project must `npm run build` successfully on its own with zero external workspace dependencies
- Read `../infobank/docs/DESIGN_SYSTEM.md` and `../infobank/docs/CONTENT_STANDARDS.md` for reference, but do NOT create import dependencies on the monorepo
- When you need a new shared pattern, build it directly in `components/`

### Design principles (non-negotiable):
- Evidence-based, no clickbait, no fabricated testimonials
- Transparent methodology and sourcing (always visible, not buried)
- Canadian context where relevant (spelling: colour, centre, behaviour; resources: Health Canada, provincial programs)
- Accessible to non-technical audiences
- A-F rating scale with clear criteria
- Dark theme: slate-900 bg, amber-500 accent, evidence rating colours (A=emerald, B=green, C=amber, D=orange, F=red)

---

## PHASE 1: Scaffold the New Route Structure

### Step 1.1 — Create unified types

Create `types/index.ts` in body-signals. This replaces the existing types file with an expanded unified schema.

```typescript
// types/index.ts — Unified type system for merged Body Signals

// === Evidence & Urgency ===
export type EvidenceRating = 'A' | 'B' | 'C' | 'D' | 'F';
export type UrgencyLevel = 'emergency' | 'urgent' | 'routine' | 'self_care' | 'info';

// === Body Areas (existing) ===
export type BodyAreaID = 'head' | 'chest' | 'abdomen' | 'back' | 'limbs' | 'skin' | 'general';

// === Condition Categories (merged from all source sites) ===
export type ConditionCategory =
  | 'chronic' | 'digestive' | 'mental-health' | 'metabolic'
  | 'cardiovascular' | 'pain' | 'autoimmune' | 'neurological';

// === Topic Categories ===
export type TopicCategory = 'sleep' | 'movement' | 'adhd';

// === Sources ===
export interface Source {
  title: string;
  url: string;
  type: 'medical_guideline' | 'study' | 'review' | 'organization' | 'journal';
  year?: number;
  authors?: string;
}

// === SYMPTOMS (from Body Signals — kept intact) ===
export interface RelatedCondition {
  name: string;
  slug?: string;
  likelihood: 'common' | 'uncommon' | 'rare' | 'possible';
  urgency: UrgencyLevel;
  description: string;
}

export interface Symptom {
  id: string;
  name: string;
  slug: string;
  bodyArea: BodyAreaID;
  summary: string;
  description: string;
  redFlags: string[];
  yellowFlags: string[];
  relatedConditions: RelatedCondition[];
  homeCare: string[];
  whenToSeeDoctor: string[];
  urgency: UrgencyLevel;
  evidenceRating: EvidenceRating;
  lastUpdated: string;
  sources: Source[];
}

// === CONDITIONS (merged: Condition Control + Gut Health + Mental Health) ===
export interface ConditionSymptom {
  name: string;
  description: string;
  frequency: 'common' | 'occasional' | 'rare';
  symptomSlug?: string;
}

export interface Intervention {
  id: string;
  name: string;
  slug: string;
  category: 'medication' | 'supplement' | 'lifestyle' | 'therapy'
           | 'exercise' | 'diet' | 'tool' | 'protocol' | 'device';
  description: string;
  mechanism?: string;
  protocol?: string[];
  dosage?: string;
  evidenceRating: EvidenceRating;
  researchSummary?: string;
  safetyProfile?: {
    riskLevel: 'very low' | 'low' | 'moderate' | 'high';
    sideEffects?: { name: string; severity: string; frequency: string }[];
    contraindications?: string[];
  };
  benefits?: { description: string; evidenceRating: EvidenceRating }[];
  sources: Source[];
  lastUpdated: string;
  forConditions?: string[];
}

export interface Condition {
  id: string;
  name: string;
  slug: string;
  category: ConditionCategory;
  tagline: string;
  summary: string;
  description: string;
  symptoms: ConditionSymptom[];
  interventions: Intervention[];
  lifestyleFactors?: { diet?: string; exercise?: string; sleep?: string; stress?: string };
  testingOptions?: string[];
  dietaryRecommendations?: string[];
  professionalToSee?: string;
  firstSteps?: string[];
  therapyTypes?: string[];
  evidenceRating: EvidenceRating;
  disclaimer: string;
  lastUpdated: string;
  sources: Source[];
  relatedSymptomSlugs?: string[];
  relatedConditionSlugs?: string[];
  relatedTopicSlugs?: string[];
}

// === TOPIC HUBS ===

// ADHD Systems (from adhd-systems)
export interface ADHDSystem {
  id: string;
  name: string;
  slug: string;
  category: string;
  tagline: string;
  description: string;
  whyItWorks: string;
  difficulty: 'Easy' | 'Medium' | 'Hard';
  impact: 'Low' | 'Medium' | 'High' | 'Critical';
  timeToImplement: string;
  steps: { order: number; text: string; tip?: string }[];
  commonPitfalls: string[];
  tools?: string[];
  evidenceRating: EvidenceRating;
  lastUpdated: string;
}

export interface ADHDTool {
  id: string;
  name: string;
  description: string;
  url: string;
  price: string;
  icon: string;
}

// Movement Programs (from movement-rx)
export interface Exercise {
  id: string;
  name: string;
  description: string;
  sets: string;
  reps: string;
  holdTime?: string;
  frequency: string;
  videoUrl?: string;
}

export interface MovementPhase {
  id: string;
  name: string;
  weekRange: string;
  description: string;
  goals: string[];
  exercises: Exercise[];
}

export interface MovementProgram {
  id: string;
  name: string;
  slug: string;
  bodyPart: string;
  tagline: string;
  description: string;
  phases: MovementPhase[];
  equipmentNeeded: string[];
  contraindications: string[];
  evidenceRating: EvidenceRating;
  lastUpdated: string;
}

// Sleep Interventions (from sleep-better — keep their excellent schema)
export interface SleepIntervention {
  id: string;
  name: string;
  slug: string;
  category: 'hygiene' | 'environment' | 'supplements' | 'tools' | 'protocols';
  tagline: string;
  description: string;
  benefits: { description: string; evidenceRating: EvidenceRating }[];
  howItWorks: string;
  protocol?: string[];
  dosage?: string;
  safetyProfile: {
    riskLevel: 'very low' | 'low' | 'moderate' | 'high';
    sideEffects: { name: string; severity: string; frequency: string }[];
    contraindications: string[];
  };
  evidenceRating: EvidenceRating;
  researchSummary: string;
  sources: Source[];
  lastUpdated: string;
}

// === PROVIDERS (from Mental Health) ===
export interface Provider {
  id: string;
  name: string;
  slug: string;
  qualifications: string;
  canPrescribe: boolean;
  bestFor: string[];
  averageCost: string;
  canadianContext?: string;
}

export interface TherapyType {
  id: string;
  name: string;
  acronym: string;
  summary: string;
  bestFor: string[];
  whatToExpect: string;
}
```

### Step 1.2 — Update navigation (no new routes yet)

Modify `components/layout/Header.tsx` to include the new navigation items. The links will point to routes that don't exist yet — that's expected. They'll be created in Phases 2 and 3 when there's actual content to render. Next.js will show a 404 for any unvisited link, which is fine during development.

**Desktop nav items:**
- Symptoms (existing → /symptoms)
- Conditions (new → /conditions) — route created in Phase 2
- Topics (dropdown → /topics with sub-items: Sleep, Movement, ADHD) — routes created in Phase 3
- Providers (new → /providers) — route created in Phase 2
- About (existing → /about)

Add a dropdown component for Topics. Use the existing mobile menu pattern but add the new items. Apply the same styling as the current nav links.

### Step 1.3 — Update the homepage

Modify `app/page.tsx` to add new sections below the existing Hero and BodyMap. Each new section should use hard-coded placeholder data that mirrors what the real data will look like — this lets the homepage look complete even before the detail pages exist. Links to pages that don't exist yet are fine (they'll return 404 until Phases 2 and 3 create them).

Sections to add:

1. **Featured Conditions** — 6 cards showing placeholder conditions (e.g., IBS, Depression, Migraine, GERD, Hypertension, Anxiety). Each card has: name, category badge, short tagline, evidence rating badge. Links to `/conditions/[slug]`.
2. **Topic Hubs** — 3 large cards for Sleep, Movement, ADHD. Each card has: icon, hub name, one-line description, "Explore →" link. Links to `/topics/sleep`, `/topics/movement`, `/topics/adhd`.
3. **Find the Right Provider** — brief intro + link to `/providers`.
4. **How We Rate** — brief methodology explanation + link to `/methodology`.

Use the existing Card and Badge components from `components/ui/`. Follow the BodyMap styling pattern (4-column grid, amber accent on hover, lucide icons). Match the existing Hero's section padding (`py-16 md:py-24`) and container (`max-w-7xl mx-auto px-4 sm:px-6 lg:px-8`).

### Phase 1 Scope Limit — IMPORTANT

**Do NOT create any of these in Phase 1:**
- `/conditions/*` routes (created in Phase 2)
- `/topics/*` routes (created in Phase 3)
- `/providers/*` routes (created in Phase 2)
- `/methodology/` or `/disclaimer/` routes (created in Phase 5)
- Empty "coming soon" stub pages for any route
- `lib/data/conditions.ts`, `lib/data/sleep.ts`, etc. (created in their respective phases)

Phase 1 is ONLY: expanded types + updated nav + updated homepage. Nothing else. Run `npm run build` to confirm it builds successfully (the existing routes should still work; the new nav links will show 404s if clicked, which is fine).

---

## PHASE 2: Migrate Condition Data + Create Condition & Provider Routes

This phase creates ALL new routes for `/conditions/*` and `/providers/*` — they don't exist yet from Phase 1.

### Step 2.1 — Create `lib/data/conditions.ts`

Read the data files from these 3 source sites and merge into a single conditions array:

**Source files to read:**
- `extracted-apps/condition-control/lib/data/conditions.ts` (9 conditions)
- `extracted-apps/gut-health-deep-dive/lib/data/conditions.ts` (7 conditions)
- `extracted-apps/mental-health/lib/data/conditions.ts` (6 conditions)

**Transformation rules:**
1. Map ALL conditions to the unified `Condition` interface (defined in Step 1.1)
2. Normalize evidence ratings:
   - Condition Control uses High/Medium/Low/Mixed → map to A/C/D/C respectively
   - Gut Health already uses A-F → keep
   - Mental Health has no ratings → default to B (well-established clinical guidelines)
3. Map categories:
   - Condition Control: metabolic→metabolic, cardiovascular→cardiovascular, pain→pain, digestive→digestive
   - Gut Health: all → digestive
   - Mental Health: all → mental-health
4. Ensure no slug collisions across the three sources
5. Add cross-links: `relatedSymptomSlugs` linking to existing Body Signals symptoms where relevant
6. Add a medical disclaimer to every condition: "This information is for educational purposes only. Consult a healthcare provider for diagnosis and treatment."
7. Use Canadian spelling throughout (colour, behaviour, centre, programme)

### Step 2.2 — Create condition routes and pages

Create these new route files (they don't exist yet):

**`app/conditions/page.tsx`** — Condition library
- Search/filter bar at top
- Category filter tabs (All, Chronic, Digestive, Mental Health, etc.)
- Grid of ConditionCards showing: name, category badge, tagline, evidence rating badge
- Import conditions from `lib/data/conditions.ts`

**`app/conditions/[slug]/page.tsx`** — Condition detail
- Must include `generateStaticParams()` returning all condition slugs
- Breadcrumb: Home > Conditions > [Category] > [Name]
- Hero section with name, category badge, evidence rating, tagline
- Description section
- Symptoms section (list with frequency badges)
- Interventions section (cards with evidence ratings, expandable for mechanism/protocol)
- Lifestyle Factors section (if present)
- Testing Options section (if present, for gut health conditions)
- First Steps section (if present, for mental health conditions)
- Related Symptoms sidebar (cross-links to /symptoms/)
- Sources section (expandable, always visible)
- Disclaimer banner

**`app/conditions/category/[category]/page.tsx`** — Category filter
- Must include `generateStaticParams()` returning all category slugs
- Filtered grid of conditions for that category
- Breadcrumb: Home > Conditions > [Category]

### Step 2.3 — Port provider data and create provider routes

Read `extracted-apps/mental-health/lib/data/` for provider and therapy type data.

Create `lib/data/providers.ts` and `lib/data/therapy-types.ts`.

Add Canadian context to each provider:
- Psychiatrist: "Covered by provincial health plans (OHIP, MSP, etc.)"
- Psychologist: "Covered in some provinces; check your provincial plan"
- LCSW/Counselor: "Typically not covered by provincial health plans; may be covered by employer benefits"

Create these new route files:

**`app/providers/page.tsx`** — Provider guide index
- Hero explaining the different types of mental health providers
- Grid of ProviderCards
- Therapy types section below

**`app/providers/[slug]/page.tsx`** — Provider detail
- Must include `generateStaticParams()` returning all provider slugs
- Provider qualifications, what they can prescribe, what they're best for
- Canadian coverage context prominently displayed
- Crisis resources callout at the bottom

### Step 2.4 — Verify Phase 2 build

Run `npm run build`. Expect these new static pages to generate:
- `/conditions` + N condition detail pages (22 total)
- `/conditions/category/[category]` for each category
- `/providers` + 4 provider detail pages

Zero TypeScript errors required before moving to Phase 3.

---

## PHASE 3: Migrate Topic Hub Data + Create Topic Routes

This phase creates ALL new routes for `/topics/*` — they don't exist yet from Phase 1. Also create a `/topics/page.tsx` index that links to all three hubs.

### Step 3.0 — Topic hub index

Create `app/topics/page.tsx` — a simple index page with three large cards linking to Sleep, Movement, and ADHD. Same styling as the homepage Topic Hubs section but as a dedicated page with a hero.

### Step 3.1 — Sleep data

Read `extracted-apps/sleep-better/lib/data/interventions.ts` (20 interventions).

Create `lib/data/sleep.ts`. Keep the Sleep Better schema almost exactly — it's the best-designed data schema of all the sites. Map to the `SleepIntervention` type.

Build `/topics/sleep/page.tsx`:
- Category filter tabs (Hygiene, Environment, Supplements, Tools, Protocols)
- Grid of intervention cards showing: name, category, evidence rating, safety risk level
- Each card links to `/topics/sleep/[slug]`

Build `/topics/sleep/[slug]/page.tsx`:
- Full intervention detail: description, how it works, protocol steps, dosage (if applicable)
- Safety profile section (prominent — risk level, side effects, contraindications)
- Benefits with individual evidence ratings
- Research summary
- Sources

### Step 3.2 — Movement data

Read `extracted-apps/movement-rx/lib/data/programs.ts` (3 programs with phases).

Create `lib/data/movement.ts`. Map to `MovementProgram` type. Add `evidenceRating: 'C'` to all (evidence-based protocols, limited RCTs).

Build `/topics/movement/page.tsx`:
- Cards for each program showing: name, body part, phase count, equipment needed
- Contraindications warning at top

Build `/topics/movement/[slug]/page.tsx`:
- Program overview
- Phase timeline (visual progression: Week 1-2 → Week 3-6 → Week 7-12)
- Each phase: goals, exercise cards with sets/reps/frequency
- Equipment list
- Contraindications
- Disclaimer: "Consult a physiotherapist or healthcare provider before starting any rehabilitation programme"

### Step 3.3 — ADHD data

Read `extracted-apps/adhd-systems/lib/data/systems.ts` and `tools.ts` (~75 entries).

Create `lib/data/adhd-systems.ts` and `lib/data/adhd-tools.ts`. Map to `ADHDSystem` and `ADHDTool` types. Add `evidenceRating: 'C'` to all systems.

Build `/topics/adhd/page.tsx`:
- ADHD-specific hero: "Systems that work with your brain, not against it"
- Filter by: category (productivity, home, finances, relationships, health) AND difficulty AND impact
- Grid of system cards showing: name, difficulty badge, impact badge, time to implement
- Tools section below

Build `/topics/adhd/systems/[slug]/page.tsx`:
- System detail: description, "Why It Works" section (ADHD-specific explanation)
- Step-by-step implementation (numbered, with tips)
- Common pitfalls section
- Related tools
- Difficulty/impact badges

Build `/topics/adhd/tools/page.tsx`:
- Tool directory: name, description, price, external link
- Group by category

---

## PHASE 4: Wire Cross-Links

### Step 4.1 — Build CrossLinkSidebar component

Create `components/ui/components/CrossLinkSidebar.tsx`:
- Shows "Related on Body Signals" section
- Accepts: `relatedSymptoms?: {name, slug}[]`, `relatedConditions?: {name, slug}[]`, `relatedTopics?: {name, slug}[]`
- Renders as a sidebar on desktop, collapsed section on mobile
- Uses existing Card component styling

### Step 4.2 — Add cross-links to existing symptom pages

Update `app/symptoms/[slug]/page.tsx` to include:
- CrossLinkSidebar showing related conditions (match relatedConditions[].name to conditions data)
- "Learn more" links from relatedConditions to /conditions/[slug] where a condition page exists

### Step 4.3 — Build SearchBar component

Create `components/SearchBar.tsx`:
- Client component with useState for query
- Searches across: symptoms (by name), conditions (by name), ADHD systems (by name), sleep interventions (by name)
- Dropdown results grouped by type
- Links to correct route for each result type
- Add to homepage hero section and header

---

## PHASE 5: Launch Preparation

### Step 5.1 — SEO

Update `app/sitemap.ts` to include all new routes:
- All condition pages
- All topic pages (sleep, movement, ADHD)
- All provider pages
- Methodology and disclaimer pages

Update `app/robots.ts` — no changes needed (allow all).

Add JSON-LD structured data to each page type:
- Conditions: `MedicalCondition` schema
- All pages: `MedicalWebPage` schema
- Homepage: `WebSite` schema with `SearchAction`

Create `app/layout.tsx` metadata:
```typescript
export const metadata: Metadata = {
  title: {
    template: '%s | Body Signals',
    default: 'Body Signals — Your body, explained',
  },
  description: 'Evidence-based health information: symptoms, conditions, and what actually works. Canadian-focused with transparent methodology.',
  // ... Open Graph, Twitter cards
};
```

### Step 5.2 — Disclaimers

Update `components/layout/Disclaimer.tsx`:
- Make it context-aware: different disclaimer text for different sections
- Health pages: "This information is for educational purposes only and is not a substitute for professional medical advice."
- ADHD pages: "These systems are not a substitute for professional ADHD diagnosis or treatment."
- Movement pages: "Consult a healthcare provider before starting any exercise programme."
- Mental Health pages: "If you are in crisis, call 988 (Canada/US) or text HOME to 686868 (Kids Help Phone)."

### Step 5.3 — Analytics

Add a placeholder analytics component `components/Analytics.tsx` that:
- Wraps Google Analytics 4 or Plausible
- Tracks page views automatically via Next.js App Router
- Exports `trackEvent()` function for custom events
- Events to track: search queries, condition views, intervention clicks, "see a doctor" clicks, feedback submissions

### Step 5.4 — Update homepage tagline and metadata

Change the hero tagline from "What your symptoms actually mean" to:
**"Your body, explained — symptoms, conditions, and what actually works"**

Update the About page to reflect the expanded scope.

---

## Execution Order

Run these phases in order. After each phase, run `npm run build` to verify no TypeScript errors. The build should complete with zero errors before moving to the next phase.

1. **Phase 1** → Types + nav + homepage only (~20 min)
   - Expand `types/index.ts` with unified schema
   - Add new nav items to Header (links can 404, that's fine)
   - Add Featured Conditions + Topic Hubs + Providers + How We Rate sections to homepage with placeholder data
   - **No new routes created.** No new data files. The site still builds and runs.

2. **Phase 2** → Migrate conditions + create `/conditions/*` and `/providers/*` routes (~50 min)
   - Create `lib/data/conditions.ts`, `lib/data/providers.ts`, `lib/data/therapy-types.ts`
   - Create `app/conditions/page.tsx`, `app/conditions/[slug]/page.tsx`, `app/conditions/category/[category]/page.tsx`
   - Create `app/providers/page.tsx`, `app/providers/[slug]/page.tsx`
   - Homepage links from Phase 1 now resolve. Replace homepage placeholder data with real featured conditions.

3. **Phase 3** → Migrate topic hubs + create `/topics/*` routes (~50 min)
   - Create `lib/data/sleep.ts`, `lib/data/movement.ts`, `lib/data/adhd-systems.ts`, `lib/data/adhd-tools.ts`
   - Create `app/topics/page.tsx` + all Sleep, Movement, ADHD route files
   - Homepage Topic Hub links now resolve.

4. **Phase 4** → Wire cross-links + search (~20 min)
   - Build CrossLinkSidebar component
   - Add cross-links to existing symptom pages (symptoms ↔ conditions)
   - Build SearchBar component and add to header + homepage hero

5. **Phase 5** → SEO + disclaimers + analytics + `/methodology` + `/disclaimer` routes + final polish (~25 min)
   - Create `app/methodology/page.tsx` and `app/disclaimer/page.tsx`
   - Update sitemap with all new routes
   - Add JSON-LD structured data
   - Make Disclaimer component context-aware
   - Add Analytics wrapper component
   - Update homepage tagline and About page

**Total estimated execution time: ~2.75 hours in Claude Code**

---

## Quality Checklist (verify after completion)

- [ ] All TypeScript types compile with zero errors (`npm run typecheck`)
- [ ] All pages build statically (`npm run build` — check page count)
- [ ] Evidence ratings appear on every condition and intervention
- [ ] Canadian spelling used throughout (colour, behaviour, centre)
- [ ] Medical disclaimer visible on every health page
- [ ] Crisis numbers visible on mental health pages
- [ ] Cross-links work bidirectionally (symptoms ↔ conditions)
- [ ] Navigation includes all new sections
- [ ] Homepage shows all content types
- [ ] Sitemap includes all new routes
- [ ] No "studies show" or "research proves" without specific citations
- [ ] Every condition has at least one source citation
