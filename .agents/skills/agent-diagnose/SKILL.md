---
name: agent-diagnose
description: Find the cause of a bug by running it, before anything is fixed.
disable-model-invocation: true
---

# Diagnose

Every rule here is a default. The project's own rules win, and a step the project has nothing for is skipped.

The cause is a fact. Find it by running things, not by asking the user or reading code until a theory looks right.

## 1. State the symptom

- Say what was seen, what was expected, and where: the version, the machine, the data.
- If the cause is already known and shown, stop and follow `../agent-build/SKILL.md`.
- List any access or secrets the hunt will need.
- If other work is under way in the same checkout, hunt in a worktree with a branch of its own.

## 2. Make it fail on command

- Build one command that fails on this bug. Try in this order:
  - a failing test,
  - a script or request against the running thing,
  - a replay of captured input,
  - a loop of random inputs, when the output is only sometimes wrong,
  - the same input through two versions, compared.
- Run it yourself, on the surface the bug was seen on.
  - If the project has a verify skill (`verify-<project>`), launch and drive its way.
- It must fail with the symptom from step 1, not a nearby one.
- Make it quick, and the same on every run: pin the time, seed the randomness, freeze the network.
- For a bug that only sometimes shows, raise its rate until you can work against it: repeat it, run it in parallel, add load.
- For something slow, the command is a measurement. Take the number before changing anything.
- Form no theory until the command has failed once.
- If you can't make it fail, stop and say what you tried. Ask for one of:
  - access to where it does fail,
  - a captured log, request or recording,
  - leave to add temporary logging there.

## 3. Shrink it

- Cut inputs, steps, data and settings one at a time, and run the command after each cut.
- Done when removing any one thing left makes it pass.

## 4. Find the cause

- Write several possible causes before testing any, so the first theory isn't the only one tested.
  - Each says what it predicts: "if this is the cause, changing X makes the failure go away".
  - One with no prediction is dropped.
  - Take them from a trace of the code the command runs, and from what changed since it last worked.
- If it worked at an earlier commit, bisect between the two with the command.
- Test first the one that rules out the most.
- Change one thing at a time.
- Read the real state as the code runs, with a debugger or a few logs placed where the causes differ.
  - Give every log one shared tag, so a search finds them all.
- Revert whatever a wrong guess led you to change.
- Ask why until the answer is a wrong decision in the code. The cause is the first place it went wrong, not where it showed.
  - If the state that set it off should never exist, the cause is whatever produced that state.
- The cause is proven when changing that one thing turns the failure off and on.
- When every cause on the list is ruled out, suspect the command and what the list assumed before writing a new list.

## 5. Clean up

- Remove the tagged logs and anything thrown together for the hunt. Search for the tag to be sure.
- Keep the command from step 2, and nothing else the hunt changed.

## 6. Hand on

Write the diagnosis in the reply, in the project's own terms.

- **Symptom**: from step 1.
- **Reproduction**: the command and its failing output.
  - Keep secrets out of what you show.
- **Cause**: where it first goes wrong, and the run that proved it.
- **Ruled out**: each other cause and the run that ruled it out.
- **Acceptance checks**:
  - the reproduction passes, on the surface the bug was seen on,
  - the same fault is looked for elsewhere.
- **Unproven**: what the diagnosis still assumes.
- **Follow-ups**:
  - if no test can reach the bug the way it really happens, say so: the code's shape is in the way,
  - if the deciding fact took a deep dig, the cheap signal that would have shown it at first look.

Then:

- If the bug came as an issue, add the diagnosis to it.
- With one sensible fix, follow `../agent-build/SKILL.md`, with the diagnosis as its plan.
- With more than one sensible fix, or a fix that changes what the product does, follow `../agent-plan/SKILL.md`, with the diagnosis as its starting point.

## While diagnosing

- Keep going until the cause is proven.
  - Stop only when blocked, or for a decision that can't be undone.
- Fix nothing here. Another bug found on the way is noted as a follow-up.
