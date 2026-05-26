# Self-hosting and data protection

If you deploy cursimob on your own infrastructure, **you** are the data controller (or a processor acting on behalf of your organization) for that deployment—not the upstream open-source maintainers.

## Your responsibilities

- Publish your own Terms of Service and Privacy Policy for your users
- Configure a security contact and incident response process
- Choose subprocessors (hosting, database, Redis, backups, logging)
- Set retention policies (`run_events` default is 90 days in SECURITY.md)
- Configure `APP_PUBLIC_URL` so password-reset links in emails point to your deployment
- Optionally tune `PASSWORD_RESET_TTL_MINUTES` (default 60)
- Ensure lawful basis for processing under applicable law (e.g. GDPR)
- Keep `JWT_SECRET` and `KEY_ENCRYPTION_KEY` secure; rotate on compromise

## Relationship to Cursor

Each user still needs their own Cursor account and API key. Cursor processes prompts and agent output under [Cursor's terms](https://cursor.com/terms) and [privacy policy](https://cursor.com/privacy). You must not share or pool Cursor keys across users.

## Upstream hosted service

These notes do not apply to the free hosted Service operated by project maintainers. That deployment is governed by `TERMS.en.md` / `PRIVACY.en.md` (and Swedish versions).
