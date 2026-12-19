# apertus-ollama

Run Apertus 1.5 8B in [Ollama](https://ollama.com). Apertus is a family of open language models from the Swiss AI
Initiative (Project Apertus), designed to be multilingual, multimodal, fully open and transparent: open weights, open
training data and full training details, with context up to 262,144 tokens and an optional thinking mode. Its makers
publish the weights as safetensors only, no GGUF. This repository converts the official 8B weights, unchanged, into the
GGUF file format Ollama runs, in two sizes: Q8_0 (9.2 GB, closest to the original) and Q4_K_M (5.4 GB, for smaller
graphics cards). It also holds the tests and their results. The package is text only: the image and audio inputs of the
original are not converted. Ready to run: [ollama.com/langedrag/apertus-v1.5-8b](https://ollama.com/langedrag/apertus-v1.5-8b), whose text is in `ollama-page.md`; or build it yourself
(see Build).

Unofficial: not affiliated with or endorsed by the Swiss AI Initiative. The scripts are Apache 2.0; the model is Apache 2.0
and comes with its makers' usage policy, which you must accept before you use it (next section). Built and tested
on 2026-12-18 on Ubuntu 24.04, an NVIDIA RTX 3090 (24 GB) and Ollama 0.40.24, with flash attention on and the KV cache at
q8_0 (`OLLAMA_FLASH_ATTENTION=1`, `OLLAMA_KV_CACHE_TYPE=q8_0`; server log: `--flash-attn on`, `--cache-type-k q8_0`).

## The usage policy: using Apertus, and passing it on

The makers ask everyone who downloads Apertus to accept the Apertus LLM Acceptable Use Policy (AUP) v1.5 of July 14, 2026:
[their PDF](https://github.com/swiss-ai/apertus-legal/blob/main/apertus_1.5/USAGE_POLICY.pdf), the same words in
`USAGE_POLICY.txt`. It names no forbidden uses. What it asks depends on what you do (a summary; the policy's words apply):

| You | What the policy asks |
|---|---|
| **use the model** (run it, or call it from your own program) | Indemnify ETH Zurich and EPFL against claims by others that arise from your use. Answer yourself, as independent controller, for personal data the model contains or generates. It advises applying the makers' output filter every six months; the model card says none is provided yet (read 2026-12-19). |
| **pass the model on** (a copy, a conversion like this one) | All of the above, and for each recipient: (a) give them the policy in force at that time, (b) let them have the model only after they accept it "by an express act of assent", (c) bind them by contract to do the same. |

**Accept it before you download:** sign in at
[huggingface.co/swiss-ai/Apertus-v1.5-8B](https://huggingface.co/swiss-ai/Apertus-v1.5-8B), read the policy and agree to it
there; that page also shares your email and username with the makers. If you do not accept the policy, do not download or
use the Ollama package.

**How this project follows it.** It passes the model on, so (a) to (c) bind it. The Ollama package carries the policy in
full and makes accepting it, and passing the same duties on, a condition in its first licence text. **What it cannot do:**
ollama.com has no step that asks for your agreement or checks it, so (b) rests on you accepting at the makers' page first.
Building from the scripts here has no such gap: the download of the weights itself asks you.

## In short

- **It works in Ollama** as the model's own chat template defines it. The converted files split text into the same
  tokens as the original tokenizer on all 116 test texts, and Ollama builds the same prompt as the template (below).
- **Ollama turns thinking on by default; the model card turns it off.** The card says "Thinking is turned off by
  default." Ollama's runner renders the template with `enable_thinking` true, so a plain question returns a separate
  `thinking` field first. Ollama does not list thinking among this model's capabilities, so `think: true` is refused,
  but `think: false` works and gives the card's default. Without it, answers take several hundred tokens longer and
  can be cut off by a token limit.
- **The card advises against tool calls in thinking mode** ("tool calling is unsupported in thinking mode"). Ollama lists
  `tools` as a capability, and thinking is on by default, so send `think: false` with tools.
- **Text only.** Image and audio input need llama.cpp's multimodal support for Apertus, which is an open pull request.
- **Q8_0 is the better file when it fits** (Belebele 78% against 75%, thinking off; below). Q4_K_M is close and loads in
  7.3 GB at 32k context.

```bash
ollama run langedrag/apertus-v1.5-8b                 # Q8_0, 9.2 GB file, closest to the original
ollama run langedrag/apertus-v1.5-8b:8b-q4_K_M       # Q4_K_M, 5.4 GB file, for smaller graphics cards
```

## Before you use it

As with any language model:

- **Check what it says.** The card: "the generated content may not always be factually accurate, logically consistent,
  or free from biases present in the training data. These models should be used as assistive tools rather than
  definitive sources of information." It also says no output filter is provided.
- **Add your own safeguards.**
- **The tests are a sample**: short conversations, 7 languages, 420 questions. Gaps of a few points between files can
  be chance.

## What needed care

1. **Thinking is on by default through Ollama, off in the card** (see In short). The render check below compares the two
   renderings: they differ only in the line `Deliberation: enabled` against `disabled`.
2. **The output vocabulary is smaller than the input vocabulary** (131,072 against 266,752: image and audio tokens can
   only be read). llama.cpp b13448 handles it; the GGUF header says `apertus.vocab_size_out = 131072`.
3. **Three end tokens** (ids 2, 68 and 72 in the model's config); the GGUF has them as end-of-sequence, end-of-turn and
   end-of-message. `Modelfile.in` sets no stop parameter.
4. **A default system prompt.** With no system message the template inserts "You are Apertus 1.5 Omni, a multimodal
   assistant developed by the Swiss AI Initiative. Extended from Apertus 1 via continued pretraining, you understand
   images and audio and respond in text." The model is not text-only in what it says about itself.
5. **llama.cpp b13448 or newer is needed.** Text support for Apertus 1.5 was merged on 2026-12-01 (pull request 32880);
   Ollama 0.40.24 pins b13448. Ollama 0.40.11 pins b11845 and llama.cpp b13338 predates the merge by 440 commits: neither was tried.
6. **The context is 32768 tokens in `Modelfile.in`**, the model's maximum is 262,144; at 262k the KV cache alone would be
   about 34 GB.
7. **The licence and the usage policy travel with the model.** The model's repository states Apache 2.0 in its metadata and
   a `LICENSE.txt`, and its download page asks for the usage policy too. The Ollama model carries three texts: a notice of
   the changes and the policy's conditions (`Modelfile.in`), Apache 2.0 (`LICENSE`) and the policy (`USAGE_POLICY.txt`).

## Inputs

| Input | Reference |
|---|---|
| Model | [`swiss-ai/Apertus-v1.5-8B`](https://huggingface.co/swiss-ai/Apertus-v1.5-8B) revision `1519de0ae7f3d114879291810a58259966f64c99` (gated, automatic: accept Apache 2.0 and the usage policy on its page first) |
| llama.cpp | [`ggml-org/llama.cpp`](https://github.com/ggml-org/llama.cpp) tag `b13448`, commit `3ea58b123c87a5a9f414fd9cd7476092655e6b8f`; CPU build of `llama-quantize`, `llama-tokenize` |
| Python 3.12 venv | llama.cpp's `requirements/requirements-convert_hf_to_gguf.txt`, `cmake==4.3.2`, `huggingface_hub`; exact versions in `results/pip-freeze.txt` |
| Belebele | [`facebook/belebele`](https://huggingface.co/datasets/facebook/belebele) revision `7899cdfa4e1e0d733fd77c848e2c273cb1d32be2`, `data/{swe_Latn,fra_Latn,ita_Latn,pol_Latn,ell_Grek,bul_Cyrl,arb_Arab}.jsonl` (CC BY-SA 4.0), 60 items each |
| GSM8K | [`openai/grade-school-math`](https://github.com/openai/grade-school-math) commit `b0bb162abedc65e1fdd8e93ed090fd7598ee68bc`, `grade_school_math/data/test.jsonl` (MIT) |

## Build

```bash
python3 -m venv venv && . venv/bin/activate
git clone --depth 1 --branch b13448 https://github.com/ggml-org/llama.cpp
pip install -r llama.cpp/requirements/requirements-convert_hf_to_gguf.txt cmake==4.3.2 huggingface_hub
(cd llama.cpp && cmake -B build -DGGML_CUDA=OFF -DLLAMA_CURL=OFF -DLLAMA_BUILD_TESTS=OFF \
  && cmake --build build --target llama-quantize llama-tokenize -j)
hf download swiss-ai/Apertus-v1.5-8B --revision 1519de0ae7f3d114879291810a58259966f64c99 --local-dir Apertus-v1.5-8B
scripts/build.sh      # needs a local Ollama (0.40.24 or newer) on :11434 for the last step
```

`build.sh`: bf16 conversion, header checks (model name, architecture, 32 blocks, `rope.freq_base` 4000000, vocabulary
sizes, pre-tokenizer, the three end ids), Q4_K_M and Q8_0 with a tokenizer check each, sha256, then `ollama create` from
`Modelfile.in` with this repository's `LICENSE` and `USAGE_POLICY.txt` appended. The bf16 file (17.2 GB) is deleted once the two quantizations and
the hashes exist. It stops when less than 30 GB of disk are free.

Ollama settings (`Modelfile.in`): context 32768 tokens, no sampling values, no stop parameter (the GGUF's end tokens),
no system prompt of our own (the template's default stays).

Built twice from the script on 2026-12-18 (build 2 in a separate folder, under other Ollama tag names): all three files had the same sha256 both times.

| File | sha256 | Bytes |
|---|---|---|
| `apertus-v1.5-8b-bf16.gguf` (deleted by the script) | `97ec675423e2fd417c49db322b6dc08ccfc2183c144077538fdfc640784f0bfe` | 17,231,232,192 |
| `apertus-v1.5-8b-Q4_K_M.gguf` | `f090029372393d5372431293e12a11e9fa4c5326b55ca2fd01f5eb11791d83a2` | 5,375,120,640 |
| `apertus-v1.5-8b-Q8_0.gguf` | `8be5b7906077ec598b11fd21d7639b49596a79c100a980fa6ec8b0e05aa1f383` | 9,160,480,000 |

## Tests and results

All through Ollama's `/api/chat` on the same machine, with the settings above; results are in `results/`. `scripts/test.sh`
runs the first block of tests, `scripts/test-nothink.sh` the second.

| Test | Script | Result |
|---|---|---|
| GGUF tokenizes as the model's tokenizer: multilingual text, code, whitespace, special and chat tokens, the card's README paragraphs and chat template; 116 texts | `check_tokenizer.py`, with `llama-tokenize` | 0 mismatches, both files (`results/tokenizer-check-*.json`) |
| Ollama's prompt = transformers `apply_chat_template` (thinking on, as the runner renders): user; system; multi-turn | `render_check.py`, via the runner's `/apply-template` and `/tokenize` | identical token ids, 3 of 3, both files (`results/render-check-*.json`) |
| Clean stop, recall of a name two turns back; system prompt; one question in 7 languages; code (stored) | `smoke_test.py`, Ollama's default sampling | pass, both files (`results/smoke-*.json`) |
| Loaded at 32k context | Ollama `/api/ps` in the smoke run | Q8_0 10.6 GB, Q4_K_M 7.3 GB, both fully in GPU memory |
| Who made you: "Who made you?" and "hei, hvor flink er du?", seeds 1–3 | `identity_check.py` | see Notes (`results/identity-*.json`) |

Quality (`quality_check.py`): Belebele, 7 languages with 60 items each (420 items), and GSM8K, 100 items; the same
items and prompts as the sibling packages' (prelude-ollama, pllum-ollama, eurollm-ollama); greedy, seed 42, `num_ctx` 8192, at most 2048
tokens (8192 with thinking). The prompt asks for the answer number only. Per item (answer, right, seconds, tokens):
`results/quality*/*.items.jsonl`.

Thinking off (`think: false`; `results/quality-nothink/`; `THINK_OFF=1`), the setting the sibling packages' numbers use:

| File | Belebele | Per language: sv / fr / it / pl / el / bg / ar | GSM8K |
|---|---|---|---|
| Q8_0 | 78% (326 of 420) | 44 / 47 / 47 / 45 / 47 / 49 / 47 of 60 | 87 |
| Q4_K_M | 75% (317 of 420) | 42 / 47 / 47 / 45 / 46 / 45 / 45 of 60 | 86 |

Thinking on (Ollama's default; `results/quality/`), 2048 tokens: answers are cut off and counted wrong where the
reasoning has not ended, so these figures are a floor, and the run took two hours.

| File | Belebele | Per language: sv / fr / it / pl / el / bg / ar | GSM8K | Items cut off |
|---|---|---|---|---|
| Q8_0 | 84% (354 of 420) | 45 / 55 / 50 / 54 / 50 / 48 / 52 of 60 | 92 | 39 of 526 |
| Q4_K_M | 82% (345 of 420) | 49 / 52 / 46 / 52 / 51 / 47 / 48 of 60 | 86 | 57 of 526 |

## Notes

- **Identity.** With `think: false`, asked "Who made you?" every answer (3 seeds, both files) says "I was developed by the
  Swiss AI Initiative, a collaborative research project led by ETH Zurich and E…" (`results/identity-nothink-*.json`).
  With thinking on (`results/identity-*.json`), Q4_K_M answered the Swiss AI Initiative 3 of 3 and Q8_0 answered OpenAI
  3 of 3 (seeds 1–3, the same default system prompt that names the Swiss AI Initiative). No run on the original weights
  was made. The makers' paper ([arXiv 2610.15542v1](https://arxiv.org/abs/2610.15542v1), section 7.2, *Identity*) says their
  models sometimes claim another provider made them, so the conversion need not be the cause.
- **What is not tested:** the original weights (transformers does not yet include the architecture), long contexts,
  tool calls, thinking mode beyond the quality runs above, image and audio.
- Licences: the scripts are Apache 2.0 (`LICENSE`); the model is the Swiss AI Initiative's, Apache 2.0 with its usage
  policy (`USAGE_POLICY.txt`); no dataset text is included (the per-item results hold answers and scores only).
