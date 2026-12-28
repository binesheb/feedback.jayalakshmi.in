# Changelog

Notable changes to the Jayalakshmi Silks Customer Experience Portal are recorded here.

This file follows a simple chronological format. Add a new entry for every release or operationally significant merge. Do not claim a feature is deployed merely because it has merged into `main`.

## Unreleased

- 2026-12-27: star selection no longer automatically opens a Google review or WhatsApp; every rating leaves both voluntary options available when configured. Code baseline `76d5eb31d4085959d76098e55b25bda56f3d996b`; [build and API integration run 52095908636](https://github.com/binesheb/jayalakshmi-customer-experience/actions/runs/52095908636) passed. Browser smoke and production deployment not verified.

- Repository documentation expansion: architecture, development workflow, database reference and contribution guidance.
- Clarified PostgreSQL-only deployment boundary, `main` branch installation, data safety and operational ownership.

## 2026-12-16 — PostgreSQL fresh-install baseline

- Merged the PostgreSQL fresh-install rewrite into `main`.
- PostgreSQL 17 is the application database; no SQLite migration/import is included.
- Added isolated Docker networking with a dedicated Nginx frontend; PostgreSQL is not published to the host.
- Added PostgreSQL logical backup before application updates.
- Disabled the legacy destructive reset utility.
- Standardised installer and updater to use `main`.
- Retained the requested initial `admin/admin` installer fallback; this must be changed immediately after first login on any publicly reachable deployment.
- Added customer feedback, showroom, analytics, notification and department case-management documentation.

## Changelog policy

For each future entry, include:
- Date and release/merge reference.
- User-visible changes.
- Operational/deployment changes.
- Database or migration impact.
- Security changes and remaining caveats.
- Test evidence and deployment status, stated separately.
