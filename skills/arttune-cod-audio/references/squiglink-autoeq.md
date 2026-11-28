# Squiglink: nahrání targetu, AutoEQ a export bez nativních dialogů

Ověřeno na suporsalad.squig.link/headphones (graphtool.js). Ostatní Squiglinky používají stejný kód.

Tlačítka „Upload FR“ i „Upload Target“ sdílejí jeden skrytý `<input type=file id="file-fr">`. Kliknutí nastaví proměnnou `uploadType` v closure a otevře nativní dialog pro výběr souboru, který neovládneš. Proto:

1. Otevři `https://<db>.squig.link/<sekce>/?share=<Model_s_podtrzitky>`. Screenshot se může zaseknout (timeout CDP), takže pracuj přes `find`, `javascript_tool` a `file_upload`.
2. Klikni na tlačítko **Equalizer** (najdeš ho přes `find`).
3. Potlač dialog a nastav režim targetu:
   ```js
   const f=document.querySelector('#file-fr'); f.click=()=>{};
   document.querySelector('div.extra-upload > button.upload-target').click(); 'ok'
   ```
4. `file_upload` na ref skrytého `file-input` (zjistíš ho přes `find`), cesta k targetu musí být ve složce session.
5. Ověř, že je target nahraný: v seznamu musí být řádek `<HRA>_Target_V<n> Target`.
6. Vyber model a spusť AutoEQ:
   ```js
   const s=document.querySelector('select[name=phone]');
   s.value=[...s.options].find(o=>o.textContent==='<Název modelu>').value;
   s.dispatchEvent(new Event('input',{bubbles:true})); s.dispatchEvent(new Event('change',{bubbles:true}));
   [...document.querySelectorAll('button')].find(b=>b.textContent.trim()==='AutoEQ').click();
   await new Promise(r=>setTimeout(r,8000)); s.options[s.selectedIndex].textContent
   ```
7. Export zachyť jako text, aby se nic nestahovalo:
   ```js
   const blobs=[]; const oc=URL.createObjectURL; URL.createObjectURL=function(b){blobs.push(b);return oc.apply(this,arguments)};
   const ak=HTMLAnchorElement.prototype.click; HTMLAnchorElement.prototype.click=function(){};
   [...document.querySelectorAll('button')].find(b=>b.textContent.trim()==='Export').click();
   await new Promise(r=>setTimeout(r,500)); HTMLAnchorElement.prototype.click=ak; URL.createObjectURL=oc;
   await blobs.at(-1).text()
   ```
   Výsledek je ve formátu Equalizer APO (`Preamp:` + `Filter n: ON PK Fc … Gain … Q …`).
8. Zavři kartu (`tabs_close_mcp`).

Když `javascript_tool` vrátí `[BLOCKED: Cookie/query string data]`, je to kvůli query stringu v URL ve výstupu. Zdrojový JS si stáhni přes `curl` lokálně.
