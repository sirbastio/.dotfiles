# Diagnose: where each idea came from

The steps of `SKILL.md` in order, and the source of each idea.

- **Matt**: Matt Pocock's skills, `mattpocock/skills` on GitHub.
- **poteto**: Pstack, `harness/pstack` in `cursor/plugins` on GitHub.
- **Phillipe**: asked for while the skill was being written, or carried from his own rules.
- **Claude**: wording or a choice made while drafting, from neither set of skills.

| Step | Idea | Source |
|---|---|---|
| The skill itself | Diagnosis is its own skill, and the fix goes through the same build as everything else | Matt: `diagnosing-bugs` beside `tdd` and `implement`. poteto: "Bug fix" playbook ends in the same "Opening a PR" as "Feature". Phillipe agreed to the split |
| Opening lines | Every rule is a default, the project's rules win, a missing step is skipped | Phillipe |
| | The cause is found by running things, not by reading code or asking | Matt: `diagnosing-bugs` ("no amount of staring at code will save you"). poteto: "Bug fix" playbook ("Every shipped line traces to runtime evidence"). Phillipe: Scope's "Facts are yours to find" |
| 1. State the symptom | What was seen, what was expected, and where | Matt: `diagnosing-bugs` (Phase 2, "captured the exact symptom"). Claude moved it to the front |
| | A cause already known and shown goes straight to Build | Claude, matching Scope's "small and obvious" exit |
| | List the access or secrets needed | Phillipe, as in Build |
| | A worktree when other work shares the checkout | Phillipe: global rule, as in Build |
| 2. Make it fail on command | One command that fails on this bug, before anything else | Matt: `diagnosing-bugs` (Phase 1, "This is the skill") |
| | The ways to build one, in order | Matt: `diagnosing-bugs`, cut from ten to five |
| | Run it yourself, on the surface the bug was seen on | poteto: "Bug fix" playbook, step 1 |
| | Drive it the project's verify skill's way | Phillipe: `verify-<project>`. poteto: "via the control skill" |
| | It must fail with the user's symptom, not a nearby one | Matt: `diagnosing-bugs` ("Wrong bug = wrong fix") |
| | Quick, and the same on every run | Matt: `diagnosing-bugs` ("Tighten the loop") |
| | A bug that only sometimes shows: raise its rate | Matt: `diagnosing-bugs` ("Non-deterministic bugs"). poteto: "Bug fix" playbook ("synthesize the trigger, tighten conditions") |
| | Something slow: the command is a measurement, taken first | Matt: `diagnosing-bugs` ("Perf branch"). poteto: "Perf issue" playbook |
| | No theory until the command has failed once | Matt: `diagnosing-bugs` ("No red-capable command, no Phase 2") |
| | Can't make it fail: stop, say what was tried, ask for access, a capture or leave to log | Matt: `diagnosing-bugs`. poteto asks the user only with a stated reason |
| 3. Shrink it | Cut one thing at a time, until everything left is needed | Matt: `diagnosing-bugs` ("Minimise") |
| 4. Find the cause | Three to five possible causes before testing any | Matt: `diagnosing-bugs` (Phase 3) |
| | Each states what it predicts, or is dropped | Matt: `diagnosing-bugs` ("falsifiable") |
| | Take them from a trace of the code and from what changed since it last worked | poteto: "Bug fix" playbook, step 2 (a trace, and `why` for regression history) |
| | Bisect when it worked at an earlier commit | Matt: `diagnosing-bugs` ("Bisection harness") |
| | Test first the one that rules out the most | poteto: "Bug fix" playbook ("the split that cuts the most remaining problem space") |
| | Change one thing at a time | Matt: `diagnosing-bugs` (Phase 4) |
| | Read the real state with a debugger or a few placed logs | Matt: `diagnosing-bugs` (Phase 4). poteto: "Bug fix" playbook ("Don't guess"). Left to the agent in Build until now |
| | One shared tag on every log | Matt: `diagnosing-bugs` |
| | Revert what a wrong guess led to | poteto: "Bug fix" playbook. Left to the agent in Build until now |
| | Ask why until the answer is a wrong decision in the code | poteto: `principle-fix-root-causes` |
| | A state that should never exist: the cause is what produced it | poteto: `principle-fix-root-causes` |
| | Proven when one change turns the failure off and on | Claude. poteto: "Confirm the surviving mechanism with runtime evidence" |
| | Every cause ruled out: suspect the command and the assumptions first | Claude, from Verify's rule for two failed fixes |
| 5. Clean up | Remove the tagged logs and throwaways, and search for the tag | Matt: `diagnosing-bugs` (Phase 6) |
| | Keep the command, and nothing else | Claude. Build commits it as the failing test before the fix |
| 6. Hand on | The diagnosis goes in the reply, in the project's own terms | Claude, as in Plan |
| | Reproduction with its failing output | poteto: "Bug fix" playbook ("Paste failing-then-passing repro output verbatim") |
| | Keep secrets out of what is shown | Matt: `diagnosing-bugs` ("Redact") |
| | Cause, and the run that proved it | Matt: `diagnosing-bugs` ("The hypothesis that turned out correct is stated"). poteto: "Bug fix" reply |
| | Ruled out | Claude |
| | Acceptance checks: the reproduction passes on the same surface | poteto: "Bug fix" playbook, step 4. Phillipe: every plan carries acceptance checks |
| | Acceptance checks: the same fault looked for elsewhere | poteto: `principle-fix-root-causes` |
| | Unproven | poteto: "Multi-phase plan" playbook, as in Plan |
| | Follow-up: no test can reach the bug the way it really happens | Matt: `diagnosing-bugs` ("If no correct seam exists, that itself is the finding") |
| | Follow-up: the cheap signal that would have shown it | poteto: `principle-fix-root-causes` |
| | Add the diagnosis to the issue the bug came from | Claude, so a new session can read it, as Plan publishes |
| | One sensible fix goes to Build, with the diagnosis as its plan | Claude. Phillipe: one build path |
| | More than one fix, or a change to what the product does, goes to Plan | Claude. Phillipe: decisions are the user's. poteto: `architect` when the fix crosses a function boundary |
| While diagnosing | Keep going, and stop only when blocked or for what can't be undone | Phillipe. poteto: `poteto-mode` ("Autonomy") |
| | Fix nothing here | poteto: "Runtime forensics" playbook ("No fix unless asked. Hand back to Bug fix") |
| | Another bug found on the way is a follow-up | As in Build |

Left out, and why:

| Idea | Source | Why |
|---|---|---|
| Show the ranked causes to the user before testing | Matt: `diagnosing-bugs` | The agent works alone here. The list comes back as "Ruled out" |
| A script that walks a human through the clicks | Matt: `diagnosing-bugs` (`hitl-loop.template.sh`) | Covered by stopping and asking when it can't be made to fail |
| The other five ways to build the command: a headless browser, a cut-down harness and so on | Matt: `diagnosing-bugs` | Left to the agent, and to the project's verify skill |
| Write the regression test and the fix in the same skill | Matt: `diagnosing-bugs` (Phase 5) | Belongs to Build, which commits the failing test before the fix |
| Rerun the original reproduction after the fix | Matt: `diagnosing-bugs` (Phase 6). poteto: "Bug fix" playbook | Belongs to Verify, which already does it |
| Hand the hunt and the fix to sub-agents on chosen models | poteto: "Bug fix" playbook | One agent hunts. Build and Verify use sub-agents where they need a fresh view |
| Instrument a live process: profiles, heap snapshots, injected code | poteto: "Runtime forensics" playbook | Left to the agent and the project's verify skill |
| The order of ways to make something faster | poteto: "Perf issue" playbook | About the fix, not the cause |
| Ask afterwards what would have prevented the bug | Matt: `ask-matt` (`retro` after a diagnosis) | Reflect does this |

Step 1 is an exit when the cause is already known: straight to Build. Step 6 is the other two: on to Build, or to Plan when the fix needs a decision.
