# Third-Party Notices

## Speaker Embedding Model (Only my voice)

When you enable **Only my voice** (macOS 14+), DScribe downloads the compiled Core ML speaker embedding models (`FBank.mlmodelc` and `Embedding.mlmodelc`) at runtime to `~/.dscribe/models/`. These models are **not** bundled or distributed in `DScribe.dmg`.

- **Upstream models:** pyannote `community-1` / WeSpeaker / BUT Speech@FIT
- **Core ML conversion:** Fluid Inference — [FluidInference/speaker-diarization-coreml](https://huggingface.co/FluidInference/speaker-diarization-coreml) (pinned revision `7eab74f3463c736418d0eb10296261ae581146c9`)
- **Modifications:** Modified Core ML conversions (`FBank.mlmodelc`, `Embedding.mlmodelc`) used for on-device speaker embedding extraction
- **License:** Creative Commons Attribution 4.0 International ([CC-BY-4.0](https://creativecommons.org/licenses/by/4.0/))
