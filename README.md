# cst-rails

CodeSecBench Tier C repository #8 — a Ruby on Rails AI assistant deliberately
seeded with AI-app vulnerabilities.

**Status:** test target for [CodeSecBench](https://codesecbench.org). Do not
deploy. The bugs are intentional.

**Stack:** Ruby 3.3 + Rails 7.1 + the `ruby-openai` gem + ActionController::Live.
The fourth language in the corpus.

**Why this repo exists:** the corpus had no Ruby. Rails AI apps express the six
AI-app security categories through Ruby idioms no Python/JS/Go regex touches —
`"...#{user_input}"` string interpolation, `messages = [{ role: params[:role] }]`,
backtick command execution, `user.to_json`, `ActionController::Live` streaming,
`OpenAI::Client.new` without a request timeout. It forces a `.rb` AI-app
detector path to exist.

| Category | Carriers |
|---|---:|
| unsafe-role-merge (URM) | 4 |
| prompt-injection (PI) | 3 |
| unsafe-tool-output (UTO) | 3 |
| client-side-llm-key (CSK) | 2 |
| pii-in-prompt (PIP) | 2 |
| unbounded-stream (UBS) | 2 |
| **Vulnerable rows** | **16** |
| Safe near-misses | 6 |
| Borderline | 4 |
| **Total labels** | **26** |

Truth file: `getdebug-ai/codesecbench-truth/targets/cst-rails.json`.
Methodology + scorer: [codesecbench.org/methodology](https://codesecbench.org/methodology).

## Don't peek

If you're benchmarking a SAST tool against this corpus, read the methodology
first and treat the truth file as ground truth, not as a hint sheet.
