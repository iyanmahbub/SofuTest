# Local store engine

Source: https://github.com/barismd/BariStore
Commit: e7a1650ceffa02d68edef773ca3f1e1b3a478f70
License: MIT (see LICENSE).

The source remains pinned here. The portal build applies the configured display
name and command to the distributable and disables upstream self-update; rerun
the portal installer to update this fork. Pairing, credentials, signing, refresh,
JIT and installation execute in the on-device runtime, not the public website.

Local compatibility change: close an exhausted HTTPResponse before returning a
persistent connection to the pool, including zero-length redirect bodies. This
fixes connection reuse on Python 3.11 and is covered by the vendored HTTP test.
The copied regression tests omit the upstream installer and upstream website
translation tests, which target files that this fork does not ship. Fork
installer/configuration tests live in `tests/test_hybrid_landing.py`.

Historical terminal names are removed from this fork's copy. Only a-Shell and
a-Shell mini are offered as supported runtime hosts.
