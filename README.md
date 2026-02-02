# Parallel Chinese Translation

A fine-tuned translation large language model (LLM) aimed at providing translation between the subtle differences of Chinese (Hong Kong), Chinese (Taiwan), and Chinese (Mainland China).

The output model is a fine-tuned version of google/translategemma-12b-it.

## Background

Chinese is a complex language family with many regional variants. Although the three major variants—Hong Kong, Taiwan, and Mainland China—share a largely common written form, they differ significantly in vocabulary, expressions, and even certain grammatical structures. From a PR and marketing perspective, adapting content to the target audience is essential to ensure clarity, accuracy, and cultural relevance.

Apple is one of the few companies that truly understands the importance of localizing content for different Chinese-speaking regions. For many years, it has maintained separate websites and marketing materials for Hong Kong, Taiwan, and Mainland China, recognizing the distinct linguistic preferences of each market. Over decades, Apple has published newsletters and press releases carefully tailored to each region, resulting in a high-quality parallel corpus for Chinese localization.

I have long wanted to build something using this valuable corpus. With recent advances in large language models, it has never been easier to fine-tune models for specialized tasks. After Google released its open-weight translation model `translategemma`, I decided to fine-tune it specifically for Chinese variant translation.

## Data Parsing

After data cleaning, we obtained 7,304 sentence pairs of each of the four language directions:

- en
- zh-HK
- zh-TW
- zh-CN

Cross product of the three Chinese variants gives us nine translation directions:

- en -> zh-HK
- en -> zh-TW
- en -> zh-CN
- zh-HK -> zh-TW
- zh-HK -> zh-CN
- zh-TW -> zh-HK
- zh-TW -> zh-CN
- zh-CN -> zh-HK
- zh-CN -> zh-TW

Total of 63,306 training samples.

## Traning/ Fine-tuning

The model is fine-tuned using Unsloth library on a single NVIDIA H100 80GB GPU rented on RunPod. The fine-tuning process took approximately 3.8 hours to complete.

## Model Weights Download

See huggingface model page: [parallel-chinese-translation](https://huggingface.co/wws11/parallel-chinese-translation-gguf-Q8_0)

Unfortunately, due to a mis-click at the end of server session, The final unquantized model weights were lost. Only the last checkpoint and Q8_0 quantized model weights are available. Of course you can always re-launch an instance and load the last checkpoint to pick up where it left off. But for such small project there is no actual need to do so.

## Usage and performance

The model should not be used via the classic chat prompt template. Instead, it should be used with direct translation prompts.

```python
prompt = (
        f'user\n'
        f'[{{"type": "text", "source_lang_code": "{source_lang}", "target_lang_code": "{target_lang}", "text": "{text}"}}]\n'
        f'model\n'
    )
```

You can find pre-wrote prompting script under the `scripts` directory.
