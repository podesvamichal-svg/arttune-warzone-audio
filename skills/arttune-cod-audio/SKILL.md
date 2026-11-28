---
name: arttune-cod-audio
description: Instalace a nastavení bezplatného ArtIsWar audio tunu (Art Tune / Art Tune +, 16kanálový tune pro Call of Duty – Warzone, DMZ, MW4, BO7) na Windows. Postup pokrývá Equalizer APO, VB-Cable, Voicemeeter, AutoEQ pro sluchátka ze Squiglinku, presety z ArtTuneDB a nastavení zvuku ve hře. Použij vždy, když uživatel chce nastavit, aktualizovat, opravit nebo změnit „Art Tune“, „ArtIsWar tune“, „audio tune pro Warzone/CoD“, „zvuk kroků ve Warzone“, presety Theater Clear / Classic LE, hlasitost vlastní zbraně (self-gun) nebo HRIR KU100/KEMAR. Použij ho i tehdy, když pošle odkaz na nové ArtIsWar video nebo řekne, že vyšla nová verze tunu nebo nová hra (např. „vyšel tune pro MW5“), nebo když mu po aktualizaci hry či Windows přestal fungovat zvuk ve sluchátkách přes Art Tune.
---

# ArtIsWar CoD audio tune (free verze) – instalace a nastavení

Ověřeno 28. 11. 2026 na MW4 V1 (knihovna 2026.11-MW4) a instalátoru v1.4. Funguje pro libovolná sluchátka a zvukovku. Konkrétní sestavu si každý vybere sám.

Uživateli piš jeho jazykem. U každé nové věci, kterou nainstaluješ, mu vysvětli, k čemu slouží.

## Nejdřív zjisti sestavu uživatele
Pokud existuje `references/moje-sestava.md`, přečti ji a na nic, co v ní je, se neptej.
Pokud neexistuje, zeptej se (ideálně jedním `AskUserQuestion`) a po dokončení ji vyplň podle `references/moje-sestava.example.md`, ať se příště nemusíš ptát:

| Co | Proč na tom záleží |
|---|---|
| **Model sluchátek** | podle něj se hledá měření na Squiglinku pro EQ |
| **Jak jsou připojená**: USB headset nebo USB kostička / jack do základní desky / jack do DAC nebo zvukové karty (např. M-Audio, Focusrite, Fiio) | určuje výstupní zařízení pro A1 ve Voicemeeteru. U USB headsetů a kostiček je nutné **vypnout jejich virtuální 7.1** (tlačítko na kostičce nebo aplikace výrobce), jinak se bije s tunem |
| **Mixer**: žádný (Voicemeeter nainstaluje instalátor) / už používá Voicemeeter Banana/Potato / Elgato Wave Link | instalátor se na mixer ptá. Wave Link: přidat kanál Art Tune Unified Output do Personal Mix |
| **Hra a režim**: Warzone / DMZ / multiplayer, verze tunu (MW4 V1, BO7 V5…) | vybírá složku knihovny. Tune je stavěný na Warzone, v MP výsledky kolísají |
| **Preset**: styl (Theater Clear doporučený), hlasitost vlastní zbraně (Ultra Low doporučená), HRIR (KU100 doporučený, KEMAR alternativa) | když si uživatel neví rady, použij doporučené hodnoty a řekni mu, že je jde kdykoli přepnout |
| **Software, který zasahuje do zvuku**: SteelSeries Sonar, Nahimic, Dolby Atmos, Razer THX, Logitech G HUB surround | tyto programy je potřeba vypnout nebo z řetězce vyřadit |

## Nástroje (co když některý chybí)
- **Přepis videa**: Nexlev MCP (`get_video_transcript`). Bez něj použij popis videa (web-fetch) nebo požádej uživatele o odkaz na release notes.
- **Squiglink AutoEQ**: Claude in Chrome. Bez něj veď uživatele ručně (Equalizer → Upload Target → vybrat model → AutoEQ → Export) a soubor ať uloží do `library\<HRA>\V<n>\eq\`.
- **Klikání v oknech Windows**: computer-use. Bez něj dej uživateli přesné pokyny krok za krokem (sekce 7).

## Jak tune funguje (potřebuješ to pro diagnostiku)

```
Hra (CoD) → „Art Tune +“ (VB-Cable, 16 kanálů, 24 bitů, 48 kHz)
           → Equalizer APO na tom zařízení: preset .txt (VST plugin ArtTuneKit) + EQ sluchátek + boost
           → „Art Tune Unified Output“ (nahrávací strana kabelu)
           → Voicemeeter: Stereo Input 1 → výstup A1 = fyzická zvukovka (WDM)
           → sluchátka
```
- „Art Tune“ (bez plusu) je starý 8kanálový tune. **Pro 16kanálové tuny musí být zakázaný**, jinak hra zařízení plete.
- „Normal Audio“ je výchozí zařízení Windows bez tunu (Discord, Spotify, hlasový chat).
- Tune existuje jen na Art Tune +. Zbytek PC tím není ovlivněný.

## Omezení, která tě budou brzdit (ať je nezkoušíš obcházet)

- **UAC okno musí potvrdit uživatel.** Zápisy do `C:\Program Files\EqualizerAPO` proto dělej jednorázovým skriptem přes `Start-Process powershell.exe -Verb RunAs -Wait` a výsledek si zapisuj do logu (`Start-Transcript`), ať si ho pak můžeš přečíst.
- **Okna běžící jako správce** (instalátor ArtTune, Device Selector od E-APO) neovládneš kvůli UIPI. Uživatel je obsluhuje podle tvých přesných pokynů. Vidět je můžeš: udělej si `request_access` na „Windows PowerShell“ (tier click, jen pro screenshot).
- **Uživatel často napíše „hotovo“ dřív, než instalátor doběhne.** Vždy si ověř screenshot okna nebo stav systému (`scripts/check-state.ps1`). Instalátor je hotový, až když ukazuje rámeček `SETUP COMPLETE`.
- **Nastavení ve hře nedělej přes computer-use.** Hra má anticheat Ricochet. Dej uživateli checklist.
- **Restart PC nevyvolávej sám**, požádej o něj uživatele. Po restartu se konverzace obnoví a on napíše „pokračuj“.

## Postup

### 0. Zjisti, co je nového
Když uživatel pošle nové video, stáhni si popis a přepis přes Nexlev MCP (`youtube_video_details`, `get_video_transcript`). Přepis bývá velký, proto ho zpracuj Pythonem z uloženého souboru a vytáhni jen kapitoly „Free Guide“. Hledej hlavně:
- název nové knihovny a složky (`library\<HRA>\V<n>\`)
- doporučený preset
- jestli se změnil Speaker output ve hře nebo formát zařízení

Odkazy na release jsou v popisu videa: GitHub `ArtIsWar/ArtTuneDB`, soubor `TUNING_NOTES.md`.

### 1. Stav PC (jen čtení)
Spusť `scripts/check-state.ps1`. Ukáže nainstalované komponenty, zařízení Art Tune s formáty, jestli je E-APO navázaný na Art Tune +, obsah knihovny a 16ch sekci `config.txt`.

Podle výsledku zvol cestu:
- **Nic není nainstalované** → kroky 2 až 8.
- **Instalace je hotová a vyšla jen nová knihovna** → instalátor s volbou **[3] Redownload Library**, pak kroky 4, 5 a 8. Pozor: volba [3] smaže vlastní EQ soubory v knihovně (zálohuje je). EQ sluchátek pak znovu vytvoř nebo zkopíruj ze zálohy.
- **Něco nefunguje** → sekce Diagnostika níže.

### 2. Pojistka
Před první instalací vytvoř bod obnovení. Musí to být Windows PowerShell 5.1, protože `Checkpoint-Computer` v PowerShellu 7 není. Nejdřív dočasně nastav `SystemRestorePointCreationFrequency=0` v `HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore`, jinak Windows povolí jen jeden bod za 24 hodin. Pak `Enable-ComputerRestore C:\` a `Checkpoint-Computer -Description 'Pred ArtTune' -RestorePointType MODIFY_SETTINGS`. Spusť to elevovaně a s transcriptem.

### 3. Instalátor (`irm artiswar.io/tools/ArtTuneGuided | iex`)
1. Stáhni skript jako text do scratchpadu a **projdi ho**:
   - URL (`grep -oE 'https?://…'`)
   - `Read-Host` a menu
   - podezřelá volání: `Invoke-Expression`, `FromBase64`, `ExclusionPath`, `schtasks`, `bcdedit`

   Při kontrole 28. 11. 2026 (v1.4) bylo vše v pořádku: certifikát VB-Audio do TrustedPublisher, anonymní setup-ping (hash Machine GUID), zástupce „Continue ArtTune Setup“ na plochu. Řekni uživateli, co skript dělá.
2. Spusť **prověřenou uloženou kopii**, ne nové stažení:
   `Start-Process "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe" -Verb RunAs -ArgumentList "-NoProfile -NoExit -ExecutionPolicy Bypass -File <kopie.ps1>"`
3. Pokyny pro uživatele, pokud volí **[1] Install**:
   - UAC → Ano. Varování → Enter. Menu → `1`.
   - „Do you use X as your mixer?“ → `n`, pokud Voicemeeter skutečně nepoužívá.
   - ReaPlugs → OK, pak Enter v PowerShellu.
   - **Device Selector od E-APO**: instalátor píše „just CLOSE it“. Osvědčilo se ale **zaškrtnout Art Tune +, Troubleshooting options, vybrat LFX/GFX a dát OK**. Starý „Art Tune“ nezaškrtávat. Upgrades → Yes, ostatní → OK, pak Enter.
   - HeSuVi → Ano, zavřít okno prohlížeče i HeSuVi, pak Enter.
   - Na konci nevolit S (LEQ Control Panel). Restart odmítnout (`n`), restart uděláte společně.
4. Volba [1] stáhne rovnou **nejnovější knihovnu**, takže [3] po čerstvé instalaci není potřeba.
5. Po dokončení znovu spusť `check-state.ps1`. Art Tune + musí mít ve sloupci EAPO hodnotu `yes`. Pokud ji nemá, spusť elevovaně `C:\Program Files\EqualizerAPO\DeviceSelector.exe` a nech uživatele zaškrtnout Art Tune +.

### 4. EQ pro sluchátka (Squiglink AutoEQ)
1. Najdi měření sluchátek. Každá Squiglink databáze má `…/data/phone_book.json`, takže hledej přes `curl … | grep -io '[^"]*<model>[^"]*'`. Ověřené zdroje:
   - **gadgetrytech.squig.link/headsets/**: herní headsety, používá ho autor tunu
   - **suporsalad.squig.link/headphones/**: má třeba HyperX Cloud 2
   - další: squig.link (Super* Review, IEM), kuulokenurkka.squig.link (sluchátka), seznam všech databází je v rozbalovacím menu „More squiglinks“
   - Ověř, že databáze má `extraUploadEnabled = true` a `extraEQEnabled = true` v `config.js`.
   - Když měření nikde není: nabídni nejbližší příbuzný model (stejné měniče nebo řada), nebo použij `library\<HRA>\V<n>\eq\Flat_EQ.txt` (bez korekce sluchátek). Tune funguje i tak, jen méně přesně.
2. Zkopíruj `library\<HRA>\V<n>\<HRA>_Target_V<n>.txt` do pracovní složky session. `file_upload` z Program Files nemusí jít.
3. V Chromu (Claude in Chrome) otevři `…/?share=<Model_s_podtrzitky>` a postupuj podle `references/squiglink-autoeq.md`. Upload targetu přes skrytý input vyžaduje trik, ať se neotevře nativní dialog pro výběr souboru.
4. Výsledný text (Preamp + Filter 1–10) ulož jako `library\<HRA>\V<n>\eq\<HRA>_V<n>_<Sluchátka>.txt`. Kopii dej i do pracovní složky.
5. **Preamp v EQ nech.** Autor ho v původním videu vypíná, ale AutoEQ přidává až +9 dB a bez preampu hrozí clipping. Na tichý zvuk použij `boost.txt`.

### 5. Zápis do config.txt
Použij `scripts/write-eapo-config.ps1` (spustit elevovaně, parametry `-Tune` a `-Eq` jako cesty relativně k `config\`). Skript:
- zálohuje `config.txt` jako `config.txt.pred-claude.bak`
- přepíše v sekci `Device: Art Tune + …` první Include na preset a druhý na EQ
- funguje na prázdné placeholdery i na dřív vyplněné řádky

Doporučený výchozí preset: `<HRA>_V<n>_16ch_TheaterClear-UltraLoGun_HRIR-KU100.txt`.
Názvy presetů: `TheaterClear`, `TheaterClearPlus`, `ClassicLE`, `ClassicLEPlus`, `ClassicLERaw`, `ClassicLERawPlus` × `UltraLoGun`/`LoGun`/`MedGun`/`HiGun`/`ExtraHiGun` × `HRIR-KU100`/`HRIR-KEMAR`.
Změna presetu = jen tento krok. E-APO načte config za běhu, restart ani reboot není potřeba.

### 6. Restart PC
Po instalaci ovladačů (VB-Cable, Voicemeeter, E-APO) je restart nutný. Po aktualizaci knihovny nebo změně presetu není.

### 7. Zařízení Windows a Voicemeeter
**Okno Zvuk** otevři přes `Start-Process rundll32.exe -ArgumentList 'shell32.dll,Control_RunDLL mmsys.cpl,,0'`. Okno patří procesu `rundll32.exe`, takže na něj udělej `request_access`. Seznam je dlouhý (Voicemeeter VAIO, Sonar…) a scrollování je pomalé. Klikni na první položku a naviguj klávesami **End** a **Up**.
- **Art Tune** → pravé tlačítko → Zakázat.
- **Art Tune +** → Vlastnosti → Upřesnit → formát **Kanál 16, 24 bitů, 48000 Hz**. Instalátor ho nechá na 2 kanálech! V nabídce dej End a 4× Up (poslední položka je 16ch 24 bitů 192 kHz). Zaškrtnuté musí zůstat „Povolit zvuková rozšíření“.
- **Normal Audio** → Nastavit výchozí.
- Kontrola: `check-state.ps1` (Art Tune + = 16ch 24bit 48000Hz). Zakázané Art Tune ukáže `Get-PnpDevice` jako `Unknown`.

**Voicemeeter** (`C:\Program Files (x86)\VB\Voicemeeter\voicemeeter_x64.exe`, `request_access` na „Voicemeeter x64“):
- **Stereo Input 1** → WDM → **Art Tune Unified Output**. Může tam zůstat starý, červeně zobrazený „Art Tune (Hi-Fi Cable)“, ten přepiš.
- **A1** → WDM → fyzická zvukovka. Pokud je buffer přes 512 nebo zvuk praská, zkus KS.
- **Menu**: zapnout Auto Restart Audio Engine (A1 i All Device), System Tray a Run on Windows Startup.
- **Menu → System Settings**: Buffering WDM 256. Zkontroluj, že IN1 i OUT A1 mají Status ON a 48000 Hz.

Skryté okno aplikace (třeba SteelSeries GG v liště) vytáhneš přes `user32 ShowWindow(h, 9)` a `SetForegroundWindow`.

### 8. Test a checklist do hry
- **Test:** v okně Zvuk pravým tlačítkem na Art Tune + → **Otestovat**. Hned po kliknutí přibliž (zoom) měřáky Voicemeeteru. Musí reagovat Stereo Input 1 i výstup A (zhruba −9 dB).
- **Checklist pro uživatele:**
  - Master a Effects volume **100**
  - Game sound device **Art Tune +**
  - Speaker output **Windows Default** (ne 7.1)
  - Enhanced Headphone Mode **OFF**
  - Audio Mix **Headphones**
  - Mono **OFF**
  - Asymmetrical Hearing Compensation **OFF**
  - Reduce Tinnitus volitelně
  - Voice chat → **Normal Audio**
  - Hlasitost stahovat knoflíkem na zvukovce nebo ve Voicemeeteru, nikdy ve hře ani ve směšovači Windows.

## Diagnostika (když „nejde zvuk“ nebo „zní divně“)
1. `check-state.ps1`, pak kontrola v tomto pořadí:
   - Art Tune + má 16ch, 24 bitů, 48 kHz a EAPO = yes
   - Art Tune je zakázané
   - config.txt ukazuje na existující soubory (skript vypíše, jestli Include cesty existují)
2. Voicemeeter běží? Má IN1 = Art Tune Unified Output a A1 = správnou zvukovku? Po aktualizaci Windows se může přeházet pořadí zařízení.
3. Ve hře je zařízení Art Tune + a Speaker output Windows Default?
4. Konflikty: SteelSeries Sonar, Nahimic, Dolby Atmos nebo Windows Sonic na stejném řetězci. Sonar se vypíná přímo v GG (u ikony má svítit OFF).
5. Zvuk je tichý → `ArtTuneDB\boost.txt`, `Preamp: +3 dB` až `+6 dB`.
6. Návrat zpět: instalátor → [4] Uninstall everything, nebo bod obnovení.
