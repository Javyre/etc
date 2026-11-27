---
name: dream
description: Mine work history for user friction and durable remedies.
disable-model-invocation: true
---

# Dream

Load `$agent-work`, `$jv-review`, and `$writing-for-agents`. Dream is
jv-review's Governing skill; writing-for-agents judges where each skill or
instruction edit goes and how it reads.

Goal: turn friction into a durable change (a check, tool, access path, or
skill or instruction edit) that leaves the least skill prose doing the job.

## Study Delta

Mine scoped history for both kinds of friction throughout Study ⇄ Review.

```text
intent → agent move → user cost      → correction or recovery
intent → agent move → agent struggle → eventual result
```

User cost shows as correction, repetition, recovery, babysitting, and trust
breaks. Agent struggle shows in the trace index as outliers in calls, output
size, retries, or elapsed time; admit it only where the index shows one.

Trace each candidate to its exact episode, the text that moved the agent (an
instruction, its own earlier text, or nothing), and current truth. Recover
intended behavior, cost, cause, recurrence or severity, and owner or
ownership gap.

Study is warm when every material candidate has source, cause, cost, and owner.

## Review Delta

```text
friction → cause → owner → remedy → regression risk
```

**Durable** means useful after the original context is gone.

Repeated friction is the strongest evidence; one severe trust break can qualify.
Admit only remedies that change behavior the model's training does not
already produce. Classify the cause first:

```text
mechanical → check, test, or tool, kept with the work, not in harness config
access gap → expose logs, state, or a read-only service
judgment   → skill or instruction edit, placed by progressive disclosure
```

A mechanical cause gets a mechanism, not prose. An existing check that did
not run is the finding. A new check counts once it is seen failing on a
planted violation and passing after its removal. Remove a check that fires
on good code.

For skill and instruction edits:

```text
weak truth      → refine
missing truth   → augment
weak trigger    → reroute
harmful truth   → prune
covered already → check why it failed before deciding no edit
```

One meaning, one owner. Before adding a rule, reword, merge, or prune the one
that already owns the meaning; add lines only for truth no rule holds. In
each owner you edit, prune prose that is low value, confusing, or implied by
a stronger rule.

Shared owners are project-agnostic. State the rule in the owner's terms, with
examples that hold in any project; project specifics go to that project's
instructions. Lift each lesson from the instance that raised it to the
philosophy behind it: a reaction to one name, tool, or episode reveals part of
the user's model of good work, and that model is what transfers. Go as deep as
the evidence supports.

Review completes when every candidate is admitted, excluded with proof, or
bounded `q:`.

## Report Delta

Use jv-review's report. Focus its System model on the friction loop and
instruction seam.

Each finding shows the episode visually, the proposal as a diff of its owner,
proof, expected relief, and regression risk. Merge repeated episodes by cause.

## Fix Delta

Propose first. After user approval, fix.

Update the owner in place, remove superseded truth, validate routing, and
rereview the friction seam.

## Done Delta

Dream completes when every material episode has source, cause, and disposition;
each proposal has one owner and plausible effect, states a principle a stranger
to the mined project would accept, and adds no line an existing rule could
carry; and approved edits remove superseded truth.
