"""Hardware interaction and dual walkthrough source contracts."""
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]


class HardwareShowcaseTests(unittest.TestCase):
    def test_both_walkthroughs_keep_the_native_controls(self):
        html = (ROOT / 'Docs/website/index.html').read_text()
        for value in ['data-tour-mode="native"', 'data-tour-mode="terminal"',
                      'data-walkthrough="4"', 'id="walkthrough-status"',
                      'data-screen="home"', 'data-screen="settings"',
                      'id="preview-search"', 'id="channel-download"']:
            self.assertIn(value, html)
        script = (ROOT / 'Docs/assets/js/landing.js').read_text()
        for label in ['Import & Inspect', 'Select Identity', 'Customize App',
                      'Sign & Install', 'Trust & Launch', 'Open a-Shell',
                      'Paste & Run', 'Download & Verify', 'Saved & Ready']:
            self.assertIn(label, script)
        self.assertIn('modes[mode].length', script)
        self.assertIn('sofu-preview-mode', script)
        self.assertIn('A ZIP header check is not signature verification.', script)

    def test_tilt_is_bounded_event_driven_and_accessible(self):
        script = (ROOT / 'Docs/assets/js/landing.js').read_text()
        for value in ['Math.max(-4, Math.min(4, v))', 'requestAnimationFrame(flush)',
                      'cancelAnimationFrame(frame)', 'pointerType !== "mouse"',
                      'pointerType === "touch"', 'prefers-reduced-motion: reduce',
                      'document.hidden', 'visibilitychange', 'pointercancel']:
            self.assertIn(value, script)
        css = (ROOT / 'Docs/website/styles.css').read_text()
        self.assertIn('perspective: 1200px', css)
        self.assertIn('transform-style: preserve-3d', css)
        self.assertIn('.tour-visual', css)
        language = (ROOT / 'Docs/assets/js/language.js').read_text()
        for key in ['Native App', 'On-Device (No PC)', 'Customize App', 'Saved & Ready']:
            self.assertRegex(language, r'"'+re.escape(key)+r'":\s*"[^"\n]*[\u0980-\u09ff]')
