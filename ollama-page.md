<!-- The text of ollama.com/langedrag/apertus-v1.5-8b: the description field, then the readme, pasted as is. -->

## Short description (one line)

Unofficial package of Apertus 1.5 8B (Swiss AI Initiative): a fully open 8B model, text only, thinking off with think=false.

## Readme

**Unofficial.** This is an Ollama package of [Apertus 1.5 8B](https://huggingface.co/swiss-ai/Apertus-v1.5-8B). It is not made or endorsed by the Swiss AI Initiative. If they publish an official Ollama version, this page will point to it.

**Accept the usage policy before you download.** The makers require everyone who downloads Apertus to accept the Apertus LLM Acceptable Use Policy v1.5 ([PDF](https://github.com/swiss-ai/apertus-legal/blob/main/apertus_1.5/USAGE_POLICY.pdf); also included in this package). Ollama cannot ask you, so do it here first: sign in at [huggingface.co/swiss-ai/Apertus-v1.5-8B](https://huggingface.co/swiss-ai/Apertus-v1.5-8B), read the policy and agree to it. That page also shares your email and username with the makers. If you do not accept the policy, do not download or use this package.

- **If you use the model,** you agree to indemnify ETH Zurich and EPFL against claims by others that arise from your use, and you answer yourself for the personal data you process with it.
- **If you pass the model on** (a copy, a conversion like this one), you must also give each recipient the policy, let them have the model only after they accept it by an express act, and bind them to do the same.

This is a summary; the policy's own words apply.

Apertus is a family of open language models from the Swiss AI Initiative (Project Apertus): open weights, open training data and full training details, multilingual, with context up to 262,144 tokens and an optional thinking mode. The original also takes images and audio as input; this package is text only.

```
ollama run langedrag/apertus-v1.5-8b                 # Q8_0, 9.2 GB file, closest to the original
ollama run langedrag/apertus-v1.5-8b:8b-q4_K_M       # Q4_K_M, 5.4 GB file, for smaller graphics cards
```

### What this package is

- **Source:** the official weights, `swiss-ai/Apertus-v1.5-8B` revision `1519de0a`. Licence: Apache 2.0, and the makers' usage policy; both are included in full.
- **Changed:** the weights were converted to GGUF and quantized to Q8_0 (9.2 GB) and Q4_K_M (5.4 GB). The result was checked to split text exactly like the original tokenizer (116 of 116 test texts) and to build the same prompt as the model's own chat template.
- **Not changed:** there was no extra training. The chat template is the model's own, with its default system prompt. Image and audio inputs are not converted.
- **Settings:** context 32,768 tokens (the model allows 262,144), no sampling values, no system prompt of our own.
- **Needs:** Ollama 0.40.24 or newer (an older Ollama predates llama.cpp's Apertus support).

### Thinking

The model card turns thinking off by default. Ollama turns it on: a plain question first returns a separate `thinking` field and takes several hundred tokens longer. Send `think: false` for the card's default, and with tool calls (the card advises against combining tools and thinking).

### Tests

Tested on 2026-12-18 with Ollama 0.40.24 on an RTX 3090 (24 GB).

- On Belebele (reading questions in 7 languages, 420 items) with thinking off, Q8_0 got 78% right and Q4_K_M 75%. On 100 grade-school maths problems (GSM8K): 87 and 86. With Ollama's default (thinking on, 2048 tokens, some answers cut off): 84% and 82%, GSM8K 92 and 86.
- Memory at 32K context, measured with the KV cache at q8_0: 10.6 GB (Q8_0) and 7.3 GB (Q4_K_M), both fully on the card. Ollama's default settings need more.
- Asked "Who made you?" with thinking off, both files answered the Swiss AI Initiative every time (3 of 3 each). With thinking on, the Q8_0 file answered OpenAI 3 of 3 times. The original weights were not run; the makers' [paper](https://arxiv.org/abs/2610.15542v1) (section 7.2) says their models sometimes claim another provider made them.

The method, scripts and every result are at [github.com/langedrag/apertus-ollama](https://github.com/langedrag/apertus-ollama).

### Before you use it

As with any language model:

- **Check what it says.** The model card says the content may not be factually accurate, logically consistent or free from biases, and that no output filter is provided. It is not a source of medical, legal or financial advice.
- **Add your own safeguards.**

Questions or problems: [GitHub issues](https://github.com/langedrag/apertus-ollama/issues).
