# Third-Party Notices

## Speaker Embedding Model (Only my voice)

When you enable **Only my voice** (macOS 14+), DScribe downloads the compiled Core ML speaker embedding models (`FBank.mlmodelc` and `Embedding.mlmodelc`) at runtime to `~/.dscribe/models/`. These models are **not** bundled or distributed in `DScribe.dmg`.

- **Upstream models:** pyannote `community-1` / WeSpeaker / BUT Speech@FIT
- **Core ML conversion:** Fluid Inference — [FluidInference/speaker-diarization-coreml](https://huggingface.co/FluidInference/speaker-diarization-coreml) (pinned revision `7eab74f3463c736418d0eb10296261ae581146c9`)
- **Modifications:** Modified Core ML conversions (`FBank.mlmodelc`, `Embedding.mlmodelc`) used for on-device speaker embedding extraction
- **License:** Creative Commons Attribution 4.0 International ([CC-BY-4.0](https://creativecommons.org/licenses/by/4.0/))

## TinyASR (Offline)

- **Engine:** [dkaraush/tinyasr](https://github.com/dkaraush/tinyasr) by Telegram, commit `82df8aaa266baacd80f54f80459028dd24e55b31`, compiled into DScribe unmodified. License: [Apache-2.0](https://www.apache.org/licenses/LICENSE-2.0)
- **Models:** [TelegramMessenger/TinyASR](https://huggingface.co/TelegramMessenger/TinyASR), revision `688bb321efd4609a4ff1378647faba0a6ce4e48e`, downloaded at runtime to `~/.dscribe/models/`, not bundled. License: Apache-2.0. Trained mainly on [YODAS](https://huggingface.co/datasets/espnet/yodas3) (CC BY 3.0)
- **Voice activity detection:** [Silero VAD](https://github.com/snakers4/silero-vad), downloaded with the models. License: MIT
