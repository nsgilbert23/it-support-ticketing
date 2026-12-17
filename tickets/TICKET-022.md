# TICKET-022: Video Conferencing Microphone Failure (Teams/Zoom)

- **Category:** Audio & Collaboration
- **Method:** `GUI`
- **Priority:** High (`Urgent - 2 Hour SLA`)
- **Status:** Resolved

## Symptoms
Remote user could not be heard on Microsoft Teams calls despite the headset microphone being connected.

## Triage & Resolution Steps
1. Checked **Settings → System → Sound → Input** and confirmed `Microphone (Senary Audio)` was selected as the default device. *(Identified and resolved input mute toggle next to volume `100`.)*
   - ![Sound Input](../assets/screenshots/ticket-022-sound-input.png)
2. Opened **Sound Control Panel (`mmsys.cpl`) → Recording** tab and verified `Microphone (Senary Audio)` was **Default Device** while disconnected Bluetooth headsets (`LP-V68`, `P47`, `TWS`) were ruled out.
   - ![Recording Devices](../assets/screenshots/ticket-022-mmsys-recording.png)
3. Opened **Microphone Properties → Advanced** tab and unchecked **Allow applications to take exclusive control of this device** (`2 channel, 24 bit, 48000 Hz`) so switching between Zoom and Teams does not lock the audio stream.
   - ![Exclusive Mode](../assets/screenshots/ticket-022-exclusive-mode.png)
4. Opened **Settings → Privacy & security → Microphone** and confirmed **Microphone access**, **Let apps access your microphone**, and **Microsoft Teams** were all set to **On**.
   - ![Microphone Privacy](../assets/screenshots/ticket-022-mic-privacy.png)

## Verification
Live input level meter responded dynamically and passed the Microsoft Teams test call.