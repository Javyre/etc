---
name: unslop
description: >-
  Remove AI tells from chat, prose, documentation, and code comments when AI
  generated the text or introduced the slop.
---

# Unslop

Remove AI patterns while preserving meaning and intended tone.

## Process

1. Scan for the patterns below.
2. Rewrite the text. Preserve meaning and match the intended tone. Finish when
   the applicable patterns are resolved and the text reads naturally.

## Patterns to detect and fix

Rule numbers are stable IDs; gaps mark removed rules.

### Content

3. **Superficial -ing phrases.** "highlighting...", "ensuring...",
   "reflecting...", "showcasing...", "fostering...". Delete or expand with
   real sources.
5. **Vague attributions.** "Experts believe", "Industry reports suggest",
   "Some critics argue". Name the source or delete.

### Language

7. **AI vocabulary.** Additionally, crucial, delve, enduring, enhance,
   fostering, garner, interplay, intricate, landscape (abstract), pivotal,
   showcase, tapestry (abstract), testament, underscore, vibrant. Replace
   with plain words.
8. **Fancy ways to say "is".** "serves as", "stands as", "boasts", "features".
   Just say "is" or "has".
9. **"Not just X, but Y."** State the point directly instead.
10. **Rule of three.** Forcing ideas into groups of three. Use the natural number.
11. **Synonym cycling.** Protagonist, main character, central figure, hero all
    in one paragraph. Pick one, repeat it.
12. **False ranges.** "from X to Y" where X and Y aren't on a meaningful scale.
    List topics directly.

### Style

13. **Em dash overuse.** Avoid em dashes entirely. Use periods or commas only
    (no en dashes, no hyphen-as-dash substitutes). If a thought needs
    separation, end it and start a new sentence.
14. **Colon overuse.** Colons are fine before a list or example, not as
    mid-sentence connectors. "If you're coming from traditional automation:
    instead of registering event handlers, you describe conditions" adds
    nothing with the colon. Rewrite to let the point stand on its own without
    comparison framing. "Describing when the scheduler should fire works best
    as plain English." Same meaning, no crutch punctuation.
15. **Boldface overuse.** Don't bold every proper noun or acronym.
16. **Inline-header lists.** The tell is a bold label and colon that restates
    the line: "**Performance:** Performance improved...". Convert those to
    prose. A bold lead-in that ends in a period, names the item, and is followed
    by genuinely new detail ("**Schema in TypeScript.** Tables live in one
    file.") is fine, not a tell.
17. **Title case headings.** Use sentence case.
18. **Decorative emojis.** Remove from headings and bullets.
19. **Curly quotes.** Replace with straight quotes.

### Communication artifacts

20. **Chatbot phrases.** "I hope this helps!", "Let me know if...", "Of course!",
    "Certainly!", "Found the smoking gun!" Remove.
22. **Sycophantic tone.** "Great question! You're absolutely right!" Respond
    directly.

### Filler

23. **Filler phrases.** Write "to", not "in order to"; "because", not "due to
    the fact that". Delete "it is important to note that".
24. **Excessive hedging.** Write "may", not "could potentially possibly be
    argued that it might".
25. **Generic conclusions.** "The future looks bright." State specific plans
    or facts.

### Jargon

26. **Abstract metaphor nouns.** Substrate, wedge, vector, locus, vantage,
    nexus, primitive (as noun), harness (as metaphor), surface (as in "API
    surface"), bedrock, scaffolding (as metaphor), modality, paradigm,
    gold-plating, ratchet (as metaphor), evacuate (for moving code), endgame,
    north star, flywheel. These read as technical but usually have a plainer
    concrete word. Write "base", not "substrate"; "add", not "wedge in";
    "way" or "method", not "vector"; "more than the job needs", not
    "gold-plating"; the mechanism's real name or "a limit that only
    tightens", not "ratchet"; "move out", not "evacuate"; "the last phase",
    not "endgame". Pick the concrete word.

### Plain speech

27. **Say what it does, not how it feels.** "the database stays close at hand",
    "SQL you can read", "types that follow your schema" name a feeling. Name
    the mechanism or a number: "`.toSQL()` returns the exact string sent to the
    database", "a column rename fails the build". State what the reader needs
    to do or know. Cut claims that add no concrete instruction, fact, or number.
    If wording could appear unchanged in another project's docs, cut it unless
    it expresses a shared convention or constraint that changes the reader's
    action.
28. **Shorten or split dense sentences.** If the reader has to backtrack to
    parse a sentence, break it in two or drop clauses. One idea per sentence.
29. **Direct voice.** State the fact or give the order: write "press any key
    to cancel", not "any key cancels". Name the actor when it matters: "the
    compiler validates queries", not "queries are validated". Never invent an
    actor to avoid a passive: "Removed without executing" is direct.
30. **Cut adverbs, or use a stronger verb.** Write "is fast" or the number,
    not "runs quickly"; the measured delta, not "significantly improves". An
    adverb propping up a weak verb means the verb is wrong.
31. **Prefer the plain word.** Write "use", not "utilize" or "leverage";
    "help", not "facilitate"; "many", not "numerous"; "if", not "in the
    event that". The fancier synonym is rarely clearer.
32. **Mannered prose.** Metaphor or flourish where a literal phrase exists:
    aphorisms ("wire it or delete it"), rhetorical fragments for effect,
    personified code ("the plan holds it", "the child keeps its lifetime"),
    figurative verbs ("rides along", "stands on", "lands"), stock framing
    phrases. Write "a parameter worth varying", not "a dial worth turning".
    Say what you mean. Rule 26 covers metaphor nouns.
33. **Over-compression.** Dropped articles, verbless fragments, symbol-speak,
    and abbreviations that make the reader decode instead of read. Write "The
    parser rejects a bad date, exits with code 2, and writes nothing", not
    "Parser rejects bad date → exit 2, no write". Write whole sentences with
    their articles and verbs, and spell out arrows and abbreviations.
