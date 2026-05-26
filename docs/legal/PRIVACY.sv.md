# Integritetspolicy

**Senast uppdaterad:** 25 maj 2026

Denna integritetspolicy beskriver hur den **värdade** tjänsten **cursimob** ("vi", "oss", "Tjänsten") behandlar personuppgifter när du använder vår mobilapp och API.

cursimob är ett **oberoende open source-projekt** och är **inte affilierat med Cursor eller Anysphere, Inc.** När du kör agenter behandlas data även av Cursor enligt deras egna policyer.

**Personuppgiftsansvarig (värdad Tjänst):** projektets underhållare som driver produktionsmiljön. Kontaktuppgifter finns i `SECURITY.md` i repositoryt (ämnesrad **Legal — Privacy**).

---

## 1. Sammanfattning

| Ämne | Vad vi gör |
|------|------------|
| Cursor API-nyckel | Du tillhandahåller din egen nyckel; vi krypterar den i vila och använder den endast för att anropa Cursor för din räkning |
| Promptar och agentutdata | Lagras så att du kan spela upp sessioner och granska diffar |
| Fakturering | Cursor fakturerar **ditt** Cursor-konto; vi lagrar användningssammanfattningar lokalt |
| Försäljning av data | Vi säljer inte personuppgifter |
| Kontoradering | Finns under Inställningar; raderar ditt konto och kopplad data (se §8) |

---

## 2. Uppgifter vi samlar in

### Kontouppgifter
- E-postadress
- Lösenord (lagras endast som **argon2id**-hash)
- Språk- och temainställningar
- Onboarding-status

### Cursor API-nyckel
- Krypterad ciphertext, nonce och omslutningsmetadata
- Maskerat suffix (sista tecken) för visning
- Valideringsstatus och tidsstämpel

Vi **returnerar aldrig** din fullständiga API-nyckel till klienten efter att den sparats.

### Sessions- och körningsdata
- Agentmetadata (repo-URL, branch, titel, modellinställningar)
- Körpromptar, status, tidsstämplar, fel
- Chattmeddelanden och ordnade strömhändelser (text, diffar, planer, verktygsanrop, användningssammanfattningar)
- PR-länkar när en agent skapar dem

### Tekniska och säkerhetsrelaterade uppgifter
- Hashade refresh tokens
- Hashade lösenordsåterställningstokens (engångs, tidsbegränsade)
- IP-adress och user agent vid inloggning, förnyelse och känsliga åtgärder (audit log)
- Applikationsloggar med strukturerad redigering (inga råa nycklar)

### Uppgifter vi **inte** avsiktligt samlar in
- Ditt GitHub-lösenord (repoåtkomst går via Cursor)
- Betalkortsdata (fakturering sker mellan dig och Cursor)

---

## 3. Varför vi behandlar uppgifter (rättsliga grunder)

Om du befinner dig inom EES/Storbritannien förlitar vi oss på:

| Syfte | Rättslig grund |
|-------|----------------|
| Tillhandahålla Tjänsten (konto, körningar, chattåtergivning) | Fullgörande av avtal (art. 6.1 b GDPR) |
| Säkerhet, bedrägeriförebyggande, audit log | Berättigat intresse (art. 6.1 f GDPR) |
| Valfri analys eller kritiska tjänstemeddelanden | Berättigat intresse eller samtycke där det krävs |

Du kan invända mot behandling som bygger på berättigat intresse enligt §9.

---

## 4. Hur vi använder uppgifter

Vi använder personuppgifter för att:

- autentisera dig och upprätthålla sessioner;
- kryptera, lagra och använda din Cursor API-nyckel för att starta och övervaka körningar;
- spara chatthistorik och användningsinformation du ser i appen;
- tillämpa hastighetsbegränsningar och utreda missbruk;
- uppfylla rättsliga skyldigheter.

Vi använder **inte** dina uppgifter för att träna egna AI-modeller.

---

## 5. Delning och underleverantörer

Vi delar uppgifter endast när det behövs för att driva Tjänsten:

| Mottagare | Roll | Anmärkning |
|-----------|------|------------|
| **Cursor / Anysphere** | Kör agenter via `@cursor/sdk` | Regleras av [Cursors integritetspolicy](https://cursor.com/privacy) och dina Privacy Mode-inställningar |
| **Hosting-leverantör** | Servrar, databas, cache | Infrastruktur för API, worker, Postgres, Redis |
| **Rättsliga / säkerhetsskäl** | Utlämnande | När lagen kräver det eller för att skydda användare och Tjänsten |

Aktuell lista över underleverantörer kan finnas i README eller deploy-dokumentation. Egenhostare väljer egna underleverantörer.

Vi säljer eller hyr inte ut personuppgifter.

---

## 6. Internationella överföringar

Om infrastrukturen finns utanför ditt land (inklusive utanför EES) använder vi lämpliga skyddsåtgärder, t.ex. standardavtalsklausuler, där det krävs. Kontakta oss för kopia av relevanta skydd.

---

## 7. Lagringstid

| Data | Lagringstid |
|------|-------------|
| Kontouppgifter | Tills du raderar ditt konto |
| Krypterad Cursor-nyckel | Tills du raderar kontot eller tar bort nyckeln under Inställningar |
| Körhändelser och meddelanden | Standard **90 dagar**, därefter radering eller anonymisering (konfigurerbart per deployment) |
| Audit log | Begränsad lagring för säkerhetsutredningar (typiskt upp till **12 månader**) |
| Backuper | Kan finnas kvar till backuprotation efter radering |

Se [SECURITY.md](../../SECURITY.md) för standardinställningar.

---

## 8. Kontoradering

Du kan radera ditt konto under **Inställningar → Radera konto**. Du måste bekräfta med ditt lösenord.

Radering tar bort din användare och, via databasens cascade-regler, dina refresh tokens, krypterade Cursor-nyckel, agenter, körningar, meddelanden, budgetar och relaterad sessionsdata. Audit log-poster kan behålla en pseudonym post om raderingshändelsen utan att återställa kontot.

Radering är **oåterkallelig**.

---

## 9. Dina rättigheter

Beroende på var du befinner dig kan du ha rätt till:

- tillgång till en kopia av dina uppgifter;
- rättelse av felaktiga uppgifter;
- radering ("rätten att bli bortglömd");
- begränsning av eller invändning mot viss behandling;
- dataportabilitet; och
- klagomål till tillsynsmyndighet.

I Sverige är tillsynsmyndigheten **Integritetsskyddsmyndigheten (IMY)** — [imy.se](https://www.imy.se).

För att utöva rättigheter, kontakta oss via adressen i `SECURITY.md`. Vi kan behöva verifiera din identitet.

---

## 10. Barn

Tjänsten riktar sig inte till barn under 16 år. Vi samlar inte medvetet in uppgifter från barn. Kontakta oss om du tror att ett barn har registrerat sig.

---

## 11. Säkerhet

Vi använder branschstandardåtgärder inklusive TLS under transport, argon2id-lösenordshashing, AES-256-GCM-kryptering av Cursor-nycklar, roterande refresh tokens och åtkomstkontroll på varje API-route. Ingen metod är 100 % säker; rapportera problem enligt `SECURITY.md`.

---

## 12. Ändringar

Vi uppdaterar policyn när våra rutiner ändras. Datumet "Senast uppdaterad" ändras därefter. Väsentliga ändringar kan även meddelas i appen.

---

## 13. Kontakt

Integritetsfrågor: använd säkerhetskontakten i `SECURITY.md` med ämnesrad **Legal — Privacy**.

Operatörer som hostar själva är separata personuppgiftsansvariga; se `docs/legal/SELF_HOSTING.md`.
