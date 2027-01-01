<h1 align="center">DScribe</h1>
<p align="center"><b>Push-to-talk voice dictation for macOS, powered by Gemini.</b><br>
Hold a key, speak, release — clean, punctuated text appears in whatever app you're typing in.<br>
An open-source alternative to Wispr Flow. Free on the Gemini API free tier; the Usage panel shows what it would cost on the paid tier.</p>

<p align="center"><a href="https://github.com/jnikhil652/dscribe/releases/latest/download/DScribe.dmg"><b>⬇ Download DScribe.dmg</b></a> · macOS 13+ · Apple Silicon &amp; Intel</p>

## What it does

- **Hold the hotkey, talk, release** — the text is pasted into the focused app. The hotkey is Right Option (⌥) by default and can be changed in the app window's *Hotkey* panel to Right/Left ⌥, Right ⌘, Right ⌃, Right ⇧ or fn.
- **Hands-free.** Double-tap the hotkey to keep recording without holding it; press it again to stop and paste. A 10-minute safety stop ends a forgotten session. On by default; turn it off in the *Hotkey* panel.
- Removes filler words and stutters ("um", "the the"), applies self-corrections (*"3 pm, no wait, 4 pm"* → *"4 PM"*), and adds punctuation and capitalization matching the frontmost app's tone (casual in chat, literal in code editors).
- **Dictation styles.** Choose **Verbatim**, **Clean** (default), or **Rambler** in the app window's *Hotkey* panel:
  - *Verbatim* keeps every word as spoken (including fillers and self-corrections), adding only punctuation and capitalization. `touch ~/.dscribe/verbatim` (or `DSCRIBE_VERBATIM=1`) forces Verbatim.
  - *Clean* removes fillers/stutters and applies self-corrections.
  - *Rambler* tightens rambling speech into concise, well-formed sentences, merges repeated ideas, drops abandoned tangents, and splits long dictations (> ~60 words) into short paragraphs or lists while keeping every fact, tone, and code-switched word.
- **Translate to.** Pick a target language in the *Hotkey* panel (English, Hindi, Marathi, Spanish, French, German, Japanese, Portuguese, Arabic, or Chinese (Simplified)) to speak in any language and have DScribe type the translation using `gemini-4-live-translate` (not applied in Edit mode).
- **Polish (`⌥1` / `⌥2` / `⌥3`, `⌃⌥P`).** Select text in any app and press `⌃⌥P` for a neutral polish (clarity, grammar, spelling, and punctuation while preserving meaning, tone, language, formatting, and code), or `⌥1` / `⌥2` / `⌥3` to rewrite it in a preset tone (defaults: **Professional**, **Friendly**, **Casual**). Rename presets, edit tone instructions, pick quick tones, or *Reset to defaults* in the app window's *Polish* panel, or trigger any option from the *Polish* submenu in the menu bar. `⌥1`/`⌥2`/`⌥3` are intercepted so `¡ ™ £` are not typed (needs Accessibility); selection is read via Accessibility with a `⌘C` fallback in Electron/web apps, restoring your previous clipboard afterward.
- **Flow Bar.** A floating dark pill at the bottom center of the active screen shows a 9-bar live audio waveform while listening (expanding with a label for hands-free or translation), shimmers while processing, and displays status (*Done*, *Edited*, *Polished*) before fading out.
- **Mic level.** **Auto** (default) boosts quiet speech toward a steady level (up to +20 dB, without boosting background silence, and with a soft limiter to prevent clipping) before audio goes to Gemini; **Off** uses the raw mic, or choose a fixed **+6 dB** / **+12 dB** boost in the app window's *Hotkey* panel. The Flow Bar meter is dB-scaled.
- **Only my voice.** Enroll your voice once (~20 s) in the app window's *Only my voice* panel (macOS 14+). While dictating, ~1 s audio blocks are matched against your voiceprint and blocks dominated by another voice are replaced with silence (not deleted) before reaching Gemini. The speaker model (~15 MB; see [NOTICE.md](NOTICE.md)) downloads on first use to `~/.dscribe/models/`, and your voiceprint is saved to `~/.dscribe/voiceprint.json`. Adjust the *Strictness* slider (default `0.45`), override with `DSCRIBE_ONLY_MY_VOICE=1` / `DSCRIBE_VOICE_THRESHOLD`, or enable a per-block score log with `touch ~/.dscribe/voicegate.debug` (writes to `~/.dscribe/voicegate.log`). *Limitation:* people talking at the exact same time as you are not separated yet (only blocks dominated by another voice are silenced); a close mic helps most.
- **Cursor-aware.** Reads the text around your cursor, so new dictation matches what's already there: capitalization, names, language and tone. A space is added automatically when you continue a word.
- **Edit mode.** Select text, hold the hotkey (Right Option by default) and say what to do with it: *"make this more formal"* or *"translate to Hindi"*. The selection is replaced with the edited text and the Flow Bar shows *Edited*. Plain dictation still replaces the selection with your words.
- **Command mode.** Hold the hotkey **+ ⇧** (or press ⇧ while already holding it), say what you want, release. With text selected, the result replaces it (*"make this shorter"*, *"reply politely that I can't make it"*); a question about it (*"what does this mean?"*) copies the answer to the clipboard and leaves your text alone. With nothing selected, DScribe writes new text at the cursor (*"write a thank-you note to Priya"*). Unlike Edit mode, what you say is always treated as an instruction, and selections in Electron and web apps are found with a `⌘C` fallback. If something fails, your text is unchanged; if you switch apps before it finishes, the result is copied instead of pasted. Selections up to 12,000 characters. If your hotkey is Right ⇧, use ⌃ instead. On by default; turn it off in the *Hotkey* panel.
- **Offline.** Transcribes on your Mac with Telegram's [TinyASR](https://github.com/dkaraush/tinyasr) instead of Gemini.
  - **Automatic (on by default).** With no internet, no API key, or when Gemini fails, DScribe uses it for that dictation. The Flow Bar says *Offline*.
  - **Offline mode.** Turn it on in the *Offline* panel or the menu bar and every dictation stays on your Mac; it never falls back to Gemini. It works without an API key.
  - The model (about 35 MB) downloads once to `~/.dscribe/models/`, by itself when you are online and not on a hotspot. Pick English, Hindi + English or Marathi + English.
  - Your dictionary, learned names and whole-phrase snippets still apply. AI cleanup, edit mode, command mode, Polish and translation need Gemini: text you select is replaced by what you say, and translation types what you said.
- **Learning (off by default).** Turn on *Learn from my dictations* in the app window's *Learning* panel. Three things then happen:
  - Fix a misheard name by hand within a minute of dictating (*"describe"* → *"dScribe"*) and DScribe remembers it. It only learns sound-alike names and terms, not rewordings or typos, and only in apps whose text fields Accessibility can read.
  - Every 25 dictations it sends up to 80 recent history entries to Gemini to find mis-hearings that repeat and habits in how you write. A mis-hearing is kept only if your history shows it at least twice.
  - Dictation uses the learned names and formatting. Command mode also uses your writing habits and what you dictated in the same app in the last hour, so *"write that as a message to the client"* knows what *that* is.

  Everything learned is listed in the panel, where you can remove single items (they are not learned again) or *Forget all*. It is stored in `~/.dscribe/learned.json`.
- Personal dictionary for names and jargon: `~/.dscribe/dictionary.txt`. Phonetic matching also rewrites sound-alikes to the dictionary spelling (f/ph, c/k, Mac/Mc, split or merged words, e.g. "Git Hub" → "GitHub").
- **Snippets.** Say a trigger phrase and DScribe pastes its expansion. Define them in `~/.dscribe/snippets.txt`, one `trigger => expansion` per line, e.g. `my calendly => https://calendly.com/your-name/30min`. Triggers also work mid-sentence; *Edit Snippets…* opens the file.
- **After-dictation script (advanced).** Put an executable at `~/.dscribe/after-dictation` and DScribe runs it after each dictation, once the text is pasted, with two arguments: the audio (16 kHz mono WAV) and a JSON file (`text`, `raw`, `edited`, `app`, `model`, `ms`). Both files are deleted when it ends; it is stopped after 2 minutes. Not run for command mode or translation. Without that file nothing happens.
- **Saved, searchable history.** Dictations are saved to `~/.dscribe/history.jsonl` (pruned to the newest 2000) and can be searched in the app window's *History* panel.
- **Usage meter.** The app window's *Usage* panel shows **Today** / **This month** / **All time** estimated costs from real token counts at Google's paid-tier prices (free tier is not charged), a per-model breakdown, and the monthly count of cancelled or timed-out requests. Logs are stored locally in `~/.dscribe/usage.jsonl` (*Open usage file* / *Reset usage*).
- **Auto-updates** from GitHub Releases: checks at launch and every 6 hours and pops up *"A new version is available"* with the release notes (**Install & Relaunch**, **Remind Me Later**, **Skip This Version**). Installing verifies the download's SHA-256 and code signature, swaps the app in place and relaunches (waiting until you're not dictating), then shows what's new. Prefer no popup? Turn on *Install updates silently* in the app window's *Updates* panel. *Check for Updates…* is in the menu bar.
- Dark app window with setup checks (API key, Microphone, Accessibility), a "try it" box and dictation history; it also lives in the menu bar after you close the window.

## Install

1. [Download DScribe.dmg](https://github.com/jnikhil652/dscribe/releases/latest/download/DScribe.dmg), open it, drag **DScribe** to **Applications**.
2. Open DScribe. It is signed with an Apple Developer ID and notarized by Apple, so it opens without a security block.
3. Grant **Microphone** and **Accessibility** when prompted (Accessibility lets DScribe see the hotkey and paste text).
4. Add your Gemini API key (free at [aistudio.google.com/apikey](https://aistudio.google.com/apikey)) to `~/.zshenv`:

   ```sh
   export GEMINI_API_KEY="your-key"
   ```

   That's the only setup (or paste the key into the app window's setup panel, which saves it to `~/.dscribe/api_key`). DScribe reads it from `~/.zshenv`, `~/.zsh.env`, `~/.zprofile` or `~/.zshrc` (a Finder-launched app doesn't inherit shell variables, so it parses these files). Alternatively put the key alone in `~/.dscribe/api_key`. Then relaunch DScribe.

## How it works

| Step | Model | Notes |
|---|---|---|
| Live speech-to-text while you hold the key | `gemini-4-live` (fallback: `gemini-3.5-transcribe-live`) | Streams audio over a WebSocket; falls back automatically if the live stream fails |
| Live translation (when *Translate to* is set) | `gemini-4-live-translate` | Streams audio and translates directly; falls back to batch transcribe + cleanup translation |
| Cleanup, Polish (`⌥1`–`⌥3`, `⌃⌥P`), Edit mode and Command mode | `gemini-3.1-flash-lite` ⚡ `gemini-3.5-flash-lite` (fallback: `gemini-3.8-flash` → `gemini-4-hydrogen`) | Text-only; races first and last model (hedge after 0.6 s for cleanup, 1.2 s otherwise, or on primary failure; first wins, other cancelled); per-model timeouts (4s first for cleanup, 3s middle, 6s last). Plain dictation stops waiting after about 2 s and pastes the live transcript |
| Short dictations (1–2 words) | none (skipped) | Saves ~1s; `DSCRIBE_SHORT_SKIP_WORDS` |
| Already clean transcripts (up to 40 words) | none (skipped) | No fillers, repeats, corrections, numbers, spoken punctuation, snippets or dictionary sound-alikes; `DSCRIBE_ALWAYS_CLEAN=1` turns this off |
| Fallback if the live connection fails or misses speech | Same text model chain, audio upload | Batch mode; races first and last model; per-model timeouts (12s first, 8s middle, 30s last) |

The cleanup step also receives the text around your cursor (and the selection in edit mode).

**First and last words.** The mic stays open for 60 s after a dictation (the macOS mic indicator stays on), so the next one starts instantly and includes the 300 ms before the key press. That audio stays in memory and is dropped unless you dictate. Bluetooth mics are never kept open. Change it with `defaults write fun.buildverse.dscribe micWarmSeconds -float 0` (0 = off) and relaunch. After release, recording continues for 0.2 s, or up to 0.5 s while you are still speaking. Words that cleanup drops from the start or end are put back unless they are fillers, repeats or corrections.

**Finding lost words.** Each line in `~/.dscribe/history.jsonl` also has `raw` (the live transcript before cleanup) and `ms` (time after key release: `tail`, `live`, `cleanup`, `total`). Command mode entries have the spoken instruction in `raw` and `command` instead of `cleanup`.

### Architecture

DScribe is one native Swift app (`Sources/main.swift`, AppKit + SwiftUI, no helpers or servers). The path of one dictation:

```
hotkey down (Right ⌥ by default, or PadKey's ⌥ key from a phone)
  → Recorder: mic → 16 kHz mono PCM16 → AudioGain (Auto / +6 / +12 dB, soft limiter) → Flow Bar meter
  → [Only my voice] VoiceGate: 1 s blocks → on-device Core ML speaker embedding → blocks closer to another voice become silence
  → LiveSession: streams audio to gemini-4-live (or gemini-4-live-translate) over a WebSocket
  → FocusContext: text around the cursor and the selection, read through Accessibility
hotkey up
  → live transcript → Gemini.cleanup (gemini-3.1-flash-lite ⚡ gemini-3.5-flash-lite race, cursor context, style, dictionary, snippets)
     (already clean: pasted as is; live failed or missed speech: batch upload of the same, gated, audio)
  → Inserter: paste into the frontmost app, then restore the clipboard
  → HistoryStore (history.jsonl) · UsageStore (usage.jsonl, tokens and paid-tier cost) · Flow Bar "Done" / "Edited"
```

| Component | Role |
|---|---|
| `AppDelegate` | Menu bar item, hotkey monitor (`flagsChanged`), hands-free (double-tap), Polish shortcuts, main window |
| `Recorder` + `AudioGain` | Mic capture and automatic gain; hands 16 kHz chunks to the gate or straight to the live session |
| `VoiceGate`, `Voiceprint`, `SpeakerModel` | *Only my voice*: voiceprint from enrollment, per-block speaker matching, model download on first use (macOS 14+) |
| `LiveSession` / `Gemini` | Live streaming, batch transcribe, cleanup / Polish / edit with the hedged model race |
| `FocusContext` / `Selection` / `Inserter` | Read the text around the cursor; read the whole selection (Accessibility, then `⌘C`); paste the result |
| `HUD` | Flow Bar: a Core Animation pill, its 60 fps timer runs only while listening or processing |
| `UsageStore`, `HistoryStore` | Local JSONL files in `~/.dscribe/` (usage kept 400 days) |
| `Learner`, `EditWatch` | Learned names and habits (`learned.json`): a few one-shot reads of the field in the minute after a paste, and a history review every 25 dictations; no timers while idle |
| `Offline` | TinyASR (Rust, linked in): routing, model download with pinned checksums, transcription after release. The model loads when a recording starts (about 120 MB) and is dropped 2 minutes after the last use |
| `AfterDictation` | Runs the optional `~/.dscribe/after-dictation` script, one at a time on a background queue |
| `Updater` | GitHub Releases check, DMG download, SHA-256 + signature checks, in-place swap |
| `MainView` (SwiftUI) | Setup, Hotkey, Only my voice, Learning, Polish, Try it, History, Usage, Updates panels |

**Staying lightweight** (about 1.5 MB download, ~50 MB RAM and ~0% CPU while idle):

- The main window refreshes its status every 1.5 s, but writes a value only when it changed; a write of an unchanged value
  re-renders the whole window.
- Closing the window drops its SwiftUI view, so a closed window costs nothing; reopening builds a fresh one.
- The Flow Bar timer stops when the pill hides; the speaker model loads only when *Only my voice* is on.
- v1.6.0-beta.6 broke these and sat at 85-97% CPU while idle; beta.7 fixed it. Check a UI change against them before a
  release, and measure with `sample <pid> 2` (look for `layoutIfNeeded` on the main thread).

### Models & overrides

Cleanup and Polish race the first model (`gemini-3.1-flash-lite`) against the last (`gemini-3.5-flash-lite`): the hedge starts after 0.6 s for cleanup and 1.2 s for Polish and audio upload (or immediately if the primary fails), the first answer wins, and the other is cancelled. `gemini-3.8-flash` → `gemini-4-hydrogen` are tried in order only as a last resort if both fail. Requests use `thinkingBudget: 0` for `gemini-3.1-*` and `gemini-2.5-*`, `low` thinking for `gemini-4-*` and `gemini-3.8-*`, and `minimal` for smaller flash models (retrying without `thinkingConfig` if a model rejects the thinking level or budget).

`DSCRIBE_HEDGE_MS` overrides the hedge delay in milliseconds (for all requests; `0` disables racing and tries models sequentially). To override the text model chain, put model names in `~/.dscribe/models` (one per line or comma-separated) or set `DSCRIBE_MODELS` (comma-separated). `DSCRIBE_LIVE_MODEL` and `DSCRIBE_TRANSLATE_MODEL` override the live streaming and live translation models.

## Privacy

Audio goes straight from your Mac to the Google Gemini API using your own key, except when a dictation is transcribed offline: then neither audio nor text leaves your Mac. In *Offline mode* that is every dictation, and Learning's reviews are paused. The offline model is downloaded from Hugging Face. If *Only my voice* is enabled, your voiceprint and speaker model stay on your Mac and voice matching runs locally; only the gated audio goes to Gemini. The text around your cursor (up to ~600 characters before, ~300 after, and any selection) is also sent to the Gemini API with each dictation that goes through cleanup, and with each command; DScribe never reads it from password fields. DScribe has no server and no telemetry. Your key never leaves your machine except in requests to Google. Free-tier Gemini usage may be used by Google to improve its products — use a paid key if that matters to you. Snippet expansions stay on your Mac (only trigger phrases are sent), and history is stored only locally in `~/.dscribe/history.jsonl` (turn off *Save history* to stop, *Clear…* to delete). If you install an after-dictation script, it receives the audio and text of each dictation on your Mac; what it does with them is up to that script. If you turn on *Learning*, DScribe re-reads the field you dictated into for up to a minute (that check stays on your Mac), sends up to 80 recent history entries to Gemini for each review, and adds what it learned to later requests; commands also include up to 6 dictations from the last hour in the same app.

## Build from source

```sh
git clone https://github.com/jnikhil652/dscribe && cd dscribe
./build.sh        # → DScribe.app (universal, ad-hoc signed)
./make-dmg.sh     # → DScribe.dmg
```

Requires Xcode command-line tools (Swift 5.9+) and [Rust](https://rustup.rs) (the offline engine is fetched at a pinned commit and built). Headless pipeline test (no mic needed):

```sh
DScribe.app/Contents/MacOS/DScribe --live sample.wav [AppName]   # 16 kHz mono PCM16 WAV
DSCRIBE_CONTEXT_SELECTED="hey can u send it" DScribe.app/Contents/MacOS/DScribe --live sample.wav Slack   # fake a selection (edit mode)
DSCRIBE_CONTEXT_SELECTED="hey can u send it" DScribe.app/Contents/MacOS/DScribe --command "make this formal" Mail   # command mode without the mic
DScribe.app/Contents/MacOS/DScribe --guard "Zebra, please call" "Please call"   # offline: first/last word guard
DScribe.app/Contents/MacOS/DScribe --clean "raw transcript" [AppName]   # the cleanup step without audio
DScribe.app/Contents/MacOS/DScribe --offline sample.wav [en|hi|mr]   # TinyASR on this Mac; downloads the model the first time
DScribe.app/Contents/MacOS/DScribe --offline-test   # no model needed: when offline is used, and local spelling fixes
DScribe.app/Contents/MacOS/DScribe --learn-test   # offline: which hand edits are learned
DScribe.app/Contents/MacOS/DScribe --learn   # review your saved history and print what it would learn; saves nothing
DScribe.app/Contents/MacOS/DScribe --voice-score enroll.wav test.wav [blockSeconds=1.0]   # score speaker similarity per block
```

Releases are built by GitHub Actions: push a tag like `v1.0.0` and `DScribe.dmg` is attached to the release. Installed copies pick it up automatically. Tags with a suffix like `v1.6.0-beta` are published as pre-releases for manual testing: auto-update ignores them, and a beta install updates to the final `v1.6.0` when it ships.

`DSCRIBE_LEARNING=1`/`0` overrides the learning switch and `DSCRIBE_LEARNED` points it at another file, for tests.

Updater test (no UI): `DScribe.app/Contents/MacOS/DScribe --check-update [--install]`. Build with `VERSION=1.0.0 ./build.sh` to simulate an old version; `DSCRIBE_UPDATE_FEED` points it at another release JSON.

**Release signing.** Since v1.7.1, releases are signed with a Developer ID certificate, use the hardened runtime and are notarized (secrets `DEVELOPER_ID_P12`, `DEVELOPER_ID_PASSWORD`, `NOTARY_KEY_P8`, `NOTARY_KEY_ID`, `NOTARY_ISSUER_ID`). Without those secrets the workflow falls back to a self-signed identity from `scripts/make-signing-cert.sh` (`SIGNING_CERT_P12`, `SIGNING_CERT_PASSWORD`). macOS ties the Microphone and Accessibility grants to the signing certificate, so updating from v1.7.0 or older asks for them once more.

**Stale Accessibility grants.** A grant made for a differently-signed build (any ad-hoc release up to v1.3.0) keeps its toggle ON in System Settings but no longer matches the app, so macOS keeps asking. On launch, if Accessibility is not trusted, DScribe runs `tccutil reset Accessibility fun.buildverse.dscribe` to clear its own stale entry before prompting, then relaunches itself as soon as the grant lands (global key monitors added before the grant don't receive events). Manual fix: `tccutil reset Accessibility fun.buildverse.dscribe`, reopen DScribe, allow it once.

## Limitations / roadmap

- Spoken punctuation commands ("comma", "new paragraph") are unreliable because the live model drops them.
- Edit mode needs a selection (Command mode doesn't); voice undo ("scratch that") and custom style instructions are planned.
- Not affiliated with Wispr.

## License

MIT. See [NOTICE.md](NOTICE.md) for third-party model attributions.
