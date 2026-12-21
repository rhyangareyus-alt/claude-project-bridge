# Virgil: the room the bridge runs

Virgil is a British butler voice assistant for my room, built and run end to end by Claude projects. He runs on a **2009 iMac** (Core 2 Duo, Linux Mint) with a Kinect as the microphone, a Bose speaker, a Roku TV and WiZ smart lights. Everything below works fully offline in the room. The cloud only hands him work through git.

One Claude project (the room lane) owns the iMac. The others reach the room only through the bridge, so nobody can break the house by accident.

## Ears and voice

- **Offline speech in two stages.** A small Vosk model listens for "Virgil" and catches fast commands. A big Vosk model double checks before anything runs. No cloud speech, no audio leaves the room.
- **A real meaning layer.** One sentence can carry several actions: "Virgil, add eggs to the shopping list and lights off."
- **A recorded voice, never robotic.** 869 lines pre-rendered in one consistent British voice (Kokoro), grouped into about 700 situations so he never says the same line twice in a row. No live text to speech.
- **Manners built in.** Silent while I sleep (except the alarm), one line at a time, no repeat within 20 seconds, at most 4 lines a minute, quieter after 10:45 PM.

## The room

- **Lights:** two lamps and a halo strip, 20 named colours, dimming, warm to cool white, scenes (movie, party, reading) and saved scenes.
- **Sunrise alarm:** the lamps fade up for 30 minutes before the alarm. Snooze and "I'm up" by voice.
- **Presence:** my phone walking in the door lights the room up. Leaving for 20 minutes counts as away.
- **Break mode:** one word closes the room for a holiday. Lights, TV, music and mic off, alarm saved. Reminders that come due are held for a homecoming screen.
- **Music:** Spotify with 94 playlists mapped to moods ("play some chill"), search, queue, volume by voice.
- **Daily life:** shopping and to-do lists, reminders, alarms, named timers, countdowns, agenda, weather, morning brief.

## The TV board

A custom Roku channel turns the TV into Virgil's board.

- Panes for weather, schedule, week, lists, now playing, status, apps, and a morning glance. Pin, stack and clear them by voice.
- **Throw anything:** an iOS share sheet sends a photo or PDF from my phone to the TV. "Throw my Mac" mirrors the MacBook.
- **Models shelf:** 3D models I'm printing show up and spin on command ("show the rifles, bigger, turn it left").
- **Stage mode:** my phone camera tracks my hands so I can flip, zoom and draw on boards on the TV, like a briefing wall. No "Virgil" needed while it's up.

## Phone remote

A web remote on my phone, reachable only over my private Tailscale network. It mirrors every voice action: lights, music, TV keys and typing, lists, alarms, scenes, stage mode, goodnight and break mode.

## Claude in the loop

This is where the bridge matters.

- **Review pane:** a Claude project drops a design into the inbox repo. When I'm home and free, Virgil announces it ("Sir, Claude has sent the remodeled rifles") and puts it on the TV. I answer by voice: "approve", "note make it bigger", or "send it back with notes". The answer is committed back to git for Claude to pick up.
- **Lock screen voice inbox:** I dictate from my iPhone lock screen. The phone lane receives it, sends it over the bridge to the manager, which routes each ask to the lane that owns it, and acks within 3 minutes.
- **Board Desk:** a Dictate button on the remote sends my words to Claude, which draws a board and sends it back to the TV.
- **Text asks:** cloud Claude can send Virgil a typed ask that runs exactly like the same words spoken, with the same guards.
- **Test rig:** a replay rig and a cloud simulation of the room let Claude test voice, remote and stage changes without touching the real room. Nothing reaches the room until I run the final live test.
