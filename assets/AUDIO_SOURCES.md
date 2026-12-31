# Sounds inside the app

Every sound in `android/app/src/main/res/raw/`, where it comes from, and what allows
us to share it. This repository and the app are public, so a sound without such a
permission does not belong here, however easy it is to find online.

Add or replace one with `scripts/fetch_adhan_voices.ps1`. It checks the file, converts
it, and writes the row in the table at the end. `android_native_test.dart` fails when a
sound has no row.

## What was done to them

- `adhan_makkah.mp3`: the Maghrib adhan of 25 February 2012, filmed among the people in
  the Great Mosque by 3omar Faruq and shared on YouTube under CC BY 3.0. Wikimedia
  Commons checked the licence on 14 February 2020. Changes: sound only, seconds 114.2
  to 293.5 of the video, level, mono, MP3. All twelve phrases are there.
- `adhan_aaqib.mp3`: recited and given to the public domain (CC0) by Aaqib Azeez.
  Changes: level and a smaller MP3. All twelve phrases are there.
- `pre_adhan_reminder.mp3`: no recording. Calculated by `scripts/make_reminder_tone.py`
  for this app and given to the public domain (CC0).

## Looked for, and left out (31 December 2026)

- **Abdul Basit Abdus Samad, Sayed al-Naqshabandi, Mishary Alafasy, Mohamed Rifaat:** no
  adhan of theirs with a licence was found on Wikimedia Commons or the Internet Archive.
  The copies on the Internet Archive were uploaded by others and name no licence, or
  call somebody else's recording "public domain". That is not a permission.
- **"AZAAN in makkah", 21 January 2013 (Seyfula Islam, CC BY 3.0):** stops after "hayya
  ala al-falah", so it is not a complete adhan.
- **Prophet's Mosque, Medina (ejaz215, marked CC BY 3.0 on Commons):** clear and complete,
  but it sounds like a broadcast, and its original on Freesound has been deleted. The
  licence can no longer be checked where it was given.
- **Hassan II Mosque, Casablanca (Fraguando, CC BY-SA 4.0):** a street recording with
  people talking. It could not be shown to be complete.
- **"Voices and Faces of the Adhan: Cairo" (Anna Kipervaser, University of Cambridge):**
  real muezzins of Cairo, but CC BY-NC-ND 3.0: not for commercial use, and unchanged.

A voice without a permission can still be used by its owner: copy the file to the phone
and choose it on the adhan screen. It stays on that phone.

## The table

| File | Source | Licence | Length | Format | Size |
| --- | --- | --- | --- | --- | --- |
| `pre_adhan_reminder.mp3` | scripts/make_reminder_tone.py | CC0 1.0, made for this app | 7.5 s | 44100 Hz, 64 kbps, mono | 59 KB |
| `adhan_makkah.mp3` | https://commons.wikimedia.org/wiki/File:Maghrib_Adhan_at_the_Masjid_al_Haram,_Mecca_-_25_Feb,_2012.webm | CC BY 3.0, 3omar Faruq, shortened | 179.4 s | 44100 Hz, 64 kbps, mono | 1,395 KB |
| `adhan_aaqib.mp3` | https://commons.wikimedia.org/wiki/File:The_Adhan_-_Muslim_Call_to_Prayer_-_Aaqib_Azeez.mp3 | CC0 1.0, Aaqib Azeez | 84.5 s | 44100 Hz, 64 kbps, mono | 657 KB |
