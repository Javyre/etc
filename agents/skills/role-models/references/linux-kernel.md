# Linux kernel

Kernel process documents and maintainer posts on LKML. lore.kernel.org blocks
automated fetches, so LKML links use the lkml.iu.edu mirror.

Reach for when:
- judging whether an interface has earned its place
- deciding when to add arguments, flexibility, or infrastructure
- splitting a change so new code has users when it merges
- choosing how much to explain in parallel code (see the rbtree and
  list_sort examples in `../../code-work/references/code-expression.md`)

Transferable patterns:
- an interface arrives with its in-tree users; one with no callers is
  evidence of a wrong design
- add flexibility when a caller needs it, not in advance
- argue from real users, not theoretical ones
- new code starts working in the patch that adds it

Watch:
- the norm asks for real callers alongside the API, not callers written
  first; Casey covers writing the caller first
- submitting-patches.rst puts an API change and its first user in separate
  patches of one series; 5.Posting.rst gives bisection as the reason for
  activating new code at once, not design
- Torvalds's "worry about data structures" (git list, 2006) pulls toward
  data first; the original post was not fetched, so do not quote it

Orientation reads:
- https://lkml.iu.edu/1001.3/00361.html
  - Torvalds on utrace, 2010-01-25: "there are no user interfaces to utrace
    at all, which to me says that it's been TOTALLY MISDESIGNED FROM THE VERY
    START"
- https://lkml.iu.edu/hypermail/linux/kernel/2407.0/06019.html
  - Torvalds, 2024-07-04: "I'm asking for the practical grounds. For the
    actual users."
- https://docs.kernel.org/process/4.Coding.html
  - Abstraction layers: an argument added for future flexibility rarely
    matches the need when it comes; kernel developers remove such arguments
- https://docs.kernel.org/process/5.Posting.html
  - a patch that adds new code should make it active immediately
- https://docs.kernel.org/process/adding-syscalls.html
  - a new syscall ships with a userspace selftest that uses it
- https://lkml.iu.edu/hypermail/linux/kernel/1112.0/00442.html
  - Hellwig, 2011: "We: a) don't export symbols unless they have an
    intree-user"
- https://lkml.iu.edu/hypermail/linux/kernel/2507.1/07107.html
  - Kroah-Hartman, 2025: "exports are only for in-kernel users"
