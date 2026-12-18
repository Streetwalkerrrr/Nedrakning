# Installera Nedräkning från Windows

Xcode körs på en Mac hos GitHub och bygger appen med widgettillägget. Du signerar paketet på din Windows-dator och installerar det via USB på din egen iPhone. Appens händelser stannar i appen och widgetinställningarna. GitHub behövs vid bygge, och Sideloadly används för installation och omsignering.

## Bygg en IPA-fil

1. Packa upp **Nedrakning-iOS16.zip**. Öppna PowerShell i den uppackade mappen **Nedrakning-iOS16**. Du ska se **Nedrakning.xcodeproj** och undermappen **.github** i den mappen.
2. Skapa ett tomt GitHub-repo med ditt konto. GitHubs standardbyggare är kostnadsfria i offentliga repon, där både källkoden och byggresultatet blir synliga för andra. I ett privat repo använder körningen ditt kontos inkluderade Actions-kvot. Kontrollera återstående kvot om du väljer privat. [GitHub Actions och kostnader](https://docs.github.com/en/actions/concepts/billing-and-usage)
3. Ladda upp projektet till roten i repot, inklusive **.github/workflows/bygg-ipa.yml**. Ett sätt är att köra följande i PowerShell med Git för Windows. Ersätt webbadressen med adressen till ditt tomma repo.

```powershell
git init -b main
git add .
git commit -m "Lägg till Nedräkning och iOS-bygge"
git remote add origin https://github.com/DITT-KONTO/DITT-REPO.git
git push -u origin main
```

4. Öppna **Actions → Bygg Nedräkning för iPhone → Run workflow → Run workflow**. När körningen är grön öppnar du den och laddar ner **Nedrakning-iOS16** under **Artifacts**.
5. Packa upp den nedladdade filen för att få **Nedrakning-iOS16.ipa**. Den filen är osignerad och färdig att välja i installationsverktyget. Bygget kontrollerar att widgettillägget ligger i paketet.

Du behöver bara bygga om paketet när källkoden ändras. Spara IPA-filen lokalt.

## Signera och installera på iPhone

1. Hämta [Sideloadly för Windows hos utgivaren](https://sideloadly.io/) och följ deras instruktioner för Apple-drivrutiner om telefonen inte känns igen.
2. Anslut iPhone via USB, lås upp den och bekräfta att du litar på datorn.
3. Öppna Sideloadly, välj telefonen och dra in **Nedrakning-iOS16.ipa**. Använd ditt Apple-konto lokalt i Sideloadly. Lägg aldrig dina Apple-uppgifter i GitHub-repot eller i arbetsflödet.
4. Behåll appens tillägg. Om alternativet **Remove app extensions** eller **Remove App PlugIns** visas ska det vara avmarkerat, eftersom widgeten ligger i tillägget. Behåll samma Apple-konto och appidentifierare vid förnyelse.
5. Klicka på **Start**. Följ vid behov iPhones anvisningar för att aktivera **Utvecklarläge** under **Inställningar → Integritet och säkerhet** och godkänna utvecklaren i **VPN och enhetshantering**. [Apples guide till utvecklarläge](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device)
6. Öppna **Nedräkning** på iPhone och följ avsnittet om widgetar i **INSTALLATION.md**.

Gratis signering gäller i sju dagar. Förnya med samma IPA från Windows, manuellt eller via Sideloadlys automatiska uppdatering. En ny GitHub-körning behövs bara vid kodändringar. [Sideloadlys vanliga frågor](https://sideloadly.io/faq.html)

Arbetsflödet är förberett och paketerat i projektet. En GitHub-körning och installation på en faktisk iPhone återstår att verifiera.
