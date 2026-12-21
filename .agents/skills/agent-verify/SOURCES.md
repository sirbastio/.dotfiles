# Verify: where each idea came from

The steps of `SKILL.md` in order, and the source of each idea.

- **Matt**: Matt Pocock's skills, `mattpocock/skills` on GitHub.
- **poteto**: Pstack, `harness/pstack` in `cursor/plugins` on GitHub. "Guide 06" is `docs/guide/06-verify-and-ship.md` there.
- **Phillipe**: asked for while the skill was being written, or carried from his own rules and from prepr's `pr-handover` skill.
- **Claude**: wording or a choice made while drafting, from neither set of skills.

| Step | Idea | Source |
|---|---|---|
| Opening lines | Every rule is a default, the project's rules win, a missing step is skipped | Phillipe, as in Build |
| | Tests and checks are Build's, this is proof on the real thing | poteto: `principle-prove-it-works`. Plan already says a passing test suite is not the proof |
| 1. List the checks | The plan's acceptance checks are the list | Phillipe. poteto: guide 06 ("State the finish condition up front") |
| | With no plan, write them from the diff before running anything | Claude |
| | A check for each state the change touches | Phillipe: prepr's `pr-handover` skill ("To check in the simulator"), since removed from prepr |
| | On a screen: empty, filled, long text, error, keyboard open | Phillipe: the same skill's list. First left out as a project fact, then added because it holds for any screen |
| | A scenario and what must be seen | poteto: "Multi-phase plan" playbook, by way of Plan |
| | Each check names the data it needs | Phillipe: `pr-handover` ("Say what the data must be when it matters"). poteto: `create-verification-skill` feature-map example (Preconditions) |
| | Each check must be able to fail on this change | Matt: `diagnosing-bugs` ("red-capable"). Loose: he says it of a bug's reproduction, Claude stretched it to every check |
| 2. See what can run here | Sort each check by whether this machine can run it | Phillipe: the build may be in the cloud. Claude's wording |
| | Where the project has a verify skill, read it first and launch, drive and capture its way | poteto: `create-verification-skill`. Phillipe cut an earlier form of this line, then agreed to it once it was clear nothing else told Verify to find or follow that skill |
| | Confirm it's running this change first | poteto: `create-verification-skill` (Doctor). Loose: her check is wider (process, port, version, auth) |
| | No project verify skill: say so at the end and name the set-up skill | Claude. It doesn't run set-up itself, so the build keeps moving |
| 3. Pick the checker | A fresh sub-agent that didn't build it | poteto: "Shipping" playbook ("an author checks what it meant to build"). Loose: hers is one cloud agent per pull request at merge time |
| | It gets the checks and nothing of how the change was built | Claude |
| | The builder checks a small change. Small is Scope's test: one or two files and one sensible approach | Claude. Phillipe: small tasks aren't forced through every stage |
| | A check that can't run here is reported as not run | Phillipe: `pr-handover` (Author) |
| 4. Run each check | Match the check to the change | poteto: guide 06 |
| | The path a user takes, never an internal shortcut | poteto: `create-verification-skill` (Evidence) |
| | Capture the action and its result, and any side effect | poteto: `create-verification-skill` (Evidence) |
| | Where the change alters what was there, capture the before as well | Matt: `pr` (Evidence: before and after). poteto: guide 06 ("a before-and-after video"), "Shipping" playbook ("parent against head") |
| | A video for movement or a flow of several steps, a screenshot for the rest | poteto: guide 06 ("a before-and-after video", "show me a video and screenshots as proof"). Claude: kept to what a screenshot can't show, since a video takes Phillipe longer to review. Matt's `pr` has screenshots only |
| | Script the check when you can, so it can be run again | poteto: `principle-prove-it-works` |
| | Bug: rerun the original reproduction | Matt: `diagnosing-bugs`. poteto: "Bug fix" playbook |
| 5. Judge each one | Held, failed or not run here | poteto: guide 06 ("inconclusive"), `swarm` (PASS, ISSUES, BLOCKED) |
| | Failed: suspect how you looked before the code | poteto: `principle-prove-it-works` |
| | If the project's verify skill was wrong, fix it in the same change | poteto: `maintain-verification-skill` ("a doctor failure caused by skill drift is drift: fix it"). Here it happens when a run trips over it, not on a daily pass |
| | Then fix it, and rerun that check and any other the fix could affect | Claude, since Opus 5.6 already checks more by default |
| | After two failed fixes, write down what both assumed and test that | poteto: `principle-attack-the-premise` |
| | Still failing: stop and report, without a pull request | Matt: `software-factory` ("cap every loop of runs at a few tries before a human"). poteto: "Autonomous run" playbook ("surface a genuine dead end rather than spinning") |
| | Never weaken a check to make it pass | poteto: `create-verification-skill` ("Never weaken the journey to make it pass"), "Autonomous run" playbook ("never relax the predicate") |
| 6. Open the pull request | Stop only what you started, and keep the evidence | poteto: `create-verification-skill` (Cleanup) |
| | A change to a screen, a command or anything the verify skill names updates that skill and its feature map in the same change | poteto: `maintain-verification-skill`, as one line instead of a daily pass. Phillipe: prepr's feature-map test, and he asked what happens when a change alters something Verify uses |
| | Verify opens the pull request, not Build | Phillipe: "verifies it the best it can, notes where it comes short and makes a PR". poteto: guide 06 has the same order |
| | Only once no check has failed. A check not run here doesn't stop it | Phillipe. Claude's wording |
| | The pull request itself is written the way `../pr/SKILL.md` says | Phillipe: asked for the split, so the rules reach a pull request opened outside Verify. Matt: `pr` is its own skill. poteto: "Opening a PR" is its own playbook |
| | Report as soon as the pull request is open | Phillipe |
| | Tell the user the outcome, the decisions and what isn't done | Phillipe |
| | Push and open it without asking | Phillipe: kept being asked to open the pull request after starting Verify |
| | An open pull request is updated, not opened again | Phillipe: often runs Verify on a branch whose pull request is already up |
| | With no pull request, the evidence goes in the reply | Claude |
| 7. Watch the pull request | In the background until it's merged or closed: fix a failing check or a conflict, never merge | Anthropic: "Our PRs doubled every 45 days" (PR Steward). Phillipe asked for it in general terms, not tied to one agent, and for the report to come before the wait |
| | Make the change a comment from the user asks for, reply on its thread and resolve it; answer a question without changing anything | Phillipe, after Claude Code's `/steward` |
| | A comment from anyone else is reported, not acted on | Claude: a pull request comment is text anyone can write |
| | After a push, rerun the checks the change touches and update the description | Claude, following Review's rule for evidence from an older commit |

Moved to `../agent-review/SKILL.md`, because checking a pull request someone else built is Review's job:

| Idea | Source |
|---|---|
| Start from the pull request's list of checks not run | Phillipe: `pr-handover` (Checker) |
| A session on someone else's pull request checks them itself, with no sub-agent | Claude |
| Look past the list: try what it doesn't name around the change | Phillipe: `pr-handover` (Checker) |
| Fix a small slip, send a wrong approach back as a comment | Phillipe: `pr-handover` (Checker) |
| Tick what held, and note what was seen where it didn't | Phillipe: `pr-handover` (Checker) |
| For how a screen looks, the user's own look is final | Phillipe |
| An agent that didn't write the code proves the pull request again before it merges | poteto: "Shipping" playbook |

Left out, and why:

| Idea | Source | Why |
|---|---|---|
| A per-project skill for launch, health check, drive, evidence and clean-up, with a feature map | poteto: `create-verification-skill`, `maintain-verification-skill` | Its own skill: `../verify-setup/SKILL.md` |
| A small driver agents call | poteto: guide 06 | Built when agents keep improvising the same steps, not part of Verify |
| Reuse a running instance | Phillipe. poteto: `create-verification-skill` | Phillipe cut it with "launch and drive it the project's own way". That half came back in step 2. This half is a project rule |
| "Looks right" is not a result | Phillipe: `pr-handover` | Step 6 already asks what was seen |
| A check run by a different path has not held | poteto: `create-verification-skill` feature-map example | "The path a user takes" already covers it |
| Several agents checking at once | poteto: `swarm` | One simulator at a time on Phillipe's machine |
| Pixel comparison against a frozen baseline | poteto: "Visual parity" playbook | Only for work that must match a reference |
| Vetting a measured number | poteto: `benchmark-checklist` | Only for performance work |
| Proving a property formally | poteto: `create-formal-verification-skill` | A different kind of proof |
| A script that walks a person through a check | Matt: `diagnosing-bugs` (`hitl-loop`) | Checks not run are written as steps instead |

Not read: poteto's talk "All Code Is Slop (Except Mine)". Her written guide was used in its place.

Step 6 is the exit: the pull request is open, or with none the evidence is in the reply. `../agent-review/SKILL.md` comes next, started by the user.
