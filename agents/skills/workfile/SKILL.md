---
name: workfile
description: >-
  Workfiles and the decision log: what the user has decided in a project and
  where its multi-session work stands. Use when resuming, continuing, or
  saving work that spans sessions, when the user rules on something worth
  keeping, before asking the user a question in a project that has
  `.agents/decisions.md`, or when another skill names it as a dependency.
---

# Workfile

Two records keep long work from resting on anyone's memory.

- The **decision log** holds the user's word: every ruling in the project,
  one line each. It is appended to and searched, never rewritten.
- A **workfile** holds one workstream's current state: what waits on the
  user, the rulings in force, the plan, and where the work stands. It is
  read whole and rewritten in place, so it stays small.

They are for three things. The user never repeats a ruling. A session can
end at any moment and the next one resumes from what was written. Every pick
you offer shows the rulings it rests on.

```text
<project>/.agents/
  decisions.md       the log
  work/<slug>.md     a workfile
  work/<slug>/       its briefs, reports, and running history
  work/archive/      finished workfiles and their folders
```

Use the nearest `.agents/` at or above the code the work is about. Ask once
when two compete.

## The log

```text
# Decisions: the user's rulings, one line each, appended. Shape: $workfile.
D212 settled 2026-10-05 retry: Retries stop once the order fills. "once it fills we're done, no more retries"
D213 leaning 2026-10-05 retry: Cancel the paired order when retries start. "I think we cancel the pair, not sure yet" from D212
D214 rejected 2026-10-05 retry: A top-level field for the cancelled order. "should not be a root field"
D215 settled 2026-10-09 retry: Keep the pair until the first fill. "keep it until something fills" from D212 supersedes D213
D213 superseded 2026-10-09 retry: by D215
```

A line is a number, a state, the date, the workstream's slug or the area, a
gist, the user's words, and the rulings it rests on.

- **Only the user's word.** `settled` means they said it plainly or
  confirmed it. `leaning` keeps their hedge ("I think we should", "for
  now"), even on an instruction, until they restate it firmly; work may
  build on it and says so. `rejected` stays so nobody proposes it again.
  Their report of a defect is a `settled` ruling that the behaviour is
  wrong, with a gist that starts "Bug:". Your suggestion, a
  reviewer's finding, or a plan they have not ruled on waits in a workfile's
  Open. When they answer your proposal with a short yes, the gist states
  what they agreed to and nothing more.
- **Their words.** Quote the fragment that carries the ruling and its hedge;
  paraphrase loses the hedge. The quote is also the pointer: a search of
  session history for it finds the moment.
- **Append.** Add the line the moment they rule, without asking. A new
  ruling takes the number after the highest in the file. When they firm up
  or correct a ruling, repeat its number; the last line for a number is
  current. When they change their mind, the new ruling takes a new number
  and `supersedes` the old one, and a `superseded` line closes the old
  number. Earlier lines stay as written.
- **One line.** Never wrap a line. A search then returns whole rulings.
- **`from`.** Name the rulings this one rests on: the premises you showed
  when you asked, or the ones they named.
- **Conflict.** When two rulings in force disagree and the later one
  plainly replaces the earlier on the same subject, the user has already
  ruled: restate the earlier line without the replaced clause, or close it
  with a `superseded` line, citing the later one. When it is unclear which
  holds, neither wins by date: put a question in the Open of the workfile
  the newer one belongs to, naming both and your pick, and build on
  neither until the user answers.

## Looking up

Before you ask the user a question, or propose something that departs from
what exists, search the log for the topic and its area. Follow `from` back
to a ruling's premises, and search for its number to find what rests on it.
Quote what you find in the ask. When the log already answers, cite the
ruling and proceed.

A keyword search finds only the rulings that share your words. To audit a
design against the rulings, or to draw a model out of them, have a subagent
read the log through.

## Models

The rulings are cases. Through them the user is feeling out a model that
makes the cases cohere, and building it is shared work.

- When a ruling is the second of a shape no model states, propose the
  statement and cite both cases.
- When a ruling or a proposal makes an exception to a model, say so, and ask
  whether the model bends or the exception goes. A bend they accept is
  recorded with its reason.
- A model they adopt is a ruling, with its cases in `from`. Keep the cases
  beside it: where two models pull apart, the cases show which gave way and
  why.
- A model they have had to restate moves to the strongest home that will
  hold it: a type, primitive, or check that enforces it; failing that, the
  project's instructions or the doc for its area, citing its number.

## The workfile

```text
# retry: retry an immediate order until the trigger size fills
Part of: <parent slug> S4, when this work is a slice of a larger one
Out of scope: time-sliced execution.

## Now
<ten lines at most: state, where it runs (checkout or workspace, and any
parallel workstream in the repo), blockers, next action>

## Open
Q1 Where is the cancellation reported? Pick: on the record of the operation that caused it, from D214 (no top-level field).

## Decisions
D212 settled   retries stop once the order fills
D215 settled   keep the pair until the first fill

## Slices
S1 done <change>    D212 (stop on fill)
S2 waits on Q1      D215 (keep the pair until the first fill)

## Files
retry/review-log.md  review rounds and CI for S1
```

- **Read it whole** when you resume and after each compaction. Read it as
  claims: check what your next action depends on against code and live
  state, and fix stale lines.
- **Current state only.** Rewrite it in place. Open lists what waits on
  the user, each with your pick and what the pick rests on; a line leaves
  when they rule. Decisions lists the rulings the remaining work rests on,
  as a number, its state, and a gist; a line leaves when nothing left rests
  on it. A finished slice is one line. Running history (review rounds, CI,
  landings) goes in a file in the folder.
- **Write at checkpoints.** Update Now when a slice commits and before
  anything that can outlast the turn: a long build, a probe, another agent's
  review. The next session sees only what was written.
- **Files** lists each file in the folder that a later session needs, with
  what it is. A file it does not list is scratch.
- **Records are one line.** Open, Decisions, Slices, and Files lines are
  never wrapped.
- **Self-describing references.** Wherever you cite a `Dn`, `Qn`, or `Sn`
  outside the log, add its gist: "D212 (stop on fill)", not "D212".
- **Slices.** Before planning or revising Slices, load `$code-work` and its
  slices reference.
- **Bound.** A workfile stays under 400 lines. Past that, move history to
  the folder; if it is still over, the work is more than one workstream.
  Split it: the child names its parent in `Part of:`, and the parent's slice
  line names the child.
- **Open is bounded** at 12 questions. At the bound, close one before
  adding one: answer it from the log and the code, or bring the oldest to
  the user.

## Lifecycle

- Create a workfile only when the user asks, or when they start
  multi-session work and agree to one. Announce it in one line, with the
  path, the moment you create it. Create the log with the project's first
  workfile, or when the user asks for one.
- When the user asks you to save so they can resume in a new session, end
  with a one-line prompt for that session that names the workfile's path.
- When the work ships or the user drops it, move the workfile and its folder
  to `work/archive/<YYYY-MM-DD>-<slug>` and leave them unchanged. The log
  keeps the rulings. The archive is history to search, not context to load.

The records are current when every ruling since the last write is in the
log, each workfile you touched matches the work, and
[`scripts/workfile-check`](scripts/workfile-check) passes on it. Leave them
current at every checkpoint and whenever the user asks you to save.
