<h1 align="center">DScribe</h1>
<p align="center"><b>Push-to-talk voice dictation for macOS, powered by Gemini.</b><br>
Hold a key, speak, release — clean, punctuated text appears in whatever app you're typing in.<br>
An open-source alternative to Wispr Flow. Free to run: transcription uses a free Gemini model.</p>

<p align="center"><a href="https://github.com/jnikhil652/dscribe/releases/latest/download/DScribe.dmg"><b>⬇ Download DScribe.dmg</b></a> · macOS 13+ · Apple Silicon &amp; Intel</p>

## What it does

- **Hold the hotkey, talk, release** — the text is pasted into the focused app. The hotkey is Right Option (⌥) by default and can be changed in the app window's *Hotkey* panel to Right/Left ⌥, Right ⌘, Right ⌃, Right ⇧ or fn.
- **Hands-free.** Double-tap the hotkey to keep recording without holding it; press it again to stop and paste. A 10-minute safety stop ends a forgotten session. On by default; turn it off in the *Hotkey* panel.
- Removes filler words and stutters ("um", "the the").
- Applies self-corrections: *"3 pm, no wait, 4 pm"* → *"4 PM"*.
- Adds punctuation and capitalization; matches tone to the frontmost app (casual in chat, literal in code editors).
- **Cursor-aware.** Reads the text around your cursor, so new dictation matches what's already there: capitalization, names, language and tone. A space is added automatically when you continue a word.
- **Edit mode.** Select text, hold the hotkey (Right Option by default) and say what to do with it: *"make this more formal"* or *"translate to Hindi"*. The selection is replaced with the edited text and the HUD shows *Edited*. Plain dictation still replaces the selection with your words.
- Personal dictionary for names and jargon: `~/.dscribe/dictionary.txt`. Phonetic matching also rewrites sound-alikes to the dictionary spelling (f/ph, c/k, Mac/Mc, split or merged words, e.g. "Git Hub" → "GitHub").
- **Snippets.** Say a trigger phrase and DScribe pastes its expansion. Define them in `~/.dscribe/snippets.txt`, one `trigger => expansion` per line, e.g. `my calendly => https://calendly.com/your-name/30min`. Triggers also work mid-sentence; *Edit Snippets…* opens the file.
- **Saved, searchable history.** Dictations are saved to `~/.dscribe/history.jsonl` (pruned to the newest 2000) and can be searched in the app window's *History* panel.
- **Verbatim mode.** `touch ~/.dscribe/verbatim` (or `DSCRIBE_VERBATIM=1`) keeps every word: no filler removal or rephrasing, only punctuation and capitalization. Remove the file to turn it off.
- **Auto-updates** from GitHub Releases: checks at launch and every 6 hours and pops up *"A new version is available"* with the release notes (**Install & Relaunch**, **Remind Me Later**, **Skip This Version**). Installing verifies the download's SHA-256 and code signature, swaps the app in place and relaunches (waiting until you're not dictating), then shows what's new. Prefer no popup? Turn on *Install updates silently* in the app window's *Updates* panel. *Check for Updates…* is in the menu bar.
- Dark app window with setup checks (API key, Microphone, Accessibility), a "try it" box and dictation history; it also lives in the menu bar after you close the window.

## Install

1. [Download DScribe.dmg](https://github.com/jnikhil652/dscribe/releases/latest/download/DScribe.dmg), open it, drag **DScribe** to **Applications**.
2. DScribe is not notarized (that needs a paid Apple Developer account), so macOS blocks the first launch with *"Apple could not verify DScribe is free of malware"*. Click **Done**, then open **System Settings → Privacy & Security**, scroll down to *"DScribe was blocked"* and click **Open Anyway**. (On macOS 14 and earlier, right-click → Open also works.) Or from a terminal: `xattr -dr com.apple.quarantine /Applications/DScribe.app`
3. Grant **Microphone** and **Accessibility** when prompted (Accessibility lets DScribe see the hotkey and paste text).
4. Add your Gemini API key (free at [aistudio.google.com/apikey](https://aistudio.google.com/apikey)) to `~/.zshenv`:

   ```sh
   export GEMINI_API_KEY="your-key"
   ```

   That's the only setup (or paste the key into the app window's setup panel, which saves it to `~/.dscribe/api_key`). DScribe reads it from `~/.zshenv`, `~/.zsh.env`, `~/.zprofile` or `~/.zshrc` (a Finder-launched app doesn't inherit shell variables, so it parses these files). Alternatively put the key alone in `~/.dscribe/api_key`. Then relaunch DScribe.

## How it works

| Step | Model | Notes |
|---|---|---|
| Live speech-to-text while you hold the key | `gemini-3.5-transcribe-live` | Streams audio over a WebSocket; free tier |
| Cleanup on release (fillers, self-corrections, punctuation, tone) | `gemini-3.5-flash-lite` → `gemini-3.5-flash` | Text-only, ~1s |
| Short dictations (1–2 words) | none (skipped) | Saves ~1s; `DSCRIBE_SHORT_SKIP_WORDS` |
| Fallback if the live connection fails | Same chain, audio upload | Batch mode |

The cleanup step also receives the text around your cursor (and the selection in edit mode).

Typical latency after releasing the key is ~2 seconds.

### Using Gemini 3.8

Gemini 3.8 (`gemini-3.8-flash`) is supported but **off by default**: when this was developed it was frequently overloaded or slow (503s/timeouts), which is bad for dictation. To prefer it, put models in `~/.dscribe/models` (one per line, tried in order with short timeouts, falling through on failure):

```
gemini-3.8-flash
gemini-3.5-flash-lite
```

`DSCRIBE_MODELS` (comma-separated) and `DSCRIBE_LIVE_MODEL` environment variables override these for testing.

## Privacy

Audio goes straight from your Mac to the Google Gemini API using your own key. The text around your cursor (up to ~600 characters before, ~300 after, and any selection) is also sent to the Gemini API with each dictation that goes through cleanup; DScribe never reads it from password fields. DScribe has no server and no telemetry. Your key never leaves your machine except in requests to Google. Free-tier Gemini usage may be used by Google to improve its products — use a paid key if that matters to you. Snippet expansions stay on your Mac (only trigger phrases are sent), and history is stored only locally in `~/.dscribe/history.jsonl` (turn off *Save history* to stop, *Clear…* to delete).

## Build from source

```sh
git clone https://github.com/jnikhil652/dscribe && cd dscribe
./build.sh        # → DScribe.app (universal, ad-hoc signed)
./make-dmg.sh     # → DScribe.dmg
```

Requires Xcode command-line tools (Swift 5.9+). Headless pipeline test (no mic needed):

```sh
DScribe.app/Contents/MacOS/DScribe --live sample.wav [AppName]   # 16 kHz mono PCM16 WAV
DSCRIBE_CONTEXT_SELECTED="hey can u send it" DScribe.app/Contents/MacOS/DScribe --live sample.wav Slack   # fake a selection (edit mode)
```

Releases are built by GitHub Actions: push a tag like `v1.0.0` and `DScribe.dmg` is attached to the release. Installed copies pick it up automatically. Tags with a suffix like `v1.6.0-beta` are published as pre-releases for manual testing: auto-update ignores them, and a beta install updates to the final `v1.6.0` when it ships.

Updater test (no UI): `DScribe.app/Contents/MacOS/DScribe --check-update [--install]`. Build with `VERSION=1.0.0 ./build.sh` to simulate an old version; `DSCRIBE_UPDATE_FEED` points it at another release JSON.

**Release signing.** Ad-hoc signed builds are identified by their exact binary hash, so macOS drops the Accessibility/Microphone grants after every update. Sign releases with a stable self-signed identity instead: run `scripts/make-signing-cert.sh` once and add the two secrets it prints (`SIGNING_CERT_P12`, `SIGNING_CERT_PASSWORD`); the release workflow uses them when present. Locally: `SIGN_IDENTITY="DScribe Self-Signed" ./build.sh`.

**Stale Accessibility grants.** A grant made for a differently-signed build (any ad-hoc release up to v1.3.0) keeps its toggle ON in System Settings but no longer matches the app, so macOS keeps asking. On launch, if Accessibility is not trusted, DScribe runs `tccutil reset Accessibility fun.buildverse.dscribe` to clear its own stale entry before prompting, then relaunches itself as soon as the grant lands (global key monitors added before the grant don't receive events). Manual fix: `tccutil reset Accessibility fun.buildverse.dscribe`, reopen DScribe, allow it once.

## Limitations / roadmap

- Spoken punctuation commands ("comma", "new paragraph") are unreliable because the live model drops them.
- Edit mode needs a selection; voice undo ("scratch that") and custom style instructions are planned.
- Unsigned, un-notarized build; first launch needs *Open Anyway* in Privacy & Security (see Install). You can also build from source, which avoids the warning.
- Not affiliated with Wispr.

## License

MIT
