---
name: senior-cv-writer
description: Use when drafting, reviewing, or rewriting a software engineer's CV or résumé - summary, skills lines, experience bullets, project cards, or HTML/PDF CV variants - especially when the source is GitHub activity, ticket lists, or incomplete evidence, and the wording risks reading like a pull-request description, vague, inflated, or junior.
---

# Writing an Evidence-Led Senior CV

A CV sells the engineer to a hiring company. A recruiter with no access to the codebase must understand each line, and the candidate must be able to defend each line in an interview. Senior tone comes from clear responsibility for systems and their scope, not from adjectives or a list of tickets.

## Drafting method

1. **Separate facts from interpretation.** Use supplied work history, verified evidence, and confirmed outcomes. Pull requests, issue titles, and counts are leads to the story, not the story.
2. **Write `responsibility + what the system does + scope`.** Say what the candidate owned or built, and what that system does for the company or its customers.
   - Good: `Built per-customer certificate authorities, so each customer organization can issue signing, encryption, post-quantum, and SSH certificates.`
   - Bad (a pull-request description): `Built the certificate-authority integration: per-organization root and issuer authorities, reconciliation of existing tenants, and fixes to activation and browser enrollment.`
3. **Separate what the system does from a claimed effect.** A clause that says what users can now do is a fact from the work: `so a customer can prove to an auditor that a key lives inside the enclave`. A claimed effect (`improved security`, `faster releases`, `fewer incidents`) needs evidence. Without evidence, end the sentence.
4. **Keep scope, cut mechanics.** Scope shows seniority: kinds of signal (metrics, logs, traces, alerts), which systems are covered, which areas the candidate owns (capacity, scaling, release pipeline). Mechanics read as junior work, even when the work was hard: OS versions, config steps, migration steps, single bug fixes, table or file names. Do not cut a bullet to the minimum either; a bare `Built monitoring and shared ownership of Kubernetes` loses the scope that sells it.
5. **Group related work.** One payment-systems bullet is stronger than separate bullets for 3D Secure, a webhook fix, and a Stripe bug.
6. **Lead with the target role.** For senior backend roles, lead with systems, data, infrastructure, and production responsibility. Keep frontend, desktop, ML, and open-source work when relevant.

## Wording rules

| Prefer | Avoid |
|---|---|
| Words a recruiter knows: `multi-tenant SaaS`, `every key and record belongs to one customer organization` | Internal phrases: `organization-scoped data and API migration`, `tenant reconciliation`, a bare `integration` |
| An area of responsibility: `including capacity, scaling, and the release pipeline` | Vague filler: `configuring resources and release checks`; ticket detail: `set CPU and memory limits for each service` |
| `Owned`, `Built`, `Ran`, `Shared ownership of`, `Contributed to` | `Solely`, `world-class`, `significantly improved`, `robust`, `cutting-edge` |
| `Owned storefront and campaign delivery across product discovery, merchandising, SEO, and landing pages` | A feature list such as `wishlist, sliders, infinite scroll, and more` |
| Generic system labels when names are sensitive | Internal project or customer names without approval |

- Tool and service names belong in the skills lines. A bullet names a tool only when the tool is the point (for example a hardware-isolated enclave).
- Use the claim the facts support: built or designed, live in production or only merged, fixed or only filed, owned or shared. When the evidence does not say, ask the candidate. Use the weaker word only when the facts require it.
- Describe how the candidate works with AI in plain words, as part of how they work. Do not claim practices they do not use (agent swarms, "leads agents like a team").
- Write `solely` only when the candidate wants to put being the only contributor in front.
- Use regular hyphens with spaces for punctuation (`scope - detail`) and keep hyphens inside compound terms (`multi-tenant`, `end-to-end`). Write `3D`, not `3-D`.

## Failures seen in real drafts

- Invented effects: KMS isolation became "strengthening cryptographic key handling", a tenant migration became "establishing clearer ownership", 3D Secure became "enabling strong customer authentication". None of these outcomes was provided.
- Pull-request descriptions: "moved the enclave nodes to Amazon Linux 2023", "gave monitoring its own servers so it cannot take resources from the product", "per-organization root and issuer authorities, reconciliation of existing tenants". The candidate rejected each as a list of closed tickets.

## Final check

- Would a recruiter with no access to the codebase understand every bullet?
- Does any bullet read like a pull-request description or a ticket list?
- Can the candidate defend every verb, scope, and outcome?
- Are unsupported effects, metrics, and seniority claims absent?
- Is the factual master CV the source of truth, with the HTML and print versions and the CV notes kept the same?
- After an HTML CV change, were the rendered PDF pages inspected before export?
