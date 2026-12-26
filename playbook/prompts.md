# Prompt patterns that work

| Pattern | Example | Why |
|---|---|---|
| **Grill me** | "Grill me for any other questions you have." | Surfaces the agent's assumptions before it builds on them |
| **One thing at a time** | "Discuss one thing at a time with me." | Keeps decisions small and reviewable |
| **Numbered answers** | "1. yes 2. no 3. your call" | Fast to answer. "Your call" hands the decision to the agent on purpose |
| **Autonomy with a stop condition** | "Go ahead and do everything, then stop if nothing else can be done without my decisions." | Long runs without silent overreach |
| **Plan first** | "Discuss and plan everything before writing a single line of code." | Avoids building the wrong thing fast |
| **Scope fence** | "Don't worry about X; only focus on Y." | Stops scope creep |
| **Assumption register** | "State every assumption in the docs, mark it to be reviewed, and list which files I should read to validate it." | Makes made-up values visible |
| **Ask for visuals** | "Show what's being done in diagrams or charts." | Easier to check than prose |
| **Audit sweep** | "Are all files updated? Any stale documents I should delete?" | Catches drift after a big change |
| **Pushback with a reason** | "I understand X, but we're too deep to pivot; finish paper 1 first." | The agent keeps the context of *why* |
| **Real-world steps** | "Step by step: what to do and which website to go to." | For forms, accounts and data requests |
| **Opinion on the side** | `/btw should this be an open-source library rather than written from scratch?` | Gets the agent's view without derailing the task |
| **Hand-off** | "Write a detailed plan I can forward to another Claude Code instance." | For switching account, machine or agent |
| **Model fence** | "only use Fable for whenever extremely important or something, or else get the work done from Opus or Sonnet subagents" | Says who orchestrates and who builds, so the costliest model is saved for what needs it |
| **Test fence** | "don't do the testing on things before asking me the permission to do so" | Testing work that will still change burns tokens. One round, after everything is final |
| **Compile only** | Type check, lint and build only. You may write unit tests, but do not run them. | Gives builders a clear stopping point before the test round |
| **Effort fence** | "a few unrefined things will be okay i guess, also no need to do extreme testing over it then" | Keeps a small prototype from getting the full procedure |
| **Status check** | "checkup on this, isn't it taking a bit too long?" | Makes the agent look for hung agents instead of waiting silently |
| **Honest verdict** | Is it good now? Give me an honest verdict and say what is still weak, not a yes. | A plain "is it good?" invites a yes |
| **Two versions, then deploy** | Run both versions locally, let me look, then deploy the one I choose. | Some choices, such as old fonts or new, need my eyes, and the live site stays untouched |
| **Park it** | Put it in `FUTURE-SCOPE.md` and carry on. | The idea is kept without growing the current job |
| **Ask before stopping** | "ensure you ask me before turning anything off okay?" | A process may belong to another agent |

Examples without quotation marks show the pattern, not my exact words.

Typing style: lowercase, fast, typos left in. Agents cope fine, so don't spend time polishing prompts. Paste raw terminal output without explaining it. Dictating long context with Wispr Flow is faster still.

For prompts aimed at a specific tool (image AI, video AI, another LLM), the [prompt-master](https://github.com/nidhinjs/prompt-master) skill writes them for you.
