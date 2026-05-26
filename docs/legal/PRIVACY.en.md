# Privacy Policy

**Last updated:** 25 May 2026

This Privacy Policy explains how the **cursimob** hosted service ("we", "us", "the Service") processes personal data when you use our mobile app and API.

cursimob is an **independent open-source project** and is **not affiliated with Cursor or Anysphere, Inc.** When you run agents, data is also processed by Cursor under their own policies.

**Data controller (hosted Service):** the project maintainers operating the production deployment. Contact details are listed in `SECURITY.md` in the repository (subject line **Legal — Privacy**).

---

## 1. Summary

| Topic | What we do |
|-------|------------|
| Cursor API key | You provide your own key; we encrypt it at rest and use it only to call Cursor on your behalf |
| Prompts & agent output | Stored so you can replay sessions and review diffs |
| Billing | Cursor bills **your** Cursor account; we store usage summaries locally |
| Selling data | We do not sell personal data |
| Account deletion | Available in Settings; deletes your account and linked data (see §8) |

---

## 2. Data we collect

### Account data
- Email address
- Password (stored as an **argon2id** hash only)
- Locale and theme preferences
- Onboarding progress

### Cursor API key
- Encrypted ciphertext, nonce, and wrapping metadata
- Masked suffix (last characters) for display
- Validation status and timestamp

We **never** return your full API key to the client after it is saved.

### Session and run data
- Agent metadata (repository URL, branch, title, model settings)
- Run prompts, status, timestamps, errors
- Chat messages and ordered stream events (text, diffs, plans, tool calls, usage summaries)
- Pull request links when created by an agent

### Technical and security data
- Hashed refresh tokens
- Hashed password-reset tokens (single-use, time-limited)
- IP address and user agent on login, refresh, and sensitive actions (audit log)
- Application logs with structured redaction (no raw keys)

### Data we do **not** intentionally collect
- Your GitHub password (repository access goes through Cursor)
- Payment card data (billing is between you and Cursor)

---

## 3. Why we process data (legal bases)

If you are in the EEA/UK, we rely on:

| Purpose | Legal basis |
|---------|-------------|
| Provide the Service (account, runs, chat replay) | Performance of a contract (Art. 6(1)(b) GDPR) |
| Security, fraud prevention, audit logging | Legitimate interests (Art. 6(1)(f) GDPR) |
| Optional analytics or critical service notices | Legitimate interests or consent where required |

You may object to processing based on legitimate interests as described in §9.

---

## 4. How we use data

We use personal data to:

- authenticate you and maintain sessions;
- encrypt, store, and use your Cursor API key to start and monitor runs;
- persist chat history and usage information you see in the app;
- enforce rate limits and investigate abuse;
- comply with legal obligations.

We do **not** use your data to train our own AI models.

---

## 5. Sharing and subprocessors

We share data only as needed to operate the Service:

| Recipient | Role | Notes |
|-----------|------|-------|
| **Cursor / Anysphere** | Runs agents via `@cursor/sdk` | Governed by [Cursor Privacy Policy](https://cursor.com/privacy) and your Privacy Mode settings |
| **Hosting provider** | Servers, database, cache | Infrastructure for API, worker, Postgres, Redis |
| **Legal / safety** | Disclosures | When required by law or to protect users and the Service |

A current subprocessor list may be maintained in the repository README or deployment docs. Self-hosters choose their own subprocessors.

We do not sell or rent personal data.

---

## 6. International transfers

If infrastructure is located outside your country (including outside the EEA), we use appropriate safeguards such as Standard Contractual Clauses where required. Contact us for a copy of relevant safeguards.

---

## 7. Retention

| Data | Retention |
|------|-----------|
| Account data | Until you delete your account |
| Encrypted Cursor key | Until you delete your account or remove the key in Settings |
| Run events & messages | Default **90 days**, then deleted or anonymized (configurable on deployment) |
| Audit log | Limited retention for security investigations (typically up to **12 months**) |
| Backups | May persist up to backup rotation window after deletion |

See [SECURITY.md](../../SECURITY.md) for the default retention configuration.

---

## 8. Account deletion

You can delete your account in **Settings → Delete account**. You must confirm with your password.

Deletion removes your user record and, via database cascades, your refresh tokens, encrypted Cursor key, agents, runs, messages, budgets, and related session data. Audit log entries may retain a pseudonymous record of the deletion event without restoring account access.

Deletion is **irreversible**.

---

## 9. Your rights

Depending on your location, you may have the right to:

- access a copy of your data;
- rectify inaccurate data;
- erase data ("right to be forgotten");
- restrict or object to certain processing;
- data portability; and
- lodge a complaint with a supervisory authority.

In Sweden, the supervisory authority is **Integritetsskyddsmyndigheten (IMY)** — [imy.se](https://www.imy.se).

To exercise rights, contact us via the address in `SECURITY.md`. We may need to verify your identity.

---

## 10. Children

The Service is not directed at children under 16. We do not knowingly collect data from children. Contact us to request deletion if you believe a child has registered.

---

## 11. Security

We use industry-standard measures including TLS in transit, argon2id password hashing, AES-256-GCM envelope encryption for Cursor keys, rotating refresh tokens, and access controls on every API route. No method is 100% secure; report issues per `SECURITY.md`.

---

## 12. Changes

We will update this policy when practices change. The "Last updated" date will change accordingly. Material changes may also be communicated in the app.

---

## 13. Contact

Privacy questions: use the security contact in `SECURITY.md` with subject **Legal — Privacy**.

Self-hosting operators are separate controllers for their deployments; see `docs/legal/SELF_HOSTING.md`.
