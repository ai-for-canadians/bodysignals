# Claude Code Prompt — Phase 5: Referral Partnership Scaffolding

**Priority:** Post-launch (Phase 5)
**Prerequisite:** Phase 4 shipped, Legal Language Audit shipped, site is live
**Scope:** Build the infrastructure for contextual referral CTAs across condition, symptom, and topic pages
**Not in scope:** Signing actual affiliate deals (business development, not engineering)

---

## Why this matters

Body Signals's primary revenue path is **contextual referrals to Canadian telehealth, lab, and practitioner services** (Felix, Maple, Rocket Doctor, Tia Health, LifeLabs, Dynacare, Jane App practitioners). The editorial position is already perfect for this: users arrive researching a condition, we explain it evidence-first, and at the natural decision point we say "here's where you can chat with a doctor about it" or "here's where you can get tested." The page does not change; a small, clearly-labelled CTA slot is added.

This prompt builds the tech scaffolding for that flow. It does NOT sign deals — those are business development tasks that happen in parallel. When deals are signed, swapping a placeholder URL for a real affiliate URL is a one-line edit in `lib/data/referrals.ts`.

**Critical architectural decision:** the same infrastructure that sends users to Felix today must be able to send users to an owned sister brand tomorrow (the Path 4 play from `BODY_SIGNALS_MONETIZATION_STRATEGY.md`). Partners are data, not code. Changing a partner from "felixforyou.ca" to "signalshealth.ca" is a single line in the partner registry.

---

## Design principles (non-negotiable)

1. **Editorial independence is visible.** The CTA is always secondary to the content. It is a sidecar, not a call-to-action button at the top of the page.
2. **Evidence ordering is never influenced by commission.** If a rated intervention is "A" evidence and "self-care," it is presented before any referral CTA. Referrals appear at the decision point, not above the evidence.
3. **Every referral is disclosed.** Disclosure appears (a) at the CTA itself ("Disclosure" small link), (b) in the page footer, and (c) on a dedicated `/disclosures` page listing every partner and relationship type.
4. **Users can always skip the referral.** Every CTA shows both the partner and a plain-text fallback: "Or find a provider independently on our [provider directory]."
5. **URL tracking is structured and swappable.** All referral URLs include UTM parameters generated from a central config. Swapping partners or tweaking tracking does not require touching page files.
6. **No JavaScript required for the CTA to work.** Server-rendered link, no client-side redirect, no tracking pixel. Respects the site's no-third-party-trackers posture.
7. **Ratings never change because of commercial relationships.** This is the firewall. It is tested by the `BRAND_VOICE.md` standard and documented in the runbook.

---

## Track R1 — Data model and partner registry

### R1.1 — `types/referrals.ts` (new file)

```typescript
export type ReferralPartnerType =
  | 'telehealth'           // Felix, Maple, Rocket Doctor, Tia Health
  | 'lab'                  // LifeLabs, Dynacare
  | 'practitioner_network' // Jane App, Psychology Today equivalent
  | 'specialist_clinic'    // sleep clinics, ADHD assessors, pelvic health
  | 'sister_brand';        // future: owned fulfillment brand(s)

export type ReferralJurisdiction = 'CA' | 'US' | 'CA+US';

export interface ReferralPartner {
  id: string;                          // stable slug, e.g. 'felix-health-ca'
  name: string;                        // display name, e.g. 'Felix'
  type: ReferralPartnerType;
  jurisdiction: ReferralJurisdiction;
  baseUrl: string;                     // https://www.felixforyou.ca/
  description: string;                 // one-sentence neutral description
  commercialRelationship:              // disclosure copy
    | 'affiliate_paid'                 // we earn a fee per referral
    | 'affiliate_paid_per_booking'     // fee on successful booking only
    | 'no_commercial_relationship'     // we recommend them, we earn nothing
    | 'sister_brand';                  // owned — full disclosure required
  disclosureText: string;              // exact copy shown at CTA
  categories: ReferralCategory[];      // which page types this partner serves
  evidenceOfQuality?: string[];        // why we recommend them (accreditation, reviews, etc.)
  lastReviewed: string;                // ISO date
}

export type ReferralCategory =
  | 'mental_health_consult'
  | 'adhd_assessment'
  | 'sleep_diagnostics'
  | 'general_physician_consult'
  | 'lab_testing'
  | 'physiotherapy'
  | 'dietitian'
  | 'psychology'
  | 'pelvic_health'
  | 'mens_health'
  | 'womens_health'
  | 'weight_management';

export interface ReferralCTAConfig {
  category: ReferralCategory;
  headline: string;                    // "Chat with a doctor about this"
  subtext: string;                     // "Licensed Canadian physicians, evening and weekend availability"
  partners: string[];                  // partner IDs in preferred display order
  fallback: {                          // non-commercial alternative always shown
    label: string;                     // "Or find a provider independently"
    url: string;                       // /providers or similar
  };
}
```

### R1.2 — `lib/data/referrals.ts` (new file)

Partner registry. Placeholder URLs until deals are signed. Every partner entry is commented to note whether it's a real affiliate relationship or a placeholder.

```typescript
import { ReferralPartner, ReferralCTAConfig } from '@/types/referrals';

// PLACEHOLDER ENTRIES — no affiliate relationships signed as of Phase 5 launch.
// When deals close, update `baseUrl` to include affiliate parameters and update
// `commercialRelationship` to reflect the actual arrangement.

export const REFERRAL_PARTNERS: ReferralPartner[] = [
  {
    id: 'felix-health-ca',
    name: 'Felix',
    type: 'telehealth',
    jurisdiction: 'CA',
    baseUrl: 'https://www.felixforyou.ca/',
    description: 'Canadian telehealth for men\'s health, women\'s health, weight management, and birth control.',
    commercialRelationship: 'no_commercial_relationship', // placeholder until deal signed
    disclosureText: 'We have no commercial relationship with Felix at this time. We link to them because they are a licensed Canadian telehealth provider.',
    categories: ['general_physician_consult', 'mens_health', 'womens_health', 'weight_management'],
    evidenceOfQuality: ['Licensed in all Canadian provinces', 'Staffed by CMPA-covered physicians'],
    lastReviewed: '2026-04-10',
  },
  {
    id: 'maple-ca',
    name: 'Maple',
    type: 'telehealth',
    jurisdiction: 'CA',
    baseUrl: 'https://www.getmaple.ca/',
    description: 'On-demand Canadian telehealth with 24/7 physician access.',
    commercialRelationship: 'no_commercial_relationship',
    disclosureText: 'We have no commercial relationship with Maple at this time.',
    categories: ['general_physician_consult', 'mental_health_consult'],
    evidenceOfQuality: ['Licensed nationwide', 'Accepts provincial health plans in Ontario, Alberta, BC'],
    lastReviewed: '2026-04-10',
  },
  {
    id: 'lifelabs-ca',
    name: 'LifeLabs',
    type: 'lab',
    jurisdiction: 'CA',
    baseUrl: 'https://www.lifelabs.com/',
    description: 'Canadian medical laboratory network.',
    commercialRelationship: 'no_commercial_relationship',
    disclosureText: 'We have no commercial relationship with LifeLabs at this time.',
    categories: ['lab_testing'],
    evidenceOfQuality: ['Accredited by Accreditation Canada', 'Provincial health plan coverage in ON, BC'],
    lastReviewed: '2026-04-10',
  },
  // Add remaining placeholders: Rocket Doctor, Tia Health, Dynacare, Jane App
];

export const REFERRAL_CTA_CONFIGS: Record<ReferralCategory, ReferralCTAConfig> = {
  mental_health_consult: {
    category: 'mental_health_consult',
    headline: 'Considering speaking to a professional?',
    subtext: 'Licensed Canadian telehealth providers offer mental health consultations, often with same-day availability.',
    partners: ['maple-ca', 'felix-health-ca'],
    fallback: { label: 'Or browse our provider directory', url: '/providers' },
  },
  adhd_assessment: {
    category: 'adhd_assessment',
    headline: 'Think you might have ADHD?',
    subtext: 'A qualified psychologist or psychiatrist can assess you. These providers offer Canadian assessment services.',
    partners: [],  // add ADHD-specific partners when deals are signed
    fallback: { label: 'Find an ADHD assessor on our provider directory', url: '/providers?specialty=adhd' },
  },
  lab_testing: {
    category: 'lab_testing',
    headline: 'Want to get tested?',
    subtext: 'Canadian labs offer direct-access testing for many markers discussed on this page.',
    partners: ['lifelabs-ca'],
    fallback: { label: 'Ask your physician for a requisition', url: '/providers' },
  },
  // ... rest of the categories
} as any; // TODO: remove cast once all categories populated
```

### R1.3 — URL builder utility

```typescript
// lib/utils/referral-url.ts
import { REFERRAL_PARTNERS } from '@/lib/data/referrals';

export function buildReferralUrl(partnerId: string, pageSlug: string): string {
  const partner = REFERRAL_PARTNERS.find(p => p.id === partnerId);
  if (!partner) return '#';

  const url = new URL(partner.baseUrl);
  url.searchParams.set('utm_source', 'bodysignals');
  url.searchParams.set('utm_medium', 'referral');
  url.searchParams.set('utm_campaign', pageSlug);
  url.searchParams.set('ref', 'bodysignals');

  return url.toString();
}
```

This keeps tracking centralized. When affiliate IDs are added (e.g., `?affiliate_id=XYZ`), it's a single function update.

---

## Track R2 — UI component

### R2.1 — `<ReferralCTA>` component

`components/referrals/ReferralCTA.tsx` — server component (no `'use client'` needed).

Visual: amber-bordered card, slate-900 background, placed in-flow (not floating). Never above the fold. Always accompanied by a visible "Disclosure" link.

```tsx
interface ReferralCTAProps {
  category: ReferralCategory;
  pageSlug: string;
  variant?: 'default' | 'compact';
}

export function ReferralCTA({ category, pageSlug, variant = 'default' }: ReferralCTAProps) {
  const config = REFERRAL_CTA_CONFIGS[category];
  if (!config) return null;

  const partners = config.partners
    .map(id => REFERRAL_PARTNERS.find(p => p.id === id))
    .filter(Boolean);

  return (
    <aside
      className="my-8 rounded-lg border-l-4 border-amber-500 bg-slate-900/50 p-6"
      aria-label="Related services"
    >
      <p className="text-xs uppercase tracking-wide text-amber-500 mb-2">Related services</p>
      <h3 className="text-lg font-semibold text-white mb-1">{config.headline}</h3>
      <p className="text-sm text-slate-300 mb-4">{config.subtext}</p>

      <div className="flex flex-wrap gap-3 mb-4">
        {partners.map(partner => (
          <a
            key={partner!.id}
            href={buildReferralUrl(partner!.id, pageSlug)}
            target="_blank"
            rel="noopener noreferrer sponsored"
            className="inline-flex items-center gap-2 rounded-md bg-amber-500/10 px-4 py-2 text-sm text-amber-400 hover:bg-amber-500/20"
          >
            Visit {partner!.name} →
          </a>
        ))}
      </div>

      <div className="text-xs text-slate-400">
        <a href={config.fallback.url} className="underline hover:text-slate-200">
          {config.fallback.label}
        </a>
        {' · '}
        <a href="/disclosures" className="underline hover:text-slate-200">
          Disclosure
        </a>
      </div>
    </aside>
  );
}
```

Key properties of this component:

- `rel="noopener noreferrer sponsored"` — `sponsored` is the correct value per Google's link relationship guidance for affiliate/commercial links
- Disclosure link is ALWAYS visible, not in a tooltip or hover state
- Fallback link is ALWAYS visible
- No commission rate is encoded in the UI — only the partner name matters
- Compact variant for sidebars (design as needed)

### R2.2 — `/disclosures` page

`app/disclosures/page.tsx` — a single page listing every partner, their commercial relationship, and when the relationship was last reviewed. This is the transparency receipt.

Structure:

1. **Header:** "Our commercial relationships"
2. **Our standard:** "Body Signals is editorially independent. Commercial relationships with linked services do not influence our evidence ratings, content recommendations, or rank ordering. We disclose every relationship on this page and at the point of every link."
3. **Active commercial relationships table:** Partner name, relationship type, what we earn, what we commit to. Empty at launch (no deals signed); populated as deals close.
4. **Non-commercial links table:** Every partner we link to WITHOUT a commercial relationship, with one-line explanations of why we think they are a reasonable option.
5. **Editorial firewall statement:** "If a partner's evidence quality drops below a competitor's, we will change the ranking or remove the link. This has happened [N] times since launch." (Start at 0, update as events occur.)
6. **Complaint channel:** "If you believe we have failed our editorial standard, email editorial@bodysignals.org."

This page is the thing regulators, journalists, and critical readers will look at first. It should be long, honest, and unafraid.

---

## Track R3 — Placement

### R3.1 — Which pages get CTAs

| Page type | Category | Placement |
|---|---|---|
| `/conditions/[slug]` (mental health conditions) | mental_health_consult | After "When to see a professional" section |
| `/conditions/[slug]` (physical conditions with lab-testable markers) | lab_testing | After "Diagnosis" or "What to discuss with your doctor" |
| `/conditions/adhd` | adhd_assessment | After firstSteps section |
| `/symptoms/[slug]` (urgent or routine) | general_physician_consult | After urgency level, before self-care |
| `/topics/sleep/[slug]` | sleep_diagnostics (where relevant) | Below intervention detail, above related content |
| `/topics/adhd/[slug]` | adhd_assessment or none | Sparse — only on systems that imply assessment |
| `/topics/movement/[slug]` | physiotherapy | Below program detail |
| `/providers` page | none | provider directory already serves this function |

Claude Code should grep existing page files, find the right anchor sections, and add the `<ReferralCTA>` component inline. No layout changes.

### R3.2 — Mapping file

Create `lib/data/referral-placements.ts` mapping specific page slugs to CTA categories. This keeps placement data out of page files and makes future edits centralized.

```typescript
export const REFERRAL_PLACEMENTS: Record<string, ReferralCategory> = {
  // Mental health conditions
  'conditions/depression': 'mental_health_consult',
  'conditions/anxiety': 'mental_health_consult',
  'conditions/adhd': 'adhd_assessment',
  // ... etc
};
```

Pages then consume: `const category = REFERRAL_PLACEMENTS[`conditions/${params.slug}`]; return category ? <ReferralCTA category={category} pageSlug={`conditions/${params.slug}`} /> : null;`

---

## Track R4 — Footer and global disclosure

### R4.1 — Footer disclosure line

Add to the site footer (after the existing "For informational purposes only" line added in the Legal Audit):

> *"Body Signals may have commercial relationships with some services linked from this site. See [Disclosures](/disclosures) for details. Commercial relationships do not influence our content or ratings."*

### R4.2 — Update Legal Audit disclaimer page

If `/disclaimer` was built in the Legal Audit, add a section at the end titled "Commercial Relationships and Referrals" that cross-links to `/disclosures`.

---

## Verification

```bash
# Files exist
ls types/referrals.ts lib/data/referrals.ts lib/utils/referral-url.ts
ls components/referrals/ReferralCTA.tsx
ls app/disclosures/page.tsx lib/data/referral-placements.ts

# Build passes
npm run typecheck && npm run lint && npm run build
# Expect 116 pages (115 from Legal Audit + disclosures)

# All referral CTAs link to valid disclosure
rg -n 'href="/disclosures"' components/

# UTM parameters are always present
rg -n "utm_source=bodysignals" lib/utils/referral-url.ts

# rel="sponsored" is on all partner links
rg -n 'rel=".*sponsored' components/referrals/

# No partner ID is referenced in a page file (separation of concerns)
rg -n "felix-health-ca\|maple-ca\|lifelabs-ca" app/ --glob '!disclosures'
# Expect 0 hits — all partner references go through the config/placements files
```

Manual spot check:

1. Open `/conditions/depression` — CTA appears below content, shows Maple/Felix, has visible disclosure link
2. Open `/disclosures` — page lists all partners with accurate "no commercial relationship" status at launch
3. Click a partner link — opens in new tab, URL contains UTM parameters, `rel="noopener noreferrer sponsored"` is present in HTML
4. Open any page without a placement entry — no CTA appears (not every page has one)
5. Open footer — disclosure line present and links to `/disclosures`

---

## Runbook additions

Add to `docs/RUNBOOK.md` a new section: **"Managing referral partnerships."**

Procedures:

1. **Adding a new partner** — what to add to `lib/data/referrals.ts`, required fields, quality-evidence documentation
2. **Activating a commercial relationship** — update `commercialRelationship`, update `baseUrl` with affiliate ID, update `disclosureText`, update `/disclosures` page, create audit entry in commit message
3. **Deactivating a partner** — how to gracefully remove without breaking existing pages (null-check, fallback to `provider_directory`)
4. **Editorial firewall test** — quarterly review: for every active commercial relationship, verify that the partner's evidence quality still beats or matches non-commercial alternatives. If not, demote or remove.
5. **Complaint handling** — `editorial@bodysignals.org` → review within 48h → public update if warranted
6. **Compliance check** — annual review of FTC (US) and Competition Bureau (Canada) guidance on affiliate disclosures; update disclosure text if guidance changes

---

## What this prompt does NOT do

1. **Does not sign affiliate deals.** That's business development. Start that work in parallel: contact Felix, Maple, LifeLabs affiliate teams; evaluate terms; sign deals; return here to flip `commercialRelationship` values.
2. **Does not build a full provider directory.** The `/providers` page remains the placeholder it is today. Provider directory is Phase 6+ (the Psychology Today playbook from the monetization strategy).
3. **Does not build server-side click tracking.** UTM parameters are the v1 tracking layer. Server-side tracking (if needed) is Phase 6+.
4. **Does not add A/B testing.** CTAs are static. Experimentation comes later.
5. **Does not add personalization.** Same CTA for every user on a given page. Personalization triggers "practice of medicine" concerns and is explicitly off the table.
6. **Does not change any evidence ratings.** Firewall. Never. Period.

---

## When deals start closing

The flip from "placeholder, no commercial relationship" to "active affiliate" is a small commit per partner:

```typescript
{
  id: 'felix-health-ca',
  // ...
  baseUrl: 'https://www.felixforyou.ca/?aff=bodysignals_XYZ',
  commercialRelationship: 'affiliate_paid_per_booking',
  disclosureText: 'Body Signals earns a fee when users book a consultation with Felix through this link. This relationship does not influence our content or rankings. See /disclosures for details.',
}
```

One PR per activation, with the `/disclosures` page updated in the same commit. Commit message format:

```
chore(referrals): activate Felix Health affiliate relationship

Per-booking referral fee. Editorial firewall unchanged.
Updated disclosure language and /disclosures page.
```

---

## Merging with the sister-brand path (Path 4)

When the sister-brand decision is made (per `BODY_SIGNALS_MONETIZATION_STRATEGY.md`), adding it to this infrastructure is trivial:

```typescript
{
  id: 'signals-health-sister',
  name: 'Signals Health',
  type: 'sister_brand',
  jurisdiction: 'CA+US',
  baseUrl: 'https://signalshealth.ca/',
  commercialRelationship: 'sister_brand',
  disclosureText: 'Signals Health is owned by the same team that publishes Body Signals. We recommend it only when it is the evidence-best option available; we recommend competitors when they are better. See /disclosures for our editorial firewall details.',
  categories: ['adhd_assessment', 'sleep_diagnostics', 'weight_management'],
  // ...
}
```

The firewall test becomes real when this happens: if Signals Health's evidence rating drops below a competitor's, this infrastructure must remove or demote it. That test is the whole point of the architecture.
