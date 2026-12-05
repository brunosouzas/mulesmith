# Changelog

## Unreleased

`resilience-patterns` 1.2.3: the fan-out example's `deadline-stops-the-retries-test` failed on a slow machine, where its 150 ms deadline could pass during the login and the search, before the first shipment read. The deadline is now 5 s ahead and a spy holds the first attempt for 5 s, so only a login and search slower than 5 s would fail it. The testing advice in `bounded-fan-out.md` and `retry.md` says the same. The flows are unchanged.

Renamed from mulesmith to **tenavu**, the family name of the maintainer's Mule products: a product name may not carry a recognisable part of a Salesforce mark (MULE). The marketplace is now `tenavu` and the repository `tenavu/tenavu-skills` (GitHub redirects `brunosouzas/mulesmith`); plugin and skill names are unchanged. An existing install keeps working under `@mulesmith`; the README's "Coming from mulesmith" says how to move. The profile `apiVersion` is now `tenavu/v1`; `mulesmith/v1` is still read.

| Plugin | Version | What changed |
| --- | --- | --- |
| `engineering-profile` | 1.1.0 | `resolve-profile.py` reads `apiVersion: tenavu/v1` and still reads `mulesmith/v1`; the docs and the eval fixtures write `tenavu/v1` |
| `api-contracts`, `api-first`, `integration-patterns`, `mule-engineering`, `resilience-patterns` | 1.1.2, 1.0.2, 1.0.4, 1.2.3, 1.2.2 | The homepage and repository in the manifest, and the project's name in the rules' prose |

The verified examples and the eval fixtures run on Mule CE (4.9.0) from public repositories: no Enterprise runtime, element, connector or Maven credential. CI can now run the examples' MUnit tests.

| Plugin | Version | What changed |
| --- | --- | --- |
| `integration-patterns` | 1.0.3 | The Idempotent Receiver example and its Mule 4 realization consume from JMS (ActiveMQ) instead of Anypoint MQ, which needs the Enterprise runtime; a fifth test shows the broker redelivering a rejected message |
| `mule-engineering` | 1.2.2 | The examples' transforms are DataWeave in `set-payload`; `app.runtime` 4.9.0, `requiredProduct` `MULE`, no Anypoint Exchange repository in the poms |
| `resilience-patterns` | 1.2.1 | The same changes to its two examples |

In `tooling/evals`, the fixtures and reference solutions changed the same way; case T1b's queue, prompt and rubric name ActiveMQ (JMS) instead of Anypoint MQ. The fixtures of every case that has one (T1b, T2, T3b, T5, T6, T8, T9, TAPI) now declare Mule CE, so no run of these cases is comparable with earlier ones.

`mule-engineering` 1.2.1: the descriptions of `mule-app`, `dataweave`, `munit` and `mule-sdk` no longer say they supersede the skills of brunosouzas/agent-skills, which is archived; `docs/scope.md` no longer points delivery to its `delivery` plugin.

Renamed from devFoundry (repository `devfoundry-plugins`) to Mulesmith (repository `mulesmith`). The marketplace is now `mulesmith`; plugin names are unchanged. The profile `apiVersion` is now `mulesmith/v1` (it was `devfoundry/v1`): change it in your profiles and packs. `docs/scope.md` says the repository is MuleSoft only; other languages go to a separate repository, `devfoundry`.

## 1.1.0, 2026-11-20

The rules from the first use of the plugins on a real repository, and a README for newcomers. Every behaviour a new rule rests on was reproduced in a Mule 4.9.5 project with MUnit 3.4 first, or seen in that repository. No rule says the opposite of what it said in 1.0.0, so this is a MINOR release.

| Plugin | 1.0.0 | 1.1.0 |
| --- | --- | --- |
| `mule-engineering` | 1.0.0 | 1.2.0 |
| `resilience-patterns` | 1.0.0 | 1.2.0 |
| `api-contracts` | 1.0.0 | 1.1.1 |
| `integration-patterns` | 1.0.0 | 1.0.2 |
| `api-first` | 1.0.0 | 1.0.1 |
| `engineering-profile` | 1.0.0 | 1.0.1 |

What 1.1.0 holds:
- **New rules:**
  - MUNIT-7: never `expectedErrorType` with a validation;
  - MERR-3: a connection timeout, since `responseTimeout` does not bound the connect;
  - DW-7 and DWTEST-1: check the type before literal `match` cases;
  - DW-1: a module path of identifiers;
  - NFR-1: a pattern's chosen values in the spec;
  - plus rules for adding to an existing project (layout, error handling, logging, a shared properties file).
- **Resilience:** a bounded fan-out still takes the time budget and bounded concurrency when its worst case passes the caller's wait. The fan-out example raises its exhausted-retries error outside the handler.
- **README:**
  - install on every surface, and how to use the plugins;
  - your own layer of rules, agents and process, with rules packs reused from a repository of their own;
  - how the repository is built and tested.
- **Layout:** the example profiles moved to `examples/profiles/` and the format to `docs/profile-schema.md`.

The entries below were written as the work went in.

### Changed
- The README covers requirements, installing in the terminal, the desktop Code tab, VS Code, claude.ai and Cowork, and for a team; update and remove; how to use; your own layer of rules, agents and process, with rules packs reused from a private repository by git submodule; and how the repository is built and tested, with the profile eval case worked through and its limits.
- The example profiles and pack moved from `profiles/examples/` to `examples/profiles/`, and the profile format from `profiles/SCHEMA.md` to `docs/profile-schema.md`. A top-level `profiles/` read as the place a project's rules are loaded from; they are loaded from the project's own `engineering/`. The skills' references to the format follow: `engineering-profile` 1.0.1, `api-contracts` 1.1.1.

### Added
- The other thirteen gaps from the first use on a real repository. The behaviours they rest on were reproduced in a Mule 4.9.5 project first (a `raise-error` inside a handler, a hyphen in a module path, an empty `munit:behavior`), or seen in that repository. `mule-engineering` 1.2.0, `api-contracts` 1.1.0, `api-first` 1.0.1, `integration-patterns` 1.0.2, `resilience-patterns` 1.2.0.
  - `mule-app`: LAYOUT-2 and MERR-1 say what a new file or flow does in an existing project with another layout or no global handler; MLOG-1 gives the one-line JSON text form for a shared `log4j2.xml`, and why a `write` without `output text/plain` is logged escaped; CFG-3 says a properties file is global to the application; the steps say to translate an error with `error-mapping`, since a `raise-error` inside a handler logs an ERROR with a stack trace even with `logException="false"`.
  - `munit`: pitfalls for lazy initialization, an empty `munit:behavior` (the whole application fails to deploy) and `xmlns:doc`.
  - `dataweave` DW-1: every folder on a module's path is an identifier; `dwl::order-status::...` fails to parse.
  - `api-contracts` NFR-1: the values a pattern chose go in the spec's description.
  - `api-first`: a `docs/<slug>/requirements.md` is a requirements source.
  - `integration-patterns`: a read-only flow gets a one-line "not applied".
  - `resilience-patterns`: a bounded fan-out whose N is bounded but whose worst case goes past what the caller waits still takes the budget and the bounded concurrency, in the reference and in the skill's matching table; the fan-out example raises its exhausted-retries error after the `try`, not inside the handler (three ERROR logs in its tests down to one, from the session renewal, which the reference explains).
- Three rules from the first use of the plugins on a real repository, each behaviour reproduced in a Mule 4.9.5 project with MUnit 3.4 before the rule was written. `mule-engineering` 1.1.0, `resilience-patterns` 1.1.0, `integration-patterns` 1.0.1.
  - MUNIT-7 (`auto`): a test that asserts or verifies anything after the flow fails catches the error with `try` and `on-error-continue`; never `expectedErrorType` with a `munit:validation`, which MUnit then skips, so the test passes whatever the flow did.
  - MERR-3 now asks for a connection timeout from a property too (`sockets:tcp-client-socket-properties connectionTimeout`): `responseTimeout` does not bound the TCP connect, and a host that did not answer the connect failed after about 30 s instead of 2.2 s with a 1 s connection timeout. Every HTTP request config of the verified applications sets one, and the resilience references count it in every worst case (retry, circuit breaker, the bounded fan-out's budget).
  - DW-7 and DWTEST-1: a `match` on literal cases checks the type first, since `"3" match { case 3 -> ... }` takes the `case 3` branch; the tests try a literal as the wrong type.
- Stack names: the technology skills carry `metadata.aliases`, the names people write on the `Stack:` line of a repository's `AGENTS.md` (`Stack: Mule 4, MUnit, DataWeave`), so a process that loads one skill per technology finds them: `mule-app` (MuleSoft, Mule, Mule 4, Anypoint, CloudHub), `apikit`, `dataweave` (DataWeave 2, DWL), `munit` (MUnit 3, MUnit Tools), `mule-sdk` (Mule extension, Mule connector, mule-plugin, dw-library), `api-contract` (RAML, OpenAPI, OAS, Swagger, API spec). They replace the aliases the retired `mulesoft` and `api` plugins of agent-skills carried. `mule-engineering` 1.0.1, `api-contracts` 1.0.1.

## 1.0.0, 2026-11-19

The first stable release. Every plugin is 1.0.0. From here on, versions follow the rules in each `rules.md`: a new rule is a MINOR version, a rule that now says the opposite is a MAJOR one, clearer wording a PATCH, and marking a rule `(floor)` or removing the mark is MAJOR.

What 1.0.0 holds:
- `engineering-profile`: the project profile with rules packs, floor rules and decision classes (`auto`, `propose`, `ask`), resolved by `resolve-profile.py`.
- `api-first`: requirements to tests, with reuse first and a "Decisions for you" section.
- `api-contracts`: contract first, REST rules, API-led layers and the limits a contract states.
- `mule-engineering`: `mule-app`, `dataweave`, `apikit`, `munit` and `mule-sdk`, with verified examples.
- `integration-patterns`: Idempotent Receiver.
- `resilience-patterns`: Circuit Breaker, session renewal, a bounded fan-out with a time budget, and retry of transient failures.
- CI with no credentials, and the full-API benchmark `TAPI` (a calibration with one run per arm on Opus scored 15/15 with the plugins against 13/15 without them).

The entries below were written as the work went in.

### Added
- `mule-engineering` 0.5.0, skill `mule-sdk`: connectors, shared Mule plugins and DataWeave libraries as assets with a public contract (ASSET-1, ASSET-2, both `auto`), ported from the `mule-sdk` skill of brunosouzas/agent-skills with the same IDs. `docs/backlog/eip-from-agent-skills.md` keeps the EIP rules of that repository's `mulesoft` skill (Dead Letter Channel, Correlation Identifier, Publish-Subscribe, EIP-1 to EIP-8) as the source for patterns `integration-patterns` does not have yet. With this, every rule of agent-skills' `mulesoft` and `api` plugins is ported, covered by another rule, or moved to the maintainer's private layer.
- The full-API benchmark, case `TAPI` in `tooling/evals/cases/`: a whole System API (`GET /jobs`, `GET /jobs/{jobRef}`) from synthetic requirements over a fictional SOAP backend with a login session, an encoded query and N+1 reads, starting from a synthetic company template that builds and passes its tests. A 15-item rubric (`grading.md`), a script grader for the checkable items (`grade.py`), a blind review brief, and both runners accept the case with `mvn` pre-approved. It replaces the private full-API case used during development.
- CI with no credentials (`.github/workflows/ci.yml`): the plugin manifests, the scripts' unit tests, the display-name check on the examples in the mule-app layout, and every verified example compiled and packaged with MuleSoft's public repositories (`tooling/ci/`). It catches XML that does not parse or breaks a schema and a pom that does not resolve; MUnit needs MuleSoft's EE repository and stays local (`verify-examples.sh`).
- `api-contracts` 0.4.0: API design as rules, not architecture. LAYER-1 to LAYER-4 (`auto`): an API names its API-led layer (an assumed one goes in "Decisions for you") and keeps to its responsibility (a System API hides its backend and carries no channel rule, a Process API reaches backends through System APIs, an Experience API shapes data for one channel); LAYER-5 (`propose`, the same decision as api-first AFI-6): a new, skipped, split or merged layer is one recommendation with its costs, and until it is decided the agent builds what the requirements describe. NFR-1 (`auto`): every limit the code enforces is in the contract with its error; a value the requirements lack is chosen as the pattern says and listed as an assumption, a value the code does not enforce is an open question. 57 public rules: `propose` AFI-6 and LAYER-5, `ask` AFI-5 and CON-5. `api-first` 0.2.2: AFI-6 names LAYER-5 as the same decision. Solution architecture stays in the team's own process.
- `resilience-patterns` 0.2.0: three patterns join the Circuit Breaker, each with a platform-neutral reference (`session-renewal.md`, `bounded-fan-out.md`, `retry.md`) and one Mule 4 realization (`references/mule4/fan-out-with-session.md`). Session renewal: a cached session the dependency rejects is dropped, the flow logs in again and repeats the call once, never in a loop. Bounded fan-out: a bound on N checked before the first call (`422`), bounded concurrency, and a deadline for the whole request checked before each call (`504`). Retry: only transient failures of calls that are safe to repeat, a few attempts inside the budget, a defined error after the last. Every attempt and login checks the request's deadline; a timeout after its retries is `504`, other transient failures `503`, a login timeout `504` (mule-app MERR-3). Verified example `assets/mule4/fan-out-with-session/` (11 MUnit tests, a carrier stub for the renewal test, six mutation checks). The skill's dependency decisions now ask about cached sessions and the number of calls per request. The missing re-login and the unbounded N+1 calls appeared in every full-API run; retries come with them because a fan-out over a backend that blips needs both.
- Decision classes: every rule with an ID has a `Class:` line, `auto` (the agent applies it), `propose` (it recommends it, says what it costs, and applies it when the developer agrees or the task already asks for it) or `ask` (it stops and asks). All 51 public rules at that point are classified: CON-5 and AFI-5 are `ask`, AFI-6 is `propose`, the rest `auto`. A rule's text says what and its class says how, so an override of the class alone changes how the agent acts. New in `api-contracts`: CON-5 (`ask`), a breaking change to a spec consumers use is the developer's decision; replacing a template's placeholder is not one. A pack or the project changes a class by rule ID with `override: {<ID>: {class: ...}}`, with or without new text; floor rules keep theirs (`profiles/SCHEMA.md`, `references/layers.md`). `resolve-profile.py` reads the classes, applies and reports class overrides, rejects an unknown class and lists the rules of class `ask` and `propose`, and reports a public rule whose `Class:` line is unknown or repeated; its tests check that every public rule declares exactly one class. Versions: `engineering-profile` 0.9.0, `api-contracts` 0.3.0, `mule-engineering` 0.4.0.
- `api-first` 0.2.0: step 0, reuse first. Before creating an API, a spec or a resource, look for the project's specs, the Exchange asset the project names and an existing System API that reaches the same backend, and report each one as reused, extended or not used (AFI-4, `auto`). Publishing, creating an Exchange asset or changing another project's API is a question and a follow-up (AFI-5, `ask`). Calling an existing System API or reaching the backend directly, when the requirements do not say, is a recommendation with its costs (AFI-6, `propose`).
- `mule-engineering` 0.3.0, skills `mule-app` and `dataweave`, ported from the `mulesoft` and `dataweave` skills of brunosouzas/agent-skills with their IDs: display names and flow descriptions (FLOW-2, FLOW-4, with `scripts/check-docnames.py` and its tests), global elements defined once (FLOW-3), layout (LAYOUT-1, LAYOUT-2), properties (CFG-1, CFG-3), the global error handler (MERR-1, MERR-2), structured logs (MLOG-1, MLOG-2), the build (BUILD-1, BUILD-2), and DW-1, DW-2, DW-4 to DW-9 and DWTEST-1. New: MERR-3, a backend timeout reaches the caller as 504 and a failed connection as 503 or 502, never 408. MLOG-2 (no payload or personal data in logs) is a floor rule; from 1.0 on, marking a rule floor would be a MAJOR change. The deliberate changes from the source rules are listed at the top of each `rules.md`. Not ported: the naming rules (FLOW-5, FLOW-6, DW-3), which belong to the profile and private packs, and the deploy and platform rules (PLAT-1, PLAT-3 to PLAT-5). Verified example `mule-app/assets/mule4/error-handling/`, with its mutation checks. The `apikit` example now follows these rules too (display names, flow descriptions, no raw error message in a response, global configuration in `common/`).
- `api-contracts` 0.2.1: CON-2 lists `504`. `api-first` 0.1.1: step 4 names `mule-app` and `dataweave`.
- `engineering-profile` 0.8.0: `project-profile` invokes `mule-app` and `dataweave` for any Mule code.
- `api-first` 0.1.0, skill `api-first-implementation`: requirements inventory (AFI-1), tests traced to requirements (AFI-2), and a final table of every requirement (AFI-3); it calls `project-profile`, `api-contract` and the platform skills, and takes its requirements from the team's own process. `docs/scope.md`: public practices (API-first, API-led) against private processes (spec-driven development, design reviews, approvals).
- Profile layers (`profiles/SCHEMA.md` v1, `apiVersion: mulesmith/v1`): `extends` lists company or personal rules packs (`kind: RulesPack`, in `engineering/packs/<name>/`), and `rules` overrides, disables or adds rules by ID. Public < packs in order < project. Floor rules (`FLOOR-1`, `FLOOR-2`, `APISEC-1`) cannot be disabled or overridden; an attempt is refused and reported. v0 profiles still read. The merge rules ship with the plugin in `project-profile/references/layers.md`. Marking APISEC-1 as floor would be a MAJOR change from 1.0 on; under 0.x it is a minor bump.
- `engineering-profile` 0.7.0: `project-profile` resolves the layers and reports every changed or refused rule; floor rules in `project-profile/rules.md`; `scripts/resolve-profile.py` (validation and the rules in effect, with tests). `api-contracts` 0.2.0 and `mule-engineering` 0.2.0 apply their rules as resolved.
- Synthetic example pack `profiles/examples/packs/acme-mule/`; eval cases T8 (a pack and a project override) and T9 (a pack tries to disable a floor rule).
- `docs/scope.md`: the three layers (public skills, personal and company rules and agents), what is in and out of scope, and the order of the next pieces.
- `api-contracts` 0.1.0, skill `api-contract`: before an endpoint is built, check that the spec the application loads describes it; replace a template's placeholder spec, or write the spec in the project when the published one lacks the operations (CONTRACT-1, CONTRACT-2). RES, CON and APISEC ported from the `api-spec` skill of brunosouzas/agent-skills.
- `mule-engineering` 0.1.0, skills `apikit` and `munit`: the spec the router loads and implementation flows that match it (APIKIT-1 to APIKIT-3), and endpoints tested through the HTTP listener (MUNIT-5), with mocks matched by `doc:name` (MUNIT-6). Verified example `apikit/assets/mule4/local-spec-router/`, with its mutation checks.

### Changed
- `mule-engineering` 0.5.1: BUILD-1 (the pinned Maven, JDK and runtime) and BUILD-2 (no vulnerable dependency) are `propose`, not `auto`. In a new project the task implies them, so the agent applies them; in an existing project, changing a pin or upgrading a library is outside the task, so the agent recommends it with what it costs.
- The profile's names win for shared code too. `engineering-profile` 0.9.1: a new file follows its naming key's pattern even when it serves more than one resource or none (a backend client, a shared module); lists that choice in "Decisions for you", and never creates a folder or name outside the pattern; `mule-engineering` 0.4.1: DW-1's folder is the profile's `dwlFile`, and one folder per domain only without a profile. `resilience-patterns` 0.2.1: the examples' file layout is theirs; with a profile, the profile names the files. the agent fills the placeholder in a fixed order (the key's comment, else the first endpoint that uses the code; never an invented value). `profiles/SCHEMA.md` documents `dwlFile` and `{name}`. In the full-API runs, a backend helper module landed outside the profile's `dwl/{resource}/` without being reported.
- `api-first` 0.2.1: AFI-3 and step 7, the answer has a "Decisions for you" section before the final table, with every question to the developer: the AFI-5 and AFI-6 questions, each requirement left undone because it waits on the developer (an ambiguity, a doubt about which component owns it, a missing value) and each assumption to confirm. Such a requirement is no longer only a row of the table.
- `engineering-profile` 0.6.0: invokes `api-contract` and `munit` for an API endpoint; `legacyCode: keep` does not keep a template's placeholder spec.
- The Circuit Breaker moved from `integration-patterns` into a new plugin, `resilience-patterns` 0.1.0: it is a stability pattern, not an Enterprise Integration Pattern. `integration-patterns` 0.5.0 keeps the book's catalog (Idempotent Receiver). `engineering-profile` 0.5.0 invokes both skills.

## 2026-11-18, bootstrap

### Added
- Repository bootstrap: the `integration-patterns` and `engineering-profile` plugins, migrated from the engineering-plugins proof of concept (see `docs/poc-results.md`).
- `integration-patterns` 0.4.0:
  - references split into platform-neutral files plus Mule 4 realizations (`references/mule4/`);
  - verified examples in `assets/mule4/<pattern>/`;
  - `scripts/verify-examples.sh`.
- Eval tooling in `tooling/evals/`: the fixed cases T1b, T2, T3b, T5 and T6, the runners, and the graders.
- `.claude-plugin/marketplace.json` (marketplace `devfoundry`).
