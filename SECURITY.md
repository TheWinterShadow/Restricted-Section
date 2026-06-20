# Security Policy

## Supported Versions

| Version | Supported |
|---------|-----------|
| 1.x     | ✅        |

## Reporting a Vulnerability

If you discover a security vulnerability in Restricted Section, please **do not open a public GitHub issue**. Instead, report it privately:

**Email:** contact@thewintershadow.com  
**Subject line:** `[Security] Restricted Section — <brief description>`

### What to include

- A clear description of the vulnerability
- Steps to reproduce
- Potential impact
- Any suggested mitigations (optional)

### What to expect

- **Acknowledgement** within 48 hours
- **Status update** within 7 days (confirmed, not reproducible, or won't fix with rationale)
- **Credit** in the release notes if you'd like it, once the issue is resolved

### Scope

Restricted Section is a fully on-device iOS app. It makes outbound network requests only to:

- `googleapis.com` — Google Books API (ISBN lookup)
- `openlibrary.org` — Open Library API (ISBN lookup fallback)
- `covers.openlibrary.org` — Cover image CDN

No user data is transmitted in any of these requests beyond the ISBN being looked up.

### Out of scope

- Vulnerabilities in third-party APIs (Google Books, Open Library)
- Denial-of-service via API rate limiting
- Physical device access scenarios
