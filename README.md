# Study Loop

Four agents, one exam session: plan, set questions, verify them, coach the next session. It shows every step it took.

Most study tools are one prompt behind one text box. This one is an orchestrated loop with a verifier in the middle, a call budget, a kill switch, and a trace you can read line by line.

## Run it

    open index.html

No build step, no dependencies, no server, no account.

## The loop

1. **Planner** reads your topics and the exam spec and returns a plan: which topic gets which priority and how many question slots. Contract: a JSON array of `{topic, priority, slots}`.
2. **Setter** writes one question per slot. Contract: `{stem, options:[{key,text}], answer, topic, why}`.
3. **Verifier** checks every question before you see it: at least three options, unique upper-case keys, an answer that is one of the keys, a topic that is on your list, an explanation. A model question that fails gets one repair attempt with the failure list attached; if it still fails, it is dropped, and the drop is logged.
4. **Coach** reads what you got wrong and rewrites the next session, weakest topic first.

## Two engines, one contract

- **With your own key** (OpenAI `gpt-4o-mini` or Google `gemini-2.0-flash`): the agents call the model. The key stays in the tab, goes only to the provider you picked, and is never stored.
- **With no key**: the offline engine runs the same four stages and the same validation. It does not invent questions; it cuts cloze questions from notes you paste, blanking a term that literally appears in your notes and using other terms from the same notes as distractors. If a slot has nothing to cut from, it says so and skips it.

That second engine is the honest fallback. A study tool that guesses at exam content is worse than one that says "I have nothing to blank out here".

## Guardrails

- Hard call budget (24 per session) that stops the loop rather than running up a bill.
- One repair attempt per rejected question, never a retry loop.
- JSON contract validation on every agent boundary; nothing is trusted because a model said it.
- A stop button that halts the loop between questions.
- Every tool call and every model call is written to the trace, which you can export as JSON.

## Files

- `index.html` — the whole app.
- `capture.sh` — shoots the demo video from the app itself, no face, no voice.
- `SUBMISSION.md` — the write-up.

## Notes

- The example notes are synthetic.
- Nothing leaves the browser except the model calls you ask for with your own key.
