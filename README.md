# Safaynta Computer

Tool yar oo **open-source** ah oo loogu talagalay **nadiifinta iyo kala-saarista** computer-ka (Windows). Waxaa la sameeyay si **ammaan** ah:
- Wax kasta oo la qabto **wuxuu ku qoran yahay log** (`Desktop\Safaynta-Computer\Safaynta-Log.txt`)
- **Waxba si joogto ah looma tirtiro** — ka sokow temp files iyo Recycle Bin (waxaad rabto)
- Empty folders waxay u guuraan `Empty-Junk` (ma tirtirmaan)

## Sida loo isticmaalo

### Qaab 1 — GUI (window leh buttons)
- Double-click `Safaynta.bat` (wuxuu kuu weydiin doonaa admin — "Run as administrator" si Windows Temp loo nadiifiyo)
- Ama right-click `Safaynta.ps1` → "Run with PowerShell"

### Qaab 2 — Web app (browser)
- Double-click `Safaynta-Web.bat`
- Browser wuxuu kuu furi doonaa `http://127.0.0.1:8765`
- Haddii ay dhacdo "URL ACL", ku qor terminal-ka admin:
  `netsh http add urlacl url=http://127.0.0.1:8765/ user=Everyone`

## Hawlaha
1. Sawirka Disk-ka (space banaan)
2. Nadiifi Temp-kaaga (>24 saac)
3. Nadiifi Windows Temp (admin)
4. Nadiifi Recycle Bin
5. Raadi empty folders
6. Empty folders → Empty-Junk (ammaan)
7. Raadi nuqullada (isku magac)
8. Raadi faylasha waaweyn (>100MB)
9. Desktop/Documents/Pictures → LOCAL (registry fix — haddii OneDrive soo noqdo)

## Faylasha
| Fayl | Sharax |
|---|---|
| `Safaynta-Core.ps1` | Xudunta (functions) |
| `Safaynta.ps1` | GUI |
| `Safaynta-Web.ps1` | Web server |
| `Safaynta.bat` / `Safaynta-Web.bat` | Furayaasha (launchers) |

## Open source
MIT License — xor baad tahay inaad isticmaasho, beddesho, u qaybiso.
GitHub lagu dhigid:
```
git remote add origin https://github.com/YOURNAME/Safaynta-Computer.git
git push -u origin main
```

---
Calaamadda: Farat (2026)