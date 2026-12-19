# Study Loop

## What it is

A four-agent study session that shows its work. Planner, Setter, Verifier, Coach, wired in a loop with explicit contracts at every boundary, a hard call budget, a repair path for bad model output, and a trace you can read.

## Why it exists

Study tools are usually one prompt behind one text box: the model writes questions, you trust them, and nothing checks the thing that matters, which is whether the question is answerable, whether the answer is among the options, and whether the topic is the one you asked for. A wrong question costs more than no question, because you practise the wrong thing.

## How it works

- **Planner** returns `{topic, priority, slots}` per topic, from your topic list and the exam spec.
- **Setter** returns `{stem, options, answer, topic, why}` per slot.
- **Verifier** runs deterministic checks on each question: option count, key uniqueness and case, answer among the keys, topic on the list, explanation present. Model output that fails gets exactly one repair attempt with the failure list; if it fails again it is dropped and logged.
- **Coach** aggregates the attempt record and rewrites the next session, weakest topic first.

The orchestrator owns the budget (24 calls), the stop button, and the trace. Nothing is retried more than once, and nothing reaches the screen without passing the verifier.

## The offline engine

With no key the same four stages run on a deterministic engine: cloze questions cut from the learner's own notes. The blank is a term that literally appears in the notes, the distractors are other terms from the same notes, and a slot with nothing to cut from is skipped and logged. The point is that the fallback never invents exam content, and never pretends to be a model.

## Architecture

Single HTML file. No dependencies, no build step, no backend. Two provider adapters (OpenAI chat completions, Gemini generateContent) behind one `callModel` function. State is in memory for the session; the trace is exportable as JSON.

## What is deliberately missing

No server-side key, no key custody, no accounts. The tool asks for the user's own key or runs the offline engine. A key in a public page is a key anyone can spend.

## Try it

Open `index.html`, press **Load an example**, then **Run the loop**. With no key it runs the offline engine; paste a key to see the model agents.

## Walkthrough

`demo.mp4` shows the loop end to end: topics and notes, the four agents running, the questions that survived the verifier, grading, and the coach's next session. Shot from the app itself, screen only.
