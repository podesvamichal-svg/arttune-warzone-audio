# ArtIsWar audio tune pro Call of Duty – skill pro Claude Code

Skill pro [Claude Code](https://claude.com/claude-code), který za vás nainstaluje a nastaví **bezplatný audio tune od ArtIsWar** (Warzone, DMZ, MW4, BO7) na Windows. Funguje pro **libovolná sluchátka a zvukovku**: na začátku se zeptá na vaši sestavu a podle ní vše nastaví.

Tune zesiluje kroky, ztišuje vaši vlastní zbraň a zpřesňuje směr zvuku (16kanálový prostorový zvuk převedený do sluchátek). Všechny zvuky a presety jsou od autora [ArtIsWar](https://www.youtube.com/@ArtIsWar). Tento repozitář jen automatizuje bezplatný ruční návod z jeho videí.

> Placená aplikace [ArtTuneKit](https://artiswar.io/arttunekit) dělá totéž jedním kliknutím a podle autora zní **stejně**. Tento skill je pro ty, kdo chtějí free verzi a nevadí jim pár kroků navíc.

## Co skill udělá
1. Zeptá se na vaši sestavu: sluchátka, připojení, zvukovku, mixer, hru a preset.
2. Vytvoří bod obnovení systému.
3. Projde a spustí oficiální instalátor (VB-Cable, Voicemeeter, Equalizer APO, knihovna presetů).
4. Najde měření vašich sluchátek na Squiglinku a vytvoří **AutoEQ** na target tunu.
5. Zapíše preset a EQ do Equalizer APO.
6. Nastaví zvuková zařízení Windows (Art Tune + na 16 kanálů, starý Art Tune zakáže) a Voicemeeter.
7. Ověří zvuk testovacím tónem a dá vám checklist nastavení do hry.

Některé kroky musíte udělat vy:
- potvrdit UAC okna
- obsloužit okna spuštěná jako správce (Windows nedovolí, aby je ovládal jiný program)
- nastavit zvuk ve hře (kvůli anticheatu)
- restartovat PC

Skill vám u každého kroku přesně řekne, co kliknout.

## Instalace skillu
1. Nainstalujte [Claude Code](https://claude.com/claude-code) (desktopová aplikace nebo CLI).
2. Zkopírujte složku `skills/arttune-cod-audio` do `%USERPROFILE%\.claude\skills\`:
   ```powershell
   git clone https://github.com/podesvamichal-svg/arttune-warzone-audio.git
   Copy-Item .\arttune-warzone-audio\skills\arttune-cod-audio "$env:USERPROFILE\.claude\skills\" -Recurse
   ```
3. Hotovo. Skill se spustí sám, když o tune napíšete.

### Doporučené (ale ne nutné) nástroje v Claude Code
- **Claude in Chrome**: automatické vytvoření AutoEQ na Squiglinku. Bez něj vás skill provede ručně.
- **Computer use**: klikání v nastavení zvuku Windows a ve Voicemeeteru. Bez něj dostanete pokyny krok za krokem.
- **MCP s přepisem YouTube videí**: rychlé zjištění, co je nového v novém videu.

## Jak ho používat
Napište Claudovi přirozeně, například:
- *„Nastav mi ArtIsWar tune na Warzone, mám HyperX Cloud III přes USB.“*
- *„Vyšlo nové ArtIsWar video, tady je odkaz, aktualizuj mi tune.“*
- *„Přepni mi preset na Classic LE s hlasitější zbraní a KEMAR.“*
- *„Po aktualizaci Windows mi nejde zvuk přes Art Tune, zkontroluj to.“*

Svou sestavu si můžete předvyplnit podle šablony [`references/moje-sestava.example.md`](skills/arttune-cod-audio/references/moje-sestava.example.md). Uložte ji jako `moje-sestava.md`. Ten soubor je v `.gitignore`, takže se nikam nenahraje.

## Obsah
| Cesta | Co to je |
|---|---|
| `skills/arttune-cod-audio/SKILL.md` | celý postup a diagnostika |
| `skills/arttune-cod-audio/scripts/check-state.ps1` | rychlá kontrola celého řetězce (jen čte, nic nemění) |
| `skills/arttune-cod-audio/scripts/write-eapo-config.ps1` | přepne preset a EQ v Equalizer APO (spouští se jako správce) |
| `skills/arttune-cod-audio/references/squiglink-autoeq.md` | jak vytvořit AutoEQ na Squiglinku bez ručního klikání |
| `examples/eq/` | hotové EQ pro konkrétní sluchátka a verzi tunu (přidejte svoje přes pull request) |

## Hotová EQ
| Soubor | Sluchátka | Tune | Zdroj měření |
|---|---|---|---|
| `examples/eq/MW4_V1_HyperX_Cloud_II.txt` | HyperX Cloud II | MW4 V1 | SupOrSalad Squiglink, AutoEQ 10× PK |

EQ zkopírujte do `C:\Program Files\EqualizerAPO\config\ArtTuneDB\library\MW4\V1\eq\`. Platí jen pro uvedenou verzi tunu, protože každá verze má vlastní target.

## Licence a poděkování
- Skill a skripty: [MIT](LICENSE).
- EQ soubory v `examples/eq/` jsou odvozené z targetů knihovny [ArtTuneDB](https://github.com/ArtIsWar/ArtTuneDB) od ArtIsWar a šíří se pod stejnou licencí **[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/)** (uveďte autora, nekomerčně, sdílejte stejně).
- Tune, presety a instalátor: © ArtIsWar ([artiswar.io](https://artiswar.io), [YouTube](https://www.youtube.com/@ArtIsWar), [Discord](https://discord.gg/artiswar)). Tento projekt není s autorem nijak spojený.
- Měření sluchátek: komunita [Squiglink](https://squig.link).

**Bez záruky.** Instalace mění zvuková zařízení Windows. Skill proto před změnami vytváří bod obnovení a instalátor má volbu `[4] Uninstall everything`.
