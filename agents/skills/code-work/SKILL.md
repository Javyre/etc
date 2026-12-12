---
name: code-work
description: >-
  Use whenever the subject is code, including its names and comments,
  alongside any other skill the task loads.
---

# Code Work

Owns code understanding, the coding loop, testing, reader order, locality, diff scope, program shape, names, imports, and code comments.

## Understanding

- How: for a nontrivial change, explanation of behavior, or unclear flow or
  ownership, load `./references/how.md`.
- Why: for rationale, a strange or deliberate shape, or history that may constrain a change, load `./references/why.md`.

## References
Load each before the work it names.
- Before writing or reviewing Rust or Zig:
  [`references/rust-code-style.md`](references/rust-code-style.md),
  [`references/zig-code-style.md`](references/zig-code-style.md).
- For a rename, a naming review, or naming a new design:
  [`references/naming.md`](references/naming.md).
- For executable-code design or changes, verification decisions, or review
  of tests and assertions, before choosing implementation or test shape:
  [`references/testing.md`](references/testing.md).
- Before proposing or reviewing primitives, APIs, ownership, seams, phases,
  or composition, in code or in design discussion:
  [`references/systems-design.md`](references/systems-design.md) and
  [`references/mechanics.md`](references/mechanics.md).
- Before implementing work that needs more than one reviewable step, or
  when the user asks how to split it:
  [`references/slices.md`](references/slices.md).
- When trying a code change or comparison is the cheapest way to choose,
  reject, or refine a direction: `$experiment` and
  [`references/experiments.md`](references/experiments.md).
- For taste alignment or an expression choice these rules do not settle:
  [`references/code-expression.md`](references/code-expression.md).

## Coding loop

1. Scope: infer intent and design scope from the request and repository
   contracts. Apply Code Work within them. Preserve project behavior unless
   redesign is in scope.
2. System shape: choose the semantic shape. Write a usage sketch (see
   Sketch) for each interface the change adds or reshapes.
3. Mechanical realization: check that shape against state ownership, data layout,
   movement, control flow, cost, concurrency, and nearby proof. Use code and tests
   to expose mismatches. Fixed-shape mechanical work may start here.
4. Code expression: make the chosen design legible through the shared rules
   below.
5. Feedback:
   - A call site that no longer matches its usage sketch returns to Sketch.
   - Awkward composition or unclear ownership returns to System shape.
   - A fix that repeats the shape of an earlier fix, or a proposal that adds
     a case beside an existing rule, returns to System shape:
     name the class and propose the primitive or invariant that makes both
     follow by construction, before the second point fix.
   - Hidden state, cost, or implementation strain returns to Mechanical realization.
   - Code friction returns to whichever shape it exposes as wrong.
6. Coherence: repeat until system shape, mechanical realization, and code expression
   agree on semantics and mechanics. Ownership, state, control flow, and cost
   must correspond.
7. Self-review: before showing a change, reread the diff as its reviewer
   against these rules: names, shapes, comments. Load `$unslop` for its prose.

Establish the semantic shape before implementation. Use authorized edits and tests
to refine it. Readiness requires Coherence and, after contract or
model changes, completed Fallout.

## Sketch

Before implementing an interface that callers write against, new or
reshaped, internal or public, write its **usage sketch**: the code a caller
would write against the interface you want, before that interface exists.
Usually the sketch is calling code. For a wire format it is a payload, for
configuration the file a user writes, for a command a terminal session. A
good sketch reads like ordinary code, and a reader can still guess from it
alone the state, ownership, and costs the design needs underneath. Two or
three sketches let a reader triangulate a design faster than prose or type
definitions do. Write types, signatures, and layout after the sketch is
convincing; they must make the sketched calls work.

Write the sketch even when nobody will review it. It exposes design problems
before implementation details start to shape the interface: a call that
reads badly, a caller that must hold state it should not own, a failure the
caller cannot handle. Fix them in the sketch, where a change costs a few
lines. While implementing, compare the real call sites with the sketch. When
the implementation would make a call site differ from it, decide that design
change in the sketch first.

A sketch is one coherent piece of code, not a list of features to cover:

- Real case: sketch the use that motivates the design, as a real caller
  would write it. An invented case produces an interface for needs no
  caller has.
- Detail: keep the lines that show the decision and cut setup and plumbing.
  Write the part under discussion in full. An elided `{ ... }`, a
  placeholder name, or a field layout compressed onto one line hides the
  decision the sketch should show.
- Corners: when one sketch cannot show a case the design must handle, such
  as the failure path or a different kind of caller, add a sketch that
  differs in that one respect. Use the same concrete value, such as one
  error or one key, in every alternative so the reader can compare them.
- Result: show what the caller or user sees in the end: the returned value,
  the stored record, the printed output.
- Current state: when the reader does not know the code being changed,
  first show how it works today as a short trace or tree.

Derive each shape from first principles: the system's own state, invariants,
and costs. Precedent checks the derivation for missed constraints; it never
justifies the shape on its own. Compare at most two credible shapes, each in
the strongest form its advocate would build, and recommend one. A comparison
against a weak rival only confirms the favourite. Sketches and reasoning
usually carry the comparison; build a trial only when its result can change
the choice and it costs less than choosing wrong. Proceed on reversible engineering choices. Ask when product
values or irreversible contracts decide the fork. Before committing an
abstraction others will rely on, show its usage sketch in chat so the diff
holds no design surprise. Report any design choice the implementation made
that the sketch did not show.

## Code expression

- Reader order: lead with policy and minimal types; show the public story
  before machinery. Keep private helpers near the code they serve.
- Logical/physical: explain domain behavior first; then map it to state, movement, control, and cost. Keep the correspondence explicit.
- Local fit: follow established project vocabulary and idioms when the
  engineering choice is otherwise tied.
- Grouping: arrange code around the cases and relationships the reader must
  check. Preserve independently reasoned cases even when their bodies match.
  Use rows, columns, spacing, and parallel forms when they expose stages,
  correspondence, or differences.
- Density: keep a small choice at its use. Give substantial computation
  enough space and local scope to reveal its steps. Add intermediate names
  when they carry meaning or make the reasoning easier to check.
- Variety: let local judgment produce variety. Keep equivalent operations
  comparable; let different work take different shapes.
- Character: preserve useful character without manufacturing quirks.
  Stop when further changes merely exchange equally suitable forms.

## Behaviour locality

A reader learns what the code does at the call site, and every jump to a
definition costs them their place. Locality of behaviour (LoB) keeps each
decision readable where it is made. The aim is code that states its intended
behaviour so fully in place that reading it is the check.

- Ownership: keep behaviour and policy in the subsystem, phase, or caller that
  owns the decision.
- Call site: write the operation where it happens, in plain terms: the
  struct literal, the match, the control flow with its locals.
- One rule: when a behaviour appears in several places, write one rule and
  send every case through it. This applies to code paths, product rules,
  and interaction. One rule makes every case correct at once, including
  cases nobody listed, and a reader who knows the rule knows each case
  without checking it. Cases handled one by one each need finding, fixing,
  and testing, and some get missed. When a case seems to need its own
  handling, the rule is usually too narrow. Widen it until the case follows
  from it. Keep a case separate when its meaning differs, say what differs,
  and keep it in the phase that needs it.
- Sharing: one rule means one meaning, not one copy of the text. Two places
  that do the same thing for different reasons stay separate, and local
  duplication is better than reuse that blurs who owns the decision.

## Change scope

- Earned diff: every changed line serves the change or improves the code it
  touches. Fix in place what the change makes wrong or confusing. Report
  wider matches before expanding the diff.

### Fallout

After contract or model changes, trace affected callers, state, control flow,
tests, docs, and change text. Follow retired assumptions through everything
they previously justified, including sites outside the initial diff.

Reconsider each affected site's role under the resulting design. Reshape,
migrate, simplify, or remove it so its owner, interface, names, and mechanics
express the current contract. Follow those changes through their dependents
within scope. Keeping behavior working through adapters or renamed remnants
does not by itself complete the change.

Migrate internal callers and remove the superseded path in the same change.
Retain compatibility only when an external contract requires it. History may
explain a constraint; the current design must explain how the pieces fit.

Complete when affected sites have a current justification, compose coherently,
and preserve the required behavior and cost contracts. Report deferred fallout
with its scope and impact.

## Program shape

- Caller story: prefer direct, procedural, data-oriented flow; keep policy, phase order, and main dataflow visible.
- Explicit inputs: take what callers may vary as arguments, rather than
  deriving it from another input, discovering it, closing over it, or
  retaining it. Deriving what is a true function of an input is fine; retained
  state must earn its place, as a retained allocator sometimes does.
- Concrete shape: preserve user-named shapes unless the user asks to redesign them.
- Plain first: check correctness and easy perf wins before compressing medium or large work; compress only while semantics stay clear.
- Proof ladder: names, visual symmetry, assertions, then types or helpers. Escalate when risk or ownership earns the weight.
- Deletion test: code the reader must leave the call site to read, such as
  a helper, a layer, or a type declared elsewhere, is worth the jump when it
  holds something the call site cannot: owned state, an invariant, real
  mechanics, a cheap proof boundary, or logic that every caller would
  repeat. One caller rarely meets that, so code with one caller stays
  inline, or in the nearest scope the language allows.
- Abstraction cost: remove layers that obscure owner, control, or cost. Traits, macros, and generation must keep hidden work, seam truth, and cost explicit.
- Defensive code: a guard or catch protects a trust boundary, implements an
  explicit failure contract, or handles an observed failure. Internal uncertainty
  puts pressure on the type or owner.
- Invariant confidence: once the owner proves a state impossible, make the code
  rely on that fact. Extra branches, containers, fallback drains, optionality,
  and recovery paths must represent a reachable state or trust boundary.
  Assertions can check that the invariant continues to hold. Internal doubt
  returns to the model or owner.
- Control flow: keep the successful path visible. Exit early for boundary failures.
- Type truth: parse and validate external values at the boundary. Keep internal types honest; do not weaken them to accommodate implementation friction.
- Visible outcomes: a program that cannot do what its caller or user
  requested says so, and code that is knowingly wrong says so.
  - Changed value: reject a value outside its contract. The caller believes
    the program used the value it sent, and input the program accepts once
    becomes input callers rely on. Clamp, saturate, truncate, or default
    only as a deliberate choice, in one place, with the reason beside it.
  - Failure: report it where it happens, to the caller, the user, or a log.
    A swallowed failure shows up later and far from its cause, where it
    costs much more to trace.
  - Compromise: say so in a comment where the reader meets it, because
    readers take unmarked code as intended and build on it. Label it as
    Code comments defines: a workaround is a `HACK:`, an accepted limit a
    `NOTE:`.

## Names and imports

A name is the first explanation a reader gets, and they trust it. A good name
gives them the right model of the thing and of how it relates to its
neighbors. A wrong one sends them building the wrong model, which costs more
than no hint at all, so fix a false name first.

Name the system, not the word. Names make sense as a set: see the flow they
live in, name each part for what defines it, and let neighbors confirm each
word. A name chosen alone, against a checklist, fits locally, clashes
globally, and does not stay accepted.

Several pressures act on every name and often pull apart. Weigh them for the
name at hand:

- Defining property: name what the thing is, not one use it serves: a queue
  that holds any item is `Queue`, not `JobQueue`. Name its role rather than
  its type or container: `open_files`, not `registry: Registry` or
  `files_vec`. Pick the least surprising word whose associations hold:
  "group" suggests members chosen ad hoc; "literal" suggests a source-code
  literal.
- Relationships: give related concepts related words so the relation shows
  (`Find`/`Found`, `Cache`/`Caching`, `Parser.Error`), and unrelated concepts
  distinct ones. Hiding a real relation misleads as much as suggesting a false
  one. A brand-new word announces a brand-new concept; save it for one.
  Separate modules keep meanings apart.
- Call site: a name reads right where callers write it, qualifier included:
  `testing.parse` leaves the reader asking "parse what?". A name reads right
  when the reader knows what the call does without opening it; how well the
  line scans as a sentence is not the measure. Operations are
  imperative verbs; API names match the user-facing names for the same action.
- Familiarity: use what the domain, upstream tool, or docs call it, with its
  established abbreviations. A precedent's word carries its precedent's
  expectations; borrow it when they hold here.
- Brevity: short, plain words, kept while the distinctions survive.
- Proof: state units and index spaces; base-first qualifiers and duals
  expose bad expressions: `source`, `source_words`, `source_index`; `source`
  and `target`.
- Honesty: names reveal waits, retries, allocation, fallback, normalization,
  and policy.

Reach sets the weights: how far a name travels from the code that explains
it. Inside a ten-line loop, `i`, `r`, and `p01` are clear and brevity wins. A
field read three files away carries its meaning alone: `span.style` reads
there, while `span.patch` needs the patch's target in view. A short verb like
`apply` or `run` is clear on a well-named receiver beside its arguments, and
opaque elsewhere.

Opposites: duals help when both sides are peers (`source`, `target`). When
one case is ordinary and the other special, the ordinary one keeps the plain
name: `items` and `pinned_items`, not `normal_items`.

- Contract drift: a rename that changes the model or hides behaviour is a
  contract change. Run new concept names by the user.
- Imports: prefer scoped local imports, then go-style imports. Use qualified paths
  when import blocks get noisy.

## Code comments

- Contribution: let code state what it does. Comments earn space through
  reasoning, constraints, representation keys, useful mental pictures,
  or unresolved judgments the reader would otherwise reconstruct.
  Prefer a name, type, assertion, or structure when it carries that
  contribution more clearly.
- Weight: use the space the explanation needs. Explain where understanding
  first becomes necessary; let later parallel cases use that context.
- Voice: read like good reference documentation. Name each referent rather
  than chaining pronouns: "the parent order's size", not "its size". Make
  the documented item the subject rather than having the program narrate
  itself: "Removed without executing", not "The engine removes it and
  carries…". One fact per sentence. Preserve an apt phrase or candid note
  when it helps. State uncertainty as uncertainty.
- Audience: a comment speaks to whoever reads this code later, at any
  revision, with only the code in front of them: what holds and why it
  must, in the register of documentation. A doc comment speaks to callers
  who will not read the body: the contract, not the implementation. What
  the code replaced and why belongs to the commit message, read against
  its diff. Talk with the user stays in chat; a question for their review
  is a SPONGE.
- Placement: keep the explanation with the decision or representation
  it explains.
- Maintenance: when changing the relevant code, check that its comments
  still hold. Remove stale claims; preserve reasons that still constrain
  the change.
- Labels: most comments need none. A label tells the reader what to do
  with the comment, so use one only when there is something to do.
  - `NOTE:` a fact the code cannot show, without which the reader would
    misjudge it: an assumption nobody checks, the reason for a surprising
    shape, a contract for the caller, a limit accepted on purpose. The
    code is right while that fact holds. A reader who finds it no longer
    true reconsiders the code.
  - `HACK:` code that is knowingly the wrong shape. Say what is wrong and
    what the right shape is, or what it waits on.
  - `TODO:` an improvement that can wait. The code ships without it.
  - `SPONGE:` something left in place while the work is open, as a surgeon
    leaves a sponge in: a stub, a step that waits on another, a question
    for the user. Say what it waits on. Count the sponges before the work
    closes; each one is taken out or decided by then.
