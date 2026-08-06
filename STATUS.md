# Project status

**Evidence:** 19 of 105 accepted items (18%)  
**Current focus:** static networking and clean VM evidence

## Stage checklist

- [x] ✅ Stage 00 — baseline
- [x] ✅ Stage 01 — planning and security
- [ ] 🟡 Stage 02 — UTM host network
- [ ] 🟡 Stage 03 — Windows VM
- [ ] 🟡 Stage 04 — Ubuntu VM
- [ ] ⛔ Stage 05 — static networking
- [ ] ⬜ Stage 06 — DNS
- [ ] ⬜ Stage 07 — Samba
- [ ] ⬜ Stage 08 — Windows users and firewall
- [ ] ⬜ Stage 09 — NTFS permissions
- [ ] ⬜ Stage 10 — manual testing
- [ ] ⏸️ Stage 11 — automated testing
- [ ] ⏸️ Stage 12 — evaluation

## Open items

- I still need to align both guest hostnames with the network plan.
- I need to decide whether to retain Ubuntu 25.10 or rebuild with an LTS release.
- Static addresses `10.20.30.10/24` and `10.20.30.20/24` are not yet verified.
- Windows TPM/Secure Boot output and clean stopped-VM records are still missing.
- DNS, Samba, Windows controls, and testing follow after Stage 05 passes.

Detailed progress is recorded in the [evidence index](student-guide/evidence-index.md) and [status report](project/results/final/project-status-report.md).
