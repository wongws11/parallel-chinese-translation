import requests
import json

def translate(text: str, source_lang: str = "en", target_lang: str = "zh-CN") -> str:
    prompt = (
        f'user\n'
        f'[{{"type": "text", "source_lang_code": "{source_lang}", "target_lang_code": "{target_lang}", "text": "{text}"}}]\n'
        f'model\n'
    )

    result = ""
    with requests.post(
        "http://127.0.0.1:8080/v1/completions",
        json={
            "prompt": prompt,
            "temperature": 0.1,
            "stop": ["\nuser", "<eos>", "<end_of_turn>"],
            "stream": True,
            "max_tokens": 1024,
        },
        stream=True
    ) as resp:
        resp.raise_for_status()
        for line in resp.iter_lines():
            if not line:
                continue
            line = line.decode("utf-8")
            if not line.startswith("data: "):
                continue
            data = json.loads(line[len("data: "):])
            token = data["choices"][0]["text"]
            print(token, end="", flush=True)
            result += token
            if data["choices"][0].get("finish_reason"):
                break
    print()  # final newline
    return result


if __name__ == "__main__":
    text = """
Jeffrey Epstein was running 'the world's largest honeytrap operation' on behalf of the KGB when he procured women for his network of associates, intelligence sources believe.

The release of more than three million new documents relating to the late sex offender gives credence to incendiary claims made by senior security officials: that Epstein was working on behalf of Moscow, and possibly Israel, when he facilitated assignations for some of the world's most powerful men.

The files include 1,056 documents naming Russian President Vladimir Putin and 9,629 referring to Moscow. Epstein even seems to have secured audiences with Putin after his 2008 conviction for procuring a child for prostitution.
"""
    print("Original Text:\n", text)
    for lang in ["zh-HK", "zh-TW", "zh-CN"]:
        print(f"Translating to {lang}:\n")
        translate(text, source_lang="en", target_lang=lang)