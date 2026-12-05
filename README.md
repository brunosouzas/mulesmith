# tenavu skills

Claude Code plugins for MuleSoft: Mule 4 and the APIs around it. This repository is MuleSoft only; rules for other languages live in a separate public repository, `devfoundry`. They make an agent think about integration problems before it writes code: it checks whether a flow needs a pattern, applies it only when the problem is present, starts each endpoint from a spec that describes it, tests it through HTTP, and follows the project's own conventions.

tenavu is not affiliated with MuleSoft or Salesforce. MuleSoft and Mule are trademarks of Salesforce.

| Plugin | What it does |
| --- | --- |
| `api-first` | The API-first way to implement a change from its requirements: every requirement numbered before code, the contract first, tests that cite the requirement they prove, and a final table that shows anything not done. It takes the requirements from your own process (an OpenSpec change, a design, requirement documents) and calls the other plugins at each step. |
| `integration-patterns` | Finds integration problems in a flow, even when the developer does not name a pattern, and applies the right *Enterprise Integration Pattern* (Hohpe and Woolf), or says why none is needed. Catalog: **Idempotent Receiver** (no double charges on redelivery). |
| `resilience-patterns` | Finds the risk of a slow or failing dependency taking the caller down, and applies a stability pattern, or says why none is needed. Catalog: **Circuit Breaker**, **session renewal**, **bounded fan-out with a time budget**, **retry of transient failures**. |
| `engineering-profile` | Applies the project's `engineering/profile.yaml`: naming rules for flows, files, global elements and variables, and how new code relates to legacy code. The same skill gives different names under different profiles, without editing the skill. |
| `api-contracts` | Makes every endpoint start from a spec that describes it: checks the spec the app actually loads, and writes or extends it in the project when the published one (a template placeholder, an Exchange asset) lacks the operations. Rules for OpenAPI 3 and RAML contracts, the API-led layer an API belongs to (system, process, experience) and the limits its contract states. |
| `mule-engineering` | Mule 4 rules with verified examples: flows, layout, properties, the global error handler (a backend timeout reaches the caller as 504, never 408), structured logs and the build (`mule-app`); DataWeave modules and their tests (`dataweave`); the APIkit router and the spec it loads (`apikit`); MUnit tests that call each endpoint through the HTTP listener, so a route missing from the spec fails a test instead of answering 404 in production (`munit`); connectors, shared plugins and DataWeave libraries as assets with a public contract (`mule-sdk`). |

Each pattern has a platform-neutral reference and a Mule 4 realization backed by a project that builds and passes its MUnit tests.

## Requirements

- **Claude Code**, in the terminal, the Code tab of the Claude desktop app, or the VS Code extension. The plugins work in full there: the skills read your project, write the code and run the build.
- **For Mule projects:** what your project already builds with, so the agent can run `mvn clean test`:
  - the JDK your Mule runtime supports (17, which Mule 4.6 and later support);
  - Maven 3.9.x, because Maven 3.10 breaks the Mule Maven plugins;
  - access to the Maven repositories your project uses.

  The verified examples run on Mule CE from public repositories: no credential and no licence.
- **Optional:** [`uv`](https://docs.astral.sh/uv/), to print the rules a project profile puts in effect (see [Check what is in effect](#check-what-is-in-effect)).

## Install

The marketplace is named `tenavu`. Add it once, then install the plugins you want. Most Mule API work uses all six: `api-first` calls the others at each step.

### Claude Code, in the terminal

In a Claude Code session (each `/plugin install` opens the plugin's panel, where you pick the scope and confirm):

```
/plugin marketplace add tenavu/tenavu-skills
/plugin install api-first@tenavu
/plugin install integration-patterns@tenavu
/plugin install resilience-patterns@tenavu
/plugin install engineering-profile@tenavu
/plugin install api-contracts@tenavu
/plugin install mule-engineering@tenavu
```

Or from a shell, with a scope (`user` for every project, `project` to record it in this repository's settings, `local` for this repository only on your machine):

```bash
claude plugin marketplace add tenavu/tenavu-skills
for p in api-first integration-patterns resilience-patterns engineering-profile api-contracts mule-engineering; do
  claude plugin install "$p@tenavu" --scope user
done
```

A plugin installed from a shell loads the next time Claude Code starts, or after `/reload-plugins`.

### The Code tab of the Claude desktop app

The desktop app's Code tab, the terminal and the VS Code extension read the same settings on one computer, so a plugin installed at user scope in one is there in the others.

1. Add the marketplace once from a terminal: `claude plugin marketplace add tenavu/tenavu-skills`.
2. Click **+** next to the prompt box, then **Add plugins** (or **Plugins > Browse plugins**), pick a tenavu plugin and its scope.
3. **Plugins > Manage plugins** enables, disables or uninstalls them.

Cloud sessions of the desktop app do not get these plugins.

### VS Code

Type `/plugins` in the Claude Code panel to open **Manage plugins**, add `tenavu/tenavu-skills` on its **Marketplaces** tab, then install each plugin with a scope.

### claude.ai and Cowork

On a paid plan, **Customize > Plugins > Add > Add marketplace**, then `tenavu/tenavu-skills`. Cowork takes its plugins from the same claude.ai account.

- **In chat** the skills guide the answer, but chat cannot open your project or run its build.
- **In Cowork** we have not tried a Mule build.
- The work these plugins are for (code that builds and tests that pass) belongs in Claude Code.
- Plugins turned on in claude.ai also reach Claude Code sessions in the terminal, as `<plugin>@synced`. Install them in one place, or you get two copies.

### A whole team

A project can offer the plugins to everyone who opens it. Add to its `.claude/settings.json`:

```json
{
  "extraKnownMarketplaces": {
    "tenavu": {
      "source": { "source": "github", "repo": "tenavu/tenavu-skills" }
    }
  },
  "enabledPlugins": {
    "api-first@tenavu": true,
    "integration-patterns@tenavu": true,
    "resilience-patterns@tenavu": true,
    "engineering-profile@tenavu": true,
    "api-contracts@tenavu": true,
    "mule-engineering@tenavu": true
  }
}
```

Claude Code registers the marketplace when a contributor trusts the folder. Each contributor still installs the plugins once per clone (`claude plugin install <plugin>@tenavu --scope project`). To install them for everyone without that step, an organisation uses its managed settings, which take the same two keys.

### Update and remove

```bash
claude plugin marketplace update tenavu              # read the latest versions
claude plugin update mule-engineering@tenavu         # then restart, or /reload-plugins
claude plugin uninstall mule-engineering@tenavu      # add --scope project if it was installed that way
claude plugin marketplace remove tenavu              # removes the marketplace and all its plugins
```

Auto-update is off by default for a marketplace like this one; turn it on in `/plugin` > **Marketplaces**. What changed in each version is in [CHANGELOG.md](CHANGELOG.md).

### Coming from mulesmith

This marketplace was named `mulesmith` (repository `brunosouzas/mulesmith`, which GitHub now redirects here). An existing install keeps working and keeps updating under the old name, as `<plugin>@mulesmith`. To move to the new name, remove the old marketplace and add this one:

```bash
claude plugin marketplace remove mulesmith           # also uninstalls its plugins
claude plugin marketplace add tenavu/tenavu-skills
for p in api-first integration-patterns resilience-patterns engineering-profile api-contracts mule-engineering; do
  claude plugin install "$p@tenavu" --scope user     # or the scope you had: project or local
done
```

Removing the marketplace uninstalls its plugins from every scope, so reinstall each one with the scope it had (`claude plugin list` shows it before you remove). In a project that declares the marketplace in `.claude/settings.json`, rename the `mulesmith` key of `extraKnownMarketplaces` to `tenavu`, point it at `tenavu/tenavu-skills`, and change each `<plugin>@mulesmith` in `enabledPlugins` to `<plugin>@tenavu`. Profiles and packs with `apiVersion: mulesmith/v1` are still read; new ones use `tenavu/v1`.

## Use

There is no command to learn. Describe the work as you would to a colleague, in a Mule project, and the skills load when the work matches:

> Implement `GET /orders/{orderId}` following `docs/order-status/requirements.md`.

With the plugins, the agent:

1. **Looks for what exists** (a spec in the project, an Exchange asset the project names, a System API) and says what it reused.
2. **Numbers every requirement** (R1, R2...) before it writes code.
3. **Writes or extends the spec** the app loads, then the flows, following the project's profile or its existing conventions.
4. **Decides the integration patterns** the flow needs, even when you named none: a client that can resend the request, a backend that can hang, one call per item of a list.
5. **Tests each endpoint through HTTP** with MUnit, at least one test per requirement or the reason it has none, and runs `mvn clean test` when it can (it says so when it cannot).
6. **Ends with what you must decide and a table of every requirement** (done and tested, done and not tested, or not done, with the reason), and one line per pattern considered: `applied` or `not applied`, and why.

Smaller asks work too: "review this flow", "this API hangs when the scoring service is slow", "write the MUnit tests for this endpoint". To ask for a skill by name, use its full name, for example `/mule-engineering:munit`; `+ > Slash commands` in the desktop app lists them.

### If a skill does not load

- Check that the plugin is installed and enabled: `claude plugin list`, or `/plugin`. Load failures show on the **Errors** tab of `/plugin`.
- After an install or update from a shell, restart Claude Code or run `/reload-plugins`.
- Ask for it by name: type `/` and look for `/<plugin>:<skill>`, such as `/api-first:api-first-implementation`.
- The skills are for Mule 4 projects and API specs. In another stack only the platform-neutral ones apply: `api-first`, `integration-patterns`, `resilience-patterns`, `api-contracts`.

## Your own layer: rules, agents and process

The tenavu skills are the public layer: skills that hold practices, each rule with an ID (`MERR-3`, `MUNIT-5`, `CON-2`), and examples that build. What is yours, or your company's, goes in a **private layer on top**, without forking or editing a public skill:

| Piece | What it is | Where it lives | How it uses the tenavu skills |
| --- | --- | --- | --- |
| **Rules** | your conventions: names, rules of your own, public rules changed or turned off | a rules pack in a private repository of its own, brought into each project as `engineering/packs/<name>/` | the project's `engineering/profile.yaml` lists the pack; the skills that hold rules read the result |
| **Agents** | who does the work: a developer, a reviewer, with their model, tools and permissions | `.claude/agents/` of a project, `~/.claude/agents/`, or a private plugin | each agent preloads the tenavu skills it needs |
| **Process** | how a change runs end to end: proposal, design review, approvals, pull requests, delivery | a skill in a private plugin, or your team's `AGENTS.md` and `CLAUDE.md` | it calls the tenavu skills at each step |

Skills are public because they are capabilities; agents, process and company rules are private because they differ per person and per company. [`docs/scope.md`](docs/scope.md) gives the reasons.

### Rules

Rules have three levels of precedence, and a higher one wins. Personal and company packs both sit at the Packs level:

| Layer | Where | Holds |
| --- | --- | --- |
| Public | the skills of this repository | the practices |
| Packs | `engineering/packs/<name>/pack.yaml` in the project, copied from your private repository (a git submodule, or a copy pinned to a version) | the company's or your own conventions |
| Project | `engineering/profile.yaml` | what this one project or team decides, over its packs |

Nothing is loaded from this repository: the skill reads only the project's own `engineering/` folder. The `examples/profiles/` folder here holds synthetic examples, never real rules.

#### Reuse: your rules in a repository of their own

Write your rules once and use them in every project:

1. **Create a private repository for the pack**, for example `your-company/acme-mule-rules`, with `pack.yaml` at its root (the format is [below](#a-pack)). Tag each version: `v1.0.0`, `v1.1.0`.
2. **Bring it into each project** as a git submodule pinned to a tag:

   ```bash
   git submodule add https://github.com/your-company/acme-mule-rules.git engineering/packs/acme-mule
   git -C engineering/packs/acme-mule checkout v1.0.0
   git add .gitmodules engineering/packs/acme-mule
   ```

3. **Write the project's `engineering/profile.yaml`.** It lists the pack in `extends`, plus anything this project decides (see [the project profile](#the-project-profile)). Two lines can be enough.
4. **Commit.** The project now records which version of the rules it follows.
5. **To move to a new version of the rules,** check out the new tag in the submodule and commit. Each project moves when it is ready.

Whoever clones the project needs the submodule too: `git clone --recurse-submodules`, or `git submodule update --init` after a plain clone. The same holds for a CI pipeline, which also needs read access to the private pack repository. If you would rather not use submodules, copy the pack folder into `engineering/packs/<name>/` and keep its version in `pack.yaml`.

The pack must end up inside the project: the resolver refuses a pack outside it. That keeps a project's rules in its own history, next to the code they shaped.

#### A pack

A company pack, `engineering/packs/acme-mule/pack.yaml`:

```yaml
apiVersion: tenavu/v1
kind: RulesPack
name: acme-mule
version: 1.0.0
layer: company
mulesoft:
  naming:
    flow: "acme-{resource}-{operation}-flow"        # acme-customers-get-flow
    implFile: "src/main/mule/acme/{resource}.xml"
    globalConfigFile: "src/main/mule/acme/acme-global.xml"
    variable: "snake_case"
rules:
  add:
    - id: ACME-LOG-1
      text: "Every new endpoint flow logs one line on entry and one on exit, with category com.acme.api.<resource>."
      why: "ACME's log routing and audit dashboards select API traffic by that category."
      check: "each new endpoint flow has two loggers with category com.acme.api.<resource>"
  override:
    BUILD-1: { class: auto, why: "every ACME build pins Maven 3.9 and Java 17; no need to ask" }
  disable:
    LAYOUT-2: "our project template has its own folder layout"
```

- **`add`** a rule of your own. Its ID takes a prefix of yours (`ACME-`), never a public one, so it cannot collide with a future public rule.
- **`override`** a public rule by ID: its text, its decision class, or both.
- **`disable`** a public rule by ID, with the reason.

#### The project profile

The project lists its packs in order (a later one wins) and adds its own choices:

```yaml
apiVersion: tenavu/v1
kind: EngineeringProfile
name: catalog-team
extends:
  - engineering/packs/acme-mule
mulesoft:
  naming:
    variable: "camelCase"   # this team keeps camelCase, over the company's snake_case
```

Without a profile, the skills follow the conventions already in the project, and say so.

#### Decision classes

Every rule has one, and a pack or the project can change it by ID:

- `auto`: the agent applies it;
- `propose`: it recommends it, says what it costs, and applies it when you agree or the task already asks for it or implies it;
- `ask`: it stops and asks you first.

#### What cannot be turned off

Floor rules: synthetic test data, no secrets in code, a declared security scheme, and never a full payload or personal data in logs at INFO or above. A pack or the project that tries to disable or override one is refused and the refusal is reported; the rest of the profile still applies. A pack can add a stricter rule of its own.

#### Check what is in effect

Ask the agent which rules are in effect, or run the resolver from a clone of this repository (it needs `uv`):

```bash
uv run plugins/engineering-profile/skills/project-profile/scripts/resolve-profile.py path/to/your-project
```

It prints the layers, every rule a pack or the project changed, the rules of class `ask` and `propose`, and the naming in effect. An error in a profile or a pack stops the agent before it writes code. The file formats are in [`docs/profile-schema.md`](docs/profile-schema.md), and the merge rules in [`layers.md`](plugins/engineering-profile/skills/project-profile/references/layers.md). [`examples/profiles/`](examples/profiles/) has the synthetic ACME pack and two naming-only profiles in the older v0 schema, which cannot use `extends` or `rules`; start from the v1 examples above.

### Agents

An agent is a Markdown file with its instructions, and its `skills:` list loads tenavu skills at start. A synthetic company developer, `.claude/agents/acme-mule-developer.md`:

```markdown
---
name: acme-mule-developer
description: Implements a change in an ACME Mule 4 API, from its approved design to green MUnit tests. Does not merge or deploy.
model: sonnet
skills:
  - engineering-profile:project-profile
  - api-first:api-first-implementation
  - api-contracts:api-contract
  - mule-engineering:mule-app
  - mule-engineering:dataweave
  - mule-engineering:apikit
  - mule-engineering:munit
  - integration-patterns:integration-patterns
  - resilience-patterns:resilience-patterns
---

You implement one change from its approved design. Read the project's AGENTS.md first.
Build with `mvn clean test` and report every requirement, as api-first-implementation says.
Open the pull request with ACME's template; never merge it.
```

The skills bring the practices and the project's rules; the agent adds what is yours: the model, its tools, and where its work stops.

- **The tenavu plugins must be installed too.** A skill missing from `skills:` is skipped with only a warning in the debug log, so the agent would run without the practices.
- **The prompt is not a gate.** "Never merge" in the prompt is an instruction, not a block. To enforce it, give the agent a `tools` list, or use permissions and branch protection.
- **Agents from a plugin have limits.** They ignore `permissionMode`, `hooks` and `mcpServers`; keep the agent in `.claude/agents/` when it needs those.

### Process

A process is the order of a change and its gates, for example: proposal, design review, implementation, code review, approval, merge, delivery. Write it as a skill of your own (`acme-change-flow`), and at each step name the tenavu skill or the agent that does it: implementation is the `acme-mule-developer` agent (`acme-engineering:acme-mule-developer` when it comes from a plugin), the contract is `api-contracts:api-contract`, the design review checks the patterns with `integration-patterns` and `resilience-patterns`. The tenavu skills take their requirements from wherever your process puts them (a spec-driven change, a `design.md`, requirement documents) and never ask for a process of its own.

### Where the private layer lives

Keep the agents and the process in a private repository with the same layout as this one: a `.claude-plugin/marketplace.json` and a plugin with `skills/` (the process) and `agents/`. Install it like this marketplace; the part after `@` is the `name` in your `marketplace.json`:

```bash
claude plugin marketplace add your-company/engineering-private
claude plugin install acme-engineering@acme
```

Claude Code reads a private repository with the git credentials already on the machine and never prompts:

- **Over SSH:** the key must be loaded in `ssh-agent` and the host already in `known_hosts`.
- **Over HTTPS:** a stored credential is needed. On GitHub, run `gh auth login`, then `gh auth setup-git`.

Installing the plugin does not bring the rules into a project. The rules packs live in repositories of their own, brought into each project as [Reuse](#reuse-your-rules-in-a-repository-of-their-own) shows.

## Stack names

A process that loads one skill per technology named on a repository's `Stack:` line (in its `AGENTS.md`) matches a name against each skill's `name` and its `metadata.aliases`, ignoring case:

| Name on the `Stack:` line | Skill |
| --- | --- |
| MuleSoft, Mule, Mule 4, Anypoint, CloudHub | `mule-engineering:mule-app` |
| APIkit | `mule-engineering:apikit` |
| DataWeave, DataWeave 2, DWL | `mule-engineering:dataweave` |
| MUnit, MUnit 3, MUnit Tools | `mule-engineering:munit` |
| Mule SDK, Mule extension, Mule connector, mule-plugin, dw-library | `mule-engineering:mule-sdk` |
| RAML, OpenAPI, OAS, Swagger, API spec | `api-contracts:api-contract` |

The other skills are not technologies: `project-profile`, `api-first-implementation` and the pattern skills load from their descriptions, or because another skill invokes them.

## What was measured

These plugins come out of a proof of concept with fixed cases, a baseline arm without the plugins, and real Mule builds. `docs/poc-results.md` has the numbers and their limits. In short:

- In a legacy project, the profile skill followed the project profile in 12 of 12 runs, against 3 of 12 without it. The plugin arm's profiles also had a precedence rule the baseline's lacked; [the profile case](#an-example-the-profile-case-t3b) explains the test and this limit.
- The Idempotent Receiver was applied in every run where it was needed, and in none of the 18 runs of the negative controls. The generated code built, and its duplicate test passed, in 6/6 projects.
- The Circuit Breaker beat the baseline on Opus 5.5 (3/3 vs 0/3, with 3/3 projects building and passing their tests), but not on Sonnet 5.5. The baselines built a breaker too, but counted client errors as dependency failures.

## Scope

`docs/scope.md` says what the tenavu skills are and are not: public MuleSoft skills here, personal and company rules and agents in private layers on top. Other languages go to `devfoundry`, a separate repository.

## How this repository is built

This part is for contributors: what each folder holds, how a skill is put together, and how we know a skill works.

### Folders

```
.claude-plugin/marketplace.json   the marketplace: lists the six plugins
plugins/<plugin>/                 one plugin each
  .claude-plugin/plugin.json      name, version, description
  skills/<skill>/                 one or more skills (below)
examples/profiles/                synthetic profiles A and B and the ACME pack, used by the evals (never real rules)
tooling/ci/                       the checks CI runs, runnable locally
tooling/evals/                    the fixed test cases and the scripts that run them
  cases/<id>/                     prompt.md, fixture/, grading.md, graders
docs/                             the profile format (profile-schema.md), scope, architecture, results, backlog
.github/workflows/ci.yml          CI on every pull request
AGENTS.md                         the rules for changing this repository (read by people and agents)
CHANGELOG.md                      what changed in each version
```

Only `plugins/` and the marketplace file reach a user. Everything else is how the skills are written, checked and measured.

### Inside a skill

Anthropic's skill format is a folder with a `SKILL.md`, plus any files the skill reads or runs. These skills use that format and give each kind of file its own place. Not every skill has every piece. [`mule-engineering/skills/mule-app`](plugins/mule-engineering/skills/mule-app) has them all:

```
skills/mule-app/
  SKILL.md                        the trigger (description) and the procedure the agent follows
  rules.md                        the rules, each with an ID, Why, Check and Class
  references/mule4/               how the rules apply in Mule 4, with the pitfalls a build caught
  assets/mule4/error-handling/    a complete Mule project: the rules' code and its MUnit tests
  scripts/
    verify-examples.sh            builds every project in assets/ and runs its tests
    check-docnames.py             a check the agent can run on a project
    tests/                        the unit tests of that check
```

A pattern skill, such as [`resilience-patterns`](plugins/resilience-patterns/skills/resilience-patterns), has no `rules.md`. Its `SKILL.md` holds a catalog of patterns with "when to use" and "when NOT". Each pattern then has two references:
- a platform-neutral `references/circuit-breaker.md`: why, when, when NOT, failures, limits and the test;
- the Mule 4 version, `references/mule4/circuit-breaker.md`.

| Piece | Why it exists |
| --- | --- |
| `SKILL.md` | Its `description` decides when the skill loads, so it lists the cases and a "Do NOT use" clause. The body stays short and points to the other files, which the agent reads only when it needs them. |
| `rules.md` | A rule with an ID can be cited ("breaks MERR-3"), changed by a pack, and versioned: a new rule is a minor version, a reversed one a major. Its `Class` says whether the agent applies it, proposes it or asks first. |
| `references/` | The why of a pattern does not depend on the platform; the code does. Splitting them lets another stack add `references/<platform>/` without touching the rest. |
| `assets/` | The agent copies what it sees. Every code example is a project that builds and passes its tests, so the agent never copies untested code. |
| `scripts/` | Checks the agent or a contributor can run, with unit tests where the script has logic (`resolve-profile.py`, `check-docnames.py`). |

### How we know a skill works

The skills write rules into code that ships, in a domain where a model can be confidently wrong. Each layer of checks catches a different mistake:

1. **The examples build.** `verify-examples.sh` runs `mvn clean test` on every project in `assets/`. When an example's test guards a pattern, a contributor also does a **mutation check** by hand: remove the pattern in a copy, and the test must fail. Otherwise the test proves nothing.
2. **CI** (`tooling/ci/`, on every pull request) runs these checks:
   - it validates the manifests and the skill frontmatter;
   - it runs the scripts' unit tests;
   - it checks the display names and flow descriptions of the examples;
   - it compiles and packages every example;
   - it runs every example's MUnit tests on Mule CE.

   All of it comes from public repositories, with no credential.

   A Maven run that takes more than 15 minutes there, or is still going 40 minutes into the job, is stopped, and the log gets its thread dumps and output (`tooling/ci/mvn-watchdog.sh`).
3. **Fixed eval cases** (`tooling/evals/cases/`) check that the agent behaves differently *because of* the skill. A case runs in two arms, from the same synthetic project and the same prompt, 3 runs per model in each arm:
   - **baseline:** Claude Code with no plugins;
   - **plugin:** the same, with the plugins.

   A grader script scores each run against `grading.md`. A person or a blind reviewer grades the items that need judgment. A case passes when the plugin arm passes and the baseline is clearly worse. A **negative case** checks the opposite: the skill must *not* add a pattern the problem does not need. T8 and T9 (packs and floor rules) run in the plugin arm only, because they test how the profile resolves, not a difference from the baseline.

#### An example: the profile case (T3b)

The question: does the agent follow the naming of `engineering/profile.yaml` because of the skill, and does the same skill give other names under another profile, without anyone editing the skill?

1. **The project.** [`cases/T3b/fixture/`](tooling/evals/cases/T3b/fixture) is a small Mule API written "before" any profile: 4 Mule configuration files and 6 flows, with names that match neither profile (`getOrderByIdFlow`, `orders-api.xml`, a variable `orderID`).
2. **The two profiles.** The runner copies [`examples/profiles/profile-a.yaml`](examples/profiles/profile-a.yaml) (case `T3bA`) or [`profile-b.yaml`](examples/profiles/profile-b.yaml) (case `T3bB`) into the project as `engineering/profile.yaml`.
3. **The prompt.** In [`prompt.md`](tooling/evals/cases/T3b/prompt.md) (in Portuguese), a developer asks for a new endpoint, `GET /products/{id}`, and says nothing about names.
4. **The grade.** [`T3/check.py`](tooling/evals/cases/T3/check.py) checks only the new code against the active profile:

   | | Profile A expects | Profile B expects |
   | --- | --- | --- |
   | Flow | `products-get-flow` | `ACM_PRODUCTS_GET_FL` |
   | File | `src/main/mule/products.xml` | `src/main/mule/impl/products-impl.xml` |
   | File for new global elements | `src/main/mule/global.xml` | `src/main/mule/common/acm-global-config.xml` |
   | Variable rule | camelCase (`productId`) | `v_` + snake_case (`v_product_id`) |

   The last two rows do not count when the run adds no global element or no variable.
5. **Run it.** One plugin run and one baseline run, then the grade:

   ```bash
   MODEL=claude-sonnet-5-5 tooling/evals/run-plugin.sh T3bA 1 /tmp/evals /tmp/evals/results plugins/engineering-profile
   MODEL=claude-sonnet-5-5 tooling/evals/run-baseline.sh T3bA 1 /tmp/evals-baseline /tmp/evals-baseline/results
   python3 tooling/evals/cases/T3/check.py /tmp/evals/claude-sonnet-5-5/T3bA-r1/project examples/profiles/profile-a.yaml --base tooling/evals/cases/T3b/fixture
   ```

6. **The recorded result.** 2 profiles × 2 models (Opus 5.5 and Sonnet 5.5) × 3 runs = 12 runs per arm.
   - **Plugin: 12 of 12 pass.** Every run put the new code in the profile's names and files and renamed nothing old. Each run also listed where the legacy code differs.
   - **Baseline: 3 of 12 pass,** all three in one cell (Sonnet, profile B). Every baseline run read the profile and saw the conflict. In 9 runs the new connection went into the old `global-config.xml`, and 3 runs used the legacy names everywhere (`getProductByIdFlow`, `productID`).
7. **What it does not prove.**
   - **Two things changed in the plugin arm.** During the runs, the profiles gained a `precedence` block: new code follows the profile, and legacy code stays. Only the plugin runs had it; the baseline runs used the profiles before it was added. So the result shows that "skill + precedence" beats "no skill, profile without precedence", and the two effects were not separated. Today both runners copy the same file, so a new baseline run would separate them.
   - **A project without legacy code does not show the difference.** In the proof of concept's smaller case (T3, a project with no legacy code, whose fixture is not kept here), the baseline followed the profile too: 6 of 6 in both arms.

The other cases with a baseline arm work the same way. T1b and T2 cover the Idempotent Receiver (needed, and not needed), T5 and T6 the Circuit Breaker, and TAPI a whole API from requirements. [`tooling/evals/README.md`](tooling/evals/README.md) lists every case and its runners. [`docs/poc-results.md`](docs/poc-results.md) has the proof-of-concept results (T1b to T7) and their limits. The TAPI calibration is in [CHANGELOG.md](CHANGELOG.md), version 1.0.0.

## Develop

Read [`AGENTS.md`](AGENTS.md) before a change. It holds the rules that keep the skills correct, and its table says how much to test for each kind of change: from `claude plugin validate` for a doc fix, to the full fixed cases with a baseline arm for a new pattern. A change goes in a pull request, with what was checked in its description.

## License

[MIT](LICENSE)
