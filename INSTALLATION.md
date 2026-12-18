# Nedräkning

En svensk iPhone-app för iOS 16 eller senare. Skapa, ändra och radera namngivna händelser med datum och tid. Appen sparar händelserna lokalt. Varje widgetinstans kan visa en egen nedräkning. Appen har inga köp, konton eller externa tjänster vid användning.

## Gratis installation på egen iPhone

Om du använder Windows, följ [Windows-guiden](INSTALLATION-WINDOWS.md). Den beskriver hur GitHub bygger projektet på macOS och hur du installerar och förnyar signeringen från Windows.

För installation direkt från Xcode behöver du en Mac och en version av Xcode som stöder både Macens macOS-version och din iPhones iOS-version. Xcode är gratis. [Apples lista över Xcode-versioner och systemkrav](https://developer.apple.com/xcode/system-requirements/)

1. Packa upp ZIP-filen på Macen och öppna **Nedrakning.xcodeproj**.
2. Öppna **Xcode → Settings → Accounts** och logga in med ditt Apple-konto.
3. Klicka på det blå projektet i navigatorn. Under **Targets** väljer du först **Nedrakning** och sedan **NedrakningWidget**. I **Signing & Capabilities** markerar du **Automatically manage signing** och väljer samma **Personal Team** för båda.
4. Om de förvalda identifierarna redan används, ge appen ett unikt **Bundle Identifier**, till exempel `se.dittunikaalias.nedrakning`. Sätt widgetens identifierare till samma värde följt av `.widget`. Behåll identifierarna vid senare installationer.
5. Anslut iPhone via USB, lås upp den och bekräfta att du litar på datorn. Välj schemat **Nedrakning** och din iPhone som körmål i Xcode.
6. Om Xcode ber om utvecklarläge, öppna **Inställningar → Integritet och säkerhet → Utvecklarläge** på iPhone. Aktivera läget, starta om och bekräfta. Alternativet kan dyka upp först efter att Xcode har parkopplat enheten eller försökt köra appen. [Apples guide till utvecklarläge](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device)
7. Tryck på **Run** (⌘R). Öppna appen på telefonen. Om iOS kräver att du litar på utvecklaren, följ anvisningen under **Inställningar → Allmänt → VPN och enhetshantering**.

### Apples gränser för gratis signering

Med **Personal Team** gäller installationsprofilen i sju dagar. Kör appen från Xcode igen för att förnya den. Installera över den befintliga appen med samma identifierare och team så att iOS kan behålla den lokala appdatan. Radering av appen tar bort dess lokala fil.

Apple anger högst tio app-ID:n och tre registrerade enheter, med sju dagars giltighet, samt högst tre appar per enhet. Projektet har två app-ID:n, ett för appen och ett för widgettillägget. Personal Team är avsett för test på egna enheter. Distribution via App Store och TestFlight kräver medlemskap i Apple Developer Program. [Apples information om Personal Team](https://developer.apple.com/help/account/basics/about-your-developer-account/)

## Lägg till en widget

1. Tryck på **+** i appen. Ange namn och datum. Slå på **Heldag** om nedräkningen ska gå till början av dagen i telefonens tidszon när du skapar händelsen. Lämna **Heldag** avstängt för att välja klockslag. Tryck på **Spara**.
2. Håll ned på händelsen i listan och välj **Kopiera till widget**.
3. **Hemskärm** – Håll ned på en tom yta. Öppna menyn för att lägga till widgetar, sök efter **Nedräkning** och välj liten eller mellanstor. Håll ned på den tillagda widgeten och tryck på **Redigera widget**.
4. **Låsskärm** – Lås upp telefonen och håll ned på låsskärmen. Välj **Anpassa → Låsskärm**. Lägg till den rektangulära widgeten **Nedräkning** under klockan. Tryck på widgeten medan du fortfarande anpassar låsskärmen för att öppna dess inställningar.
5. Klistra in koden i **Händelsekod** och stäng inställningarna. På låsskärmen sparar du även anpassningen med **Klar**.

Varje widget sparar sin egen kopia av namnet och tidpunkten i widgetinställningarna. Kopiera och klistra in koden på nytt efter en ändring i appen. Vid radering i appen finns kopian kvar i widgeten tills du byter kod eller tar bort widgeten. Den här lösningen använder WidgetKits konfiguration och behöver ingen delad App Group. WidgetKit styr när den schemalagda texten **Tiden är inne** visas. [Apples guide till konfigurerbara widgets](https://developer.apple.com/documentation/widgetkit/making-a-configurable-widget) · [Apples guide till dynamiska widgetdatum](https://developer.apple.com/documentation/widgetkit/displaying-dynamic-dates)

## Kontroll på Mac och iPhone

- Öppna projektet, välj en iOS-simulator och kör **Nedrakning** för att kontrollera bygget utan enhetssignering.
- Skapa två händelser, avsluta appen helt och öppna den igen för att kontrollera att båda finns kvar.
- Lägg samma händelse på hem- och låsskärmen. Lägg den andra i en separat widget och kontrollera att de visar rätt namn och olika tider.
- Ändra en händelse, uppdatera koden och kontrollera att widgeten visar den nya tiden. Använd en tid några minuter framåt för att kontrollera att nedräkningen når noll.
- Prova även en felaktig kod. Widgeten ska då be om en giltig kod.
- Skapa en heldagshändelse och en händelse med klockslag mer än ett dygn framåt. Kontrollera att heldag visas med hela dagar och att händelsen med klockslag även visar timmar. Under sista dygnet visar båda timmar, minuter och sekunder.

Projektfilerna kontrollerades statiskt i Windows. Bygge, iOS-gränssnitt och signering behöver verifieras i Xcode och på iPhone.
