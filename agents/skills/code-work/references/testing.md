# Testing

Test features through real execution. Keep implementation free to change.
Design for useful tests that are easy to add, fast to run, and easy to diagnose.
Use runtime assertions liberally along the paths those tests exercise.

## Choose protection

- Test behavior worth preserving, using representative cases and plausible
  failures. Changed functions and lines do not define the test plan.
- Retain tests for protection or diagnosis that existing evidence does not
  adequately provide. Account for setup, runtime, maintenance, and refactoring
  cost. Verification can use existing tests, inspection, or temporary checks.
- Cover relevant state transitions, failure and cost contracts, and composition.
  Consider reachability, retry, invalidation, deletion, rebuild, recovery, and
  publication. These are coverage questions, not a test-per-item checklist.
- Use lower-level tests for distinct invariants, otherwise-hidden execution
  paths, state-space coverage, or substantially better diagnosis.
- Repeated difficulty testing important behavior calls for a better design or
  test interface. Avoid making expensive testing a permanent reason to skip it.

## Make cases cheap

- Fixtures use invented names and data, never ones from the user's other
  work, machine, or conversation.
- Express starting state, actions, and expected results compactly. Exercise
  production code through feature boundaries, without binding fixtures to
  incidental internals.
- Concentrate setup, invocation, observation, and diagnostics in a small shared
  check function. New cases should mostly add data and expectations. Let
  repeated needs justify machinery.
- Minimize unnecessary I/O, clocks, processes, and ambient state. Let a focused
  case exercise as much code as it naturally reaches. Preserve real external
  boundaries when their behavior is part of the claim; avoid mocking internal
  collaborators merely to isolate functions.
- Expose deterministic readiness and completion. Wait on causal signals, not
  sleeps, and bound waits. Provide stable observations, including targeted
  checks for hidden contracts such as cache use or allocation behavior.
- Keep small cases beside their expectations. Use readable snapshots for
  complex results and inspect expectation changes before accepting them.

## Runtime assertions

- Assert meaningful preconditions, postconditions, relationships, and legal
  transitions in production code. Feature tests and generated scenarios then
  check invariants beyond their explicit output expectations. An assertion
  does not require its own test.
- Assert what must hold. Handle expected invalid input and recoverable failures
  through normal error contracts. Assertions detect broken assumptions without
  making them supported fallback cases.
- Keep useful checks at caller and callee, across transitions, or on independent
  paths. Similar assertions can express different obligations and local knowledge.
- Favor cheap local checks; place expensive checks where their detection value
  earns the cost. Verify with relevant assertions and runtime safety enabled.
  Follow language-specific build semantics. Correctness must not depend on a
  disabled check.

## Invariant or policy

Assert invariants. Make policy readable, and protect it with a few examples.

- An invariant is a rule that every acceptable version of the product
  obeys: in a library's lending system, "a copy is on loan to at most one
  member".
- Policy is a behaviour the product chose and could have chosen otherwise:
  "a loan lasts three weeks".

An assertion that computes what policy should do is the product written twice.
The copy shares the product's mistakes, and you edit it at every product
change.

To tell the two apart, apply two tests in order:

1. Alternative product. Try to name a reasonable product that breaks the
   rule. A library that lends for two weeks is reasonable, so "three
   weeks" is policy. No reasonable library lends one copy to two members
   at once, so that rule is an invariant. Ask at the level of the thing
   under test: least-recently-used eviction is policy for an application
   that chose a cache, and an invariant of the LRU cache it chose.
2. Crash. If the first test does not settle it, ask whether production
   should crash when the rule breaks. If yes, the rule is an invariant. A
   crash is the right response to a broken invariant: the code is wrong,
   and running on would act on corrupt state. Bad input and recoverable
   failures are expected, so they take the error contract and never a
   crash.

Some rules stay unclear after both tests. Bring those to the user with your
pick.

Then check each in its own way:

- Invariant: assert it in production code when the check is cheap, so every
  test and generated scenario exercises it. When it costs too much there,
  or needs state that no single owner sees, assert it in test code that
  runs after each step of every scenario.
- Policy: first write it so a reader can check it against the spec where it
  sits (Code Work, Behaviour locality). Then add example tests, with
  expected outcomes taken from the spec, only for what Choose protection
  admits: a representative story, a plausible failure, a past regression.
  One test per branch of the policy is the second copy again. Assertions
  cannot stand in for the examples you keep, because assertions pass a
  product that does the wrong thing.

## Oracles and feedback

- Derive expectations from the contract, worked examples, or a simpler independent
  model. Repeating the implementation can repeat its bug.
- Combine concrete examples with properties, exhaustive small domains, or
  structured generation where useful. Preserve reproducible failures and useful
  state. Weight risky transitions and inspect what generators cannot reach.
- Check implementations claiming shared semantics against a common corpus or
  model. Outer dispatch may leave some implementations unexercised.
- For a known regression, verify that the check distinguishes broken behavior
  from the correction and fails for the intended reason. State unavailable
  evidence. Reduce reproductions to the inputs, state, and steps that matter.
- When implementations or boundaries move, preserve behavioral coverage before
  deleting superseded tests. Retain each test for its distinct contribution.

Complete when the affected contract has appropriate evidence, retained tests
have a clear contribution, and remaining proof gaps are explicit.

For rationale and examples, see
[Matklad's testing sources](../../role-models/references/matklad.md).
