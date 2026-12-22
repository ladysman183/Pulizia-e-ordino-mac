# 📂 Mac pulito con Claude

<p align="center">
  <img src="mac-pulito.gif" alt="File in disordine che finiscono ognuno nella sua cartella" width="380">
</p>

**Scrivania piena, Download infinito e documenti mescolati?** Qui trovi il metodo che ho usato sul mio Mac: due piccoli script e i prompt da dare a **Claude**, l'intelligenza artificiale di Anthropic.

Sul mio Mac del 2015 erano **2.501 file (57 GB)**, sistemati con **256 spostamenti**.

> ✅ **Gli script non cancellano e non sovrascrivono nessun file.** Doppioni e file rovinati finiscono in una cartella a parte e decidi tu. Se il risultato non ti piace, un comando rimette tutto com'era.

*L'animazione qui sopra è una dimostrazione: i nomi dei file sono di esempio.*

---

## 🧭 Come funziona

| | Passo | Chi lo fa |
|---|---|---|
| 1 | **Elenco** dei file, con doppioni e file rovinati | `controlla.sh` (legge soltanto) |
| 2 | **Proposta** delle cartelle e piano | Claude, con il tuo ok |
| 3 | **Prova**: vedi gli spostamenti senza toccare niente | `riordina.sh` |
| 4 | **Esegui** | `riordina.sh esegui` |
| 5 | **Annulla**, se cambi idea | `riordina.sh annulla` |

## 🛠️ Cosa ti serve

- Un **Mac**. Non serve installare niente: si usa il Terminale che c'è già
- Un account **Claude** ([claude.ai](https://claude.ai)), va bene anche dal browser
- Un **backup** dei file importanti. Fallo sempre prima di spostare tanti file

---

## 🚀 Passo passo

### 1. Scarica gli script
In questa pagina premi **Code → Download ZIP** e apri lo ZIP. In Download trovi una cartella che finisce con **-main**: rinominala **riordino**, così i comandi qui sotto funzionano così come sono.

### 2. Fai l'elenco
Apri il **Terminale** (Cmd + Spazio, scrivi "Terminale", Invio) e incolla:

```bash
bash ~/Downloads/riordino/controlla.sh
```

Controlla Scrivania, Documenti e Download. Se il Mac chiede il permesso, premi **OK**. Quando leggi **FATTO**, sulla Scrivania c'è **elenco_file.txt**.

**Vuoi controllare una scheda di memoria o un disco esterno?** Metti il suo nome al posto di NOME:

```bash
caffeinate -i bash ~/Downloads/riordino/controlla.sh "/Volumes/NOME"
```

`caffeinate` evita che il Mac vada in stop. Con tanti GB può volerci parecchio.

> 🔒 L'elenco contiene **nomi, dimensioni e date**, non il contenuto dei file. Aprilo prima di darlo a Claude: se un nome è troppo privato, cancella quella riga.

### 3. Dallo a Claude
Trascina **elenco_file.txt** in una chat e usa i prompt di **[PROMPTS.md](PROMPTS.md)**. Claude prima ti propone le cartelle e poi, con il tuo ok, prepara **piano.txt**. Salvalo in **Download**.

> ⚠️ **L'errore che ho fatto io:** non ho detto subito quali cartelle non toccare, e sono state spostate anche quelle dei video da montare. Dillo **prima**.

### 4. Fai la prova

```bash
bash ~/Downloads/riordino/riordina.sh
```

Mostra ogni spostamento e **non tocca niente**. Leggilo con calma.

### 5. Esegui

```bash
bash ~/Downloads/riordino/riordina.sh esegui
```

### 6. Non ti piace? Annulla

```bash
bash ~/Downloads/riordino/riordina.sh annulla
```

Funziona grazie a **registro_riordino.txt**, che trovi in Documenti: non cancellarlo finché non sei sicuro.

### 7. Doppioni e file rovinati
Apri la cartella **99 Da controllare**, guarda i file e butta tu quelli che non servono.

---

## 🔍 Cosa vuol dire lo stato

| Stato | Significato |
|---|---|
| `ok` | nessun problema trovato |
| `ZERO_BYTE` | file vuoto |
| `SOLO_ZERI` | sembra pieno, ma i dati controllati sono tutti vuoti |
| `ILLEGGIBILE` | il Mac non riesce a leggerlo |
| `SOSPETTO_...` | sembra tagliato o con un inizio strano: **aprilo prima di decidere** |
| `PACCHETTO` | app o libreria: non viene controllata dentro |

I doppioni sono copie **identiche**, anche con nomi diversi. Le foto simili o ricompresse non vengono segnalate. Il controllo dei file rovinati è veloce, non perfetto: un `ok` non garantisce che un file sia sano al 100%.

## 🧯 Problemi comuni

**"Operation not permitted"**
Il Terminale non ha il permesso. Vai nelle impostazioni **Privacy e sicurezza → File e cartelle** e attivalo per Terminale. Per una scheda o un disco esterno puoi anche azzerare la scelta con questo comando, poi rilanciare il controllo e premere **OK**:

```bash
tccutil reset SystemPolicyRemovableVolumes com.apple.Terminal
```

**Uso iCloud Drive per Scrivania e Documenti**
Per controllare i file il Mac potrebbe doverli scaricare da iCloud. Assicurati di avere spazio libero.

**Il Terminale sembra fermo**
Con i file grandi è normale. Lascialo aperto, non chiudere il coperchio e non togliere la scheda.

**Leggo "SALTATO"**
Quel file è rimasto dov'era: per esempio non esiste più o a destinazione c'è già un file con lo stesso nome. Incolla le righe a Claude e fatti correggere il piano.

---

## 🛡️ Sicurezza

- `riordina.sh` lavora solo nella tua cartella utente e sui dischi esterni. Rifiuta la cartella Libreria e i file nascosti.
- Non serve la password di amministratore. **Non scriverla mai nel Terminale** per questa guida.
- Usalo a tuo rischio e fai prima un backup.

---

## 🎬 Video

Guarda il video su **TikTok** e **YouTube**: [@ladysman183](https://www.tiktok.com/@ladysman183)

Se la guida ti è stata utile lascia una ⭐ al repository e scrivi **MAC** nei commenti!

---

<p align="center">Fatto da <b>@ladysman183</b> con l'aiuto di Claude · Smart home, trucchi e AI<br><sub>Progetto indipendente, non collegato ad Apple o Anthropic.</sub></p>
